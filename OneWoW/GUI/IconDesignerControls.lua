local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local Designer = ns.IconDesigner
local D = OneWoW_GUI:RegisterGUIConstants({
    GAP = 8, HERO = 128, STRIP_MIN = 248, TOOLS_MIN = 220, TOOLS_WIDTH = 280,
    SWATCH = 24, SLIDER_MIN = 164, COLUMN_GAP = 20, TABS_MIN = 390, CHOICE_MIN = 200,
})

local function StaticPreview(dialog)
    return dialog.fileIDOnly or dialog.crestOnly
end

-- Each panel owns its rows. Measure after font reflow and after optional
-- controls change, before LayoutSettingsCards sets the scroll range.
function Designer.Panel(parent)
    local panel = OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
    local rows = {}
    function panel:Row(height)
        local row = OneWoW_GUI:CreateLayoutFrame(self, { height = height })
        row.baseHeight = height
        tinsert(rows, row)
        return row
    end
    function panel:Measure()
        -- Rows are reanchored below. Their own width can still be from the
        -- previous page until WoW resolves those anchors.
        local rowWidth = parent:GetWidth() - 2 * D.PADDING
        local offset = D.PADDING
        for _, row in ipairs(rows) do
            if row:IsShown() then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", self, "TOPLEFT", D.PADDING, -offset)
                row:SetPoint("TOPRIGHT", self, "TOPRIGHT", -D.PADDING, -offset)
                local height = row.reflow and row.reflow(rowWidth) or row.baseHeight
                for _, control in ipairs({ row:GetChildren() }) do
                    if control:IsShown() then height = math.max(height, control:GetHeight()) end
                end
                row:SetHeight(height)
                offset = offset + height + D.GAP
            end
        end
        return offset + D.PADDING - D.GAP
    end
    return panel
end

-- A fixed set of values with a localized caption and an optional context filter.
function Designer.Choice(parent, width, caption, entries, onSelect)
    local menu, text = OneWoW_GUI:CreateDropdown(parent, { width = width })
    local labels, items = {}, {}
    for _, pair in ipairs(entries) do
        if pair.kind == "divider" then
            tinsert(items, { type = "divider" })
        else
            labels[pair[1]] = pair[2]
            tinsert(items, { value = pair[1], text = pair[2], tooltip = pair[3] })
        end
    end
    function menu:Sync(value)
        self.value = value
        text:SetText((caption and caption .. ": " or "") .. labels[value])
    end
    OneWoW_GUI:AttachFilterMenu(menu, {
        searchable = false, menuWidth = math.max(220, width),
        getActiveValue = function() return menu.value end,
        buildItems = function()
            local allowed = {}
            for _, item in ipairs(items) do
                if item.type == "divider" then
                    if #allowed > 0 and allowed[#allowed].type ~= "divider" then
                        tinsert(allowed, item)
                    end
                elseif not menu.filter or menu.filter(item.value) then
                    if menu.swatch then item.swatchRGB = menu.swatch(item.value) end
                    tinsert(allowed, item)
                end
            end
            if allowed[#allowed] and allowed[#allowed].type == "divider" then
                tremove(allowed)
            end
            return allowed
        end,
        onSelect = function(value)
            menu:Sync(value)
            onSelect(value)
        end,
    })
    return menu
end

function Designer.SampleColors()
    local _, class = UnitClass("player")
    local faction = UnitFactionGroup("player")
    local color = RAID_CLASS_COLORS[class]
    return {
        class = { color.r, color.g, color.b },
        faction = faction == "Horde" and { 0.85, 0.14, 0.11 } or { 0.18, 0.45, 1 },
        quality = { OneWoW_GUI:GetItemQualityColor(Enum.ItemQuality.Epic) },
        rarity = { OneWoW_GUI:GetItemQualityColor(Enum.ItemQuality.Rare) },
        note = { 1, 0.75, 0.18 },
    }
end

local function ContextSample(parent, id, size, title)
    local row = OneWoW_GUI:CreateLayoutFrame(parent, { height = 48 })
    row:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 0, -D.GAP)
    row:SetPoint("TOPRIGHT", parent, "BOTTOMRIGHT", 0, -D.GAP)
    local art = row:CreateTexture(nil, "BACKGROUND")
    local canvas = OneWoW_GUI:CreateIconDesign(row, size)
    local label = OneWoW_GUI:CreateFS(row, 12)
    label:SetText(title)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    label:SetPoint("RIGHT", -6, 0)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
    if id == "item" then
        art:SetSize(36, 36)
        art:SetPoint("LEFT", 9, 0)
        art:SetTexture("Interface\\Icons\\INV_Sword_04")
        function row:Place(design)
            local anchor = design.position
            local vertical, horizontal = anchor:match("^Outer%-(%a+)%-(%a+)$")
            canvas:ClearAllPoints()
            if vertical then
                local point = vertical:upper() .. (horizontal == "Middle" and "" or horizontal:upper())
                local x = horizontal == "Left" and 4 or horizontal == "Right" and -4 or 0
                canvas:SetPoint("CENTER", art, point, x, vertical == "Top" and -4 or 4)
            else
                canvas:SetPoint(anchor, art, anchor)
            end
        end
    elseif id == "pin" or id == "minimap" then
        row:SetHeight(96)
        art:SetSize(96, 96)
        art:SetPoint("LEFT")
        art:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        art:SetDesaturated(true)
        art:SetAlpha(0.55)
        canvas:SetPoint("CENTER", art)
        function row:Place(design)
            local side = id == "pin" and design.mapSize or design.minimapSize
            canvas:SetScale(side / size)
            label:SetText(title .. " (" .. side .. ")")
        end
    else
        art:SetAllPoints()
        OneWoW_GUI:BindThemeColor(art, "texture", id == "notes" and "BG_HOVER" or "BG_PRIMARY")
        canvas:SetPoint("CENTER", row, "LEFT", id == "notes" and 26 or 16, 0)
    end
    label:SetPoint("LEFT", (id == "pin" or id == "minimap") and 108 or id == "tip" and 34 or 58, 0)
    row.canvas = canvas
    return row
end

--- One preview serves the full editor and the two static pickers across opens.
---@param dialog table
---@param parent Frame
---@return Frame panel
function Designer.BuildPreview(dialog, parent)
    local L = ns.L
    local panel = Designer.Panel(parent)
    panel:SetHeight(D.HERO + 2 * D.PADDING)
    local strip = OneWoW_GUI:CreateLayoutFrame(panel, {})
    local tools = OneWoW_GUI:CreateLayoutFrame(panel, { width = D.TOOLS_WIDTH })
    local surfaces, samples = {}, {}
    local backdrop = "transparent"
    dialog.scene = dialog.scene or "notes"
    local function Canvas(host, size)
        local canvas = OneWoW_GUI:CreateIconDesign(host, size)
        local background = canvas:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        local surface = { canvas = canvas, background = background, size = size }
        tinsert(surfaces, surface)
        return surface
    end
    local hero = Canvas(panel, D.HERO).canvas
    local empty = OneWoW_GUI:CreateFS(hero, 14)
    empty:SetPoint("CENTER")
    empty:SetWidth(D.HERO)
    empty:SetJustifyH("CENTER")
    empty:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(empty, "text", "TEXT_PRIMARY")
    local totalWidth, tallest = 0, 0
    for _, size in ipairs({ 16, 24, 32, 48, 64 }) do
        local surface = Canvas(strip, size)
        local label = OneWoW_GUI:CreateFS(strip, 10)
        label:SetPoint("TOP", surface.canvas, "BOTTOM", 0, -3)
        label:SetText(size)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_SECONDARY")
        surface.label = label
        totalWidth, tallest = totalWidth + size, math.max(tallest, size)
    end
    local contexts = {
        { "notes", L["PICKER_NOTES"], 40 }, { "pin", L["SEARCH_LINE_PIN"], 32 },
        { "minimap", MINIMAP_LABEL, 16 }, { "item", L["PICKER_ITEM"], 18 }, { "tip", L["OVR_CARD_TOOLTIP"], 16 },
    }
    for _, item in ipairs(contexts) do
        samples[item[1]] = ContextSample(strip, item[1], item[3], item[2])
    end
    local context = Designer.Choice(tools, D.TOOLS_WIDTH, L["PICKER_CONTEXT"], contexts, function(value)
        dialog.scene = value
        dialog:Paint()
        dialog:Layout()
    end)
    context:SetPoint("TOPLEFT")
    context:SetPoint("TOPRIGHT")
    local background = Designer.Choice(tools, D.TOOLS_WIDTH, PREVIEW, {
        { "transparent", L["PICKER_TRANSPARENT"] },
        { "light", CINEMATIC_SUBTITLES_BACKGROUND_OPTION_LIGHT },
        { "dark", CINEMATIC_SUBTITLES_BACKGROUND_OPTION_DARK },
    }, function(value)
        backdrop = value
        panel:Render()
    end)
    background:SetPoint("TOPLEFT", context, "BOTTOMLEFT", 0, -D.GAP)
    background:SetPoint("TOPRIGHT", context, "BOTTOMRIGHT", 0, -D.GAP)
    background:Sync(backdrop)
    local buttons = OneWoW_GUI:CreateLayoutFrame(tools, { height = D.BUTTON_HEIGHT })
    buttons:SetPoint("TOPLEFT", background, "BOTTOMLEFT", 0, -D.GAP)
    buttons:SetPoint("TOPRIGHT", background, "BOTTOMRIGHT", 0, -D.GAP)
    local play = OneWoW_GUI:CreateFitTextButton(buttons, {
        text = L["PAUSE"], onClick = function()
            local store = Designer.Store()
            store.paused = not store.paused
            panel:Render()
        end,
    })
    local compare = OneWoW_GUI:CreateFitTextButton(buttons, {
        text = L["PICKER_ORIGINAL"], toggleable = true, onClick = function()
            dialog.comparing = not dialog.comparing
            panel:Render()
        end,
    })
    local status = OneWoW_GUI:CreateFS(tools, 12)
    status:SetPoint("TOPLEFT", buttons, "BOTTOMLEFT", 0, -D.GAP)
    status:SetPoint("TOPRIGHT", buttons, "BOTTOMRIGHT", 0, -D.GAP)
    status:SetWordWrap(false)
    function panel:Measure(outerWidth)
        local static = StaticPreview(dialog)
        local width = outerWidth - 2 * D.PADDING
        local gutter = D.COLUMN_GAP
        local space = width - D.HERO - gutter
        local stacked = space < D.STRIP_MIN
        local below = space < D.STRIP_MIN + gutter + D.TOOLS_MIN
        local toolsWidth = below and width or math.min(space - D.STRIP_MIN - gutter, math.max(D.TOOLS_WIDTH, width * 0.36))
        local stripWidth = stacked and width or space
        if not static and not below then stripWidth = stripWidth - toolsWidth - gutter end
        local labelHeight = 0
        local gap = (stripWidth - totalWidth) / (#surfaces - 1)
        local x = gap / 2
        for i = 2, #surfaces do
            local surface = surfaces[i]
            surface.canvas:ClearAllPoints()
            surface.canvas:SetPoint("BOTTOMLEFT", strip, "TOPLEFT", x, -tallest)
            x = x + surface.size + gap
            labelHeight = math.max(labelHeight, surface.label:GetStringHeight())
        end
        local stripHeight = tallest + 3 + labelHeight
        strip:SetSize(stripWidth, stripHeight)
        local sampleHeight = static and 0 or D.GAP + samples[dialog.scene]:GetHeight()
        local columnHeight = stripHeight + sampleHeight
        local height = stacked and D.HERO + D.GAP + columnHeight or math.max(D.HERO, columnHeight)
        if not static then
            buttons:SetHeight(math.max(play:GetHeight(), compare:GetHeight()))
            local toolsHeight = context:GetHeight() + background:GetHeight() + buttons:GetHeight()
                + status:GetStringHeight() + D.GAP * 3
            tools:SetSize(toolsWidth, toolsHeight)
            OneWoW_GUI:LayoutPackedButtons(buttons, { play, compare }, { width = toolsWidth, fill = true })
            if not below then height = math.max(height, toolsHeight) end
            tools:ClearAllPoints()
            tools:SetPoint("TOPRIGHT", -D.PADDING, -D.PADDING - (below and height + D.GAP or (height - toolsHeight) / 2))
        end
        hero:ClearAllPoints()
        hero:SetPoint("TOPLEFT", D.PADDING + (stacked and (width - D.HERO) / 2 or 0),
            -D.PADDING - (stacked and 0 or (height - D.HERO) / 2))
        strip:ClearAllPoints()
        strip:SetPoint("TOPLEFT", D.PADDING + (stacked and 0 or D.HERO + gutter),
            -D.PADDING - (stacked and D.HERO + D.GAP or (height - columnHeight) / 2))
        if not static and below then height = height + D.GAP + tools:GetHeight() end
        return height + 2 * D.PADDING
    end
    function panel:Stop()
        for _, surface in ipairs(surfaces) do surface.canvas:Stop() end
        for _, row in pairs(samples) do row.canvas:Stop() end
    end
    function panel:Render()
        local static = StaticPreview(dialog)
        local design = dialog.tintPreview or (not static and dialog.comparing and dialog.original or dialog.draft)
        local scene = dialog.scene
        local animate = not static and dialog.motion and not Designer.Store().paused
        tools:SetShown(not static)
        local unset = dialog.comparing and dialog.startedEmpty or not dialog.comparing and dialog:EmptyDraft()
        empty:SetText(dialog.emptyLabel)
        empty:SetShown(unset)
        local level = backdrop == "light" and 0.95 or 0.06
        for _, surface in ipairs(surfaces) do
            surface.background:SetColorTexture(level, level, level, (static or unset or backdrop == "transparent") and 0 or 1)
            surface.canvas:Apply(design, dialog.resolve, dialog.context, animate)
        end
        for id, row in pairs(samples) do
            row:SetShown(not static and id == scene)
            if row:IsShown() then
                if row.Place then row:Place(design) end
                row.canvas:Apply(design, dialog.resolve, dialog.context, animate)
            end
        end
        if static then return end
        context:Sync(scene)
        if self.animate ~= animate or self.comparing ~= dialog.comparing or self.motion ~= dialog.motion then
            self.animate, self.comparing, self.motion = animate, dialog.comparing, dialog.motion
            play:SetEnabled(dialog.motion)
            play:SetFitText(animate and L["PAUSE"] or L["TOAST_SOUND_PLAY_BTN"])
            compare:SetActive(dialog.comparing)
            compare:SetFitText(dialog.comparing and COMMUNITIES_CHAT_MESSAGE_EDITED or L["PICKER_ORIGINAL"])
            OneWoW_GUI:LayoutPackedButtons(buttons, { play, compare }, { fill = true })
        end
        local available = dialog:Available(design)
        local visible = 0
        for layer, style in pairs(design.style) do
            if style.visible and design[layer] ~= "none" then visible = visible + 1 end
        end
        status:SetText(not available and L["PICKER_INVALID"] or dialog.comparing and L["PICKER_ORIGINAL"]
            or dialog.saved or L["PICKER_LAYERS"] .. ": " .. visible .. " / 3")
        OneWoW_GUI:BindThemeColor(status, "text", available and "TEXT_ACCENT" or "TEXT_WARNING")
    end
    return panel
end

local function LayerColors(dialog, row)
    local L = ns.L
    local first, second = L["PICKER_THEME"] .. " 1", L["PICKER_THEME"] .. " 2"
    local swatch, color
    local function Pick()
        local layer = dialog.layer
        local style = dialog.draft.style[layer]
        if not style.visible then return end
        -- Keep previews outside the editable draft: a canceled drag must not
        -- break a preset link, change the color source or consume Undo steps.
        local preview = Designer.Normalize(dialog.draft)
        local tint = preview.style[layer].tint
        preview.style[layer].color = "custom"
        local function Finish()
            dialog.tintPicker, dialog.tintPreview = nil, nil
            if dialog.frame:IsShown() then
                swatch.refresh()
                dialog:Paint()
            end
        end
        dialog.tintPicker = OneWoW_GUI:ShowColorPicker({
            owner = row, r = tint[1], g = tint[2], b = tint[3],
            onPreview = function(r, g, b)
                tint[1], tint[2], tint[3] = r, g, b
                dialog.tintPreview = preview
                swatch:SetBackdropColor(r, g, b, 1)
                dialog:Paint()
            end,
            onCancel = Finish,
            onAccept = function(r, g, b)
                Finish()
                if layer ~= dialog.layer or style ~= dialog.draft.style[layer] or not style.visible then return end
                if style.color == "custom" and style.tint[1] == r and style.tint[2] == g and style.tint[3] == b then return end
                dialog:Record()
                style.color, style.tint = "custom", { r, g, b }
                dialog:Refresh()
            end,
        })
    end
    local function Select(value)
        if value == "custom" then
            color:Sync(dialog.draft.style[dialog.layer].color)
            Pick()
        else
            dialog:Edit("color", value)
        end
    end
    color = Designer.Choice(row, D.TOOLS_WIDTH, COLOR, {
        { "original", L["PICKER_ORIGINAL"], L["PICKER_TIP_ORIGINAL"] },
        { "custom", CUSTOM, L["PICKER_TIP_CUSTOM"] },
        { "theme", first, L["PICKER_TIP_THEME"] },
        { "theme2", second, L["PICKER_TIP_THEME2"] },
        { "class", CLASS, L["PICKER_TIP_CLASS"] },
        { "quality", L["PICKER_QUALITY"], L["PICKER_TIP_QUALITY"] },
        { "note", L["PICKER_NOTE_COLOR"], L["PICKER_TIP_NOTE"] },
        { "rarity", RARITY, L["PICKER_TIP_RARITY"] },
        { "faction", FACTION, L["PICKER_TIP_FACTION"] },
    }, Select)
    color.filter = function(value)
        return value == "original" or value == "custom" or value == "theme" or value == "theme2" or dialog.context[value]
    end
    color.swatch = function(value)
        if value == "custom" then return dialog.draft.style[dialog.layer].tint end
        if value == "theme" then return { OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY") } end
        if value == "theme2" then return { OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY") } end
        return dialog.context[value]
    end
    color:SetPoint("LEFT")
    swatch = OneWoW_GUI:CreateColorSwatch(row, {
        size = D.SWATCH,
        getColor = function() return unpack(dialog.draft.style[dialog.layer].tint) end,
        onClick = Pick,
    })
    swatch:SetPoint("LEFT", color, "RIGHT", D.GAP, 0)
    function row:PlaceColor(width)
        color:SetWidth(width - (swatch:IsShown() and D.SWATCH + D.GAP or 0))
        return math.max(color:GetHeight(), D.SWATCH)
    end
    function row:SyncColor(style)
        color:Sync(style.color)
        color:SetEnabled(style.visible)
        swatch:SetEnabled(style.visible)
        swatch:SetShown(style.color == "custom")
        swatch.refresh()
    end
end

local function LayerControls(dialog, parent)
    local L = ns.L
    local row = OneWoW_GUI:CreateLayoutFrame(parent, { height = D.TAB_BUTTON_HEIGHT })
    local tabs = OneWoW_GUI:CreatePackedTabBar(row, {
        height = D.TAB_BUTTON_HEIGHT, fill = true, onSelect = function(id)
            dialog.layer, dialog.drag = id, nil
            dialog:Navigate(dialog.page == "advanced" and "advanced" or "art")
        end,
    })
    local layers = {
        { id = "background", label = L["PICKER_BACKGROUNDS"] },
        { id = "frame", label = L["PICKER_FRAMES"] },
        { id = "icon", label = L["PICKER_ICONS"] },
    }
    local reset = OneWoW_GUI:CreateFitTextButton(row, {
        text = L["PICKER_RESET_LAYER"], onClick = function()
            if dialog.link and dialog.link == dialog.originalLink then return end
            dialog:Record()
            local id = dialog.layer
            dialog.draft[id] = dialog.original[id]
            dialog.draft.style[id] = Designer.Normalize(dialog.original).style[id]
            dialog:Refresh()
        end,
    })
    local visible = OneWoW_GUI:CreateCheckbox(row, {
        label = L["PICKER_VISIBLE"], labelSide = "left",
        onClick = function(self) dialog:Edit("visible", self:GetChecked()) end,
    })
    visible:SetPoint("RIGHT", reset, "LEFT", -D.PADDING, 0)
    tabs:SetPoint("TOPLEFT")
    tabs:SetWidth(D.TABS_MIN)
    function row:Measure(width)
        local remaining = width - reset:GetWidth() - visible:GetMeasuredWidth() - 2 * D.PADDING
        local wrap = remaining < D.TABS_MIN
        local height = math.max(D.TAB_BUTTON_HEIGHT, reset:GetHeight(), visible:GetMeasuredHeight())
        tabs:SetSize(math.max(1, wrap and width or remaining), height)
        reset:ClearAllPoints()
        reset:SetPoint("TOPRIGHT", 0, -(height - reset:GetHeight()) / 2 - (wrap and height + D.GAP or 0))
        return wrap and 2 * height + D.GAP or height
    end
    function row:Sync()
        tabs:SetState({ tabs = layers, selected = dialog.layer })
        local enabled = dialog.draft.style[dialog.layer].visible
        visible:SetChecked(enabled)
        reset:SetEnabled(enabled)
    end
    local options = OneWoW_GUI:CreateLayoutFrame(parent, { height = D.BUTTON_HEIGHT })
    LayerColors(dialog, options)
    local shape = Designer.Choice(options, D.CHOICE_MIN, L["PICKER_SHAPE"], {
        { "original", L["PICKER_ORIGINAL"] }, { "circle", RAID_TARGET_2 }, { "square", RAID_TARGET_6 },
    }, function(value) dialog:Edit("shape", value) end)
    local effect = Designer.Choice(options, D.TOOLS_WIDTH, ANIMATION, {
        { "none", NONE }, { "spinning", L["OVR_EFFECT_SPINNING"] },
        { "zooming", L["OVR_EFFECT_ZOOMING"] }, { "both", L["OVR_EFFECT_BOTH"] },
        { "pulse", L["PICKER_PULSE"] }, { "fade", L["PICKER_FADE"] }, { "flash", CDMVIS_FLASH },
        { "bounce", L["PICKER_BOUNCE"] }, { "shake", L["PICKER_SHAKE"] }, { "float", L["PICKER_FLOAT"] },
        { "breathe", L["PICKER_BREATHE"] }, { "orbit", L["PICKER_ORBIT"] },
        { "sparkle", L["PICKER_SPARKLE"] }, { "shimmer", L["PICKER_SHIMMER"] },
    }, function(value) dialog:Edit("effect", value) end)
    effect:SetPoint("LEFT", shape, "RIGHT", D.GAP, 0)
    effect:SetPoint("RIGHT")
    function options:Measure(width)
        local column = (width - 2 * D.GAP) / 3
        shape:ClearAllPoints()
        shape:SetPoint("LEFT", column + D.GAP, 0)
        shape:SetWidth(column)
        return math.max(self:PlaceColor(column), shape:GetHeight(), effect:GetHeight())
    end
    function options:Sync()
        local style = dialog.draft.style[dialog.layer]
        self:SetAlpha(style.visible and 1 or 0.4)
        self:SyncColor(style)
        shape:SetEnabled(style.visible)
        effect:SetEnabled(style.visible)
        shape:Sync(style.shape)
        effect:Sync(style.effect)
    end
    return row, options
end

-- Only visible fields share the row, so hiding thickness gives both axes
-- the same room as the two pin sizes. Narrow cards wrap whole fields.
local function FieldRow(panel)
    local row = panel:Row(D.BUTTON_HEIGHT)
    row.fields = {}
    function row.reflow(width)
        local shown = 0
        for _, field in ipairs(row.fields) do
            if field:IsShown() then shown = shown + 1 end
        end
        local columns = math.max(1, math.min(shown, math.floor((width + D.COLUMN_GAP) / (D.SLIDER_MIN + D.COLUMN_GAP))))
        local size = math.max(1, (width - (columns - 1) * D.COLUMN_GAP) / columns)
        local column, y, height = 0, 0, 0
        for _, field in ipairs(row.fields) do
            if field:IsShown() then
                if column == columns then
                    column, y, height = 0, y + height + D.GAP, 0
                end
                height = math.max(height, field:Place(column * (size + D.COLUMN_GAP), y, size))
                column = column + 1
            end
        end
        return y + height
    end
    return row
end

--- Layer selection and style, advanced layer transforms, then caller-specific placement.
---@param dialog table
---@param parent Frame
---@param pageHost Frame Fixed controls above the scrolling cards.
---@return Frame layerBar
---@return Frame options
---@return Frame advanced
---@return Frame special
function Designer.BuildStyle(dialog, parent, pageHost)
    local L = ns.L
    local layerBar, options = LayerControls(dialog, pageHost)
    local panel, special = Designer.Panel(parent), Designer.Panel(parent)
    local sliders, checks = {}, {}
    local function Slider(row, field, label, low, high, step, scene)
        local control = OneWoW_GUI:CreateSlider(row, {
            width = D.SLIDER_MIN, minVal = low, maxVal = high, step = step,
            fmt = step == 1 and "%.0f" or "%.2f",
            onChange = function(value) dialog:Edit(field, value, true, scene) end,
        })
        local caption = OneWoW_GUI:CreateFS(row, 12)
        caption:SetText(label)
        caption:SetJustifyH("LEFT")
        caption:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(caption, "text", "TEXT_ACCENT")
        control:SetPoint("TOPLEFT", caption, "BOTTOMLEFT", 0, -4)
        function control:Place(x, y, width)
            caption:SetPoint("TOPLEFT", row, "TOPLEFT", x, -y)
            caption:SetWidth(width)
            local _, fontSize = self.valLabel:GetFont()
            self:SetWidth(math.max(1, width - math.max(0, 3 * fontSize - 34)))
            local track = self.slider
            local ticks = math.max(track.Low:GetStringHeight(), track.High:GetStringHeight())
            return caption:GetStringHeight() + 4 + math.max(self:GetHeight(), track:GetHeight() + 1 + ticks)
        end
        tinsert(row.fields, control)
        if not scene then sliders[field] = control end
        return control, caption
    end
    local function Check(row, field, label)
        local check = OneWoW_GUI:CreateCheckbox(row, {
            label = label, wrap = true,
            onClick = function(button)
                local value = button:GetChecked()
                if field == "blend" then value = value and "ADD" or "BLEND" end
                dialog:Edit(field, value)
            end,
        })
        function check:Place(x, y, width)
            self:SetLabelWidth(width - self:GetWidth() - D.GAP)
            local height = self:GetMeasuredHeight()
            self:SetPoint("TOPLEFT", x, -y - (height - self:GetHeight()) / 2)
            return height
        end
        tinsert(row.fields, check)
        checks[field] = check
    end
    local first = FieldRow(panel)
    Slider(first, "scale", HUD_EDIT_MODE_SETTING_BAGS_SIZE, 0.25, 2, 0.01)
    Slider(first, "alpha", OPACITY, 0.1, 1, 0.01)
    Slider(first, "angle", L["PICKER_ANGLE"], -180, 180, 1)
    local second = FieldRow(panel)
    Slider(second, "x", L["OVR_POSITION_LABEL"] .. " X (%)", -50, 50, 1)
    Slider(second, "y", L["OVR_POSITION_LABEL"] .. " Y (%)", -50, 50, 1)
    local thickness, thicknessLabel = Slider(second, "thickness", L["PICKER_THICKNESS"], 0.5, 2, 0.05)
    local toggles = FieldRow(panel)
    Check(toggles, "blend", L["PICKER_ADDITIVE"])
    Check(toggles, "flipX", L["PICKER_FLIP_X"])
    Check(toggles, "flipY", L["PICKER_FLIP_Y"])
    local animation = FieldRow(panel)
    Slider(animation, "speed", SPEED, 0.25, 3, 0.05)
    Slider(animation, "intensity", L["PICKER_INTENSITY"], 0, 1, 0.01)
    Slider(animation, "delay", L["PICKER_DELAY"], 0, 5, 0.1)
    local direction = FieldRow(panel)
    Check(direction, "reverse", L["PICKER_REVERSE"])
    function panel:Sync()
        local style = dialog.draft.style[dialog.layer]
        self:SetAlpha(style.visible and 1 or 0.4)
        for key, control in pairs(sliders) do
            control.slider:SetEnabled(style.visible)
            control.slider:SetValue(style[key])
        end
        for key, check in pairs(checks) do
            check:SetEnabled(style.visible)
            check:SetChecked(style[key] == true or style[key] == "ADD")
        end
        local sliced = dialog.layer == "frame" and dialog.draft.frame:find("^atlas:auctionhouse%-itemicon%-border%-") ~= nil
        thickness:SetShown(sliced)
        thicknessLabel:SetShown(sliced)
        animation:SetShown(style.effect ~= "none")
        direction:SetShown(style.effect ~= "none")
    end

    local pins = FieldRow(special)
    local map = Slider(pins, "mapSize", L["SEARCH_LINE_PIN"], 12, 96, 1, "pin")
    local minimap = Slider(pins, "minimapSize", MINIMAP_LABEL, 10, 96, 1, "minimap")
    local placement = special:Row(D.BUTTON_HEIGHT)
    local caption = OneWoW_GUI:CreateFS(placement, 12)
    caption:SetPoint("TOPLEFT")
    caption:SetPoint("TOPRIGHT")
    caption:SetJustifyH("CENTER")
    caption:SetText(L["PICKER_ITEM"] .. " - " .. L["OVR_POSITION_LABEL"])
    OneWoW_GUI:BindThemeColor(caption, "text", "TEXT_ACCENT")
    local position = OneWoW_GUI:CreatePositionGrid(placement, {
        onChange = function(value) dialog:Edit("position", value, false, "item") end,
    })
    position:SetPoint("TOP", caption, "BOTTOM", 0, -D.GAP)
    function placement.reflow()
        return caption:GetStringHeight() + D.GAP + position:GetHeight()
    end
    function special:Sync()
        local editable = not StaticPreview(dialog)
        pins:SetShown(editable and dialog.special.pins == true)
        placement:SetShown(editable and dialog.special.position == true)
        if pins:IsShown() then
            map.slider:SetValue(dialog.draft.mapSize)
            minimap.slider:SetValue(dialog.draft.minimapSize)
        end
        if placement:IsShown() then position:SetValue(dialog.draft.position) end
    end
    return layerBar, options, panel, special
end
