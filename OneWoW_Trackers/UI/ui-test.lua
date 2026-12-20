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

local function PinControl(key, show)
    local function Label() return L()[key] end
    OneWoW_GUI:RegisterUITest({
        id = "Trackers-Pinned-" .. key,
        addon = "trackers",
        addonOrder = 11,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        file = "OneWoW_Trackers/UI/ui-tracker-pinned.lua",
        category = "controls",
        label = Label,
        show = show or OneWoW_GUI:UITestCheckSpec(Label, {}).show,
    })
end

PinControl("OVR_ALPHA_LABEL", function(parent)
    return OneWoW_GUI:CreateSlider(parent, {
        minVal = 0.1, maxVal = 1, step = 0.05, currentVal = 1, fmt = "%.2f",
    })
end)
PinControl("LOCK_MOVE")
PinControl("LOCK_RESIZE")
PinControl("HIDE_SCROLLBAR")
PinControl("TRACKER_PIN_HIDE_COMPLETED")
PinControl("TRACKER_PIN_AUTO_HIDE")
