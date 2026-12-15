local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "qol",
        addonOrder = 4,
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

local function Hub(tab)
    if tab == "waypoints" then
        OneWoW.UI:Show("settings")
        OneWoW.UI:SelectSubTab("settings", "waypoints")
        return
    end
    OneWoW.UI:Show("qol")
    OneWoW.UI:SelectSubTab("qol", tab)
end

local tabs = {
    { "features", function() return L()["TAB_FEATURES"] end },
    { "toggles", function() return L()["TAB_TOGGLES"] end },
    { "toastalerts", function() return L()["TOAST_ALERTS_SUBTAB"] end },
    { "tooltips", function() return L()["TOOLTIPS_SUBTAB"] end },
    { "waypoints", function() return L()["OVR_ICON_CAT_WAYPOINTS"] end },
    { "portals", function() return L()["PORTALS_SUBTAB"] end },
    { "overlays", function() return L()["OVERLAYS_SUBTAB"] end },
}
for i = 1, #tabs do
    local id, label = tabs[i][1], tabs[i][2]
    Screen(label, function() Hub(id) end)
end

Popup(function() return L()["OVR_ADD_OVERLAY_BTN"] end, function()
    ns.UI.ShowAddOverlayDialog()
end)
Popup(function()
    return OneWoW.Locale:GetTable("OneWoW_QoL.inspectmog")["INSPECTMOG_TITLE"]
end, function()
    ns.InspectMogUI:Show()
end)
Popup(function()
    return OneWoW.Locale:GetTable("OneWoW_QoL.automount")["AUTOMOUNT_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("automount"):ShowMountPicker("ground", function() end)
end)
