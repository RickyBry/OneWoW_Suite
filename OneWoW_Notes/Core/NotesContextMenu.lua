local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.NotesContextMenu = {}
local NotesContextMenu = ns.NotesContextMenu

local hyperlinkDialog = nil
local waypointDialog = nil

local menuAnchor
local menuHideHooked

local function OpenCursorMenu(options)
    if not menuAnchor then
        menuAnchor = CreateFrame("Button", nil, UIParent)
        menuAnchor:SetSize(1, 1)
        menuAnchor:SetAlpha(0)
        menuAnchor:Hide()
    end
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    menuAnchor:ClearAllPoints()
    menuAnchor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    menuAnchor:Show()
    OneWoW_GUI:AttachFilterMenu(menuAnchor, options)
    menuAnchor:Click()
    if not menuHideHooked and menuAnchor._menu then
        menuHideHooked = true
        menuAnchor._menu:HookScript("OnHide", function()
            if menuAnchor:IsShown() then
                menuAnchor:Hide()
            end
        end)
    end
end

local function CreateDialogEditBox(parent, width, height, numeric)
    local eb = OneWoW_GUI:CreateEditBox(parent, {
        width = width,
        height = height or 26,
        placeholderText = "",
    })
    if numeric then eb:SetNumeric(true) end
    return eb
end

local function BindLabel(parent, text, size)
    local label = OneWoW_GUI:CreateFS(parent, size or 12)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
    return label
end

local function SelectLinkType(dlg, key)
    dlg.selectedLinkType = key
    for _, tb in ipairs(dlg.typeButtons) do
        tb:SetActive(tb.typeKey == key)
        if tb.typeKey == key and dlg.helpLabel then
            dlg.helpLabel:SetText(tb.helpText)
        end
    end
end

local function PlaceTypeButtons(content, dlg, typeData)
    local x, y = 12, -36
    local rowH = 24
    local gap = 4
    local maxX = 500
    dlg.typeButtons = {}
    for _, data in ipairs(typeData) do
        local btn = OneWoW_GUI:CreateFitTextButton(content, {
            text = data.label,
            height = rowH,
            minWidth = 72,
            toggleable = true,
            onClick = function(myself)
                SelectLinkType(dlg, myself.typeKey)
            end,
        })
        local w = btn:GetWidth()
        if x > 12 and (x + w) > maxX then
            x = 12
            y = y - (rowH + gap)
        end
        btn:SetPoint("TOPLEFT", content, "TOPLEFT", x, y)
        btn.typeKey = data.key
        btn.helpText = data.help
        x = x + w + gap
        dlg.typeButtons[#dlg.typeButtons + 1] = btn
    end
    return y - rowH
end

local function GetHyperlinkDialog()
    if hyperlinkDialog then return hyperlinkDialog end

    local dlg = ns.UI.CreateThemedDialog({
        name = "OneWoW_NotesHyperlinkDialog",
        title = L["CTX_INSERT_HYPERLINK"],
        width = 520,
        height = 360,
        buttons = {
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
            {
                text = L["CTX_BUTTON_INSERT"],
                onClick = function(frame)
                    local linkType = frame.selectedLinkType or "item"
                    local linkValue = frame.valueEditBox:GetText()
                    if linkValue and linkValue ~= "" then
                        local hyperlinkText = string.format("(%s=%s)", linkType, linkValue)
                        local converted = ns.NotesHyperlinks:ConvertManualLinks(hyperlinkText)
                        frame.targetEditBox:Insert(converted)
                        frame:Hide()
                    end
                end,
            },
        },
    })

    local content = dlg.content
    local typeLbl = BindLabel(content, L["CTX_LINK_TYPE_LABEL"])
    typeLbl:SetPoint("TOPLEFT", content, "TOPLEFT", 12, -12)

    local typeData = {
        { key = "item",        label = L["ITEM"],              help = L["CTX_HELP_ITEM"] },
        { key = "spell",       label = L["CTX_LINK_TYPE_SPELL"], help = L["CTX_HELP_SPELL"] },
        { key = "quest",       label = L["CTX_LINK_TYPE_QUEST"], help = L["CTX_HELP_QUEST"] },
        { key = "achievement", label = L["ACHIEVEMENT"],       help = L["CTX_HELP_ACHIEVEMENT"] },
        { key = "currency",    label = CURRENCY,               help = L["CTX_HELP_CURRENCY"] },
        { key = "toy",         label = TOY,                    help = L["CTX_HELP_TOY"] },
        { key = "battlepet",   label = L["BATTLE_PET"],        help = L["CTX_HELP_BATTLEPET"] },
        { key = "mount",       label = MOUNT,                  help = L["CTX_HELP_MOUNT"] },
    }

    dlg.selectedLinkType = "item"
    local buttonsBottom = PlaceTypeButtons(content, dlg, typeData)

    local valueLbl = BindLabel(content, L["CTX_ID_OR_VALUE"])
    valueLbl:SetPoint("TOPLEFT", content, "TOPLEFT", 12, buttonsBottom - 14)

    local valueEditBox = CreateDialogEditBox(content, 300, 26)
    valueEditBox:SetPoint("TOPLEFT", valueLbl, "BOTTOMLEFT", 0, -6)
    dlg.valueEditBox = valueEditBox

    local helpLabel = OneWoW_GUI:CreateFS(content, 10)
    helpLabel:SetPoint("TOPLEFT", valueEditBox, "BOTTOMLEFT", 0, -8)
    helpLabel:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, 0)
    helpLabel:SetJustifyH("LEFT")
    helpLabel:SetWordWrap(true)
    helpLabel:SetText(L["CTX_HELP_ITEM"])
    OneWoW_GUI:BindThemeColor(helpLabel, "text", "TEXT_SECONDARY")
    dlg.helpLabel = helpLabel

    function dlg:SelectLinkType(key)
        SelectLinkType(self, key)
    end
    SelectLinkType(dlg, "item")

    hyperlinkDialog = dlg
    return dlg
end

local function GetWaypointDialog()
    if waypointDialog then return waypointDialog end

    local dlg = ns.UI.CreateThemedDialog({
        name = "OneWoW_NotesWaypointDialog",
        title = L["CTX_INSERT_WAYPOINT"],
        width = 420,
        height = 420,
        buttons = {
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
            {
                text = L["CTX_BUTTON_INSERT"],
                onClick = function(frame)
                    local mapID = frame.mapEditBox:GetNumber()
                    local x = frame.xEditBox:GetNumber()
                    local y = frame.yEditBox:GetNumber()
                    local desc = frame.descEditBox:GetText()
                    if desc == "" then desc = "Waypoint" end

                    if x >= 0 and x <= 100 and y >= 0 and y <= 100 then
                        if mapID == 0 then
                            local currentMapID = C_Map.GetBestMapForUnit("player")
                            if not currentMapID then
                                print(string.format(L["NOTES_CHAT_PREFIX"], L["CTX_CANNOT_DETERMINE_ZONE"]))
                                return
                            end
                            mapID = currentMapID
                        end
                        local waypoint = string.format("(map=%d %.2f %.2f %s)", mapID, x, y, desc)
                        local converted = ns.NotesHyperlinks:ConvertManualLinks(waypoint)
                        frame.targetEditBox:Insert(converted)
                        frame:Hide()
                    else
                        print(string.format(L["NOTES_CHAT_PREFIX"], L["CTX_COORDS_OUT_OF_RANGE"]))
                    end
                end,
            },
        },
    })

    local content = dlg.content
    local mapLbl = BindLabel(content, L["CTX_MAP_ID"])
    mapLbl:SetPoint("TOPLEFT", content, "TOPLEFT", 12, -12)

    local mapEditBox = CreateDialogEditBox(content, 150, 26, true)
    mapEditBox:SetPoint("TOPLEFT", mapLbl, "BOTTOMLEFT", 0, -6)
    dlg.mapEditBox = mapEditBox

    local mapHelp = OneWoW_GUI:CreateFS(content, 10)
    mapHelp:SetPoint("TOPLEFT", mapEditBox, "BOTTOMLEFT", 0, -4)
    mapHelp:SetText(L["CTX_MAP_HELP"])
    OneWoW_GUI:BindThemeColor(mapHelp, "text", "TEXT_SECONDARY")

    local xLbl = BindLabel(content, L["CTX_X_COORDINATE"])
    xLbl:SetPoint("TOPLEFT", mapHelp, "BOTTOMLEFT", 0, -10)

    local xEditBox = CreateDialogEditBox(content, 150, 26, true)
    xEditBox:SetPoint("TOPLEFT", xLbl, "BOTTOMLEFT", 0, -6)
    dlg.xEditBox = xEditBox

    local yLbl = BindLabel(content, L["CTX_Y_COORDINATE"])
    yLbl:SetPoint("TOPLEFT", xEditBox, "BOTTOMLEFT", 0, -10)

    local yEditBox = CreateDialogEditBox(content, 150, 26, true)
    yEditBox:SetPoint("TOPLEFT", yLbl, "BOTTOMLEFT", 0, -6)
    dlg.yEditBox = yEditBox

    local descLbl = BindLabel(content, L["CTX_DESCRIPTION"])
    descLbl:SetPoint("TOPLEFT", yEditBox, "BOTTOMLEFT", 0, -10)

    local descEditBox = CreateDialogEditBox(content, 300, 26)
    descEditBox:SetPoint("TOPLEFT", descLbl, "BOTTOMLEFT", 0, -6)
    dlg.descEditBox = descEditBox

    waypointDialog = dlg
    return dlg
end

function NotesContextMenu:ShowEditBoxContextMenu(editBox)
    local actions = {}
    OpenCursorMenu({
        searchable = false,
        menuWidth = 240,
        menuHeight = 260,
        buildItems = function()
            actions = {
                target = function()
                    if not UnitExists("target") then
                        print(string.format(L["NOTES_CHAT_PREFIX"], L["CTX_NO_TARGET"]))
                        return
                    end
                    local targetName = UnitName("target")
                    local targetText = targetName
                    if UnitIsPlayer("target") then
                        local lvl = UnitLevel("target")
                        local race = UnitRace("target")
                        local class = UnitClass("target")
                        if lvl and race and class then
                            targetText = string.format("%s %d %s %s", targetName, lvl, race, class)
                        end
                    end
                    editBox:Insert(targetText)
                end,
                datetime = function()
                    editBox:Insert(date("%Y-%m-%d %H:%M:%S"))
                end,
                selfName = function()
                    editBox:Insert(UnitName("player"))
                end,
                hyperlink = function()
                    NotesContextMenu:ShowHyperlinkDialog(editBox)
                end,
                waypoint = function()
                    NotesContextMenu:ShowWaypointDialog(editBox)
                end,
                location = function()
                    local mapID, x, y = OneWoW.Location.GetPlayerLocation()
                    if not mapID then
                        print(string.format(L["NOTES_CHAT_PREFIX"], L["CTX_CANNOT_DETERMINE_LOCATION"]))
                        return
                    end
                    if not x then
                        print(string.format(L["NOTES_CHAT_PREFIX"], L["CTX_CANNOT_GET_POSITION"]))
                        return
                    end
                    local waypoint = string.format("(map=%d %.2f %.2f Location)", mapID, x, y)
                    local converted = ns.NotesHyperlinks:ConvertManualLinks(waypoint)
                    editBox:Insert(converted)
                    print(string.format(L["NOTES_CHAT_PREFIX"], string.format(L["CTX_LOCATION_INSERTED"], mapID, x, y)))
                end,
            }
            return {
                { text = L["CTX_INSERT_TARGET"], value = "target" },
                { text = L["CTX_INSERT_DATETIME"], value = "datetime" },
                { text = L["CTX_INSERT_SELF"], value = "selfName" },
                { text = L["CTX_INSERT_HYPERLINK"], value = "hyperlink" },
                { text = L["CTX_INSERT_WAYPOINT"], value = "waypoint" },
                { text = L["CTX_ADD_CURRENT_LOCATION"], value = "location" },
            }
        end,
        onSelect = function(value)
            local fn = actions[value]
            if fn then fn() end
        end,
    })
end

function NotesContextMenu:ShowHyperlinkDialog(editBox)
    local dlg = GetHyperlinkDialog()
    dlg.targetEditBox = editBox
    dlg.valueEditBox:SetText("")
    dlg:SelectLinkType("item")
    dlg:Show()
    dlg.valueEditBox:SetFocus()
end

function NotesContextMenu:ShowWaypointDialog(editBox)
    local dlg = GetWaypointDialog()
    dlg.targetEditBox = editBox
    dlg.mapEditBox:SetText("0")
    dlg.xEditBox:SetText("")
    dlg.yEditBox:SetText("")
    dlg.descEditBox:SetText("")
    dlg:Show()
    dlg.mapEditBox:SetFocus()
end
