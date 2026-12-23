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

local LIST_ICON = 36
local LIST_LEFT = 10
local LIST_RING = "Azerite-Trait-RingGlow"

--- Tint the row's left contour independently of selection and the icon ring.
--- Call without a color to restore the plain border when reusing a row.
---@param row Button
---@param r number|nil
---@param g number|nil
---@param b number|nil
local function SetLeftAccent(row, r, g, b)
    row._roundChrome.surface:SetLeftAccent(r, g, b)
    -- Use the spare gap before the text rather than moving the text column.
    row._leadingInset = r and LIST_LEFT or nil
    if row._leading then
        row._leading:SetPoint("LEFT", row, "LEFT", row._leadingInset or 4, 0)
    end
end

--- Circle mask plus a desaturated ring. Vertex color paints the glow to the
--- theme, an item quality, or a class color.
---@param icon Texture
---@param size number|nil
function OneWoW_GUI:AttachIconRing(icon, size)
    if not icon or icon._ring then
        return icon and icon._ring
    end
    local parent = icon:GetParent()
    size = size or icon:GetWidth()
    if not size or size < 8 then
        size = LIST_ICON
    end

    local ring = parent:CreateTexture(nil, "ARTWORK", nil, 0)
    ring:SetAtlas(LIST_RING)
    ring:SetDesaturated(true)
    -- Stay inside the row. A larger glow paints onto the category bubble above.
    ring:SetSize(size + 6, size + 6)
    ring:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon:SetDrawLayer("ARTWORK", 1)

    local mask = parent:CreateMaskTexture()
    mask:SetAllPoints(icon)
    mask:SetTexture(Constants.UI_TGA .. "ui-round.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    icon:AddMaskTexture(mask)

    hooksecurefunc(icon, "Hide", function()
        ring:Hide()
    end)
    hooksecurefunc(icon, "Show", function()
        ring:Show()
    end)
    hooksecurefunc(icon, "SetShown", function(_, shown)
        ring:SetShown(shown)
    end)

    icon._ring = ring
    function icon:SetRingColor(r, g, b)
        if r then
            OneWoW_GUI:UnbindThemeSubtree(ring)
            ring:SetVertexColor(r, g, b, 1)
        else
            OneWoW_GUI:BindThemeColor(ring, "vertex", "ACCENT_PRIMARY")
        end
    end
    icon:SetRingColor()
    return ring
end

function OneWoW_GUI:ListingRowHeight(linesSize, withIcon)
    linesSize = linesSize or 1
    if linesSize < 1 then linesSize = 1 end
    if linesSize > 4 then linesSize = 4 end
    if withIcon ~= false then
        return self:StandardListRowHeight(linesSize)
    end
    local offset = self:GetFontSizeOffset() or 0
    local titleH = 12 + offset
    local lineH = 10 + offset
    local text = titleH
    if linesSize >= 2 then text = text + 2 + lineH end
    if linesSize >= 3 then text = text + 2 + lineH end
    if linesSize >= 4 then text = text + 2 + lineH end
    if text < 8 then text = 8 end
    return text + 12
end

local function ListingRowWantsIcon(options)
    return options.icon == true
        or options.iconTexture ~= nil
        or options.iconAtlas ~= nil
        or options.iconDesign ~= nil
end

local function ListingRowIconSize(options)
    if options.iconSize then
        return options.iconSize
    end
    if options.iconDesign ~= nil then
        return Constants.GUI.ENTRY_LIST_ICON_SIZE
    end
    return LIST_ICON
end

--- Height `CreateListingRow` paints for these options. Catalog 36px icons keep
--- the standard list height. Compact icons, icon designs, and a leading
--- checkbox use the text-line height, floored so those controls fit.
---@param options table|nil
---@return number
function OneWoW_GUI:ListingRowCreateHeight(options)
    options = options or {}
    local linesSize = options.linesSize or 1
    if linesSize < 1 then linesSize = 1 end
    if linesSize > 4 then linesSize = 4 end
    local showIcon = ListingRowWantsIcon(options)
    local iconSize = showIcon and ListingRowIconSize(options) or nil
    local catalogIcon = showIcon and iconSize >= LIST_ICON
    local height = self:ListingRowHeight(linesSize, catalogIcon)
    if options.checkbox then
        local floorH = Constants.GUI.CHECKBOX_SIZE + 4
        if height < floorH then height = floorH end
    end
    if showIcon and iconSize and not catalogIcon then
        local floorH = iconSize + 8
        if height < floorH then height = floorH end
    end
    return height
end

--- One list row for the suite. Callers pick a line count and which extras to show.
--- texts[1] is the title. The right column is the dot, star, and extra icons.
--- checkbox adds a leading enable switch. iconSize below 36 keeps a compact row.
--- iconDesign paints a suite icon canvas in the icon slot.
---@param parent Frame
---@param options table|nil
---@return Button
function OneWoW_GUI:CreateListingRow(parent, options)
    options = options or {}
    local linesSize = options.linesSize or 1
    if linesSize < 1 then linesSize = 1 end
    if linesSize > 4 then linesSize = 4 end
    local linesText = options.linesText or linesSize
    if linesText < 1 then linesText = 1 end
    if linesText > linesSize then linesText = linesSize end
    local places = options.textPlace or {}
    local showIcon = ListingRowWantsIcon(options)
    local iconSize = showIcon and ListingRowIconSize(options) or LIST_ICON
    local catalogIcon = showIcon and iconSize >= LIST_ICON

    local row = CreateFrame("Button", options.name, parent, "BackdropTemplate")
    row:SetBackdrop(nil)
    row._linesSize = linesSize
    row._bottomInset = options.bottomInset or 0
    row._linesText = linesText
    row._places = places
    row._showIcon = showIcon and true or false
    row._iconSize = iconSize
    row._heightOptions = {
        linesSize = linesSize,
        icon = options.icon,
        iconTexture = options.iconTexture,
        iconAtlas = options.iconAtlas,
        iconDesign = options.iconDesign,
        iconSize = options.iconSize,
        checkbox = options.checkbox,
    }
    row.isActive = false
    row:SetHeight(self:ListingRowCreateHeight(options))
    OneWoW_GUI:ApplyRoundChrome(row, Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(row, "border", "BORDER_SUBTLE")
    if options.zebra == false then
        row._idleFillKey = "BG_SECONDARY"
    else
        row._zebraIndex = options.zebraIndex or self:NextZebraIndex(parent)
    end
    row._sortable = options.sortable and true or false

    local tint = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    tint:SetAllPoints()
    tint:Hide()
    row._tint = tint

    if options.expand then
        local exp = options.expand
        local caret = self:CreateIconButton(row, {
            atlas = exp.expanded and "Gamepad_Rev_Minus_64" or "Gamepad_Rev_Plus_64",
            size = 16,
            tooltipTitle = exp.tooltipTitle or (exp.tooltip and exp.tooltip.title),
            tooltipText = exp.tooltipText or (exp.tooltip and exp.tooltip.desc),
            onClick = function(btn)
                exp.expanded = not exp.expanded
                local atlas = exp.expanded and "Gamepad_Rev_Minus_64" or "Gamepad_Rev_Plus_64"
                local tex = btn:GetNormalTexture()
                if tex then tex:SetAtlas(atlas) end
                if exp.onToggle then exp.onToggle(exp.expanded) end
            end,
        })
        row.expandBtn = caret
        row._leading = caret
    end

    if options.checkbox then
        local spec = type(options.checkbox) == "table" and options.checkbox or {}
        local cb = self:CreateCheckbox(row, {
            checked = spec.checked,
            onClick = spec.onClick,
            tooltipTitle = spec.tooltipTitle,
            tooltipText = spec.tooltipText,
        })
        cb.label:Hide()
        row.checkbox = cb
    end

    if showIcon then
        if options.iconDesign ~= nil then
            local host = CreateFrame("Frame", nil, row)
            host:SetSize(iconSize, iconSize)
            host:SetPoint("LEFT", row, "LEFT", LIST_LEFT, 0)
            row.icon = host
            row._iconIsDesign = true
            local canvas = self:ApplyIconDesign(host, options.iconDesign, iconSize)
            if not canvas then
                host:Hide()
                row._showIcon = false
            end
        else
            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(iconSize, iconSize)
            icon:SetPoint("LEFT", row, "LEFT", LIST_LEFT, 0)
            row.icon = icon
            if options.iconAtlas then
                icon:SetAtlas(options.iconAtlas)
                icon:SetTexCoord(0, 1, 0, 1)
            else
                local tex = options.iconTexture
                if type(options.icon) == "string" or type(options.icon) == "number" then
                    tex = tex or options.icon
                end
                icon:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
                icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            end
            if catalogIcon then
                self:AttachIconRing(icon, LIST_ICON)
            end
        end
    end

    local right = CreateFrame("Frame", nil, row)
    right:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    right:SetSize(1, 20)
    row.right = right

    -- Extra controls live immediately before the fixed action slots. Hidden
    -- actions still occupy their slot, so sibling rows share the same columns.
    if options.accessory then
        row.accessory = self:CreateLayoutFrame(right, { width = 1, height = 20 })
    end

    local pack = {}
    if options.statusDot then
        local dotHost = CreateFrame("Frame", nil, right)
        dotHost:SetSize(10, 10)
        local dot = self:CreateStatusDot(dotHost, { enabled = options.dotEnabled, size = 10 })
        dot:SetPoint("CENTER")
        row.dot = dot
        function row:SetDot(enabled)
            dot:SetStatus(enabled)
        end
        pack[#pack + 1] = { widget = dotHost, w = 10 }
    end

    local fav = options.favorite
    if fav then
        local spec = type(fav) == "table" and fav or {}
        row.favoriteBtn = self:CreateFavoriteToggleButton(right, {
            size = spec.size or 16,
            favorite = spec.isFavorite == true or spec.favorite == true,
            tooltipTitle = spec.tooltipTitle,
            tooltipText = spec.tooltipText,
            onClick = function(_, isFav)
                if spec.onChange then spec.onChange(isFav) end
            end,
        })
        pack[#pack + 1] = { widget = row.favoriteBtn, w = spec.size or 16, place = spec.place }
    end

    if options.optionalIcons then
        row.optionalIcons = {}
        for i, spec in ipairs(options.optionalIcons) do
            local btn = self:CreateIconButton(right, {
                iconTexture = spec.iconTexture or spec.icon,
                activeTexture = spec.activeTexture,
                atlas = spec.atlas,
                size = spec.size or 18,
                tint = spec.tint == true,
                check = spec.toggle == true,
                checked = spec.active == true,
                onClick = spec.onClick,
                onToggle = spec.onToggle,
                tooltipTitle = spec.tooltipTitle or (spec.tooltip and spec.tooltip.title),
                tooltipText = spec.tooltipText or (spec.tooltip and spec.tooltip.desc),
            })
            row.optionalIcons[i] = btn
            row.optionalIcons[spec.id or i] = btn
            pack[#pack + 1] = { widget = btn, w = spec.size or 18 }
        end
    end

    if options.rightText and options.rightText ~= "" then
        local fs = self:CreateFS(right, 10)
        fs:SetJustifyH("RIGHT")
        fs:SetWordWrap(false)
        fs:SetText(options.rightText)
        self:BindThemeColor(fs, "text", "TEXT_MUTED")
        row.rightText = fs
        pack[#pack + 1] = { widget = fs, w = 48 }
    end

    row.texts = {}
    local incoming = options.texts or {}
    for i = 1, linesText do
        local fs = self:CreateFS(row, i == 1 and 12 or 10)
        fs:SetWordWrap(false)
        fs:SetText(incoming[i] or "")
        if i == 1 then
            self:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        else
            self:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        end
        row.texts[i] = fs
    end
    row.label = row.texts[1]
    row.title = row.texts[1]
    row.detail = row.texts[2]
    row.nameText = row.texts[1]
    row.line2 = row.texts[2]
    row.line3 = row.texts[3]
    row.SetLeftAccent = SetLeftAccent

    function row:SetText(index, text)
        local fs = self.texts[index]
        if fs then fs:SetText(text or "") end
    end

    function row:SetIconRing(r, g, b)
        if self.icon and self.icon.SetRingColor then
            self.icon:SetRingColor(r, g, b)
        end
    end

    function row:SetTitleColor(r, g, b)
        local fs = self.texts[1]
        if not fs or not r then return end
        self._titleRGB = { r, g, b }
        fs:SetTextColor(r, g, b, 1)
        self:SetIconRing(r, g, b)
    end

    function row:SetIcon(texture, atlas)
        if not self.icon or self._iconIsDesign then return end
        if atlas and atlas ~= "" then
            self.icon:SetAtlas(atlas)
            self.icon:SetTexCoord(0, 1, 0, 1)
        else
            self.icon:SetTexture(texture)
            self.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end
    end

    function row:SetRightText(text)
        if not self.rightText then
            if not text or text == "" then return end
            local fs = OneWoW_GUI:CreateFS(right, 10)
            fs:SetJustifyH("RIGHT")
            fs:SetWordWrap(false)
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_MUTED")
            self.rightText = fs
            pack[#pack + 1] = { widget = fs, w = 48 }
        end
        self.rightText:SetText(text or "")
        self.rightText:SetShown(text ~= nil and text ~= "")
        self:Layout()
    end

    function row:SetFrameStyle(style)
        self._frameStyle = style
        if not self._titleRGB then
            local tint = style and style.background
            if tint then
                self:SetIconRing(tint[1], tint[2], tint[3])
            else
                self:SetIconRing()
            end
        end
        self:Paint()
    end

    function row:Paint()
        local style = self._frameStyle
        local function applyTint(rgb, amount)
            self._tint:Hide()
            if not rgb then
                return false
            end
            local br, bgc, bb = OneWoW_GUI:GetThemeColor(self._idleFillKey or "BG_SECONDARY")
            local mix = amount or 0.45
            self:SetBackdropColor(
                br + (rgb[1] - br) * mix,
                bgc + (rgb[2] - bgc) * mix,
                bb + (rgb[3] - bb) * mix,
                1
            )
            return true
        end
        if self.isActive then
            if not (style and style.highlight and applyTint(style.highlight, 0.45)) then
                self._tint:Hide()
                OneWoW_GUI:ApplyListRowFill(self, { selected = true })
            end
            OneWoW_GUI:BindThemeColor(self, "border", "BORDER_ACCENT")
        elseif self._hover then
            if not (style and style.hover and applyTint(style.hover, 0.28)) then
                self._tint:Hide()
                OneWoW_GUI:ApplyListRowFill(self, { hover = true })
            end
        elseif style and style.background and applyTint(style.background, 0.22) then
            OneWoW_GUI:BindThemeColor(self, "border", "BORDER_SUBTLE")
        else
            self._tint:Hide()
            OneWoW_GUI:ApplyListRowFill(self, {
                zebraIndex = self._zebraIndex,
                fillKey = self._idleFillKey,
            })
            OneWoW_GUI:BindThemeColor(self, "border", "BORDER_SUBTLE")
        end
        local fs = self.texts[1]
        if fs and not self._titleRGB then
            OneWoW_GUI:BindThemeColor(fs, "text", self.isActive and "TEXT_ACCENT" or "TEXT_PRIMARY")
        end
    end

    function row:SetActive(active)
        self.isActive = active and true or false
        self:Paint()
    end

    function row:Layout()
        local h = OneWoW_GUI:ListingRowCreateHeight(self._heightOptions) + (self._bottomInset or 0)
        self:SetHeight(h)
        local gap = 6
        local cursor = 0
        local topCursor = 0
        for i = 1, #pack do
            local item = pack[i]
            local w = item.w
            if item.widget.GetStringWidth then
                local measured = item.widget:GetStringWidth() or 0
                if measured > w then w = measured end
            end
            item.widget:ClearAllPoints()
            if item.place == "top" then
                item.widget:SetPoint("TOPRIGHT", self, "TOPRIGHT", -8 - topCursor, -6)
                topCursor = topCursor + w + gap
            else
                item.widget:SetPoint("RIGHT", right, "RIGHT", -cursor, 0)
                cursor = cursor + w + gap
            end
        end
        if self.accessory then
            self.accessory:ClearAllPoints()
            self.accessory:SetPoint("RIGHT", right, "RIGHT", -cursor, 0)
            cursor = cursor + self.accessory:GetWidth()
        end
        right:SetWidth(math.max(1, cursor, topCursor, self._rightReserve or 0))

        local lead = 0
        if self._leading then
            lead = (self._leading:GetWidth() or 16) + 4
            self._leading:ClearAllPoints()
            self._leading:SetPoint("LEFT", self, "LEFT", self._leadingInset or 4, 0)
        end
        if self.checkbox then
            self.checkbox:ClearAllPoints()
            self.checkbox:SetPoint("LEFT", self, "LEFT", (self._leadingInset or 4) + lead, 0)
            lead = lead + (self.checkbox:GetWidth() or Constants.GUI.CHECKBOX_SIZE) + 4
        end
        if self.icon then
            self.icon:ClearAllPoints()
            self.icon:SetPoint("LEFT", self, "LEFT", LIST_LEFT + lead, 0)
        end
        local textLeft = LIST_LEFT + lead + (self._textIndent or 0)
        if self.icon and self.icon:IsShown() then
            textLeft = LIST_LEFT + lead + (self._iconSize or LIST_ICON) + 8 + (self._textIndent or 0)
        end
        local offset = OneWoW_GUI:GetFontSizeOffset() or 0
        local titleH = 12 + offset
        local lineH = 10 + offset
        local n = self._linesText
        local stackH = 0
        if n >= 1 then stackH = titleH end
        if n >= 2 then stackH = stackH + 2 + lineH end
        if n >= 3 then stackH = stackH + 2 + lineH end
        if n >= 4 then stackH = stackH + 2 + lineH end
        local boxH = h - (self._bottomInset or 0)
        local top = -math.floor((boxH - stackH) / 2)
        local centerSingle = n == 1 and (self._places[1] == "center" or self._linesSize > 1)

        for i = 1, n do
            local fs = self.texts[i]
            local place = self._places[i] or "left"
            fs:ClearAllPoints()
            fs:SetWordWrap(false)
            if place == "bottomLeft" then
                fs:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", textLeft, 6)
                fs:SetPoint("RIGHT", right, "LEFT", -8, 0)
                fs:SetJustifyH("LEFT")
            elseif place == "bottomRight" then
                fs:SetJustifyH("RIGHT")
                fs:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", -8, 0)
            elseif place == "center" then
                fs:SetPoint("LEFT", self, "LEFT", textLeft, 0)
                fs:SetPoint("RIGHT", right, "LEFT", -8, 0)
                fs:SetJustifyH("CENTER")
                fs:SetJustifyV("MIDDLE")
            elseif centerSingle and i == 1 and not self._places[1] then
                fs:SetPoint("LEFT", self, "LEFT", textLeft, 0)
                fs:SetPoint("RIGHT", right, "LEFT", -8, 0)
                fs:SetJustifyH("LEFT")
                fs:SetJustifyV("MIDDLE")
            else
                local y = top
                if i > 1 then
                    y = top - titleH - 2 - (i - 2) * (lineH + 2)
                end
                fs:SetPoint("TOPLEFT", self, "TOPLEFT", textLeft, y)
                fs:SetPoint("RIGHT", right, "LEFT", -8, 0)
                fs:SetJustifyH("LEFT")
            end
        end
    end

    row:SetScript("OnEnter", function(myself)
        myself._hover = true
        myself:Paint()
        if options.onEnter then options.onEnter(myself) end
    end)
    row:SetScript("OnLeave", function(myself)
        myself._hover = false
        myself:Paint()
        if options.onLeave then options.onLeave(myself) end
    end)

    local function handleClick(myself, button)
        if button == "RightButton" and type(options.contextMenu) == "function" then
            options.contextMenu(myself)
            return
        end
        if options.onClick then
            options.onClick(myself, button)
        end
    end
    if options.onClick or options.contextMenu then
        row:SetScript("OnClick", handleClick)
    end
    if options.contextMenu then
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    end

    if options.titleColor then
        row:SetTitleColor(unpack(options.titleColor))
    end
    if options.frame then
        row:SetFrameStyle(options.frame)
    else
        row:Paint()
    end
    if options.ringColor then
        row:SetIconRing(unpack(options.ringColor))
    end

    self:AddFontReflow(row, function()
        row:Layout()
    end)
    row:Layout()
    return row
end

function OneWoW_GUI:CreateListRowBasic(parent, options)
    options = options or {}
    local linesSize = options.linesSize
    if not linesSize then
        linesSize = (options.detail and options.detail ~= "") and 2 or 1
    end
    local texts = { options.label or "" }
    local linesText = 1
    if options.detail and options.detail ~= "" then
        texts[2] = options.detail
        linesText = 2
    elseif linesSize > 1 then
        linesText = linesSize
    end
    local row = self:CreateListingRow(parent, {
        linesSize = linesSize,
        linesText = linesText,
        texts = texts,
        icon = false,
        statusDot = options.showDot and true or false,
        dotEnabled = options.dotEnabled,
        favorite = options.favoriteToggle,
        rightText = options.showValueText and options.valueText or nil,
        zebra = options.zebra,
        zebraIndex = options.zebraIndex,
        onClick = options.onClick,
    })
    if options.showFavoriteGlyph and not row.favoriteBtn then
        row.favoriteGlyph = row:CreateTexture(nil, "OVERLAY")
        row.favoriteGlyph:SetSize(14, 14)
        row.favoriteGlyph:SetTexture(Constants.MEDIA_BASE .. "Icons\\_1wUsed\\fav-filled.png")
        self:BindThemeColor(row.favoriteGlyph, "vertex", "ACCENT_PRIMARY")
        row.favoriteGlyph:SetPoint("RIGHT", row.right, "RIGHT", 0, 0)
    end
    row.valueText = row.rightText
    self:NoteBuiltWidget("controls", options.label or "", function(host)
        return self:CreateFitTextButton(host, {
            text = options.label or "",
            onClick = function() end,
        })
    end)
    return row
end

--- Height of a standard list row at the current font size. Title, detail,
--- and the storage line each get a line, plus padding, so a larger font
--- does not paint those lines on top of each other.
---@return number
function OneWoW_GUI:EntityListRowHeight()
    return self:StandardListRowHeight(3)
end

--- Shared list-row height. 1, 2, or 3 text lines. The icon is 36 and the
--- row is at least tall enough to hold it.
---@param lines number|nil
---@return number
function OneWoW_GUI:StandardListRowHeight(lines)
    lines = lines or 1
    if lines < 1 then lines = 1 end
    if lines > 3 then lines = 3 end
    local offset = self:GetFontSizeOffset() or 0
    local titleH = 12 + offset
    local lineH = 10 + offset
    local text = titleH
    if lines >= 2 then text = text + 2 + lineH end
    if lines >= 3 then text = text + 2 + lineH end
    local body = text
    if body < 36 then body = 36 end
    return body + 12
end

-- Select runs on mouse-up so mouse-down can start a reorder drag
-- without the list rebuild destroying the drag ghost.
-- actions[1] is the rightmost button. barColor is the caller's saved color.
function OneWoW_GUI:CreateEntityListRow(parent, options)
    options = options or {}
    local height = options.height or self:EntityListRowHeight()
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
