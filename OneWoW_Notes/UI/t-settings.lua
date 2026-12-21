local ADDON_NAME, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

local PAD = 15
local GAP = OneWoW_GUI:SettingsPageGap()
local BTN_H = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT

local emptyConfirm

local function WrapHeight(fs, width)
    fs:SetWidth(width)
    local text = fs:GetText()
    if text and text ~= "" then
        fs:SetText(text)
    end
    local h = fs:GetStringHeight() or 0
    if h < 1 then
        local _, size = fs:GetFont()
        h = (size or 12) + 2
    end
    return h
end

local function TextWidth(card)
    local width = (card:GetWidth() or 0) - (PAD * 2)
    if width < 40 then width = 180 end
    return width
end

local function MakeCard(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
end

local function AddTitle(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 16)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function AddBody(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetSpacing(3)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function AddLabel(parent, text)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    return fs
end

local function OptionalBody(parent, key)
    local text = OneWoW.Locale:GetOptional(ADDON_NAME, key)
    if not text or text == "" then return nil end
    return AddBody(parent, text)
end

local function PlaceText(card, fs, y, width, gapAfter)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, y)
    return y - WrapHeight(fs, width) - (gapAfter or 0)
end

local function PlaceToggle(card, y, width, spec)
    card._settingToggles = card._settingToggles or {}
    local row = card._settingToggles[spec.label]
    if not row then
        local nextY, refresh, refs = OneWoW_GUI:CreateToggleRow(card, {
            yOffset = y,
            contentWidth = width + (PAD * 2),
            label = spec.label,
            description = spec.description,
            value = spec.value,
            onValueChange = spec.onValueChange,
        })
        row = { refresh = refresh, refs = refs, nextY = nextY, y = y }
        card._settingToggles[spec.label] = row
        return nextY
    end
    row.refresh(true, spec.value)
    local refs = row.refs
    if refs.label then
        refs.label:ClearAllPoints()
        refs.label:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y)
    end
    if refs.button then
        refs.button:ClearAllPoints()
        refs.button:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, y)
    end
    local delta = y - (row.y or y)
    return (row.nextY or y) + delta
end

local function PlaceCheck(card, check, y, width)
    local gap = check._labelGap or 4
    local boxW = check:GetWidth() or 32
    local labelW = width - boxW - gap
    if labelW < 40 then labelW = 40 end
    check.label:SetWordWrap(true)
    check:SetLabelWidth(labelW)
    local textH = check.label:GetStringHeight() or 0
    local boxH = check:GetHeight() or 19
    check.label:ClearAllPoints()
    if textH > boxH then
        check.label:SetPoint("TOPLEFT", check, "TOPRIGHT", gap, 1)
    else
        check.label:SetPoint("LEFT", check, "RIGHT", gap, 0)
    end
    local extraH = textH - boxH
    if extraH < 0 then extraH = 0 end
    check:SetHitRectInsets(0, -(gap + labelW), 0, -extraH)
    local checkH = textH
    if boxH > checkH then checkH = boxH end
    check:ClearAllPoints()
    check:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, y)
    return y - checkH
end

local function PlaceButton(card, btn, y)
    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, y)
    return y - (btn:GetHeight() or BTN_H)
end

local function PlaceDropdown(card, dropdown, y, width)
    dropdown:ClearAllPoints()
    dropdown:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, y)
    dropdown:SetWidth(width)
    return y - (dropdown:GetHeight() or BTN_H)
end

function ns.UI.CreateSettingsTab(parent)
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_NotesSettingsScroll")
    local PinSupport = ns.PinSupport
    local cards = {}

    local displayCard = MakeCard(content)
    local displayTitle = AddTitle(displayCard, DISPLAY)
    local scaleDesc = AddBody(displayCard, L["SETTINGS_PINNED_SCALE_DESC"])
    local scaleLabel = AddLabel(displayCard, L["SETTINGS_PINNED_SCALE"])
    local scaleSlider = OneWoW_GUI:CreateSlider(displayCard, {
        width = 240,
        minVal = PinSupport.SCALE_MIN,
        maxVal = PinSupport.SCALE_MAX,
        step = PinSupport.SCALE_STEP,
        currentVal = PinSupport.ClampScalePercent(ns.db.global.pinnedScale),
        fmt = "%d%%",
        onChange = function(val)
            ns.db.global.pinnedScale = PinSupport.ClampScalePercent(val)
            PinSupport.ApplyAllPinScales()
        end,
    })
    function displayCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, displayTitle, y, width, 8)
        y = PlaceText(self, scaleDesc, y, width, 8)
        y = PlaceText(self, scaleLabel, y, width, 6)
        scaleSlider:ClearAllPoints()
        scaleSlider:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
        scaleSlider:SetWidth(width)
        y = y - (scaleSlider:GetHeight() or 36) - PAD
        return math.abs(y)
    end
    tinsert(cards, displayCard)

    local waypinsCard = MakeCard(content)
    local waypinsTitle = AddTitle(waypinsCard, L["TAB_WAYPINS"])
    local waypinsName = AddLabel(waypinsCard, L["WAYPINS_SETTINGS_TITLE"])
    local waypinsDesc = AddBody(waypinsCard, L["WAYPINS_SETTINGS_HINT"])
    local waypinsBtn = OneWoW_GUI:CreateFitTextButton(waypinsCard, {
        text = SETTINGS,
        height = BTN_H,
        onClick = function()
            ns.UI.OpenWayPinSettings()
        end,
    })
    function waypinsCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, waypinsTitle, y, width, 8)
        y = PlaceText(self, waypinsName, y, width, 6)
        y = PlaceText(self, waypinsDesc, y, width, 8)
        y = PlaceButton(self, waypinsBtn, y)
        y = y - PAD
        return math.abs(y)
    end
    tinsert(cards, waypinsCard)

    local detCard = MakeCard(content)
    local detTitle = AddTitle(detCard, L["SETTINGS_DETECTION"])
    function detCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, detTitle, y, width, 8)
        y = PlaceToggle(self, y, width, {
            label = L["SETTINGS_ZONE_ALERTS"],
            description = L["SETTINGS_ZONE_ALERTS_DESC"],
            value = ns.Zones:IsScanning(),
            onValueChange = function(on)
                if on then
                    ns.Zones:EnableScanning()
                else
                    ns.Zones:DisableScanning()
                end
            end,
        })
        y = y - GAP
        y = PlaceToggle(self, y, width, {
            label = L["SETTINGS_ZONE_PINNED_WINDOW"],
            description = L["SETTINGS_ZONE_PINNED_WINDOW_DESC"],
            value = ns.Zones:IsPinnedWindowEnabled(),
            onValueChange = function(on)
                ns.Zones:SetPinnedWindowEnabled(on and true or false)
            end,
        })
        y = y - PAD
        return math.abs(y)
    end
    tinsert(cards, detCard)

    local colCard = MakeCard(content)
    local colTitle = AddTitle(colCard, L["TAB_COLLECTIBLES"])
    local captureLabel = AddLabel(colCard, L["SETTINGS_COLLECTIBLE_CAPTURE"])
    local captureDesc = OptionalBody(colCard, "SETTINGS_COLLECTIBLE_CAPTURE_DESC")
    local captureDD = ns.UI.CreateThemedDropdown(colCard, nil, 160, BTN_H)
    captureDD:SetOptions({
        { text = OFF,                             value = "off"    },
        { text = L["COLLECTIBLE_CAPTURE_PROMPT"], value = "prompt" },
        { text = L["COLLECTIBLE_CAPTURE_AUTO"],   value = "auto"   },
    })
    captureDD:SetSelected(ns.CollectiblesMerchant:GetCaptureMode())
    captureDD.onSelect = function(value)
        ns.CollectiblesMerchant:SetCaptureMode(value)
    end
    local deleteDesc = OptionalBody(colCard, "SETTINGS_AUTODELETE_DESC")
    local ttlLabel = AddLabel(colCard, L["SETTINGS_AUTODELETE_TTL"])
    local ttlDD = ns.UI.CreateThemedDropdown(colCard, nil, 160, BTN_H)
    ttlDD:SetOptions({
        { text = L["COLLECTIBLE_TTL_IMMEDIATE"], value = 0  },
        { text = string.format(D_DAYS, 1),       value = 1  },
        { text = string.format(D_DAYS, 7),       value = 7  },
        { text = string.format(D_DAYS, 14),      value = 14 },
    })
    ttlDD:SetSelected(ns.Collectibles:GetPurgeTTLDays())
    ttlDD.onSelect = function(value)
        ns.Collectibles:SetPurgeTTLDays(value)
    end
    local emptyBtn = OneWoW_GUI:CreateFitTextButton(colCard, {
        text = L["COLLECTIBLE_EMPTY_DELETE_LIST"],
        height = BTN_H,
        onClick = function()
            local count = ns.Collectibles:CountDeleteList()
            local message = string.format(L["POPUP_EMPTY_DELETE_LIST"], count)
            if not emptyConfirm then
                emptyConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_NotesEmptyDeleteList",
                    title = L["COLLECTIBLE_EMPTY_DELETE_LIST"],
                    message = message,
                    buttons = {
                        {
                            text = DELETE,
                            onClick = function(dlg)
                                dlg:Hide()
                                ns.Collectibles:EmptyDeleteList()
                                if ns.UI.RefreshCollectiblesList then
                                    ns.UI.RefreshCollectiblesList()
                                end
                            end,
                        },
                        {
                            text = CANCEL,
                            onClick = function(dlg)
                                dlg:Hide()
                            end,
                        },
                    },
                })
            else
                emptyConfirm.messageLabel:SetText(message)
            end
            emptyConfirm.frame:Show()
            emptyConfirm.frame:Raise()
        end,
    })
    function colCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, colTitle, y, width, 8)
        y = PlaceText(self, captureLabel, y, width, 6)
        if captureDesc then
            y = PlaceText(self, captureDesc, y, width, 8)
        end
        y = PlaceDropdown(self, captureDD, y, width)
        y = y - GAP
        y = PlaceToggle(self, y, width, {
            label = L["SETTINGS_AUTODELETE"],
            description = L["SETTINGS_AUTODELETE_DESC"],
            value = ns.Collectibles:IsAutoDeleteEnabled(),
            onValueChange = function(on)
                ns.Collectibles:SetAutoDeleteEnabled(on and true or false)
            end,
        })
        y = y - GAP
        y = PlaceText(self, ttlLabel, y, width, 6)
        y = PlaceDropdown(self, ttlDD, y, width)
        y = y - 8
        y = PlaceButton(self, emptyBtn, y)
        y = y - PAD
        return math.abs(y)
    end
    tinsert(cards, colCard)

    local layingOut = false
    local lastW = 0
    local function Relayout()
        OneWoW_GUI:LayoutSettingsCards(content, cards)
    end
    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        layingOut = true
        lastW = w or 0
        Relayout()
        layingOut = false
    end)
    layingOut = true
    Relayout()
    layingOut = false
    C_Timer.After(0, function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end)
    parent.Activate = function()
        if layingOut then return end
        layingOut = true
        Relayout()
        layingOut = false
    end
end
