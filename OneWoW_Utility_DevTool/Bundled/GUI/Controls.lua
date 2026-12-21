-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame
local IsMouseButtonDown = IsMouseButtonDown
local pairs, ipairs, type, tostring = pairs, ipairs, type, tostring
local unpack = unpack
local tinsert, tremove, wipe = tinsert, tremove, wipe

local Constants = OneWoW_GUI.Constants
local noop = OneWoW_GUI.noop

function OneWoW_GUI:CreateToggleRow(parent, options)
    options = options or {}
    local yOffset = options.yOffset or 0
    local label = options.label or ""
    local description = options.description
    local createContent = options.createContent
    local value = options.value
    local isEnabled = options.isEnabled
    local onValueChange = options.onValueChange
    local hubL = OneWoW.Locale:GetTable("OneWoW")
    local onLabel = options.onLabel or hubL["GUI_TOGGLE_ON"]
    local offLabel = options.offLabel or hubL["GUI_TOGGLE_OFF"]
    local buttonWidth = options.buttonWidth or Constants.GUI.TOGGLE_BUTTON_WIDTH
    local buttonHeight = options.buttonHeight or Constants.GUI.TOGGLE_BUTTON_HEIGHT
    local alignLeft = (options.align == "left")

    local BTN_GAP = 8
    local LABEL_DESC_GAP = 3
    local ROW_BOTTOM_PAD = 10

    local labelFs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(labelFs, 12)
    OneWoW_GUI:SafeSetFont(labelFs, OneWoW_GUI:GetFont(), 12)
    labelFs:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOffset)
    labelFs:SetJustifyH("LEFT")
    labelFs:SetText(label)
    if label == "" then
        labelFs:Hide()
    end

    self._suppressUITest = true
    local btn, refresh = self:CreateOnOffToggleButtons(parent, {
        onLabel = onLabel,
        offLabel = offLabel,
        width = buttonWidth,
        height = buttonHeight,
        isEnabled = isEnabled,
        value = value,
        onValueChange = onValueChange,
        clickTooltipFormat = options.clickTooltipFormat,
    })
    self._suppressUITest = false
    if label ~= "" then
        local capturedOn, capturedOff = onLabel, offLabel
        self:NoteBuiltWidget("controls", label, function(parent)
            return self:CreateOnOffToggleButtons(parent, {
                onLabel = capturedOn,
                offLabel = capturedOff,
                value = true,
                isEnabled = true,
                onValueChange = function() end,
            })
        end)
    end

    -- Card hosts often have width 0 when rows are built (scroll child not sized
    -- yet). Prefer options.contentWidth so wrap/measure is not a collapsed column
    -- that truncates with "..." and then explodes on the first OnSizeChanged.
    local fixedWrap = tonumber(options.contentWidth) or 0
    if fixedWrap < 50 then
        fixedWrap = 0
    end
    local btnW = btn:GetWidth() or buttonWidth
    local reserveRight = 12 + btnW + BTN_GAP
    local textColW = 0
    if fixedWrap > 0 then
        textColW = math.max(50, fixedWrap - 12 - (alignLeft and 0 or reserveRight))
    end

    if alignLeft then
        if label ~= "" then
            btn:ClearAllPoints()
            btn:SetPoint("LEFT", labelFs, "RIGHT", BTN_GAP, 0)
        else
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOffset)
        end
        if textColW > 0 and label ~= "" then
            labelFs:SetWidth(textColW)
        end
    else
        btn:ClearAllPoints()
        btn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -12, yOffset)
        if label ~= "" then
            labelFs:ClearAllPoints()
            labelFs:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOffset)
            if textColW > 0 then
                labelFs:SetWidth(textColW)
            else
                labelFs:SetPoint("RIGHT", btn, "LEFT", -BTN_GAP, 0)
            end
        end
    end

    -- Left column: title, then description/content anchored under the title so wrap
    -- changes on resize keep title→desc spacing (absolute Y from GetStringHeight does not).
    local labelHeight = (label ~= "" and labelFs:GetStringHeight()) or 0

    local descFs
    local contentArea
    local belowHeight = 0

    if description then
        descFs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        OneWoW_GUI:SetFontBaseSize(descFs, 10)
        OneWoW_GUI:SafeSetFont(descFs, OneWoW_GUI:GetFont(), 10)
        descFs:SetJustifyH("LEFT")
        descFs:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(descFs, "text", "TEXT_MUTED")

        if label ~= "" then
            descFs:SetPoint("TOPLEFT", labelFs, "BOTTOMLEFT", 0, -LABEL_DESC_GAP)
            if textColW > 0 then
                descFs:SetWidth(textColW)
            else
                descFs:SetPoint("TOPRIGHT", labelFs, "BOTTOMRIGHT", 0, -LABEL_DESC_GAP)
            end
        else
            descFs:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOffset)
            if textColW > 0 then
                descFs:SetWidth(textColW)
            elseif alignLeft then
                descFs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -12, yOffset)
            else
                descFs:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -reserveRight, yOffset)
            end
        end
        descFs:SetText(description)
        belowHeight = (label ~= "" and LABEL_DESC_GAP or 0) + (descFs:GetStringHeight() or 14) + 6
    elseif createContent then
        contentArea = CreateFrame("Frame", nil, parent)
        if label ~= "" then
            contentArea:SetPoint("TOPLEFT", labelFs, "BOTTOMLEFT", 0, -LABEL_DESC_GAP)
            if textColW > 0 then
                contentArea:SetWidth(textColW)
            else
                contentArea:SetPoint("TOPRIGHT", labelFs, "BOTTOMRIGHT", 0, -LABEL_DESC_GAP)
            end
        else
            contentArea:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, yOffset)
            if textColW > 0 then
                contentArea:SetWidth(textColW)
            elseif alignLeft then
                contentArea:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -12, yOffset)
            else
                contentArea:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -reserveRight, yOffset)
            end
        end
        local _, contentHeight = createContent(contentArea)
        contentHeight = contentHeight or 0
        contentArea:SetHeight(contentHeight)
        if label ~= "" then
            belowHeight = LABEL_DESC_GAP + contentHeight + 6
        else
            belowHeight = contentHeight + 6
        end
    end

    local leftBottom = yOffset - labelHeight - belowHeight
    local buttonBottom = yOffset - buttonHeight
    local stackBottom = math.min(leftBottom, buttonBottom)
    local newYOffset = stackBottom - ROW_BOTTOM_PAD

    local function rowRefresh(enabled, val)
        refresh(enabled, val)
        if enabled then
            OneWoW_GUI:BindThemeColor(labelFs, "text", "TEXT_PRIMARY")
            if descFs then
                OneWoW_GUI:BindThemeColor(descFs, "text", "TEXT_MUTED")
            end
        else
            OneWoW_GUI:BindThemeColor(labelFs, "text", "TEXT_MUTED")
            if descFs then
                OneWoW_GUI:BindThemeColor(descFs, "text", "TEXT_MUTED")
            end
        end
    end

    rowRefresh(isEnabled, value)

    return newYOffset, rowRefresh, { label = labelFs, contentArea = contentArea, button = btn }
end

function OneWoW_GUI:CreateCheckbox(parent, options)
    options = options or {}
    local name = options.name
    local label = options.label or ""
    local checked = options.checked
    local onClick = options.onClick
    local labelSide = options.labelSide or "right"
    local labelMaxWidth = options.labelMaxWidth
    local wrap = options.wrap
    local labelGap = OneWoW_GUI:GetSpacing("XS")

    local cb = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    cb:SetSize(Constants.GUI.CHECKBOX_SIZE, Constants.GUI.CHECKBOX_SIZE)
    cb:SetChecked(checked and true or false)

    cb.label = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(cb.label, 12)
    OneWoW_GUI:SafeSetFont(cb.label, OneWoW_GUI:GetFont(), 12)
    if labelSide == "left" then
        cb.label:SetPoint("RIGHT", cb, "LEFT", -labelGap, 0)
        cb.label:SetJustifyH("RIGHT")
    else
        cb.label:SetPoint("LEFT", cb, "RIGHT", labelGap, 0)
        cb.label:SetJustifyH("LEFT")
    end
    cb.label:SetText(label)
    OneWoW_GUI:BindThemeColor(cb.label, "text", "TEXT_PRIMARY")
    if labelMaxWidth and labelMaxWidth > 0 then
        cb.label:SetWidth(labelMaxWidth)
        cb.label:SetWordWrap(wrap and true or false)
        cb.label:SetNonSpaceWrap(false)
    elseif wrap then
        cb.label:SetWordWrap(true)
    else
        cb.label:SetWordWrap(false)
    end

    if options.status then
        cb.label:ClearAllPoints()
        if labelSide == "left" then
            cb.label:SetPoint("TOPRIGHT", cb, "TOPLEFT", -labelGap, 1)
            cb.label:SetJustifyH("RIGHT")
        else
            cb.label:SetPoint("TOPLEFT", cb, "TOPRIGHT", labelGap, 1)
            cb.label:SetJustifyH("LEFT")
        end
        cb.status = OneWoW_GUI:CreateFS(cb, 10)
        cb.status:SetPoint("TOPLEFT", cb.label, "BOTTOMLEFT", 0, -1)
        cb.status:SetPoint("TOPRIGHT", cb.label, "BOTTOMRIGHT", 0, -1)
        cb.status:SetJustifyH(labelSide == "left" and "RIGHT" or "LEFT")
        cb.status:SetWordWrap(false)
        cb.status:SetText(options.status)
        OneWoW_GUI:BindThemeColor(cb.status, "text", options.statusColor or "TEXT_SECONDARY")
        function cb:SetStatus(text, colorKey)
            self.status:SetText(text or "")
            if colorKey then
                OneWoW_GUI:BindThemeColor(self.status, "text", colorKey)
            end
        end
    end

    cb._labelSide = labelSide
    cb._labelGap = labelGap

    function cb:GetLabelStringWidth()
        if not self.label then return 0 end
        local w = self.label:GetStringWidth() or 0
        if labelMaxWidth and labelMaxWidth > 0 and w > labelMaxWidth then
            w = labelMaxWidth
        end
        return w
    end

    function cb:GetMeasuredWidth()
        local boxW = self:GetWidth() or Constants.GUI.CHECKBOX_SIZE
        local textW = self:GetLabelStringWidth()
        if textW <= 0 then return boxW end
        return boxW + self._labelGap + textW
    end

    function cb:GetMeasuredHeight()
        local boxH = self:GetHeight() or Constants.GUI.CHECKBOX_SIZE
        local textH = self.label and (self.label:GetStringHeight() or 0) or 0
        if self.status then
            textH = textH + 1 + (self.status:GetStringHeight() or 0)
        end
        if textH > boxH then return textH end
        return boxH
    end

    function cb:SetLabelWidth(width)
        if not self.label or not width or width < 20 then return end
        self.label:SetWidth(width)
        self.label:SetText(self.label:GetText() or "")
        if self.status then
            self.status:SetWidth(width)
            self.status:SetText(self.status:GetText() or "")
        end
        local textW = self:GetLabelStringWidth()
        local extraH = 0
        if self.status then
            extraH = 1 + (self.status:GetStringHeight() or 0)
        end
        self:SetHitRectInsets(0, -(self._labelGap + textW), 0, -extraH)
    end

    if type(onClick) == "function" then
        cb:SetScript("OnClick", onClick)
    end

    OneWoW_GUI:PaintRoundSwitch(cb)

    cb.tooltipTitle = options.tooltipTitle
    cb.tooltipText = options.tooltipText
    if cb.tooltipTitle or cb.tooltipText then
        cb:SetScript("OnEnter", function(myself)
            local title = myself.tooltipTitle
            local tip = myself.tooltipText
            if not title and not tip then return end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            if title then
                GameTooltip:SetText(title, 1, 1, 1)
            end
            if tip then
                GameTooltip:AddLine(tip, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end
    self:NoteBuiltWidget("controls", label, function(parent)
        return self:CreateCheckbox(parent, {
            label = label,
            checked = false,
            onClick = function() end,
        })
    end)
    return cb
end

function OneWoW_GUI:CreateDropdown(parent, options)
    options = options or {}
    local width = options.width or 200
    local height = options.height or 26
    local defaultText = options.text or ""

    local dropdown = CreateFrame("Button", nil, parent)
    dropdown:SetSize(width, height)
    dropdown.round = OneWoW_GUI:PaintStandardBox(dropdown, "BTN_NORMAL", 1, "BACKGROUND", -5)

    local text = dropdown:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SetFontBaseSize(text, 10)
    OneWoW_GUI:SafeSetFont(text, OneWoW_GUI:GetFont(), 10)
    text:SetPoint("TOPLEFT", dropdown, "TOPLEFT", 8, -2)
    text:SetPoint("BOTTOMRIGHT", dropdown, "BOTTOMRIGHT", -24, 2)
    text:SetJustifyH("LEFT")
    text:SetJustifyV("MIDDLE")
    text:SetWordWrap(false)
    text:SetText(defaultText)
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")

    -- Same picture as Back and Forward. The file points down.
    local arrow = dropdown:CreateTexture(nil, "OVERLAY")
    arrow:SetSize(10, 10)
    arrow:SetPoint("CENTER", dropdown, "RIGHT", -12, 0)
    arrow:SetTexture(Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-arrow.png")
    OneWoW_GUI:BindThemeColor(arrow, "vertex", "ACCENT_PRIMARY")
    dropdown._arrow = arrow

    dropdown:SetScript("OnEnter", function(myself)
        myself.round:SetFillKey("BTN_HOVER")
        OneWoW_GUI:BindThemeColor(arrow, "vertex", "TEXT_ACCENT")
    end)
    dropdown:SetScript("OnLeave", function(myself)
        myself.round:SetFillKey("BTN_NORMAL")
        OneWoW_GUI:BindThemeColor(arrow, "vertex", "ACCENT_PRIMARY")
    end)

    dropdown._text = text
    dropdown._activeValue = nil
    dropdown._baseHeight = height
    function dropdown:FitToFont()
        local _, size = text:GetFont()
        size = size or 10
        local h = math.ceil(size + 12)
        if h < 22 then h = 22 end
        if math.abs((self:GetHeight() or 0) - h) > 0.5 then
            self:SetHeight(h)
        end
        local arrowSize = math.max(8, math.floor(size * 0.7))
        arrow:SetSize(arrowSize, arrowSize)
    end
    self:AddFontReflow(dropdown, function()
        dropdown:FitToFont()
    end)

    self:NoteBuiltWidget("controls", defaultText, function(parent)
        return self:CreateDropdown(parent, {
            text = defaultText,
            width = width,
            height = height,
        })
    end)
    return dropdown, text
end

-- One shared popup for every AttachFilterMenu (only one may be open). Built on
-- first open; rows are pooled per kind and re-bound each open.
local FM = nil

local function StripCodes(s)
    return tostring(s):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower()
end

local function ReleaseFilterRows()
    for kind, list in pairs(FM.active) do
        local pool = FM.pool[kind]
        for i = #list, 1, -1 do
            local region = list[i]
            region:Hide()
            region:ClearAllPoints()
            tinsert(pool, region)
            list[i] = nil
        end
    end
    wipe(FM.elements)
end

local function Acquire(kind, build)
    local region = tremove(FM.pool[kind]) or build()
    tinsert(FM.active[kind], region)
    return region
end

local function BuildHeader()
    return FM.scrollChild:CreateFontString(nil, "OVERLAY", "GameFontNormal")
end

local function BuildDivider()
    local divider = FM.scrollChild:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1)
    return divider
end

local function BuildCheckRow()
    local row = CreateFrame("Button", nil, FM.scrollChild)
    row.hover = OneWoW_GUI:PaintStandardBox(row, "BG_HOVER", 1, "BACKGROUND", -3)
    row.hover:SetShown(false)
    local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
    cb:SetSize(18, 18)
    cb:SetPoint("LEFT", row, "LEFT", 4, 0)
    row:SetHeight(26)
    row.checkbox = cb
    local label = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    row._label = label
    return row
end

local function BuildItemButton()
    local btn = CreateFrame("Button", nil, FM.scrollChild)
    btn.hover = OneWoW_GUI:PaintStandardBox(btn, "BG_HOVER", 1, "BACKGROUND", -3)
    btn.hover:SetShown(false)
    btn._icon = btn:CreateTexture(nil, "ARTWORK")
    btn._icon:SetPoint("LEFT", btn, "LEFT", 8, 0)
    btn._swatch = btn:CreateTexture(nil, "ARTWORK")
    btn._swatch:SetPoint("LEFT", btn, "LEFT", 8, 0)
    btn._swatch:Hide()
    btn._right = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btn._right:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
    btn._right:SetJustifyH("RIGHT")
    btn._label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btn._label:SetJustifyH("LEFT")
    btn._label:SetWordWrap(false)
    return btn
end

local function RenderFilterList(filter)
    local scrollChild = FM.scrollChild
    local yPos = -2
    local isFiltering = filter ~= ""
    for _, elem in ipairs(FM.elements) do
        if isFiltering and (elem.type == "header" or elem.type == "divider") then
            elem.frame:Hide()
        elseif elem.type == "item" or elem.type == "checkbox" then
            if not isFiltering or (elem.filterKey and string.find(elem.filterKey, filter, 1, true)) then
                -- Scroll frame must list every row; do not cap with maxVisible (that hid options 11+).
                elem.frame:ClearAllPoints()
                elem.frame:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 2, yPos)
                elem.frame:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", -2, yPos)
                elem.frame:Show()
                yPos = yPos - elem.height
            else
                elem.frame:Hide()
            end
        elseif elem.type == "header" then
            elem.frame:ClearAllPoints()
            elem.frame:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 8, yPos - 4)
            elem.frame:Show()
            yPos = yPos - elem.height
        elseif elem.type == "divider" then
            elem.frame:ClearAllPoints()
            elem.frame:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 8, yPos - 4)
            elem.frame:SetPoint("TOPRIGHT", scrollChild, "TOPRIGHT", -8, yPos - 4)
            elem.frame:Show()
            yPos = yPos - elem.height
        end
    end
    local actualHeight = math.max(1, math.abs(yPos))
    scrollChild:SetHeight(actualHeight)
    return actualHeight
end

local function EnsureFilterMenu()
    if FM then return FM end
    FM = {
        elements = {},
        pool = { header = {}, divider = {}, checkbox = {}, item = {} },
        active = { header = {}, divider = {}, checkbox = {}, item = {} },
    }

    -- The overlay sits BELOW the host so it only blocks game-world clicks; in-host
    -- dismiss is handled by the menu's OnUpdate.
    local overlay = CreateFrame("Button", nil, UIParent)
    overlay:SetAllPoints(UIParent)
    overlay:SetToplevel(true)
    overlay:EnableMouse(true)
    overlay:RegisterForClicks("AnyDown", "AnyUp")
    overlay:Hide()
    FM.overlay = overlay

    local menu = CreateFrame("Frame", nil, UIParent)
    menu:SetToplevel(true)
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:Hide()
    OneWoW_GUI:ApplyRoundChrome(menu, nil, "menu")
    FM.menu = menu

    overlay:SetScript("OnClick", function()
        menu:Hide()
    end)

    -- Dismiss on any mouse-down outside the menu's bounds. Input (OnClick on controls)
    -- is processed before OnUpdate, so the clicked control fires first, then the menu
    -- closes in the same frame — single click, no consumed events.
    menu:SetScript("OnUpdate", function(innerself)
        local isDown = IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")
        if isDown and not FM.wasDown then
            if not innerself:IsMouseOver() then
                innerself:Hide()
            end
        end
        FM.wasDown = isDown
    end)

    menu:SetScript("OnHide", function()
        overlay:Hide()
        local owner = FM.owner
        if owner and owner._menu == menu then
            owner._menu = nil
        end
        FM.owner = nil
        GameTooltip:Hide()
    end)

    local searchBox = CreateFrame("EditBox", nil, menu)
    searchBox:SetPoint("TOPLEFT", menu, "TOPLEFT", 2, -2)
    OneWoW_GUI:SetFontBaseSize(searchBox, 12)
    OneWoW_GUI:SafeSetFont(searchBox, OneWoW_GUI:GetFont(), 12)
    searchBox:SetTextInsets(8, 8, 0, 0)
    searchBox:SetAutoFocus(false)
    searchBox:SetMaxLetters(50)
    OneWoW_GUI:ApplyRoundChrome(searchBox, nil, "panel")
    searchBox._roundChrome.surface:SetFillKey("BG_TERTIARY")
    searchBox:SetScript("OnTextChanged", function(s)
        RenderFilterList(s:GetText():lower())
    end)
    searchBox:SetScript("OnEscapePressed", function(s)
        if s:GetText() ~= "" then
            s:SetText("")
            RenderFilterList("")
        else
            menu:Hide()
        end
    end)
    OneWoW_GUI:AttachClearButton(searchBox)
    FM.searchBox = searchBox

    local separator = menu:CreateTexture(nil, "ARTWORK")
    separator:SetPoint("TOPLEFT", menu, "TOPLEFT", 2, -32)
    FM.separator = separator

    local scrollContainer = CreateFrame("Frame", nil, menu)
    FM.scrollContainer = scrollContainer

    local scrollFrame = CreateFrame("ScrollFrame", nil, scrollContainer, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", scrollContainer, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", scrollContainer, "BOTTOMRIGHT", 0, 0)
    scrollFrame:EnableMouseWheel(true)
    OneWoW_GUI:StyleScrollBar(scrollFrame, { container = scrollContainer, offset = -2 })
    FM.scrollFrame = scrollFrame

    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetHeight(1)
    scrollFrame:SetScrollChild(scrollChild)
    scrollFrame:HookScript("OnSizeChanged", function(_, w)
        scrollChild:SetWidth(w)
    end)
    FM.scrollChild = scrollChild

    return FM
end

--- Dismiss the open AttachFilterMenu popup (menu + overlay). Menus auto-dismiss via OnUpdate when the user
--- clicks outside their bounds; call this for programmatic teardown (e.g. before reparenting).
function OneWoW_GUI:CloseAttachFilterMenu()
    if FM then
        FM.menu:Hide()
    end
end

local function AddHeader(item)
    local header = Acquire("header", BuildHeader)
    OneWoW_GUI:SafeSetFont(header, OneWoW_GUI:GetFont(), 12)
    header:SetText(item.text)
    OneWoW_GUI:BindThemeColor(header, "text", "ACCENT_PRIMARY")
    tinsert(FM.elements, { frame = header, type = "header", height = 24 })
end

local function AddDivider()
    local divider = Acquire("divider", BuildDivider)
    OneWoW_GUI:BindThemeColor(divider, "texture", "BORDER_SUBTLE")
    tinsert(FM.elements, { frame = divider, type = "divider", height = 10 })
end

local function AddCheckbox(item)
    local row = Acquire("checkbox", BuildCheckRow)
    local cb, label = row.checkbox, row._label
    row.hover:SetShown(false)
    cb:SetChecked(item.checked or false)
    OneWoW_GUI:SafeSetFont(label, OneWoW_GUI:GetFont(), 12)
    label:SetText(item.text)
    OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")

    row:SetScript("OnEnter", function(r)
        r.hover:SetShown(true)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_ACCENT")
    end)
    row:SetScript("OnLeave", function(r)
        r.hover:SetShown(false)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
    end)

    local onToggle = item.onToggle
    cb:SetScript("OnClick", function(c)
        if onToggle then onToggle(c:GetChecked()) end
    end)
    row:SetScript("OnClick", function()
        cb:SetChecked(not cb:GetChecked())
        if onToggle then onToggle(cb:GetChecked()) end
    end)

    if item.onBind then
        item.onBind(cb)
    end
    -- Strip UI escape codes so class-colored names still filter by plain text.
    local filterKey = StripCodes(item.filterKey or item.text or "")
    tinsert(FM.elements, { frame = row, type = "checkbox", height = 26, filterKey = filterKey })
end

local function AddItem(item, activeValue, dropdown, onSelect)
    local menu = FM.menu
    -- Items may opt into rendering their label in a custom font (e.g. font pickers
    -- draw each row in its own typeface as a live preview).
    local rowHeight = item.fontPath and 28 or 26
    local btn = Acquire("item", BuildItemButton)
    btn:SetHeight(rowHeight)
    local iconTex, rightFS, txt = btn._icon, btn._right, btn._label
    local isActive = activeValue == item.value

    if isActive then
        btn.hover:SetFillKey("ACCENT_PRIMARY")
        btn.hover:SetShown(true)
    else
        btn.hover:SetFillKey("BG_HOVER")
        btn.hover:SetShown(false)
    end

    local leftPad = 8
    local swatch = btn._swatch
    if item.swatchTheme or item.swatchRGB then
        iconTex:Hide()
        local sr, sg, sb
        if item.swatchRGB then
            sr, sg, sb = item.swatchRGB[1], item.swatchRGB[2], item.swatchRGB[3]
        else
            sr, sg, sb = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY", item.swatchTheme)
        end
        local swatchSize = item.swatchSize or 14
        swatch:SetSize(swatchSize, swatchSize)
        swatch:SetColorTexture(sr, sg, sb)
        swatch:Show()
        leftPad = 8 + swatchSize + 6
    elseif item.iconAtlas or item.icon then
        swatch:Hide()
        local iconSize = item.iconSize or 14
        iconTex:SetSize(iconSize, iconSize)
        if item.iconAtlas then
            iconTex:SetAtlas(item.iconAtlas)
        else
            iconTex:SetTexture(item.icon)
        end
        iconTex:Show()
        leftPad = 8 + iconSize + 6
    else
        iconTex:Hide()
        swatch:Hide()
    end

    local disabled = item.disabled and true or false
    local labelKey = disabled and "TEXT_MUTED" or "TEXT_PRIMARY"
    local rightKey = item.rightColor or "TEXT_SECONDARY"
    local hasRight = item.rightText and item.rightText ~= ""
    if hasRight then
        OneWoW_GUI:SafeSetFont(rightFS, OneWoW_GUI:GetFont(), item.fontSize or 12)
        rightFS:SetText(item.rightText)
        OneWoW_GUI:BindThemeColor(rightFS, "text", rightKey)
        rightFS:Show()
    else
        rightFS:SetText("")
        rightFS:Hide()
    end

    OneWoW_GUI:SafeSetFont(txt, item.fontPath or OneWoW_GUI:GetFont(), item.fontSize or 12)
    txt:ClearAllPoints()
    txt:SetPoint("LEFT", btn, "LEFT", leftPad, 0)
    if hasRight then
        txt:SetPoint("RIGHT", rightFS, "LEFT", -8, 0)
    else
        txt:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
    end
    local label = item.text or item.value or ""
    txt:SetText(label)
    OneWoW_GUI:BindThemeColor(txt, "text", labelKey)

    btn:SetScript("OnEnter", function(b)
        if not isActive and not disabled then
            btn.hover:SetShown(true)
            OneWoW_GUI:BindThemeColor(txt, "text", "TEXT_ACCENT")
            if hasRight then
                OneWoW_GUI:BindThemeColor(rightFS, "text", "TEXT_ACCENT")
            end
        elseif not isActive and disabled then
            btn.hover:SetShown(true)
        end
        local tip = item.tooltip
        if tip then
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            if type(tip) == "table" then
                GameTooltip:SetText(tip.title or label, 1, 1, 1)
                if tip.desc and tip.desc ~= "" then
                    GameTooltip:AddLine(tip.desc, 0.85, 0.85, 0.85, true)
                end
            else
                GameTooltip:SetText(label, 1, 1, 1)
                if tip ~= "" then
                    GameTooltip:AddLine(tip, 0.85, 0.85, 0.85, true)
                end
            end
            GameTooltip:Show()
        end
        if item.onEnter then item.onEnter(b) end
    end)
    btn:SetScript("OnLeave", function(b)
        if not isActive and not disabled then
            btn.hover:SetShown(false)
            OneWoW_GUI:BindThemeColor(txt, "text", labelKey)
            if hasRight then
                OneWoW_GUI:BindThemeColor(rightFS, "text", rightKey)
            end
        elseif not isActive and disabled then
            btn.hover:SetShown(false)
        end
        if item.tooltip then
            GameTooltip:Hide()
        end
        if item.onLeave then item.onLeave(b) end
    end)
    btn:SetScript("OnClick", function()
        if disabled then
            return
        end
        menu:Hide()
        dropdown._activeValue = item.value
        if onSelect then
            onSelect(item.value, item.text or item.value)
        end
    end)

    btn.filterKey = tostring(item.filterKey or label):lower()
    btn:Hide()
    tinsert(FM.elements, {
        frame = btn,
        type = "item",
        height = rowHeight + 2,
        filterKey = btn.filterKey,
        active = isActive or nil,
    })
end

local function ScrollFilterToActive(viewH)
    local fromTop = 2
    for _, elem in ipairs(FM.elements) do
        if elem.frame:IsShown() then
            if elem.active then
                local contentH = FM.scrollChild:GetHeight() or 0
                local maxScroll = math.max(0, contentH - viewH)
                local scrollTo = fromTop - (viewH - (elem.height or 0)) / 2
                if scrollTo < 0 then scrollTo = 0 end
                if scrollTo > maxScroll then scrollTo = maxScroll end
                FM.scrollFrame:SetVerticalScroll(scrollTo)
                return
            end
            fromTop = fromTop + (elem.height or 0)
        end
    end
end

function OneWoW_GUI:AttachFilterMenu(dropdown, options)
    options = options or {}
    local searchable = options.searchable ~= false
    local buildItems = options.buildItems
    local onSelect = options.onSelect
    local menuHeight = options.menuHeight or 314
    local menuWidth = options.menuWidth
    local getActiveValue = options.getActiveValue

    dropdown:SetScript("OnClick", function(myself)
        if myself._menu and myself._menu:IsShown() then
            myself._menu:Hide()
            return
        end

        EnsureFilterMenu()
        local menu, overlay, searchBox = FM.menu, FM.overlay, FM.searchBox
        -- Only one AttachFilterMenu may be open; hiding releases the previous owner.
        menu:Hide()
        ReleaseFilterRows()

        local items = buildItems and buildItems() or {}

        -- Walk up to the top-level frame under UIParent (e.g. DevTool window).
        -- Host OnHide hook handles ESC key close (menu is a UIParent child, won't hide with host).
        local host = myself
        while host:GetParent() and host:GetParent() ~= UIParent do
            host = host:GetParent()
        end
        if not host._oneWoWFilterMenuOnHide then
            host._oneWoWFilterMenuOnHide = true
            host:HookScript("OnHide", function()
                OneWoW_GUI:CloseAttachFilterMenu()
            end)
        end
        local hostStrata = host:GetFrameStrata()
        local hostLevel = host:GetFrameLevel() or 0

        -- Use a higher stratum for the menu so it stays visible above toplevel host windows.
        local menuStrata = hostStrata
        if hostStrata == "BACKGROUND" or hostStrata == "LOW" or hostStrata == "MEDIUM" or hostStrata == "HIGH" then
            menuStrata = "DIALOG"
        end
        local menuLevel = (menuStrata ~= hostStrata) and 100 or math.max(100, hostLevel + 40)

        overlay:SetFrameStrata(hostStrata)
        overlay:SetFrameLevel(math.max(0, hostLevel - 2))

        FM.owner = myself
        myself._menu = menu
        menu:SetFrameStrata(menuStrata)
        menu:SetFrameLevel(menuLevel)
        -- Prefer an explicit width. Otherwise grow to the longest item label so
        -- short triggers (and the Expansion dropdown) still show full names.
        local width = menuWidth
        if not width then
            width = (myself:GetWidth() or 0) + 20
            if not FM._measureFS then
                FM._measureFS = menu:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                OneWoW_GUI:SetFontBaseSize(FM._measureFS, 12)
                OneWoW_GUI:SafeSetFont(FM._measureFS, OneWoW_GUI:GetFont(), 12)
                FM._measureFS:Hide()
            end
            local measure = FM._measureFS
            for _, item in ipairs(items) do
                local label = item.text or item.value
                if label and label ~= "" then
                    measure:SetText(label)
                    local extra = 28
                    if item.type == "checkbox" then
                        extra = 44
                    elseif item.icon or item.iconAtlas or item.swatchTheme or item.swatchRGB then
                        extra = 48
                    end
                    if item.rightText and item.rightText ~= "" then
                        extra = extra + 36
                    end
                    local needed = (measure:GetUnboundedStringWidth() or measure:GetStringWidth() or 0) + extra
                    if needed > width then
                        width = needed
                    end
                end
            end
        end
        if width < 120 then width = 120 end
        menu:SetSize(width, menuHeight)

        local screenH = UIParent:GetHeight()
        local spaceBelow = myself:GetBottom() or 0
        local spaceAbove = screenH - (myself:GetTop() or screenH)
        local openUpward = spaceBelow < menuHeight and spaceAbove > spaceBelow

        menu:ClearAllPoints()
        if openUpward then
            menu:SetPoint("BOTTOMLEFT", myself, "TOPLEFT", 0, 2)
        else
            menu:SetPoint("TOPLEFT", myself, "BOTTOMLEFT", 0, -2)
        end

        FM.wasDown = IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")

        local contentTopY = -2
        searchBox:SetText("")
        OneWoW_GUI:SafeSetFont(searchBox, OneWoW_GUI:GetFont(), 12)
        if searchable then
            searchBox:SetSize(width - 15, 28)
            OneWoW_GUI:BindThemeColor(searchBox, "text", "TEXT_PRIMARY")
            searchBox:Show()
            FM.separator:SetSize(width - 4, 1)
            OneWoW_GUI:BindThemeColor(FM.separator, "texture", "BORDER_DEFAULT")
            FM.separator:Show()
            contentTopY = -36
        else
            searchBox:Hide()
            FM.separator:Hide()
        end

        local scrollContainer = FM.scrollContainer
        scrollContainer:ClearAllPoints()
        scrollContainer:SetPoint("TOPLEFT", menu, "TOPLEFT", 2, contentTopY)
        scrollContainer:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -2, 2)
        FM.scrollFrame:SetVerticalScroll(0)

        local activeValue = getActiveValue and getActiveValue() or dropdown._activeValue
        for _, item in ipairs(items) do
            local itemType = item.type or "item"
            if itemType == "header" then
                AddHeader(item)
            elseif itemType == "divider" then
                AddDivider()
            elseif itemType == "checkbox" then
                AddCheckbox(item)
            else
                AddItem(item, activeValue, dropdown, onSelect)
            end
        end

        local contentHeight = RenderFilterList("")
        local dynamicHeight = contentHeight + math.abs(contentTopY) + 2
        local finalHeight = math.min(dynamicHeight, menuHeight)
        finalHeight = math.max(finalHeight, 40)
        menu:SetHeight(finalHeight)
        local viewH = finalHeight - math.abs(contentTopY) - 2

        overlay:Show()
        menu:Show()
        menu:Raise()
        ScrollFilterToActive(viewH)
        C_Timer.After(0, function()
            if menu:IsShown() and FM.owner == myself then
                ScrollFilterToActive(viewH)
            end
        end)
        if searchable then
            searchBox:SetFocus()
        end
    end)
end

--- OptionsSliderTemplate Low/High labels reset when frames are reused (e.g. after ClearFrame orphans globals).
--- Keeps custom endpoint text by applying on configure and on each Show (single HookScript per slider).
function OneWoW_GUI:ConfigureOptionsSliderEnds(slider, lowText, highText)
    if not slider then return end
    slider.__OneWoWSliderEndLow = lowText
    slider.__OneWoWSliderEndHigh = highText

    local function apply()
        local low = slider.__OneWoWSliderEndLow
        local high = slider.__OneWoWSliderEndHigh
        if slider.Low then
            slider.Low:SetText(low)
        else
            local name = slider:GetName()
            if name then
                local lo = _G[name .. "Low"]
                if lo then lo:SetText(low) end
            end
        end
        if slider.High then
            slider.High:SetText(high)
        else
            local name = slider:GetName()
            if name then
                local hi = _G[name .. "High"]
                if hi then hi:SetText(high) end
            end
        end
    end

    apply()

    if not slider.__OneWoWSliderEndsHooked then
        slider.__OneWoWSliderEndsHooked = true
        slider:HookScript("OnShow", apply)
    end
end

function OneWoW_GUI:CreateSlider(parent, options)
    options = options or {}
    local minVal = options.minVal or 0
    local maxVal = options.maxVal or 100
    local step = options.step or 1
    local currentVal = options.currentVal or minVal
    local onChange = options.onChange or noop
    local width = options.width or 200
    local fmt = options.fmt or "%.1f"
    local getLabel = options.getLabel
    local getValue = options.getValue
    local function formatVal(pos)
        if getLabel then return getLabel(pos) end
        return string.format(fmt, pos)
    end
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, 36)

    local slider = CreateFrame("Slider", nil, container)
    slider:SetOrientation("HORIZONTAL")
    slider:SetPoint("TOPLEFT",  container, "TOPLEFT",  0,   0)
    slider:SetPoint("TOPRIGHT", container, "TOPRIGHT", -40, 0)
    slider:SetHeight(18)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetValue(currentVal)
    slider:SetObeyStepOnDrag(true)

    local valLabel = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SafeSetFont(valLabel, OneWoW_GUI:GetFont(), 12)
    valLabel:SetPoint("LEFT", slider, "RIGHT", 6, 0)
    valLabel:SetText(formatVal(currentVal))
    OneWoW_GUI:BindThemeColor(valLabel, "text", "TEXT_PRIMARY")

    slider:SetScript("OnValueChanged", function(_, val)
        local rounded = math.floor(val / step + 0.5) * step
        rounded = math.max(minVal, math.min(maxVal, rounded))
        valLabel:SetText(formatVal(rounded))
        if getValue then
            onChange(getValue(rounded), rounded)
        else
            onChange(rounded)
        end
    end)
    OneWoW_GUI:SkinRoundSlider(slider)
    self:ConfigureOptionsSliderEnds(slider, formatVal(minVal), formatVal(maxVal))

    container.slider = slider
    container.valLabel = valLabel
    self:NoteBuiltWidget("controls", "Slider", function(parent)
        return self:CreateSlider(parent, {
            minVal = minVal,
            maxVal = maxVal,
            step = step,
            currentVal = currentVal,
            width = width,
            onChange = function() end,
        })
    end)
    return container
end

function OneWoW_GUI:GetProgressColor(current, max)
    local colors = Constants.PROGRESS_COLORS
    if max == 0 then return unpack(colors.NONE) end
    local pct = current / max
    if pct >= 1.0 then return unpack(colors.FULL)
    elseif pct >= 0.5 then return unpack(colors.MID)
    else return unpack(colors.LOW) end
end

--- Gold normal + yellow highlight tint for Blizzard collapse/expand reorder arrows.
function OneWoW_GUI:TintScrollReorderButtons(upBtn, downBtn)
    local gold = Constants.WOW_QUEST_GOLD
    local hi = Constants.REORDER_BTN_HIGHLIGHT
    local function tint(btn)
        if not btn then return end
        local normal = btn:GetNormalTexture()
        if normal then normal:SetVertexColor(unpack(gold)) end
        local highlight = btn:GetHighlightTexture()
        if highlight then highlight:SetVertexColor(unpack(hi)) end
    end
    tint(upBtn)
    tint(downBtn)
end

function OneWoW_GUI:CreateColorSwatch(parent, options)
    options = options or {}
    local size = options.size or 24
    local getColor = options.getColor
    local onColorChanged = options.onColorChanged
    local hasOpacity = options.hasOpacity or false
    local getOpacity = options.getOpacity
    local onOpacityChanged = options.onOpacityChanged

    local swatch = CreateFrame("Button", nil, parent, "BackdropTemplate")
    swatch:SetSize(size, size)
    OneWoW_GUI:ApplyRoundChrome(swatch, nil, "panel")
    OneWoW_GUI:BindThemeColor(swatch, "border", "BORDER_DEFAULT")

    local function refresh()
        if getColor then
            local r, g, b = getColor()
            swatch:SetBackdropColor(r, g, b, 1)
        end
    end
    refresh()

    swatch:SetScript("OnClick", options.onClick or function()
        local r, g, b = 1, 1, 1
        if getColor then
            r, g, b = getColor()
        end
        local opacity = hasOpacity and (getOpacity and getOpacity() or 1) or nil
        local red, green, blue, alpha = r, g, b, opacity
        local function Preview(nr, ng, nb, a)
            if nr ~= red or ng ~= green or nb ~= blue then
                red, green, blue = nr, ng, nb
                swatch:SetBackdropColor(nr, ng, nb, 1)
                if onColorChanged then onColorChanged(nr, ng, nb) end
            end
            if hasOpacity and a ~= alpha then
                alpha = a
                if onOpacityChanged then onOpacityChanged(a) end
            end
        end
        OneWoW_GUI:ShowColorPicker({
            owner = swatch, r = r, g = g, b = b, opacity = opacity,
            onPreview = Preview,
            onAccept = options.onAccept,
            onCancel = function() Preview(r, g, b, opacity) end,
        })
    end)

    swatch.refresh = refresh
    return swatch
end

function OneWoW_GUI:CreateProgressBar(parent, options)
    options = options or {}
    local height = options.height or Constants.PROGRESS_BAR.HEIGHT
    local min = options.min or 0
    local max = options.max or 100
    local value = options.value or 0
    local showText = options.showText ~= false
    local colorKey = options.colorKey
    local trackKey = options.trackKey
    local bgColor = Constants.PROGRESS_BAR.BG_COLOR

    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(Constants.BAR_TEXTURE)
    bar:GetStatusBarTexture():SetHorizTile(false)
    bar:SetMinMaxValues(min, max)
    bar:SetValue(value)
    bar:SetHeight(height)
    bar._colorKey = colorKey
    bar._showText = showText

    if colorKey then
        OneWoW_GUI:BindThemePainter(bar, function(region)
            region:SetStatusBarColor(OneWoW_GUI:GetThemeColor(region._colorKey))
        end)
    else
        local pR, pG, pB = self:GetProgressColor(value, max)
        bar:SetStatusBarColor(pR, pG, pB)
    end

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bar._bg = bg
    bar._trackKey = trackKey
    if trackKey then
        OneWoW_GUI:BindThemePainter(bg, function(region)
            local r, g, b, a = OneWoW_GUI:GetThemeColor(bar._trackKey)
            region:SetColorTexture(r, g, b, a or 1)
        end)
    else
        bg:SetColorTexture(unpack(bgColor))
    end

    local text = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SafeSetFont(text, OneWoW_GUI:GetFont(), 10)
    text:SetPoint("CENTER", bar, "CENTER", 0, 0)
    text:SetText(string.format("%d/%d", value, max))
    text:SetTextColor(unpack(Constants.ICON_OVERLAY_TEXT))
    text:SetShadowOffset(1, -1)
    text:SetShadowColor(0, 0, 0, 1)
    bar._text = text
    text:SetShown(showText)

    function bar:UpdateProgress(current, maximum)
        self:SetMinMaxValues(0, maximum)
        self:SetValue(current)
        if self._colorKey then
            self:SetStatusBarColor(OneWoW_GUI:GetThemeColor(self._colorKey))
        else
            local r, g, b = OneWoW_GUI:GetProgressColor(current, maximum)
            self:SetStatusBarColor(r, g, b)
        end
        if self._showText ~= false then
            self._text:SetText(string.format("%d/%d", current, maximum))
        end
    end

    return bar
end

function OneWoW_GUI:CreateIntegrationRow(parent, options)
    options = options or {}
    local addonName = options.addonName
    local displayName = options.displayName or addonName
    local height = options.height or 30
    local isEnabled = options.isEnabled
    local onToggle = options.onToggle
    local shared = OneWoW.Locale:GetTable("shared")
    local notDetectedText = options.notDetectedText or shared["OVR_INT_NOT_DETECTED"]
    local enabledText = options.enabledText or shared["FEATURE_ENABLED"]
    local disabledText = options.disabledText or shared["FEATURE_DISABLED"]
    local notCompatible = options.notCompatible
    local notCompatibleText = options.notCompatibleText or shared["OVR_INT_NOT_COMPATIBLE"]
    local detectedText = options.detectedText or shared["OVR_INT_DETECTED"]
    local isDetected = options.isDetected

    local detected = isDetected and isDetected() or (not isDetected and C_AddOns.IsAddOnLoaded(addonName))
    local canToggle = detected and not notCompatible and isEnabled and onToggle

    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(height)
    OneWoW_GUI:ApplyRoundChrome(row, Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(row, "bg", "BG_TERTIARY")
    OneWoW_GUI:BindThemeColor(row, "border", "BORDER_SUBTLE")

    local nameFs = OneWoW_GUI:CreateFS(row, 12)
    nameFs:SetPoint("LEFT", row, "LEFT", 10, 0)
    nameFs:SetJustifyH("LEFT")
    nameFs:SetWordWrap(false)
    nameFs:SetText(displayName)
    OneWoW_GUI:BindThemeColor(nameFs, "text", "TEXT_PRIMARY")

    local refresh
    if canToggle then
        -- Detected + compatible: Enabled/Disabled only (same chrome as feature headers).
        local toggleBtn, toggleRefresh = self:CreateFeatureHeaderToggle(row, {
            isEnabled = isEnabled,
            onToggle = onToggle,
            onLabel = enabledText,
            offLabel = disabledText,
        })
        toggleBtn:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        nameFs:SetPoint("RIGHT", toggleBtn, "LEFT", -8, 0)
        refresh = toggleRefresh
    else
        local statusFs = OneWoW_GUI:CreateFS(row, 12)
        statusFs:SetPoint("RIGHT", row, "RIGHT", -10, 0)
        statusFs:SetJustifyH("RIGHT")
        nameFs:SetPoint("RIGHT", statusFs, "LEFT", -8, 0)
        if not detected then
            statusFs:SetText(notDetectedText)
            OneWoW_GUI:BindThemeColor(statusFs, "text", "TEXT_MUTED")
        else
            statusFs:SetText(detectedText .. " (" .. notCompatibleText .. ")")
            OneWoW_GUI:BindThemeColor(statusFs, "text", "TEXT_WARNING")
        end
        refresh = function() end
    end

    row.refresh = refresh
    return row
end

--- Feature detail header toggle — Enabled/Disabled state chrome (same as Features On/Off).
--- Caller SetPoints the button (typically TOPRIGHT) and pins the title to it.
--- options: isEnabled (fun(): boolean), onToggle (fun(newState: boolean)|nil),
--- selectedRow (optional, syncs .dot), onLabel/offLabel/clickTooltipFormat (optional).
---@param parent Frame
---@param options table|nil
---@return Button toggleBtn
---@return fun() refresh
function OneWoW_GUI:CreateFeatureHeaderToggle(parent, options)
    options = options or {}
    local isEnabledFn = options.isEnabled
    local onToggle = options.onToggle
    local selectedRow = options.selectedRow
    local shared = OneWoW.Locale:GetTable("shared")
    local onLabel = options.onLabel or shared["FEATURE_ENABLED"]
    local offLabel = options.offLabel or shared["FEATURE_DISABLED"]

    local current = isEnabledFn and isEnabledFn() or false

    local toggleBtn, onOffRefresh = self:CreateOnOffToggleButtons(parent, {
        onLabel = onLabel,
        offLabel = offLabel,
        isEnabled = true,
        value = current,
        clickTooltipFormat = options.clickTooltipFormat,
        onValueChange = function(newVal)
            if onToggle then
                onToggle(newVal)
            end
            if selectedRow and selectedRow.dot then
                selectedRow.dot:SetStatus(newVal)
            end
        end,
    })

    local function refresh()
        local enabled = isEnabledFn and isEnabledFn() or false
        onOffRefresh(true, enabled)
    end

    return toggleBtn, refresh
end

--- Round chrome flyout tree menu. Entries: { kind="title"|"check"|"submenu"|nil,
---   label, checked, alert, action, openSub(row), flyoutLevel }.
--- alert shows the warning icon and indents the label.
---@return table api Close(), Show(anchor, entries, preferRight), ShowFlyout(level, row, entries)
function OneWoW_GUI:CreateTreeMenu()
    local ROW_HEIGHT = 22
    local PAD = 4
    local GAP = 2
    local rootMenu
    local flyouts = {}

    local function CloseAll()
        if rootMenu then
            rootMenu:Hide()
        end
        for i = 1, #flyouts do
            flyouts[i]:Hide()
        end
    end

    local function EnsurePanel(slot)
        if slot == 0 then
            if rootMenu then
                return rootMenu
            end
            rootMenu = CreateFrame("Frame", nil, UIParent)
            rootMenu:SetFrameStrata("FULLSCREEN_DIALOG")
            rootMenu:SetToplevel(true)
            rootMenu:SetClampedToScreen(true)
            rootMenu:EnableMouse(true)
            OneWoW_GUI:ApplyRoundChrome(rootMenu, nil, "menu")
            rootMenu.rows = {}
            rootMenu:SetScript("OnUpdate", function(self, elapsed)
                local over = self:IsMouseOver()
                if not over then
                    for i = 1, #flyouts do
                        if flyouts[i]:IsShown() and flyouts[i]:IsMouseOver() then
                            over = true
                            break
                        end
                    end
                end
                if not over and self.anchor and self.anchor:IsMouseOver() then
                    over = true
                end
                if not over then
                    self.timeOutside = (self.timeOutside or 0) + elapsed
                    if self.timeOutside > 0.45 then
                        CloseAll()
                    end
                else
                    self.timeOutside = 0
                end
            end)
            rootMenu:Hide()
            return rootMenu
        end
        local panel = flyouts[slot]
        if panel then
            return panel
        end
        panel = CreateFrame("Frame", nil, UIParent)
        panel:SetFrameStrata("FULLSCREEN_DIALOG")
        panel:SetToplevel(true)
        panel:SetClampedToScreen(true)
        panel:EnableMouse(true)
        OneWoW_GUI:ApplyRoundChrome(panel, nil, "menu")
        panel.rows = {}
        panel:Hide()
        flyouts[slot] = panel
        return panel
    end

    local function HideFlyoutsFrom(level)
        for i = level, #flyouts do
            if flyouts[i] then
                flyouts[i]:Hide()
            end
        end
    end

    local function GetRow(panel, index)
        local row = panel.rows[index]
        if row then
            return row
        end
        row = OneWoW_GUI:CreateMenuRow(panel, { height = ROW_HEIGHT })
        row.text:SetWordWrap(false)
        row.arrow = row:CreateTexture(nil, "OVERLAY")
        row.arrow:SetSize(12, 12)
        row.arrow:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.arrow:SetTexture(OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-arrow.png")
        row.arrow:SetRotation(math.pi / 2)
        OneWoW_GUI:BindThemeColor(row.arrow, "vertex", "TEXT_SECONDARY")
        row.arrow:Hide()
        row.rule = row:CreateTexture(nil, "ARTWORK")
        row.rule:SetHeight(1)
        row.rule:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.rule:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.rule:SetPoint("CENTER")
        OneWoW_GUI:BindThemeColor(row.rule, "texture", "BORDER_SUBTLE")
        row.rule:Hide()
        panel.rows[index] = row
        return row
    end

    local function PlacePanel(panel, anchor, preferRight)
        local screenW = UIParent:GetWidth()
        local screenH = UIParent:GetHeight()
        local scale = math.min(1, screenW / panel:GetWidth(), screenH / panel:GetHeight())
        panel:SetScale(scale)
        local menuW = panel:GetWidth() * scale
        local menuH = panel:GetHeight() * scale

        -- Minimap buttons and flyout rows can use a different scale from UIParent.
        local ratio = anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local left = (anchor:GetLeft() or 0) * ratio
        local right = (anchor:GetRight() or 0) * ratio
        local bottom = (anchor:GetBottom() or 0) * ratio
        local top = (anchor:GetTop() or 0) * ratio
        local gap = GAP * scale
        local below = bottom - gap
        local above = screenH - top - gap
        local toLeft = left - gap
        local toRight = screenW - right - gap
        panel:ClearAllPoints()
        if preferRight or (menuH > math.max(below, above) and menuW <= math.max(toLeft, toRight)) then
            if menuW > toRight and toLeft > toRight then
                panel:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -GAP, PAD)
            else
                panel:SetPoint("TOPLEFT", anchor, "TOPRIGHT", GAP, PAD)
            end
            return
        end

        local edge = left + menuW > screenW and "RIGHT" or "LEFT"
        if menuH > below and above > below then
            panel:SetPoint("BOTTOM" .. edge, anchor, "TOP" .. edge, 0, GAP)
        else
            panel:SetPoint("TOP" .. edge, anchor, "BOTTOM" .. edge, 0, -GAP)
        end
    end

    local function LayoutPanel(panel)
        local maxWidth = 140
        local y = PAD
        for i = 1, panel.rowCount do
            local row = panel.rows[i]
            local rowH = 8
            if row.text:IsShown() then
                local inset = 28 + (row.arrow:IsShown() and 18 or 0) + (row.alertIcon:IsShown() and 16 or 0)
                maxWidth = math.max(maxWidth, row.text:GetUnboundedStringWidth() + inset)
                rowH = math.max(ROW_HEIGHT, row.text:GetStringHeight() + PAD)
            end
            row:SetHeight(rowH)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, -y)
            row:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, -y)
            y = y + rowH
        end
        panel:SetSize(maxWidth + 16, y + PAD)
        PlacePanel(panel, panel.anchor, panel.preferRight)
    end

    local function FillPanel(panel, entries, anchor, preferRight)
        if not panel.rowCount then
            OneWoW_GUI:RegisterFontRoot(panel, function()
                if panel:IsShown() then LayoutPanel(panel) end
            end)
        end
        panel.anchor = anchor
        panel.preferRight = preferRight
        panel.entries = entries
        panel.rowCount = #entries
        for i = 1, #entries do
            local entry = entries[i]
            local row = GetRow(panel, i)
            local isDivider = entry.kind == "divider"
            local isTitle = entry.kind == "title"
            local isCheck = entry.kind == "check"
            local hasSub = entry.kind == "submenu"
            local checked = isCheck and entry.checked
            local disabled = entry.disabled == true
            local showAlert = entry.alert == true and not isDivider and not isTitle
            row.alertIcon:SetShown(showAlert)
            row.rule:SetShown(isDivider)
            row.text:SetShown(not isDivider)
            row.arrow:SetShown(hasSub)
            row.text:ClearAllPoints()
            local textLeft = showAlert and 24 or 8
            row.text:SetPoint("LEFT", row, "LEFT", textLeft, 0)
            if hasSub then
                row.text:SetPoint("RIGHT", row.arrow, "LEFT", -4, 0)
            else
                row.text:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            end
            row.text:SetText(isDivider and "" or (entry.label or ""))
            row.keepOpen = entry.keepOpen == true or isCheck
            row.disabled = disabled
            if isDivider or isTitle or disabled then
                if isTitle then
                    OneWoW_GUI:BindThemeColor(row.text, "text", "ACCENT_PRIMARY")
                elseif disabled then
                    OneWoW_GUI:BindThemeColor(row.text, "text", "TEXT_MUTED")
                end
                row:EnableMouse(false)
                row.hover:SetShown(false)
                row.action = nil
                row.openSub = nil
            else
                OneWoW_GUI:BindThemeColor(row.text, "text", checked and "ACCENT_PRIMARY" or "TEXT_PRIMARY")
                row:EnableMouse(true)
                row.action = entry.action
                row.openSub = entry.openSub
            end
            row:SetScript("OnClick", function(myself)
                if myself.disabled then return end
                if myself.openSub then
                    myself.openSub(myself)
                    return
                end
                if myself.action then
                    myself.action()
                end
                if myself.keepOpen then
                    if panel.entries then
                        FillPanel(panel, panel.entries, panel.anchor, panel.preferRight)
                    end
                    return
                end
                CloseAll()
            end)
            row:SetScript("OnEnter", function(myself)
                myself.hover:SetShown(not isTitle)
                if not isTitle then
                    OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
                end
                if myself.openSub then
                    myself.openSub(myself)
                elseif entry.flyoutLevel then
                    HideFlyoutsFrom(entry.flyoutLevel)
                end
            end)
            row:SetScript("OnLeave", function(myself)
                myself.hover:SetShown(false)
                if isTitle then
                    OneWoW_GUI:BindThemeColor(myself.text, "text", "ACCENT_PRIMARY")
                elseif checked then
                    OneWoW_GUI:BindThemeColor(myself.text, "text", "ACCENT_PRIMARY")
                else
                    OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
                end
            end)
            row:Show()
        end
        for i = #entries + 1, #panel.rows do
            panel.rows[i]:Hide()
        end
        LayoutPanel(panel)
        local baseLevel = (rootMenu and rootMenu:GetFrameLevel()) or 100
        if panel == rootMenu then
            panel:SetFrameLevel(baseLevel)
        else
            panel:SetFrameLevel(baseLevel + 20)
        end
        panel:Show()
        panel:Raise()
    end

    return {
        Close = CloseAll,
        HideFlyoutsFrom = HideFlyoutsFrom,
        EnsurePanel = EnsurePanel,
        FillPanel = FillPanel,
        Show = function(_, anchor, entries, preferRight)
            CloseAll()
            local menu = EnsurePanel(0)
            menu.timeOutside = 0
            FillPanel(menu, entries, anchor, preferRight == true)
        end,
        ShowFlyout = function(_, level, anchorRow, entries)
            HideFlyoutsFrom(level)
            if not entries or #entries == 0 then
                return
            end
            local panel = EnsurePanel(level)
            panel._menuLevel = level
            FillPanel(panel, entries, anchorRow, true)
            panel:SetFrameLevel(((rootMenu and rootMenu:GetFrameLevel()) or 100) + level * 20)
        end,
    }
end

local sharedContextMenu
local cursorMenuAnchor

--- Themed suite context menu. entries match CreateTreeMenu.
---@param anchor Frame
---@param entries table
---@param preferRight boolean|nil
---@return table
function OneWoW_GUI:ShowContextMenu(anchor, entries, preferRight)
    if not sharedContextMenu then
        sharedContextMenu = self:CreateTreeMenu()
    end
    sharedContextMenu:Show(anchor, entries, preferRight)
    return sharedContextMenu
end

--- Open the themed context menu at the cursor.
---@param entries table
---@param preferRight boolean|nil
---@return table
function OneWoW_GUI:OpenCursorMenu(entries, preferRight)
    if not cursorMenuAnchor then
        cursorMenuAnchor = CreateFrame("Button", nil, UIParent)
        cursorMenuAnchor:SetSize(1, 1)
        cursorMenuAnchor:SetAlpha(0)
        cursorMenuAnchor:Hide()
    end
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    cursorMenuAnchor:ClearAllPoints()
    cursorMenuAnchor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    cursorMenuAnchor:Show()
    return self:ShowContextMenu(cursorMenuAnchor, entries, preferRight)
end

--- Add suite rows to a Blizzard menu tag. handler(root, contextData).
---@param tag string
---@param handler fun(root: table, contextData: table|nil)
function OneWoW_GUI:ModifyMenu(tag, handler)
    Menu.ModifyMenu(tag, function(_, root, contextData)
        handler(root, contextData)
    end)
end
