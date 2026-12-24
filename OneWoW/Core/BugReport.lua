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

local HISTORY_MAX = 3
local ERROR_MAX = 20
local REPORT_MAX = 150000
local TAINT_DEBUG_LEVEL = "1"

local BugReport = {}
ns.BugReport = BugReport

local sessionErrors = {}
local debugBefore = nil
local debugAfter = nil
local errorHooked = false
local originalErrorHandler = nil

local FEATURES = {
    { id = "core", key = "ADDON_TITLE" },
    { id = "bags", key = "WIZARD_FEATURE_BAGS" },
    { id = "mail", key = "WIZARD_FEATURE_MAIL" },
    { id = "notes", key = "WIZARD_FEATURE_NOTES" },
    { id = "alttracker", key = "WIZARD_FEATURE_ALTTRACKER" },
    { id = "catalog", key = "WIZARD_FEATURE_CATALOG" },
    { id = "trackers", key = "WIZARD_FEATURE_TRACKERS" },
    { id = "qol", key = "WIZARD_FEATURE_QOL" },
    { id = "shoppinglist", key = "WIZARD_FEATURE_SHOPPINGLIST" },
    { id = "directdeposit", key = "WIZARD_FEATURE_DIRECTDEPOSIT" },
    { id = "other", blizzard = "OTHER" },
}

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

---@param snap table
---@param lines string[]
---@param title string
local function WritePerf(snap, lines, title)
    Section(lines, title)
    Add(lines, format("luaKB=%.1f addonKB=%.1f fps=%.1f", snap.luaKB, snap.addonKB, snap.fps))
    local limit = math.min(25, #snap.rows)
    for i = 1, limit do
        local row = snap.rows[i]
        Add(lines, format(
            "%s | mem=%.1fKB recent=%.3fms peak=%.3fms over10ms=%d",
            row.name,
            row.mem,
            row.recent,
            row.peak,
            row.over10
        ))
    end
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
    local names = SuiteAddonNames()
    for i = 1, #names do
        Add(lines, SuiteUnitLine(names[i]))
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
    for i = 1, #snap do
        local row = snap[i]
        Add(lines, format("%s | enabled=%s", row.id, row.enabled and "yes" or "no"))
    end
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
    Add(lines, "count=" .. tostring(count))
    for i = 1, count do
        local name, title = C_AddOns.GetAddOnInfo(i)
        if name then
            local loaded = C_AddOns.IsAddOnLoaded(name)
            local enable = EnableLabel(C_AddOns.GetAddOnEnableState(name, UnitName("player")))
            local version = C_AddOns.GetAddOnMetadata(name, "Version") or "?"
            local toc = C_AddOns.GetAddOnInterfaceVersion(name)
            local lod = C_AddOns.IsAddOnLoadOnDemand(name) and "lod" or "login"
            local loadable, reason = C_AddOns.IsAddOnLoadable(name, UnitName("player"))
            local extra = ""
            if not loadable and reason and reason ~= "DEMAND_LOADED" and reason ~= "DISABLED" then
                extra = " reason=" .. reason
            end
            if C_AddOns.DoesAddOnHaveLoadError(name) then
                extra = extra .. " loadError"
            end
            Add(lines, format(
                "%s | %s | ver=%s toc=%s enable=%s loaded=%s %s%s",
                name,
                SafeText(title),
                version,
                tostring(toc),
                enable,
                loaded and "yes" or "no",
                lod,
                extra
            ))
        end
    end
end

---@param lines string[]
local function WriteErrors(lines)
    Section(lines, "errors")
    if #sessionErrors == 0 then
        Add(lines, "none")
        return
    end
    for i = 1, #sessionErrors do
        local err = sessionErrors[i]
        local stamp = date("%Y-%m-%d %H:%M:%S", err.at)
        if err.extra then
            Add(lines, format("%s | %s | x%d | %s | %s", stamp, err.kind, err.count, err.message, err.extra))
        else
            Add(lines, format("%s | %s | x%d | %s", stamp, err.kind, err.count, err.message))
        end
    end
end

---@param lines string[]
local function WriteForm(lines)
    local form = Store().form
    Section(lines, "user")
    Add(lines, "feature=" .. SafeText(form.feature))
    Add(lines, "frequency=" .. SafeText(form.frequency))
    Add(lines, "steps=" .. Scrub(SafeText(form.steps)))
    Add(lines, "expected=" .. Scrub(SafeText(form.expected)))
    Add(lines, "actual=" .. Scrub(SafeText(form.actual)))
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

function BugReport:GetFeatures()
    return FEATURES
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
    return n
end

---@return table
function BugReport:GetHistory()
    return Store().history
end

---@return table
function BugReport:GetForm()
    return Store().form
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
        debugBefore = nil
        debugAfter = nil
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

---@param kind string
---@return string
function BugReport:MakeReport(kind)
    kind = kind or "quick"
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

local function OnLogin()
    HookErrors()
    local db = Store()
    if #sessionErrors == 0 and db.errors then
        for i = 1, #db.errors do
            sessionErrors[i] = db.errors[i]
        end
    end
end

---@param isLogin boolean
---@param isReload boolean
local function OnEnteringWorld(isLogin, isReload)
    local db = Store()
    if isReload then
        if db.debugActive then
            BugReport:ResumeDebugCVars()
        end
        return
    end
    if isLogin and (db.debugActive or db.taintOwned or db.scriptErrorsOwned) then
        -- Fresh login: never leave taint logging on from a previous session.
        BugReport:RestoreOwnedCVars(true)
    end
end

ns.RegisterEvent("ADDON_ACTION_BLOCKED", "BugReport.blocked", function(_, addonName, funcName)
    PushError("blocked", addonName, funcName)
end)
ns.RegisterEvent("ADDON_ACTION_FORBIDDEN", "BugReport.forbidden", function(_, addonName, funcName)
    PushError("forbidden", addonName, funcName)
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
