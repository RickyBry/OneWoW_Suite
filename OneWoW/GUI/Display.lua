local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame

local Constants = OneWoW_GUI.Constants

function OneWoW_GUI:CreateStatusDot(parent, options)
    options = options or {}
    local size = options.size or 8

    local dot = parent:CreateTexture(nil, "OVERLAY")
    dot:SetSize(size, size)
    dot:SetTexture(Constants.BACKDROP_SIMPLE.bgFile)

    local function paint(colorKey, enabled)
        if colorKey then
            OneWoW_GUI:BindThemeColor(dot, "vertex", colorKey)
        elseif enabled == true then
            OneWoW_GUI:BindThemeColor(dot, "vertex", "DOT_FEATURES_ENABLED")
        elseif enabled == false then
            OneWoW_GUI:BindThemeColor(dot, "vertex", "DOT_FEATURES_DISABLED")
        end
    end

    paint(options.colorKey, options.enabled)

    function dot:SetStatus(enabled)
        paint(nil, enabled)
    end

    return dot
end

--- Ready / not-ready mark. The check and the X live here, including the hover tip.
---@param parent Frame
---@param options table|nil size
---@return Frame
function OneWoW_GUI:CreateStatusMark(parent, options)
    options = options or {}
    local size = options.size or 14
    local host = self:CreateLayoutFrame(parent, { width = size, height = size })
    host:EnableMouse(true)
    local mark = host:CreateTexture(nil, "OVERLAY")
    mark:SetAllPoints(host)

    function host:SetMark(texture, colorKey, tip)
        mark:SetTexture(texture)
        self._tip = tip
        self._color = colorKey
        if colorKey then
            mark:SetVertexColor(OneWoW_GUI:GetThemeColor(colorKey))
        else
            mark:SetVertexColor(1, 1, 1, 1)
        end
    end

    host:SetScript("OnEnter", function(myself)
        if not myself._tip or myself._tip == "" then return end
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor(myself._color or "TEXT_PRIMARY")
        GameTooltip:SetText(myself._tip, r, g, b, 1, true)
        GameTooltip:Show()
    end)
    host:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return host
end

--- Odd rows use BG_PRIMARY, even rows BG_SECONDARY.
---@param index number|nil
---@return string
function OneWoW_GUI:GetZebraThemeKey(index)
    if (index or 0) % 2 == 1 then
        return "BG_PRIMARY"
    end
    return "BG_SECONDARY"
end

--- Next 1-based stripe index for stacked rows on parent. ClearFrame resets the seq.
---@param parent Frame
---@return number
function OneWoW_GUI:NextZebraIndex(parent)
    parent._onewowZebraSeq = (parent._onewowZebraSeq or 0) + 1
    return parent._onewowZebraSeq
end

--- Idle / hover / selected fill. fillKey wins when set (quest section tints, opt-out).
---@param frame Frame
---@param state table|nil
function OneWoW_GUI:ApplyListRowFill(frame, state)
    state = state or {}
    local fillKey
    if state.fillKey then
        fillKey = state.fillKey
    elseif state.selected then
        fillKey = "BG_ACTIVE"
    elseif state.hover then
        fillKey = "BG_HOVER"
    elseif state.header then
        fillKey = "BG_TERTIARY"
    else
        fillKey = self:GetZebraThemeKey(state.zebraIndex or frame._zebraIndex or 1)
    end
    OneWoW_GUI:BindThemeColor(frame, "bg", fillKey)
end

function OneWoW_GUI:CreateListRowBasic(parent, options)
    options = options or {}
    local height = options.height or 30
    local labelText = options.label or ""
    local onClick = options.onClick
    local showDot = options.showDot
    local dotEnabled = options.dotEnabled
    local showValueText = options.showValueText
    local valueText = options.valueText or ""
    local showFavoriteGlyph = options.showFavoriteGlyph
    local favoriteToggle = options.favoriteToggle

    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetHeight(height)
    OneWoW_GUI:ApplyRoundChrome(row, Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(row, "border", "BORDER_SUBTLE")
    row.isActive = false

    local useZebra = options.zebra ~= false
    if useZebra then
        row._zebraIndex = options.zebraIndex or OneWoW_GUI:NextZebraIndex(parent)
    else
        row._idleFillKey = "BG_SECONDARY"
    end
    OneWoW_GUI:ApplyListRowFill(row, {
        zebraIndex = row._zebraIndex,
        fillKey = row._idleFillKey,
    })

    if showDot then
        row.dot = self:CreateStatusDot(row, { enabled = dotEnabled })
        row.dot:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    end

    if favoriteToggle and type(favoriteToggle) == "table" and Constants.FAVORITE_ATLAS then
        local ft = favoriteToggle
        row.favoriteBtn = self:CreateFavoriteToggleButton(row, {
            size     = ft.size or 18,
            favorite = ft.isFavorite == true,
            tooltipTitle = ft.tooltipTitle,
            tooltipText  = ft.tooltipText,
            onClick = function(_, isFav)
                if ft.onChange then
                    ft.onChange(isFav)
                end
            end,
        })
        if showDot and row.dot then
            row.favoriteBtn:SetPoint("RIGHT", row.dot, "LEFT", -6, 0)
        else
            row.favoriteBtn:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        end
        row.favoriteBtn:SetFrameLevel((row:GetFrameLevel() or 0) + 20)
    elseif showFavoriteGlyph and Constants.FAVORITE_ATLAS then
        row.favoriteGlyph = row:CreateTexture(nil, "OVERLAY")
        row.favoriteGlyph:SetSize(14, 14)
        row.favoriteGlyph:SetAtlas(Constants.FAVORITE_ATLAS)
        if showDot and row.dot then
            row.favoriteGlyph:SetPoint("RIGHT", row.dot, "LEFT", -6, 0)
        else
            row.favoriteGlyph:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        end
    end

    if showValueText then
        row.valueText = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        OneWoW_GUI:SetFontBaseSize(row.valueText, 10)
        OneWoW_GUI:SafeSetFont(row.valueText, OneWoW_GUI:GetFont(), 10)
        OneWoW_GUI:BindThemeColor(row.valueText, "text", "TEXT_MUTED")
        row.valueText:SetJustifyH("RIGHT")
        row.valueText:SetText(valueText)
    end

    -- Right-edge stack: dot (outer) → favorite → valueText → label.
    if row.valueText then
        if row.favoriteBtn then
            row.valueText:SetPoint("RIGHT", row.favoriteBtn, "LEFT", -6, 0)
        elseif row.favoriteGlyph then
            row.valueText:SetPoint("RIGHT", row.favoriteGlyph, "LEFT", -6, 0)
        elseif row.dot then
            row.valueText:SetPoint("RIGHT", row.dot, "LEFT", -6, 0)
        else
            row.valueText:SetPoint("RIGHT", row, "RIGHT", -8, 0)
        end
    end

    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(row.label, 12)
    OneWoW_GUI:SafeSetFont(row.label, OneWoW_GUI:GetFont(), 12)
    row.label:SetPoint("LEFT", row, "LEFT", 10, 0)
    if row.valueText then
        row.label:SetPoint("RIGHT", row.valueText, "LEFT", -4, 0)
    elseif showDot then
        local labelRightPad = -24
        if row.favoriteBtn then
            labelRightPad = -48
        elseif showFavoriteGlyph and row.favoriteGlyph then
            labelRightPad = -40
        end
        row.label:SetPoint("RIGHT", row, "RIGHT", labelRightPad, 0)
    else
        row.label:SetPoint("RIGHT", row, "RIGHT", -10, 0)
    end
    row.label:SetJustifyH("LEFT")
    row.label:SetText(labelText)
    OneWoW_GUI:BindThemeColor(row.label, "text", "TEXT_PRIMARY")

    function row:SetActive(active)
        self.isActive = active
        if active then
            OneWoW_GUI:ApplyListRowFill(self, { selected = true })
            OneWoW_GUI:BindThemeColor(self, "border", "BORDER_ACCENT")
            OneWoW_GUI:BindThemeColor(self.label, "text", "TEXT_ACCENT")
        else
            OneWoW_GUI:ApplyListRowFill(self, {
                zebraIndex = self._zebraIndex,
                fillKey = self._idleFillKey,
            })
            OneWoW_GUI:BindThemeColor(self, "border", "BORDER_SUBTLE")
            OneWoW_GUI:BindThemeColor(self.label, "text", "TEXT_PRIMARY")
        end
    end

    row:SetScript("OnEnter", function(myself)
        if not myself.isActive then
            OneWoW_GUI:ApplyListRowFill(myself, { hover = true })
            OneWoW_GUI:BindThemeColor(myself.label, "text", "TEXT_ACCENT")
        end
    end)
    row:SetScript("OnLeave", function(myself)
        if not myself.isActive then
            OneWoW_GUI:ApplyListRowFill(myself, {
                zebraIndex = myself._zebraIndex,
                fillKey = myself._idleFillKey,
            })
            OneWoW_GUI:BindThemeColor(myself.label, "text", "TEXT_PRIMARY")
        end
    end)

    if onClick then
        row:SetScript("OnClick", function(myself, button)
            onClick(myself, button)
        end)
    end

    self:NoteBuiltWidget("controls", labelText, function(parent)
        return self:CreateFitTextButton(parent, {
            text = labelText,
            onClick = function() end,
        })
    end)
    return row
end

-- Select runs on mouse-up so mouse-down can start a reorder drag
-- without the list rebuild destroying the drag ghost.
-- actions[1] is the rightmost button. barColor is the caller's saved color.
function OneWoW_GUI:CreateEntityListRow(parent, options)
    options = options or {}
    local height = options.height or 52
    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(height)
    if options.yOffset ~= nil then
        row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, options.yOffset)
        row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, options.yOffset)
    end
    OneWoW_GUI:ApplyRoundChrome(row, Constants.BACKDROP_INNER_NO_INSETS)
    row._zebraIndex = options.zebraIndex or OneWoW_GUI:NextZebraIndex(parent)
    local selected = options.selected == true
    OneWoW_GUI:ApplyListRowFill(row, {
        zebraIndex = row._zebraIndex,
        selected = selected,
    })
    OneWoW_GUI:BindThemeColor(row, "border", selected and "BORDER_ACCENT" or "BORDER_SUBTLE")

    local barColor = options.barColor
    if barColor then
        local bar = row:CreateTexture(nil, "ARTWORK")
        bar:SetPoint("TOPLEFT", row, "TOPLEFT", 2, -3)
        bar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 2, 3)
        bar:SetWidth(4)
        bar:SetColorTexture(barColor[1], barColor[2], barColor[3], 1)
        row.colorBar = bar
    end

    local caretPad = 0
    local expand = options.expand
    if expand then
        local expanded = expand.expanded == true
        local caret = OneWoW_GUI:CreateIconButton(row, {
            atlas = expanded and "Gamepad_Rev_Minus_64" or "Gamepad_Rev_Plus_64",
            size = 16,
            tooltipTitle = expand.tooltipTitle,
            tooltipText = expand.tooltipText,
            onClick = function(btn)
                expanded = not expanded
                local tex = btn:GetNormalTexture()
                if tex then
                    tex:SetAtlas(expanded and "Gamepad_Rev_Minus_64" or "Gamepad_Rev_Plus_64")
                end
                if expand.onToggle then
                    expand.onToggle(expanded)
                end
            end,
        })
        caret:SetPoint("LEFT", row, "LEFT", barColor and 6 or 4, 0)
        row.expandBtn = caret
        caretPad = 18
    end

    local iconX = (barColor and 10 or 8) + caretPad
    local textX = (barColor and 12 or 10) + caretPad
    if options.icon or options.iconAtlas then
        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(26, 26)
        icon:SetPoint("LEFT", row, "LEFT", iconX, 0)
        if options.iconAtlas then
            icon:SetAtlas(options.iconAtlas)
        else
            icon:SetTexture(options.icon)
            icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end
        row.iconTexture = icon
        textX = iconX + 32
    end

    local rightReserve = 6
    row.actions = {}
    local anchor
    local actions = options.actions or {}
    for i = 1, #actions do
        local spec = actions[i]
        local btn = OneWoW_GUI:CreateIconButton(row, {
            iconTexture = spec.iconTexture,
            atlas = spec.atlas,
            size = spec.size or 18,
            check = spec.toggle == true,
            checked = spec.active == true,
            onToggle = spec.onToggle,
            onClick = spec.onClick,
            tooltipTitle = spec.tooltipTitle,
            tooltipText = spec.tooltipText,
        })
        if anchor then
            btn:SetPoint("RIGHT", anchor, "LEFT", -2, 0)
        else
            btn:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -rightReserve, 5)
        end
        anchor = btn
        row.actions[i] = btn
    end

    local titleRight = -(rightReserve + 4)
    local title = OneWoW_GUI:CreateFS(row, 12)
    title:SetPoint("TOPLEFT", row, "TOPLEFT", textX, -7)
    title:SetPoint("TOPRIGHT", row, "TOPRIGHT", titleRight, -7)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    title:SetText(options.title or "")
    OneWoW_GUI:BindThemeColor(title, "text", "TEXT_PRIMARY")
    row.titleFS = title

    local storageFS
    if options.storageText and options.storageText ~= "" then
        storageFS = OneWoW_GUI:CreateFS(row, 10)
        storageFS:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", textX, 7)
        storageFS:SetJustifyH("LEFT")
        storageFS:SetText(options.storageText)
        OneWoW_GUI:BindThemeColor(storageFS, "text", "TEXT_MUTED")
        row.storageFS = storageFS
    end

    if options.detail and options.detail ~= "" then
        local detail = OneWoW_GUI:CreateFS(row, 10)
        if storageFS then
            detail:SetPoint("BOTTOMLEFT", storageFS, "TOPLEFT", 0, 1)
        else
            detail:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", textX, 7)
        end
        detail:SetPoint("RIGHT", row, "RIGHT", titleRight, 0)
        detail:SetJustifyH("LEFT")
        detail:SetWordWrap(false)
        detail:SetText(options.detail)
        OneWoW_GUI:BindThemeColor(detail, "text", "TEXT_SECONDARY")
        row.detailFS = detail
    end

    row:EnableMouse(true)
    row:SetScript("OnMouseUp", function()
        local suppress = options.shouldSuppressSelect
        if suppress and suppress() then
            return
        end
        if options.onSelect then
            options.onSelect()
        end
    end)
    row:SetScript("OnEnter", function(self)
        if not selected then
            OneWoW_GUI:ApplyListRowFill(self, { hover = true })
        end
    end)
    row:SetScript("OnLeave", function(self)
        if not selected then
            OneWoW_GUI:ApplyListRowFill(self, { zebraIndex = self._zebraIndex })
        end
    end)
    return row
end
