-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame
local unpack = unpack

local Constants = OneWoW_GUI.Constants

local CLEAR_BTN_SIZE = 14
local CLEAR_RIGHT_INSET = 18 -- room for clear button so glyphs don't sit under the X
local MIN_CLEAR_WIDTH = 80 -- narrower fixed-width boxes cannot host the X

--- Attach a clear-X to an EditBox. Hidden when the box is empty or showing
--- placeholderText. Bumps the right text inset so glyphs do not sit under the X.
---@param box EditBox
---@param options table|nil { onClear?: fun(box: EditBox), clearTooltip?: string, adjustInsets?: boolean }
function OneWoW_GUI:AttachClearButton(box, options)
    options = options or {}
    local onClear = options.onClear
    local clearTooltip = options.clearTooltip
    local adjustInsets = options.adjustInsets
    if adjustInsets ~= false then
        local left, right, top, bottom = box:GetTextInsets()
        if right < CLEAR_RIGHT_INSET then
            box:SetTextInsets(left, CLEAR_RIGHT_INSET, top, bottom)
        end
    end

    local clearBtn = CreateFrame("Button", nil, box)
    clearBtn:SetSize(CLEAR_BTN_SIZE, CLEAR_BTN_SIZE)
    clearBtn:SetPoint("RIGHT", box, "RIGHT", -3, 0)
    clearBtn:SetFrameLevel((box:GetFrameLevel() or 0) + 5)
    clearBtn:EnableMouse(true)
    clearBtn:Hide()

    local clearTex = clearBtn:CreateTexture(nil, "ARTWORK")
    clearTex:SetAllPoints()
    clearTex:SetTexture(Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-clear.png")
    clearBtn.icon = clearTex

    local function PaintClearIcon(hovered)
        if hovered then
            OneWoW_GUI:BindThemeColor(clearTex, "vertex", "TEXT_PRIMARY")
        else
            OneWoW_GUI:BindThemeColor(clearTex, "vertex", "TEXT_MUTED")
        end
    end
    PaintClearIcon(false)

    clearBtn:SetScript("OnEnter", function(myself)
        PaintClearIcon(true)
        if clearTooltip and clearTooltip ~= "" then
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetText(clearTooltip, 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    clearBtn:SetScript("OnLeave", function()
        PaintClearIcon(false)
        GameTooltip:Hide()
    end)
    clearBtn:SetScript("OnClick", function()
        box:SetText("")
        OneWoW_GUI:BindThemeColor(box, "text", "TEXT_PRIMARY")
        if box.RestorePlaceholder and box.placeholderText and box.placeholderText ~= "" then
            box:RestorePlaceholder()
        end
        box:ClearFocus()
        box:UpdateClearButton()
        if onClear then
            onClear(box)
        end
    end)

    box.clearButton = clearBtn

    function box:UpdateClearButton()
        local text
        if self.GetSearchText then
            text = self:GetSearchText()
        else
            text = self:GetText() or ""
            local placeholder = self.placeholderText
            if placeholder and placeholder ~= "" and text == placeholder then
                text = ""
            end
        end
        if text ~= "" then
            self.clearButton:Show()
        else
            self.clearButton:Hide()
        end
    end

    -- SetScript("OnTextChanged") replaces the handler and drops HookScripts.
    -- Split-panel tabs do that after create, so wrap SetScript and always
    -- run UpdateClearButton after whatever they install.
    local origSetScript = box.SetScript
    function box:SetScript(handler, script)
        if handler == "OnTextChanged" then
            origSetScript(self, handler, function(myself, userInput)
                if script then
                    script(myself, userInput)
                end
                myself:UpdateClearButton()
            end)
            return
        end
        return origSetScript(self, handler, script)
    end
    box:SetScript("OnTextChanged", box:GetScript("OnTextChanged"))
    box:HookScript("OnEditFocusGained", function(myself)
        myself:UpdateClearButton()
    end)
    box:UpdateClearButton()
end

--- Edit box. `chrome = false` skips the round panel so the box can sit in a bar that already paints.
function OneWoW_GUI:CreateEditBox(parent, options)
    options = options or {}
    local name = options.name
    local width = options.width
    local height = options.height or Constants.GUI.SEARCH_HEIGHT
    local placeholderText = options.placeholderText or ""
    local maxLetters = options.maxLetters
    local onTextChanged = options.onTextChanged
    local onClear = options.onClear
    local showClear = options.showClear
    if showClear == nil then
        showClear = not width or width >= MIN_CLEAR_WIDTH
    end
    local clearTooltip = options.clearTooltip
    local spacing = OneWoW_GUI:GetSpacing("SM")
    local bare = options.chrome == false
    local fontSize = options.fontSize or 12

    local box = CreateFrame("EditBox", name, parent, bare and nil or "BackdropTemplate")
    box.placeholderText = placeholderText

    if width then
        box:SetSize(width, height)
    else
        box:SetHeight(height)
    end
    if not bare then
        OneWoW_GUI:ApplyRoundChrome(box, nil, "panel")
        OneWoW_GUI:BindThemeColor(box, "bg", "BG_TERTIARY")
        OneWoW_GUI:BindThemeColor(box, "border", "BORDER_SUBTLE")
    end
    OneWoW_GUI:SetFontBaseSize(box, fontSize)
    OneWoW_GUI:SafeSetFont(box, OneWoW_GUI:GetFont(), fontSize)
    if options.textInsets then
        local inset = options.textInsets
        box:SetTextInsets(inset[1], inset[2], inset[3], inset[4])
    else
        box:SetTextInsets(spacing, spacing, 0, 0)
    end
    box:SetAutoFocus(false)
    box:EnableMouse(true)
    -- textColor keeps coin digits on the money input. Theme text would
    -- repaint them on focus and ignore Display - Currency.
    if options.textColor then
        box._fixedTextColor = options.textColor
        box:SetTextColor(options.textColor[1], options.textColor[2], options.textColor[3])
    else
        OneWoW_GUI:BindThemeColor(box, "text", "TEXT_MUTED")
    end
    box:SetText(placeholderText)

    if maxLetters then
        box:SetMaxLetters(maxLetters)
    end

    box:SetScript("OnEscapePressed", function(myself)
        myself:ClearFocus()
        if options.onEscapePressed then
            options.onEscapePressed(myself)
        end
    end)

    box:SetScript("OnEditFocusGained", function(myself)
        if not bare then
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_ACCENT")
        end
        if myself:GetText() == myself.placeholderText then
            myself:SetText("")
            if not myself._fixedTextColor then
                OneWoW_GUI:BindThemeColor(myself, "text", "TEXT_PRIMARY")
            end
        end
        if myself._fixedTextColor then
            local c = myself._fixedTextColor
            myself:SetTextColor(c[1], c[2], c[3])
        end
        if options.onFocusGained then
            options.onFocusGained(myself)
        end
    end)

    box:SetScript("OnEditFocusLost", function(myself)
        if not bare then
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_SUBTLE")
        end
        myself:RestorePlaceholder()
        if myself._fixedTextColor then
            local c = myself._fixedTextColor
            myself:SetTextColor(c[1], c[2], c[3])
        end
        if options.onFocusLost then
            options.onFocusLost(myself)
        end
    end)

    function box:RestorePlaceholder()
        if self:GetText() == "" and self.placeholderText and self.placeholderText ~= "" then
            self:SetText(self.placeholderText)
            if not self._fixedTextColor then
                OneWoW_GUI:BindThemeColor(self, "text", "TEXT_MUTED")
            end
        end
        if self.UpdateClearButton then
            self:UpdateClearButton()
        end
    end

    function box:GetSearchText()
        local text = self:GetText()
        if text == self.placeholderText then return "" end
        return text
    end

    if showClear then
        self:AttachClearButton(box, {
            onClear = onClear,
            clearTooltip = clearTooltip,
        })
    end

    if onTextChanged then
        box:HookScript("OnTextChanged", function(myself, userInput)
            local text = myself:GetText()
            if text == myself.placeholderText then text = "" end
            onTextChanged(text, userInput)
        end)
    end

    if options.onEnterPressed then
        box:SetScript("OnEnterPressed", options.onEnterPressed)
    end

    if options.onKeyDown then
        box:SetScript("OnKeyDown", options.onKeyDown)
    end

    box._baseHeight = height
    function box:FitTextInside()
        local _, size = self:GetFont()
        size = size or fontSize
        local want = math.ceil(size + 8)
        local minH = self._baseHeight or height
        if want < minH then want = minH end
        if math.abs((self:GetHeight() or 0) - want) > 0.5 then
            self:SetHeight(want)
        end
        local boxH = self:GetHeight() or want
        local v = math.max(1, math.floor((boxH - size) / 2))
        local left, right = self:GetTextInsets()
        self:SetTextInsets(left, right, v, v)
        if self.SetJustifyV then
            self:SetJustifyV("MIDDLE")
        end
    end
    self:AddFontReflow(box, function()
        box:FitTextInside()
    end)
    box:FitTextInside()

    local caption = placeholderText
    if caption == "" then caption = OneWoW.Locale:GetTable("OneWoW")["GUI_EDIT_BOX"] end
    self:NoteBuiltWidget("controls", caption, function(parent)
        return self:CreateEditBox(parent, {
            placeholderText = placeholderText,
            width = width or 200,
            height = height,
            chrome = options.chrome,
            fontSize = fontSize,
        })
    end)
    return box
end

function OneWoW_GUI:CreateScrollEditBox(parent, options)
    options = options or {}
    local name            = options.name
    local fontSize        = options.fontSize or 12
    local fontFlags       = options.fontFlags or ""
    local maxLetters      = options.maxLetters or 0
    local onTextChanged   = options.onTextChanged
    local onEscapePressed = options.onEscapePressed
    local ti              = options.textInsets or { 4, 4, 4, 4 }

    local scrollFrame = CreateFrame("ScrollFrame", name and (name .. "Scroll") or nil, parent, "UIPanelScrollFrameTemplate")
    local edge = options.edge or 8
    scrollFrame:SetPoint("TOPLEFT", edge, -edge)
    scrollFrame:SetPoint("BOTTOMRIGHT", -edge, edge)
    scrollFrame:EnableMouse(not options.readOnly)
    scrollFrame:EnableMouseWheel(true)

    self:ApplyScrollBarStyle(scrollFrame.ScrollBar, scrollFrame, -2)

    local editBox = CreateFrame("EditBox", name, scrollFrame)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetMaxLetters(maxLetters)
    editBox:SetHeight(1)
    -- Right inset clears the scrollbar gutter so glyphs do not sit under the thumb.
    local gutter = Constants.GUI.SCROLLBAR_CONTENT_GUTTER or 24
    local rightInset = math.max(ti[2], gutter - 8)
    editBox:SetTextInsets(ti[1], rightInset, ti[3], ti[4])

    local resolvedFont = options.font or self:GetFont()
    self:SetFontBaseSize(editBox, fontSize)
    if resolvedFont then
        self:SafeSetFont(editBox, resolvedFont, fontSize, fontFlags)
    else
        editBox:SetFontObject(ChatFontNormal)
    end

    if options.textColor then
        editBox:SetTextColor(unpack(options.textColor))
    else
        OneWoW_GUI:BindThemeColor(editBox, "text", "TEXT_PRIMARY")
    end

    scrollFrame:SetScrollChild(editBox)

    if options.readOnly then
        editBox:EnableMouse(false)
        editBox:EnableKeyboard(false)
        scrollFrame:SetClipsChildren(true)
        local function FitBody()
            local width = scrollFrame:GetWidth()
            if not OneWoW.Restriction.IsSecretValue(width) then
                editBox:SetWidth(math.max(1, width))
            end
        end
        scrollFrame:HookScript("OnSizeChanged", FitBody)
        scrollFrame:HookScript("OnShow", FitBody)
        FitBody()
        return scrollFrame, editBox
    end

    scrollFrame:HookScript("OnSizeChanged", function(_, w)
        editBox:SetWidth(math.max(1, w - gutter))
    end)

    scrollFrame:HookScript("OnMouseDown", function()
        if editBox:IsEnabled() then
            editBox:SetFocus()
        end
    end)

    -- Keep the caret in view while typing / moving the cursor (Blizzard helpers).
    editBox:SetScript("OnCursorChanged", function(myself, x, y, w, h)
        ScrollingEdit_OnCursorChanged(myself, x, y, w, h)
    end)
    editBox:HookScript("OnUpdate", function(myself, elapsed)
        ScrollingEdit_OnUpdate(myself, elapsed, scrollFrame)
    end)

    editBox:SetScript("OnEscapePressed", function(myself)
        myself:ClearFocus()
        if onEscapePressed then onEscapePressed(myself) end
    end)

    if onTextChanged then
        editBox:SetScript("OnTextChanged", function(myself, userInput)
            onTextChanged(myself, userInput)
        end)
    end

    return scrollFrame, editBox
end

local MONEY_BOX_MARK = 3
local MONEY_GROUP_GAP = 8
local MONEY_MARK = 14

local function MoneyDigits(box)
    local text = box:GetText() or ""
    if text == box.placeholderText then
        text = ""
    end
    return tonumber((text:gsub("%D", ""))) or 0
end

local function CoinIconPath(fmt)
    return (fmt:match("|T([^:|]+)"))
end

--- Gold, silver, and copper boxes. Icons or g/s/c, grouping, regional
--- separators, and digit color follow Display - Currency (moneyDisplay.*).
--- Focus shows raw digits so a separator is not part of the edit.
---@param parent Frame
---@param options table|nil { onEnterPressed?: fun(input: Frame), onReflow?: fun(input: Frame) }
---@return Frame input gold/silver/copper edit boxes, GetCopper(), SetCopper(copper)
function OneWoW_GUI:CreateMoneyInput(parent, options)
    options = options or {}
    local height = Constants.GUI.SEARCH_HEIGHT

    local host = CreateFrame("Frame", nil, parent)
    host:SetHeight(height)
    host._onReflow = options.onReflow

    local specs = {
        { key = "gold", letter = "g", minWidth = 72, maxLetters = 15, iconFmt = GOLD_AMOUNT_TEXTURE_STRING },
        { key = "silver", letter = "s", minWidth = 40, maxLetters = 6, iconFmt = SILVER_AMOUNT_TEXTURE },
        { key = "copper", letter = "c", minWidth = 40, maxLetters = 6, iconFmt = COPPER_AMOUNT_TEXTURE },
    }

    local function Submit()
        if options.onEnterPressed then
            options.onEnterPressed(host)
        end
    end

    local function Layout()
        local useLetters = OneWoW_GUI:GetSetting("moneyDisplay.useLetters")
        local x = 0
        for i, field in ipairs(host._fields) do
            local dR, dG, dB, lR, lG, lB = OneWoW.Format.CoinRGB(field.key)
            field.box._fixedTextColor = { dR, dG, dB }
            field.box:SetTextColor(dR, dG, dB)
            field.letter:SetTextColor(lR, lG, lB)
            field.icon:SetShown(not useLetters)
            field.letter:SetShown(useLetters)
            local iconSize = math.max(10, OneWoW.Format.CoinIconSize(13))
            field.icon:SetSize(iconSize, iconSize)

            local markW = MONEY_MARK
            if useLetters then
                markW = math.max(MONEY_MARK, field.letter:GetStringWidth())
            end
            local textW = field.box:GetStringWidth() or 0
            local boxW = math.max(field.minWidth, textW + 20)
            field.box:SetWidth(boxW)
            field.mark:SetWidth(markW)
            x = x + boxW + MONEY_BOX_MARK + markW
            if i < #host._fields then
                x = x + MONEY_GROUP_GAP
            end
        end
        host:SetWidth(math.max(1, x))
        if host._onReflow then
            host._onReflow(host)
        end
    end

    host._fields = {}
    local prevMark
    for _, spec in ipairs(specs) do
        local box = self:CreateEditBox(host, {
            width = spec.minWidth,
            showClear = false,
            maxLetters = spec.maxLetters,
            textColor = { 1, 1, 1 },
            onEnterPressed = Submit,
        })
        box:SetJustifyH("RIGHT")

        local mark = CreateFrame("Frame", nil, host)
        mark:SetSize(MONEY_MARK, height)
        local icon = mark:CreateTexture(nil, "ARTWORK")
        icon:SetSize(13, 13)
        icon:SetPoint("CENTER")
        icon:SetTexture(CoinIconPath(spec.iconFmt))
        local letter = self:CreateFS(mark, 12, "OVERLAY")
        letter:SetPoint("CENTER")
        letter:SetText(spec.letter)
        if prevMark then
            box:SetPoint("LEFT", prevMark, "RIGHT", MONEY_GROUP_GAP, 0)
        else
            box:SetPoint("LEFT", host, "LEFT", 0, 0)
        end
        mark:SetPoint("LEFT", box, "RIGHT", MONEY_BOX_MARK, 0)
        prevMark = mark

        local field = {
            key = spec.key,
            minWidth = spec.minWidth,
            box = box,
            mark = mark,
            icon = icon,
            letter = letter,
        }
        host._fields[#host._fields + 1] = field
        host[spec.key] = box

        box:HookScript("OnTextChanged", function(myself, userInput)
            if not userInput or not myself:HasFocus() then return end
            local text = myself:GetText() or ""
            local digits = text:gsub("%D", "")
            if digits ~= text then
                myself:SetText(digits)
                return
            end
            Layout()
        end)
        box:HookScript("OnEditFocusGained", function(myself)
            local digits = (myself:GetText() or ""):gsub("%D", "")
            if myself:GetText() ~= digits then
                myself:SetText(digits)
            end
            Layout()
        end)
        box:HookScript("OnEditFocusLost", function(myself)
            host:SetCopper(host:GetCopper(), myself)
        end)
    end

    local n = #host._fields
    for i, field in ipairs(host._fields) do
        local prev = host._fields[i == 1 and n or (i - 1)]
        local nxt = host._fields[i == n and 1 or (i + 1)]
        field.box:SetScript("OnTabPressed", function()
            local target = IsShiftKeyDown() and prev.box or nxt.box
            target:SetFocus()
        end)
    end

    function host:GetCopper()
        local gold = MoneyDigits(self.gold)
        local silver = MoneyDigits(self.silver)
        local copper = MoneyDigits(self.copper)
        return gold * 10000 + silver * 100 + copper
    end

    function host:SetCopper(copper, leaving)
        if self._settingCopper then return end
        self._settingCopper = true
        copper = math.floor(tonumber(copper) or 0)
        if copper < 0 then
            copper = 0
        end
        local amounts = {
            gold = math.floor(copper / 10000),
            silver = math.floor((copper % 10000) / 100),
            copper = copper % 100,
        }
        for _, field in ipairs(self._fields) do
            local amount = amounts[field.key]
            local editing = field.box:HasFocus() and field.box ~= leaving
            local text = editing and tostring(amount) or OneWoW.Format.FormatNumber(amount)
            if field.box:GetText() ~= text then
                field.box:SetText(text)
            end
        end
        Layout()
        self._settingCopper = false
    end

    local function Repaint()
        host:SetCopper(host:GetCopper())
    end
    self:RegisterSettingsCallback("OnMoneyDisplayChanged", host, Repaint)
    -- Font root relayout runs after the face and size are applied.
    self:RegisterFontRoot(host, Repaint)
    host:SetScript("OnShow", Repaint)

    host:SetCopper(0)
    return host
end
