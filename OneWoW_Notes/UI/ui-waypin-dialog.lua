local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local C_Timer = C_Timer
local Visual = ns.WayPinsVisual

-- ============================================================================
-- OneWay Pin create / edit dialog
-- ============================================================================

ns.UI = ns.UI or {}

local PREVIEW_SIZE = 32
local DIALOG_WIDTH = 460
local DIALOG_PAD = 14
-- Titlebar + Save/Cancel row (CreateDialog buttonRowHeight = 28+10+10).
local DIALOG_CHROME = C.GUI.TITLEBAR_HEIGHT + 48

local dialog
local fields = {}
local editingID
local previewReady = false
local previewTimer
local LayoutDialog
local PREVIEW_DELAY = 1

local function AsNumber(v)
    if type(v) == "number" then
        return v
    end
    if type(v) == "string" then
        return tonumber(v)
    end
    return nil
end

local function UsePackLook()
    return fields.packPin and fields.usePackLookCb:GetChecked()
end

local function CurrentLook()
    return UsePackLook() and fields.inheritedLook or fields.look
end

local function ClearEditorFocus()
    if fields.title then
        fields.title:ClearFocus()
    end
    if fields.description then
        fields.description:ClearFocus()
    end
    if fields.mapID then
        fields.mapID:ClearFocus()
    end
    if fields.x then
        fields.x:ClearFocus()
    end
    if fields.y then
        fields.y:ClearFocus()
    end
end

local function ReadNumber(box, fallback)
    return AsNumber(box:GetSearchText()) or fallback
end

local function CancelPreviewTimer()
    if previewTimer then
        previewTimer:Cancel()
        previewTimer = nil
    end
end

local function CollectDraft()
    local mapID = ReadNumber(fields.mapID, fields.mapIDValue)
    local x = ReadNumber(fields.x, fields.xValue)
    local y = ReadNumber(fields.y, fields.yValue)
    if not mapID or not x or not y then
        return nil
    end
    local look = CurrentLook()
    return {
        id          = editingID,
        title       = fields.title:GetSearchText(),
        description = fields.description:GetSearchText(),
        mapID       = mapID,
        x           = x,
        y           = y,
        iconDesign  = look.iconDesign,
        icon        = look.icon,
        bg          = look.bg,
        effect      = look.effect,
        mapSize     = look.mapSize,
        minimapSize = look.minimapSize,
        storage     = fields.storageValue or "account",
        source      = fields.source or "manual",
        sourceKey   = fields.sourceKey,
        packId      = fields.packId,
        packPinId   = fields.packPinId,
        usePackLook = UsePackLook(),
        showOnList     = fields.showOnListCb:GetChecked() and true or false,
        showOnWorld    = fields.showOnWorldCb:GetChecked() and true or false,
        showOnMinimap  = fields.showOnMinimapCb:GetChecked() and true or false,
    }
end

local function ApplyPreviewDraft()
    previewTimer = nil
    if not previewReady or not dialog or not dialog.frame:IsShown() then
        return
    end
    local draft = CollectDraft()
    if not draft then
        ns.WayPinsMap:ClearPreviewDraft()
        return
    end
    ns.WayPinsMap:SetPreviewDraft(draft)
end

local function SchedulePreview()
    if not previewReady or fields.packLook then return end
    CancelPreviewTimer()
    previewTimer = C_Timer.NewTimer(PREVIEW_DELAY, ApplyPreviewDraft)
end

local function RefreshLook()
    Visual.Apply(fields.preview, CurrentLook(), { size = PREVIEW_SIZE })
    SchedulePreview()
end

local function OpenDesigner()
    ClearEditorFocus()
    local draft = fields.look
    OneWoW_GUI:ShowIconPickerDialog({
        current = Visual.DesignerSeed(CurrentLook()),
        scene = "pin",
        special = { pins = true },
        allowClear = true,
        onAccept = function(design)
            if not previewReady or fields.look ~= draft then return end
            draft.iconDesign = design
            fields.usePackLookCb:SetChecked(fields.packPin and design == nil)
            RefreshLook()
        end,
    })
end

local function SaveFromDialog()
    ClearEditorFocus()
    CancelPreviewTimer()
    ns.WayPinsMap:ClearPreviewDraft()
    if fields.packLook then
        if fields.packId then
            ns.WayPinPacks:SetLook(fields.packId, fields.look)
        end
        dialog.frame:Hide()
        return
    end
    local payload = CollectDraft()
    if not payload then
        return
    end
    if editingID and ns.WayPins:GetPin(editingID) then
        local existing = ns.WayPins:GetPin(editingID)
        payload.created = existing.created
        payload.source = existing.source or payload.source
        payload.sourceKey = existing.sourceKey or payload.sourceKey
        ns.WayPins:Save(editingID, payload)
    elseif fields.packPin and fields.packId then
        local newId = ns.WayPinPacks:AddPin(fields.packId, payload)
        if newId then
            ns.UI.SelectWayPin(newId)
        end
    else
        ns.WayPins:Add(payload)
    end
    dialog.frame:Hide()
end

local function CreateFilterDropdown(parent, labelPrefix, width, height, menuHeight)
    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width = width,
        height = height,
    })
    dropdown._options = {}
    dropdown._value = nil
    dropdown._displayText = ""
    local prefix = labelPrefix or ""

    local function RefreshText()
        if prefix ~= "" then
            textFS:SetText(prefix .. ": " .. dropdown._displayText)
        else
            textFS:SetText(dropdown._displayText)
        end
    end

    function dropdown:SetOptions(options)
        self._options = options
    end

    function dropdown:SetSelected(value)
        for _, opt in ipairs(self._options) do
            if opt.value == value then
                self._value = value
                self._displayText = opt.text
                self._activeValue = value
                RefreshText()
                return
            end
        end
    end

    function dropdown:GetValue()
        return self._value
    end

    function dropdown:ClosePopup()
        if self._menu and self._menu:IsShown() then
            self._menu:Hide()
        end
    end

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        menuHeight = menuHeight,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(dropdown._options) do
                tinsert(items, {
                    value = opt.value,
                    text = opt.text,
                    rightText = opt.rightText,
                })
            end
            return items
        end,
        onSelect = function(value, displayText)
            dropdown._value = value
            dropdown._displayText = displayText
            dropdown._activeValue = value
            RefreshText()
            if dropdown.onSelect then
                dropdown.onSelect(value, displayText)
            end
        end,
        getActiveValue = function()
            return dropdown._value
        end,
    })
    return dropdown
end

local function EnsureDialog()
    if dialog then return dialog end

    dialog = OneWoW_GUI:CreateDialog({
        name   = "OneWoW_NotesWayPinDialog",
        title  = L["WAYPINS_DIALOG_TITLE"],
        width  = DIALOG_WIDTH,
        height = 400,
        buttons = {
            { text = SAVE, onClick = function() SaveFromDialog() end },
            { text = CANCEL, onClick = function(f) f:Hide() end },
        },
        relayout = function()
            if LayoutDialog then LayoutDialog() end
        end,
    })

    local content = dialog.contentFrame

    local function Place(frame, x, y)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", content, "TOPLEFT", x, y)
    end

    local function PlaceWide(frame, y)
        Place(frame, DIALOG_PAD, y)
        frame:SetPoint("TOPRIGHT", content, "TOPRIGHT", -DIALOG_PAD, y)
    end

    local function PlaceCheck(check, y)
        check.label:SetWordWrap(true)
        check:SetLabelWidth(DIALOG_WIDTH - 2 * DIALOG_PAD - check:GetWidth() - check._labelGap)
        local height = check:GetMeasuredHeight()
        Place(check, DIALOG_PAD, y - (height - check:GetHeight()) / 2)
        return y - height - 4
    end

    fields.nameLabel = OneWoW_GUI:CreateFS(content, 12)
    fields.nameLabel:SetText(NAME)
    OneWoW_GUI:BindThemeColor(fields.nameLabel, "text", "TEXT_PRIMARY")
    fields.title = OneWoW_GUI:CreateEditBox(content, {
        placeholderText = L["WAYPINS_UNTITLED"],
        maxLetters = 80,
        onTextChanged = function()
            SchedulePreview()
        end,
    })

    fields.descLabel = OneWoW_GUI:CreateFS(content, 12)
    fields.descLabel:SetText(DESCRIPTION)
    OneWoW_GUI:BindThemeColor(fields.descLabel, "text", "TEXT_PRIMARY")
    fields.description = OneWoW_GUI:CreateEditBox(content, {
        maxLetters = 240,
        onTextChanged = function()
            SchedulePreview()
        end,
    })

    fields.coordLabel = OneWoW_GUI:CreateFS(content, 12)
    fields.coordLabel:SetText(L["WAYPINS_COORDS"])
    OneWoW_GUI:BindThemeColor(fields.coordLabel, "text", "TEXT_PRIMARY")
    fields.mapID = OneWoW_GUI:CreateEditBox(content, {
        width = 90, maxLetters = 8, showClear = false,
        onTextChanged = function()
            local n = AsNumber(fields.mapID:GetSearchText())
            if n then
                fields.mapIDValue = n
            end
            SchedulePreview()
        end,
    })
    fields.mapID:SetNumeric(true)

    fields.x = OneWoW_GUI:CreateEditBox(content, {
        width = 90, maxLetters = 8, showClear = false,
        onTextChanged = function()
            local n = AsNumber(fields.x:GetSearchText())
            if n then
                fields.xValue = n
            end
            SchedulePreview()
        end,
    })

    fields.y = OneWoW_GUI:CreateEditBox(content, {
        width = 90, maxLetters = 8, showClear = false,
        onTextChanged = function()
            local n = AsNumber(fields.y:GetSearchText())
            if n then
                fields.yValue = n
            end
            SchedulePreview()
        end,
    })

    local storeDD = CreateFilterDropdown(content, L["LABEL_STORAGE"], 180, 24)
    storeDD:SetOptions({
        { text = L["UI_STORAGE_ACCOUNT"], value = "account" },
        { text = CHARACTER, value = "character" },
    })
    storeDD.onSelect = function(value)
        fields.storageValue = value
    end
    fields.storageDD = storeDD

    fields.showOnListCb = OneWoW_GUI:CreateCheckbox(content, {
        label = L["WAYPINS_SHOW_ON_LIST"],
        checked = true,
    })
    fields.showOnWorldCb = OneWoW_GUI:CreateCheckbox(content, {
        label = L["WAYPINS_SHOW_WORLD"],
        checked = true,
        onClick = SchedulePreview,
    })
    fields.showOnMinimapCb = OneWoW_GUI:CreateCheckbox(content, {
        label = L["WAYPINS_SHOW_MINIMAP"],
        checked = true,
        onClick = SchedulePreview,
    })

    fields.usePackLookCb = OneWoW_GUI:CreateCheckbox(content, {
        label = L["WAYPINS_USE_PACK_LOOK"],
        checked = true,
        onClick = RefreshLook,
    })

    fields.preview = OneWoW_GUI:CreateChromeButton(content, {
        chrome = false,
        width = PREVIEW_SIZE,
        height = PREVIEW_SIZE,
        onClick = OpenDesigner,
    })
    fields.designer = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["ICON_DESIGNER"],
        onClick = OpenDesigner,
    })
    fields.designer:SetPoint("LEFT", fields.preview, "RIGHT", PREVIEW_SIZE, 0)

    fields.warn = OneWoW_GUI:CreateFS(content, 10)
    fields.warn:SetJustifyH("LEFT")
    fields.warn:SetWordWrap(true)
    fields.warn:SetText(L["WAYPINS_LAYERS_WARN"])
    OneWoW_GUI:BindThemeColor(fields.warn, "text", "TEXT_MUTED")

    fields.deleteBtn = OneWoW_GUI:CreateFitTextButton(content, {
        text = DELETE,
        height = 24,
        onClick = function()
            CancelPreviewTimer()
            ns.WayPinsMap:ClearPreviewDraft()
            if editingID then
                local pin = ns.WayPins:GetPin(editingID)
                if pin and ns.WayPinPacks:IsPackPinId(editingID) then
                    ns.WayPinsMap:ConfirmReturnFromPack(pin)
                else
                    ns.WayPins:Remove(editingID)
                end
            end
            dialog.frame:Hide()
        end,
    })
    fields.deleteBtn:Hide()

    LayoutDialog = function()
        local y = -10
        local packLook = fields.packLook
        local packPin = fields.packPin
        local showIdentity = not packLook

        fields.nameLabel:SetShown(showIdentity)
        fields.title:SetShown(showIdentity)
        fields.descLabel:SetShown(showIdentity)
        fields.description:SetShown(showIdentity)
        fields.coordLabel:SetShown(showIdentity)
        fields.mapID:SetShown(showIdentity)
        fields.x:SetShown(showIdentity)
        fields.y:SetShown(showIdentity)
        fields.storageDD:SetShown(showIdentity and not packPin)
        fields.usePackLookCb:SetShown(packPin)
        fields.showOnListCb:SetShown(showIdentity)
        fields.showOnWorldCb:SetShown(showIdentity)
        fields.showOnMinimapCb:SetShown(showIdentity)

        if showIdentity then
            Place(fields.nameLabel, DIALOG_PAD, y)
            y = y - fields.nameLabel:GetStringHeight() - 4

            PlaceWide(fields.title, y)
            y = y - fields.title:GetHeight() - 6

            Place(fields.descLabel, DIALOG_PAD, y)
            y = y - fields.descLabel:GetStringHeight() - 4

            PlaceWide(fields.description, y)
            y = y - fields.description:GetHeight() - 6

            Place(fields.coordLabel, DIALOG_PAD, y)
            y = y - fields.coordLabel:GetStringHeight() - 4

            Place(fields.mapID, DIALOG_PAD, y)
            fields.x:ClearAllPoints()
            fields.x:SetPoint("LEFT", fields.mapID, "RIGHT", 8, 0)
            fields.y:ClearAllPoints()
            fields.y:SetPoint("LEFT", fields.x, "RIGHT", 8, 0)
            y = y - fields.mapID:GetHeight() - 6

            if packPin then
                y = PlaceCheck(fields.usePackLookCb, y)
            else
                Place(fields.storageDD, DIALOG_PAD, y)
                y = y - fields.storageDD:GetHeight() - 4
            end
            y = PlaceCheck(fields.showOnListCb, y)
            y = PlaceCheck(fields.showOnWorldCb, y)
            y = PlaceCheck(fields.showOnMinimapCb, y)
        end

        Place(fields.preview, DIALOG_PAD + PREVIEW_SIZE / 2, y - PREVIEW_SIZE / 2)
        y = y - PREVIEW_SIZE * 2 - 6
        PlaceWide(fields.warn, y)
        fields.warn:SetWidth(DIALOG_WIDTH - DIALOG_PAD * 2)
        y = y - math.max(fields.warn:GetStringHeight(), 16) - 8

        if fields.deleteBtn:IsShown() then
            Place(fields.deleteBtn, DIALOG_PAD, y)
            y = y - fields.deleteBtn:GetHeight() - 8
        end

        local contentH = -y + 8
        local h = DIALOG_CHROME + contentH
        local maxH = math.floor(UIParent:GetHeight() * 0.9)
        if h > maxH then
            h = maxH
        end
        dialog.frame:SetHeight(h)
    end

    dialog.frame:HookScript("OnHide", function()
        previewReady = false
        CancelPreviewTimer()
        ns.WayPinsMap:ClearPreviewDraft()
        Visual.Hide(fields.preview)
        fields.storageDD:ClosePopup()
    end)

    LayoutDialog()
    return dialog
end

--- Open the create/edit dialog. `seed` may be an existing pin or a coord draft.
---@param seed table|nil
function ns.UI.OpenWayPinDialog(seed)
    if not Visual.Enabled() then return end
    EnsureDialog()
    previewReady = false
    CancelPreviewTimer()
    ns.WayPinsMap:ClearPreviewDraft()
    seed = seed or {}
    editingID = seed.id
    fields.packLook = seed.packLook == true
    fields.packPin = seed.packId ~= nil and not fields.packLook
    fields.packId = seed.packId
    fields.packPinId = seed.packPinId
    fields.usePackLookCb:SetChecked(fields.packPin and seed.usePackLook ~= false)
    local pack = fields.packPin and ns.WayPinPacks:GetPack(fields.packId)
    fields.inheritedLook = pack and ns.WayPinPacks:LookForPaint(pack)
    fields.look = ns.WayPinPacks:LookForPaint(UsePackLook() and pack or seed)
    fields.source = seed.source
    fields.sourceKey = seed.sourceKey
    fields.storageValue = seed.storage == "character" and "character" or "account"
    fields.storageDD:SetSelected(fields.storageValue)
    fields.mapIDValue = AsNumber(seed.mapID)
    fields.xValue = AsNumber(seed.x)
    fields.yValue = AsNumber(seed.y)

    fields.title:SetText(seed.title or "")
    fields.description:SetText(seed.description or "")
    fields.mapID:SetText(fields.mapIDValue and tostring(fields.mapIDValue) or "")
    fields.x:SetText(fields.xValue and string.format("%.2f", fields.xValue) or "")
    fields.y:SetText(fields.yValue and string.format("%.2f", fields.yValue) or "")
    fields.showOnListCb:SetChecked(seed.showOnList ~= false)
    fields.showOnWorldCb:SetChecked(seed.showOnWorld ~= false)
    fields.showOnMinimapCb:SetChecked(seed.showOnMinimap ~= false)

    if fields.packLook then
        fields.deleteBtn:Hide()
        dialog.titleBar:SetTitle(L["WAYPINS_PACK_LOOK"])
    elseif editingID then
        fields.deleteBtn:Show()
        if fields.packPin then
            fields.deleteBtn:SetFitText(L["WAYPINS_REMOVE_FROM_PACK"])
        else
            fields.deleteBtn:SetFitText(DELETE)
        end
        dialog.titleBar:SetTitle(L["WAYPINS_DIALOG_EDIT"])
    else
        fields.deleteBtn:Hide()
        dialog.titleBar:SetTitle(L["WAYPINS_DIALOG_TITLE"])
    end

    RefreshLook()
    fields.preview:Show()
    LayoutDialog()
    dialog.frame:Show()
    dialog.frame:Raise()
    previewReady = true
end
function ns.UI.CloseWayPinDialog()
    if dialog and dialog.frame then
        dialog.frame:Hide()
    end
end
