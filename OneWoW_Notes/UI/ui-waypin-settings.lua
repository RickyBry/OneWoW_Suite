local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

local PAD = 15
local GAP = OneWoW_GUI:SettingsPageGap()
local BTN_H = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT
local WORLD_SIZE_DEFAULT = 22
local MINIMAP_SIZE_DEFAULT = 16

local dialog
local syncFns = {}
local layingOut = false
local lastW = 0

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

local function PlaceText(card, fs, y, width, gapAfter)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, y)
    return y - WrapHeight(fs, width) - (gapAfter or 0)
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

local function SliderBlock(slider)
    local h = slider:GetHeight() or 18
    local extra = 14
    if slider.Low then
        local lowH = slider.Low:GetStringHeight() or 0
        if lowH + 2 > extra then extra = lowH + 2 end
    end
    return h + extra
end

local function LayoutSettings()
    if not dialog or not dialog.cards then return end
    OneWoW_GUI:LayoutSettingsCards(dialog.scrollContent, dialog.cards)
end

local function RefreshMap()
    if ns.WayPinsMap then
        ns.WayPinsMap:Refresh()
    end
end

local function SyncCompanion()
    if ns.WayPinsCompanion then
        ns.WayPinsCompanion:Sync()
    end
end

local function AddToggleCard(parent, cards, labelKey, descKey, isOn, apply)
    local card = MakeCard(parent)
    local refresh, refs, builtY, builtNext
    function card:Measure()
        local width = TextWidth(self)
        local y = -PAD
        if not refs then
            builtY = y
            builtNext, refresh, refs = OneWoW_GUI:CreateToggleRow(self, {
                yOffset = y,
                contentWidth = width + (PAD * 2),
                label = L[labelKey],
                description = L[descKey],
                value = isOn(),
                onValueChange = function(on)
                    apply(on and true or false)
                end,
            })
            y = builtNext
        else
            refresh(true, isOn() and true or false)
            y = builtNext + (y - builtY)
        end
        y = y - PAD
        return math.abs(y)
    end
    tinsert(cards, card)
    tinsert(syncFns, function()
        if refresh then
            refresh(true, isOn() and true or false)
        end
    end)
end

function ns.UI.SyncWayPinSettings()
    for _, fn in ipairs(syncFns) do
        fn()
    end
    if ns.UI.SyncWaypinMapClick then
        ns.UI.SyncWaypinMapClick()
    end
end

local function EnsureDialog()
    if dialog then return dialog end
    wipe(syncFns)

    dialog = OneWoW_GUI:CreateDialog({
        name    = "OneWoW_NotesWayPinSettings",
        title   = L["WAYPINS_SETTINGS_TITLE"],
        width   = 520,
        height  = 720,
        buttons = {
            { text = CLOSE, onClick = function(f) f:Hide() end },
        },
        relayout = function()
            if layingOut then return end
            layingOut = true
            LayoutSettings()
            layingOut = false
        end,
    })

    local host = OneWoW_GUI:CreatePageHost(dialog.contentFrame)
    local _, content = OneWoW_GUI:CreateSettingsPage(host, "OneWoW_NotesWayPinSettingsScroll")
    dialog.scrollContent = content
    local cards = {}

    AddToggleCard(
        content, cards,
        "TAB_WAYPINS",
        "SETTINGS_WAYPINS_ENABLED_DESC",
        function() return ns.WayPinsVisual.Enabled() end,
        function(on)
            OneWoW_Notes_API.SetWayPinsEnabled(on)
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_SHOW_WORLD",
        "SETTINGS_WAYPINS_WORLD_DESC",
        function() return ns.db.global.waypinShowWorld ~= false end,
        function(on)
            ns.db.global.waypinShowWorld = on
            RefreshMap()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_SHOW_MINIMAP",
        "SETTINGS_WAYPINS_MINIMAP_DESC",
        function() return ns.db.global.waypinShowMinimap ~= false end,
        function(on)
            ns.db.global.waypinShowMinimap = on
            RefreshMap()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_SHOW_MAP_PANEL",
        "SETTINGS_WAYPINS_MAP_PANEL_DESC",
        function() return ns.db.global.waypinShowMapPanel ~= false end,
        function(on)
            ns.db.global.waypinShowMapPanel = on
            if ns.WayPinsMapPanel then
                ns.WayPinsMapPanel:Sync()
            end
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_SHOW_ZONE_LIST",
        "SETTINGS_WAYPINS_ZONE_LIST_DESC",
        function() return ns.db.global.waypinShowZoneList ~= false end,
        function(on)
            ns.db.global.waypinShowZoneList = on
            SyncCompanion()
        end
    )

    do
        local card = MakeCard(content)
        local title = AddLabel(card, L["WAYPINS_DIALOG_COLOR"])
        local desc = AddBody(card, L["WAYPINS_DIALOG_COLOR_DESC"])
        local modeDD = ns.UI.CreateThemedDropdown(card, nil, 220, 26)
        modeDD:SetOptions({
            { text = L["WAYPINS_DIALOG_COLOR_THEME"], value = "theme" },
            { text = L["WAYPINS_DIALOG_COLOR_ZONE"], value = "zone" },
            { text = L["WAYPINS_DIALOG_COLOR_CUSTOM"], value = "custom" },
        })
        local colorOpts = {}
        for key, colorData in pairs(ns.Config.PIN_COLORS) do
            if key ~= "sync" then
                colorOpts[#colorOpts + 1] = { text = colorData.name, value = key }
            end
        end
        table.sort(colorOpts, function(a, b) return a.text < b.text end)
        local colorDD = ns.UI.CreateThemedDropdown(card, nil, 220, 26)
        colorDD:SetOptions(colorOpts)
        local function ApplyDialogColor()
            if ns.WayPinsCompanion and ns.WayPinsCompanion.ApplyTheme then
                ns.WayPinsCompanion:ApplyTheme()
            end
        end
        modeDD.onSelect = function(value)
            ns.db.global.waypinDialogColor = value
            ApplyDialogColor()
            LayoutSettings()
        end
        colorDD.onSelect = function(value)
            ns.db.global.waypinDialogColorKey = value
            ApplyDialogColor()
        end
        modeDD:SetSelected(ns.db.global.waypinDialogColor or "theme")
        colorDD:SetSelected(ns.db.global.waypinDialogColorKey or "hunter")
        function card:Measure()
            local width = TextWidth(self)
            local mode = ns.db.global.waypinDialogColor or "theme"
            local y = -PAD
            y = PlaceText(self, title, y, width, 6)
            y = PlaceText(self, desc, y, width, 8)
            modeDD:ClearAllPoints()
            modeDD:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
            y = y - 26 - 8
            if mode == "custom" then
                colorDD:Show()
                colorDD:ClearAllPoints()
                colorDD:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
                y = y - 26
            else
                colorDD:Hide()
            end
            y = y - PAD
            return math.abs(y)
        end
        tinsert(cards, card)
        tinsert(syncFns, function()
            modeDD:SetSelected(ns.db.global.waypinDialogColor or "theme")
            colorDD:SetSelected(ns.db.global.waypinDialogColorKey or "hunter")
        end)
    end

    AddToggleCard(
        content, cards,
        "WAYPINS_HIDE_IN_INSTANCES",
        "SETTINGS_WAYPINS_HIDE_INSTANCES_DESC",
        function() return ns.db.global.waypinHideInInstances ~= false end,
        function(on)
            ns.db.global.waypinHideInInstances = on
            SyncCompanion()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_HIDE_IN_DELVES",
        "SETTINGS_WAYPINS_HIDE_DELVES_DESC",
        function() return ns.db.global.waypinHideInDelves ~= false end,
        function(on)
            ns.db.global.waypinHideInDelves = on
            SyncCompanion()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_HIDE_IN_PET_BATTLES",
        "SETTINGS_WAYPINS_HIDE_PET_BATTLES_DESC",
        function() return ns.db.global.waypinHideInPetBattles ~= false end,
        function(on)
            ns.db.global.waypinHideInPetBattles = on
            SyncCompanion()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_HIDE_IN_BATTLEGROUNDS",
        "SETTINGS_WAYPINS_HIDE_BATTLEGROUNDS_DESC",
        function() return ns.db.global.waypinHideInBattlegrounds ~= false end,
        function(on)
            ns.db.global.waypinHideInBattlegrounds = on
            SyncCompanion()
        end
    )

    AddToggleCard(
        content, cards,
        "WAYPINS_MAP_CLICK_MENU",
        "SETTINGS_WAYPINS_MAP_CLICK_MENU_DESC",
        function() return ns.WayPinsVisual.MapClickMenu() end,
        function(on)
            ns.db.global.waypinMapClickEnabled = on
        end
    )

    local clickCard = MakeCard(content)
    local clickTitle = AddTitle(clickCard, L["WAYPINS_MAP_CLICK"])
    local clickDesc = AddBody(clickCard, L["SETTINGS_WAYPINS_MAP_CLICK_DESC"])
    local clickDD = ns.UI.CreateThemedDropdown(clickCard, nil, 160, BTN_H)
    ns.UI.BindWaypinMapClickDropdown(clickDD)
    function clickCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, clickTitle, y, width, 8)
        y = PlaceText(self, clickDesc, y, width, 8)
        clickDD:ClearAllPoints()
        clickDD:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
        clickDD:SetWidth(width)
        y = y - (clickDD:GetHeight() or BTN_H) - PAD
        return math.abs(y)
    end
    tinsert(cards, clickCard)

    local sizeCard = MakeCard(content)
    local worldSizeLabel = AddLabel(sizeCard, L["WAYPINS_SIZE_WORLD"])
    local worldSlider = OneWoW_GUI:CreateRoundSlider(
        sizeCard, 220, 12, ns.WayPinsVisual.WorldSizeMax(), WORLD_SIZE_DEFAULT
    )
    worldSlider.formatValue = function(value)
        return string.format("%.0f", value)
    end
    worldSlider.onChange = function(val)
        ns.db.global.waypinWorldSize = val
        RefreshMap()
    end
    worldSlider:SetValue(ns.db.global.waypinWorldSize)
    local miniSizeLabel = AddLabel(sizeCard, L["WAYPINS_SIZE_MINIMAP"])
    local miniSlider = OneWoW_GUI:CreateRoundSlider(
        sizeCard, 220, 10, ns.WayPinsVisual.MinimapSizeMax(), MINIMAP_SIZE_DEFAULT
    )
    miniSlider.formatValue = function(value)
        return string.format("%.0f", value)
    end
    miniSlider.onChange = function(val)
        ns.db.global.waypinMinimapSize = val
        RefreshMap()
    end
    miniSlider:SetValue(ns.db.global.waypinMinimapSize)
    function sizeCard:Measure()
        local width = TextWidth(self)
        local y = -PAD
        y = PlaceText(self, worldSizeLabel, y, width, 4)
        worldSlider:ClearAllPoints()
        worldSlider:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
        worldSlider:SetWidth(width)
        y = y - SliderBlock(worldSlider) - GAP
        y = PlaceText(self, miniSizeLabel, y, width, 4)
        miniSlider:ClearAllPoints()
        miniSlider:SetPoint("TOPLEFT", self, "TOPLEFT", PAD, y)
        miniSlider:SetWidth(width)
        y = y - SliderBlock(miniSlider) - PAD
        return math.abs(y)
    end
    tinsert(cards, sizeCard)
    tinsert(syncFns, function()
        worldSlider:SetValue(ns.db.global.waypinWorldSize)
        miniSlider:SetValue(ns.db.global.waypinMinimapSize)
    end)

    AddToggleCard(
        content, cards,
        "WAYPINS_MINIMAP_ANIM",
        "SETTINGS_WAYPINS_MINIMAP_ANIM_DESC",
        function() return ns.db.global.waypinMinimapAnimate == true end,
        function(on)
            ns.db.global.waypinMinimapAnimate = on
            RefreshMap()
        end
    )

    dialog.cards = cards
    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        layingOut = true
        lastW = w or 0
        LayoutSettings()
        layingOut = false
    end)
    layingOut = true
    LayoutSettings()
    layingOut = false
    return dialog
end

function ns.UI.OpenWayPinSettings()
    EnsureDialog()
    ns.UI.SyncWayPinSettings()
    if not layingOut then
        layingOut = true
        LayoutSettings()
        layingOut = false
    end
    dialog.frame:Show()
    dialog.frame:Raise()
    C_Timer.After(0, function()
        if not dialog or layingOut then return end
        layingOut = true
        LayoutSettings()
        layingOut = false
    end)
end
