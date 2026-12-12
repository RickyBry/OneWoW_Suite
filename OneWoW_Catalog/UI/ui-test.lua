local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "catalog",
        addonOrder = 10,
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

local function Hub(tab)
    OneWoW.UI:Show("catalog")
    OneWoW.UI:SelectSubTab("catalog", tab)
end

local tabs = {
    { "journal", function() return L()["TAB_JOURNAL"] end },
    { "vendors", function() return L()["TAB_VENDORS"] end },
    { "tradeskills", function() return TRADESKILLS end },
    { "quests", function() return L()["TAB_QUESTS"] end },
    { "itemsearch", function() return L()["TAB_ITEMSEARCH"] end },
    { "collectibles", function() return L()["TAB_COLLECTIBLES"] end },
    { "housing", function() return L()["JOURNAL_FILTER_HOUSING"] end },
}
for i = 1, #tabs do
    local id, label = tabs[i][1], tabs[i][2]
    Screen(label, function() Hub(id) end)
end
Screen(function() return SETTINGS end, function()
    OneWoW.UI:Show("settings")
    OneWoW.UI:SelectSubTab("settings", "catalog")
end)
