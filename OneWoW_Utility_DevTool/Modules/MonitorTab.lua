local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local BACKDROP_SIMPLE = OneWoW_GUI.Constants.BACKDROP_SIMPLE

local MonitorTab = {}
ns.MonitorTab = MonitorTab

local addonInfo = {}
local displayedList = {}
local totals = { memory = 0, cpu = 0, count = 0, startTime = 0, duration = 0, sumMemDelta = 0, luaHeapKb = 0 }
local profilingCPU = false
local updateTimer = 0
local updateFrequency = 1.0
local monitoring = false
local filterText = ""

local prevAddonMemory = {}
local prevAddonCpu = {}
local memoryPeakByIndex = {}
local lastGatherTime = 0
local sessionMemory = {}
local SESSION_SAMPLES = 60

function MonitorTab:GetSessionMemory()
    return sessionMemory
end

function MonitorTab:CreateSparkline(parent)
    local line = OneWoW_GUI:CreateLayoutFrame(parent)
    line.bars = {}
    for i = 1, SESSION_SAMPLES do
        local bar = line:CreateTexture(nil, "ARTWORK")
        OneWoW_GUI:BindThemeColor(bar, "texture", "ACCENT_PRIMARY")
        bar:Hide()
        line.bars[i] = bar
    end
    function line:SetSamples(samples)
        local width = self:GetWidth() or 0
        local height = self:GetHeight() or 0
        if width < 2 or height < 2 then
            return
        end
        local count = samples and #samples or 0
        if count < 1 then
            for i = 1, SESSION_SAMPLES do
                self.bars[i]:Hide()
            end
            return
        end
        local maxV = 0
        for i = 1, count do
            local v = math.abs(samples[i] or 0)
            if v > maxV then maxV = v end
        end
        if maxV < 0.001 then maxV = 1 end
        local slotW = width / count
        for i = 1, SESSION_SAMPLES do
            local bar = self.bars[i]
            if i > count then
                bar:Hide()
            else
                local v = math.abs(samples[i] or 0)
                local bh = (v / maxV) * height
                if bh < 1 then bh = 1 end
                bar:ClearAllPoints()
                bar:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", (i - 1) * slotW, 0)
                bar:SetSize(math.max(1, slotW - 1), bh)
                bar:Show()
            end
        end
    end
    return line
end

local function ProfilerNamespaceAvailable()
    return true
end

function MonitorTab:ProfilerEnabled()
    if not ProfilerNamespaceAvailable() then return false end
    local ok, enabled = pcall(function()
        return C_AddOnProfiler.IsEnabled()
    end)
    return ok and enabled == true
end

local function safeGetAddOnMetric(addonName, metric)
    local ok, v = pcall(C_AddOnProfiler.GetAddOnMetric, addonName, metric)
    if ok and type(v) == "number" then return v end
    return 0
end

local function gatherAddOnProfilerFields(addonName)
    local E = Enum.AddOnProfilerMetric
    local o1 = safeGetAddOnMetric(addonName, E.CountTimeOver1Ms)
    local o5 = safeGetAddOnMetric(addonName, E.CountTimeOver5Ms)
    local o10 = safeGetAddOnMetric(addonName, E.CountTimeOver10Ms)
    local o50 = safeGetAddOnMetric(addonName, E.CountTimeOver50Ms)
    local o100 = safeGetAddOnMetric(addonName, E.CountTimeOver100Ms)
    local weights = (ns.Constants and ns.Constants.MONITOR_AP_SPIKE_WEIGHTS) or { 1, 5, 10, 50, 100 }
    local spikeScore = (weights[1] or 0) * o1 + (weights[2] or 0) * o5 + (weights[3] or 0) * o10
        + (weights[4] or 0) * o50 + (weights[5] or 0) * o100
    return {
        apSessionAvgMs = safeGetAddOnMetric(addonName, E.SessionAverageTime),
        apRecentAvgMs = safeGetAddOnMetric(addonName, E.RecentAverageTime),
        apPeakMs = safeGetAddOnMetric(addonName, E.PeakTime),
        apOver1 = o1,
        apOver5 = o5,
        apOver10 = o10,
        apOver50 = o50,
        apOver100 = o100,
        apOver500 = safeGetAddOnMetric(addonName, E.CountTimeOver500Ms),
        apOver1000 = safeGetAddOnMetric(addonName, E.CountTimeOver1000Ms),
        apSpikeScore = spikeScore,
    }
end

function MonitorTab:GetProfilerMetricsForAddon(addonName)
    if not self:ProfilerEnabled() then return nil end
    return gatherAddOnProfilerFields(addonName)
end

local function StripColorCodes(text)
    if not text then return "" end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
    text = text:gsub("|r", "")
    text = text:gsub("|T.-|t", "")
    return text:trim()
end

local function FormatNumber(number, decimals)
    if not number then return "0" end
    decimals = decimals or 1
    local formatted = string.format("%." .. decimals .. "f", number)
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return formatted
end

function MonitorTab:RegisterPinnedRestoreEvents()
    if self._pinnedRestoreRegistered then return end
    self._pinnedRestoreRegistered = true
    OneWoW:RegisterAddonLoadedWatcher(nil, function()
        MonitorTab:RestorePinnedMonitorsPending()
    end)
end

function MonitorTab:Initialize()
    profilingCPU = GetCVar("scriptProfile") == "1"
    totals.startTime = GetTime()
    totals.duration = 0
    self:RegisterPinnedRestoreEvents()
end

function MonitorTab:GatherUsage()
    local numAddons = C_AddOns.GetNumAddOns()
    local now = GetTime()
    local wallDelta = (lastGatherTime > 0) and (now - lastGatherTime) or 0
    lastGatherTime = now

    addonInfo = {}
    totals.memory = 0
    totals.cpu = 0
    totals.count = 0
    totals.sumMemDelta = 0
    totals.duration = now - totals.startTime
    totals.luaHeapKb = collectgarbage("count")

    UpdateAddOnMemoryUsage()
    if profilingCPU then
        UpdateAddOnCPUUsage()
    end

    local profEnabled = self:ProfilerEnabled()

    for i = 1, numAddons do
        local name, title = C_AddOns.GetAddOnInfo(i)
        if name then
            local loaded = C_AddOns.IsAddOnLoaded(i) and true or false
            local displayTitle = StripColorCodes(title or name)
            local notes = C_AddOns.GetAddOnMetadata(name, "Notes") or ""
            local version = C_AddOns.GetAddOnMetadata(name, "Version") or ""
            local icon = C_AddOns.GetAddOnMetadata(name, "IconTexture")
            local iconAtlas = C_AddOns.GetAddOnMetadata(name, "IconAtlas")

            local mem, memDelta, peak = 0, 0, 0
            local cpu, cpuPerSec, cpuPerSecRecent = 0, 0, 0
            if loaded then
                local ok, result = pcall(GetAddOnMemoryUsage, i)
                if ok then mem = result or 0 end

                local prevMem = prevAddonMemory[i]
                memDelta = (prevMem ~= nil) and (mem - prevMem) or 0
                totals.sumMemDelta = totals.sumMemDelta + memDelta

                peak = memoryPeakByIndex[i]
                if not peak or mem > peak then
                    peak = mem
                    memoryPeakByIndex[i] = mem
                end

                if profilingCPU then
                    local cpuOk, cpuResult = pcall(GetAddOnCPUUsage, i)
                    if cpuOk then cpu = cpuResult or 0 end
                    local prevCpu = prevAddonCpu[i]
                    if totals.duration > 0 then
                        cpuPerSec = cpu / totals.duration
                    end
                    if wallDelta > 0 and prevCpu ~= nil then
                        cpuPerSecRecent = (cpu - prevCpu) / wallDelta
                    end
                end
            end

            local row = {
                index = i,
                name = name,
                title = displayTitle,
                loaded = loaded,
                notes = StripColorCodes(notes),
                version = version,
                icon = (icon ~= "" and icon) or nil,
                iconAtlas = (iconAtlas ~= "" and iconAtlas) or nil,
                memory = mem,
                memoryDelta = memDelta,
                memoryPeak = peak,
                cpu = cpu,
                cpuPerSec = cpuPerSec,
                cpuPerSecRecent = cpuPerSecRecent,
            }
            if profEnabled then
                local ap = gatherAddOnProfilerFields(name)
                row.apSessionAvgMs = ap.apSessionAvgMs
                row.apRecentAvgMs = ap.apRecentAvgMs
                row.apPeakMs = ap.apPeakMs
                row.apOver1 = ap.apOver1
                row.apOver5 = ap.apOver5
                row.apOver10 = ap.apOver10
                row.apOver50 = ap.apOver50
                row.apOver100 = ap.apOver100
                row.apOver500 = ap.apOver500
                row.apOver1000 = ap.apOver1000
                row.apSpikeScore = ap.apSpikeScore
            else
                row.apSessionAvgMs = 0
                row.apRecentAvgMs = 0
                row.apPeakMs = 0
                row.apOver1 = 0
                row.apOver5 = 0
                row.apOver10 = 0
                row.apOver50 = 0
                row.apOver100 = 0
                row.apOver500 = 0
                row.apOver1000 = 0
                row.apSpikeScore = 0
            end
            tinsert(addonInfo, row)

            if loaded then
                totals.memory = totals.memory + mem
                totals.cpu = totals.cpu + cpu
                totals.count = totals.count + 1
                prevAddonMemory[i] = mem
                if profilingCPU then
                    prevAddonCpu[i] = cpu
                end
            end
        end
    end

    local previous = sessionMemory._lastTotal
    local delta = previous and (totals.memory - previous) or 0
    sessionMemory._lastTotal = totals.memory
    tinsert(sessionMemory, delta)
    if #sessionMemory > SESSION_SAMPLES then
        tremove(sessionMemory, 1)
    end

    for _, info in ipairs(addonInfo) do
        info.memPercent = totals.memory > 0 and (info.memory / totals.memory * 100) or 0
        info.cpuPercent = totals.cpu > 0 and (info.cpu / totals.cpu * 100) or 0
    end
end

function MonitorTab:GetSortedList()
    local sortOrder = ns.db.global.monitor.sortOrder
    local absOrder = math.abs(sortOrder)
    local ascending = sortOrder > 0

    displayedList = {}
    local lowerFilter = filterText:lower()

    for _, info in ipairs(addonInfo) do
        local enabledOnly = ns.db.global.monitor.showEnabledOnly
        if enabledOnly == nil then
            enabledOnly = true
        end
        local matchesFilter = lowerFilter == "" or info.title:lower():find(lowerFilter, 1, true) or info.name:lower():find(lowerFilter, 1, true)
        if enabledOnly and not info.loaded then
            matchesFilter = false
        end
        if matchesFilter then
            tinsert(displayedList, info)
        end
    end

    sort(displayedList, function(a, b)
        local valA, valB
        if absOrder == 1 then
            valA, valB = a.title:lower(), b.title:lower()
        elseif absOrder == 2 then
            valA, valB = a.memory, b.memory
        elseif absOrder == 3 then
            valA, valB = a.cpuPerSec, b.cpuPerSec
        elseif absOrder == 4 then
            valA, valB = a.memoryDelta, b.memoryDelta
        elseif absOrder == 5 then
            valA, valB = a.memoryPeak, b.memoryPeak
        elseif absOrder == 6 then
            valA, valB = a.cpuPerSecRecent, b.cpuPerSecRecent
        elseif absOrder == 7 then
            valA, valB = a.cpu, b.cpu
        elseif absOrder == 8 then
            valA, valB = a.memPercent, b.memPercent
        elseif absOrder == 9 then
            valA, valB = a.cpuPercent, b.cpuPercent
        elseif absOrder == 10 then
            valA, valB = a.apSessionAvgMs or 0, b.apSessionAvgMs or 0
        elseif absOrder == 11 then
            valA, valB = a.apRecentAvgMs or 0, b.apRecentAvgMs or 0
        elseif absOrder == 12 then
            valA, valB = a.apPeakMs or 0, b.apPeakMs or 0
        elseif absOrder == 13 then
            valA, valB = a.apOver1 or 0, b.apOver1 or 0
        elseif absOrder == 14 then
            valA, valB = a.apOver5 or 0, b.apOver5 or 0
        elseif absOrder == 15 then
            valA, valB = a.apOver10 or 0, b.apOver10 or 0
        elseif absOrder == 16 then
            valA, valB = a.apOver50 or 0, b.apOver50 or 0
        elseif absOrder == 17 then
            valA, valB = a.apOver100 or 0, b.apOver100 or 0
        elseif absOrder == 18 then
            valA, valB = a.apOver500 or 0, b.apOver500 or 0
        elseif absOrder == 19 then
            valA, valB = a.apOver1000 or 0, b.apOver1000 or 0
        elseif absOrder == 20 then
            valA, valB = a.apSpikeScore or 0, b.apSpikeScore or 0
        else
            valA, valB = a.memory, b.memory
        end
        if ascending then
            return valA < valB
        else
            return valA > valB
        end
    end)

    return displayedList
end

function MonitorTab:RefreshDisplayedList()
    self:GetSortedList()
    self:UpdateUI()
end

function MonitorTab:SetFilter(text)
    filterText = text or ""
end

function MonitorTab:GetFilter()
    return filterText
end

function MonitorTab:ToggleSort(column)
    local db = ns.db.global.monitor

    local current = db.sortOrder
    local absOrder = math.abs(current)

    if absOrder == column then
        db.sortOrder = -current
    else
        db.sortOrder = -column
    end
end

function MonitorTab:Reset()
    collectgarbage()
    UpdateAddOnMemoryUsage()
    if profilingCPU and ResetCPUUsage then
        ResetCPUUsage()
    end
    totals.startTime = GetTime()
    totals.duration = 0
    wipe(prevAddonMemory)
    wipe(prevAddonCpu)
    wipe(memoryPeakByIndex)
    lastGatherTime = 0
end

function MonitorTab:IsMonitoring()
    return monitoring
end

function MonitorTab:StartMonitoring()
    monitoring = true
end

function MonitorTab:StopMonitoring()
    monitoring = false
end

function MonitorTab:ToggleMonitoring()
    monitoring = not monitoring
end

function MonitorTab:OnUpdate(elapsed)
    if not monitoring then return end
    updateTimer = updateTimer + elapsed
    if updateTimer >= updateFrequency then
        updateTimer = 0
        self:GatherUsage()
        self:RefreshDisplayedList()
    end
end

function MonitorTab:IsCPUProfilingEnabled()
    return profilingCPU
end

function MonitorTab:ToggleCPUProfiling()
    if profilingCPU then
        SetCVar("scriptProfile", "0")
        ns:Print(L["MON_MSG_CPU_DISABLED"])
    else
        SetCVar("scriptProfile", "1")
        ns:Print(L["MON_MSG_CPU_ENABLED"])
    end
    OneWoW_GUI:ReloadUI()
end

function MonitorTab:GetTotals()
    return totals
end

function MonitorTab:GetDisplayedList()
    return displayedList
end

function MonitorTab:FormatMemory(value)
    return FormatNumber(value, 1)
end

function MonitorTab:FormatCPU(value)
    return FormatNumber(value, 2)
end

function MonitorTab:FormatPercent(value)
    return FormatNumber(value, 1) .. "%"
end

function MonitorTab:FormatMemoryDelta(value)
    if not value or value == 0 then
        return "0"
    end
    local sign = value > 0 and "+" or "-"
    return sign .. FormatNumber(math.abs(value), 1)
end

function MonitorTab:FormatCPUMs(value)
    return FormatNumber(value or 0, 0)
end

function MonitorTab:FormatAPMs(value)
    return FormatNumber(value or 0, 2)
end

function MonitorTab:FormatAPCount(value)
    return FormatNumber(value or 0, 0)
end

function MonitorTab:GetViewPreset()
    local C = ns.Constants and ns.Constants.MONITOR_PRESET
    local defaultId = C and C.BALANCED or "balanced"
    local db = ns.db.global.monitor
    local id = db.viewPreset or defaultId
    if not C then return id end
    if id ~= C.BALANCED and id ~= C.MEMORY_DIG and id ~= C.CPU_SPIKES and id ~= C.MINIMAL and id ~= C.ENGINE_PROFILER then
        return defaultId
    end
    return id
end

function MonitorTab:SetViewPreset(presetId)
    local db = ns.db.global.monitor
    local Const = ns.Constants
    local C = Const and Const.MONITOR_PRESET
    local DS = Const and Const.MONITOR_PRESET_DEFAULT_SORT
    if not C then return end
    if presetId ~= C.BALANCED and presetId ~= C.MEMORY_DIG and presetId ~= C.CPU_SPIKES and presetId ~= C.MINIMAL and presetId ~= C.ENGINE_PROFILER then
        return
    end
    db.viewPreset = presetId
    if not DS then
        DS = { balanced = -2, memory_dig = -4, cpu_spikes = -6, minimal = -2, engine_profiler = -20 }
    end
    local so = DS[presetId]
    if presetId == C.CPU_SPIKES then
        if GetCVar("scriptProfile") ~= "1" then
            so = -(Const.MONITOR_SORT_AP_SPIKE or 20)
        end
    end
    if so then
        db.sortOrder = so
    end
end

function MonitorTab:UpdateUI()
    local tab = ns.MonitorTabUI
    if not tab then return end
    tab:RefreshList()
end

local pinnedSlots = {}
local pinnedMasterTicker = nil
local GROWTH_SAMPLE_MAX = 30

local function getMaxPinnedPopouts()
    local c = ns.Constants and ns.Constants.MONITOR_MAX_PINNED_POPOUTS
    return (type(c) == "number" and c > 0) and c or 4
end

local function FormatKB(value)
    if not value then return "0 k" end
    return FormatNumber(math.floor(value), 0) .. " k"
end

local function FindAddonIndexByName(name)
    local numAddons = C_AddOns.GetNumAddOns()
    for i = 1, numAddons do
        local addonName = C_AddOns.GetAddOnInfo(i)
        if addonName == name then return i end
    end
    return nil
end

local function ensurePinnedMonitorsArray(db)
    if type(db.pinnedMonitors) ~= "table" then
        db.pinnedMonitors = {}
    end
end

local function findPinnedDbEntry(monitors, addonName)
    if type(monitors) ~= "table" then return nil end
    local list = ns.GetPinnedMonitorEntriesInOrder and ns:GetPinnedMonitorEntriesInOrder(monitors) or {}
    for _, e in ipairs(list) do
        if e.addon == addonName then
            return e
        end
    end
    return nil
end

local function removePinnedDbEntryByAddon(db, addonName)
    local arr = db.pinnedMonitors
    if type(arr) ~= "table" then return end
    local list = ns.GetPinnedMonitorEntriesInOrder and ns:GetPinnedMonitorEntriesInOrder(arr) or {}
    local newArr = {}
    for _, e in ipairs(list) do
        if e.addon ~= addonName then tinsert(newArr, e) end
    end
    db.pinnedMonitors = newArr
end

local function findPinnedSlotByAddon(addonName)
    for i = 1, #pinnedSlots do
        local s = pinnedSlots[i]
        if s.addonName == addonName then
            return s, i
        end
    end
    return nil, nil
end

local function cancelPinnedMasterTickerIfEmpty()
    if #pinnedSlots == 0 and pinnedMasterTicker then
        pinnedMasterTicker:Cancel()
        pinnedMasterTicker = nil
    end
end

local function ensurePinnedMasterTicker()
    if #pinnedSlots == 0 then return end
    if pinnedMasterTicker then return end
    pinnedMasterTicker = C_Timer.NewTicker(1.0, function()
        for i = 1, #pinnedSlots do
            MonitorTab:UpdatePinnedSlot(pinnedSlots[i])
        end
    end)
end

local pinSerial = 0

local function AddPinStat(parent, labelText, y, pad)
    local label = OneWoW_GUI:CreateFS(parent, 12)
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, y)
    label:SetText(labelText)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")
    local value = OneWoW_GUI:CreateFS(parent, 12)
    value:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -pad, y)
    value:SetJustifyH("RIGHT")
    value:SetText("--")
    OneWoW_GUI:BindThemeColor(value, "text", "TEXT_PRIMARY")
    return value, y - 16
end

local function AddGlance(parent, labelText)
    local col = OneWoW_GUI:CreateLayoutFrame(parent)
    local label = OneWoW_GUI:CreateFS(col, 11)
    label:SetPoint("TOPLEFT", col, "TOPLEFT", 0, 0)
    label:SetPoint("TOPRIGHT", col, "TOPRIGHT", 0, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetText(labelText)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")
    local value = OneWoW_GUI:CreateFS(col, 16)
    value:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    value:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("XS"))
    value:SetJustifyH("LEFT")
    value:SetWordWrap(false)
    value:SetText("--")
    OneWoW_GUI:BindThemeColor(value, "text", "TEXT_PRIMARY")
    local labelH = label:GetStringHeight() or 12
    local valueH = value:GetStringHeight() or 16
    return value, col, labelH + OneWoW_GUI:GetSpacing("XS") + valueH
end

local function MakePinBubble(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
        width = 100,
        height = 40,
    })
end

function MonitorTab:CreatePinnedPopupFrame(slot, addonTitle)
    local addonName = slot.addonName
    local dbEntry = slot.dbEntry
    local useCPU = GetCVar("scriptProfile") == "1"
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    pinSerial = pinSerial + 1
    local safeName = (addonName or "pin"):gsub("[^%w]", "")
    if safeName == "" then
        safeName = "pin"
    end

    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_DevTool_Pin" .. safeName .. pinSerial,
        title = addonTitle or addonName,
        width = 320,
        height = 460,
        strata = "HIGH",
        showBrand = true,
        onClose = function()
            if slot._closing then
                return
            end
            slot._closing = true
            MonitorTab:ClosePinnedPopupByAddon(addonName)
        end,
    })
    local popup = result.frame
    local host = result.contentFrame
    slot.live = true
    slot.memHistory = slot.memHistory or {}

    local function savePos()
        local point, _, relPoint, x, y = popup:GetPoint(1)
        if point and dbEntry then
            dbEntry.position = { point = point, relPoint = relPoint, x = x, y = y }
        end
    end
    popup:HookScript("OnDragStop", function(myself)
        myself:SetClampedToScreen(true)
        savePos()
    end)
    result.titleBar:HookScript("OnDragStop", function()
        popup:SetClampedToScreen(true)
        savePos()
    end)

    local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT
    local nowBubble = MakePinBubble(host)
    nowBubble:SetPoint("TOPLEFT", host, "TOPLEFT", pad, -pad)
    nowBubble:SetPoint("TOPRIGHT", host, "TOPRIGHT", -pad, -pad)

    local memValue, memCol, glanceH = AddGlance(nowBubble, L["MON_PIN_MEMORY"])
    local pctValue, pctCol = AddGlance(nowBubble, L["MON_PIN_PCT_MEM"])
    local deltaValue, deltaCol = AddGlance(nowBubble, L["MON_PIN_DELTA_OPEN"])
    local glanceCols = { memCol, pctCol, deltaCol }
    local function LayoutGlance()
        local width = nowBubble:GetWidth() or 0
        if width < 40 then return end
        local inner = width - pad * 2
        local colW = math.max(40, (inner - xs * 2) / 3)
        for i, col in ipairs(glanceCols) do
            col:ClearAllPoints()
            col:SetSize(colW, glanceH)
            col:SetPoint("TOPLEFT", nowBubble, "TOPLEFT", pad + (i - 1) * (colW + xs), -pad)
        end
    end
    nowBubble:HookScript("OnSizeChanged", LayoutGlance)
    nowBubble:SetHeight(pad + glanceH + pad)
    LayoutGlance()

    local liveBubble = MakePinBubble(host)
    liveBubble:SetPoint("TOPLEFT", nowBubble, "BOTTOMLEFT", 0, -pad)
    liveBubble:SetPoint("TOPRIGHT", nowBubble, "BOTTOMRIGHT", 0, -pad)
    local liveBtn = OneWoW_GUI:CreateFitTextButton(liveBubble, {
        text = L["MON_PIN_LIVE"],
        height = btnH,
        toggleable = true,
        onClick = function(myself)
            slot.live = not myself.isActive
            myself:SetActive(slot.live)
        end,
    })
    liveBtn:SetPoint("TOPLEFT", liveBubble, "TOPLEFT", pad, -pad)
    liveBtn:SetActive(true)
    local spark = self:CreateSparkline(liveBubble)
    spark:SetPoint("TOPLEFT", liveBtn, "BOTTOMLEFT", 0, -xs)
    spark:SetPoint("RIGHT", liveBubble, "RIGHT", -pad, 0)
    spark:SetHeight(44)
    liveBubble:SetHeight(pad + btnH + xs + 44 + pad)

    local cpuBubble = MakePinBubble(host)
    cpuBubble:SetPoint("TOPLEFT", liveBubble, "BOTTOMLEFT", 0, -pad)
    cpuBubble:SetPoint("TOPRIGHT", liveBubble, "BOTTOMRIGHT", 0, -pad)
    local cpuNowValue, cpuNowCol, cpuGlanceH = AddGlance(cpuBubble, L["MON_PIN_CPU_NOW"])
    local cpuAvgValue, cpuAvgCol = AddGlance(cpuBubble, L["MON_PIN_CPU_AVG"])
    local cpuPeakGlance, cpuPeakCol = AddGlance(cpuBubble, L["MON_PIN_CPU_PEAK"])
    local cpuCols = { cpuNowCol, cpuAvgCol, cpuPeakCol }
    local function LayoutCpuGlance()
        local width = cpuBubble:GetWidth() or 0
        if width < 40 then return end
        local inner = width - pad * 2
        local colW = math.max(40, (inner - xs * 2) / 3)
        for i, col in ipairs(cpuCols) do
            col:ClearAllPoints()
            col:SetSize(colW, cpuGlanceH)
            col:SetPoint("TOPLEFT", cpuBubble, "TOPLEFT", pad + (i - 1) * (colW + xs), -pad)
        end
    end
    cpuBubble:HookScript("OnSizeChanged", LayoutCpuGlance)
    cpuBubble:SetHeight(pad + cpuGlanceH + pad)
    LayoutCpuGlance()

    local cpuGraph = MakePinBubble(host)
    cpuGraph:SetPoint("TOPLEFT", cpuBubble, "BOTTOMLEFT", 0, -pad)
    cpuGraph:SetPoint("TOPRIGHT", cpuBubble, "BOTTOMRIGHT", 0, -pad)
    local cpuGraphLabel = OneWoW_GUI:CreateFS(cpuGraph, 12)
    cpuGraphLabel:SetPoint("TOPLEFT", cpuGraph, "TOPLEFT", pad, -pad)
    cpuGraphLabel:SetText(L["MON_PIN_CPU_NOW"])
    OneWoW_GUI:BindThemeColor(cpuGraphLabel, "text", "TEXT_MUTED")
    local cpuSpark = self:CreateSparkline(cpuGraph)
    cpuSpark:SetPoint("TOPLEFT", cpuGraphLabel, "BOTTOMLEFT", 0, -xs)
    cpuSpark:SetPoint("RIGHT", cpuGraph, "RIGHT", -pad, 0)
    cpuSpark:SetHeight(44)
    cpuGraph:SetHeight(pad + (cpuGraphLabel:GetStringHeight() or 14) + xs + 44 + pad)
    slot.cpuHistory = slot.cpuHistory or {}

    local detail = MakePinBubble(host)
    detail:SetPoint("TOPLEFT", cpuGraph, "BOTTOMLEFT", 0, -pad)
    detail:SetPoint("TOPRIGHT", cpuGraph, "BOTTOMRIGHT", 0, -pad)
    local y = -pad
    local memTickValue
    memTickValue, y = AddPinStat(detail, L["MON_PIN_MEM_TICK"], y, pad)
    local rateValue
    rateValue, y = AddPinStat(detail, L["MON_PIN_RATE"], y, pad)
    local peakValue
    peakValue, y = AddPinStat(detail, L["MON_PIN_PEAK"], y, pad)
    local minValue
    minValue, y = AddPinStat(detail, L["MON_PIN_MIN"], y, pad)

    local cpuMsValue, cpuSessionValue, cpuRecentValue, cpuPctValue
    if useCPU then
        cpuMsValue, y = AddPinStat(detail, L["MON_PIN_CPU_MS"], y, pad)
        cpuSessionValue, y = AddPinStat(detail, L["MON_PIN_CPU_SESSION"], y, pad)
        cpuRecentValue, y = AddPinStat(detail, L["MON_PIN_CPU_RECENT"], y, pad)
        cpuPctValue, y = AddPinStat(detail, L["MON_PIN_PCT_CPU"], y, pad)
    end

    local apPeakValue
    apPeakValue, y = AddPinStat(detail, L["MON_PIN_AP_PEAK"], y, pad)
    local apSessionValue
    apSessionValue, y = AddPinStat(detail, L["MON_PIN_AP_SESSION"], y, pad)
    local apOver50Value
    apOver50Value, y = AddPinStat(detail, L["MON_PIN_AP_OVER50"], y, pad)
    local apSpikeValue
    apSpikeValue, y = AddPinStat(detail, L["MON_PIN_AP_SPIKE"], y, pad)
    local elapsedValue
    elapsedValue, y = AddPinStat(detail, L["MON_PIN_ELAPSED"], y, pad)
    local samplesValue
    samplesValue, y = AddPinStat(detail, L["MON_PIN_SAMPLES"], y, pad)
    detail:SetHeight(math.abs(y) + pad)

    local apGraph = MakePinBubble(host)
    apGraph:SetPoint("TOPLEFT", detail, "BOTTOMLEFT", 0, -pad)
    apGraph:SetPoint("TOPRIGHT", detail, "BOTTOMRIGHT", 0, -pad)
    local apGraphLabel = OneWoW_GUI:CreateFS(apGraph, 12)
    apGraphLabel:SetPoint("TOPLEFT", apGraph, "TOPLEFT", pad, -pad)
    apGraphLabel:SetText(L["MON_PIN_AP_SPIKE"])
    OneWoW_GUI:BindThemeColor(apGraphLabel, "text", "TEXT_MUTED")
    local apSpark = self:CreateSparkline(apGraph)
    apSpark:SetPoint("TOPLEFT", apGraphLabel, "BOTTOMLEFT", 0, -xs)
    apSpark:SetPoint("RIGHT", apGraph, "RIGHT", -pad, 0)
    apSpark:SetHeight(44)
    apGraph:SetHeight(pad + (apGraphLabel:GetStringHeight() or 14) + xs + 44 + pad)
    slot.apHistory = slot.apHistory or {}

    local reopenCheck = OneWoW_GUI:CreateCheckbox(host, {
        label = L["MON_PIN_REOPEN"],
        checked = dbEntry.reopenOnReload and true or false,
        onClick = function(myself)
            dbEntry.reopenOnReload = myself:GetChecked() and true or false
        end,
    })
    reopenCheck:SetPoint("TOPLEFT", apGraph, "BOTTOMLEFT", pad, -pad)

    local titleH = OneWoW_GUI.Constants.GUI.TITLEBAR_HEIGHT or 36
    local nowH = nowBubble:GetHeight()
    local liveH = liveBubble:GetHeight()
    local cpuH = cpuBubble:GetHeight()
    local cpuGraphH = cpuGraph:GetHeight()
    local detailH = detail:GetHeight()
    local apGraphH = apGraph:GetHeight()
    popup:SetHeight(titleH + pad + nowH + pad + liveH + pad + cpuH + pad + cpuGraphH + pad + detailH + pad + apGraphH + pad + 24 + pad)
    popup:SetWidth(360)

    popup.memValue = memValue
    popup.memTickValue = memTickValue
    popup.deltaValue = deltaValue
    popup.rateValue = rateValue
    popup.peakValue = peakValue
    popup.minValue = minValue
    popup.pctValue = pctValue
    popup.elapsedValue = elapsedValue
    popup.samplesValue = samplesValue
    popup.addonIndex = slot.addonIndex
    popup.cpuMsValue = cpuMsValue
    popup.cpuSessionValue = cpuSessionValue
    popup.cpuRecentValue = cpuRecentValue
    popup.cpuPctValue = cpuPctValue
    popup.apPeakValue = apPeakValue
    popup.apSessionValue = apSessionValue
    popup.apOver50Value = apOver50Value
    popup.apSpikeValue = apSpikeValue
    popup.cpuNowValue = cpuNowValue
    popup.cpuAvgValue = cpuAvgValue
    popup.cpuPeakGlance = cpuPeakGlance
    popup.spark = spark
    popup.cpuSpark = cpuSpark
    popup.apSpark = apSpark
    popup.liveBtn = liveBtn

    local savedPos = dbEntry.position
    if type(savedPos) == "table" and savedPos.point then
        popup:ClearAllPoints()
        popup:SetPoint(savedPos.point, UIParent, savedPos.relPoint, savedPos.x, savedPos.y)
    end

    popup:Show()
    slot.popup = popup
end

function MonitorTab:CreatePinnedPopup(addonName, addonTitle, existingDbEntry)
    local maxPins = getMaxPinnedPopouts()
    local existingSlot = findPinnedSlotByAddon(addonName)
    if existingSlot and existingSlot.popup then
        existingSlot.popup:Show()
        pcall(function()
            if existingSlot.popup.Raise then
                existingSlot.popup:Raise()
            end
        end)
        return
    end

    if #pinnedSlots >= maxPins then
        local msg = L["MON_MSG_PIN_MAX"]
        ns:Print(msg and string.format(msg, maxPins) or ("You can pin up to " .. tostring(maxPins) .. " addon monitors at once."))
        return
    end

    local addonIndex = FindAddonIndexByName(addonName)
    if not addonIndex then return end

    local db = ns.db.global.monitor
    ensurePinnedMonitorsArray(db)

    local dbEntry
    if existingDbEntry then
        if existingDbEntry.addon ~= addonName then return end
        dbEntry = existingDbEntry
    else
        dbEntry = findPinnedDbEntry(db.pinnedMonitors, addonName)
        if not dbEntry then
            dbEntry = { addon = addonName, reopenOnReload = false, position = {} }
            tinsert(db.pinnedMonitors, dbEntry)
        end
    end

    if type(dbEntry.position) ~= "table" then
        dbEntry.position = {}
    end

    UpdateAddOnMemoryUsage()
    local ok, mem = pcall(GetAddOnMemoryUsage, addonIndex)
    mem = (ok and mem) or 0

    local slot = {
        addonName = addonName,
        addonIndex = addonIndex,
        dbEntry = dbEntry,
        baselineMemory = mem,
        peakMemory = mem,
        minMemory = mem,
        startTime = GetTime(),
        sampleCount = 0,
        lastMemory = mem,
        growthSamples = {},
        memHistory = {},
        live = true,
        prevCpu = nil,
        lastCpuWallTime = 0,
        popup = nil,
    }

    self:CreatePinnedPopupFrame(slot, addonTitle)
    tinsert(pinnedSlots, slot)
    ensurePinnedMasterTicker()
    self:UpdatePinnedSlot(slot)
end

function MonitorTab:UpdatePinnedSlot(slot)
    local popup = slot.popup
    if not popup or not popup:IsShown() then return end

    local addonIndex = slot.addonIndex
    if not addonIndex then return end
    if slot.live == false then return end

    local profilingNow = GetCVar("scriptProfile") == "1"

    UpdateAddOnMemoryUsage()
    local ok, mem = pcall(GetAddOnMemoryUsage, addonIndex)
    if not ok then return end
    mem = mem or 0

    local tickMemDelta = mem - slot.lastMemory
    slot.sampleCount = slot.sampleCount + 1

    if mem > slot.peakMemory then slot.peakMemory = mem end
    if mem < slot.minMemory then slot.minMemory = mem end

    slot.lastMemory = mem
    tinsert(slot.growthSamples, tickMemDelta)
    if #slot.growthSamples > GROWTH_SAMPLE_MAX then
        tremove(slot.growthSamples, 1)
    end

    local totalMem = 0
    local numAddons = C_AddOns.GetNumAddOns()
    for i = 1, numAddons do
        if C_AddOns.IsAddOnLoaded(i) then
            local mok, m = pcall(GetAddOnMemoryUsage, i)
            if mok and m then totalMem = totalMem + m end
        end
    end

    popup.memValue:SetText(FormatKB(mem))
    slot.memHistory = slot.memHistory or {}
    tinsert(slot.memHistory, tickMemDelta)
    if #slot.memHistory > 60 then
        tremove(slot.memHistory, 1)
    end
    if popup.spark then
        popup.spark:SetSamples(slot.memHistory)
    end

    popup.memTickValue:SetText(self:FormatMemoryDelta(tickMemDelta))
    do
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        if tickMemDelta > 10 then
            r, g, b = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_DISABLED")
        elseif tickMemDelta > 2 then
            r, g, b = OneWoW_GUI:GetThemeColor("TEXT_WARNING")
        elseif tickMemDelta < -2 then
            r, g, b = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED")
        end
        popup.memTickValue:SetTextColor(r, g, b, 1)
    end

    local delta = mem - slot.baselineMemory
    local deltaStr = FormatKB(math.abs(delta))
    if delta >= 0 then
        deltaStr = "+" .. deltaStr
        if delta > 100 then
            popup.deltaValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_DISABLED"))
        elseif delta > 50 then
            popup.deltaValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_WARNING"))
        else
            popup.deltaValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
        end
    else
        deltaStr = "-" .. deltaStr
        popup.deltaValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
    end
    popup.deltaValue:SetText(deltaStr)

    local avgRate = 0
    if #slot.growthSamples > 0 then
        local sum = 0
        for _, v in ipairs(slot.growthSamples) do sum = sum + v end
        avgRate = sum / #slot.growthSamples
    end
    local rateStr = FormatNumber(math.abs(avgRate), 1) .. " k/s"
    if avgRate >= 0 then
        rateStr = "+" .. rateStr
    else
        rateStr = "-" .. rateStr
    end
    if avgRate > 5 then
        popup.rateValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_DISABLED"))
    elseif avgRate > 1 then
        popup.rateValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_WARNING"))
    else
        popup.rateValue:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
    end
    popup.rateValue:SetText(rateStr)

    popup.peakValue:SetText(FormatKB(slot.peakMemory))
    popup.minValue:SetText(FormatKB(slot.minMemory))

    local pct = totalMem > 0 and (mem / totalMem * 100) or 0
    popup.pctValue:SetText(FormatNumber(pct, 1) .. "%")

    if profilingNow and popup.cpuMsValue then
        UpdateAddOnCPUUsage()
        local cpuOk, cpuVal = pcall(GetAddOnCPUUsage, addonIndex)
        cpuVal = (cpuOk and cpuVal) or 0
        local totalCpu = 0
        for i = 1, numAddons do
            if C_AddOns.IsAddOnLoaded(i) then
                local cok, c = pcall(GetAddOnCPUUsage, i)
                if cok and c then totalCpu = totalCpu + c end
            end
        end
        local sessDur = GetTime() - totals.startTime
        local cpuSess = sessDur > 0 and (cpuVal / sessDur) or 0
        local nowT = GetTime()
        local wall = (slot.lastCpuWallTime > 0) and (nowT - slot.lastCpuWallTime) or 0
        local cpuRec = 0
        if wall > 0 and slot.prevCpu ~= nil then
            cpuRec = (cpuVal - slot.prevCpu) / wall
        end
        popup.cpuMsValue:SetText(self:FormatCPUMs(cpuVal))
        popup.cpuSessionValue:SetText(self:FormatCPU(cpuSess))
        popup.cpuRecentValue:SetText(self:FormatCPU(cpuRec))
        popup.cpuPctValue:SetText(FormatNumber(totalCpu > 0 and (cpuVal / totalCpu * 100) or 0, 1) .. "%")
        slot.prevCpu = cpuVal
        slot.lastCpuWallTime = nowT
    end

    do
        local apm = self:GetProfilerMetricsForAddon(slot.addonName)
        local recentMs = 0
        local spikeNow = 0
        if apm then
            recentMs = apm.apRecentAvgMs or 0
            spikeNow = apm.apSpikeScore or 0
            popup.cpuNowValue:SetText(self:FormatAPMs(recentMs))
            popup.cpuAvgValue:SetText(self:FormatAPMs(apm.apSessionAvgMs))
            popup.cpuPeakGlance:SetText(self:FormatAPMs(apm.apPeakMs))
            popup.apPeakValue:SetText(self:FormatAPMs(apm.apPeakMs))
            popup.apSessionValue:SetText(self:FormatAPMs(apm.apSessionAvgMs))
            popup.apOver50Value:SetText(self:FormatAPCount(apm.apOver50))
            popup.apSpikeValue:SetText(self:FormatAPCount(spikeNow))
        else
            popup.cpuNowValue:SetText("--")
            popup.cpuAvgValue:SetText("--")
            popup.cpuPeakGlance:SetText("--")
            popup.apPeakValue:SetText("--")
            popup.apSessionValue:SetText("--")
            popup.apOver50Value:SetText("--")
            popup.apSpikeValue:SetText("--")
        end
        slot.cpuHistory = slot.cpuHistory or {}
        tinsert(slot.cpuHistory, recentMs)
        if #slot.cpuHistory > 60 then
            tremove(slot.cpuHistory, 1)
        end
        if popup.cpuSpark then
            popup.cpuSpark:SetSamples(slot.cpuHistory)
        end
        local spikeDelta = spikeNow - (slot.lastSpike or spikeNow)
        slot.lastSpike = spikeNow
        slot.apHistory = slot.apHistory or {}
        tinsert(slot.apHistory, spikeDelta > 0 and spikeDelta or 0)
        if #slot.apHistory > 60 then
            tremove(slot.apHistory, 1)
        end
        if popup.apSpark then
            popup.apSpark:SetSamples(slot.apHistory)
        end
    end

    local elapsed = GetTime() - slot.startTime
    local mins = math.floor(elapsed / 60)
    local secs = math.floor(elapsed % 60)
    popup.elapsedValue:SetText(string.format("%dm %02ds", mins, secs))

    popup.samplesValue:SetText(tostring(slot.sampleCount))
end

function MonitorTab:ClosePinnedPopupByAddon(addonName)
    local _, idx = findPinnedSlotByAddon(addonName)
    if not idx then return end

    local slot = pinnedSlots[idx]
    tremove(pinnedSlots, idx)

    local db = ns.db.global.monitor
    if slot.dbEntry and not slot.dbEntry.reopenOnReload then
        removePinnedDbEntryByAddon(db, addonName)
    end

    if slot.popup then
        OneWoW_GUI:UnbindThemeSubtree(slot.popup)
        slot.popup:Hide()
        slot.popup = nil
    end

    cancelPinnedMasterTickerIfEmpty()
end

function MonitorTab:CloseAllPinnedPopouts()
    local names = {}
    for i = 1, #pinnedSlots do
        names[#names + 1] = pinnedSlots[i].addonName
    end
    for i = 1, #names do
        self:ClosePinnedPopupByAddon(names[i])
    end
end

function MonitorTab:GetPinnedPopup()
    local s = pinnedSlots[1]
    return s and s.popup or nil
end

function MonitorTab:GetPinnedAddonName()
    local s = pinnedSlots[1]
    return s and s.addonName or nil
end

function MonitorTab:RestorePinnedMonitorsPending()
    local db = ns.db.global.monitor
    if type(db.pinnedMonitors) ~= "table" then return end
    local list = ns.GetPinnedMonitorEntriesInOrder and ns:GetPinnedMonitorEntriesInOrder(db.pinnedMonitors) or {}
    for _, entry in ipairs(list) do
        if entry.reopenOnReload and type(entry.addon) == "string" and entry.addon ~= "" then
            local existing = select(1, findPinnedSlotByAddon(entry.addon))
            if not (existing and existing.popup) then
                local addonIndex = FindAddonIndexByName(entry.addon)
                if addonIndex and C_AddOns.IsAddOnLoaded(addonIndex) then
                    local _, title = C_AddOns.GetAddOnInfo(addonIndex)
                    local displayTitle = StripColorCodes(title or entry.addon)
                    self:CreatePinnedPopup(entry.addon, displayTitle, entry)
                end
            end
        end
    end
end

function MonitorTab:RestorePinnedMonitors()
    self:RestorePinnedMonitorsPending()
end
