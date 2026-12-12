local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "mail",
        addonOrder = 6,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local order = 10
local function Screen(label, run)
    Reg("screens", order, label, run)
    order = order + 10
end

local function Open(tab)
    ns.Shell:Show()
    ns.Shell.SelectTab(tab)
end

Screen(function() return INBOX end, function() Open("inbox") end)
Screen(function() return L()["TAB_COMPOSE"] end, function() Open("compose") end)
Screen(function() return L()["TAB_SHIPMENTS"] end, function() Open("shipments") end)
Screen(function() return L()["TAB_ACTIVITY"] end, function() Open("activity") end)
