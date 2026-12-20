-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- ============================================================================
-- OneWoW Color Picker
-- ============================================================================
-- One reusable dialog owns its ColorSelect. A session belongs to the control
-- that opened it; hiding that control or replacing the session cancels it.
-- ============================================================================

local OneWoW_GUI = OneWoW_GUI
local DB = OneWoW_GUI.DB
local D = OneWoW_GUI:RegisterGUIConstants({
    WIDTH = 496, WHEEL = 172, VALUE = 24, PAD = 12, GAP = 8,
    CHIP = 26, CHIP_GAP = 6, SLOTS = 10,
})
local themeKeys = {
    "ACCENT_PRIMARY", "ACCENT_SECONDARY", "ACCENT_HIGHLIGHT", "TEXT_ACCENT", "TEXT_PRIMARY",
    "TEXT_MUTED", "BG_TERTIARY", "BG_PRIMARY", "TEXT_WARNING", "BTN_DANGER_NORMAL",
}
local dialog

local function Byte(value)
    return math.floor(value * 255 + 0.5)
end

local function Hex(r, g, b)
    return string.format("%02X%02X%02X", Byte(r), Byte(g), Byte(b))
end

local function RGB(hex)
    return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

local function IndexOf(list, hex)
    for i, value in ipairs(list) do
        if value == hex then return i end
    end
end

local function Label(parent)
    local label = OneWoW_GUI:CreateFS(parent, 12)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_SECONDARY")
    return label
end

local function Card(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE", shadow = true,
    })
end

local function BuildWheel(parent)
    local selector = CreateFrame("ColorSelect", nil, parent)
    selector:SetSize(D.WHEEL + D.VALUE + 18, D.WHEEL + 12)
    selector:SetPoint("LEFT", D.PAD, 0)
    selector:EnableMouse(true)
    local wheel = selector:CreateTexture(nil, "ARTWORK")
    wheel:SetSize(D.WHEEL, D.WHEEL)
    wheel:SetPoint("LEFT")
    selector:SetColorWheelTexture(wheel)
    local value = selector:CreateTexture(nil, "ARTWORK")
    value:SetSize(D.VALUE, D.WHEEL)
    value:SetPoint("RIGHT")
    selector:SetColorValueTexture(value)

    local handles = "Interface\\Buttons\\UI-ColorPicker-Buttons"
    selector:SetColorWheelThumbTexture(handles)
    local dot = selector:GetColorWheelThumbTexture()
    dot:SetSize(12, 12)
    dot:SetTexCoord(0, 0.15625, 0, 0.625)
    dot:SetDrawLayer("OVERLAY")
    selector:SetColorValueThumbTexture(handles)
    local pointer = selector:GetColorValueThumbTexture()
    pointer:SetSize(D.VALUE + 16, 14)
    pointer:SetTexCoord(0.25, 1, 0, 0.875)
    pointer:SetDrawLayer("OVERLAY")
    return selector
end

local function Preview(parent)
    local check = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    check:SetAtlas("colorpicker-checkerboard")
    local fill = parent:CreateTexture(nil, "ARTWORK")
    fill:SetAllPoints(check)
    return { label = Label(parent), check = check, fill = fill }
end

-- Place beside the invoking control in screen coordinates, not as a child
-- anchor. The owner can move or be recycled while the dialog is being dragged.
local function Place(frame, owner)
    local x, y
    if owner then x, y = owner:GetCenter() end
    frame:ClearAllPoints()
    if not x or not y then
        frame:SetPoint("CENTER")
        return
    end
    local scale = frame:GetEffectiveScale()
    local ratio = owner:GetEffectiveScale() / scale
    local screen = UIParent:GetEffectiveScale() / scale
    local width, height = UIParent:GetWidth() * screen, UIParent:GetHeight() * screen
    local offset = owner:GetWidth() * ratio / 2 + D.PAD
    x, y = x * ratio, y * ratio
    local left = x < width / 2 and x + offset or x - offset - frame:GetWidth()
    left = math.max(10, math.min(left, width - frame:GetWidth() - 10))
    local bottom = math.max(10, math.min(y - frame:GetHeight() / 2, height - frame:GetHeight() - 10))
    frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, bottom)
end

local function BuildPalette(parent, pick)
    local row = { label = Label(parent), empty = Label(parent), chips = {} }
    row.empty:SetText(NONE)
    OneWoW_GUI:BindThemeColor(row.empty, "text", "TEXT_MUTED")
    for i = 1, D.SLOTS do
        local chip = OneWoW_GUI:CreateChromeButton(parent, {
            width = D.CHIP, height = D.CHIP,
            onClick = function(self) pick(RGB(self.hex)) end,
            onEnter = function(self) OneWoW_GUI:BindThemeColor(self, "border", "TEXT_PRIMARY") end,
            onLeave = function(self) OneWoW_GUI:BindThemeColor(self, "border", "BORDER_DEFAULT") end,
        })
        row.chips[i] = chip
    end
    function row:Paint(list)
        self.empty:SetShown(#list == 0)
        for i, chip in ipairs(self.chips) do
            chip.hex = list[i]
            chip:SetShown(chip.hex ~= nil)
            if chip.hex then
                chip:SetBackdropColor(RGB(chip.hex))
                OneWoW_GUI:BindThemeColor(chip, "border", "BORDER_DEFAULT")
            end
        end
    end
    return row
end

local function Build(result)
    local frame, parent = result.frame, result.contentFrame
    local surface, palette = Card(parent), Card(parent)
    local picker = OneWoW_GUI:CreateLayoutFrame(surface)
    local selector = BuildWheel(picker)
    local original, preview = Preview(picker), Preview(picker)
    local fields, labels = {}, {}
    local alphaLabel = Label(surface)
    alphaLabel:SetText(OPACITY)
    local alpha = OneWoW_GUI:CreateRoundSlider(surface, 280, 0, 100, 100)
    alpha.formatValue = function(value) return string.format("%d%%", value) end
    local current, favorites, recent, rows, star
    local syncing, invalid

    local function UpdateStar()
        local saved = IndexOf(favorites, current.hex) ~= nil
        local enabled = not invalid and (saved or #favorites < D.SLOTS)
        star:SetFavorite(saved)
        star:SetEnabled(enabled)
        star:SetAlpha(enabled and 1 or 0.4)
    end

    local function Validate(bad)
        if invalid then OneWoW_GUI:BindThemeColor(invalid, "border", "BORDER_SUBTLE") end
        invalid = bad
        if bad then OneWoW_GUI:BindThemeColor(bad, "border", "TEXT_WARNING") end
        result.buttons[1]:SetEnabled(not bad)
        UpdateStar()
    end

    local function WriteField(i)
        fields[i]:SetText(i == 4 and "#" .. current.hex or tostring(Byte(current[i])))
    end

    -- Do not feed wheel events back through SetColorRGB: that loses the hue
    -- at zero brightness. Likewise leave the field being typed in alone.
    local function Change(r, g, b, a, source)
        if syncing or not result.session then return end
        syncing = true
        current[1], current[2], current[3], current[4] = r, g, b, a
        current.hex = Hex(r, g, b)
        if source ~= selector and source ~= alpha then selector:SetColorRGB(r, g, b) end
        if source ~= alpha then alpha:SetValue(math.floor(a * 100 + 0.5)) end
        for i, box in ipairs(fields) do
            if box ~= source then WriteField(i) end
        end
        preview.fill:SetColorTexture(r, g, b, a)
        Validate(nil)
        syncing = false
        local callback = result.session.onPreview
        if callback and source ~= "open" then callback(r, g, b, a) end
    end

    local function Pick(r, g, b)
        Change(r, g, b, current[4])
    end
    selector:SetScript("OnColorSelect", function(_, r, g, b)
        if result.session then Change(r, g, b, current[4], selector) end
    end)
    alpha.onChange = function(value)
        if result.session then Change(current[1], current[2], current[3], value / 100, alpha) end
    end
    local function Field(i)
        labels[i] = Label(picker)
        local box
        box = OneWoW_GUI:CreateEditBox(picker, {
            showClear = false, maxLetters = i == 4 and 7 or 3,
            onFocusGained = function(self) self:HighlightText() end,
            onFocusLost = function()
                if not result.session then return end
                WriteField(i)
                if invalid == box then Validate(nil) end
            end,
            onEscapePressed = function() frame:Hide() end,
            onEnterPressed = function(self) if not invalid then self:ClearFocus() end end,
            onTextChanged = function(text, user)
                if not user or syncing or not result.session then return end
                if i == 4 then
                    local hex = text:match("^#?(%x%x%x%x%x%x)$")
                    if not hex then return Validate(box) end
                    local r, g, b = RGB(hex)
                    Change(r, g, b, current[4], box)
                else
                    local value = text:match("^%d+$") and tonumber(text)
                    if not value or value > 255 then return Validate(box) end
                    current[i] = value / 255
                    Change(current[1], current[2], current[3], current[4], box)
                end
            end,
        })
        box:SetJustifyH("CENTER")
        box:SetScript("OnTabPressed", function() fields[i % 4 + 1]:SetFocus() end)
        fields[i] = box
    end
    for i = 1, 4 do Field(i) end
    rows = { BuildPalette(palette, Pick), BuildPalette(palette, Pick), BuildPalette(palette, Pick) }
    OneWoW_GUI:BindThemePainter(palette, function()
        local colors = {}
        for i, key in ipairs(themeKeys) do colors[i] = Hex(OneWoW_GUI:GetThemeColor(key)) end
        rows[1]:Paint(colors)
    end)
    star = OneWoW_GUI:CreateFavoriteToggleButton(picker, {
        size = 24, tooltipTitle = SOCIAL_UI_FRIENDS_LIST_FAVORITE_TOOLTIP,
        onClick = function()
            local index = IndexOf(favorites, current.hex)
            if index then
                tremove(favorites, index)
            else
                tinsert(favorites, 1, current.hex)
            end
            rows[3]:Paint(favorites)
            UpdateStar()
        end,
    })

    function result:Layout()
        local gap, pad = D.GAP, D.PAD
        local line = math.max(16, labels[1]:GetStringHeight(), original.label:GetStringHeight(), preview.label:GetStringHeight())
        local fieldH = math.max(28, line + 10)
        local rowH, labelW = D.CHIP, 0
        for _, row in ipairs(rows) do
            rowH = math.max(rowH, row.label:GetStringHeight())
            labelW = math.max(labelW, row.label:GetStringWidth())
        end
        local chipsW = D.SLOTS * (D.CHIP + D.CHIP_GAP) - D.CHIP_GAP
        local half = math.max(original.label:GetStringWidth(), preview.label:GetStringWidth())
        local inputs = math.max(204, half * 2 + gap, labels[4]:GetStringWidth() + 10 * line + 2 * gap + 24)
        local left = selector:GetWidth() + 2 * pad
        local width = math.ceil(math.max(D.WIDTH, 4 * pad + labelW + pad + chipsW,
            4 * pad + left + inputs, 4 * pad + alphaLabel:GetStringWidth() + 220,
            4 * pad + self.buttons[1]:GetWidth() + self.buttons[2]:GetWidth() + self.buttons[3]:GetWidth()))
        local inner = width - 4 * pad
        local right = inner - left
        local stackH = 2 * line + 40 + 2 * fieldH + 5 * gap
        local mainH = math.max(selector:GetHeight(), stackH)
        local opacityH = alpha:IsShown() and gap + alpha:GetHeight() + alpha.Low:GetStringHeight() + 4 or 0
        local surfaceH = 2 * pad + mainH + opacityH
        local paletteH = 2 * pad + #rows * rowH + (#rows - 1) * gap
        surface:SetPoint("TOPLEFT", pad, -pad)
        surface:SetSize(width - 2 * pad, surfaceH)
        picker:SetPoint("TOPLEFT", pad, -pad)
        picker:SetSize(inner, mainH)
        local y = -(mainH - stackH) / 2
        for i, sample in ipairs({ original, preview }) do
            local x = left + (i - 1) * (right + gap) / 2
            sample.label:SetPoint("TOPLEFT", picker, "TOPLEFT", x, y)
            sample.check:SetPoint("TOPLEFT", picker, "TOPLEFT", x, y - line - gap / 2)
            sample.check:SetSize((right - gap) / 2, 40)
        end
        y = y - line - 40 - 2 * gap
        for i = 1, 3 do
            local x = left + (i - 1) * (right + gap) / 3
            labels[i]:SetPoint("TOPLEFT", picker, "TOPLEFT", x, y)
            fields[i]:SetPoint("TOPLEFT", picker, "TOPLEFT", x, y - line - gap / 2)
            fields[i]:SetSize((right - 2 * gap) / 3, fieldH)
        end
        y = y - line - fieldH - 2 * gap - fieldH / 2
        labels[4]:SetPoint("LEFT", picker, "TOPLEFT", left, y)
        fields[4]:SetPoint("LEFT", labels[4], "RIGHT", gap, 0)
        fields[4]:SetSize(right - labels[4]:GetStringWidth() - 24 - 2 * gap, fieldH)
        star:SetPoint("RIGHT", picker, "TOPRIGHT", 0, y)
        alphaLabel:SetPoint("LEFT", picker, "BOTTOMLEFT", 0, -gap - alpha:GetHeight() / 2)
        alpha:SetPoint("LEFT", alphaLabel, "RIGHT", pad, 0)
        alpha:SetWidth(inner - alphaLabel:GetStringWidth() - pad)
        palette:SetPoint("TOPLEFT", surface, "BOTTOMLEFT", 0, -gap)
        palette:SetSize(width - 2 * pad, paletteH)
        for i, row in ipairs(rows) do
            local center = -pad - rowH / 2 - (i - 1) * (rowH + gap)
            row.label:SetPoint("LEFT", palette, "TOPLEFT", pad, center)
            row.empty:SetPoint("LEFT", palette, "TOPRIGHT", -pad - chipsW, center)
            for j, chip in ipairs(row.chips) do
                chip:SetPoint("RIGHT", palette, "TOPRIGHT", -pad - (D.SLOTS - j) * (D.CHIP + D.CHIP_GAP), center)
            end
        end
        local height = self.titleBar:GetHeight() + 2 * pad + surfaceH + gap + paletteH + 49
        frame:SetSize(width, height)
        frame:SetScale(math.min(1, (UIParent:GetWidth() - 20) / width, (UIParent:GetHeight() - 20) / height))
    end

    function result:Open(options)
        local L = OneWoW.Locale:GetTable("OneWoW")
        original.label:SetText(L["PICKER_ORIGINAL"])
        preview.label:SetText(PREVIEW)
        labels[1]:SetText(L["COLOR_TOOLS_LABEL_R"])
        labels[2]:SetText(L["COLOR_TOOLS_LABEL_G"])
        labels[3]:SetText(L["COLOR_TOOLS_LABEL_B"])
        labels[4]:SetText(COLOR_PICKER_HEX)
        rows[1].label:SetText(L["PICKER_THEME"])
        rows[2].label:SetText(L["PICKER_RECENT"])
        rows[3].label:SetText(FAVORITES)
        favorites = DB:Ensure(OneWoW_GUI._settingsDB, "colorPicker", "favorites")
        recent = DB:Ensure(OneWoW_GUI._settingsDB, "colorPicker", "recent")
        rows[2]:Paint(recent)
        rows[3]:Paint(favorites)
        current = {}
        self.session = options
        alpha:SetShown(options.opacity ~= nil)
        alphaLabel:SetShown(options.opacity ~= nil)
        original.fill:SetColorTexture(options.r, options.g, options.b, options.opacity or 1)
        Change(options.r, options.g, options.b, options.opacity or 1, "open")
        self:Layout()
        Place(frame, options.owner)
        frame:Show()
        frame:Raise()
    end

    function result:Reset()
        local o = self.session
        if o then Change(o.r, o.g, o.b, o.opacity or 1) end
    end

    function result:Accept()
        local session = self.session
        if not session or invalid then return end
        local hex = current.hex
        local index = IndexOf(recent, hex)
        if index then tremove(recent, index) end
        tinsert(recent, 1, hex)
        if #recent > D.SLOTS then tremove(recent) end
        self.session = nil
        frame:Hide()
        if session.onAccept then session.onAccept(unpack(current)) end
    end

    frame:HookScript("OnHide", function()
        local session = result.session
        result.session = nil
        for _, field in ipairs(fields) do field:ClearFocus() end
        if session and session.onCancel then session.onCancel() end
    end)
end

local function OwnerHidden(owner)
    if dialog.session and dialog.session.owner == owner then dialog.frame:Hide() end
end

--- Open the shared picker. Omit opacity for RGB only. Cancel also runs on
--- Escape, title-bar close, owner dismissal and replacement by another picker.
---@param options {owner?: Frame, r: number, g: number, b: number, opacity?: number, onPreview?: fun(r:number,g:number,b:number,a:number), onAccept?: fun(r:number,g:number,b:number,a:number), onCancel?: fun()}
---@return Frame
function OneWoW_GUI:ShowColorPicker(options)
    if not dialog then
        dialog = self:GetOrCreateDialog({
            name = "OneWoWColorPickerDialog", title = COLOR_PICKER,
            width = D.WIDTH, height = 440, strata = "FULLSCREEN_DIALOG",
            buttons = {
                { text = APPLY, onClick = function() dialog:Accept() end },
                { text = CANCEL, onClick = function(frame) frame:Hide() end },
                { text = RESET, onClick = function() dialog:Reset() end },
            },
            relayout = function() if dialog then dialog:Layout() end end,
        }, Build)
        -- Pin Reset to the left; Apply and Cancel stay together on the right.
        local reset = dialog.buttons[3]
        reset:ClearAllPoints()
        reset:SetPoint("BOTTOMLEFT", D.PAD, 10)
        dialog.buttons[2]:ClearAllPoints()
        dialog.buttons[2]:SetPoint("BOTTOMRIGHT", -D.PAD, 10)
    end
    local owner = options.owner
    if owner and dialog.session and dialog.session.owner == owner then
        dialog.frame:Raise()
        return dialog.frame
    end
    dialog.frame:Hide()
    if owner and not owner._onewowColorPickerOwner then
        owner._onewowColorPickerOwner = true
        owner:HookScript("OnHide", OwnerHidden)
    end
    dialog:Open(options)
    return dialog.frame
end
