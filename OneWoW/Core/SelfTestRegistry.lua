local _, ns = ...

-- ============================================================================
-- SelfTestRegistry
-- ============================================================================
-- Inert table of "areas" that the DevTool self-test (`/1wdt selftest`) walks.
-- Each load unit lists its own areas from its own SelfTest.lua; nothing here
-- runs, opens a frame or registers an event. In normal play this file only
-- stores the tables handed to Register at load.
--
-- An area is { open, close, frame, tabs?, checks }:
--   open(tab)  show the unit's main surface (optionally on a tab); returns
--              false, reason when a precondition is missing (the step skips)
--   close()    hide it again
--   frame(tab) the surface to verify: a Frame, or any table whose IsShown()
--              reports whether the surface is up
--   tabs()     optional, names to pass to open/frame, one step per name
--   checks     optional list of { name, run } where run() returns true, or
--              false plus a reason
--
-- Full design: OneWoW/Docs/SELFTEST.md
-- ============================================================================

local ipairs, pairs = ipairs, pairs
local tinsert, sort = tinsert, sort
local format = string.format

local SelfTest = {}
ns.SelfTest = SelfTest

local areas = {}

---@class OneWoWSelfTestCheck
---@field name string
---@field run fun(): boolean, string|nil

---@class OneWoWSelfTestOpts
---@field tabs? fun(): string[]
---@field checks? OneWoWSelfTestCheck[]

--- Register one self-test area. The area key is unique across the suite.
---@param area string
---@param openFn fun(tab: string|nil): boolean|nil, string|nil
---@param closeFn fun()
---@param frameGetter fun(tab: string|nil): table
---@param opts OneWoWSelfTestOpts|nil
function SelfTest.Register(area, openFn, closeFn, frameGetter, opts)
    if areas[area] then
        error(format("SelfTest area %q is already registered", area), 2)
    end
    opts = opts or {}
    areas[area] = {
        name = area,
        open = openFn,
        close = closeFn,
        frame = frameGetter,
        tabs = opts.tabs,
        checks = opts.checks or {},
    }
end

--- Sorted names of every registered area.
---@return string[]
function SelfTest.GetAreaNames()
    local names = {}
    for name in pairs(areas) do
        tinsert(names, name)
    end
    sort(names)
    return names
end

---@param area string
---@return table|nil
function SelfTest.GetArea(area)
    return areas[area]
end

--- open/close/frame/opts for a hub module section (alttracker, notes, ...).
--- `tab` pins one sub-tab; without it the area gets one step per visible tab.
---@param moduleName string
---@param tab string|nil
---@return fun(tab: string|nil), fun(), fun(tab: string|nil): table, OneWoWSelfTestOpts
function SelfTest.HubSection(moduleName, tab)
    local function open(tabName)
        ns.UI:Show(moduleName)
        local target = tab or tabName
        if target then
            ns.UI:SelectModuleTab(moduleName, target)
        end
    end

    local function close()
        ns.UI:Hide()
    end

    local function frame(tabName)
        local target = tab or tabName
        if target then
            return ns.UI:GetContentFrame(moduleName, target)
        end
        return ns.UI:GetMainWindow()
    end

    local function tabNames()
        local names = {}
        for _, tabInfo in ipairs(ns.ModuleRegistry:GetModule(moduleName).tabs) do
            if not (tabInfo.hidden and tabInfo.hidden()) then
                tinsert(names, tabInfo.name)
            end
        end
        return names
    end

    if tab then
        return open, close, frame, {}
    end
    return open, close, frame, { tabs = tabNames }
end
