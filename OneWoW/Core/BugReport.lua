local _, ns = ...

-- ============================================================================
-- BugReport
-- ============================================================================
-- Paste-ready diagnostic dump for Settings >> BUG REPORT.
--   Capture  — Lua errors, blocked actions, Lua warnings (session + last 20).
--   Snapshot — game, suite, addons, memory, profiler. Identity fields stripped.
--   History  — last three reports, newest first.
--   Debug    — turns on taintLog / scriptErrors. Reload keeps the session.
--              Logout restores the CVars. A fresh login forces them off.
-- ============================================================================

local OneWoW_GUI = OneWoW_GUI

local C_AddOns = C_AddOns
local C_AddOnProfiler = C_AddOnProfiler
local C_CVar = C_CVar
local C_Map = C_Map
local C_SpecializationInfo = C_SpecializationInfo
local C_VideoOptions = C_VideoOptions
local format = string.format
local gsub = string.gsub
local ipairs = ipairs
local sort = sort
local tinsert = tinsert
local tremove = tremove
local tostring = tostring
local type = type
local wipe = wipe
local date = date
local time = time
local collectgarbage = collectgarbage
local GetTime = GetTime

local HISTORY_MAX = 3
local ERROR_MAX = 20
local BLOCK_MAX = 10
local BUGGRABBER_MAX = 5
local MEM_TOP = 12
local REPORT_MAX = 150000
local TAINT_DEBUG_LEVEL = "1"

local BugReport = {}
ns.BugReport = BugReport

local sessionStart = GetTime()
local sessionErrors = {}
local sessionBlocks = {}
local savedErrorsAtLogin = nil
local savedBlocksAtLogin = nil
local debugBefore = nil
local debugAfter = nil
local errorHooked = false
local originalErrorHandler = nil

local INTEGRATIONS = {
    "ElvUI",
    "BetterBags",
    "Baganator",
    "Bagnon",
    "ArkInventory",
    "TradeSkillMaster",
    "Auctionator",
    "Pawn",
    "BugSack",
    "!BugGrabber",
}

---@return table
local function Store()
    return ns.db.global.bugReport
end

---@param value any
---@return string
local function SafeText(value)
    if value == nil then
        return ""
    end
    if ns.Restriction.IsSecretValue(value) then
        return "[secret]"
    end
    return tostring(value)
end

---@param text string
---@return string
local function Scrub(text)
    if text == "" then
        return text
    end
    local player = UnitName("player")
    if player and player ~= "" and not ns.Restriction.IsSecretValue(player) then
        text = gsub(text, player, "[name]")
    end
    local realm = GetRealmName()
    if realm and realm ~= "" then
        text = gsub(text, realm, "[realm]")
    end
    local normalized = GetNormalizedRealmName()
    if normalized and normalized ~= "" and normalized ~= realm then
        text = gsub(text, normalized, "[realm]")
    end
    local guild = GetGuildInfo("player")
    if guild and guild ~= "" and not ns.Restriction.IsSecretValue(guild) then
        text = gsub(text, guild, "[guild]")
    end
    return text
end

---@param kind string
---@param message string
---@param extra string|nil
local function PushError(kind, message, extra)
    message = Scrub(SafeText(message))
    extra = extra and Scrub(SafeText(extra)) or nil
    local last = sessionErrors[#sessionErrors]
    if last and last.kind == kind and last.message == message and last.extra == extra then
        last.count = last.count + 1
        last.at = time()
    else
        tinsert(sessionErrors, {
            at = time(),
            kind = kind,
            message = message,
            extra = extra,
            count = 1,
        })
        while #sessionErrors > ERROR_MAX do
            tremove(sessionErrors, 1)
        end
    end
    if ns.db then
        local saved = Store().errors
        wipe(saved)
        for i = 1, #sessionErrors do
            saved[i] = sessionErrors[i]
        end
    end
end

---@param kind string
---@param addonName string
---@param funcName string|nil
local function PushBlock(kind, addonName, funcName)
    addonName = Scrub(SafeText(addonName))
    funcName = funcName and Scrub(SafeText(funcName)) or ""
    local last = sessionBlocks[#sessionBlocks]
    if last and last.kind == kind and last.addon == addonName and last.funcName == funcName then
        last.count = last.count + 1
        last.at = time()
    else
        tinsert(sessionBlocks, {
            at = time(),
            kind = kind,
            addon = addonName,
            funcName = funcName,
            count = 1,
        })
        while #sessionBlocks > BLOCK_MAX do
            tremove(sessionBlocks, 1)
        end
    end
    if ns.db then
        local saved = Store().blocks
        wipe(saved)
        for i = 1, #sessionBlocks do
            saved[i] = sessionBlocks[i]
        end
    end
end

local function HookErrors()
    if errorHooked then
        return
    end
    errorHooked = true
    originalErrorHandler = geterrorhandler()
    seterrorhandler(function(msg)
        PushError("lua", msg)
        if originalErrorHandler then
            return originalErrorHandler(msg)
        end
    end)
end

---@param lines string[]
---@param text string
local function Add(lines, text)
    lines[#lines + 1] = text
end

---@param lines string[]
---@param title string
local function Section(lines, title)
    Add(lines, "")
    Add(lines, "----- " .. title .. " -----")
end

---@return string
local function EnableLabel(state)
    if state == 2 then
        return "all"
    end
    if state == 1 then
        return "some"
    end
    return "off"
end

---@return string[]
local function SuiteAddonNames()
    local names = { "OneWoW" }
    local seen = { OneWoW = true }
    for _, entry in ipairs(ns.ModuleManifest) do
        if not seen[entry.addon] then
            seen[entry.addon] = true
            names[#names + 1] = entry.addon
        end
        if entry.stores then
            for i = 1, #entry.stores do
                local store = entry.stores[i]
                if not seen[store] then
                    seen[store] = true
                    names[#names + 1] = store
                end
            end
        end
    end
    return names
end

---@param name string
---@return string
local function SuiteUnitLine(name)
    local exists = C_AddOns.DoesAddOnExist(name)
    if not exists then
        return format("%s | missing", name)
    end
    local loaded = C_AddOns.IsAddOnLoaded(name)
    local enable = EnableLabel(C_AddOns.GetAddOnEnableState(name, UnitName("player")))
    local version = C_AddOns.GetAddOnMetadata(name, "Version") or "?"
    local toc = C_AddOns.GetAddOnInterfaceVersion(name)
    local lod = C_AddOns.IsAddOnLoadOnDemand(name) and "lod" or "login"
    local wanted = ns:IsFeatureWanted(name, true) and "wanted" or "optout"
    local state = ns:GetFeatureUnitState(name)
    local reason = ""
    local status, fail = ns:GetAddonStatus(name, true)
    if status == "warning" and fail then
        reason = " fail=" .. fail
    elseif C_AddOns.DoesAddOnHaveLoadError(name) then
        reason = " loadError"
    end
    local pack = C_AddOns.GetAddOnMetadata(name, "X-OneWoW-CatDB")
    local packText = pack and (" pack=" .. pack) or ""
    return format(
        "%s | ver=%s toc=%s enable=%s loaded=%s %s %s state=%s%s%s",
        name,
        version,
        tostring(toc),
        enable,
        loaded and "yes" or "no",
        lod,
        wanted,
        state,
        packText,
        reason
    )
end

---@return table
local function CapturePerf()
    UpdateAddOnMemoryUsage()
    local rows = {}
    local totalMem = 0
    local count = C_AddOns.GetNumAddOns()
    for i = 1, count do
        local name = C_AddOns.GetAddOnInfo(i)
        if name and C_AddOns.IsAddOnLoaded(name) then
            local mem = GetAddOnMemoryUsage(name)
            totalMem = totalMem + mem
            local recent, peak, over10 = 0, 0, 0
            if C_AddOnProfiler.IsEnabled() then
                recent = C_AddOnProfiler.GetAddOnMetric(name, Enum.AddOnProfilerMetric.RecentAverageTime)
                peak = C_AddOnProfiler.GetAddOnMetric(name, Enum.AddOnProfilerMetric.PeakTime)
                over10 = C_AddOnProfiler.GetAddOnMetric(name, Enum.AddOnProfilerMetric.CountTimeOver10Ms)
            end
            rows[#rows + 1] = {
                name = name,
                mem = mem,
                recent = recent,
                peak = peak,
                over10 = over10,
            }
        end
    end
    sort(rows, function(a, b)
        return a.mem > b.mem
    end)
    return {
        luaKB = collectgarbage("count"),
        addonKB = totalMem,
        fps = GetFramerate(),
        rows = rows,
    }
end

---@param row table
---@param lines string[]
local function WritePerfRow(row, lines)
    Add(lines, format(
        "%s | mem=%.1fKB recent=%.3fms peak=%.3fms over10ms=%d",
        row.name,
        row.mem,
        row.recent,
        row.peak,
        row.over10
    ))
end

---@param snap table
---@param lines string[]
---@param title string
local function WritePerf(snap, lines, title)
    Section(lines, title)
    Add(lines, format("luaKB=%.1f addonKB=%.1f fps=%.1f", snap.luaKB, snap.addonKB, snap.fps))
    local listed = {}
    local limit = math.min(MEM_TOP, #snap.rows)
    for i = 1, limit do
        local row = snap.rows[i]
        listed[row.name] = true
        WritePerfRow(row, lines)
    end
    for i = limit + 1, #snap.rows do
        local row = snap.rows[i]
        if row.over10 > 0 and not listed[row.name] then
            WritePerfRow(row, lines)
        end
    end
end

---@param name string
---@return boolean
local function IsSuiteAddon(name)
    return name == "OneWoW" or name:sub(1, 7) == "OneWoW_"
end

---@return string
local function BagsMode()
    if C_AddOns.IsAddOnLoaded("OneWoW_Bags") then
        return "OneWoW"
    end
    if C_AddOns.IsAddOnLoaded("BetterBags") then
        return "BetterBags"
    end
    if C_AddOns.IsAddOnLoaded("Baganator") then
        return "Baganator"
    end
    if C_AddOns.IsAddOnLoaded("ArkInventory") then
        return "ArkInventory"
    end
    if C_AddOns.IsAddOnLoaded("Bagnon") then
        return "Bagnon"
    end
    return "Blizzard"
end

---@param lines string[]
local function WriteGame(lines)
    local version, build, buildDate, toc = GetBuildInfo()
    Section(lines, "game")
    Add(lines, "flavor=" .. SafeText(ns.Flavor))
    Add(lines, format("wow=%s build=%s date=%s toc=%s", version, build, buildDate, tostring(toc)))
    Add(lines, "locale=" .. GetLocale())
    Add(lines, "language=" .. SafeText(OneWoW_GUI:GetSetting("language")))
    Add(lines, "region=" .. GetCurrentRegionName())
    local osName = "other"
    if IsWindowsClient() then
        osName = "windows"
    elseif IsMacClient() then
        osName = "mac"
    end
    Add(lines, "os=" .. osName)
    Add(lines, "handheld=" .. (PlatformIsHandheld() and "yes" or "no"))
    Add(lines, format("sessionUptime=%d", math.floor(GetTime() - sessionStart)))
    local _, _, _, _, _, buildInfo = GetBuildInfo()
    Add(lines, "buildInfo=" .. SafeText(buildInfo))
end

---@param lines string[]
local function WriteSystem(lines)
    Section(lines, "system")
    local size = C_VideoOptions.GetCurrentGameWindowSize()
    Add(lines, format("window=%.0fx%.0f", size.x, size.y))
    Add(lines, "uiScale=" .. SafeText(C_CVar.GetCVar("uiScale")))
    Add(lines, "useUiScale=" .. SafeText(C_CVar.GetCVar("useUiScale")))
    Add(lines, "renderScale=" .. SafeText(C_CVar.GetCVar("RenderScale")))
    Add(lines, "vsync=" .. SafeText(C_CVar.GetCVar("vsync")))
    Add(lines, "maxFPS=" .. SafeText(C_CVar.GetCVar("maxFPS")))
    Add(lines, "graphicsQuality=" .. SafeText(C_CVar.GetCVar("graphicsQuality")))
    Add(lines, "raidGraphicsQuality=" .. SafeText(C_CVar.GetCVar("RAIDgraphicsQuality")))
    Add(lines, "gxMaximize=" .. SafeText(C_CVar.GetCVar("gxMaximize")))
    Add(lines, "gxWindow=" .. SafeText(C_CVar.GetCVar("gxWindow")))
    local adapters = C_VideoOptions.GetGxAdapterInfo()
    for i = 1, #adapters do
        local adapter = adapters[i]
        Add(lines, format(
            "gpu%d=%s lowPower=%s external=%s",
            i,
            SafeText(adapter.name),
            adapter.isLowPower and "yes" or "no",
            adapter.isExternal and "yes" or "no"
        ))
    end
    local _, _, latencyHome, latencyWorld = GetNetStats()
    Add(lines, format("latencyHome=%d latencyWorld=%d", latencyHome, latencyWorld))
    Add(lines, "cpuBound=" .. SafeText(IsCpuBound()))
    Add(lines, "profiler=" .. (C_AddOnProfiler.IsEnabled() and "on" or "off"))
    Add(lines, "scriptErrors=" .. SafeText(C_CVar.GetCVar("scriptErrors")))
    Add(lines, "taintLog=" .. SafeText(C_CVar.GetCVar("taintLog")))
    Add(lines, "addonVersionCheck=" .. (C_AddOns.IsAddonVersionCheckEnabled() and "on" or "off"))
end

---@param lines string[]
local function WritePlayer(lines)
    Section(lines, "player")
    local _, classFile = UnitClass("player")
    local _, raceFile = UnitRace("player")
    Add(lines, "class=" .. SafeText(classFile))
    Add(lines, "race=" .. SafeText(raceFile))
    Add(lines, "faction=" .. SafeText(UnitFactionGroup("player")))
    Add(lines, "level=" .. SafeText(UnitLevel("player")))
    local specIndex = C_SpecializationInfo.GetSpecialization()
    if specIndex then
        local specID, specName = C_SpecializationInfo.GetSpecializationInfo(specIndex)
        Add(lines, format("spec=%s id=%s", SafeText(specName), SafeText(specID)))
    end
    local inInstance, instanceType = IsInInstance()
    Add(lines, "instance=" .. (inInstance and SafeText(instanceType) or "none"))
    if inInstance then
        local _, _, difficultyID, difficultyName = GetInstanceInfo()
        Add(lines, format("difficulty=%s id=%s", SafeText(difficultyName), SafeText(difficultyID)))
    end
    Add(lines, "map=" .. SafeText(C_Map.GetBestMapForUnit("player")))
    Add(lines, "group=" .. tostring(GetNumGroupMembers()))
    Add(lines, "combat=" .. (ns.Restriction.IsInCombat() and "yes" or "no"))
    Add(lines, "restricted=" .. (ns.Restriction.IsAddonRestricted() and "yes" or "no"))
    Add(lines, "dead=" .. (UnitIsDeadOrGhost("player") and "yes" or "no"))
    Add(lines, "mounted=" .. (IsMounted() and "yes" or "no"))
    Add(lines, "resting=" .. (IsResting() and "yes" or "no"))
end

---@param lines string[]
local function WriteSuite(lines)
    Section(lines, "suite")
    Add(lines, "core=" .. SafeText(ns:GetAddonVersion("OneWoW")))
    Add(lines, "theme=" .. SafeText(OneWoW_GUI:GetSetting("theme")))
    Add(lines, "font=" .. SafeText(OneWoW_GUI:GetSetting("font")))
    Add(lines, "fontSizeOffset=" .. SafeText(OneWoW_GUI:GetSetting("fontSizeOffset")))
    Add(lines, "hubNav=" .. SafeText(OneWoW_GUI:GetSetting("hubNav")))
    Add(lines, "schemaVersion=" .. SafeText(ns.db.global.searchCatalog.schemaVersion))
    Add(lines, format(
        "overlays=%s bags=%s",
        ns.SettingsFeatureRegistry:IsEnabled("overlays", "general") and "on" or "off",
        BagsMode()
    ))
    local names = SuiteAddonNames()
    local coreVer = C_AddOns.GetAddOnMetadata("OneWoW", "Version") or "?"
    local catdbUnloaded = {}
    for i = 1, #names do
        local name = names[i]
        local isCatDB = name:sub(1, 13) == "OneWoW_CatDB_"
        if isCatDB and C_AddOns.DoesAddOnExist(name) and not C_AddOns.IsAddOnLoaded(name)
            and not C_AddOns.DoesAddOnHaveLoadError(name)
            and (C_AddOns.GetAddOnMetadata(name, "Version") or "?") == coreVer then
            catdbUnloaded[#catdbUnloaded + 1] = name:sub(14)
        else
            Add(lines, SuiteUnitLine(name))
        end
    end
    if #catdbUnloaded > 0 then
        Add(lines, "CatDB_unloaded=" .. table.concat(catdbUnloaded, ","))
    end
end

---@param lines string[]
local function WriteQoL(lines)
    Section(lines, "qolModules")
    if not C_AddOns.IsAddOnLoaded("OneWoW_QoL") then
        Add(lines, "OneWoW_QoL not loaded")
        return
    end
    -- Older QoL builds have no snapshot API. Keep the rest of the report.
    if not OneWoW_QoL_API or not OneWoW_QoL_API.GetModuleSnapshot then
        Add(lines, "OneWoW_QoL loaded")
        return
    end
    local snap = OneWoW_QoL_API.GetModuleSnapshot()
    local enabled, disabled = {}, {}
    for i = 1, #snap do
        local row = snap[i]
        if row.enabled then
            enabled[#enabled + 1] = row.id
        else
            disabled[#disabled + 1] = row.id
        end
    end
    Add(lines, "enabled=" .. (#enabled > 0 and table.concat(enabled, ",") or "none"))
    Add(lines, "disabled=" .. (#disabled > 0 and table.concat(disabled, ",") or "none"))
end

---@param lines string[]
local function WriteIntegrations(lines)
    Section(lines, "integrations")
    for i = 1, #INTEGRATIONS do
        local name = INTEGRATIONS[i]
        if C_AddOns.DoesAddOnExist(name) then
            Add(lines, format(
                "%s | enable=%s loaded=%s ver=%s",
                name,
                EnableLabel(C_AddOns.GetAddOnEnableState(name, UnitName("player"))),
                C_AddOns.IsAddOnLoaded(name) and "yes" or "no",
                C_AddOns.GetAddOnMetadata(name, "Version") or "?"
            ))
        else
            Add(lines, name .. " | missing")
        end
    end
end

---@param lines string[]
local function WriteAttention(lines)
    Section(lines, "attention")
    local items = ns:EvaluateSuiteAttention()
    if #items == 0 then
        Add(lines, "none")
        return
    end
    for i = 1, #items do
        local item = items[i]
        Add(lines, format("%s | %s | %s", item.class, item.id, Scrub(SafeText(item.text))))
    end
end

---@param lines string[]
local function WriteAddons(lines)
    Section(lines, "addons")
    local count = C_AddOns.GetNumAddOns()
    local listed = 0
    local off = {}
    local player = UnitName("player")
    for i = 1, count do
        local name = C_AddOns.GetAddOnInfo(i)
        if name and not IsSuiteAddon(name) then
            local loaded = C_AddOns.IsAddOnLoaded(name)
            local enableState = C_AddOns.GetAddOnEnableState(name, player)
            local enabled = enableState ~= 0
            local loadError = C_AddOns.DoesAddOnHaveLoadError(name)
            local blizzard = name:sub(1, 9) == "Blizzard_"
            if blizzard and not loadError then
                -- skip healthy Blizzard folders
            elseif loaded or enabled or loadError then
                listed = listed + 1
                local extra = ""
                local loadable, reason = C_AddOns.IsAddOnLoadable(name, player)
                if not loadable and reason and reason ~= "DEMAND_LOADED" and reason ~= "DISABLED" then
                    extra = " reason=" .. reason
                end
                if loadError then
                    extra = extra .. " loadError"
                end
                Add(lines, format(
                    "%s | ver=%s enable=%s loaded=%s%s",
                    name,
                    C_AddOns.GetAddOnMetadata(name, "Version") or "?",
                    EnableLabel(enableState),
                    loaded and "yes" or "no",
                    extra
                ))
            else
                off[#off + 1] = name
            end
        end
    end
    Add(lines, "count=" .. tostring(count) .. " listed=" .. tostring(listed))
    if #off > 0 then
        Add(lines, "off=" .. table.concat(off, ","))
    end
end

---@param lines string[]
---@return boolean
local function WriteBugGrabber(lines)
    if not C_AddOns.IsAddOnLoaded("!BugGrabber") then
        return false
    end
    local db = BugGrabber:GetDB()
    local session = BugGrabber:GetSessionId()
    local picked = {}
    for i = 1, #db do
        local err = db[i]
        if err.session == session then
            picked[#picked + 1] = err
        end
    end
    if #picked == 0 then
        return false
    end
    Add(lines, "buggrabber:")
    local first = math.max(1, #picked - BUGGRABBER_MAX + 1)
    for i = first, #picked do
        local err = picked[i]
        Add(lines, format(
            "%s | buggrabber | session=%s | x%s | %s",
            SafeText(err.time),
            SafeText(err.session),
            SafeText(err.counter or 1),
            Scrub(SafeText(err.message))
        ))
    end
    return true
end

---@param lines string[]
local function WriteErrors(lines)
    Section(lines, "errors")
    local wrote = false
    for i = 1, #sessionErrors do
        wrote = true
        local err = sessionErrors[i]
        local stamp = date("%Y-%m-%d %H:%M:%S", err.at)
        if err.extra then
            Add(lines, format("%s | %s | x%d | %s | %s", stamp, err.kind, err.count, err.message, err.extra))
        else
            Add(lines, format("%s | %s | x%d | %s", stamp, err.kind, err.count, err.message))
        end
    end
    for i = 1, #sessionBlocks do
        wrote = true
        local row = sessionBlocks[i]
        local stamp = date("%Y-%m-%d %H:%M:%S", row.at)
        Add(lines, format("%s | %s | x%d | %s | %s", stamp, row.kind, row.count, row.addon, row.funcName))
    end
    if WriteBugGrabber(lines) then
        wrote = true
    end
    if not wrote then
        Add(lines, "none")
    end
end

---@param lines string[]
local function WriteForm(lines)
    local form = Store().form
    local details = form.details
    if (not details or details == "") then
        local parts = {}
        if form.steps and form.steps ~= "" then
            parts[#parts + 1] = form.steps
        end
        if form.expected and form.expected ~= "" then
            parts[#parts + 1] = form.expected
        end
        if form.actual and form.actual ~= "" then
            parts[#parts + 1] = form.actual
        end
        details = table.concat(parts, "\n")
    end
    Section(lines, "user")
    Add(lines, "details=" .. Scrub(SafeText(details)))
end

---@param kind string
---@return string
local function BuildText(kind)
    local lines = {}
    Add(lines, "===== ONEWOW BUG REPORT v1 =====")
    Add(lines, "kind=" .. kind)
    Add(lines, "when=" .. date("%Y-%m-%d %H:%M:%S"))
    Add(lines, "privacy=character, realm, guild, and account omitted")
    WriteForm(lines)
    WriteGame(lines)
    WriteSystem(lines)
    WritePlayer(lines)
    WriteSuite(lines)
    WriteQoL(lines)
    WriteIntegrations(lines)
    WriteAttention(lines)
    WriteAddons(lines)
    WritePerf(CapturePerf(), lines, "memory")
    WriteErrors(lines)
    if debugBefore then
        WritePerf(debugBefore, lines, "debugBefore")
    end
    if debugAfter then
        WritePerf(debugAfter, lines, "debugAfter")
    end
    if Store().debugActive then
        Add(lines, "")
        Add(lines, "debug=still running")
    end
    Add(lines, "")
    Add(lines, "attach=Logs/taint.log if this was a blocked action")
    Add(lines, "===== END =====")
    local text = table.concat(lines, "\n")
    if #text > REPORT_MAX then
        text = text:sub(1, REPORT_MAX) .. "\n===== TRUNCATED ====="
    end
    return text
end

---@param kind string
---@param text string
local function PushHistory(kind, text)
    local history = Store().history
    tinsert(history, 1, {
        at = time(),
        kind = kind,
        text = text,
    })
    while #history > HISTORY_MAX do
        tremove(history)
    end
end

---@return string
function BugReport:GetTaintLogValue()
    return C_CVar.GetCVar("taintLog") or "0"
end

---@return boolean
function BugReport:IsTaintLogOn()
    local value = self:GetTaintLogValue()
    return value ~= "0" and value ~= ""
end

---@return boolean
function BugReport:IsDebugActive()
    return Store().debugActive == true
end

---@return number
function BugReport:GetErrorCount()
    local n = 0
    for i = 1, #sessionErrors do
        n = n + sessionErrors[i].count
    end
    for i = 1, #sessionBlocks do
        n = n + sessionBlocks[i].count
    end
    return n
end

---@return boolean
function BugReport:HasDebugSnapshot()
    return debugBefore ~= nil
end

---@return table
function BugReport:GetHistory()
    return Store().history
end

---@return table
function BugReport:GetForm()
    local form = Store().form
    if not form.details or form.details == "" then
        local parts = {}
        if form.steps and form.steps ~= "" then
            parts[#parts + 1] = form.steps
        end
        if form.expected and form.expected ~= "" then
            parts[#parts + 1] = form.expected
        end
        if form.actual and form.actual ~= "" then
            parts[#parts + 1] = form.actual
        end
        if #parts > 0 then
            form.details = table.concat(parts, "\n")
        end
    end
    return form
end

---@param key string
---@param value string
function BugReport:SetFormField(key, value)
    Store().form[key] = value or ""
end

--- Put back CVars OneWoW changed. `endSession` also clears the debug flag.
---@param endSession boolean
function BugReport:RestoreOwnedCVars(endSession)
    local db = Store()
    if db.taintOwned then
        C_CVar.SetCVar("taintLog", db.taintPrevious ~= "" and db.taintPrevious or "0")
        if endSession then
            db.taintOwned = false
            db.taintPrevious = "0"
        end
    end
    if db.scriptErrorsOwned then
        C_CVar.SetCVar("scriptErrors", db.scriptErrorsPrevious ~= "" and db.scriptErrorsPrevious or "0")
        if endSession then
            db.scriptErrorsOwned = false
            db.scriptErrorsPrevious = "0"
        end
    end
    if endSession then
        db.debugActive = false
    end
end

--- Re-apply debug CVars after a UI reload.
function BugReport:ResumeDebugCVars()
    local db = Store()
    if not db.debugActive then
        return
    end
    C_CVar.SetCVar("taintLog", TAINT_DEBUG_LEVEL)
    C_CVar.SetCVar("scriptErrors", "1")
    db.taintOwned = true
    db.scriptErrorsOwned = true
end

function BugReport:StartDebug()
    local db = Store()
    if db.debugActive then
        return
    end
    db.taintPrevious = C_CVar.GetCVar("taintLog") or "0"
    db.scriptErrorsPrevious = C_CVar.GetCVar("scriptErrors") or "0"
    C_CVar.SetCVar("taintLog", TAINT_DEBUG_LEVEL)
    C_CVar.SetCVar("scriptErrors", "1")
    db.taintOwned = true
    db.scriptErrorsOwned = true
    db.debugActive = true
    debugBefore = CapturePerf()
    debugAfter = nil
end

function BugReport:StopDebug()
    local db = Store()
    if not db.debugActive then
        return
    end
    debugAfter = CapturePerf()
    self:RestoreOwnedCVars(true)
end

---@param kind string|nil
---@return string
function BugReport:MakeReport(kind)
    if self:IsDebugActive() then
        self:StopDebug()
    end
    if not kind then
        kind = self:HasDebugSnapshot() and "debug" or "quick"
    end
    local text = BuildText(kind)
    PushHistory(kind, text)
    return text
end

---@param index number
---@return string|nil
function BugReport:GetHistoryText(index)
    local row = Store().history[index]
    if not row then
        return nil
    end
    return row.text
end

local function PersistCapture()
    local db = Store()
    wipe(db.errors)
    wipe(db.blocks)
    for i = 1, #sessionErrors do
        db.errors[i] = sessionErrors[i]
    end
    for i = 1, #sessionBlocks do
        db.blocks[i] = sessionBlocks[i]
    end
end

---@param saved table|nil
---@param live table
local function MergeSavedCapture(saved, live)
    if not saved or #saved == 0 then
        return
    end
    local merged = {}
    for i = 1, #saved do
        merged[i] = saved[i]
    end
    for i = 1, #live do
        merged[#merged + 1] = live[i]
    end
    wipe(live)
    local start = math.max(1, #merged - ERROR_MAX + 1)
    if live == sessionBlocks then
        start = math.max(1, #merged - BLOCK_MAX + 1)
    end
    for i = start, #merged do
        live[#live + 1] = merged[i]
    end
end

local function SnapshotSavedCapture()
    local db = Store()
    savedErrorsAtLogin = {}
    savedBlocksAtLogin = {}
    if db.errors then
        for i = 1, #db.errors do
            savedErrorsAtLogin[i] = db.errors[i]
        end
    end
    if db.blocks then
        for i = 1, #db.blocks do
            savedBlocksAtLogin[i] = db.blocks[i]
        end
    end
end

local function RestoreSavedCapture()
    MergeSavedCapture(savedErrorsAtLogin, sessionErrors)
    MergeSavedCapture(savedBlocksAtLogin, sessionBlocks)
    PersistCapture()
end

local function OnLogin()
    HookErrors()
    SnapshotSavedCapture()
end

---@param isLogin boolean
---@param isReload boolean
local function OnEnteringWorld(isLogin, isReload)
    local db = Store()
    if isReload then
        -- Same play session: keep errors captured before the reload.
        RestoreSavedCapture()
        if db.debugActive then
            BugReport:ResumeDebugCVars()
        end
        return
    end
    if isLogin then
        PersistCapture()
        if db.debugActive or db.taintOwned or db.scriptErrorsOwned then
            -- Never leave taint logging on from a previous session.
            BugReport:RestoreOwnedCVars(true)
        end
    end
end

ns.RegisterEvent("ADDON_ACTION_BLOCKED", "BugReport.blocked", function(_, addonName, funcName)
    PushBlock("blocked", addonName, funcName)
end)
ns.RegisterEvent("ADDON_ACTION_FORBIDDEN", "BugReport.forbidden", function(_, addonName, funcName)
    PushBlock("forbidden", addonName, funcName)
end)
ns.RegisterEvent("LUA_WARNING", "BugReport.warning", function(_, warning)
    PushError("warning", warning)
end)
ns.RegisterEvent("PLAYER_LOGOUT", "BugReport.logout", function()
    -- Restore CVars so Config.wtf does not keep taintLog on. Keep debugActive
    -- so a /reload can resume the session.
    if ns.db and (Store().taintOwned or Store().scriptErrorsOwned) then
        BugReport:RestoreOwnedCVars(false)
    end
end)

HookErrors()
ns:RegisterCoreLoginHandler("BugReport", OnLogin, "early")
ns:RegisterCoreEnteringWorldHandler("BugReport", OnEnteringWorld)
