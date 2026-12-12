local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_SIMPLE = OneWoW_GUI.Constants.BACKDROP_SIMPLE
local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

local function BindHeaderTooltip(btn, titleKey, bodyKey)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(L[titleKey], r, g, b)
        GameTooltip:AddLine(L[bodyKey], r, g, b, true)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", GameTooltip_Hide)
end

local function CreateTotalsBarSegment(parent, tooltipTitleKey, tooltipBodyKey)
    local seg = OneWoW_GUI:CreateLayoutFrame(parent)
    seg:SetHeight(22)
    seg:EnableMouse(true)
    local fs = OneWoW_GUI:CreateFS(seg, 12)
    fs:SetPoint("LEFT", seg, "LEFT", 0, 0)
    fs:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    seg.fs = fs
    if tooltipTitleKey and tooltipBodyKey then
        seg:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(L[tooltipTitleKey], r, g, b)
            GameTooltip:AddLine(L[tooltipBodyKey], r, g, b, true)
            GameTooltip:Show()
        end)
        seg:SetScript("OnLeave", GameTooltip_Hide)
    end
    return seg
end

local function LayoutTotalsSegments(parent, segments, gap, topInset)
    topInset = topInset or -2
    local prev = nil
    for _, seg in ipairs(segments) do
        if seg:IsShown() then
            local w = seg.fs:GetStringWidth()
            if not w or w < 4 then w = 4 end
            seg:SetWidth(w)
            seg:ClearAllPoints()
            if prev then
                seg:SetPoint("TOPLEFT", prev, "TOPRIGHT", gap, 0)
            else
                seg:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, topInset)
            end
            prev = seg
        end
    end
end

function ns.UI:CreateMonitorTab(parent)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT
    local DoUpdate

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local Monitor = ns.MonitorTab
    local C = ns.Constants
    local MP = C.MONITOR_PRESET
    local MS = {
        NAME = C.MONITOR_SORT_NAME,
        MEMORY = C.MONITOR_SORT_MEMORY,
        CPU_SESSION = C.MONITOR_SORT_CPU_SESSION,
        MEM_DELTA = C.MONITOR_SORT_MEM_DELTA,
        MEM_PEAK = C.MONITOR_SORT_MEM_PEAK,
        CPU_RECENT = C.MONITOR_SORT_CPU_RECENT,
        CPU_MS = C.MONITOR_SORT_CPU_MS,
        MEM_PCT = C.MONITOR_SORT_MEM_PCT,
        CPU_PCT = C.MONITOR_SORT_CPU_PCT,
        AP_SESSION = C.MONITOR_SORT_AP_SESSION,
        AP_RECENT = C.MONITOR_SORT_AP_RECENT,
        AP_PEAK = C.MONITOR_SORT_AP_PEAK,
        AP_OVER1 = C.MONITOR_SORT_AP_OVER1,
        AP_OVER5 = C.MONITOR_SORT_AP_OVER5,
        AP_OVER10 = C.MONITOR_SORT_AP_OVER10,
        AP_OVER50 = C.MONITOR_SORT_AP_OVER50,
        AP_OVER100 = C.MONITOR_SORT_AP_OVER100,
        AP_OVER500 = C.MONITOR_SORT_AP_OVER500,
        AP_OVER1000 = C.MONITOR_SORT_AP_OVER1000,
        AP_SPIKE = C.MONITOR_SORT_AP_SPIKE,
    }

    Monitor:Initialize()

    local DUm = C.DEVTOOL_UI
    local ROW_HEIGHT = DUm.MONITOR_LIST_ROW_HEIGHT
    local MAX_ROWS = DUm.MONITOR_MAX_ROWS

    local W_MEM = 76
    local W_MEMD = 64
    local W_PEAK = 76
    local W_PCT = 50
    local W_CPU = 78
    local W_CPUMS = 56
    local W_AP_N = DUm.MONITOR_COL_AP_NARROW
    local W_AP_M = DUm.MONITOR_COL_AP_MED
    local W_AP_S = 52

    local playBtn
    local stopBtn
    local function SyncTransport()
        local on = Monitor and Monitor:IsMonitoring()
        if playBtn then
            playBtn:SetActive(on and true or false)
        end
        if stopBtn then
            if on then
                stopBtn:Enable()
            else
                stopBtn:SetActive(false)
                stopBtn:Disable()
            end
        end
    end

    playBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["MON_BTN_PLAY"],
        height = btnH,
        toggleable = true,
        onClick = function()
            if not Monitor then return end
            if not Monitor:IsMonitoring() then
                Monitor:StartMonitoring()
                DoUpdate()
            end
            SyncTransport()
        end,
    })
    playBtn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)

    stopBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["STOP"],
        height = btnH,
        onClick = function()
            if not Monitor then return end
            if Monitor:IsMonitoring() then
                Monitor:StopMonitoring()
            end
            SyncTransport()
        end,
    })
    stopBtn:SetPoint("LEFT", playBtn, "RIGHT", xs, 0)
    stopBtn:SetActive(false)
    stopBtn:Disable()

    local updateBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = UPDATE,
        height = btnH,
        onClick = function()
            DoUpdate()
        end,
    })
    updateBtn:SetPoint("LEFT", stopBtn, "RIGHT", xs, 0)

    local resetBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = RESET,
        height = btnH,
        onClick = function()
            if not tab._resetConfirm then
                tab._resetConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_DevTool_ResetMonitor",
                    title = L["ADDON_TITLE"],
                    message = L["DEVTOOL_CONFIRM_RESET_MONITOR"],
                    buttons = {
                        {
                            text = RESET,
                            danger = true,
                            onClick = function(d)
                                d:Hide()
                                if Monitor then
                                    Monitor:Reset()
                                    DoUpdate()
                                    ns:Print(L["MON_MSG_RESET"])
                                end
                            end,
                        },
                        { text = CANCEL, onClick = function(d) d:Hide() end },
                    },
                })
            end
            tab._resetConfirm.frame:Show()
        end,
    })
    resetBtn:SetPoint("LEFT", updateBtn, "RIGHT", xs, 0)

    local cpuCheck
    local function RevertCpuCheck()
        if cpuCheck and Monitor then
            cpuCheck:SetChecked(Monitor:IsCPUProfilingEnabled())
        end
    end
    cpuCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["MON_LABEL_CPU_PROFILING"],
        onClick = function()
            if not Monitor then return end
            if not tab._cpuConfirm then
                tab._cpuConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_DevTool_CPUReload",
                    title = L["ADDON_TITLE"],
                    message = L["MON_CPU_RELOAD_CONFIRM"],
                    onClose = RevertCpuCheck,
                    buttons = {
                        {
                            text = YES,
                            onClick = function(dialog)
                                Monitor:ToggleCPUProfiling()
                                dialog:Hide()
                            end,
                        },
                        {
                            text = NO,
                            onClick = function(dialog)
                                RevertCpuCheck()
                                dialog:Hide()
                            end,
                        },
                    },
                })
            end
            tab._cpuConfirm.frame:Show()
        end,
    })
    cpuCheck:SetPoint("LEFT", resetBtn, "RIGHT", pad, 0)
    cpuCheck:SetChecked(Monitor and Monitor:IsCPUProfilingEnabled() or false)

    local showOnLoadCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["MON_LABEL_SHOW_ON_LOAD"],
        checked = ns.db.global.monitor.showOnLoad,
        onClick = function(myself)
            ns.db.global.monitor.showOnLoad = myself:GetChecked() and true or false
        end,
    })
    showOnLoadCheck:SetPoint("LEFT", cpuCheck.label, "RIGHT", pad, 0)

    local enabledOnly = ns.db.global.monitor.showEnabledOnly
    if enabledOnly == nil then
        enabledOnly = true
    end
    local showEnabledCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["MON_LABEL_SHOW_ENABLED"],
        checked = enabledOnly,
        onClick = function(myself)
            ns.db.global.monitor.showEnabledOnly = myself:GetChecked() and true or false
            if Monitor then
                Monitor:RefreshDisplayedList()
            end
        end,
    })
    showEnabledCheck:SetPoint("LEFT", showOnLoadCheck.label, "RIGHT", pad, 0)

    local filterLabel = OneWoW_GUI:CreateFS(tab, 12)
    filterLabel:SetPoint("TOPLEFT", playBtn, "BOTTOMLEFT", 0, -pad)
    filterLabel:SetText(L["FILTER"])
    OneWoW_GUI:BindThemeColor(filterLabel, "text", "TEXT_PRIMARY")

    local filterBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 150,
        height = btnH,
        placeholderText = L["FILTER"],
        onTextChanged = function(text)
            if Monitor then
                Monitor:SetFilter(text)
                Monitor:RefreshDisplayedList()
            end
        end,
    })
    filterBox:SetPoint("LEFT", filterLabel, "RIGHT", xs, 0)

    local function PresetDisplayName(id)
        if id == MP.BALANCED then return L["MON_PRESET_BALANCED"] end
        if id == MP.MEMORY_DIG then return L["MON_PRESET_MEMORY_DIG"] end
        if id == MP.CPU_SPIKES then return L["MON_PRESET_CPU_SPIKES"] end
        if id == MP.MINIMAL then return L["MON_PRESET_MINIMAL"] end
        if id == MP.ENGINE_PROFILER then return L["MON_PRESET_ENGINE_PROFILER"] end
        return L["MON_PRESET_BALANCED"]
    end

    local UpdateViewButtonLabel
    local viewBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = "",
        height = btnH,
        onClick = function()
            if not Monitor then return end
            MenuUtil.CreateContextMenu(viewBtn, function(_, rootDescription)
                rootDescription:CreateTitle(L["MON_VIEW_MENU_TITLE"])
                rootDescription:CreateButton(L["MON_PRESET_BALANCED"], function()
                    Monitor:SetViewPreset(MP.BALANCED)
                    UpdateViewButtonLabel()
                    tab:ApplyMonitorColumnLayout()
                    Monitor:RefreshDisplayedList()
                end)
                rootDescription:CreateButton(L["MON_PRESET_MEMORY_DIG"], function()
                    Monitor:SetViewPreset(MP.MEMORY_DIG)
                    UpdateViewButtonLabel()
                    tab:ApplyMonitorColumnLayout()
                    Monitor:RefreshDisplayedList()
                end)
                rootDescription:CreateButton(L["MON_PRESET_CPU_SPIKES"], function()
                    Monitor:SetViewPreset(MP.CPU_SPIKES)
                    UpdateViewButtonLabel()
                    tab:ApplyMonitorColumnLayout()
                    Monitor:RefreshDisplayedList()
                end)
                rootDescription:CreateButton(L["MON_PRESET_MINIMAL"], function()
                    Monitor:SetViewPreset(MP.MINIMAL)
                    UpdateViewButtonLabel()
                    tab:ApplyMonitorColumnLayout()
                    Monitor:RefreshDisplayedList()
                end)
                rootDescription:CreateButton(L["MON_PRESET_ENGINE_PROFILER"], function()
                    Monitor:SetViewPreset(MP.ENGINE_PROFILER)
                    UpdateViewButtonLabel()
                    tab:ApplyMonitorColumnLayout()
                    Monitor:RefreshDisplayedList()
                end)
            end)
        end,
    })
    viewBtn:SetPoint("LEFT", filterBox, "RIGHT", pad, 0)

    UpdateViewButtonLabel = function()
        if not Monitor then return end
        local id = Monitor:GetViewPreset()
        local fmt = L["MON_VIEW_BUTTON"]
        viewBtn:SetFitText((fmt):gsub("%%s", PresetDisplayName(id)))
    end
    UpdateViewButtonLabel()

    local graphH = 52
    local graphHost = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = graphH,
    })
    graphHost:ClearAllPoints()
    graphHost:SetPoint("TOPLEFT", filterLabel, "BOTTOMLEFT", 0, -pad)
    graphHost:SetPoint("RIGHT", tab, "RIGHT", -pad, 0)
    graphHost:SetHeight(graphH)
    local graphLabel = OneWoW_GUI:CreateFS(graphHost, 12)
    graphLabel:SetPoint("TOPLEFT", graphHost, "TOPLEFT", pad, -xs)
    graphLabel:SetText(L["MON_GRAPH_MEMORY"])
    OneWoW_GUI:BindThemeColor(graphLabel, "text", "TEXT_MUTED")
    local sessionSpark = Monitor:CreateSparkline(graphHost)
    sessionSpark:SetPoint("TOPLEFT", graphLabel, "BOTTOMLEFT", 0, -2)
    sessionSpark:SetPoint("BOTTOMRIGHT", graphHost, "BOTTOMRIGHT", -pad, xs)
    tab.sessionSpark = sessionSpark

    local headerFrame = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_SIMPLE,
        bgColor = "BG_TERTIARY",
        width = 100,
        height = btnH,
    })
    headerFrame:ClearAllPoints()
    headerFrame:SetPoint("TOPLEFT", playBtn, "BOTTOMLEFT", barW, -(pad + btnH + pad))
    headerFrame:SetHeight(btnH)

    local function MakeHeader(headerParent, text, sortCol, titleKey, bodyKey, justifyH)
        justifyH = justifyH or "CENTER"
        local h = OneWoW_GUI:CreateChromeButton(headerParent, {
            chrome = false,
            height = btnH,
            onClick = function()
                if Monitor then Monitor:ToggleSort(sortCol); Monitor:RefreshDisplayedList() end
            end,
        })
        h.text = OneWoW_GUI:CreateFS(h, 12)
        h.text:SetPoint("TOPLEFT", h, "TOPLEFT", 2, 0)
        h.text:SetPoint("BOTTOMRIGHT", h, "BOTTOMRIGHT", -2, 0)
        h.text:SetJustifyH(justifyH)
        h.text:SetJustifyV("MIDDLE")
        h.text:SetWordWrap(false)
        h.text:SetText(text)
        OneWoW_GUI:BindThemeColor(h.text, "text", "ACCENT_PRIMARY")
        h.sortCol = sortCol
        if titleKey and bodyKey then
            BindHeaderTooltip(h, titleKey, bodyKey)
        end
        return h
    end

    local nameHeader = MakeHeader(headerFrame, L["MON_HEADER_NAME"], MS.NAME, "MON_TT_NAME_TITLE", "MON_TT_NAME_BODY", "LEFT")

    local memHeader = MakeHeader(headerFrame, L["MON_HEADER_MEMORY"], MS.MEMORY, "MON_TT_MEMORY_TITLE", "MON_TT_MEMORY_BODY", "RIGHT")
    local memDeltaHeader = MakeHeader(headerFrame, L["MON_HEADER_MEM_DELTA"], MS.MEM_DELTA, "MON_TT_MEM_DELTA_TITLE", "MON_TT_MEM_DELTA_BODY", "RIGHT")
    local memPeakHeader = MakeHeader(headerFrame, L["MON_PIN_PEAK"], MS.MEM_PEAK, "MON_TT_MEM_PEAK_TITLE", "MON_TT_MEM_PEAK_BODY", "RIGHT")
    local memPctHeader = MakeHeader(headerFrame, L["MON_PIN_PCT_MEM"], MS.MEM_PCT, "MON_TT_MEM_PCT_TITLE", "MON_TT_MEM_PCT_BODY", "RIGHT")
    local cpuSessionHeader = MakeHeader(headerFrame, L["MON_HEADER_CPU_SESSION"], MS.CPU_SESSION, "MON_TT_CPU_SESSION_TITLE", "MON_TT_CPU_SESSION_BODY", "RIGHT")
    local cpuRecentHeader = MakeHeader(headerFrame, L["MON_HEADER_CPU_RECENT"], MS.CPU_RECENT, "MON_TT_CPU_RECENT_TITLE", "MON_TT_CPU_RECENT_BODY", "RIGHT")
    local cpuMsHeader = MakeHeader(headerFrame, L["MON_HEADER_CPU_MS"], MS.CPU_MS, "MON_TT_CPU_MS_TITLE", "MON_TT_CPU_MS_BODY", "RIGHT")
    local cpuPctHeader = MakeHeader(headerFrame, L["MON_HEADER_CPU_PCT"], MS.CPU_PCT, "MON_TT_CPU_PCT_TITLE", "MON_TT_CPU_PCT_BODY", "RIGHT")

    local apSessionHeader = MakeHeader(headerFrame, L["MON_HEADER_AP_SESSION"], MS.AP_SESSION, "MON_TT_AP_SESSION_TITLE", "MON_TT_AP_SESSION_BODY", "RIGHT")
    local apRecentHeader = MakeHeader(headerFrame, L["MON_HEADER_AP_RECENT"], MS.AP_RECENT, "MON_TT_AP_RECENT_TITLE", "MON_TT_AP_RECENT_BODY", "RIGHT")
    local apPeakHeader = MakeHeader(headerFrame, L["MON_HEADER_AP_PEAK"], MS.AP_PEAK, "MON_TT_AP_PEAK_TITLE", "MON_TT_AP_PEAK_BODY", "RIGHT")
    local apOver1Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER1"], MS.AP_OVER1, "MON_TT_AP_OVER1_TITLE", "MON_TT_AP_OVER1_BODY", "RIGHT")
    local apOver5Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER5"], MS.AP_OVER5, "MON_TT_AP_OVER5_TITLE", "MON_TT_AP_OVER5_BODY", "RIGHT")
    local apOver10Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER10"], MS.AP_OVER10, "MON_TT_AP_OVER10_TITLE", "MON_TT_AP_OVER10_BODY", "RIGHT")
    local apOver50Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER50"], MS.AP_OVER50, "MON_TT_AP_OVER50_TITLE", "MON_TT_AP_OVER50_BODY", "RIGHT")
    local apOver100Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER100"], MS.AP_OVER100, "MON_TT_AP_OVER100_TITLE", "MON_TT_AP_OVER100_BODY", "RIGHT")
    local apOver500Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER500"], MS.AP_OVER500, "MON_TT_AP_OVER500_TITLE", "MON_TT_AP_OVER500_BODY", "RIGHT")
    local apOver1000Header = MakeHeader(headerFrame, L["MON_HEADER_AP_OVER1000"], MS.AP_OVER1000, "MON_TT_AP_OVER1000_TITLE", "MON_TT_AP_OVER1000_BODY", "RIGHT")
    local apSpikeHeader = MakeHeader(headerFrame, L["MON_HEADER_AP_SPIKE"], MS.AP_SPIKE, "MON_TT_AP_SPIKE_TITLE", "MON_TT_AP_SPIKE_BODY", "RIGHT")

    local allHeaders = {
        memHeader, memDeltaHeader, memPeakHeader, memPctHeader,
        cpuSessionHeader, cpuRecentHeader, cpuMsHeader, cpuPctHeader,
        apSessionHeader, apRecentHeader, apPeakHeader,
        apOver1Header, apOver5Header, apOver10Header, apOver50Header, apOver100Header, apOver500Header, apOver1000Header,
        apSpikeHeader,
    }

    function tab:ApplyMonitorColumnLayout()
        if not Monitor then return end
        local hasCPU = Monitor:IsCPUProfilingEnabled()
        local hasProfiler = Monitor:ProfilerEnabled()
        local preset = Monitor:GetViewPreset()
        for _, h in ipairs(allHeaders) do
            h:Hide()
        end

        local showMem = true
        local showMemD = false
        local showMemP = false
        local showMemPct = true
        local showCpuS = false
        local showCpuR = false
        local showCpuMs = false
        local showCpuPct = false
        local showApSession = false
        local showApRecent = false
        local showApPeak = false
        local showAp1 = false
        local showAp5 = false
        local showAp10 = false
        local showAp50 = false
        local showAp100 = false
        local showAp500 = false
        local showAp1000 = false
        local showApSpike = false

        if preset == MP.ENGINE_PROFILER then
            showMem = false
            showMemPct = false
            showApSession = true
            showApRecent = true
            showApPeak = true
            showAp1 = true
            showAp5 = true
            showAp10 = true
            showAp50 = true
            showAp100 = true
            showAp500 = true
            showAp1000 = true
            showApSpike = true
        elseif preset == MP.CPU_SPIKES then
            if hasCPU then
                showMem = false
                showMemPct = false
                showCpuS = true
                showCpuR = true
                showCpuMs = true
                showCpuPct = true
                if hasProfiler then
                    showApPeak = true
                    showAp50 = true
                    showApSpike = true
                end
            elseif hasProfiler then
                showMem = false
                showMemPct = false
                showApPeak = true
                showAp50 = true
                showApSpike = true
            else
                showMemD = false
                showMemP = false
                showMemPct = true
            end
        elseif preset == MP.MEMORY_DIG then
            showMemD = true
            showMemP = true
            showMemPct = true
        elseif preset == MP.MINIMAL then
            showMemD = false
            showMemP = false
            showMemPct = true
        else
            showCpuS = hasCPU
            showCpuPct = hasCPU
        end

        local used = 0
        local colGap = 5

        local function attach(h, w)
            h:ClearAllPoints()
            h:SetWidth(w)
            h:SetPoint("RIGHT", headerFrame, "RIGHT", -used, 0)
            h:SetPoint("TOP", headerFrame, "TOP", 0, 0)
            h:SetPoint("BOTTOM", headerFrame, "BOTTOM", 0, 0)
            used = used + w + colGap
            h:Show()
        end

        if showApSpike then attach(apSpikeHeader, W_AP_S) end
        if showAp1000 then attach(apOver1000Header, W_AP_N) end
        if showAp500 then attach(apOver500Header, W_AP_N) end
        if showAp100 then attach(apOver100Header, W_AP_N) end
        if showAp50 then attach(apOver50Header, W_AP_N) end
        if showAp10 then attach(apOver10Header, W_AP_N) end
        if showAp5 then attach(apOver5Header, W_AP_N) end
        if showAp1 then attach(apOver1Header, W_AP_N) end
        if showApPeak then attach(apPeakHeader, W_AP_M) end
        if showApRecent then attach(apRecentHeader, W_AP_M) end
        if showApSession then attach(apSessionHeader, W_AP_M) end
        if showCpuPct then attach(cpuPctHeader, W_PCT) end
        if showCpuMs then attach(cpuMsHeader, W_CPUMS) end
        if showCpuR then attach(cpuRecentHeader, W_CPU) end
        if showCpuS then attach(cpuSessionHeader, W_CPU) end
        if showMemPct then attach(memPctHeader, W_PCT) end
        if showMemP then attach(memPeakHeader, W_PEAK) end
        if showMemD then attach(memDeltaHeader, W_MEMD) end
        if showMem then attach(memHeader, W_MEM) end

        nameHeader:ClearAllPoints()
        nameHeader:SetPoint("LEFT", headerFrame, "LEFT", 24, 0)
        nameHeader:SetWidth(math.max(40, (headerFrame:GetWidth() or 0) - 24 - used))
        nameHeader:Show()

        for i = 1, MAX_ROWS do
            local row = tab.rows[i]
            if not row then break end
            row.memText:Hide()
            row.memDeltaText:Hide()
            row.memPeakText:Hide()
            row.memPctText:Hide()
            row.cpuSessionText:Hide()
            row.cpuRecentText:Hide()
            row.cpuMsText:Hide()
            row.cpuPctText:Hide()
            row.apSessionText:Hide()
            row.apRecentText:Hide()
            row.apPeakText:Hide()
            row.apOver1Text:Hide()
            row.apOver5Text:Hide()
            row.apOver10Text:Hide()
            row.apOver50Text:Hide()
            row.apOver100Text:Hide()
            row.apOver500Text:Hide()
            row.apOver1000Text:Hide()
            row.apSpikeText:Hide()
            local usedRight = 0
            local function rattach(fs, w)
                fs:ClearAllPoints()
                fs:SetWidth(w)
                fs:SetPoint("RIGHT", row, "RIGHT", -usedRight, 0)
                usedRight = usedRight + w + colGap
                fs:Show()
            end
            if showApSpike then rattach(row.apSpikeText, W_AP_S) end
            if showAp1000 then rattach(row.apOver1000Text, W_AP_N) end
            if showAp500 then rattach(row.apOver500Text, W_AP_N) end
            if showAp100 then rattach(row.apOver100Text, W_AP_N) end
            if showAp50 then rattach(row.apOver50Text, W_AP_N) end
            if showAp10 then rattach(row.apOver10Text, W_AP_N) end
            if showAp5 then rattach(row.apOver5Text, W_AP_N) end
            if showAp1 then rattach(row.apOver1Text, W_AP_N) end
            if showApPeak then rattach(row.apPeakText, W_AP_M) end
            if showApRecent then rattach(row.apRecentText, W_AP_M) end
            if showApSession then rattach(row.apSessionText, W_AP_M) end
            if showCpuPct then rattach(row.cpuPctText, W_PCT) end
            if showCpuMs then rattach(row.cpuMsText, W_CPUMS) end
            if showCpuR then rattach(row.cpuRecentText, W_CPU) end
            if showCpuS then rattach(row.cpuSessionText, W_CPU) end
            if showMemPct then rattach(row.memPctText, W_PCT) end
            if showMemP then rattach(row.memPeakText, W_PEAK) end
            if showMemD then rattach(row.memDeltaText, W_MEMD) end
            if showMem then rattach(row.memText, W_MEM) end
            local rowW = row:GetWidth() or 0
            if rowW < 40 and tab.listContent then
                rowW = tab.listContent:GetWidth() or 0
            end
            row.nameText:ClearAllPoints()
            row.nameText:SetPoint("LEFT", row, "LEFT", 24, 0)
            row.nameText:SetWidth(math.max(40, rowW - 24 - usedRight))
            row.nameText:SetWordWrap(false)
        end
    end

    local listPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    listPanel:ClearAllPoints()
    listPanel:SetPoint("TOPLEFT", graphHost, "BOTTOMLEFT", 0, -pad)
    listPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad + btnH + pad)

    local listScroll, listContent = OneWoW_GUI:CreateScrollFrame(listPanel, {})
    tab.listContent = listContent
    listScroll:ClearAllPoints()
    listScroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", barW, 0)
    listScroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", 0, 0)

    local function SyncMonitorHeaderToList()
        local h = tab.rowHeight or btnH
        headerFrame:ClearAllPoints()
        headerFrame:SetPoint("TOPLEFT", graphHost, "BOTTOMLEFT", barW, -pad)
        headerFrame:SetPoint("RIGHT", graphHost, "RIGHT", -barW, 0)
        headerFrame:SetHeight(h)
        listPanel:ClearAllPoints()
        listPanel:SetPoint("TOPLEFT", headerFrame, "BOTTOMLEFT", -barW, 0)
        listPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad + btnH + pad)
    end

    listScroll:HookScript("OnSizeChanged", function(_, w)
        listContent:SetWidth(w)
        tab:ApplyMonitorColumnLayout()
    end)

    SyncMonitorHeaderToList()

    tab.rows = {}
    for i = 1, MAX_ROWS do
        local row = OneWoW_GUI:CreateChromeButton(listContent, {
            chrome = false,
            height = ROW_HEIGHT,
            clicks = { "LeftButtonUp", "RightButtonUp" },
        })
        row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(i - 1) * ROW_HEIGHT)
        row:SetPoint("RIGHT", listContent, "RIGHT", -barW, 0)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(16, 16)
        row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
        OneWoW_GUI:HandleButton(row, {
        onEnter = function(myself)
            local info = myself.addonInfo
            if not info then return end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            GameTooltip:SetText(info.title or info.name or "", r, g, b)
            if info.version and info.version ~= "" then
                GameTooltip:AddLine(info.version, mr, mg, mb)
            end
            if info.notes and info.notes ~= "" then
                GameTooltip:AddLine(info.notes, r, g, b, true)
            end
            if info.loaded then
                GameTooltip:AddLine(L["MON_TIP_RUNNING"], r, g, b)
                if Monitor then
                    GameTooltip:AddLine((L["MON_HEADER_MEMORY"]) .. " " .. Monitor:FormatMemory(info.memory) .. " " .. (L["MON_UNIT_K"]), mr, mg, mb)
                    GameTooltip:AddLine((L["MON_HEADER_CPU_SESSION"]) .. " " .. Monitor:FormatCPU(info.cpuPerSec), mr, mg, mb)
                end
                GameTooltip:AddLine(L["MON_TIP_RIGHT_CLICK"], mr, mg, mb)
            else
                GameTooltip:AddLine(OFF, mr, mg, mb)
            end
            GameTooltip:Show()
        end,
        onLeave = function() GameTooltip:Hide() end,
        onClick = function(myself, button)
            if button == "RightButton" and myself.addonInfo and myself.addonInfo.loaded and Monitor then
                local info = myself.addonInfo
                MenuUtil.CreateContextMenu(myself, function(_, rootDescription)
                    local pinTitle = (L["MON_CTX_PIN_TITLE"]):gsub("{title}", tostring(info.title or ""))
                    rootDescription:CreateTitle(pinTitle)
                    rootDescription:CreateButton(L["MON_CTX_MONITOR_THIS"], function()
                        Monitor:CreatePinnedPopup(info.name, info.title)
                        if Monitor:IsMonitoring() then
                            Monitor:StopMonitoring()
                            SyncTransport()
                        end
                    end)
                end)
            end
        end,
        })

        row.stripe = row:CreateTexture(nil, "BACKGROUND")
        row.stripe:SetAllPoints()
        local stripeKey = OneWoW_GUI:GetZebraThemeKey(i)
        OneWoW_GUI:BindThemePainter(row.stripe, function(tex)
            local r, g, b = OneWoW_GUI:GetThemeColor(stripeKey)
            tex:SetColorTexture(r, g, b, 1)
        end)

        row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
        row.highlight:SetAllPoints()
        OneWoW_GUI:BindThemePainter(row.highlight, function()
            local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
            row.highlight:SetColorTexture(r, g, b, 0.15)
        end)

        local function colText(justify, colorKey)
            local fs = OneWoW_GUI:CreateFS(row, 12)
            fs:SetJustifyH(justify)
            fs:SetJustifyV("MIDDLE")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", colorKey)
            return fs
        end

        row.nameText = colText("LEFT", "TEXT_PRIMARY")
        row.memText = colText("RIGHT", "TEXT_SECONDARY")
        row.memDeltaText = colText("RIGHT", "TEXT_SECONDARY")
        row.memPeakText = colText("RIGHT", "TEXT_SECONDARY")
        row.memPctText = colText("RIGHT", "TEXT_MUTED")
        row.cpuSessionText = colText("RIGHT", "TEXT_SECONDARY")
        row.cpuRecentText = colText("RIGHT", "TEXT_SECONDARY")
        row.cpuMsText = colText("RIGHT", "TEXT_SECONDARY")
        row.cpuPctText = colText("RIGHT", "TEXT_MUTED")
        row.apSessionText = colText("RIGHT", "TEXT_SECONDARY")
        row.apRecentText = colText("RIGHT", "TEXT_SECONDARY")
        row.apPeakText = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver1Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver5Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver10Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver50Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver100Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver500Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apOver1000Text = colText("RIGHT", "TEXT_SECONDARY")
        row.apSpikeText = colText("RIGHT", "TEXT_MUTED")

        row.memText:Hide()
        row.memDeltaText:Hide()
        row.memPeakText:Hide()
        row.memPctText:Hide()
        row.cpuSessionText:Hide()
        row.cpuRecentText:Hide()
        row.cpuMsText:Hide()
        row.cpuPctText:Hide()
        row.apSessionText:Hide()
        row.apRecentText:Hide()
        row.apPeakText:Hide()
        row.apOver1Text:Hide()
        row.apOver5Text:Hide()
        row.apOver10Text:Hide()
        row.apOver50Text:Hide()
        row.apOver100Text:Hide()
        row.apOver500Text:Hide()
        row.apOver1000Text:Hide()
        row.apSpikeText:Hide()

        row:Hide()
        tab.rows[i] = row
    end

    tab:ApplyMonitorColumnLayout()

    local totalsBar = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_SIMPLE,
        bgColor = "BG_TERTIARY",
        width = 100,
        height = btnH,
    })
    totalsBar:ClearAllPoints()
    totalsBar:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    totalsBar:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)
    totalsBar:SetHeight(btnH)

    tab.totalsSegAddons = CreateTotalsBarSegment(totalsBar, nil, nil)
    tab.totalsSegMem = CreateTotalsBarSegment(totalsBar, "MON_TT_TOTALS_MEM_TITLE", "MON_TT_TOTALS_MEM_BODY")
    tab.totalsSegFps = CreateTotalsBarSegment(totalsBar, nil, nil)
    tab.totalsSegLua = CreateTotalsBarSegment(totalsBar, "MON_TT_TOTALS_LUA_TITLE", "MON_TT_TOTALS_LUA_BODY")
    tab.totalsSegCpu = CreateTotalsBarSegment(totalsBar, "MON_TT_TOTALS_CPU_TITLE", "MON_TT_TOTALS_CPU_BODY")
    tab.totalsSegDmem = CreateTotalsBarSegment(totalsBar, nil, nil)
    tab._totalsSegGap = pad

    tab.noDataText = OneWoW_GUI:CreateFS(listPanel, 12)
    tab.noDataText:SetPoint("CENTER", listPanel, "CENTER", 0, 0)
    tab.noDataText:SetText(L["MON_MSG_NO_DATA"])
    OneWoW_GUI:BindThemeColor(tab.noDataText, "text", "TEXT_MUTED")

    function tab:RefreshList()
        if not Monitor then return end
        tab:ApplyMonitorColumnLayout()
        local list = Monitor:GetDisplayedList()
        local t = Monitor:GetTotals()
        local preset = Monitor:GetViewPreset()
        local hasCPU = Monitor:IsCPUProfilingEnabled()
        local profOk = Monitor:ProfilerEnabled()

        if #list == 0 then
            tab.noDataText:Show()
        else
            tab.noDataText:Hide()
        end
        if tab.sessionSpark then
            tab.sessionSpark:SetSamples(Monitor:GetSessionMemory())
        end

        for i = 1, MAX_ROWS do
            local row = tab.rows[i]
            local info = list[i]
            if info then
                row.addonInfo = info
                row.nameText:SetText(info.title)
                OneWoW_GUI:BindThemeColor(row.nameText, "text", info.loaded and "TEXT_PRIMARY" or "TEXT_MUTED")
                if row.icon then
                    if info.iconAtlas then
                        row.icon:SetAtlas(info.iconAtlas)
                    else
                        row.icon:SetTexture(info.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
                    end
                    row.icon:SetDesaturated(not info.loaded)
                end
                if not info.loaded then
                    row.memText:SetText(OFF)
                    row.memDeltaText:SetText("-")
                    row.memPeakText:SetText("-")
                    row.memPctText:SetText("-")
                    row.cpuSessionText:SetText("-")
                    row.cpuRecentText:SetText("-")
                    row.cpuMsText:SetText("-")
                    row.cpuPctText:SetText("-")
                else
                    row.memText:SetText(Monitor:FormatMemory(info.memory))
                    row.memDeltaText:SetText(Monitor:FormatMemoryDelta(info.memoryDelta))
                    row.memPeakText:SetText(Monitor:FormatMemory(info.memoryPeak))
                    row.memPctText:SetText(Monitor:FormatPercent(info.memPercent))
                    row.cpuSessionText:SetText(Monitor:FormatCPU(info.cpuPerSec))
                    row.cpuRecentText:SetText(Monitor:FormatCPU(info.cpuPerSecRecent))
                    row.cpuMsText:SetText(Monitor:FormatCPUMs(info.cpu))
                    row.cpuPctText:SetText(Monitor:FormatPercent(info.cpuPercent))
                end
                if profOk then
                    row.apSessionText:SetText(Monitor:FormatAPMs(info.apSessionAvgMs))
                    row.apRecentText:SetText(Monitor:FormatAPMs(info.apRecentAvgMs))
                    row.apPeakText:SetText(Monitor:FormatAPMs(info.apPeakMs))
                    row.apOver1Text:SetText(Monitor:FormatAPCount(info.apOver1))
                    row.apOver5Text:SetText(Monitor:FormatAPCount(info.apOver5))
                    row.apOver10Text:SetText(Monitor:FormatAPCount(info.apOver10))
                    row.apOver50Text:SetText(Monitor:FormatAPCount(info.apOver50))
                    row.apOver100Text:SetText(Monitor:FormatAPCount(info.apOver100))
                    row.apOver500Text:SetText(Monitor:FormatAPCount(info.apOver500))
                    row.apOver1000Text:SetText(Monitor:FormatAPCount(info.apOver1000))
                    row.apSpikeText:SetText(Monitor:FormatAPCount(info.apSpikeScore))
                else
                    row.apSessionText:SetText("--")
                    row.apRecentText:SetText("--")
                    row.apPeakText:SetText("--")
                    row.apOver1Text:SetText("--")
                    row.apOver5Text:SetText("--")
                    row.apOver10Text:SetText("--")
                    row.apOver50Text:SetText("--")
                    row.apOver100Text:SetText("--")
                    row.apOver500Text:SetText("--")
                    row.apOver1000Text:SetText("--")
                    row.apSpikeText:SetText("--")
                end
                row:Show()
            else
                row.addonInfo = nil
                row:Hide()
            end
        end

        local rowH = tab.rowHeight or ROW_HEIGHT
        local contentHeight = math.max(#list * rowH + xs, listScroll:GetHeight())
        listContent:SetHeight(contentHeight)

        local cpuTotalPerSec = 0
        if t.duration > 0 then
            cpuTotalPerSec = t.cpu / t.duration
        end

        local fps = GetFramerate()
        local luaKb = t.luaHeapKb or 0
        tab.totalsSegAddons.fs:SetText((L["MON_TOTALS_ADDONS"]) .. " " .. tostring(t.count))
        tab.totalsSegMem.fs:SetText((L["MON_TOTALS_MEMORY"]) .. " " .. Monitor:FormatMemory(t.memory) .. " " .. (L["MON_UNIT_K"]))
        tab.totalsSegFps.fs:SetText((L["MON_TOTALS_FPS"]) .. " " .. format("%.1f", fps))
        tab.totalsSegLua.fs:SetText((L["MON_TOTALS_LUA_HEAP"]) .. " " .. Monitor:FormatMemory(luaKb) .. " " .. (L["MON_UNIT_K"]))
        tab.totalsSegAddons:Show()
        tab.totalsSegMem:Show()
        tab.totalsSegFps:Show()
        tab.totalsSegLua:Show()
        local vis = { tab.totalsSegAddons, tab.totalsSegMem, tab.totalsSegFps, tab.totalsSegLua }
        if hasCPU then
            tab.totalsSegCpu.fs:SetText((L["MON_TOTALS_CPU"]) .. " " .. Monitor:FormatCPU(cpuTotalPerSec) .. " " .. (L["MON_TOTALS_CPU_UNIT"]))
            tab.totalsSegCpu:Show()
            vis[#vis + 1] = tab.totalsSegCpu
        else
            tab.totalsSegCpu:Hide()
        end
        if preset == MP.MEMORY_DIG then
            tab.totalsSegDmem.fs:SetText((L["MON_TOTALS_MEM_DELTA_SUM"]) .. " " .. Monitor:FormatMemoryDelta(t.sumMemDelta or 0) .. " " .. (L["MON_UNIT_K"]))
            tab.totalsSegDmem:Show()
            vis[#vis + 1] = tab.totalsSegDmem
        else
            tab.totalsSegDmem:Hide()
        end
        LayoutTotalsSegments(totalsBar, vis, tab._totalsSegGap or 12)
    end

    DoUpdate = function()
        if Monitor then
            Monitor:GatherUsage()
            Monitor:RefreshDisplayedList()
        end
    end

    local function measureMonitorRow()
        local probe = tab.rows[1].nameText
        local prev = probe:GetText()
        probe:SetText("Ag")
        local h = probe:GetStringHeight()
        probe:SetText(prev or "")
        if not h or h < 1 then h = ROW_HEIGHT end
        return math.ceil(h + xs)
    end

    function tab:Reflow()
        local rowH = measureMonitorRow()
        self.rowHeight = rowH
        SyncMonitorHeaderToList()
        for i, row in ipairs(self.rows) do
            row:SetHeight(rowH)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(i - 1) * rowH)
            row:SetPoint("RIGHT", listContent, "RIGHT", -barW, 0)
        end
        if Monitor then
            self:RefreshList()
        end
    end
    tab.rowHeight = measureMonitorRow()
    tab:Reflow()
    SyncTransport()

    tab:SetScript("OnUpdate", function(_, elapsed)
        if Monitor then
            Monitor:OnUpdate(elapsed)
        end
    end)

    function tab:Teardown()
        self:SetScript("OnUpdate", nil)
        if Monitor then
            Monitor:StopMonitoring()
            Monitor:CloseAllPinnedPopouts()
        end
        if ns.MonitorTabUI == self then
            ns.MonitorTabUI = nil
        end
    end

    ns.MonitorTabUI = tab
    return tab
end
