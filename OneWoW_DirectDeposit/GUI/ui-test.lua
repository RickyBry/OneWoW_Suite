local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "directdeposit",
        addonOrder = 8,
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

local function Open(tabID)
    ns.GUI:Show()
    ns.GUI:SelectTab(tabID)
end

Screen(function() return L()["TAB_GOLD"] end, function() Open(1) end)
Screen(function() return ITEMS end, function() Open(2) end)
Screen(function() return L()["TAB_KEYBINDS"] end, function() Open(3) end)
