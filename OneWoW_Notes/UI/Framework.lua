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
local SYMBOLS = MEDIA .. "Icons\\pngs\\symbols\\"
ns.UI.Glyph = {
    categories = SYMBOLS .. "manage.png",
    sort = SYMBOLS .. "sort.png",
    question = SYMBOLS .. "help.png",
    notify = SYMBOLS .. "alert.png",
    favorite = SYMBOLS .. "fav.png",
    favoriteFilled = SYMBOLS .. "fav-filled.png",
    edit = SYMBOLS .. "settings.png",
    trash = SYMBOLS .. "trash.png",
    minimap = SYMBOLS .. "showpath.png",
    pin = SYMBOLS .. "pin.png",
}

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

ns.UI.NoteListRefresh = {}

--- Preserve links and their snapshots; invalid designs fall back to native art.
---@param section string
---@param record table
---@return table|nil
function ns.UI.NoteIconDesign(section, record)
    if record.iconDesign and OneWoW_GUI:ResolveIconDesign(record.iconDesign) then
        return record.iconDesign
    end
    local inherited = OneWoW_GUI.DB:Read(ns.db, "global", "categoryIconDesigns", section, record.category or "General")
    if inherited and OneWoW_GUI:ResolveIconDesign(inherited) then return inherited end
    return nil
end

--- Use the note's own class, quality or pin color even for inherited designs.
---@param section string
---@param record table
---@param itemID number|string|nil
---@return table|nil
function ns.UI.NoteIconContext(section, record, itemID)
    if section == "players" then
        local c = RAID_CLASS_COLORS[record.class]
        if c then return { class = { c.r, c.g, c.b } } end
    elseif section == "items" or section == "collectibles" then
        local quality = itemID and C_Item.GetItemQualityByID(itemID) or record.rarity
        if section == "items" then quality = quality or Enum.ItemQuality.Common end
        if quality then
            local r, g, b = OneWoW_GUI:GetItemQualityColor(quality)
            return { quality = { r, g, b } }
        end
    else
        local config = ns.Config:GetResolvedColorConfig(record.pinColor or "hunter")
        return { note = config.border }
    end
end

--- Keep the native icon's layout footprint when the designer replaces its art.
---@param host Frame
---@param texture Texture
---@param design table|nil
---@param context table|nil
function ns.UI.PaintNoteIcon(host, texture, design, context)
    local canvas = OneWoW_GUI:ApplyIconDesign(host, design, texture:GetWidth(), context)
    if canvas then
        canvas:ClearAllPoints()
        canvas:SetPoint("CENTER", texture, "CENTER")
    end
    local alpha = canvas and 0 or 1
    texture:SetAlpha(alpha)
    if texture._ring then texture._ring:SetAlpha(alpha) end
end

local function SetNativeIconVisible(btn, visible)
    if visible then
        if btn.noteNativeAlpha then
            for texture, alpha in pairs(btn.noteNativeAlpha) do texture:SetAlpha(alpha) end
            btn.noteNativeAlpha = nil
        end
        return
    end
    if not btn.noteNativeAlpha then
        local textures = { btn:GetNormalTexture(), btn:GetPushedTexture(), btn:GetHighlightTexture() }
        if btn:IsObjectType("CheckButton") then textures[4] = btn:GetCheckedTexture() end
        btn.noteNativeAlpha = {}
        for _, texture in pairs(textures) do btn.noteNativeAlpha[texture] = texture:GetAlpha() end
    end
    for texture in pairs(btn.noteNativeAlpha) do texture:SetAlpha(0) end
end

local function PaintAlertState(btn, active)
    if not btn.noteAlertCanvas then return end
    SetNativeIconVisible(btn, false)
    btn.noteAlertCanvas:SetAlpha(active and 1 or 0.35)
end

--- Keep the check button and its on/off behavior independent of the artwork.
---@param btn CheckButton
---@param record table
---@param context table|nil
---@param active boolean|nil
function ns.UI.PaintNoteAlert(btn, record, context, active)
    local canvas = OneWoW_GUI:ApplyIconDesign(btn, record.alertIconDesign, btn:GetWidth(), context)
    if canvas and not btn.noteAlertHook then
        hooksecurefunc(btn, "SetActiveVisual", PaintAlertState)
        btn.noteAlertHook = true
    end
    btn.noteAlertCanvas = canvas
    if not canvas then SetNativeIconVisible(btn, true) end
    btn:SetActiveVisual(active)
end

--- Reuse section headers across searches, edits and reorders.
---@param parent Frame
---@param opts table
---@return Frame
function ns.UI.NotesListHeader(parent, opts)
    local headers = parent.noteHeaders or {}
    parent.noteHeaders = headers
    local header = headers[opts.title]
    if not header then
        header = OneWoW_GUI:CreateSectionHeader(parent, opts)
        headers[opts.title] = header
    else
        header:ClearAllPoints()
        header:SetPoint("TOPLEFT", 0, opts.yOffset)
        header:SetPoint("TOPRIGHT", 0, opts.yOffset)
        header.rightText:SetText(opts.rightText)
        header:Show()
    end
    return header
end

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
local function BuildListRow(scrollChild, opts)
    local row
    local icons = {}
    local function add(id, iconPath, spec, isToggle, activeTexture)
        if not spec then return end
        local action = id == "goto" and "gotoAction" or id
        icons[#icons + 1] = {
            id = id,
            iconTexture = iconPath,
            activeTexture = activeTexture,
            tint = true,
            size = 18,
            toggle = isToggle and true or false,
            active = spec.active,
            onClick = spec.onClick and function(...) row.noteOptions[action].onClick(...) end,
            onToggle = spec.onToggle and function(...) row.noteOptions[action].onToggle(...) end,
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

    row = OneWoW_GUI:CreateListingRow(scrollChild, {
        linesSize = 2,
        linesText = 2,
        icon = true,
        optionalIcons = icons,
        sortable = true,
    })
    row.deleteBtn = row.optionalIcons and row.optionalIcons.delete
    row.propsBtn = row.optionalIcons and row.optionalIcons.props
    row.favBtn = row.optionalIcons and row.optionalIcons.fav
    row.alertBtn = row.optionalIcons and row.optionalIcons.alert
    row.gotoBtn = row.optionalIcons and row.optionalIcons["goto"]
    row.pinBtn = row.optionalIcons and row.optionalIcons.pin
    row.titleFS = row.title
    row.iconTexture = row.icon

    row:SetScript("OnClick", nil)
    row:SetScript("OnMouseUp", function(myself)
        local current = myself.noteOptions
        local suppress = current.shouldSuppressSelect or current.getReorderActive
        if suppress and suppress() then return end
        if current.onSelect then current.onSelect() end
    end)
    return row
end

--- Drag hooks belong to one section; never recycle a row across controllers.
---@param scrollChild Frame
---@param opts table
---@param sectionKey string
---@param frames table
---@param reorder table
---@return Button
function ns.UI.CreateNotesListRow(scrollChild, opts, sectionKey, frames, reorder)
    local index = #frames + 1
    local pools = scrollChild.noteRows or {}
    scrollChild.noteRows = pools
    local key = sectionKey .. (opts.pin and ":pin" or "")
    local pool = pools[key] or {}
    pools[key] = pool
    local row = pool[index]
    if not row then
        row = BuildListRow(scrollChild, opts)
        pool[index] = row
        reorder:Attach(row, index)
    else
        row._zebraIndex = OneWoW_GUI:NextZebraIndex(scrollChild)
    end
    frames[index] = row
    row.noteOptions = opts
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, opts.yOffset)
    row:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", 0, opts.yOffset)
    row:SetText(1, opts.title or "")
    row:SetText(2, opts.storageText or "")
    local atlas = opts.iconAtlas
    if atlas and not C_Texture.GetAtlasInfo(atlas) then atlas = nil end
    if atlas then
        row:SetIcon(nil, atlas)
    else
        row:SetIcon(opts.icon)
    end
    local color = opts.barColor
    row._titleRGB = nil
    row:SetFrameStyle(color and { background = color, highlight = color, hover = color })
    if opts.titleColor then row:SetTitleColor(unpack(opts.titleColor)) end
    if opts.ringColor then row:SetIconRing(unpack(opts.ringColor)) end
    row:SetActive(opts.selected)
    local context = opts.iconContext
    ns.UI.PaintNoteIcon(row, row.icon, ns.UI.NoteIconDesign(opts.section, opts.record), context)
    if row.alertBtn then ns.UI.PaintNoteAlert(row.alertBtn, opts.record, context, opts.alert.active) end
    if row.favBtn then row.favBtn:SetActiveVisual(opts.fav.active) end
    if row.pinBtn and opts.pin.toggle ~= false then row.pinBtn:SetActiveVisual(opts.pin.active) end
    row._notesListSelected = opts.selected and true or false
    row:Show()
    return row
end

-- Legacy NPC/zone keys remain the fallback after clearing a design.
ns.UI.NOTE_ICONS = {
    { key = "gossip",   texture = "Interface\\GossipFrame\\GossipGossipIcon" },
    { key = "quest",    texture = "Interface\\GossipFrame\\AvailableQuestIcon" },
    { key = "skull",    texture = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull" },
    { key = "map",      texture = "Interface\\Icons\\INV_Misc_Map_01" },
    { key = "vendor",   texture = "Interface\\Icons\\INV_Misc_Coin_01" },
    { key = "question", texture = "Interface\\Icons\\INV_Misc_QuestionMark" },
    { key = "flag",     texture = MEDIA .. "icon-flag.png" },
    { key = "compass",  texture = MEDIA .. "icon-compass.png" },
    { key = "pin",      texture = ns.UI.Glyph.pin },
    { key = "alert",    texture = ns.UI.Glyph.notify },
    { key = "star",     texture = ns.UI.Glyph.favorite },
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

--- Bind a recycled category or checklist button to its current owner.
---@param parent Frame
---@param size number
---@param fallback string
---@return Button
function ns.UI.CreateNoteDesignButton(parent, size, fallback)
    local btn = OneWoW_GUI:CreateIconButton(parent, {
        size = size,
        iconTexture = fallback,
        tooltipTitle = ns.L["ICON_DESIGNER"],
        onClick = function(myself)
            OneWoW_GUI:ShowIconPickerDialog({
                current = myself.design, context = myself.context, scene = "notes",
                allowClear = true, onAccept = myself.accept,
            })
        end,
    })
    function btn:BindDesign(design, context, accept)
        self.design, self.context, self.accept = design, context, accept
        local canvas = OneWoW_GUI:ApplyIconDesign(self, design, size, context)
        SetNativeIconVisible(self, not canvas)
    end
    return btn
end

--- Property dialogs preview inherited art but never copy it into the record.
---@param parent Frame
---@param opts table
---@return function refresh
function ns.UI.CreateNoteIconControls(parent, opts)
    local record, section = opts.record, opts.section
    local refresh
    local function CreateControl(x, text, field)
        local preview = parent:CreateTexture(nil, "ARTWORK")
        preview:SetSize(26, 26)
        preview:SetPoint("TOPLEFT", parent, "TOPLEFT", x, opts.y)
        local button = OneWoW_GUI:CreateFitTextButton(parent, {
            text = text, height = 26, tooltipTitle = ns.L["ICON_DESIGNER"],
            onClick = function()
                local current = record[field]
                if field == "iconDesign" then current = ns.UI.NoteIconDesign(section, record) end
                OneWoW_GUI:ShowIconPickerDialog({
                    current = current, scene = section == "items" and "item" or "notes", allowClear = true,
                    context = ns.UI.NoteIconContext(section, record, opts.itemID),
                    onAccept = function(design)
                        opts.save(field, design)
                        refresh()
                    end,
                })
            end,
        })
        button:SetPoint("LEFT", preview, "RIGHT", 6, 0)
        return button, preview
    end
    local button, preview = CreateControl(opts.x, ns.L["ICON_DESIGNER"], "iconDesign")
    local alert, alertPreview
    if opts.alertLabel then
        alert, alertPreview = CreateControl(opts.alertX, opts.alertLabel, "alertIconDesign")
        alertPreview:SetTexture(ns.UI.Glyph.notify)
    end
    refresh = function()
        local context = ns.UI.NoteIconContext(section, record, opts.itemID)
        local atlas
        if section == "players" and record.class and record.class ~= "" then
            atlas = "classicon-" .. record.class:lower()
        elseif section == "notes" then
            if record.noteType == "daily" then atlas = "questlog-questtypeicon-Daily" end
            if record.noteType == "weekly" then atlas = "questlog-questtypeicon-Weekly" end
        end
        if atlas and C_Texture.GetAtlasInfo(atlas) then
            preview:SetAtlas(atlas)
        else
            preview:SetTexture(opts.fallback)
            preview:SetTexCoord(0, 1, 0, 1)
        end
        ns.UI.PaintNoteIcon(button, preview, ns.UI.NoteIconDesign(section, record), context)
        if alert then ns.UI.PaintNoteIcon(alert, alertPreview, record.alertIconDesign, context) end
    end
    refresh()
    return refresh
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

local INSET = 10
local CONTROL_GAP = 6
local STATUS_GAP = 5

function ns.UI.CreateNotesControlPanel(parent)
    local scroll, page = OneWoW_GUI:CreateSettingsPage(parent)
    local function FitPage()
        page:SetHeight(math.max(1, scroll:GetHeight()))
    end
    scroll:HookScript("OnSizeChanged", FitPage)
    scroll:HookScript("OnShow", FitPage)
    FitPage()

    local panel = ns.UI.CreateThemedBar(nil, page)
    panel:SetPoint("TOPLEFT", page, "TOPLEFT")
    panel:SetPoint("TOPRIGHT", page, "TOPRIGHT")
    return panel
end

local function CreateNotesHelpButton(controlPanel, tooltipTitle, tooltipText)
    local helpButton = OneWoW_GUI:CreateIconButton(controlPanel, {
        iconTexture = ns.UI.Glyph.question,
        tint = true,
        size = 28,
        tooltipTitle = tooltipTitle,
        tooltipText = tooltipText,
        tooltipAnchor = "ANCHOR_TOP",
        onClick = function()
            if not ns.UI.notesHelpPanel and ns.UI.CreateNotesHelpPanel then
                ns.UI.notesHelpPanel = ns.UI.CreateNotesHelpPanel()
            end
            if ns.UI.notesHelpPanel then
                if ns.UI.notesHelpPanel:IsShown() then
                    ns.UI.notesHelpPanel:Hide()
                else
                    ns.UI.notesHelpPanel:Show()
                end
            end
        end,
    })
    helpButton:SetPoint("RIGHT", controlPanel, "RIGHT", -INSET, 0)
    return helpButton
end

-- Keep the filters and switches visible when translated actions outgrow the row.
local function CreateActionMenu(panel, actions)
    local menu = OneWoW_GUI:CreateDropdown(panel, { text = ADD, width = 100, height = 25 })
    OneWoW_GUI:AttachFilterMenu(menu, {
        searchable = false,
        menuWidth = 260,
        buildItems = function()
            local items = {}
            for i, button in ipairs(actions) do
                tinsert(items, { text = button:GetText(), value = i, disabled = not button:IsEnabled() })
            end
            return items
        end,
        onSelect = function(index)
            actions[index]:Click()
        end,
    })
    return menu
end

local function LayoutControls(panel, opts)
    local actions, filters = opts.actions or {}, opts.filters
    local help = CreateNotesHelpButton(panel, opts.helpTitle or ns.L["UI_HELP_PANEL_TITLE"],
        opts.helpText or ns.L["UI_NOTES_HYPERLINK_HINT"])
    local menu = #actions > 1 and CreateActionMenu(panel, actions)
    local right = help
    if opts.settings then
        opts.settings:SetPoint("RIGHT", help, "LEFT", -CONTROL_GAP, 0)
        right = opts.settings
    end
    if opts.toggle then
        opts.toggle:SetPoint("RIGHT", right, "LEFT", -CONTROL_GAP, 0)
        if opts.toggle:GetObjectType() == "CheckButton" then
            opts.toggle.label:SetPoint("LEFT", filters[#filters], "RIGHT", CONTROL_GAP, 0)
        end
    end

    local function Place()
        local available = panel:GetWidth() - 2 * INSET - help:GetWidth()
        if opts.settings then available = available - opts.settings:GetWidth() - CONTROL_GAP end
        if opts.toggle then
            if opts.toggle:GetObjectType() == "CheckButton" then
                local labelWidth = opts.toggle.label:GetUnboundedStringWidth()
                available = available - opts.toggle:GetWidth() - OneWoW_GUI:GetSpacing("XS") - labelWidth - CONTROL_GAP
            else
                available = available - opts.toggle:GetWidth() - CONTROL_GAP
            end
        end
        for _, filter in ipairs(filters) do
            available = available - filter:GetWidth() - CONTROL_GAP
        end
        local useMenu = false
        if menu then
            for _, button in ipairs(actions) do
                available = available - button:GetWidth() - CONTROL_GAP
            end
            useMenu = available < 0
            menu:SetShown(useMenu)
        end
        local x = INSET
        local function PlaceNext(widget)
            widget:ClearAllPoints()
            widget:SetPoint("LEFT", panel, "LEFT", x, 0)
            x = x + widget:GetWidth() + CONTROL_GAP
        end
        if useMenu then PlaceNext(menu) end
        for _, button in ipairs(actions) do
            button:SetShown(not useMenu)
            if not useMenu then PlaceNext(button) end
        end
        for _, filter in ipairs(filters) do PlaceNext(filter) end
    end
    local function Reflow()
        -- No measurement of visible children: every tab reserves the same line.
        panel:SetHeight(2 * INSET + math.max(28, 24 + OneWoW_GUI:GetFontSizeOffset()))
        Place()
    end
    panel:HookScript("OnSizeChanged", Place)
    OneWoW_GUI:AddFontReflow(panel, Reflow)
    Reflow()
end

local function CreateStatusBar(parent, above)
    local bar = ns.UI.CreateThemedBar(nil, parent)
    bar:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -STATUS_GAP)
    bar:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -STATUS_GAP)
    bar:SetPoint("BOTTOM", parent, "BOTTOM", 0, STATUS_GAP)
    local text = OneWoW_GUI:CreateFS(bar, 10)
    text:SetPoint("LEFT", bar, "LEFT", INSET, 0)
    text:SetPoint("RIGHT", bar, "RIGHT", -INSET, 0)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_SECONDARY")
    return bar, text
end

function ns.UI.CreateNotesListShell(controlPanel, opts)
    local parent = controlPanel:GetParent()
    LayoutControls(controlPanel, opts)
    local listingPanel = ns.UI.CreateThemedPanel(nil, parent)
    listingPanel:SetPoint("TOPLEFT", controlPanel, "BOTTOMLEFT", 0, -INSET)
    listingPanel:SetWidth(OneWoW_GUI.Constants.GUI.LEFT_PANEL_WIDTH)

    local listingTitle = OneWoW_GUI:CreateFS(listingPanel, 16)
    listingTitle:SetPoint("TOPLEFT", listingPanel, "TOPLEFT", INSET, -INSET)
    listingTitle:SetPoint("TOPRIGHT", listingPanel, "TOPRIGHT", -INSET, -INSET)
    listingTitle:SetJustifyH("CENTER")
    listingTitle:SetWordWrap(false)
    listingTitle:SetText(opts.listTitle or "")
    OneWoW_GUI:BindThemeColor(listingTitle, "text", "ACCENT_PRIMARY")

    local listScroll = ns.UI.CreateCustomScroll(listingPanel)
    local searchBox = OneWoW_GUI:CreateEditBox(listingPanel, {
        placeholderText = ns.L["SEARCH"],
        onTextChanged = function(text)
            listScroll.scrollFrame:SetVerticalScroll(0)
            opts.onSearch(text)
        end,
    })
    searchBox:SetPoint("TOPLEFT", listingTitle, "BOTTOMLEFT", 0, -4)
    searchBox:SetPoint("TOPRIGHT", listingTitle, "BOTTOMRIGHT", -30, -4)
    if opts.sortDirBtn then
        opts.sortDirBtn:SetParent(listingPanel)
        opts.sortDirBtn:ClearAllPoints()
        opts.sortDirBtn:SetPoint("LEFT", searchBox, "RIGHT", 6, 0)
    end

    listScroll.container:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -8)
    listScroll.container:SetPoint("BOTTOMRIGHT", listingPanel, "BOTTOMRIGHT", -INSET, INSET)

    local detailPanel = ns.UI.CreateThemedPanel(nil, parent)
    detailPanel:SetPoint("TOPLEFT", listingPanel, "TOPRIGHT", INSET, 0)
    detailPanel:SetPoint("RIGHT", parent, "RIGHT")
    detailPanel:SetPoint("BOTTOM", listingPanel, "BOTTOM")
    detailPanel:SetClipsChildren(true)
    local function Reflow()
        local offset = math.max(0, OneWoW_GUI:GetFontSizeOffset())
        listingTitle:SetHeight(18 + offset)
        listingPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 25 + offset + 2 * STATUS_GAP)
    end
    OneWoW_GUI:AddFontReflow(listingPanel, Reflow)
    Reflow()

    local emptyMessage = OneWoW_GUI:CreateFS(detailPanel, 16)
    emptyMessage:SetPoint("LEFT", detailPanel, "LEFT", INSET, 0)
    emptyMessage:SetPoint("RIGHT", detailPanel, "RIGHT", -INSET, 0)
    emptyMessage:SetJustifyH("CENTER")
    emptyMessage:SetWordWrap(true)
    emptyMessage:SetText(opts.emptyText or "")
    OneWoW_GUI:BindThemeColor(emptyMessage, "text", "TEXT_MUTED")

    local leftStatusBar, leftStatusText = CreateStatusBar(parent, listingPanel)
    local rightStatusBar, rightStatusText = CreateStatusBar(parent, detailPanel)
    rightStatusText:SetText(READY)

    return {
        listingPanel = listingPanel,
        listingTitle = listingTitle,
        searchBox = searchBox,
        listScroll = listScroll,
        scrollChild = listScroll.scrollChild,
        detailPanel = detailPanel,
        emptyMessage = emptyMessage,
        leftStatusBar = leftStatusBar,
        leftStatusText = leftStatusText,
        rightStatusBar = rightStatusBar,
        rightStatusText = rightStatusText,
    }
end
