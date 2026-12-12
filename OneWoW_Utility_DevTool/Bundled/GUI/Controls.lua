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
    local onLabel = options.onLabel or "On"
    local offLabel = options.offLabel or "Off"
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
        if textH > boxH then return textH end
        return boxH
    end

    if type(onClick) == "function" then
        cb:SetScript("OnClick", onClick)
    end

    OneWoW_GUI:PaintRoundSwitch(cb)
    return cb
end

function OneWoW_GUI:CreateDropdown(parent, options)
    options = options or {}
    local width = options.width or 200
    local height = options.height or 26
    local defaultText = options.text or ""

    local dropdown = CreateFrame("Button", nil, parent)
    dropdown:SetSize(width, height)
    -- Button disc: 7px once the control is at least 26px tall, otherwise 6.
    dropdown.round = OneWoW_GUI:PaintRoundBox(dropdown, height >= 26 and 7 or 6, "BTN_NORMAL", 1, "BACKGROUND", -5)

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

    -- Same atlas as the hub back/forward buttons, smaller, turned to point down.
    -- The atlas is baked gold; desaturate and tint so it follows the theme.
    local arrow = dropdown:CreateTexture(nil, "OVERLAY")
    arrow:SetSize(10, 10)
    arrow:SetPoint("CENTER", dropdown, "RIGHT", -12, 0)
    arrow:SetAtlas("common-icon-forwardarrow")
    arrow:SetDesaturated(true)
    arrow:SetRotation(-math.pi / 2)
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
    row.hover = OneWoW_GUI:PaintRoundBox(row, 5, "BG_HOVER", 1, "BACKGROUND", -3)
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
    btn.hover = OneWoW_GUI:PaintRoundBox(btn, 5, "BG_HOVER", 1, "BACKGROUND", -3)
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
    OneWoW_GUI:PaintRoundShadow(menu, 14, 6, 0.5)
    OneWoW_GUI:PaintRoundSurface(menu, 9, "BG_PRIMARY", 0.98)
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
    OneWoW_GUI:PaintRoundSurface(searchBox, 7, "BG_TERTIARY", 1)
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

    local hasRight = item.rightText and item.rightText ~= ""
    if hasRight then
        OneWoW_GUI:SafeSetFont(rightFS, OneWoW_GUI:GetFont(), item.fontSize or 12)
        rightFS:SetText(item.rightText)
        OneWoW_GUI:BindThemeColor(rightFS, "text", "TEXT_SECONDARY")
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
    OneWoW_GUI:BindThemeColor(txt, "text", "TEXT_PRIMARY")

    btn:SetScript("OnEnter", function(b)
        if not isActive then
            btn.hover:SetShown(true)
            OneWoW_GUI:BindThemeColor(txt, "text", "TEXT_ACCENT")
            if hasRight then
                OneWoW_GUI:BindThemeColor(rightFS, "text", "TEXT_ACCENT")
            end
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
        if not isActive then
            btn.hover:SetShown(false)
            OneWoW_GUI:BindThemeColor(txt, "text", "TEXT_PRIMARY")
            if hasRight then
                OneWoW_GUI:BindThemeColor(rightFS, "text", "TEXT_SECONDARY")
            end
        end
        if item.tooltip then
            GameTooltip:Hide()
        end
        if item.onLeave then item.onLeave(b) end
    end)
    btn:SetScript("OnClick", function()
        menu:Hide()
        dropdown._activeValue = item.value
        if onSelect then
            onSelect(item.value, item.text or item.value)
        end
    end)

    btn.filterKey = tostring(item.filterKey or label):lower()
    btn:Hide()
    tinsert(FM.elements, { frame = btn, type = "item", height = rowHeight + 2, filterKey = btn.filterKey })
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
        -- Prefer an explicit width; otherwise grow from the trigger so short labels
        -- (e.g. "New") do not crush item text into wrapped stubs.
        local width = menuWidth or ((myself:GetWidth() or 0) + 20)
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

        overlay:Show()
        menu:Show()
        menu:Raise()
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

    swatch:SetScript("OnClick", function()
        local r, g, b = 1, 1, 1
        if getColor then
            r, g, b = getColor()
        end
        local info = {
            r = r, g = g, b = b,
            swatchFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                if onColorChanged then
                    onColorChanged(nr, ng, nb)
                end
                refresh()
            end,
            cancelFunc = function(prev)
                if prev and onColorChanged then
                    onColorChanged(prev.r, prev.g, prev.b)
                    refresh()
                end
            end,
        }
        if hasOpacity then
            info.hasOpacity = true
            if getOpacity then
                info.opacity = getOpacity()
            end
            info.opacityFunc = function()
                local a = ColorPickerFrame:GetColorAlpha()
                if onOpacityChanged then
                    onOpacityChanged(a)
                end
            end
        end
        ColorPickerFrame:SetupColorPickerAndShow(info)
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
    local bgColor = Constants.PROGRESS_BAR.BG_COLOR

    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(Constants.BAR_TEXTURE)
    bar:GetStatusBarTexture():SetHorizTile(false)
    bar:SetMinMaxValues(min, max)
    bar:SetValue(value)
    bar:SetHeight(height)

    local pR, pG, pB = self:GetProgressColor(value, max)
    bar:SetStatusBarColor(pR, pG, pB)

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(bar)
    bg:SetColorTexture(unpack(bgColor))
    bar._bg = bg

    local text = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SafeSetFont(text, OneWoW_GUI:GetFont(), 10)
    text:SetPoint("CENTER", bar, "CENTER", 0, 0)
    text:SetText(string.format("%d/%d", value, max))
    text:SetTextColor(unpack(Constants.ICON_OVERLAY_TEXT))
    text:SetShadowOffset(1, -1)
    text:SetShadowColor(0, 0, 0, 1)
    bar._text = text

    function bar:UpdateProgress(current, maximum)
        self:SetMinMaxValues(0, maximum)
        self:SetValue(current)
        local r, g, b = OneWoW_GUI:GetProgressColor(current, maximum)
        self:SetStatusBarColor(r, g, b)
        self._text:SetText(string.format("%d/%d", current, maximum))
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
    local notDetectedText = options.notDetectedText or "Not Detected"
    local enabledText = options.enabledText or "Enabled"
    local disabledText = options.disabledText or "Disabled"
    local notCompatible = options.notCompatible
    local notCompatibleText = options.notCompatibleText or "Not Compatible"
    local detectedText = options.detectedText or "Detected"
    local isDetected = options.isDetected

    local detected = isDetected and isDetected() or (not isDetected and C_AddOns.IsAddOnLoaded(addonName))
    local canToggle = detected and not notCompatible and isEnabled and onToggle

    local row = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    row:SetHeight(height)
    row:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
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
    local onLabel = options.onLabel
        or OneWoW.Locale:GetOptional("shared", "FEATURE_ENABLED")
        or "Enabled"
    local offLabel = options.offLabel
        or OneWoW.Locale:GetOptional("shared", "FEATURE_DISABLED")
        or "Disabled"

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
---   label, checked, action, openSub(row), flyoutLevel }. Caller builds entries.
---@return table api Close(), Show(anchor, entries, preferRight), ShowFlyout(level, row, entries)
function OneWoW_GUI:CreateTreeMenu()
    local ROW_HEIGHT = 22
    local PAD = 4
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
        row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, -PAD - (index - 1) * ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, -PAD - (index - 1) * ROW_HEIGHT)
        row.arrow = row:CreateTexture(nil, "OVERLAY")
        row.arrow:SetSize(12, 12)
        row.arrow:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.arrow:SetAtlas("common-icon-forwardarrow")
        row.arrow:SetDesaturated(true)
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
        local menuW = panel:GetWidth() or 160
        local menuH = panel:GetHeight() or 40
        local ancLeft = anchor:GetLeft() or 0
        local ancRight = anchor:GetRight() or ancLeft
        local ancBottom = anchor:GetBottom() or 0
        local ancTop = anchor:GetTop() or ancBottom
        panel:ClearAllPoints()
        if preferRight then
            local goLeft = (ancRight + menuW) > screenW
            local goAbove = (ancBottom - menuH) < 0
            if goLeft and goAbove then
                panel:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMLEFT", -2, 0)
            elseif goLeft then
                panel:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -2, PAD)
            elseif goAbove then
                panel:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", 2, 0)
            else
                panel:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 2, PAD)
            end
        else
            local goLeft = (ancLeft + menuW) > screenW
            local goAbove = (ancBottom - menuH) < 0
            if goAbove and goLeft then
                panel:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 2)
            elseif goAbove then
                panel:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 2)
            elseif goLeft then
                panel:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -2)
            else
                panel:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
            end
            if ancTop + menuH > screenH and not goAbove then
                panel:ClearAllPoints()
                if goLeft then
                    panel:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 2)
                else
                    panel:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 2)
                end
            end
        end
    end

    local function FillPanel(panel, entries, anchor, preferRight)
        local maxWidth = 140
        local y = PAD
        for i = 1, #entries do
            local entry = entries[i]
            local row = GetRow(panel, i)
            local isDivider = entry.kind == "divider"
            local isTitle = entry.kind == "title"
            local isCheck = entry.kind == "check"
            local hasSub = entry.kind == "submenu"
            local checked = isCheck and entry.checked
            local rowH = isDivider and 8 or ROW_HEIGHT
            row:SetHeight(rowH)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD, -y)
            row:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -PAD, -y)
            row.alertIcon:Hide()
            row.rule:SetShown(isDivider)
            row.text:SetShown(not isDivider)
            row.arrow:SetShown(hasSub)
            row.text:ClearAllPoints()
            row.text:SetPoint("LEFT", row, "LEFT", 8, 0)
            if hasSub then
                row.text:SetPoint("RIGHT", row.arrow, "LEFT", -4, 0)
            else
                row.text:SetPoint("RIGHT", row, "RIGHT", -8, 0)
            end
            row.text:SetText(isDivider and "" or (entry.label or ""))
            if isDivider or isTitle then
                if isTitle then
                    OneWoW_GUI:BindThemeColor(row.text, "text", "ACCENT_PRIMARY")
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
                if myself.openSub then
                    myself.openSub(myself)
                    return
                end
                CloseAll()
                if myself.action then
                    myself.action()
                end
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
            if not isDivider then
                local textW = row.text:GetStringWidth() + 28 + (hasSub and 18 or 0)
                if textW > maxWidth then
                    maxWidth = textW
                end
            end
            y = y + rowH
        end
        for i = #entries + 1, #panel.rows do
            panel.rows[i]:Hide()
        end
        panel:SetSize(maxWidth + 16, math.max(1, y + PAD))
        PlacePanel(panel, anchor, preferRight)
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
            menu.anchor = anchor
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
