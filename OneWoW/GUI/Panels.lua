local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame
local unpack = unpack
local tinsert = tinsert
local wipe = wipe

local Constants = OneWoW_GUI.Constants
local noop = OneWoW_GUI.noop

local _splitPanelCount = 0
local _dataTableCount = 0
local _dataRowCount = 0

local popupFrames = setmetatable({}, { __mode = "k" })
local trimCallbackReady = false

local function ApplyPopupTrim(frame)
    local surface = frame._roundChrome and frame._roundChrome.surface
    if not surface or not surface.SetEdgeKey then
        return
    end
    local on = OneWoW_GUI:GetSetting("popupTrim") ~= false
    surface:SetEdgeKey(on and "ACCENT_PRIMARY" or nil)
end

local function EnsureTrimCallback()
    if trimCallbackReady then
        return
    end
    trimCallbackReady = true
    OneWoW_GUI:RegisterSettingsCallback("OnPopupTrimChanged", popupFrames, function()
        for frame in pairs(popupFrames) do
            ApplyPopupTrim(frame)
        end
    end)
end

function OneWoW_GUI:CreateDialog(config)
    config = config or {}
    local name = config.name
    local title = config.title or ""
    local width = config.width or 500
    local height = config.height or 400
    local strata = config.strata or "DIALOG"
    local movable = config.movable ~= false
    local escClose = config.escClose ~= false
    local showBrand = config.showBrand
    local titleHeight = config.titleHeight or Constants.GUI.TITLEBAR_HEIGHT
    local onClose = config.onClose
    local buttonDefs = config.buttons
    local showScrollFrame = config.showScrollFrame

    local frame = self:CreateFrame(UIParent, { name = name, width = width, height = height, backdrop = Constants.BACKDROP_SOFT })
    EnsureTrimCallback()
    popupFrames[frame] = true
    ApplyPopupTrim(frame)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata(strata)
    frame:SetToplevel(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)

    if movable then
        frame:SetMovable(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function(myself) myself:StartMoving() end)
        frame:SetScript("OnDragStop", function(myself) myself:StopMovingOrSizing() end)
    end

    if escClose and name and not tContains(UISpecialFrames, name) then
        tinsert(UISpecialFrames, name)
    end

    local result = { frame = frame, buttons = {} }

    local closeFunc = function()
        frame:Hide()
        if onClose then onClose(frame) end
    end

    local titleBarOpts = {
        title = title,
        height = titleHeight,
        onClose = closeFunc,
        showBrand = showBrand,
        shortBrand = true,
        factionTheme = config.factionTheme,
        noFill = true,
    }
    local titleBar = self:CreateTitleBar(frame, titleBarOpts)
    result.titleBar = titleBar

    if movable then
        titleBar:EnableMouse(true)
        titleBar:RegisterForDrag("LeftButton")
        titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
        titleBar:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
    end

    local buttonRowHeight = 0
    if buttonDefs and #buttonDefs > 0 then
        buttonRowHeight = 28 + 10 + 10

        local divider = frame:CreateTexture(nil, "ARTWORK")
        divider:SetHeight(1)
        divider:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 10, buttonRowHeight)
        divider:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, buttonRowHeight)
        OneWoW_GUI:BindThemeColor(divider, "texture", "BORDER_SUBTLE")

        local prevBtn
        for i = #buttonDefs, 1, -1 do
            local def = buttonDefs[i]
            local btn = self:CreateFitTextButton(frame, {
                text = def.text,
                height = 28,
                minWidth = 80,
                danger = def.danger == true,
            })
            if not prevBtn then
                btn:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10, 10)
            else
                btn:SetPoint("RIGHT", prevBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
            end

            if def.color then
                local cr, cg, cb = def.color[1], def.color[2], def.color[3]
                btn:SetBackdropColor(cr, cg, cb, 0.6)
                btn:SetScript("OnEnter", function(myself)
                    myself:SetBackdropColor(cr, cg, cb, 0.8)
                    OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER_HOVER")
                    myself.text:SetTextColor(1, 1, 1)
                end)
                btn:SetScript("OnLeave", function(myself)
                    myself:SetBackdropColor(cr, cg, cb, 0.6)
                    OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER")
                    OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
                end)
            end

            if def.onClick then
                btn:SetScript("OnClick", function() def.onClick(frame) end)
            end

            result.buttons[i] = btn
            prevBtn = btn
        end
    end

    local contentFrame = CreateFrame("Frame", nil, frame)
    contentFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    contentFrame:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
    if buttonRowHeight > 0 then
        contentFrame:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, buttonRowHeight + 1)
        contentFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, buttonRowHeight + 1)
    else
        contentFrame:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
        contentFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
    end
    result.contentFrame = contentFrame

    if showScrollFrame then
        local scrollFrame, scrollContent = self:CreateScrollFrame(contentFrame, {})
        result.scrollFrame = scrollFrame
        result.scrollContent = scrollContent
    end

    -- Auto-handle live font / font-size changes: this dialog lives on UIParent,
    -- outside the main window's rebuild, so register it as a font root. Callers
    -- with a measured stack can pass config.relayout to re-flow after re-fonting.
    self:RegisterFontRoot(frame, function()
        if titleBar.Relayout then titleBar:Relayout() end
        if config.relayout then config.relayout() end
    end)
    frame:HookScript("OnShow", function(self)
        OneWoW_GUI:FadeIn(self)
    end)

    frame:Hide()
    return result
end

local _dialogsByName = {}

--- Named dialog built once per session. build(result) adds content on the first
--- call only; later calls return the same result, so per-open state (title,
--- text, callbacks) belongs on result / result.frame, not in button closures.
---@param config table CreateDialog config; config.name is required
---@param build fun(result: table)|nil
---@return table result
function OneWoW_GUI:GetOrCreateDialog(config, build)
    local result = _dialogsByName[config.name]
    if not result then
        result = self:CreateDialog(config)
        if build then build(result) end
        _dialogsByName[config.name] = result
    end
    return result
end

function OneWoW_GUI:CreateConfirmDialog(config)
    config = config or {}
    local headingText = config.title or ""
    local messageText = config.message or ""
    local addonTitle = config.addonTitle or ""
    local barTitle = addonTitle ~= "" and addonTitle or headingText
    local repeatHeading = addonTitle ~= "" and headingText ~= "" and headingText ~= addonTitle
    local buttons = config.buttons
    if buttons then
        local styled = {}
        for i, def in ipairs(buttons) do
            local copy = {}
            for key, value in pairs(def) do
                copy[key] = value
            end
            if copy.danger == nil and not copy.color and copy.text == DELETE then
                copy.danger = true
            end
            styled[i] = copy
        end
        buttons = styled
    end
    local dialogWidth = config.width or 420
    local checkboxConfig = config.checkbox
    local showBrand = config.showBrand ~= false
    local titleBarHeight = Constants.GUI.TITLEBAR_HEIGHT

    local headingPad = 15
    local msgPad = 10
    local contentPadBottom = 10
    local btnRowHeight = 28 + 10 + 10
    local cbPadTop = 8
    local cbPadBottom = 8
    local headingBaseSize = 16
    local bodyBaseSize = 12
    local screenMargin = 24
    local labelGap = OneWoW_GUI:GetSpacing("XS")
    local boxSize = Constants.GUI.CHECKBOX_SIZE

    local function measureTextHeight(text, baseSize, width, wordWrap)
        local fs = UIParent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        if width and width > 0 then
            fs:SetWidth(width)
            if wordWrap then
                fs:SetWordWrap(true)
                fs:SetNonSpaceWrap(false)
            end
        end
        OneWoW_GUI:SetFontBaseSize(fs, baseSize)
        OneWoW_GUI:SafeSetFont(fs, OneWoW_GUI:GetFont(), baseSize)
        fs:SetText(text or "")
        local h = fs:GetStringHeight() or 0
        fs:Hide()
        fs:SetParent(nil)
        return h
    end

    -- SafeSetFont adds the player's font-size offset, so the largest setting
    -- can make this dialog taller than the screen. Cap it and scroll the
    -- message; the checkbox and buttons stay on screen. A frame name still
    -- registers Escape via UISpecialFrames.
    local layout
    local result = self:CreateDialog({
        name = config.name,
        title = barTitle,
        width = dialogWidth,
        height = 140,
        movable = config.movable ~= false,
        escClose = true,
        showBrand = showBrand,
        factionTheme = config.factionTheme,
        onClose = config.onClose,
        buttons = buttons,
        relayout = function()
            layout()
        end,
    })

    local headingLabel = result.contentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    OneWoW_GUI:SetFontBaseSize(headingLabel, headingBaseSize)
    OneWoW_GUI:SafeSetFont(headingLabel, OneWoW_GUI:GetFont(), headingBaseSize)
    headingLabel:SetPoint("TOP", result.contentFrame, "TOP", 0, -headingPad)
    headingLabel:SetJustifyH("CENTER")
    headingLabel:SetWordWrap(true)
    headingLabel:SetNonSpaceWrap(false)
    headingLabel:SetText(headingText)
    headingLabel:SetShown(repeatHeading)
    OneWoW_GUI:BindThemeColor(headingLabel, "text", "ACCENT_PRIMARY")
    result.titleLabel = headingLabel

    local messageHost = CreateFrame("Frame", nil, result.contentFrame)
    local scrollFrame, scrollContent = self:CreateScrollFrame(messageHost, {})
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", messageHost, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", messageHost, "BOTTOMRIGHT", 0, 0)
    scrollFrame:EnableMouseWheel(true)
    result.scrollFrame = scrollFrame

    local msgLabel = scrollContent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(msgLabel, bodyBaseSize)
    OneWoW_GUI:SafeSetFont(msgLabel, OneWoW_GUI:GetFont(), bodyBaseSize)
    msgLabel:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, 0)
    msgLabel:SetJustifyH("LEFT")
    msgLabel:SetWordWrap(true)
    msgLabel:SetNonSpaceWrap(false)
    msgLabel:SetText(messageText)
    OneWoW_GUI:BindThemeColor(msgLabel, "text", "TEXT_SECONDARY")
    result.messageLabel = msgLabel

    -- Reused confirms replace the heading and message in place.
    -- Measure the text currently on the strings.
    local layingOut = false
    local function relayoutIfTextChanged()
        if layout and not layingOut then
            layout()
        end
    end
    hooksecurefunc(headingLabel, "SetText", relayoutIfTextChanged)
    hooksecurefunc(msgLabel, "SetText", relayoutIfTextChanged)

    local previousOnBar = scrollFrame._oneWoWOnScrollBarShown
    scrollFrame._oneWoWOnScrollBarShown = function(shown)
        if previousOnBar then
            previousOnBar(shown)
        end
        local w = scrollContent:GetWidth()
        if w and w > 1 and math.abs((msgLabel:GetWidth() or 0) - w) >= 1 then
            msgLabel:SetWidth(w)
            local h = msgLabel:GetStringHeight() or 0
            if h > 1 then
                scrollContent:SetHeight(h)
            end
        end
    end

    local cbDivider, cb
    if checkboxConfig then
        cbDivider = result.contentFrame:CreateTexture(nil, "ARTWORK")
        cbDivider:SetHeight(1)
        OneWoW_GUI:BindThemeColor(cbDivider, "texture", "BORDER_SUBTLE")

        cb = self:CreateCheckbox(result.contentFrame, {
            label = checkboxConfig.label or "",
            labelMaxWidth = checkboxConfig.labelMaxWidth,
            wrap = checkboxConfig.wrap,
        })
        if cb.label then
            OneWoW_GUI:BindThemeColor(cb.label, "text", "TEXT_MUTED")
        end
        result.checkbox = cb
    end

    layout = function()
        if layingOut then
            return
        end
        layingOut = true
        local screenW = GetScreenWidth()
        local screenH = GetScreenHeight()
        local maxFrameW = dialogWidth
        local maxFrameH = 100000
        if screenW > 0 then
            maxFrameW = screenW - screenMargin * 2
            if maxFrameW < 160 then
                maxFrameW = screenW
            end
        end
        if screenH > 0 then
            maxFrameH = screenH - screenMargin * 2
            if maxFrameH < 120 then
                maxFrameH = screenH
            end
        end
        local frameW = math.min(dialogWidth, maxFrameW)
        local textW = math.max(40, frameW - 40)
        local headingNow = headingLabel:GetText() or ""
        local messageNow = msgLabel:GetText() or ""

        local function preferLive(measured, fontString)
            local live = fontString and (fontString:GetStringHeight() or 0) or 0
            if live > measured then
                return live
            end
            return measured
        end

        local headingH = 0
        if headingLabel:IsShown() then
            headingLabel:SetWidth(textW)
            headingH = preferLive(measureTextHeight(headingNow, headingBaseSize, textW, true), headingLabel)
            if headingH < 1 then
                headingH = headingBaseSize
            end
        end

        local checkboxRow = 0
        local cbRowContent = 0
        local labelWidth = 0
        if checkboxConfig then
            labelWidth = checkboxConfig.labelMaxWidth
            if not labelWidth or labelWidth <= 0 then
                labelWidth = textW - boxSize - labelGap
            end
            labelWidth = math.max(20, labelWidth)
            if cb.label and checkboxConfig.wrap then
                cb.label:SetWidth(labelWidth)
                cb.label:SetWordWrap(true)
                cb.label:SetNonSpaceWrap(false)
            end
            local cbLabelHeight = preferLive(measureTextHeight(
                checkboxConfig.label or "",
                bodyBaseSize,
                checkboxConfig.wrap and labelWidth or nil,
                checkboxConfig.wrap
            ), cb.label)
            cbRowContent = math.max(boxSize, cbLabelHeight)
            checkboxRow = 1 + cbPadTop + cbRowContent + cbPadBottom
        end

        msgLabel:SetWidth(textW)
        local msgH = preferLive(measureTextHeight(messageNow, bodyBaseSize, textW, true), msgLabel)
        local aboveMessage = headingLabel:IsShown() and (headingPad + headingH + msgPad) or headingPad
        local fitContent = aboveMessage + msgH + contentPadBottom + checkboxRow
        local fitH = math.max(titleBarHeight + fitContent + btnRowHeight + 2, 140)
        local frameH = math.min(fitH, maxFrameH)
        local overflowing = frameH + 0.5 < fitH
        local innerW = textW
        if overflowing then
            innerW = math.max(40, textW - Constants.GUI.SCROLLBAR_CONTENT_GUTTER)
            msgLabel:SetWidth(innerW)
            msgH = preferLive(measureTextHeight(messageNow, bodyBaseSize, innerW, true), msgLabel)
        end

        result.frame:SetSize(frameW, frameH)

        local lift = checkboxConfig and math.max(0, (cbRowContent - boxSize) / 2) or 0
        messageHost:ClearAllPoints()
        messageHost:SetPoint("TOPLEFT", result.contentFrame, "TOPLEFT", 20, -aboveMessage)
        if cbDivider then
            cbDivider:ClearAllPoints()
        end
        if cb then
            cb:ClearAllPoints()
        end

        -- One anchor plus an explicit size. Mixing a set height with both a
        -- top and a bottom anchor errors when a font change crosses the cap.
        local contentH = frameH - titleBarHeight - btnRowHeight - 2
        if overflowing and cbDivider then
            local hostH = contentH - aboveMessage - contentPadBottom - checkboxRow
            messageHost:SetSize(textW, math.max(1, hostH))
            cbDivider:SetPoint("BOTTOMLEFT", result.contentFrame, "BOTTOMLEFT", 10, cbPadBottom + cbRowContent + cbPadTop)
            cbDivider:SetPoint("BOTTOMRIGHT", result.contentFrame, "BOTTOMRIGHT", -10, cbPadBottom + cbRowContent + cbPadTop)
            cb:SetPoint("TOPLEFT", cbDivider, "BOTTOMLEFT", 0, -(cbPadTop + lift))
        elseif cbDivider then
            messageHost:SetSize(textW, math.max(msgH, 1))
            cbDivider:SetPoint("TOPLEFT", messageHost, "BOTTOMLEFT", -10, -contentPadBottom)
            cbDivider:SetPoint("TOPRIGHT", messageHost, "BOTTOMRIGHT", 10, -contentPadBottom)
            cb:SetPoint("TOPLEFT", cbDivider, "BOTTOMLEFT", 0, -(cbPadTop + lift))
        else
            local hostH = math.max(msgH, 1)
            if overflowing then
                hostH = math.max(1, contentH - aboveMessage - contentPadBottom)
            end
            messageHost:SetSize(textW, hostH)
        end

        msgLabel:SetWidth(innerW)
        scrollContent:SetWidth(innerW)
        scrollContent:SetHeight(math.max(msgH, 1))
        scrollFrame:SetVerticalScroll(0)
        scrollFrame:UpdateScrollChildRect()

        if cb then
            local hitW = labelWidth
            local measured = cb.label and (cb.label:GetStringWidth() or 0) or 0
            if measured > 1 then
                hitW = measured
            end
            cb:SetHitRectInsets(0, -(labelGap + hitW), -lift, -lift)
        end
        layingOut = false
    end

    layout()
    return result
end

-- Single shared dialog reused across calls; lazy-created on first invocation.
local _urlDialog
local _urlBox
local _urlInstructions

--- Show a small modal containing a copy-friendly editbox for `url`.
--- Reuses one shared dialog across calls. ESC closes (registered via `name`).
---@param title string Heading/title shown in the title bar (e.g. "Discord").
---@param url string URL to display in the editbox.
function OneWoW_GUI:ShowCopyURLDialog(title, url)
    title = title or ""
    url = url or ""

    if not _urlDialog then
        _urlDialog = self:CreateDialog({
            name = "OneWoW_GUI_CopyURLDialog",
            title = title,
            width = 400,
            height = 140,
            movable = false,
            escClose = true,
            buttons = {
                { text = CLOSE, onClick = function(frame) frame:Hide() end },
            },
        })

        _urlInstructions = self:CreateFS(_urlDialog.contentFrame, 12)
        _urlInstructions:SetPoint("TOPLEFT", _urlDialog.contentFrame, "TOPLEFT", 15, -12)
        _urlInstructions:SetPoint("TOPRIGHT", _urlDialog.contentFrame, "TOPRIGHT", -15, -12)
        _urlInstructions:SetJustifyH("LEFT")
        OneWoW_GUI:BindThemeColor(_urlInstructions, "text", "TEXT_SECONDARY")

        _urlBox = self:CreateEditBox(_urlDialog.contentFrame, { height = 24 })
        _urlBox:SetPoint("TOPLEFT", _urlDialog.contentFrame, "TOPLEFT", 15, -36)
        _urlBox:SetPoint("TOPRIGHT", _urlDialog.contentFrame, "TOPRIGHT", -15, -36)
        _urlBox:SetAutoFocus(false)
        _urlBox:SetScript("OnEditFocusGained", function(myself)
            myself:HighlightText()
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_ACCENT")
        end)
        _urlBox:SetScript("OnEditFocusLost", function(myself)
            myself:HighlightText(0, 0)
            OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_SUBTLE")
        end)
        _urlBox:SetScript("OnMouseDown", function(myself)
            myself:SetFocus()
            myself:HighlightText()
        end)
        _urlBox:SetScript("OnEscapePressed", function(myself)
            myself:ClearFocus()
            _urlDialog.frame:Hide()
        end)
    end

    if _urlDialog.titleBar and _urlDialog.titleBar._titleText then
        _urlDialog.titleBar._titleText:SetText(title)
    end
    local hubL = OneWoW.Locale:GetTable("OneWoW")
    _urlInstructions:SetText(IsMacClient() and hubL["COPYPASTE_HINT_COPY_MAC"] or hubL["COPYPASTE_HINT_COPY"])
    _urlBox:SetText(url)
    _urlBox:SetCursorPosition(0)

    _urlDialog.frame:Show()
    _urlBox:SetFocus()
    _urlBox:HighlightText()
end

-- Shared dialog + reusable row pool for ShowCopyLinksDialog.
local _linksDialog
local _linkRows = {}
local _LINK_ROW_H = 30

--- Show a modal listing one or more labeled, copy-friendly links.
--- Addons cannot write the OS clipboard, so each URL sits in a highlighted
--- editbox: clicking it (or focusing) selects the text for Ctrl+C. An optional
--- per-link action button is shown to the right (used for e.g. "Open Quest").
---@param title string Title bar text.
---@param instructions string|nil Line shown above the links.
---@param links table[] Array of { label=string, url=string, action={ text=string, onClick=fun() }|nil }.
function OneWoW_GUI:ShowCopyLinksDialog(title, instructions, links)
    title = title or ""
    links = links or {}

    if not _linksDialog then
        _linksDialog = self:CreateDialog({
            name = "OneWoW_GUI_CopyLinksDialog",
            title = title,
            width = 540,
            height = 200,
            movable = true,
            escClose = true,
            buttons = {
                { text = CLOSE, onClick = function(frame) frame:Hide() end },
            },
        })
        _linksDialog._instr = self:CreateFS(_linksDialog.contentFrame, 12)
        _linksDialog._instr:SetPoint("TOPLEFT", _linksDialog.contentFrame, "TOPLEFT", 15, -12)
        _linksDialog._instr:SetPoint("TOPRIGHT", _linksDialog.contentFrame, "TOPRIGHT", -15, -12)
        _linksDialog._instr:SetJustifyH("LEFT")
        OneWoW_GUI:BindThemeColor(_linksDialog._instr, "text", "TEXT_SECONDARY")
    end

    if _linksDialog.titleBar and _linksDialog.titleBar._titleText then
        _linksDialog.titleBar._titleText:SetText(title)
    end
    local hubL = OneWoW.Locale:GetTable("OneWoW")
    _linksDialog._instr:SetText(instructions or (IsMacClient() and hubL["COPYPASTE_HINT_COPY_MAC"] or hubL["COPYPASTE_HINT_COPY"]))

    for _, row in ipairs(_linkRows) do row.frame:Hide() end

    local topOffset = -36
    for i, link in ipairs(links) do
        local row = _linkRows[i]
        if not row then
            row = {}
            row.frame = CreateFrame("Frame", nil, _linksDialog.contentFrame)
            row.frame:SetHeight(_LINK_ROW_H)

            row.label = self:CreateFS(row.frame, 12)
            row.label:SetPoint("LEFT", row.frame, "LEFT", 0, 0)
            row.label:SetWidth(64)
            row.label:SetJustifyH("LEFT")

            row.box = self:CreateEditBox(row.frame, { height = 24 })
            row.box:SetAutoFocus(false)
            row.box:SetScript("OnEditFocusGained", function(myself) myself:HighlightText() end)
            row.box:SetScript("OnMouseDown", function(myself) myself:SetFocus(); myself:HighlightText() end)
            row.box:SetScript("OnEscapePressed", function(myself) myself:ClearFocus() end)

            row.action = self:CreateButton(row.frame, { text = "", width = 96, height = 22 })

            _linkRows[i] = row
        end

        row.frame:ClearAllPoints()
        row.frame:SetPoint("TOPLEFT", _linksDialog.contentFrame, "TOPLEFT", 15, topOffset)
        row.frame:SetPoint("TOPRIGHT", _linksDialog.contentFrame, "TOPRIGHT", -15, topOffset)
        row.frame:Show()

        row.label:SetText((link.label or "") .. (link.label and link.label ~= "" and ":" or ""))

        if link.action and link.action.onClick then
            row.action.text:SetText(link.action.text or "")
            row.action:SetScript("OnClick", function() link.action.onClick() end)
            row.action:Show()
            row.box:ClearAllPoints()
            row.box:SetPoint("LEFT", row.label, "RIGHT", 6, 0)
            row.box:SetPoint("RIGHT", row.action, "LEFT", -8, 0)
            row.action:ClearAllPoints()
            row.action:SetPoint("RIGHT", row.frame, "RIGHT", 0, 0)
        else
            row.action:Hide()
            row.box:ClearAllPoints()
            row.box:SetPoint("LEFT", row.label, "RIGHT", 6, 0)
            row.box:SetPoint("RIGHT", row.frame, "RIGHT", 0, 0)
        end

        row.box:SetText(link.url or "")
        row.box:SetCursorPosition(0)

        topOffset = topOffset - (_LINK_ROW_H + 4)
    end

    _linksDialog.frame:SetHeight(70 + (#links * (_LINK_ROW_H + 4)) + 36)
    _linksDialog.frame:Show()
end

function OneWoW_GUI:CreateScrollFrame(parent, options)
    options = options or {}
    local name = options.name
    local width = options.width
    local scrollFrame = CreateFrame("ScrollFrame", name, parent, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 8, -8)
    scrollFrame:SetPoint("BOTTOMRIGHT", -8, 8)

    -- The gutter is the lane. Sit the bar against the content edge so the
    -- panels' own padding is the gap, instead of pinning the bar to the frame.
    local gutter = Constants.GUI.SCROLLBAR_CONTENT_GUTTER
    local barW = Constants.GUI.SCROLLBAR_WIDTH
    self:ApplyScrollBarStyle(scrollFrame.ScrollBar, scrollFrame, -(gutter - barW))

    local contentName = name and (name .. "Content") or nil
    local content = CreateFrame("Frame", contentName, scrollFrame)
    content:SetHeight(1)
    scrollFrame:SetScrollChild(content)

    if width then
        content:SetWidth(width - 32)
        return scrollFrame, content
    end

    local layoutRightInset = options.layoutRightInset
    if layoutRightInset and layoutRightInset > 0 then
        local function syncOuterFullWidth()
            local w = scrollFrame:GetWidth()
            content:SetWidth(math.max(1, w))
        end
        local layoutName = name and (name .. "Layout") or nil
        local layout = CreateFrame("Frame", layoutName, content)
        layout:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
        local function syncLayoutInset(shown)
            local inset = shown and layoutRightInset or 0
            layout:ClearAllPoints()
            layout:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
            layout:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -inset, 0)
        end
        scrollFrame._oneWoWOnScrollBarShown = syncLayoutInset
        scrollFrame:HookScript("OnSizeChanged", syncOuterFullWidth)
        scrollFrame:HookScript("OnShow", syncOuterFullWidth)
        syncOuterFullWidth()
        local sb = scrollFrame.ScrollBar
        syncLayoutInset(sb and sb:IsShown() and not sb._oneWoWAlwaysHidden)
        return scrollFrame, layout
    end

    local function scrollChildGutter()
        local sb = scrollFrame.ScrollBar
        if sb and sb:IsShown() and not sb._oneWoWAlwaysHidden then
            return Constants.GUI.SCROLLBAR_CONTENT_GUTTER
        end
        return 0
    end
    local function syncScrollChildWidth()
        local w = scrollFrame:GetWidth()
        content:SetWidth(math.max(1, w - scrollChildGutter()))
    end
    scrollFrame._oneWoWOnScrollBarShown = function()
        syncScrollChildWidth()
    end
    scrollFrame:HookScript("OnSizeChanged", syncScrollChildWidth)
    scrollFrame:HookScript("OnShow", syncScrollChildWidth)
    syncScrollChildWidth()

    return scrollFrame, content
end

-- Hub pages share one origin. The scroll inset lives in CreateScrollFrame.
-- The first bubble is SettingsPageGap() from the scroll content, on every hub page.
local SETTINGS_PAGE_GAP = 10

function OneWoW_GUI:SettingsPageGap()
    return SETTINGS_PAGE_GAP
end

--- Scroll body for a hub page. Bubbles anchor inside the returned content.
---@param parent Frame
---@param name string|nil
---@return ScrollFrame scroll
---@return Frame content
function OneWoW_GUI:CreateSettingsPage(parent, name)
    return self:CreateScrollFrame(parent, { name = name })
end

--- Stack full-width settings bubbles. Each card supplies Measure() -> height.
---@param content Frame
---@param cards Frame[]
function OneWoW_GUI:LayoutSettingsCards(content, cards)
    local gap = SETTINGS_PAGE_GAP
    local y = -gap
    for i = 1, #cards do
        local card = cards[i]
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", content, "TOPLEFT", gap, y)
        card:SetPoint("TOPRIGHT", content, "TOPRIGHT", -gap, y)
        local h = card.Measure and card:Measure() or 48
        if not h or h < 48 then h = 48 end
        card:SetHeight(h)
        y = y - h - gap
    end
    content:SetHeight(math.abs(y) + 16)
end

--- Even columns of cards. Every row uses the same column width. Lays out again
--- when the frame receives a width, so a page does not measure columns itself.
---@param parent Frame
---@param columns number|nil
---@return Frame grid
function OneWoW_GUI:CreateCardGrid(parent, columns)
    local grid = CreateFrame("Frame", nil, parent)
    grid._cards = {}
    grid._chips = grid._cards
    grid._cols = columns or 3

    local function ResolveWidth(forced)
        local width = forced or grid:GetWidth() or 0
        if width >= 80 then return width end
        local host = grid:GetParent()
        while host and width < 80 do
            local hostW = host:GetWidth() or 0
            if hostW > width then width = hostW end
            host = host:GetParent()
        end
        return width
    end

    local function Schedule()
        if grid._pending then return end
        grid._pending = true
        C_Timer.After(0, function()
            grid._pending = false
            grid:Layout()
        end)
    end

    function grid:Add(card)
        card:SetParent(self)
        self._cards[#self._cards + 1] = card
        if card.OnHeightChanged then
            card:OnHeightChanged(function()
                if not self._laying then
                    self:Layout()
                end
            end)
        end
    end

    function grid:Layout(forcedWidth)
        if self._laying then return end
        local gap = OneWoW_GUI:SettingsPageGap()
        local width = ResolveWidth(forcedWidth)
        if width < 80 then
            if (self._tries or 0) < 8 then
                self._tries = (self._tries or 0) + 1
                Schedule()
            end
            return
        end
        self._tries = 0
        self._laying = true
        local cols = self._cols
        local function ColumnWidth(count)
            if count <= 1 then return width end
            return math.floor((width - gap * (count - 1)) / count)
        end
        local colW = ColumnWidth(cols)
        local minW = (self._cols >= 3) and 150 or 200
        while cols > 1 and colW < minW do
            cols = cols - 1
            colW = ColumnWidth(cols)
        end
        local n = #self._cards
        local heights = {}
        for i = 1, n do
            local card = self._cards[i]
            card:SetWidth(colW)
            heights[i] = (card.GetMeasuredHeight and card:GetMeasuredHeight()) or card:GetHeight() or 36
        end
        local y = 0
        local i = 1
        while i <= n do
            local rowH = 0
            for c = 0, cols - 1 do
                local h = heights[i + c]
                if h and h > rowH then rowH = h end
            end
            for c = 0, cols - 1 do
                local idx = i + c
                if idx <= n then
                    local card = self._cards[idx]
                    card:ClearAllPoints()
                    card:SetPoint("TOPLEFT", self, "TOPLEFT", c * (colW + gap), -y)
                    card:SetWidth(colW)
                end
            end
            y = y + rowH
            i = i + cols
            if i <= n then y = y + gap end
        end
        self:SetHeight(math.max(1, y))
        self._laying = false
    end

    function grid:_relayout(forcedWidth)
        self:Layout(forcedWidth)
    end

    function grid:GetMeasuredHeight()
        self:Layout()
        return self:GetHeight() or 1
    end

    grid:HookScript("OnSizeChanged", function(self, w)
        if self._laying then return end
        if w and w >= 80 then
            self:Layout(w)
        end
    end)
    Schedule()
    return grid
end

-- CreateVirtualizedList / CreateVirtualizer live in GUI/Virtualizer.lua
-- (loaded immediately after this file).

function OneWoW_GUI:CreateSplitPanel(parent, options)
    local panelGap = Constants.GUI.PANEL_GAP or 10

    local backdrop = Constants.BACKDROP_INNER_NO_INSETS

    options = options or {}
    local showSearch = options.showSearch
    local hideTitles = options.hideTitles and true or false

    _splitPanelCount = _splitPanelCount + 1
    local uid = _splitPanelCount

    local listPanel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    listPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 35)
    listPanel:SetWidth(Constants.GUI.LEFT_PANEL_WIDTH)
    listPanel:SetBackdrop(backdrop)
    OneWoW_GUI:BindThemeColor(listPanel, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(listPanel, "border", "BORDER_DEFAULT")

    local listTitle = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(listTitle, 12)
    OneWoW_GUI:SafeSetFont(listTitle, OneWoW_GUI:GetFont(), 12)
    listTitle:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 10, -10)
    listTitle:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -10, -10)
    listTitle:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(listTitle, "text", "ACCENT_PRIMARY")
    if hideTitles then
        listTitle:Hide()
    end

    local searchBox
    if showSearch then
        searchBox = self:CreateEditBox(listPanel, {
            placeholderText = options.searchPlaceholder or "",
        })
        local searchY = hideTitles and -8 or -30
        searchBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, searchY)
        searchBox:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -8, searchY)
    end

    local containerTopY
    if showSearch then
        containerTopY = hideTitles and -36 or -58
    else
        containerTopY = hideTitles and -8 or -32
    end
    local listContainer = CreateFrame("Frame", nil, listPanel)
    listContainer:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 8, containerTopY)
    listContainer:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -8, 8)

    local SPLIT_SCROLL_BAR_INSET = 14

    -- Returns a setter for a right-edge reserve (px kept free of the scroll
    -- area and its bar, e.g. a docked side panel). The gutter callback re-anchors
    -- on every bar show/hide, so callers must not anchor the scroll frame.
    local function bindSplitScrollGutter(scrollFrame, host)
        local reserve = 0
        local sb = scrollFrame.ScrollBar
        local function applyInset(shown)
            local right = -(reserve + (shown and SPLIT_SCROLL_BAR_INSET or 0))
            scrollFrame:ClearAllPoints()
            scrollFrame:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            scrollFrame:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", right, 0)
        end
        local function barShown()
            return sb and sb:IsShown() and not sb._oneWoWAlwaysHidden
        end
        scrollFrame._oneWoWOnScrollBarShown = applyInset
        applyInset(barShown())
        return function(px)
            reserve = px
            if sb then
                sb:ClearAllPoints()
                sb:SetPoint("TOPRIGHT", host, "TOPRIGHT", -2 - px, 0)
                sb:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -2 - px, 0)
            end
            applyInset(barShown())
        end
    end

    local listScrollFrame = CreateFrame("ScrollFrame", "OneWoWGUI_Split_List" .. uid, listContainer, "UIPanelScrollFrameTemplate")
    listScrollFrame:SetPoint("TOPLEFT", listContainer, "TOPLEFT", 0, 0)
    listScrollFrame:SetPoint("BOTTOMRIGHT", listContainer, "BOTTOMRIGHT", -SPLIT_SCROLL_BAR_INSET, 0)
    listScrollFrame:EnableMouseWheel(true)

    self:ApplyScrollBarStyle(listScrollFrame.ScrollBar, listContainer, -2)
    bindSplitScrollGutter(listScrollFrame, listContainer)

    local listScrollChild = CreateFrame("Frame", "OneWoWGUI_Split_ListContent" .. uid, listScrollFrame)
    listScrollChild:SetHeight(1)
    listScrollFrame:SetScrollChild(listScrollChild)
    listScrollFrame:HookScript("OnSizeChanged", function(_, w)
        listScrollChild:SetWidth(w)
    end)

    local detailPanel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    detailPanel:SetPoint("TOPLEFT", listPanel, "TOPRIGHT", panelGap, 0)
    detailPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 35)
    detailPanel:SetBackdrop(backdrop)
    OneWoW_GUI:BindThemeColor(detailPanel, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(detailPanel, "border", "BORDER_DEFAULT")

    local defaultContainerTopY = hideTitles and -8 or -32

    local detailTitle = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(detailTitle, 12)
    OneWoW_GUI:SafeSetFont(detailTitle, OneWoW_GUI:GetFont(), 12)
    detailTitle:SetPoint("TOPLEFT", detailPanel, "TOPLEFT", 10, -10)
    detailTitle:SetPoint("TOPRIGHT", detailPanel, "TOPRIGHT", -10, -10)
    detailTitle:SetJustifyH("LEFT")
    OneWoW_GUI:BindThemeColor(detailTitle, "text", "ACCENT_PRIMARY")
    if hideTitles then
        detailTitle:Hide()
    end

    local detailContainer = CreateFrame("Frame", nil, detailPanel)
    detailContainer:SetPoint("TOPLEFT", detailPanel, "TOPLEFT", 8, defaultContainerTopY)
    detailContainer:SetPoint("BOTTOMRIGHT", detailPanel, "BOTTOMRIGHT", -8, 8)

    local headerOpts
    local function LayoutDetailHeader(opts)
        if opts ~= nil then
            headerOpts = opts
        end
        opts = headerOpts
        local chromeH = opts and tonumber(opts.height)
        if not chromeH or chromeH <= 0 then
            chromeH = defaultContainerTopY
        else
            chromeH = -chromeH
        end
        detailContainer:ClearAllPoints()
        detailContainer:SetPoint("TOPLEFT", detailPanel, "TOPLEFT", 8, chromeH)
        detailContainer:SetPoint("BOTTOMRIGHT", detailPanel, "BOTTOMRIGHT", -8, 8)
    end

    detailPanel:HookScript("OnSizeChanged", function()
        if headerOpts then
            LayoutDetailHeader()
        end
    end)

    local detailScrollFrame = CreateFrame("ScrollFrame", "OneWoWGUI_Split_Detail" .. uid, detailContainer, "UIPanelScrollFrameTemplate")
    detailScrollFrame:SetPoint("TOPLEFT", detailContainer, "TOPLEFT", 0, 0)
    detailScrollFrame:SetPoint("BOTTOMRIGHT", detailContainer, "BOTTOMRIGHT", -SPLIT_SCROLL_BAR_INSET, 0)
    detailScrollFrame:EnableMouseWheel(true)

    self:ApplyScrollBarStyle(detailScrollFrame.ScrollBar, detailContainer, -2)
    local setDetailRightReserve = bindSplitScrollGutter(detailScrollFrame, detailContainer)

    local detailScrollChild = CreateFrame("Frame", "OneWoWGUI_Split_DetailContent" .. uid, detailScrollFrame)
    detailScrollChild:SetHeight(1)
    detailScrollFrame:SetScrollChild(detailScrollChild)
    detailScrollFrame:HookScript("OnSizeChanged", function(_, w)
        detailScrollChild:SetWidth(w)
    end)

    local leftStatusBar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    leftStatusBar:SetPoint("TOPLEFT", listPanel, "BOTTOMLEFT", 0, -5)
    leftStatusBar:SetPoint("TOPRIGHT", listPanel, "BOTTOMRIGHT", 0, -5)
    leftStatusBar:SetHeight(25)
    leftStatusBar:SetBackdrop(backdrop)
    OneWoW_GUI:BindThemeColor(leftStatusBar, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(leftStatusBar, "border", "BORDER_SUBTLE")

    local leftStatusText = leftStatusBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SetFontBaseSize(leftStatusText, 10)
    OneWoW_GUI:SafeSetFont(leftStatusText, OneWoW_GUI:GetFont(), 10)
    leftStatusText:SetPoint("LEFT", leftStatusBar, "LEFT", 10, 0)
    OneWoW_GUI:BindThemeColor(leftStatusText, "text", "TEXT_SECONDARY")
    leftStatusText:SetText("")

    local rightStatusBar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    rightStatusBar:SetPoint("TOPLEFT", detailPanel, "BOTTOMLEFT", 0, -5)
    rightStatusBar:SetPoint("TOPRIGHT", detailPanel, "BOTTOMRIGHT", 0, -5)
    rightStatusBar:SetHeight(25)
    rightStatusBar:SetBackdrop(backdrop)
    OneWoW_GUI:BindThemeColor(rightStatusBar, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(rightStatusBar, "border", "BORDER_SUBTLE")

    local rightStatusText = rightStatusBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SetFontBaseSize(rightStatusText, 10)
    OneWoW_GUI:SafeSetFont(rightStatusText, OneWoW_GUI:GetFont(), 10)
    rightStatusText:SetPoint("LEFT", rightStatusBar, "LEFT", 10, 0)
    OneWoW_GUI:BindThemeColor(rightStatusText, "text", "TEXT_SECONDARY")
    rightStatusText:SetText("")

    return {
        listPanel = listPanel,
        listTitle = listTitle,
        listScrollFrame = listScrollFrame,
        listScrollChild = listScrollChild,
        UpdateListThumb = noop,
        detailPanel = detailPanel,
        detailTitle = detailTitle,
        LayoutDetailHeader = LayoutDetailHeader,
        detailScrollFrame = detailScrollFrame,
        detailScrollChild = detailScrollChild,
        SetDetailRightReserve = setDetailRightReserve,
        UpdateDetailThumb = noop,
        searchBox = searchBox,
        leftStatusBar = leftStatusBar,
        leftStatusText = leftStatusText,
        rightStatusBar = rightStatusBar,
        rightStatusText = rightStatusText,
    }
end

function OneWoW_GUI:CreateDataTable(parent, options)
    options = options or {}
    local columns = options.columns or {}
    local headerHeight = options.headerHeight or 30
    local rowHeight = options.rowHeight or 32
    local colGap = options.colGap or 4
    local scrollBarWidth = options.scrollBarWidth or 10
    local padding = options.padding or 8
    local minFlexWidth = options.minFlexWidth or 20
    local onSort = options.onSort
    local onHeaderCreate = options.onHeaderCreate

    _dataTableCount = _dataTableCount + 1

    local container = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    container:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    container:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(container, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(container, "border", "BORDER_DEFAULT")

    local inner = CreateFrame("Frame", nil, container)
    inner:SetPoint("TOPLEFT", container, "TOPLEFT", padding, -padding)
    inner:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -padding, padding)

    local headerRow = CreateFrame("Frame", nil, inner, "BackdropTemplate")
    headerRow:SetClipsChildren(true)
    headerRow:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
    headerRow:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, 0)
    headerRow:SetHeight(headerHeight)
    headerRow:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(headerRow, "bg", "BG_TERTIARY")
    OneWoW_GUI:BindThemeColor(headerRow, "border", "BORDER_SUBTLE")

    headerRow.columnButtons = {}
    headerRow.columns = columns

    local state = {
        sortColumn = nil,
        sortAscending = true,
        rows = {},
    }

    -- Public API table (filled below). Deferred layout and OnSizeChanged must call
    -- through this table so callers can wrap UpdateColumnLayout (e.g. virtualizer
    -- rebind) and still receive those callbacks.
    local dataTable = {}

    local function UpdateAllRowCells()
        if not headerRow or not headerRow.columnButtons then return end
        if not state.rows then return end
        for _, row in ipairs(state.rows) do
            if row.cells then
                for i, cell in ipairs(row.cells) do
                    local btn = headerRow.columnButtons[i]
                    if btn and btn.columnWidth and btn.columnX then
                        local width = btn.columnWidth
                        local x = btn.columnX
                        local col = columns[i]
                        cell:ClearAllPoints()
                        if col and col.align == "icon" then
                            cell:SetSize(width, rowHeight)
                            cell:SetPoint("LEFT", row, "LEFT", x, 0)
                        elseif col and col.align == "center" then
                            cell:SetWidth(width - 6)
                            cell:SetPoint("CENTER", row, "LEFT", x + width / 2, 0)
                        elseif col and col.align == "right" then
                            cell:SetWidth(width - 6)
                            cell:SetPoint("RIGHT", row, "LEFT", x + width - 3, 0)
                        else
                            cell:SetWidth(width - 6)
                            cell:SetPoint("LEFT", row, "LEFT", x + 3, 0)
                        end
                    end
                end
            end
        end
    end

    local function UpdateColumnLayout()
        local availableWidth = headerRow:GetWidth() - 10
        if availableWidth <= 0 then return end

        local resolvedWidths = {}
        local fixedWidth = 0
        local flexMinTotal = 0
        local flexWeightTotal = 0
        for i, col in ipairs(columns) do
            if col.fixed then
                local w = col.width or minFlexWidth
                local btn = headerRow.columnButtons[i]
                if btn and btn.text and btn.text.GetStringWidth then
                    local textW = btn.text:GetStringWidth() + 14
                    if textW > w then w = math.ceil(textW) end
                end
                resolvedWidths[i] = w
                fixedWidth = fixedWidth + w
            else
                local minW = col.minWidth or col.width or minFlexWidth
                local weight = col.flexWeight or 1
                if weight < 0 then weight = 0 end
                resolvedWidths[i] = minW
                flexMinTotal = flexMinTotal + minW
                flexWeightTotal = flexWeightTotal + weight
            end
        end

        local totalGaps = (#columns - 1) * colGap
        local remainingWidth = availableWidth - fixedWidth - flexMinTotal - totalGaps
        if remainingWidth < 0 then remainingWidth = 0 end

        if flexWeightTotal > 0 and remainingWidth > 0 then
            for i, col in ipairs(columns) do
                if not col.fixed then
                    local weight = col.flexWeight or 1
                    if weight < 0 then weight = 0 end
                    local extra = math.floor(remainingWidth * (weight / flexWeightTotal))
                    resolvedWidths[i] = resolvedWidths[i] + extra
                end
            end
        end

        local xOffset = 5
        for i, _ in ipairs(columns) do
            local btn = headerRow.columnButtons[i]
            if btn then
                local width = resolvedWidths[i]
                btn:SetWidth(width)
                btn:ClearAllPoints()
                btn:SetPoint("BOTTOMLEFT", headerRow, "BOTTOMLEFT", xOffset, 2)
                btn.columnWidth = width
                btn.columnX = xOffset
                xOffset = xOffset + width + colGap
            end
        end

        UpdateAllRowCells()
    end

    dataTable.UpdateColumnLayout = UpdateColumnLayout

    local function UpdateSortIndicators()
        if not headerRow or not headerRow.columnButtons then return end
        for i, btn in ipairs(headerRow.columnButtons) do
            local col = columns[i]
            if btn.sortArrow then btn.sortArrow:Hide() end
            if col and col.key == state.sortColumn then
                if not btn.sortArrow then
                    btn.sortArrow = btn:CreateTexture(nil, "OVERLAY")
                    btn.sortArrow:SetSize(8, 8)
                    btn.sortArrow:SetPoint("RIGHT", btn, "RIGHT", -3, 0)
                    btn.sortArrow:SetTexture("Interface\\Buttons\\UI-SortArrow")
                end
                btn.sortArrow:Show()
                if state.sortAscending then
                    btn.sortArrow:SetTexCoord(0, 0.5625, 1, 0)
                else
                    btn.sortArrow:SetTexCoord(0, 0.5625, 0, 1)
                end
            end
        end
    end

    -- Factored so SetColumns can rebuild the header buttons for a new column
    -- set at runtime (adaptive columns / view-mode switching), not just at
    -- creation. Returns the button; the caller registers it.
    local function MakeHeaderButton(col, i)
        local btn = CreateFrame("Button", nil, headerRow, "BackdropTemplate")
        btn:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
        OneWoW_GUI:BindThemeColor(btn, "bg", "BG_TERTIARY")
        OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_DEFAULT")
        btn:SetHeight(headerHeight - 4)

        if col.headerIcon then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(col.headerIconSize or 16, col.headerIconSize or 16)
            icon:SetPoint("CENTER")
            if col.headerIconAtlas then
                icon:SetAtlas(col.headerIcon)
            else
                icon:SetTexture(col.headerIcon)
            end
            btn.icon = icon
        else
            local text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            OneWoW_GUI:SetFontBaseSize(text, 10)
            OneWoW_GUI:SafeSetFont(text, OneWoW_GUI:GetFont(), 10)
            text:SetPoint("CENTER")
            text:SetText(col.label or "")
            OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
            btn.text = text
        end

        btn:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
            if btn.text then OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_ACCENT") end
            if col.ttTitle and col.ttDesc then
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(col.ttTitle, 1, 1, 1)
                GameTooltip:AddLine(col.ttDesc, nil, nil, nil, true)
                GameTooltip:Show()
            elseif col.tooltip then
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(col.tooltip, 1, 1, 1)
                GameTooltip:Show()
            end
        end)

        btn:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
            if btn.text then OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_PRIMARY") end
            GameTooltip:Hide()
        end)

        if col.sortable ~= false then
            btn:SetScript("OnClick", function()
                if state.sortColumn == col.key then
                    state.sortAscending = not state.sortAscending
                else
                    state.sortColumn = col.key
                    state.sortAscending = true
                end
                if onSort then
                    onSort(state.sortColumn, state.sortAscending)
                end
                UpdateSortIndicators()
            end)
        end

        if onHeaderCreate then
            onHeaderCreate(btn, col, i)
        end

        return btn
    end

    for i, col in ipairs(columns) do
        tinsert(headerRow.columnButtons, MakeHeaderButton(col, i))
    end

    headerRow:SetScript("OnSizeChanged", function()
        C_Timer.After(0.1, function() dataTable.UpdateColumnLayout() end)
    end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, inner)
    scrollFrame:SetPoint("TOPLEFT", headerRow, "BOTTOMLEFT", 0, -2)
    scrollFrame:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", 0, 0)
    scrollFrame:EnableMouseWheel(true)
    scrollFrame:SetScript("OnMouseWheel", function(myself, delta)
        local current = myself:GetVerticalScroll()
        local maxScroll = myself:GetVerticalScrollRange()
        if delta > 0 then
            myself:SetVerticalScroll(math.max(0, current - 40))
        else
            myself:SetVerticalScroll(math.min(maxScroll, current + 40))
        end
    end)

    local scrollTrack = CreateFrame("Frame", nil, inner, "BackdropTemplate")
    scrollTrack:SetPoint("TOPRIGHT", inner, "TOPRIGHT", -2, 0)
    scrollTrack:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", -2, 0)
    scrollTrack:SetWidth(8)
    scrollTrack:Hide()
    scrollTrack:SetBackdrop(Constants.BACKDROP_SIMPLE)
    OneWoW_GUI:BindThemeColor(scrollTrack, "bg", "BG_TERTIARY")

    local scrollThumb = CreateFrame("Frame", nil, scrollTrack, "BackdropTemplate")
    scrollThumb:SetWidth(6)
    scrollThumb:SetHeight(30)
    scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, 0)
    scrollThumb:SetBackdrop(Constants.BACKDROP_SIMPLE)
    -- Bright theme-derived thumb so it stands out hard from the ACCENT_PRIMARY row selection.
    scrollThumb:SetBackdropColor(OneWoW_GUI:GetScrollThumbColor(false))
    scrollThumb:Hide()

    local function UpdateScrollThumb()
        local maxScroll = scrollFrame:GetVerticalScrollRange()
        local needed = math.floor(maxScroll) > 0
        local wasShown = scrollTrack:IsShown() and true or false
        if not needed then
            scrollThumb:Hide()
            scrollTrack:Hide()
            if wasShown then
                local right = 0
                headerRow:SetPoint("TOPRIGHT", inner, "TOPRIGHT", right, 0)
                scrollFrame:ClearAllPoints()
                scrollFrame:SetPoint("TOPLEFT", headerRow, "BOTTOMLEFT", 0, -2)
                scrollFrame:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", right, 0)
                dataTable.UpdateColumnLayout()
            end
            return
        end
        scrollTrack:Show()
        scrollThumb:Show()
        if not wasShown then
            headerRow:SetPoint("TOPRIGHT", inner, "TOPRIGHT", -scrollBarWidth, 0)
            scrollFrame:ClearAllPoints()
            scrollFrame:SetPoint("TOPLEFT", headerRow, "BOTTOMLEFT", 0, -2)
            scrollFrame:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", -scrollBarWidth, 0)
            dataTable.UpdateColumnLayout()
        end
        local viewHeight = scrollFrame:GetHeight()
        local trackHeight = scrollTrack:GetHeight()
        local thumbHeight = math.max(20, trackHeight * (viewHeight / (viewHeight + maxScroll)))
        local thumbRange = trackHeight - thumbHeight
        local thumbPos = (scrollFrame:GetVerticalScroll() / maxScroll) * thumbRange
        scrollThumb:SetHeight(thumbHeight)
        scrollThumb:ClearAllPoints()
        scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, -thumbPos)
    end

    scrollFrame:SetScript("OnVerticalScroll", function() UpdateScrollThumb() end)
    scrollFrame:SetScript("OnScrollRangeChanged", function() UpdateScrollThumb() end)

    scrollThumb:EnableMouse(true)
    scrollThumb:RegisterForDrag("LeftButton")
    local function OnThumbDragUpdate(myself)
        local curY = select(2, GetCursorPosition()) / myself:GetEffectiveScale()
        local delta = myself.dragStartY - curY
        local trackHeight = scrollTrack:GetHeight()
        local thumbRange = trackHeight - myself:GetHeight()
        if thumbRange > 0 then
            local maxScroll = scrollFrame:GetVerticalScrollRange()
            local newScroll = myself.dragStartScroll + (delta / thumbRange) * maxScroll
            scrollFrame:SetVerticalScroll(math.max(0, math.min(maxScroll, newScroll)))
        end
    end
    -- OnUpdate runs only while the thumb is dragged.
    scrollThumb:SetScript("OnDragStart", function(myself)
        myself.dragStartY = select(2, GetCursorPosition()) / myself:GetEffectiveScale()
        myself.dragStartScroll = scrollFrame:GetVerticalScroll()
        myself:SetScript("OnUpdate", OnThumbDragUpdate)
    end)
    scrollThumb:SetScript("OnDragStop", function(myself)
        myself:SetScript("OnUpdate", nil)
    end)

    local scrollContent = CreateFrame("Frame", nil, scrollFrame)
    scrollContent:SetWidth(scrollFrame:GetWidth())
    scrollContent:SetHeight(400)
    scrollFrame:SetScrollChild(scrollContent)

    scrollFrame:HookScript("OnSizeChanged", function(_, width)
        scrollContent:SetWidth(width)
        UpdateScrollThumb()
    end)

    C_Timer.After(0.2, function() dataTable.UpdateColumnLayout() end)

    dataTable.container = container
    dataTable.inner = inner
    dataTable.headerRow = headerRow
    dataTable.scrollFrame = scrollFrame
    dataTable.scrollContent = scrollContent
    dataTable.scrollTrack = scrollTrack
    dataTable.scrollThumb = scrollThumb
    dataTable.state = state
    dataTable.UpdateSortIndicators = UpdateSortIndicators
    dataTable.UpdateScrollThumb = UpdateScrollThumb

    function dataTable:SetColumns(newColumns)
        columns = newColumns
        headerRow.columns = newColumns
        -- Rebuild the header buttons for the new set: tear down the old ones,
        -- recreate from newColumns (re-running onHeaderCreate), then relayout.
        -- Callers clear and re-add their data rows separately.
        for _, oldBtn in ipairs(headerRow.columnButtons) do
            oldBtn:Hide()
            oldBtn:SetParent(nil)
        end
        wipe(headerRow.columnButtons)
        for i, col in ipairs(columns) do
            tinsert(headerRow.columnButtons, MakeHeaderButton(col, i))
        end
        dataTable.UpdateColumnLayout()
    end

    function dataTable:GetSortState()
        return state.sortColumn, state.sortAscending
    end

    function dataTable:SetSortState(column, ascending)
        state.sortColumn = column
        state.sortAscending = ascending
        UpdateSortIndicators()
    end

    function dataTable:RegisterRow(row)
        tinsert(state.rows, row)
    end

    function dataTable:ClearRows()
        state.rows = {}
    end

    function dataTable:GetColumnLayout()
        local layout = {}
        for i, btn in ipairs(headerRow.columnButtons) do
            layout[i] = { width = btn.columnWidth, x = btn.columnX }
        end
        return layout
    end

    return dataTable
end

function OneWoW_GUI:ClearDataRows(scrollContent)
    if not scrollContent or not scrollContent._dataRows then return end
    for _, row in ipairs(scrollContent._dataRows) do
        if row.expandedFrame then
            row.expandedFrame:Hide()
            row.expandedFrame = nil
        end
        row:Hide()
        row:SetParent(nil)
    end
    wipe(scrollContent._dataRows)
end

function OneWoW_GUI:LayoutDataRows(scrollContent, options)
    if not scrollContent or not scrollContent._dataRows then return end
    options = options or {}
    local rowHeight = options.rowHeight or 32
    local rowGap = options.rowGap or 2
    local topPadding = options.topPadding or 5

    local yOffset = -topPadding
    for _, row in ipairs(scrollContent._dataRows) do
        if row:IsShown() then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOffset)
            row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, yOffset)
            yOffset = yOffset - (rowHeight + rowGap)

            if row.isExpanded and row.expandedFrame and row.expandedFrame:IsShown() then
                row.expandedFrame:ClearAllPoints()
                row.expandedFrame:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -2)
                row.expandedFrame:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -2)
                yOffset = yOffset - (row.expandedFrame:GetHeight() + rowGap)
            end
        end
    end

    local totalHeight = math.abs(yOffset) + 50
    scrollContent:SetHeight(totalHeight)
end

function OneWoW_GUI:CreateDataRow(scrollContent, options)
    options = options or {}
    local rowHeight = options.rowHeight or 32
    local expandedHeight = options.expandedHeight or 160
    local rowGap = options.rowGap or 2
    local expandable = options.expandable ~= false
    local exclusiveExpand = options.exclusiveExpand
    local createDetails = options.createDetails
    local onRowEnter = options.onEnter
    local onRowLeave = options.onLeave

    _dataRowCount = _dataRowCount + 1

    local bgR, bgG, bgB = OneWoW_GUI:GetThemeColor("BG_TERTIARY")
    local hoverR, hoverG, hoverB = OneWoW_GUI:GetThemeColor("BG_HOVER")

    local row = CreateFrame("Frame", nil, scrollContent)
    row:SetHeight(rowHeight)
    row.cells = {}
    row.data = options.data
    row.isExpanded = false

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(row)
    bg:SetColorTexture(bgR, bgG, bgB, 0.6)
    row.bg = bg

    row:EnableMouse(true)

    local expandBtn, expandIcon
    if expandable then
        expandBtn = CreateFrame("Button", nil, row)
        expandBtn:SetSize(25, rowHeight)
        expandIcon = expandBtn:CreateTexture(nil, "ARTWORK")
        expandIcon:SetSize(14, 14)
        expandIcon:SetPoint("CENTER")
        expandIcon:SetAtlas("Gamepad_Rev_Plus_64")
        expandBtn.icon = expandIcon
        tinsert(row.cells, expandBtn)
    end

    local function ToggleExpanded()
        row.isExpanded = not row.isExpanded

        if row.isExpanded then
            -- Accordion mode: only one row open at a time.
            if exclusiveExpand and scrollContent._dataRows then
                for _, otherRow in ipairs(scrollContent._dataRows) do
                    if otherRow ~= row and otherRow.isExpanded and otherRow.Collapse then
                        otherRow:Collapse()
                    end
                end
            end

            if expandIcon then expandIcon:SetAtlas("Gamepad_Rev_Minus_64") end
            if not row.expandedFrame then
                local detBgR, detBgG, detBgB = OneWoW_GUI:GetThemeColor("BG_SECONDARY")

                row.expandedFrame = CreateFrame("Frame", nil, scrollContent)
                row.expandedFrame:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -2)
                row.expandedFrame:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -2)
                row.expandedFrame:SetHeight(expandedHeight)

                local detBg = row.expandedFrame:CreateTexture(nil, "BACKGROUND")
                detBg:SetAllPoints(row.expandedFrame)
                detBg:SetColorTexture(detBgR, detBgG, detBgB, 0.7)
                row.expandedFrame.bg = detBg

                if createDetails then
                    createDetails(row.expandedFrame, row.data, row)
                end
            end
            row.expandedFrame:Show()
        else
            if expandIcon then expandIcon:SetAtlas("Gamepad_Rev_Plus_64") end
            if row.expandedFrame then
                row.expandedFrame:Hide()
            end
        end

        self:LayoutDataRows(scrollContent, {
            rowHeight = rowHeight,
            rowGap = rowGap,
        })
    end

    -- Public expand API. Lets callers programmatically open/close rows
    -- (e.g. auto-expanding the first row of a tab on initial render to hint
    -- that more data lives behind the +). All three call into the same
    -- ToggleExpanded path used by the button click and OnMouseDown handlers.
    function row:Toggle()
        if not expandable then return end
        ToggleExpanded()
    end

    function row:Expand()
        if not expandable or row.isExpanded then return end
        ToggleExpanded()
    end

    function row:Collapse()
        if not expandable or not row.isExpanded then return end
        ToggleExpanded()
    end

    -- Re-render an already-open row's detail content in place (e.g. when a
    -- modifier key changes what the detail builder wants to show), then reflow
    -- the rows below to match the new height.
    function row:RefreshDetails()
        if not row.expandedFrame or not row.isExpanded then return end
        if createDetails then
            createDetails(row.expandedFrame, row.data, row)
        end
        OneWoW_GUI:LayoutDataRows(scrollContent, {
            rowHeight = rowHeight,
            rowGap = rowGap,
        })
    end

    if expandable and expandBtn then
        expandBtn:SetScript("OnClick", ToggleExpanded)
    end

    row:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" and expandable then
            ToggleExpanded()
        end
    end)

    row:SetScript("OnEnter", function(myself)
        myself.bg:SetColorTexture(hoverR, hoverG, hoverB, 0.8)
        if onRowEnter then onRowEnter(myself) end
    end)

    row:SetScript("OnLeave", function(myself)
        myself.bg:SetColorTexture(bgR, bgG, bgB, 0.6)
        if onRowLeave then onRowLeave(myself) end
    end)

    if not scrollContent._dataRows then
        scrollContent._dataRows = {}
    end
    tinsert(scrollContent._dataRows, row)

    return row, expandBtn, expandIcon
end

function OneWoW_GUI:CreateOverviewPanel(parent, options)
    options = options or {}
    local title = options.title
    local hasTitle = type(title) == "string" and title ~= ""
    local height = options.height or 110
    -- Reclaim the title row when callers omit a redundant section label.
    if not hasTitle then
        height = height - 22
    end
    local stats = options.stats or {}
    local numCols = options.columns or 5

    local numRows = math.ceil(#stats / numCols)

    local fontOffset = OneWoW_GUI:GetFontSizeOffset() or 0
    local extraHeight = math.max(0, fontOffset) * 8
    local totalHeight = height + extraHeight

    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -5)
    panel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -5, -5)
    panel:SetHeight(totalHeight)
    panel._baseHeight = height

    local titleFS
    if hasTitle then
        titleFS = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        OneWoW_GUI:SetFontBaseSize(titleFS, 12)
        OneWoW_GUI:SafeSetFont(titleFS, OneWoW_GUI:GetFont(), 12)
        titleFS:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -6)
        titleFS:SetText(title)
        OneWoW_GUI:BindThemeColor(titleFS, "text", "ACCENT_PRIMARY")
    end

    local statsContainer = CreateFrame("Frame", nil, panel)
    if titleFS then
        statsContainer:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -8)
    else
        statsContainer:SetPoint("TOPLEFT", panel, "TOPLEFT", 10, -8)
    end
    statsContainer:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -10, 6)

    local statBoxes = {}

    for i = 1, #stats do
        local stat = stats[i]

        local statBox = CreateFrame("Frame", nil, statsContainer, "BackdropTemplate")
        OneWoW_GUI:ApplyRoundChrome(statBox, nil, "panel")
        OneWoW_GUI:BindThemeColor(statBox, "bg", "BG_TERTIARY")

        local label = statBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        OneWoW_GUI:SetFontBaseSize(label, 10)
        OneWoW_GUI:SafeSetFont(label, OneWoW_GUI:GetFont(), 10)
        label:SetPoint("TOPLEFT", statBox, "TOPLEFT", 8, -6)
        label:SetPoint("TOPRIGHT", statBox, "TOPRIGHT", -8, -6)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(false)
        label:SetText(stat.label or "")
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")

        local value = statBox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        OneWoW_GUI:SetFontBaseSize(value, 16)
        OneWoW_GUI:SafeSetFont(value, OneWoW_GUI:GetFont(), 16)
        value:SetPoint("BOTTOMLEFT", statBox, "BOTTOMLEFT", 8, 6)
        value:SetPoint("BOTTOMRIGHT", statBox, "BOTTOMRIGHT", -8, 6)
        value:SetJustifyH("LEFT")
        value:SetWordWrap(false)
        value:SetText(stat.value or "0")
        OneWoW_GUI:BindThemeColor(value, "text", "TEXT_PRIMARY")

        statBox.label = label
        statBox.value = value

        statBox:EnableMouse(true)
        statBox:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetText(stat.ttTitle or "", 1, 1, 1)
            GameTooltip:AddLine(stat.ttDesc or "", nil, nil, nil, true)
            if myself.extraTooltipLines and #myself.extraTooltipLines > 0 then
                GameTooltip:AddLine(" ")
                for _, line in ipairs(myself.extraTooltipLines) do
                    GameTooltip:AddLine(line.text, line.r or 0.8, line.g or 0.8, line.b or 0.8, line.wrap)
                end
            end
            GameTooltip:Show()
        end)
        statBox:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
            GameTooltip:Hide()
        end)

        tinsert(statBoxes, statBox)
    end

    statsContainer:SetScript("OnSizeChanged", function(myself, width, containerHeight)
        local boxWidth = (width - (numCols + 1) * 3) / numCols
        local boxHeight = (containerHeight - (numRows + 1) * 3) / numRows

        for i, box in ipairs(statBoxes) do
            local r = math.ceil(i / numCols)
            local c = ((i - 1) % numCols) + 1

            local x = 3 + (c - 1) * (boxWidth + 3)
            local y = -3 - (r - 1) * (boxHeight + 3)

            box:SetSize(boxWidth, boxHeight)
            box:ClearAllPoints()
            box:SetPoint("TOPLEFT", myself, "TOPLEFT", x, y)
        end
    end)

    local function ApplyOverviewHeight()
        local offset = OneWoW_GUI:GetFontSizeOffset() or 0
        panel:SetHeight(panel._baseHeight + math.max(0, offset) * 8)
    end
    OneWoW_GUI:RegisterFontRoot(panel, ApplyOverviewHeight)

    return {
        panel = panel,
        title = titleFS,
        statsContainer = statsContainer,
        statBoxes = statBoxes,
    }
end

function OneWoW_GUI:CreateStatusBar(parent, anchorFrame, options)
    options = options or {}
    local anchorPoint = options.anchorPoint or "BELOW"
    local initialText = options.text or ""

    local statusBar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    if anchorPoint == "BOTTOM" then
        statusBar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 5, 5)
        statusBar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -5, 5)
    else
        statusBar:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -5)
        statusBar:SetPoint("TOPRIGHT", anchorFrame, "BOTTOMRIGHT", 0, -5)
    end
    statusBar:SetHeight(25)
    statusBar:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(statusBar, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(statusBar, "border", "BORDER_SUBTLE")

    local statusText = statusBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    OneWoW_GUI:SafeSetFont(statusText, OneWoW_GUI:GetFont(), 10)
    statusText:SetPoint("LEFT", statusBar, "LEFT", 10, 0)
    statusText:SetText(initialText)
    OneWoW_GUI:BindThemeColor(statusText, "text", "TEXT_SECONDARY")

    return {
        bar = statusBar,
        text = statusText,
    }
end

function OneWoW_GUI:CreateRosterPanel(parent, anchorFrame)
    local rosterPanel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    rosterPanel:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -8)
    rosterPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -5, 30)
    rosterPanel:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(rosterPanel, "bg", "BG_PRIMARY")
    OneWoW_GUI:BindThemeColor(rosterPanel, "border", "BORDER_DEFAULT")

    return rosterPanel
end

function OneWoW_GUI:CreateExpandedPanelGrid(ef, options)
    options = options or {}
    local gap = options.gap or 8
    local inset = options.inset or 4
    local lineHeight = options.lineHeight or 14
    local minRows = options.minRows or 5
    local maxRows = options.maxRows or 50

    -- Release panels from a previous render so re-rendering the same expand
    -- frame (e.g. a SHIFT toggle) does not stack new panels on top of old ones.
    local oldPanels = ef._gridPanels
    if oldPanels then
        for _, p in ipairs(oldPanels) do
            p:Hide()
            p:ClearAllPoints()
            p:SetParent(nil)
        end
    end

    local panels = {}
    ef._gridPanels = panels

    local grid = {
        ef = ef,
        panels = panels,
    }

    function grid:AddPanel(title)
        local p = CreateFrame("Frame", nil, ef, "BackdropTemplate")
        p:SetPoint("TOPLEFT", ef, "TOPLEFT", inset, -inset)
        p:SetPoint("BOTTOMLEFT", ef, "BOTTOMLEFT", inset, inset)
        p:SetWidth(100)
        p:SetBackdrop(Constants.BACKDROP_INNER_NO_INSETS)
        OneWoW_GUI:BindThemeColor(p, "bg", "BG_TERTIARY")
        OneWoW_GUI:BindThemeColor(p, "border", "BORDER_SUBTLE")
        local titleFS = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        OneWoW_GUI:SafeSetFont(titleFS, OneWoW_GUI:GetFont(), 10)
        titleFS:SetPoint("TOPLEFT", p, "TOPLEFT", 6, -5)
        titleFS:SetText(title)
        OneWoW_GUI:BindThemeColor(titleFS, "text", "ACCENT_PRIMARY")
        p.titleFS = titleFS
        p.dy = -18
        tinsert(panels, p)
        return p
    end

    function grid:AddLine(panel, a1, a2, a3)
        local text, color
        if type(a2) == "string" then
            text = a1 .. " " .. a2
            color = a3
        else
            text = a1
            color = a2
        end

        local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        OneWoW_GUI:SafeSetFont(fs, OneWoW_GUI:GetFont(), 10)
        fs:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, panel.dy)
        fs:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, panel.dy)
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        if color then
            if type(color) == "table" then
                fs:SetTextColor(unpack(color))
            else
                fs:SetTextColor(color)
            end
        else
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        end
        panel.dy = panel.dy - lineHeight
        return fs
    end

    function grid:Finish()
        local maxLines = 0
        for _, p in ipairs(panels) do
            local lineCount = math.floor((math.abs(p.dy) - 18) / lineHeight) + 1
            if lineCount > maxLines then maxLines = lineCount end
        end
        local clampedLines = math.max(minRows, math.min(maxRows, maxLines))
        local dynamicHeight = 18 + (clampedLines * lineHeight) + 12
        ef:SetHeight(dynamicHeight)

        local function LayoutPanels()
            local w = ef:GetWidth()
            if w <= 10 then return end
            local numPanels = #panels
            if numPanels == 0 then return end
            local panelWidth = (w - gap * (numPanels + 1)) / numPanels
            for i, p in ipairs(panels) do
                p:ClearAllPoints()
                local xOff = gap + (i - 1) * (panelWidth + gap)
                p:SetPoint("TOPLEFT", ef, "TOPLEFT", xOff, -inset)
                p:SetPoint("BOTTOMLEFT", ef, "BOTTOMLEFT", xOff, inset)
                p:SetWidth(panelWidth)
            end
        end

        ef:SetScript("OnSizeChanged", function() LayoutPanels() end)
        C_Timer.After(0.05, function() LayoutPanels() end)

        return dynamicHeight
    end

    return grid
end
