local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "trackers",
        addonOrder = 11,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        group = group,
        order = order,
        label = label,
        run = run,
    })
end

local screenOrder, popupOrder = 10, 10

local function Screen(label, run)
    Reg("screens", screenOrder, label, run)
    screenOrder = screenOrder + 10
end

local function Popup(label, run)
    Reg("popups", popupOrder, label, function()
        OneWoW_GUI:Preview(run)
    end)
    popupOrder = popupOrder + 10
end

Screen(function() return L()["TAB_TRACKER"] end, function()
    OneWoW.UI:Show("trackers")
    OneWoW.UI:SelectSubTab("trackers", "tracker")
end)
Screen(function() return SETTINGS end, function()
    OneWoW.UI:Show("settings")
    OneWoW.UI:SelectSubTab("settings", "trackers")
end)

Popup(function() return L()["TAB_TRACKER"] end, function()
    ns.TrackerEditor:ShowNewListDialog(function() end)
end)
Popup(function() return L()["TAB_TRACKER"] end, function()
    ns.TrackerEditor:ShowCustomListForm(nil, nil, function() end)
end)
Popup(function() return L()["TAB_TRACKER"] end, function()
    ns.TrackerEditor:ShowProfessionPicker(function() end)
end)
Popup(function() return L()["TAB_TRACKER"] end, function()
    ns.TrackerEditor:ShowImportDialog(function() end)
end)
