local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Reg(group, order, label, run)
    OneWoW_GUI:RegisterUITest({
        addon = "notes",
        addonOrder = 9,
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
    OneWoW.UI:Show("notes")
    OneWoW.UI:SelectSubTab("notes", tab)
end

local function Settings()
    OneWoW.UI:Show("settings")
    OneWoW.UI:SelectSubTab("settings", "notes")
end

local tabs = {
    { "notes", function() return L()["TAB_NOTES"] end },
    { "players", function() return L()["TAB_PLAYERS"] end },
    { "npcs", function() return L()["TAB_NPCS"] end },
    { "zones", function() return L()["TAB_ZONES"] end },
    { "waypins", function() return L()["TAB_WAYPINS"] end },
    { "items", function() return L()["TAB_ITEMS"] end },
    { "collectibles", function() return L()["TAB_COLLECTIBLES"] end },
}
for i = 1, #tabs do
    local id, label = tabs[i][1], tabs[i][2]
    Screen(label, function() Hub(id) end)
end
Screen(function() return SETTINGS end, Settings)

Popup(function() return L()["DIALOG_ADD_NOTE_TITLE"] end, function()
    ns.UI.ShowAddNoteDialog()
end)
Popup(function() return L()["TAB_NOTES"] end, function()
    ns.UI.ShowCategoryManager()
end)
Popup(function() return L()["TAB_ZONES"] end, function()
    ns.UI.ShowManualZoneEntryDialog()
end)
Popup(function() return L()["TAB_PLAYERS"] end, function()
    ns.UI.ShowManualPlayerEntryDialog()
end)
Popup(function() return L()["TAB_PLAYERS"] end, function()
    ns.UI.ShowAddAltsDialog()
end)
Popup(function() return GUILD end, function()
    ns.UI.ShowAddGuildDialog()
end)
Popup(function() return L()["TAB_NPCS"] end, function()
    ns.UI.ShowManualNPCEntryDialog()
end)
Popup(function() return L()["TAB_ITEMS"] end, function()
    ns.UI.ShowAddItemByIDDialog()
end)
Popup(function() return L()["TAB_WAYPINS"] end, function()
    ns.UI.OpenWayPinDialog()
end)
Popup(function() return SETTINGS end, function()
    ns.UI.OpenWayPinSettings()
end)
Popup(function() return L()["TAB_WAYPINS"] end, function()
    ns.UI.OpenWayPinPackCreate()
end)
Popup(function() return L()["TAB_WAYPINS"] end, function()
    ns.UI.OpenWayPinPackImport()
end)

local function PinControl(file, key, show)
    local function Label() return L()[key] end
    OneWoW_GUI:RegisterUITest({
        id = "Notes-" .. file .. "-" .. key,
        addon = "notes",
        addonOrder = 9,
        addonLabel = function() return L()["ADDON_TITLE_SHORT"] end,
        file = "OneWoW_Notes/Core/" .. file .. ".lua",
        category = "controls",
        label = Label,
        show = show or OneWoW_GUI:UITestCheckSpec(Label, {
            checked = key == "WAYPINS_DOCK_NOTE" or key == "WAYPINS_SHOW_NOTE"
                or (key == "HIDE_SCROLLBAR" and file ~= "WayPinsCompanion"),
        }).show,
    })
end

for _, file in ipairs({ "NotesPins", "ZonePins", "WayPinsCompanion" }) do
    PinControl(file, "OVR_ALPHA_LABEL", function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            minVal = 0.1, maxVal = 1, step = 0.05, currentVal = 0.9, fmt = "%.2f",
        })
    end)
    PinControl(file, "LOCK_MOVE")
    PinControl(file, "LOCK_RESIZE")
    PinControl(file, "HIDE_SCROLLBAR")
end
PinControl("NotesPins", "CORE_PIN_HOVER_TASKS")
PinControl("WayPinsCompanion", "WAYPINS_DOCK_NOTE")
PinControl("WayPinsCompanion", "WAYPINS_SHOW_NOTE")
