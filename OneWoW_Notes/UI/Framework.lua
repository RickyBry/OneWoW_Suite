local _, ns = ...

ns.UI = ns.UI or {}

local OneWoW_GUI = OneWoW_GUI

local mapClickDDs = {}

function ns.UI.BindWaypinMapClickDropdown(dd)
    local L = ns.L
    dd:SetOptions({
        { text = L["WAYPINS_MAP_CLICK_CTRL"], value = "ctrlRight" },
        { text = L["WAYPINS_MAP_CLICK_RIGHT"], value = "right" },
    })
    dd:SetSelected(ns.WayPinsVisual.MapClick())
    dd.onSelect = function(value)
        ns.db.global.waypinMapClick = value
        ns.UI.SyncWaypinMapClick()
    end
    tinsert(mapClickDDs, dd)
end

function ns.UI.SyncWaypinMapClick()
    local mode = ns.WayPinsVisual.MapClick()
    for _, dd in ipairs(mapClickDDs) do
        dd:SetSelected(mode)
    end
end
local MEDIA = OneWoW_GUI.Constants.MEDIA_BASE
local GLYPH = MEDIA .. "Icons\\tga_32\\"
ns.UI.Glyph = {
    categories = GLYPH .. "categories.tga",
    sort = GLYPH .. "sort.tga",
    question = GLYPH .. "question.tga",
    notify = GLYPH .. "notify.tga",
    favorite = GLYPH .. "favorite.tga",
    favoriteFilled = GLYPH .. "favorite_filled.tga",
    edit = GLYPH .. "edit.tga",
    trash = GLYPH .. "TrashCan-Open.tga",
    minimap = GLYPH .. "minimap.tga",
    pin = GLYPH .. "pin.tga",
}

function ns.UI.CreateSplitPanel(parent)
    local panels = OneWoW_GUI:CreateSplitPanel(parent)
    panels.listPanel:ClearAllPoints()
    panels.listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    panels.listPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)

    panels.detailPanel:ClearAllPoints()
    panels.detailPanel:SetPoint("TOPLEFT", panels.listPanel, "TOPRIGHT", 10, 0)
    panels.detailPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    return {
        listPanel         = panels.listPanel,
        listTitle         = panels.listTitle,
        listScrollFrame   = panels.listScrollFrame,
        listScrollChild   = panels.listScrollChild,
        UpdateListThumb   = function() end,
        detailPanel       = panels.detailPanel,
        detailTitle       = panels.detailTitle,
        detailScrollFrame = panels.detailScrollFrame,
        detailScrollChild = panels.detailScrollChild,
        UpdateDetailThumb = function() end,
    }
end

local _openDropdowns = {}

function ns.UI.CreateThemedDropdown(parent, labelPrefix, width, height, menuHeight)
    width  = width  or 150
    height = height or 26

    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width  = width,
        height = height,
    })

    dropdown._value       = nil
    dropdown._displayText = ""
    dropdown._labelPrefix = labelPrefix or ""
    dropdown._options     = {}
    dropdown.onSelect     = nil

    local function RefreshText()
        if dropdown._labelPrefix ~= "" then
            textFS:SetText(dropdown._labelPrefix .. ": " .. dropdown._displayText)
        else
            textFS:SetText(dropdown._displayText)
        end
    end

    function dropdown:SetOptions(options) self._options = options end

    function dropdown:SetSelected(value)
        for _, opt in ipairs(self._options) do
            if opt.value == value then
                self._value       = value
                self._displayText = opt.text
                self._activeValue = value
                RefreshText()
                return
            end
        end
    end

    function dropdown:SetText(txt)
        self._displayText = txt
        RefreshText()
    end

    function dropdown:GetText()  return self._displayText end
    function dropdown:GetValue() return self._value       end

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
                table.insert(items, {
                    value     = opt.value,
                    text      = opt.text,
                    rightText = opt.rightText,
                })
            end
            return items
        end,
        onSelect = function(value, displayText)
            dropdown._value       = value
            dropdown._displayText = displayText
            dropdown._activeValue = value
            RefreshText()
            if dropdown.onSelect then dropdown.onSelect(value, displayText) end
        end,
        getActiveValue = function() return dropdown._value end,
    })

    table.insert(_openDropdowns, dropdown)
    return dropdown
end

function ns.UI.CreateFontDropdown(parent, width, height)
    width  = width  or 150
    height = height or 26

    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width  = width,
        height = height,
    })

    dropdown._value       = nil
    dropdown._displayText = ""
    dropdown._options     = {}
    dropdown.onSelect     = nil

    local function RefreshText()
        textFS:SetText(dropdown._displayText)

        -- Preview the selected font, but route through SafeSetFont so a font
        -- whose file fails to load falls back to a stock path (instead of
        -- rendering blank — the "disappearing selection" bug) and so it honors
        -- the global font-size offset like the rest of the themed chrome.
        local fontPath
        if dropdown._value and dropdown._value ~= "default" then
            fontPath = OneWoW_GUI:GetFontByKey(dropdown._value)
        end
        OneWoW_GUI:SafeSetFont(textFS, fontPath, 11)
    end

    function dropdown:SetOptions(options) self._options = options end

    function dropdown:SetSelected(value)
        for _, opt in ipairs(self._options) do
            if opt.value == value then
                self._value       = value
                self._displayText = opt.text
                self._activeValue = value
                RefreshText()
                return
            end
        end
    end

    function dropdown:SetText(txt)
        self._displayText = txt
        RefreshText()
    end

    function dropdown:GetText()  return self._displayText end
    function dropdown:GetValue() return self._value       end

    function dropdown:ClosePopup()
        if self._menu and self._menu:IsShown() then
            self._menu:Hide()
        end
    end

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(dropdown._options) do
                table.insert(items, { value = opt.value, text = opt.text })
            end
            return items
        end,
        onSelect = function(value, displayText)
            dropdown._value       = value
            dropdown._displayText = displayText
            dropdown._activeValue = value
            RefreshText()
            if dropdown.onSelect then dropdown.onSelect(value, displayText) end
        end,
        getActiveValue = function() return dropdown._value end,
    })

    table.insert(_openDropdowns, dropdown)
    return dropdown
end

function ns.UI.ApplyFontToFrame(frame)
    if not frame then return end
    local fontPath = OneWoW_GUI:GetFont()
    if not fontPath then return end
    for _, region in ipairs({frame:GetRegions()}) do
        if region.GetFont and region.SetFont and not region._skipGlobalFont then
            local _, sz = region:GetFont()
            if sz and sz > 0 then region:SetFont(fontPath, sz) end
        end
    end
    for _, child in ipairs({frame:GetChildren()}) do
        if child._skipGlobalFont then
        elseif child:GetObjectType() == "EditBox" and child.GetFont then
            local _, sz, flags = child:GetFont()
            if sz and sz > 0 then child:SetFont(fontPath, sz, flags or "") end
        end
        ns.UI.ApplyFontToFrame(child)
    end
end

function ns.UI.CloseAllOpenDropdowns()
    for _, dd in ipairs(_openDropdowns) do
        if dd._menu and dd._menu:IsShown() then
            dd._menu:Hide()
        end
    end
end

-- =====================================================================
-- Shared list row for the Notes/Zones/Players/NPCs/Items tabs.
-- One standard "bubble": [color bar] [icon] [title (2-line) / detail /
-- storage] [action icons, vertically centered] [reorder arrows].
-- =====================================================================

function ns.UI.SyncListRowMetrics()
    local h = OneWoW_GUI:StandardListRowHeight(2)
    ns.UI.LIST_ROW_HEIGHT = h
    ns.UI.LIST_ROW_SPACING = h + 5
end

ns.UI.SyncListRowMetrics()

-- opts:
--   yOffset, height, selected, onSelect
--   barColor = {r,g,b} | nil          -- left accent bar
--   icon = texturePath | nil, iconAtlas = atlasName | nil
--   title, detail, storageText        -- text block (title wraps to 2 lines)
--   pin/alert/fav = { active, onToggle, tooltip }  (toggles)
--   gotoAction/props/delete = { onClick, tooltip }  (buttons)
--   getReorderActive / shouldSuppressSelect = function() -> bool
--     Prefer shouldSuppressSelect (active drag OR completed drag this click).
--     Selection runs on MouseUp so MouseDown can start a reorder without
--     rebuilding the list and killing the drag ghost.
function ns.UI.CreateNotesListRow(scrollChild, opts)
    opts = opts or {}
    local icons = {}
    local function add(id, iconPath, spec, isToggle, activeTexture)
        if not spec then return end
        icons[#icons + 1] = {
            id = id,
            iconTexture = iconPath,
            activeTexture = activeTexture,
            tint = true,
            size = 18,
            toggle = isToggle and true or false,
            active = spec.active,
            onClick = spec.onClick,
            onToggle = spec.onToggle,
            tooltip = spec.tooltip,
        }
    end
    local glyph = ns.UI.Glyph
    -- Pack draws from the right, so this list is right to left.
    -- On screen, left to right: Waypoint, Alert, Edit, Pin, Trash, Fav.
    add("fav", glyph.favorite, opts.fav, true, glyph.favoriteFilled)
    add("delete", glyph.trash, opts.delete, false)
    add("pin", glyph.pin, opts.pin, opts.pin and opts.pin.toggle ~= false)
    add("props", glyph.edit, opts.props, false)
    add("alert", glyph.notify, opts.alert, true)
    add("goto", glyph.minimap, opts.gotoAction, false)

    local texts = { opts.title or "", opts.storageText or "" }
    local frame
    if opts.barColor then
        frame = { background = opts.barColor, highlight = opts.barColor, hover = opts.barColor }
    end

    local atlas = opts.iconAtlas
    if atlas and not C_Texture.GetAtlasInfo(atlas) then
        atlas = nil
    end
    local row = OneWoW_GUI:CreateListingRow(scrollChild, {
        linesSize = 2,
        linesText = 2,
        texts = texts,
        icon = true,
        iconTexture = opts.icon,
        iconAtlas = atlas,
        optionalIcons = icons,
        titleColor = opts.titleColor,
        ringColor = opts.ringColor,
        frame = frame,
        sortable = true,
        expand = opts.expand,
        zebraIndex = opts.zebraIndex,
    })
    if opts.yOffset ~= nil then
        row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, opts.yOffset)
        row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, opts.yOffset)
    end
    if opts.selected then
        row:SetActive(true)
    end
    row.deleteBtn = row.optionalIcons and row.optionalIcons.delete
    row.propsBtn = row.optionalIcons and row.optionalIcons.props
    row.favBtn = row.optionalIcons and row.optionalIcons.fav
    row.alertBtn = row.optionalIcons and row.optionalIcons.alert
    row.gotoBtn = row.optionalIcons and row.optionalIcons["goto"]
    row.pinBtn = row.optionalIcons and row.optionalIcons.pin
    row.titleFS = row.title
    row.iconTexture = row.icon

    row:SetScript("OnClick", nil)
    row:SetScript("OnMouseUp", function()
        local suppress = opts.shouldSuppressSelect or opts.getReorderActive
        if suppress and suppress() then return end
        if opts.onSelect then opts.onSelect() end
    end)
    row._notesListSelected = opts.selected and true or false
    return row
end

-- Curated icon set for the per-note icon picker (NPC/Zone notes). Every entry
-- uses a guaranteed-present texture (evergreen Blizzard art or shipped Media),
-- and the key is what gets persisted in SavedVariables.
ns.UI.NOTE_ICONS = {
    { key = "gossip",   texture = "Interface\\GossipFrame\\GossipGossipIcon" },
    { key = "quest",    texture = "Interface\\GossipFrame\\AvailableQuestIcon" },
    { key = "skull",    texture = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull" },
    { key = "map",      texture = "Interface\\Icons\\INV_Misc_Map_01" },
    { key = "vendor",   texture = "Interface\\Icons\\INV_Misc_Coin_01" },
    { key = "question", texture = "Interface\\Icons\\INV_Misc_QuestionMark" },
    { key = "flag",     texture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-flag.tga" },
    { key = "compass",  texture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-compass.tga" },
    { key = "pin",      texture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-pin.tga" },
    { key = "alert",    texture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-alert.tga" },
    { key = "star",     texture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-fav.tga" },
    { key = "horde",    texture = OneWoW_GUI.Constants.ICON_TEXTURES.horde },
    { key = "alliance", texture = OneWoW_GUI.Constants.ICON_TEXTURES.alliance },
    { key = "neutral",  texture = OneWoW_GUI.Constants.ICON_TEXTURES.neutral },
}

local _noteIconByKey = {}
for _, def in ipairs(ns.UI.NOTE_ICONS) do _noteIconByKey[def.key] = def.texture end

--- Resolves a stored icon key to its texture. Returns nil for unknown/absent keys.
function ns.UI.ResolveNoteIcon(key)
    return key and _noteIconByKey[key] or nil
end

-- A compact grid of selectable icons. opts:
--   selectedKey, onSelect(key), size (default 26), perRow (default 7)
function ns.UI.CreateIconPicker(parent, opts)
    opts = opts or {}
    local size   = opts.size or 26
    local perRow = opts.perRow or 7
    local gap    = OneWoW_GUI:GetSpacing("XS")
    local inset  = OneWoW_GUI:GetSpacing("XS")
    local icons  = ns.UI.NOTE_ICONS

    local picker = OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    picker._selectedKey = opts.selectedKey
    picker._buttons = {}

    local function refreshSelection()
        for _, cell in ipairs(picker._buttons) do
            local key = (cell._iconKey == picker._selectedKey) and "ACCENT_PRIMARY" or "BORDER_SUBTLE"
            OneWoW_GUI:BindThemeColor(cell, "border", key)
        end
    end

    for i, def in ipairs(icons) do
        local col = (i - 1) % perRow
        local rowN = math.floor((i - 1) / perRow)
        local cell = OneWoW_GUI:CreateFrame(picker, {
            width = size,
            height = size,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
        })
        cell:SetPoint("TOPLEFT", picker, "TOPLEFT",
            inset + col * (size + gap), -(inset + rowN * (size + gap)))
        cell._iconKey = def.key
        local btn = OneWoW_GUI:CreateIconButton(cell, {
            iconTexture = def.texture,
            size = size - inset,
            texCoord = { 0.07, 0.93, 0.07, 0.93 },
            onClick = function()
                picker._selectedKey = def.key
                refreshSelection()
                if opts.onSelect then opts.onSelect(def.key) end
            end,
        })
        btn:SetPoint("CENTER")
        tinsert(picker._buttons, cell)
    end

    local rows = math.ceil(#icons / perRow)
    picker:SetWidth(inset * 2 + perRow * (size + gap) - gap)
    picker:SetHeight(inset * 2 + rows * (size + gap) - gap)
    refreshSelection()

    return picker
end

local _themedDialogs = {}

function ns.UI.CreateThemedDialog(config)
    local dialogName     = config.name or "OneWoW_NotesThemedDialog"
    local destroyOnClose = config.destroyOnClose

    local cached = _themedDialogs[dialogName]
    if destroyOnClose and cached then
        cached:Hide()
        cached:SetParent(nil)
        _themedDialogs[dialogName] = nil
        cached = nil
    end
    if cached then
        if cached:IsShown() then cached:Raise() return cached end
        cached:Show()
        cached:Raise()
        return cached
    end

    local result = OneWoW_GUI:CreateDialog({
        name       = dialogName,
        title      = config.title or "",
        width      = config.width or 500,
        height     = config.height or 400,
        showBrand  = true,
        buttons    = config.buttons,
        onClose    = function()
            if config.onClose then config.onClose() end
            if destroyOnClose then
                _themedDialogs[dialogName] = nil
            end
        end,
    })

    local frame       = result.frame
    frame.content     = result.contentFrame
    frame.titleLabel  = result.titleBar._titleText
    frame.closeBtn    = result.titleBar._closeBtn
    frame.footer      = nil
    _themedDialogs[dialogName] = frame

    frame:SetScript("OnHide", function()
        ns.UI.CloseAllOpenDropdowns()
    end)

    frame:HookScript("OnShow", function(self)
        C_Timer.After(0, function()
            ns.UI.ApplyFontToFrame(self)
        end)
    end)

    frame:Hide()
    return frame
end

function ns.UI.CreateCustomScroll(parent)
    local container = CreateFrame("Frame", nil, parent)

    local scrollFrame, scrollChild = OneWoW_GUI:CreateScrollFrame(container, {})
    -- Fill the container. CreateScrollFrame owns the scrollbar gutter (and
    -- drops it when the bar hides).
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", 0, 0)

    return {
        container   = container,
        scrollFrame = scrollFrame,
        scrollChild = scrollChild,
        UpdateThumb = function() end,
    }
end
