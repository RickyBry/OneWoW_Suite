local ADDON_NAME, ns = ...

local L = ns.L

local OneWoW_GUI = OneWoW_GUI

-- ============================================================================
-- SelfTestRunner
-- ============================================================================
-- Backs `/1wdt selftest [area ...|all|list]`. Walks the areas that each load
-- unit registered through OneWoW.SelfTest.Register, one step per area (or per
-- tab), and records pass / fail / skip with timestamps, build info and any new
-- ErrorLogger entries into the DevTool SavedVariables. The run ends with a UI
-- reload so the file is written to disk for an outside reader.
--
-- Design decisions:
--   - Errors are not hooked a second time: ErrorLogger already captures Lua
--     errors, ADDON_ACTION_BLOCKED / FORBIDDEN and LUA_WARNING. A step is
--     failed by whatever new or repeated entries show up while it ran.
--   - ErrorAnalyzer decides the type (lua / taint / secret / warning). Secret
--     error text never reaches the file: ErrorLogger stores a placeholder, and
--     step errors pass through OneWoW.Restriction.IsSecret first.
--   - Only public APIs: Screenshot, ReloadUI, C_MountJournal (Retail,
--     through Flavor/<Game>/SelfTestMount.lua). It sends no input; the AH and
--     vendor areas skip unless a person (or the test PC) opened those windows.
--
-- Result format and workflow: OneWoW/Docs/SELFTEST.md
-- ============================================================================

local Runner = {}
ns.SelfTestRunner = Runner

local tinsert, tremove, tconcat = tinsert, tremove, table.concat
local ipairs, tostring = ipairs, tostring
local floor = math.floor
local format, strsub, strmatch = string.format, string.sub, string.match
local xpcall = xpcall
local GetTime, time, date = GetTime, time, date

local RESULT_SCHEMA = 1
local MAX_TEXT = 2000
local MOUNT_AREA = "mount"
local MOUNT_POLL_SECONDS = 0.5
local MOUNT_WAIT_SECONDS = 8
local RELOAD_DELAY_SECONDS = 1.5

-- Areas that depend on a window a person opens; they run last.
local RUN_LAST = { ah = true, vendor = true }

local state = nil

local function settings()
    return ns.db.global.selftest
end

---@param text any
---@return string
local function clip(text)
    local str = tostring(text)
    if #str > MAX_TEXT then
        return strsub(str, 1, MAX_TEXT) .. "..."
    end
    return str
end

--- Error text that is safe to persist: secret values never reach SavedVariables.
---@param msg any
---@return string
local function safeText(msg)
    if OneWoW.Restriction.IsSecret(msg) then
        return L["ERR_MSG_SECRET"]
    end
    return clip(msg)
end

local function captureError(msg)
    return safeText(msg) .. "\n" .. clip(debugstack(2))
end

--- Maps an ErrorAnalyzer result onto the result-format error types.
--- Secret-value problems win over taint, since a tainted secret read is a
--- secret problem first.
---@param analysis table result of ns.ErrorAnalyzer:Analyze
---@return "secret"|"taint"|"warning"|"lua"
function Runner.Classify(analysis)
    if analysis.rootCause == "SECRET_VALUE" then
        return "secret"
    end
    if analysis.errorType == "ADDON_ACTION_FORBIDDEN"
        or analysis.errorType == "ADDON_ACTION_BLOCKED"
        or analysis.rootCause == "TAINT"
        or analysis.rootCause == "SECURE_ACTION" then
        return "taint"
    end
    if analysis.errorType == "LUA_WARNING" then
        return "warning"
    end
    return "lua"
end

--- Remember every logged error's repeat counter so later entries can be told
--- apart from the ones that were already there.
---@return table<table, number>
function Runner.SnapshotErrors()
    local snap = {}
    for _, err in ipairs(ns.ErrorLogger:GetErrors()) do
        snap[err] = err.counter
    end
    return snap
end

--- Errors that are new, or that repeated, since `snap` was taken.
---@param snap table<table, number>
---@return table[] errors { type, addon, message, stack, count }
function Runner.NewErrorsSince(snap)
    local found = {}
    for _, err in ipairs(ns.ErrorLogger:GetErrors()) do
        local before = snap[err]
        if before == nil or err.counter > before then
            local analysis = ns.ErrorAnalyzer:Analyze(err)
            tinsert(found, {
                type = Runner.Classify(analysis),
                addon = analysis.offendingAddon or analysis.reportedAddon,
                message = clip(err.message),
                stack = clip(err.stack),
                count = err.counter - (before or 0),
            })
        end
    end
    return found
end

--- Area names for a command argument: "" or "all" is every registered area
--- plus the mount step; otherwise the named areas in the order given.
---@param arg string
---@return string[] names
---@return string|nil unknown first name that is not an area
function Runner.ResolveAreas(arg)
    local requested = {}
    for token in arg:gmatch("[^%s,]+") do
        tinsert(requested, token)
    end
    if #requested == 0 or (#requested == 1 and requested[1] == "all") then
        local first, last = { MOUNT_AREA }, {}
        for _, name in ipairs(OneWoW.SelfTest.GetAreaNames()) do
            tinsert(RUN_LAST[name] and last or first, name)
        end
        for _, name in ipairs(last) do
            tinsert(first, name)
        end
        return first, nil
    end
    for _, name in ipairs(requested) do
        if name ~= MOUNT_AREA and not OneWoW.SelfTest.GetArea(name) then
            return {}, name
        end
    end
    return requested, nil
end

--- Plan entries for the named areas: one per area, or one per tab when the
--- area lists tabs. A failing tab lookup becomes a failed step, not an abort.
---@param names string[]
---@return table[] plan
function Runner.BuildPlan(names)
    local plan = {}
    for _, name in ipairs(names) do
        if name == MOUNT_AREA then
            tinsert(plan, { id = MOUNT_AREA, kind = "mount" })
        else
            local area = OneWoW.SelfTest.GetArea(name)
            local tabs
            if area.tabs then
                local ok, result = xpcall(area.tabs, captureError)
                if ok then
                    tabs = result
                else
                    tinsert(plan, { id = name, area = area, kind = "failure", message = result })
                end
            end
            if tabs then
                for index, tab in ipairs(tabs) do
                    tinsert(plan, { id = name .. ":" .. tab, area = area, tab = tab, runChecks = index == 1 })
                end
            elseif not area.tabs then
                tinsert(plan, { id = name, area = area, runChecks = true })
            end
        end
    end
    return plan
end

local function buildInfo()
    local version, build, buildDate, tocVersion = GetBuildInfo()
    local addons = {}
    for _, component in ipairs(OneWoW:GetLoadedComponents()) do
        addons[component.addon] = component.ver
    end
    return {
        version = version,
        build = build,
        date = buildDate,
        tocVersion = tocVersion,
        flavor = ns.Flavor,
        locale = GetLocale(),
        suiteVersion = OneWoW:GetAddonVersion(ADDON_NAME),
        addons = addons,
    }
end

local function newRun(names)
    local cfg = settings()
    local run = {
        schema = RESULT_SCHEMA,
        runId = format("%s-%04x", date("%Y%m%d-%H%M%S"), random(0, 65535)),
        status = "running",
        areas = tconcat(names, ","),
        started = time(),
        startedText = date("%Y-%m-%d %H:%M:%S"),
        build = buildInfo(),
        mountName = cfg.mountName,
        mounted = IsMounted(),
        zone = GetZoneText(),
        steps = {},
        trailing = {},
        summary = { pass = 0, fail = 0, skip = 0, errors = { lua = 0, taint = 0, secret = 0, warning = 0 } },
    }
    tinsert(cfg.runs, run)
    while #cfg.runs > cfg.keepRuns do
        tremove(cfg.runs, 1)
    end
    return run
end

local function summarize(run)
    local summary = run.summary
    for _, step in ipairs(run.steps) do
        summary[step.status] = summary[step.status] + 1
        for _, err in ipairs(step.errors) do
            summary.errors[err.type] = summary.errors[err.type] + 1
        end
    end
    for _, err in ipairs(run.trailing) do
        summary.errors[err.type] = summary.errors[err.type] + 1
    end
end

local function finishRun()
    local run = state.run
    local cfg = settings()
    run.trailing = Runner.NewErrorsSince(state.lastSnap)
    run.finished = time()
    run.durationSec = run.finished - run.started
    run.mounted = IsMounted()
    if run.status == "running" then
        run.status = "done"
    end
    summarize(run)
    state = nil
    local summary = run.summary
    ns:Print(format(L["SELFTEST_DONE"], summary.pass, summary.fail, summary.skip))
    if cfg.reloadWhenDone then
        C_Timer.After(RELOAD_DELAY_SECONDS, function()
            OneWoW_GUI:ReloadUI()
        end)
    end
end

local runStep

local function concludeStep(index, rec, startedAt)
    local fresh = Runner.NewErrorsSince(state.lastSnap)
    for _, err in ipairs(fresh) do
        tinsert(rec.errors, err)
        if err.type ~= "warning" and rec.status ~= "skip" then
            rec.status = "fail"
        end
    end
    rec.ms = floor((GetTime() - startedAt) * 1000)
    state.lastSnap = Runner.SnapshotErrors()
    C_Timer.After(settings().settleSeconds, function()
        runStep(index + 1)
    end)
end

local function runChecks(area, rec)
    for _, check in ipairs(area.checks) do
        local entry = { name = check.name, status = "pass" }
        local ok, passed, reason = xpcall(check.run, captureError)
        if not ok then
            entry.status = "fail"
            entry.reason = passed
        elseif passed == false then
            entry.status = "fail"
            entry.reason = reason and clip(reason) or nil
        end
        if entry.status == "fail" then
            rec.status = "fail"
        end
        tinsert(rec.checks, entry)
    end
end

local function takeScreenshot(rec)
    if not settings().screenshots then
        return
    end
    tinsert(rec.shots, "WoWScrnShot_" .. date("%m%d%y_%H%M%S"))
    Screenshot()
end

local function verifySurface(index, rec, planned, startedAt)
    local area = planned.area
    local ok, surface = xpcall(function()
        return area.frame(planned.tab)
    end, captureError)
    if not ok then
        rec.status = "fail"
        rec.reason = surface
    elseif surface == nil then
        rec.status = "fail"
        rec.reason = "frame getter returned nothing"
    elseif surface._isPlaceholder then
        rec.status = "skip"
        rec.reason = "tab content is not loaded"
    elseif not surface:IsShown() then
        rec.status = "fail"
        rec.reason = "surface is not shown after open"
    else
        takeScreenshot(rec)
        if planned.runChecks then
            runChecks(area, rec)
        end
    end
    local closed, closeErr = xpcall(area.close, captureError)
    if not closed then
        rec.status = "fail"
        rec.reason = rec.reason or closeErr
    end
    C_Timer.After(settings().settleSeconds, function()
        concludeStep(index, rec, startedAt)
    end)
end

local function runAreaStep(index, rec, planned, startedAt)
    local area = planned.area
    local ok, opened, reason = xpcall(function()
        return area.open(planned.tab)
    end, captureError)
    if not ok then
        rec.status = "fail"
        rec.reason = opened
        concludeStep(index, rec, startedAt)
    elseif opened == false then
        rec.status = "skip"
        rec.reason = reason and clip(reason) or "precondition not met"
        concludeStep(index, rec, startedAt)
    else
        C_Timer.After(settings().settleSeconds, function()
            verifySurface(index, rec, planned, startedAt)
        end)
    end
end

local function runMountStep(index, rec, startedAt)
    local name = settings().mountName
    if name == "" then
        rec.status = "skip"
        rec.reason = "mountName is blank"
        concludeStep(index, rec, startedAt)
        return
    end
    if IsMounted() then
        concludeStep(index, rec, startedAt)
        return
    end
    local ok, summoned, reason = xpcall(function()
        return ns.SelfTestMount.Summon(name)
    end, captureError)
    if not ok then
        rec.status = "fail"
        rec.reason = summoned
        concludeStep(index, rec, startedAt)
        return
    elseif not summoned then
        rec.status = "fail"
        rec.reason = reason
        concludeStep(index, rec, startedAt)
        return
    end
    local function poll()
        if IsMounted() then
            concludeStep(index, rec, startedAt)
        elseif GetTime() - startedAt >= MOUNT_WAIT_SECONDS then
            rec.status = "fail"
            rec.reason = "not mounted after summon"
            concludeStep(index, rec, startedAt)
        else
            C_Timer.After(MOUNT_POLL_SECONDS, poll)
        end
    end
    C_Timer.After(MOUNT_POLL_SECONDS, poll)
end

local function skipRemaining(fromIndex, reason)
    local run = state.run
    for index = fromIndex, #state.plan do
        local planned = state.plan[index]
        tinsert(run.steps, {
            id = planned.id,
            area = planned.area and planned.area.name or planned.id,
            tab = planned.tab,
            status = "skip",
            reason = reason,
            ms = 0,
            errors = {},
            checks = {},
            shots = {},
        })
    end
end

runStep = function(index)
    local planned = state.plan[index]
    if not planned then
        finishRun()
        return
    end
    if GetTime() - state.startedAt > settings().maxSeconds then
        state.run.status = "aborted"
        skipRemaining(index, "run exceeded maxSeconds")
        finishRun()
        return
    end
    local rec = {
        id = planned.id,
        area = planned.area and planned.area.name or planned.id,
        tab = planned.tab,
        status = "pass",
        ms = 0,
        errors = {},
        checks = {},
        shots = {},
    }
    tinsert(state.run.steps, rec)
    local startedAt = GetTime()
    if planned.kind == "failure" then
        rec.status = "fail"
        rec.reason = planned.message
        concludeStep(index, rec, startedAt)
    elseif planned.kind == "mount" then
        runMountStep(index, rec, startedAt)
    else
        runAreaStep(index, rec, planned, startedAt)
    end
end

--- Start a run. `arg` is the text after `/1wdt selftest`.
---@param arg string
function Runner:Run(arg)
    if state then
        ns:Print(L["SELFTEST_BUSY"])
        return
    end
    if strmatch(arg, "^list%s*$") then
        ns:Print(format(L["SELFTEST_LIST"], tconcat(OneWoW.SelfTest.GetAreaNames(), ", ")))
        return
    end
    local names, unknown = Runner.ResolveAreas(arg)
    if unknown then
        ns:Print(format(L["SELFTEST_UNKNOWN"], unknown))
        return
    end
    local run = newRun(names)
    state = {
        run = run,
        plan = Runner.BuildPlan(names),
        startedAt = GetTime(),
        lastSnap = Runner.SnapshotErrors(),
    }
    ns:Print(format(L["SELFTEST_STARTED"], run.areas))
    runStep(1)
end

function Runner:IsRunning()
    return state ~= nil
end
