-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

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
    row:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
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

    return row
end
