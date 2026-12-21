-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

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

-- Hidden parent for retired data-table widgets. Never SetParent(nil): orphaned
-- rows and headers float on UIParent and look like they "left" the table.
local retiredWidgetSink

local function RetireWidget(frame)
    if not frame then
        return
    end
    OneWoW_GUI:UnregisterFontRoot(frame)
    OneWoW_GUI:UnbindThemeSubtree(frame)
    frame:Hide()
    frame:ClearAllPoints()
    if not retiredWidgetSink then
        retiredWidgetSink = CreateFrame("Frame", nil, UIParent)
        retiredWidgetSink:Hide()
    end
    frame:SetParent(retiredWidgetSink)
end

--- Park a frame under a hidden sink. Prefer this over SetParent(nil), which
--- leaves widgets floating on screen when the hub window moves.
---@param frame Frame|nil
function OneWoW_GUI:RetireFrame(frame)
    RetireWidget(frame)
end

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
    }
    local titleBar = self:CreateTitleBar(frame, titleBarOpts)
    result.titleBar = titleBar

    if movable then
        self:BindWindowDrag(frame, { handles = { frame, titleBar } })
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
        if OneWoW_GUI._uiTestPreview then
            OneWoW_GUI:DisarmPreviewPopup(self)
        end
    end)

    frame:Hide()
    self:NoteBuiltWidget("dialogs", title, nil, function()
        frame:Show()
        frame:Raise()
    end)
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
        OneWoW_GUI:RetireFrame(fs)
        return h
    end

    -- SafeSetFont adds the player's font-size offset, so the largest setting
    -- can make this dialog taller than the screen. Cap it and scroll the
    -- message; the checkbox and buttons stay on screen. A frame name still
    -- registers Escape via UISpecialFrames.
    local layout
    self._suppressUITest = true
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
    self._suppressUITest = false
    self:NoteBuiltWidget("confirmations", headingText, nil, function()
        result.frame:Show()
        result.frame:Raise()
    end)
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

local _renameDialog
local _renameBox
local _renameHint

local function TrimText(text)
    return (text or ""):match("^%s*(.-)%s*$") or ""
end

--- Ask for a data-table header name. Empty text clears a custom name.
---@param current string
---@param onAccept fun(text: string)
function OneWoW_GUI:ShowColumnRenameDialog(current, onAccept)
    local L = OneWoW.Locale:GetTable("shared")
    if not _renameDialog then
        _renameDialog = self:CreateDialog({
            name = "OneWoW_GUI_ColumnRename",
            title = L["RENAME"],
            width = 380,
            height = 156,
            movable = false,
            escClose = true,
            buttons = {
                {
                    text = OKAY,
                    onClick = function(frame)
                        local text = TrimText(_renameBox:GetText())
                        frame:Hide()
                        if _renameDialog._onAccept then
                            _renameDialog._onAccept(text)
                        end
                    end,
                },
                { text = CANCEL, onClick = function(frame) frame:Hide() end },
            },
        })
        _renameHint = self:CreateFS(_renameDialog.contentFrame, 12)
        _renameHint:SetPoint("TOPLEFT", _renameDialog.contentFrame, "TOPLEFT", 15, -12)
        _renameHint:SetPoint("TOPRIGHT", _renameDialog.contentFrame, "TOPRIGHT", -15, -12)
        _renameHint:SetJustifyH("LEFT")
        _renameHint:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(_renameHint, "text", "TEXT_SECONDARY")
        _renameBox = self:CreateEditBox(_renameDialog.contentFrame, { height = 24 })
        _renameBox:SetPoint("TOPLEFT", _renameDialog.contentFrame, "TOPLEFT", 15, -48)
        _renameBox:SetPoint("TOPRIGHT", _renameDialog.contentFrame, "TOPRIGHT", -15, -48)
        _renameBox:SetAutoFocus(false)
        _renameBox:SetScript("OnEnterPressed", function(myself)
            myself:ClearFocus()
            local text = TrimText(myself:GetText())
            _renameDialog.frame:Hide()
            if _renameDialog._onAccept then
                _renameDialog._onAccept(text)
            end
        end)
        _renameBox:SetScript("OnEscapePressed", function(myself)
            myself:ClearFocus()
            _renameDialog.frame:Hide()
        end)
    end
    if _renameDialog.titleBar and _renameDialog.titleBar._titleText then
        _renameDialog.titleBar._titleText:SetText(L["RENAME"])
    end
    _renameHint:SetText(L["COL_RENAME_HINT"])
    _renameDialog._onAccept = onAccept
    _renameBox:SetText(current or "")
    _renameDialog.frame:Show()
    _renameBox:SetFocus()
    _renameBox:HighlightText()
end

local _dataColumnMenu

--- Right-click menu for a data-table header. Rename and reset live here.
--- buildEntries(column, menu) may prepend the table's own rows.
---@param anchor Frame
---@param options table tableId, column, buildEntries, onChanged, onResetColumns
function OneWoW_GUI:ShowDataColumnMenu(anchor, options)
    options = options or {}
    local L = OneWoW.Locale:GetTable("shared")
    if not _dataColumnMenu then
        _dataColumnMenu = self:CreateTreeMenu()
    end
    local menu = _dataColumnMenu
    local column = options.column or {}
    local tableId = options.tableId
    local parts = {}
    if options.buildEntries then
        parts = options.buildEntries(column, menu) or {}
    end
    local function Refresh()
        if options.onChanged then
            options.onChanged()
        end
    end
    local shownText = anchor.text and anchor.text:GetText() or ""
    local columnName = shownText
    if columnName == "" then
        columnName = column.ttTitle or column.label or ""
    end
    local renameText = shownText
    if renameText == "" and tableId and column.key then
        renameText = OneWoW_GUI:ColumnTitle(tableId, column.key) or column.ttTitle or column.label or ""
    end
    local entries = {}
    local function Add(entry)
        entries[#entries + 1] = entry
    end
    if columnName ~= "" then
        Add({ kind = "title", label = columnName })
    end
    if parts.lead then
        for i = 1, #parts.lead do
            Add(parts.lead[i])
        end
    end
    if renameText ~= "" and tableId and column.key and column.key ~= "expand" then
        Add({
            label = L["RENAME"],
            action = function()
                local current = OneWoW_GUI:ColumnTitle(tableId, column.key) or renameText
                OneWoW_GUI:ShowColumnRenameDialog(current, function(text)
                    OneWoW_GUI:SetColumnTitle(tableId, column.key, text)
                    Refresh()
                end)
            end,
        })
    end
    if parts.remove then
        Add({
            label = REMOVE,
            action = parts.remove,
        })
    end
    if parts.change or parts.add then
        Add({ kind = "divider" })
        if parts.change then
            Add(parts.change)
        end
        if parts.add then
            Add(parts.add)
        end
    end
    if tableId then
        Add({ kind = "divider" })
        local tabName = options.tabName or ""
        local resetTab = tabName ~= "" and string.format(L["COL_RESET_ALL"], tabName) or L["COL_RESET_ALL"]
        Add({
            label = resetTab,
            action = function()
                local dialog = OneWoW_GUI:CreateConfirmDialog({
                    title = resetTab,
                    message = L["COL_RESET_ALL_CONFIRM"],
                    buttons = {
                        {
                            text = RESET,
                            onClick = function(frame)
                                frame:Hide()
                                OneWoW_GUI:ResetColumnTitles(tableId)
                                if options.onResetColumns then
                                    options.onResetColumns()
                                end
                                Refresh()
                            end,
                        },
                        { text = CANCEL, onClick = function(frame) frame:Hide() end },
                    },
                })
                dialog.frame:Show()
            end,
        })
    end
    GameTooltip:Hide()
    menu:Show(anchor, entries, false)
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
    local edge = options.edge
    if edge == nil then
        edge = OneWoW_GUI:GetSpacing("SM")
    end
    if options.place ~= false then
        scrollFrame:SetPoint("TOPLEFT", edge, -edge)
        scrollFrame:SetPoint("BOTTOMRIGHT", -edge, edge)
    end

    -- Bar sits on the right edge of the scroll. Content width does not change
    -- when the bar shows, so the page stays where a page with no bar sits.
    self:ApplyScrollBarStyle(scrollFrame.ScrollBar, scrollFrame, 0)

    local contentName = name and (name .. "Content") or nil
    local content = CreateFrame("Frame", contentName, scrollFrame)
    content:SetHeight(1)
    scrollFrame:SetScrollChild(content)

    if width then
        content:SetWidth(width)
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
        local function syncLayoutInset()
            layout:ClearAllPoints()
            layout:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
            layout:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -layoutRightInset, 0)
        end
        scrollFrame:HookScript("OnSizeChanged", syncOuterFullWidth)
        scrollFrame:HookScript("OnShow", syncOuterFullWidth)
        syncOuterFullWidth()
        syncLayoutInset()
        return scrollFrame, layout
    end

    local function syncScrollChildWidth()
        local w = scrollFrame:GetWidth()
        content:SetWidth(math.max(1, w))
    end
    scrollFrame._oneWoWOnScrollBarShown = function()
        syncScrollChildWidth()
    end
    scrollFrame:HookScript("OnSizeChanged", syncScrollChildWidth)
    scrollFrame:HookScript("OnShow", syncScrollChildWidth)
    syncScrollChildWidth()

    return scrollFrame, content
end

-- Pooled rows can move between pinned windows. Resolve their current panel
-- when the pointer crosses them, not when the row was first allocated.
local function PinEnter(region)
    region._pinControls:ShowForOwner()
end

local function PinLeave(region)
    region._pinControls:CheckLeave()
end

--- Hover controls for an independently movable, resizable pinned window.
--- The caller owns the settings and any controls added after the common ones.
---@param owner Frame
---@param options table
---@return Frame panel
function OneWoW_GUI:CreatePinControls(owner, options)
    local L = OneWoW.Locale:GetTable("shared")
    local keys = options.keys or {}
    local moveKey = keys.lockMove or "lockMove"
    local resizeKey = keys.lockResize or "lockResize"
    local scrollKey = keys.hideScrollBar or "hideScrollBar"
    local alphaKey = keys.opacity or "opacity"
    local settings = options.getSettings
    local grip = options.resizeGrip
    local panel = self:CreateFrame(owner, {
        backdrop = Constants.BACKDROP_SOFT, shadow = true, height = 1,
    })
    panel:SetFrameLevel(owner:GetFrameLevel() + 12)
    panel:EnableMouse(true)
    panel:Hide()
    local controls = {}
    local sizing, pendingLeave, hovered = false, false, false

    function panel:Watch(region)
        if not region._pinControls then
            region:HookScript("OnEnter", PinEnter)
            region:HookScript("OnLeave", PinLeave)
        end
        region._pinControls = self
    end

    function panel:AddControl(control)
        tinsert(controls, control)
        self:Watch(control)
        return control
    end

    function panel:AddCheckbox(spec)
        spec.wrap = true
        return self:AddControl(OneWoW_GUI:CreateCheckbox(self, spec))
    end

    function panel:ApplyLocks()
        local data = settings()
        local resize = not options.isCollapsed() and not data[resizeKey]
        owner:SetMovable(not data[moveKey])
        owner:SetResizable(resize)
        grip:SetShown(resize)
        if options.isCollapsed() then self:Hide() end
    end

    local function ApplyScroll(hidden)
        for _, scroll in ipairs(options.scrollFrames) do
            OneWoW_GUI:SetScrollBarAlwaysHidden(scroll, hidden)
        end
    end

    local data = settings()
    local hidden = data[scrollKey]
    if hidden == nil then hidden = options.hideScrollBarByDefault == true end
    local slider = self:CreateSlider(panel, {
        minVal = 0.1, maxVal = 1, step = 0.05, currentVal = data[alphaKey] or options.defaultOpacity,
        fmt = "%.2f",
        onChange = function(value)
            settings()[alphaKey] = value
            options.onOpacity(value, panel)
        end,
    })
    panel:Watch(slider.slider)
    panel:AddCheckbox({
        label = L["LOCK_MOVE"], checked = data[moveKey],
        onClick = function(cb)
            settings()[moveKey] = cb:GetChecked()
            panel:ApplyLocks()
        end,
    })
    panel:AddCheckbox({
        label = L["LOCK_RESIZE"], checked = data[resizeKey],
        onClick = function(cb)
            settings()[resizeKey] = cb:GetChecked()
            panel:ApplyLocks()
        end,
    })
    panel:AddCheckbox({
        label = L["HIDE_SCROLLBAR"], checked = hidden,
        onClick = function(cb)
            local hide = cb:GetChecked() and true or false
            settings()[scrollKey] = hide
            ApplyScroll(hide)
        end,
    })

    local pad, gap = self:GetSpacing("SM"), self:GetSpacing("XS")
    slider:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -pad)
    slider:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -pad, -pad)
    function panel:Relayout()
        local width = owner:GetWidth() - 2 * pad
        local x, y, rowH = 0, pad + slider:GetHeight() + gap, 0
        for _, control in ipairs(controls) do
            if control:IsShown() then
                local w, h = control:GetWidth(), control:GetHeight()
                local offset = 0
                if control.SetLabelWidth then
                    control:SetLabelWidth(math.max(20, width - w - control._labelGap))
                    local measured = math.min(width, control:GetMeasuredWidth())
                    local height = control:GetMeasuredHeight()
                    offset = (height - h) / 2
                    control:SetHitRectInsets(0, w - measured, -offset, -offset)
                    w, h = measured, height
                end
                if x > 0 and x + w > width then
                    x, y, rowH = 0, y + rowH + gap, 0
                end
                control:ClearAllPoints()
                control:SetPoint("TOPLEFT", panel, "TOPLEFT", pad + x, -y - offset)
                x, rowH = x + w + pad, math.max(rowH, h)
            end
        end
        local height = y + rowH + pad
        self:SetHeight(height)
        local bottom = owner:GetBottom()
        local top = owner:GetTop()
        local _, screenH = OneWoW_GUI:GetWindowScreenSize(owner)
        local above = not OneWoW.Restriction.IsSecretValue(bottom) and not OneWoW.Restriction.IsSecretValue(top)
            and bottom and top and bottom < height and screenH - top > bottom
        local space = above and (screenH - top) or bottom
        local inset = 0
        if not OneWoW.Restriction.IsSecretValue(space) and space then
            inset = math.max(0, height - space)
        end
        self:ClearAllPoints()
        local edge, anchor = above and "BOTTOM" or "TOP", above and "TOP" or "BOTTOM"
        self:SetPoint(edge .. "LEFT", owner, anchor .. "LEFT", 0, above and -inset or inset)
        self:SetPoint(edge .. "RIGHT", owner, anchor .. "RIGHT", 0, above and -inset or inset)
    end

    function panel:ShowForOwner()
        if self:IsShown() or sizing or options.isCollapsed() or OneWoW_GUI:IsWindowDragging(owner) then return end
        hovered = true
        if options.onHover then options.onHover(true) end
        self:Relayout()
        self:Show()
    end

    local function CheckPointer()
        pendingLeave = false
        if panel:IsShown() and not owner:IsMouseOver() and not panel:IsMouseOver() then
            panel:Hide()
        end
    end

    function panel:CheckLeave()
        if pendingLeave or not self:IsShown() then return end
        pendingLeave = true
        C_Timer.After(0.05, CheckPointer)
    end

    local function EndHover()
        if not hovered or sizing then return end
        hovered = false
        if options.onHover then options.onHover(false) end
    end
    panel:SetScript("OnHide", EndHover)
    owner:HookScript("OnHide", function()
        sizing = false
        panel:Hide()
        EndHover()
    end)
    grip._onResizeStart = function()
        sizing = true
        panel:Hide()
    end
    grip._onResizeStop = function()
        sizing = false
        EndHover()
    end
    panel:Watch(owner)
    panel:Watch(options.titleBar)
    panel:Watch(options.titleBar._closeBtn)
    if options.titleBar._collapseBtn then panel:Watch(options.titleBar._collapseBtn) end
    if options.titleBar._iconHit then panel:Watch(options.titleBar._iconHit) end
    if options.titleBar._dock then panel:Watch(options.titleBar._dock) end
    if options.titleBar._actionButton then panel:Watch(options.titleBar._actionButton) end
    panel:Watch(grip)
    panel:Watch(panel)
    for _, scroll in ipairs(options.scrollFrames) do
        panel:Watch(scroll)
        panel:Watch(scroll.ScrollBar)
    end
    self:AddFontReflow(panel, function()
        if panel:IsShown() then panel:Relayout() end
    end)
    panel:ApplyLocks()
    ApplyScroll(hidden)
    return panel
end

local PIN_MIN_ICON = Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-min.png"
local PIN_MAX_ICON = Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-max.png"
local PIN_CLICK_SLOP = 8
local PIN_DOUBLE_CLICK = 0.4

--- Title-bar minimize / restore. Same size, hover, and inset as Close.
---@param titleBar Frame
---@param options {onClick:fun(), isCollapsed:fun():boolean, anchor?:Frame}
---@return Button
function OneWoW_GUI:CreatePinCollapseButton(titleBar, options)
    local btn = CreateFrame("Button", nil, titleBar)
    btn:SetSize(26, 26)
    btn:SetPoint("RIGHT", options.anchor or titleBar._closeBtn, "LEFT", -self:GetSpacing("XS"), 0)
    btn:SetFrameLevel(titleBar:GetFrameLevel() + 5)
    btn._titleBarIcon = true
    local bg = self:PaintStandardBox(btn, "BTN_NORMAL", 1, "BACKGROUND", -5)
    bg:SetShown(false)
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("CENTER")
    icon:SetSize(16, 16)
    btn._icon = icon
    self:BindThemeColor(icon, "vertex", "TEXT_MUTED")
    function btn:SetCollapsed(collapsed)
        icon:SetTexture(collapsed and PIN_MAX_ICON or PIN_MIN_ICON)
    end
    btn:SetCollapsed(options.isCollapsed())
    btn:SetScript("OnEnter", function(myself)
        bg:SetShown(true)
        OneWoW_GUI:BindThemeColor(icon, "vertex", "TEXT_PRIMARY")
        GameTooltip:SetOwner(myself, "ANCHOR_BOTTOM")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(options.isCollapsed() and CONTEXT_ACTION_LABEL_EXPAND or MINIMIZE, r, g, b)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        bg:SetShown(false)
        OneWoW_GUI:BindThemeColor(icon, "vertex", "TEXT_MUTED")
        GameTooltip:Hide()
    end)
    btn:SetScript("OnClick", options.onClick)
    titleBar._collapseBtn = btn
    titleBar:Relayout()
    return btn
end

--- Collapsed pin height is the title bar plus the 1px window inset above and below.
---@param pin Frame
---@return number
function OneWoW_GUI:GetCollapsedPinHeight(pin)
    local height = pin.titleBar:GetHeight()
    if not height or height < 1 then
        height = Constants.GUI.TITLEBAR_HEIGHT
    end
    return height + 2
end

--- Double-click or Shift-click the title bar to collapse or expand.
--- A press that moves past the click slop is a drag, not a click.
---@param titleBar Frame
---@param toggle fun()
function OneWoW_GUI:BindPinTitleCollapse(titleBar, toggle)
    local pressed, lastClick, downX, downY
    local function Cancel()
        pressed, lastClick = false, nil
    end
    titleBar:HookScript("OnHide", Cancel)
    titleBar:HookScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then
            pressed = true
            downX, downY = GetCursorPosition()
        else
            Cancel()
        end
    end)
    titleBar:HookScript("OnMouseUp", function(_, button)
        if button ~= "LeftButton" or not pressed then return end
        pressed = false
        local x, y = GetCursorPosition()
        local dx, dy = x - downX, y - downY
        if dx * dx + dy * dy > PIN_CLICK_SLOP * PIN_CLICK_SLOP then
            lastClick = nil
            return
        end
        local now = GetTime()
        if IsShiftKeyDown() or (lastClick and now - lastClick < PIN_DOUBLE_CLICK) then
            lastClick = nil
            toggle()
        else
            lastClick = now
        end
    end)
end

-- One inset per surface. Tabs, scroll children and full-width cards fill the host.
local SETTINGS_PAGE_GAP = 10

function OneWoW_GUI:SettingsPageGap()
    return SETTINGS_PAGE_GAP
end

--- Inset the page once, before building its tabs or scrolls. A docked close
--- button can shorten the tab strip without changing the page's right edge.
---@param parent Frame
---@param options table|nil titleBar, tabs, below (existing header), topGap, bottomInset
---@return Frame host
function OneWoW_GUI:CreatePageHost(parent, options)
    options = options or {}
    local gap = SETTINGS_PAGE_GAP
    local bounds = options.titleBar or parent
    local edge = options.titleBar and "BOTTOM" or "TOP"
    local topGap = options.topGap or gap
    local tabs = options.tabs
    if tabs then
        tabs:SetPoint("TOPLEFT", bounds, edge .. "LEFT", gap, -topGap)
        tabs:SetPoint("TOPRIGHT", bounds, edge .. "RIGHT", -gap, -topGap)
    end

    local host = self:CreateLayoutFrame(parent)
    local above = tabs or options.below
    host:SetPoint("TOP", above or bounds, above and "BOTTOM" or edge, 0, -topGap)
    host:SetPoint("LEFT", bounds, "LEFT", gap, 0)
    host:SetPoint("RIGHT", bounds, "RIGHT", -gap, 0)
    host:SetPoint("BOTTOM", parent, "BOTTOM", 0, options.bottomInset or gap)
    return host
end

--- Scroll body inside an already inset page host. Never add a second margin.
---@param parent Frame
---@param name string|nil
---@return ScrollFrame scroll
---@return Frame content
function OneWoW_GUI:CreateSettingsPage(parent, name)
    local scroll, content = self:CreateScrollFrame(parent, { name = name, edge = 0 })
    content._oneWoWSettingsPage = true
    return scroll, content
end

--- Stack full-width settings bubbles. Each card supplies Measure() -> height.
---@param content Frame
---@param cards Frame[]
function OneWoW_GUI:LayoutSettingsCards(content, cards)
    content._settingsCards = cards
    if not content._settingsCardsFont then
        content._settingsCardsFont = true
        self:AddFontReflow(content, function()
            if content._settingsCards then
                OneWoW_GUI:LayoutSettingsCards(content, content._settingsCards)
            end
        end)
    end
    local gap = SETTINGS_PAGE_GAP
    local y = 0
    for i = 1, #cards do
        local card = cards[i]
        card:ClearAllPoints()
        card:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        card:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, y)
        local h = card.Measure and card:Measure() or 48
        if not h or h < 48 then h = 48 end
        card:SetHeight(h)
        y = y - h
        if i < #cards then y = y - gap end
    end
    content:SetHeight(math.max(1, -y))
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
            return (width - gap * (count - 1)) / count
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
                    -- Cards that measure themselves snap back to that height.
                    -- Forcing the row height on them retriggers layout until the
                    -- client locks. Home cards do not measure themselves.
                    if rowH > 0 and type(card._relayout) ~= "function" then
                        card:SetHeight(rowH)
                    end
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
    self:AddFontReflow(grid, function()
        grid:Layout()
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
    OneWoW_GUI:ApplyRoundChrome(listPanel, backdrop)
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
            onTextChanged = options.onTextChanged,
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

    -- Returns a setter for a right-edge reserve (px kept free of the scroll
    -- area and its bar, e.g. a docked side panel). The gutter callback re-anchors
    -- on every bar show/hide, so callers must not anchor the scroll frame.
    local function bindSplitScrollGutter(scrollFrame, host)
        local reserve = 0
        local sb = scrollFrame.ScrollBar
        local function applyInset()
            scrollFrame:ClearAllPoints()
            scrollFrame:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
            scrollFrame:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -reserve, 0)
        end
        scrollFrame._oneWoWOnScrollBarShown = applyInset
        applyInset()
        return function(px)
            reserve = px
            if sb then
                sb:ClearAllPoints()
                sb:SetPoint("TOPRIGHT", host, "TOPRIGHT", -2 - px, 0)
                sb:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -2 - px, 0)
            end
            applyInset()
        end
    end

    local listScrollFrame = CreateFrame("ScrollFrame", "OneWoWGUI_Split_List" .. uid, listContainer, "UIPanelScrollFrameTemplate")
    listScrollFrame:SetPoint("TOPLEFT", listContainer, "TOPLEFT", 0, 0)
    listScrollFrame:SetPoint("BOTTOMRIGHT", listContainer, "BOTTOMRIGHT", 0, 0)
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
    OneWoW_GUI:ApplyRoundChrome(detailPanel, backdrop)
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
    detailScrollFrame:SetPoint("BOTTOMRIGHT", detailContainer, "BOTTOMRIGHT", 0, 0)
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
    OneWoW_GUI:ApplyRoundChrome(leftStatusBar, backdrop)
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
    OneWoW_GUI:ApplyRoundChrome(rightStatusBar, backdrop)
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
    local padding = options.padding or 8
    local minFlexWidth = options.minFlexWidth or 20
    local onSort = options.onSort
    local onHeaderCreate = options.onHeaderCreate
    local hiddenColumnChip = options.hiddenColumnChip
    local tableId = options.tableId

    local function DisplayLabel(col)
        if tableId and col and col.key then
            local custom = OneWoW_GUI:ColumnTitle(tableId, col.key)
            if custom then
                return custom
            end
        end
        return (col and col.label) or ""
    end

    _dataTableCount = _dataTableCount + 1

    local reorderColumns = options.reorderColumns == true

    local container = OneWoW_GUI:CreateFrame(parent, {
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    container:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    container:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    local inner = CreateFrame("Frame", nil, container)
    inner:SetPoint("TOPLEFT", container, "TOPLEFT", padding, -padding)
    inner:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", -padding, padding)

    local headerRow = CreateFrame("Frame", nil, inner)
    headerRow:SetPoint("TOPLEFT", inner, "TOPLEFT", 0, 0)
    headerRow:SetPoint("TOPRIGHT", inner, "TOPRIGHT", 0, 0)
    headerRow:SetHeight(headerHeight)
    headerRow:SetClipsChildren(true)

    local hiddenChip
    if hiddenColumnChip and hiddenColumnChip.format then
        hiddenChip = CreateFrame("Button", nil, headerRow)
        hiddenChip:SetHeight(headerHeight - 4)
        hiddenChip:SetWidth(36)
        OneWoW_GUI:ApplyRoundChrome(hiddenChip, Constants.BACKDROP_INNER_NO_INSETS)
        OneWoW_GUI:BindThemeColor(hiddenChip, "bg", "BG_TERTIARY")
        OneWoW_GUI:BindThemeColor(hiddenChip, "border", "BORDER_SUBTLE")
        hiddenChip.text = OneWoW_GUI:CreateFS(hiddenChip, 10)
        hiddenChip.text:SetPoint("CENTER")
        OneWoW_GUI:BindThemeColor(hiddenChip.text, "text", "TEXT_ACCENT")
        hiddenChip:Hide()
        hiddenChip:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
            local labels = myself._hiddenLabels
            if not labels or #labels == 0 then
                return
            end
            local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:SetOwner(myself, "ANCHOR_TOP")
            GameTooltip:SetText(hiddenColumnChip.title or "", tr, tg, tb)
            if hiddenColumnChip.desc then
                GameTooltip:AddLine(hiddenColumnChip.desc, dr, dg, db, true)
            end
            for i = 1, #labels do
                GameTooltip:AddLine(labels[i], dr, dg, db)
            end
            GameTooltip:Show()
        end)
        hiddenChip:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
            GameTooltip:Hide()
        end)
    end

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
    local scrollFrame, scrollContent
    local layoutWatch = CreateFrame("Frame", nil, container)
    layoutWatch:Hide()

    local function RowIsLive(row)
        if not row or not row:IsShown() or not scrollContent then
            return false
        end
        return row:GetParent() == scrollContent
    end

    local function FrameWidth(frame)
        if not frame then
            return 0
        end
        local w = frame:GetWidth() or 0
        if w > 1 then
            return w
        end
        local left, right = frame:GetLeft(), frame:GetRight()
        if left and right then
            w = right - left
            if w > 1 then
                return w
            end
        end
        return 0
    end

    local function FrameHeight(frame)
        if not frame then
            return 0
        end
        local h = frame:GetHeight() or 0
        if h > 1 then
            return h
        end
        local top, bottom = frame:GetTop(), frame:GetBottom()
        if top and bottom then
            h = top - bottom
            if h > 1 then
                return h
            end
        end
        return 0
    end

    local function UpdateAllRowCells()
        if not headerRow or not headerRow.columnButtons then return end
        if not state.rows then return end
        for _, row in ipairs(state.rows) do
            if RowIsLive(row) and row.cells then
                for i, cell in ipairs(row.cells) do
                    local btn = headerRow.columnButtons[i]
                    if btn and btn._columnHidden then
                        cell:Hide()
                    elseif btn and btn.columnWidth and btn.columnX then
                        local width = btn.columnWidth
                        local x = btn.columnX
                        local col = columns[i]
                        cell:Show()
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

    -- Place columns left to right. When the hub is too narrow, hide trailing
    -- columns instead of letting headers float outside the table.
    local function ApplyHeaderGeometry(resolvedWidths, availableWidth)
        local visibleCount = #columns
        if availableWidth and availableWidth > 0 then
            local used = 0
            visibleCount = 0
            for i = 1, #columns do
                local width = resolvedWidths[i] or minFlexWidth
                local need = width + (visibleCount > 0 and colGap or 0)
                if used + need > availableWidth then
                    break
                end
                used = used + need
                visibleCount = i
            end
            if visibleCount < 1 and #columns > 0 then
                visibleCount = 1
            end
        end

        local xOffset = 5
        local lastVisibleRight = 5
        for i = 1, #columns do
            local btn = headerRow.columnButtons[i]
            if btn then
                local width = resolvedWidths[i] or minFlexWidth
                if i <= visibleCount then
                    btn._columnHidden = false
                    btn:SetWidth(width)
                    btn:ClearAllPoints()
                    btn:SetPoint("BOTTOMLEFT", headerRow, "BOTTOMLEFT", xOffset, 2)
                    btn:Show()
                    btn.columnWidth = width
                    btn.columnX = xOffset
                    xOffset = xOffset + width + colGap
                    lastVisibleRight = xOffset
                else
                    btn._columnHidden = true
                    btn.columnWidth = nil
                    btn.columnX = nil
                    btn:Hide()
                    btn:ClearAllPoints()
                end
            end
        end
        if hiddenChip then
            local hiddenLabels = {}
            for i = visibleCount + 1, #columns do
                local col = columns[i]
                if col then
                    hiddenLabels[#hiddenLabels + 1] = DisplayLabel(col)
                end
            end
            local hiddenCount = #hiddenLabels
            if hiddenCount > 0 and availableWidth and availableWidth > 0 then
                hiddenChip._hiddenLabels = hiddenLabels
                hiddenChip.text:SetText(string.format(hiddenColumnChip.format, hiddenCount))
                hiddenChip:ClearAllPoints()
                hiddenChip:SetPoint("BOTTOMLEFT", headerRow, "BOTTOMLEFT", lastVisibleRight, 2)
                hiddenChip:Show()
            else
                hiddenChip._hiddenLabels = nil
                hiddenChip:Hide()
            end
        end
        UpdateAllRowCells()
    end

    -- Widest text seen for a column key. Raised as rows are measured, cleared
    -- when the column set or the row set changes. Keeps a long value from
    -- clipping again after it scrolls out of a pooled list.
    local contentWidth = {}
    local followQueued = false

    local CELL_PAD = 10
    local HEADER_PAD = 10
    local HEADER_SORT_PAD = 22
    local CHROME_MAX = 48

    local function UnboundedWidth(fs)
        local w = fs:GetUnboundedStringWidth() or 0
        if w <= 0 then
            w = fs:GetStringWidth() or 0
        end
        return w
    end

    local function TextWidth(fs)
        local text = fs:GetText()
        if not text or text == "" then
            return 0
        end
        return UnboundedWidth(fs)
    end

    local function WalkText(frame, depth)
        if not frame or depth > 4 or not frame.GetRegions then
            return 0
        end
        local best = 0
        local regions = { frame:GetRegions() }
        for i = 1, #regions do
            local region = regions[i]
            if region:GetObjectType() == "FontString" then
                local w = TextWidth(region)
                if w > best then
                    best = w
                end
            end
        end
        if frame.GetChildren then
            local kids = { frame:GetChildren() }
            for i = 1, #kids do
                local w = WalkText(kids[i], depth + 1)
                if w > best then
                    best = w
                end
            end
        end
        return best
    end

    -- Icons and dots that sit beside the text. Full-bleed textures are wider
    -- than CHROME_MAX, so a row background does not inflate the column.
    local function ChromeWidth(frame)
        local extra = 0
        if frame.GetRegions then
            local regions = { frame:GetRegions() }
            for i = 1, #regions do
                local region = regions[i]
                if region:GetObjectType() == "Texture" then
                    local w = region:GetWidth() or 0
                    if w > 4 and w <= CHROME_MAX then
                        extra = extra + w + 4
                    end
                end
            end
        end
        if frame.GetChildren then
            local kids = { frame:GetChildren() }
            for i = 1, #kids do
                local kid = kids[i]
                local w = kid:GetWidth() or 0
                if w > 4 and w <= CHROME_MAX then
                    extra = extra + w + 4
                end
            end
        end
        return extra
    end

    local function CellNeed(cell)
        if not cell or not cell.GetObjectType then
            return 0
        end
        if cell:GetObjectType() == "FontString" then
            local w = TextWidth(cell)
            if w <= 0 then
                return 0
            end
            return math.ceil(w + CELL_PAD)
        end
        local textW = WalkText(cell, 0)
        if textW <= 0 then
            return 0
        end
        return math.ceil(textW + ChromeWidth(cell) + CELL_PAD)
    end

    local function HeaderNeed(col, btn)
        if not btn or not btn.text then
            return 0
        end
        local w = TextWidth(btn.text)
        if w <= 0 then
            return 0
        end
        local pad = HEADER_PAD
        if col.sortable ~= false then
            pad = HEADER_SORT_PAD
        end
        return math.ceil(w + pad)
    end

    local function EachDataRow(fn)
        local seen = {}
        for r = 1, #state.rows do
            local row = state.rows[r]
            if RowIsLive(row) and not seen[row] then
                seen[row] = true
                fn(row)
            end
        end
        if not scrollContent or not scrollContent.GetChildren then
            return
        end
        local kids = { scrollContent:GetChildren() }
        for i = 1, #kids do
            local row = kids[i]
            if row and not seen[row] and row:IsShown() and (row.cells or row.cellsByKey) then
                seen[row] = true
                fn(row)
            end
        end
    end

    -- One pass over the visible rows. Icon columns keep the header width only.
    local function MeasureVisible()
        local fresh = {}
        local icon = {}
        for i, col in ipairs(columns) do
            fresh[i] = HeaderNeed(col, headerRow.columnButtons[i])
            icon[i] = col.align == "icon"
        end
        EachDataRow(function(row)
            local byKey = row.cellsByKey
            if not byKey and row.cells then
                for n = 1, #row.cells do
                    local cell = row.cells[n]
                    if cell and cell.columnKey then
                        if not byKey then
                            byKey = {}
                        end
                        byKey[cell.columnKey] = cell
                    end
                end
            end
            for i, col in ipairs(columns) do
                if not icon[i] then
                    local cell
                    if byKey and col.key then
                        cell = byKey[col.key]
                    elseif row.cells then
                        cell = row.cells[i]
                    end
                    local w = CellNeed(cell)
                    if w > fresh[i] then
                        fresh[i] = w
                    end
                end
            end
        end)
        for i, col in ipairs(columns) do
            local key = col.key or i
            local prev = contentWidth[key] or 0
            if fresh[i] > prev then
                contentWidth[key] = fresh[i]
                prev = fresh[i]
            end
            fresh[i] = prev
        end
        return fresh
    end

    local function WipeContentWidth()
        wipe(contentWidth)
    end

    -- Extra pixels go to columns whose text is still cut off, each stopping
    -- once its header and cells fit. Leftover width is then split evenly.
    local function FillToNeed(resolved, target, grow, remaining)
        remaining = math.floor(remaining)
        local deficitSum = 0
        local deficits = {}
        local growList = {}
        for i = 1, #resolved do
            if grow[i] then
                local deficit = target[i] - resolved[i]
                if deficit < 0 then
                    deficit = 0
                end
                deficits[i] = deficit
                deficitSum = deficitSum + deficit
                growList[#growList + 1] = i
            end
        end
        if deficitSum <= 0 or remaining <= 0 then
            return remaining
        end
        if remaining >= deficitSum then
            for n = 1, #growList do
                local i = growList[n]
                resolved[i] = target[i]
            end
            return remaining - deficitSum
        end
        local lo, hi = 0, remaining
        while lo < hi do
            local mid = math.floor((lo + hi + 1) / 2)
            local used = 0
            for n = 1, #growList do
                local deficit = deficits[growList[n]]
                if deficit < mid then
                    used = used + deficit
                else
                    used = used + mid
                end
            end
            if used <= remaining then
                lo = mid
            else
                hi = mid - 1
            end
        end
        local used = 0
        for n = 1, #growList do
            local i = growList[n]
            local add = deficits[i]
            if add > lo then
                add = lo
            end
            resolved[i] = resolved[i] + add
            used = used + add
        end
        remaining = remaining - used
        for n = 1, #growList do
            if remaining < 1 then
                break
            end
            local i = growList[n]
            if resolved[i] < target[i] then
                resolved[i] = resolved[i] + 1
                remaining = remaining - 1
            end
        end
        return remaining
    end

    local function ShareRemainder(resolved, grow, remaining)
        remaining = math.floor(remaining)
        local count = 0
        for i = 1, #resolved do
            if grow[i] then
                count = count + 1
            end
        end
        if count == 0 or remaining <= 0 then
            return
        end
        local share = math.floor(remaining / count)
        local extra = remaining - (share * count)
        local given = 0
        for i = 1, #resolved do
            if grow[i] then
                local add = share
                if given < extra then
                    add = add + 1
                    given = given + 1
                end
                resolved[i] = resolved[i] + add
            end
        end
    end

    local function RunColumnLayout()
        local headerWidth = FrameWidth(headerRow)
        if headerWidth <= 1 then
            headerWidth = FrameWidth(inner)
        end
        if headerWidth <= 1 then
            headerWidth = FrameWidth(container)
        end
        -- Whole pixels only. A fractional row width rounded up by one pixel
        -- and the fit check then hid the last column on every table.
        local availableWidth = math.floor(headerWidth - 10)
        if availableWidth < 0 then
            availableWidth = 0
        end

        local resolvedWidths = {}
        local targetWidths = {}
        local grow = {}
        local measured = MeasureVisible()
        for i, col in ipairs(columns) do
            local floorW = col.minWidth or col.width or minFlexWidth
            if floorW < 1 then
                floorW = minFlexWidth
            end
            local content = measured[i] or 0
            local target = floorW
            if content > target then
                target = content
            end
            local expands = col.align ~= "icon" and content > 0
            if expands then
                resolvedWidths[i] = floorW
                targetWidths[i] = target
            else
                resolvedWidths[i] = target
                targetWidths[i] = target
            end
            grow[i] = expands
        end

        if scrollFrame and scrollContent then
            local scrollW = FrameWidth(scrollFrame)
            if scrollW <= 1 then
                scrollW = headerWidth
            end
            if scrollW > 1 then
                scrollContent:SetWidth(scrollW)
            end
        end

        local canCull = availableWidth >= 200 and container:IsVisible()
        if canCull then
            local totalGaps = 0
            if #columns > 1 then
                totalGaps = (#columns - 1) * colGap
            end
            local used = totalGaps
            for i = 1, #resolvedWidths do
                used = used + resolvedWidths[i]
            end
            local remainingWidth = availableWidth - used
            if remainingWidth < 0 then
                remainingWidth = 0
            end
            if remainingWidth > 0 then
                remainingWidth = FillToNeed(resolvedWidths, targetWidths, grow, remainingWidth)
                ShareRemainder(resolvedWidths, grow, remainingWidth)
            end
            ApplyHeaderGeometry(resolvedWidths, availableWidth)
        else
            ApplyHeaderGeometry(resolvedWidths, nil)
        end

        return availableWidth > 0
    end

    local laidOutOnce = false
    local function NoteLaidOut()
        if laidOutOnce then
            return
        end
        if not container:IsVisible() or FrameWidth(container) <= 1 or FrameHeight(container) <= 1 then
            return
        end
        laidOutOnce = true
        if options.onReady then
            -- The caller finishes wiring the table after CreateDataTable
            -- returns. A direct call here runs before that wiring.
            C_Timer.After(0, options.onReady)
        end
    end

    local function UpdateColumnLayout(fromFollowUp)
        -- Stay armed until the table is on screen with a real size. Init
        -- often runs while hidden or at size 0, and OnSizeChanged does not
        -- fire again for the size that arrives with the first Show.
        -- Width alone is not enough: a roster with height 0 can still be
        -- wide, and the watch must not hide while the table cannot paint.
        local wide = container:IsVisible() and FrameWidth(container) > 1 and FrameHeight(container) > 1
        if wide and RunColumnLayout() then
            layoutWatch:Hide()
            NoteLaidOut()
        else
            layoutWatch:Show()
        end
        -- Pooled lists rebind row text after this layout. One follow-up
        -- measures that text. Further size changes in the same turn share it.
        if fromFollowUp or followQueued then
            return
        end
        followQueued = true
        C_Timer.After(0, function()
            followQueued = false
            if container:IsVisible() then
                dataTable.UpdateColumnLayout(true)
            else
                layoutWatch:Show()
            end
        end)
    end

    layoutWatch:SetScript("OnUpdate", function(myself)
        if not container:IsVisible() then
            return
        end
        if FrameWidth(container) <= 1 or FrameHeight(container) <= 1 then
            return
        end
        if RunColumnLayout() then
            myself:Hide()
            NoteLaidOut()
        end
    end)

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
    local function ColumnLocked(index)
        local col = columns[index]
        return col and col.locked and true or false
    end

    local function ButtonIndex(button)
        for i, candidate in ipairs(headerRow.columnButtons) do
            if candidate == button then
                return i
            end
        end
    end

    local function MoveColumn(fromIndex, toIndex)
        if not fromIndex or not toIndex or fromIndex == toIndex then return end
        if ColumnLocked(fromIndex) or ColumnLocked(toIndex) then return end
        local dest = toIndex
        if fromIndex < toIndex then
            dest = toIndex - 1
        end
        if dest < 1 then dest = 1 end
        local col = tremove(columns, fromIndex)
        local button = tremove(headerRow.columnButtons, fromIndex)
        tinsert(columns, dest, col)
        tinsert(headerRow.columnButtons, dest, button)
        for _, row in ipairs(state.rows) do
            local cells = row.cells
            if cells and cells[fromIndex] and cells[fromIndex].columnKey then
                local tagged = true
                for _, cell in ipairs(cells) do
                    if not cell.columnKey then
                        tagged = false
                        break
                    end
                end
                if tagged and #cells >= fromIndex then
                    local cell = tremove(cells, fromIndex)
                    tinsert(cells, dest, cell)
                end
            end
        end
        dataTable.UpdateColumnLayout()
        if options.onColumnsReordered then
            options.onColumnsReordered(columns)
        end
    end

    local dragLine
    local function EnsureDragLine()
        if dragLine then return dragLine end
        dragLine = headerRow:CreateTexture(nil, "OVERLAY", nil, 7)
        dragLine:SetWidth(2)
        OneWoW_GUI:BindThemeColor(dragLine, "texture", "ACCENT_PRIMARY")
        dragLine:Hide()
        return dragLine
    end

    local function MakeHeaderButton(col, i)
        local btn = CreateFrame("Button", nil, headerRow, "BackdropTemplate")
        OneWoW_GUI:ApplyRoundChrome(btn, Constants.BACKDROP_INNER_NO_INSETS)
        OneWoW_GUI:BindThemeColor(btn, "bg", "BG_TERTIARY")
        OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_SUBTLE")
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
            local text = OneWoW_GUI:CreateFS(btn, 10)
            text:SetPoint("CENTER")
            text:SetText(DisplayLabel(col))
            OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
            btn.text = text
        end

        btn:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
            if btn.text then OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_ACCENT") end
            if col.ttTitle and col.ttDesc then
                local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                local shown = DisplayLabel(col)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(shown ~= "" and shown or col.ttTitle, tr, tg, tb)
                if shown ~= "" and shown ~= col.ttTitle then
                    GameTooltip:AddLine(col.ttTitle, dr, dg, db, true)
                end
                GameTooltip:AddLine(col.ttDesc, dr, dg, db, true)
                GameTooltip:Show()
            elseif col.tooltip then
                local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(col.tooltip, tr, tg, tb)
                GameTooltip:Show()
            end
        end)

        btn:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
            if btn.text then OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_PRIMARY") end
            GameTooltip:Hide()
        end)

        if col.sortable ~= false then
            btn:SetScript("OnClick", function(myself)
                if myself._suppressClick then
                    myself._suppressClick = nil
                    return
                end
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

        if reorderColumns and not col.locked then
            btn:RegisterForDrag("LeftButton")
            btn:SetScript("OnDragStart", function(myself)
                myself._suppressClick = true
                myself._dropIndex = nil
                myself:SetScript("OnUpdate", function(self)
                    if not IsMouseButtonDown("LeftButton") then
                        self:SetScript("OnUpdate", nil)
                        return
                    end
                    local scale = self:GetEffectiveScale()
                    if not scale or scale <= 0 then return end
                    local x = GetCursorPosition() / scale
                    local line = EnsureDragLine()
                    local hover
                    local hoverIndex
                    for index, other in ipairs(headerRow.columnButtons) do
                        if other ~= self and not ColumnLocked(index) and other:GetLeft() and other:GetRight() then
                            if x >= other:GetLeft() and x <= other:GetRight() then
                                hover = other
                                hoverIndex = index
                                break
                            end
                        end
                    end
                    if not hover then
                        line:Hide()
                        self._dropIndex = nil
                        return
                    end
                    local mid = (hover:GetLeft() + hover:GetRight()) / 2
                    local before = x < mid
                    line:ClearAllPoints()
                    line:SetPoint("TOP", hover, before and "TOPLEFT" or "TOPRIGHT", 0, 0)
                    line:SetPoint("BOTTOM", hover, before and "BOTTOMLEFT" or "BOTTOMRIGHT", 0, 0)
                    line:Show()
                    self._dropIndex = before and hoverIndex or (hoverIndex + 1)
                end)
            end)
            btn:SetScript("OnDragStop", function(myself)
                myself:SetScript("OnUpdate", nil)
                if dragLine then dragLine:Hide() end
                local fromIndex = ButtonIndex(myself)
                local toIndex = myself._dropIndex
                myself._dropIndex = nil
                if fromIndex and toIndex then
                    MoveColumn(fromIndex, toIndex)
                end
            end)
        end

        if onHeaderCreate then
            onHeaderCreate(btn, col, i)
        end

        if tableId then
            btn:HookScript("OnMouseUp", function(myself, button)
                if button ~= "RightButton" or myself._suppressClick then
                    return
                end
                OneWoW_GUI:ShowDataColumnMenu(myself, {
                    tableId = tableId,
                    tabName = options.tabName,
                    column = col,
                    buildEntries = options.buildColumnMenu,
                    onChanged = function()
                        dataTable:ApplyColumnTitles()
                    end,
                    onResetColumns = options.onResetColumns,
                })
            end)
        end

        return btn
    end

    for i, col in ipairs(columns) do
        tinsert(headerRow.columnButtons, MakeHeaderButton(col, i))
    end

    headerRow:SetScript("OnSizeChanged", function()
        dataTable.UpdateColumnLayout()
    end)

    scrollFrame, scrollContent = OneWoW_GUI:CreateScrollFrame(inner, {})
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", headerRow, "BOTTOMLEFT", 0, -2)
    scrollFrame:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", 0, 0)
    scrollFrame:HookScript("OnSizeChanged", function()
        dataTable.UpdateColumnLayout()
    end)

    container:HookScript("OnShow", function()
        dataTable.UpdateColumnLayout()
    end)
    -- A hidden container's own OnShow already ran at create. Arm the watch
    -- now so the first time it is actually visible still lays out.
    dataTable.UpdateColumnLayout()

    dataTable.container = container
    dataTable.inner = inner
    dataTable.headerRow = headerRow
    dataTable.scrollFrame = scrollFrame
    dataTable.scrollContent = scrollContent
    dataTable.state = state
    dataTable.UpdateSortIndicators = UpdateSortIndicators
    dataTable.UpdateScrollThumb = function() end

    function dataTable:ApplyColumnTitles()
        for i, btn in ipairs(headerRow.columnButtons) do
            local col = columns[i]
            if btn.text and col then
                local custom = tableId and col.key and OneWoW_GUI:ColumnTitle(tableId, col.key)
                if custom and custom ~= "" then
                    btn.text:SetText(custom)
                    if btn.icon then
                        btn.icon:Hide()
                    end
                elseif btn.icon then
                    btn.text:SetText("")
                    btn.icon:Show()
                else
                    btn.text:SetText(DisplayLabel(col))
                end
            end
        end
        WipeContentWidth()
        dataTable.UpdateColumnLayout()
    end

    function dataTable:SetColumns(newColumns)
        columns = newColumns
        headerRow.columns = newColumns
        WipeContentWidth()
        -- Rebuild the header buttons for the new set: retire the old ones,
        -- recreate from newColumns (re-running onHeaderCreate), then relayout.
        -- Callers clear and re-add their data rows separately.
        for _, oldBtn in ipairs(headerRow.columnButtons) do
            RetireWidget(oldBtn)
        end
        wipe(headerRow.columnButtons)
        for i, col in ipairs(columns) do
            tinsert(headerRow.columnButtons, MakeHeaderButton(col, i))
        end
        dataTable.UpdateColumnLayout()
        C_Timer.After(0.1, function()
            dataTable.UpdateColumnLayout()
        end)
    end

    function dataTable:GetSortState()
        return state.sortColumn, state.sortAscending
    end

    function dataTable:SetSortState(column, ascending)
        state.sortColumn = column
        state.sortAscending = ascending
        UpdateSortIndicators()
    end

    local function QueueColumnLayout()
        if followQueued then
            return
        end
        followQueued = true
        C_Timer.After(0, function()
            followQueued = false
            if container:IsVisible() then
                dataTable.UpdateColumnLayout(true)
            else
                layoutWatch:Show()
            end
        end)
    end

    -- Pooled lists rebind on scroll, after this table is created. Measure the
    -- rows that just became visible so a longer value can widen its column.
    scrollFrame._oneWoWAfterVirtualScroll = QueueColumnLayout

    function dataTable:RegisterRow(row)
        tinsert(state.rows, row)
        QueueColumnLayout()
    end

    function dataTable:ClearRows()
        state.rows = {}
        WipeContentWidth()
        QueueColumnLayout()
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
            RetireWidget(row.expandedFrame)
            row.expandedFrame = nil
        end
        RetireWidget(row)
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

    local row = CreateFrame("Frame", nil, scrollContent)
    row:SetHeight(rowHeight)
    row.cells = {}
    row.data = options.data
    row.isExpanded = false

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(row)
    row.bg = bg
    local function PaintRowBg()
        local key = row._bgHovered and "BG_HOVER" or "BG_TERTIARY"
        local r, g, b = OneWoW_GUI:GetThemeColor(key)
        bg:SetColorTexture(r, g, b, row._bgHovered and 0.8 or 0.45)
    end
    OneWoW_GUI:BindThemePainter(bg, PaintRowBg)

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
                row.expandedFrame = CreateFrame("Frame", nil, scrollContent)
                row.expandedFrame:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -2)
                row.expandedFrame:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -2)
                row.expandedFrame:SetHeight(expandedHeight)
                row.expandedFrame._relayoutRows = function()
                    self:LayoutDataRows(scrollContent, {
                        rowHeight = rowHeight,
                        rowGap = rowGap,
                    })
                end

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
        myself._bgHovered = true
        PaintRowBg()
        if onRowEnter then onRowEnter(myself) end
    end)

    row:SetScript("OnLeave", function(myself)
        myself._bgHovered = false
        PaintRowBg()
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
    local stats = options.stats or {}
    local numCols = options.columns or 5
    local numRows = math.ceil(#stats / numCols)
    local gap = OneWoW_GUI:GetSpacing("SM")
    local pad = gap

    local panel = CreateFrame("Frame", nil, parent)
    panel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    panel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    panel:SetHeight(options.height or 88)

    local titleFS
    if hasTitle then
        titleFS = OneWoW_GUI:CreateFS(panel, 12)
        titleFS:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -pad)
        titleFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -pad, -pad)
        titleFS:SetJustifyH("LEFT")
        titleFS:SetWordWrap(false)
        titleFS:SetText(title)
        OneWoW_GUI:BindThemeColor(titleFS, "text", "ACCENT_PRIMARY")
    end

    local statsContainer = CreateFrame("Frame", nil, panel)
    if titleFS then
        statsContainer:SetPoint("TOPLEFT", titleFS, "BOTTOMLEFT", 0, -gap)
        statsContainer:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -pad, 0)
    else
        statsContainer:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -pad)
        statsContainer:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -pad, 0)
    end

    local statBoxes = {}

    for i = 1, #stats do
        local stat = stats[i]

        local statBox = OneWoW_GUI:CreateFrame(statsContainer, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
        })

        local label = OneWoW_GUI:CreateFS(statBox, 10)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(true)
        label:SetText(stat.label or "")
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")

        local value = OneWoW_GUI:CreateFS(statBox, 16)
        value:SetJustifyH("LEFT")
        value:SetWordWrap(true)
        value:SetText(stat.value or "0")
        OneWoW_GUI:BindThemeColor(value, "text", "TEXT_PRIMARY")

        statBox.label = label
        statBox.value = value

        statBox.fillTooltip = stat.fillTooltip
        statBox.extraTooltipLines = stat.extraTooltipLines

        statBox:EnableMouse(true)
        statBox:SetScript("OnEnter", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            if myself.fillTooltip then
                myself.fillTooltip(GameTooltip)
            else
                local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                GameTooltip:SetText(stat.ttTitle or "", tr, tg, tb)
                local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                GameTooltip:AddLine(stat.ttDesc or "", dr, dg, db, true)
                local lines = myself.extraTooltipLines
                if lines and #lines > 0 then
                    GameTooltip:AddLine(" ")
                    for _, line in ipairs(lines) do
                        local lr, lg, lb
                        if line.colorKey then
                            lr, lg, lb = OneWoW_GUI:GetThemeColor(line.colorKey)
                        elseif line.r then
                            lr, lg, lb = line.r, line.g, line.b
                        else
                            lr, lg, lb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                        end
                        GameTooltip:AddLine(line.text, lr, lg, lb, line.wrap)
                    end
                end
            end
            GameTooltip:Show()
        end)
        statBox:SetScript("OnLeave", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
            GameTooltip:Hide()
        end)
        if stat.onClick then
            local mouse = statBox:CreateTexture(nil, "OVERLAY")
            mouse:SetSize(13, 17)
            mouse:SetPoint("BOTTOMRIGHT", statBox, "BOTTOMRIGHT", -OneWoW_GUI:GetSpacing("XS"), OneWoW_GUI:GetSpacing("XS"))
            mouse:SetAtlas("newplayertutorial-icon-mouse-leftbutton")
            mouse:SetAlpha(0.55)
            statBox.clickIcon = mouse
            statBox:SetScript("OnMouseUp", function(myself, button)
                if button == "LeftButton" then
                    stat.onClick(myself)
                end
            end)
        end

        tinsert(statBoxes, statBox)
    end

    local laying = false
    local function Relayout()
        if laying then return end
        local width = panel:GetWidth()
        if width < 40 then return end
        laying = true

        local inner = width - pad * 2
        local boxW = (inner - (numCols - 1) * gap) / numCols
        if boxW < 1 then boxW = 1 end
        local textW = math.max(1, boxW - pad * 2)
        local rowH = {}

        for i, box in ipairs(statBoxes) do
            local label = box.label
            local value = box.value
            local valueW = textW
            if box.clickIcon then
                valueW = math.max(1, textW - 16)
            end
            label:SetWidth(textW)
            label:SetText(label:GetText() or "")
            value:SetWidth(valueW)
            value:SetText(value:GetText() or "")
            local lh = label:GetStringHeight()
            local vh = value:GetStringHeight()
            if not lh or lh < 1 then lh = 10 end
            if not vh or vh < 1 then vh = 16 end
            local h = pad + lh + 4 + vh + pad
            local r = math.ceil(i / numCols)
            if not rowH[r] or h > rowH[r] then
                rowH[r] = h
            end
        end

        for i, box in ipairs(statBoxes) do
            local r = math.ceil(i / numCols)
            local c = ((i - 1) % numCols) + 1
            local x = (c - 1) * (boxW + gap)
            local y = 0
            for rr = 1, r - 1 do
                y = y + (rowH[rr] or 0) + gap
            end
            box:ClearAllPoints()
            box:SetPoint("TOPLEFT", statsContainer, "TOPLEFT", x, -y)
            box:SetSize(boxW, rowH[r] or 0)
            box.label:ClearAllPoints()
            box.label:SetPoint("TOPLEFT", box, "TOPLEFT", pad, -pad)
            box.label:SetPoint("TOPRIGHT", box, "TOPRIGHT", -pad, -pad)
            box.value:ClearAllPoints()
            box.value:SetPoint("TOPLEFT", box.label, "BOTTOMLEFT", 0, -4)
            local valueRight = box.clickIcon and -16 or 0
            box.value:SetPoint("TOPRIGHT", box.label, "BOTTOMRIGHT", valueRight, -4)
        end

        local contentH = 0
        for r = 1, numRows do
            contentH = contentH + (rowH[r] or 0)
            if r < numRows then
                contentH = contentH + gap
            end
        end
        statsContainer:SetHeight(math.max(1, contentH))

        local top = pad
        if titleFS then
            titleFS:SetWidth(inner)
            titleFS:SetText(titleFS:GetText() or "")
            local th = titleFS:GetStringHeight()
            if not th or th < 1 then th = 12 end
            top = pad + th + gap
        end
        local total = top + contentH + pad
        panel._baseHeight = total
        panel:SetHeight(total)
        laying = false
        if panel._syncHost then
            panel._syncHost(total)
        end
    end

    panel._relayout = Relayout
    for _, box in ipairs(statBoxes) do
        hooksecurefunc(box.label, "SetText", Relayout)
        hooksecurefunc(box.value, "SetText", Relayout)
    end
    panel:HookScript("OnSizeChanged", function(myself, width)
        if width and width > 40 and math.abs(width - (myself._laidWidth or 0)) > 0.5 then
            myself._laidWidth = width
            Relayout()
        end
    end)
    OneWoW_GUI:RegisterFontRoot(panel, Relayout)
    C_Timer.After(0, Relayout)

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

    local statusBar = OneWoW_GUI:CreateFrame(parent, {
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    if anchorPoint == "BOTTOM" then
        statusBar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
        statusBar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    else
        statusBar:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -5)
        statusBar:SetPoint("TOPRIGHT", anchorFrame, "BOTTOMRIGHT", 0, -5)
    end
    statusBar:SetHeight(25)

    local statusText = OneWoW_GUI:CreateFS(statusBar, 10)
    statusText:SetPoint("LEFT", statusBar, "LEFT", 10, 0)
    statusText:SetPoint("RIGHT", statusBar, "RIGHT", -10, 0)
    statusText:SetJustifyH("LEFT")
    statusText:SetWordWrap(false)
    statusText:SetText(initialText)
    OneWoW_GUI:BindThemeColor(statusText, "text", "TEXT_SECONDARY")

    return {
        bar = statusBar,
        text = statusText,
    }
end

function OneWoW_GUI:CreateRosterPanel(parent, anchorFrame)
    local rosterPanel = CreateFrame("Frame", nil, parent)
    rosterPanel:SetPoint("TOPLEFT", anchorFrame, "BOTTOMLEFT", 0, -8)
    rosterPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 30)
    return rosterPanel
end

local function RetireExpandedPanel(panel)
    RetireWidget(panel)
end

local function IsThemeColorKey(key)
    if type(key) ~= "string" then
        return false
    end
    local fallback = Constants.FALLBACK_THEME
    if fallback and rawget(fallback, key) ~= nil then
        return true
    end
    local active = Constants.ACTIVE_THEME
    if active and rawget(active, key) ~= nil then
        return true
    end
    return false
end

-- A theme color key in the second slot colors that one line. Any other string
-- is the value joined onto the label, with the color in the third slot.
-- An RGB table is a data color (skill progress, and the same kind of value).
local function ResolveExpandedLine(a1, a2, a3)
    if a3 == nil and IsThemeColorKey(a2) then
        return a1, a2
    end
    if type(a2) == "string" then
        return (a1 or "") .. " " .. a2, a3
    end
    return a1, a2
end

local function PaintExpandedLine(fs, color)
    if type(color) == "string" then
        OneWoW_GUI:BindThemeColor(fs, "text", color)
    elseif type(color) == "table" then
        fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    else
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    end
end

local function MeasuredLineHeight(fs, fallback)
    local h = fs:GetStringHeight()
    if not h or h < 1 then
        return fallback
    end
    return h
end

function OneWoW_GUI:CreateExpandedPanelGrid(ef, options)
    options = options or {}
    local gap = options.gap or 8
    local inset = options.inset or 4
    local lineHeight = options.lineHeight or 14
    local minRows = options.minRows or 5
    local maxRows = options.maxRows or 50
    local textInsetLeft = 6
    local textInsetRight = 4

    -- Release panels from a previous render so re-rendering the same expand
    -- frame (e.g. a SHIFT toggle) does not stack new panels on top of old ones.
    local oldPanels = ef._gridPanels
    if oldPanels then
        for _, p in ipairs(oldPanels) do
            RetireExpandedPanel(p)
        end
    end

    local panels = {}
    local token = {}
    ef._gridPanels = panels
    ef._gridToken = token

    local grid = {
        ef = ef,
        panels = panels,
    }
    local busy = false
    local arranging = false

    function grid:AddPanel(title)
        local p = OneWoW_GUI:CreateFrame(ef, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
            shadow = true,
        })
        local titleFS = OneWoW_GUI:CreateFS(p, 10)
        titleFS:SetJustifyH("LEFT")
        titleFS:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(titleFS, "text", "ACCENT_PRIMARY")
        p.titleFS = titleFS
        p.titleText = title
        p.lines = {}
        titleFS:SetText(title or "")
        local titleH = titleFS:GetStringHeight() or lineHeight
        if titleH < lineHeight then titleH = lineHeight end
        -- Cursor for column layouts (raid bosses, vault slots) that place
        -- their own lines under the title.
        p.dy = -(5 + titleH + 4)
        tinsert(panels, p)
        return p
    end

    function grid:AddLine(panel, a1, a2, a3)
        local text, color = ResolveExpandedLine(a1, a2, a3)
        local fs = OneWoW_GUI:CreateFS(panel, 10)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        PaintExpandedLine(fs, color)
        tinsert(panel.lines, { fs = fs, text = text })
        return fs
    end

    function grid:AddGap(panel, px)
        tinsert(panel.lines, { gap = px or 4 })
    end

    -- Width first, then the text, then the height. A line measured before the
    -- panel has its real width wraps against a placeholder and leaves a gap.
    function grid:Reflow()
        if busy then
            return
        end
        local w = ef:GetWidth() or 0
        if w <= 10 then
            return
        end
        local numPanels = #panels
        if numPanels == 0 then
            return
        end

        busy = true
        local panelWidth = (w - gap * (numPanels + 1)) / numPanels
        local textWidth = math.max(1, panelWidth - textInsetLeft - textInsetRight)
        local maxBottom = 0
        local tallest = lineHeight

        for _, p in ipairs(panels) do
            p:SetWidth(panelWidth)

            local titleFS = p.titleFS
            titleFS:ClearAllPoints()
            titleFS:SetWidth(textWidth)
            titleFS:SetPoint("TOPLEFT", p, "TOPLEFT", textInsetLeft, -5)
            titleFS:SetText(p.titleText)
            local titleH = MeasuredLineHeight(titleFS, lineHeight)
            if titleH > tallest then
                tallest = titleH
            end
            local dy = -(5 + titleH + 4)

            for _, line in ipairs(p.lines) do
                if line.gap then
                    dy = dy - line.gap
                else
                    local fs = line.fs
                    fs:ClearAllPoints()
                    fs:SetWidth(textWidth)
                    fs:SetPoint("TOPLEFT", p, "TOPLEFT", textInsetLeft, dy)
                    fs:SetText(line.text)
                    local h = MeasuredLineHeight(fs, lineHeight)
                    if h > tallest then
                        tallest = h
                    end
                    dy = dy - h - 2
                end
            end
            if p.dy and p.dy < dy then
                dy = p.dy
            end

            local bottom = math.abs(dy) + 8
            if bottom > maxBottom then
                maxBottom = bottom
            end
        end

        local minH = 18 + (minRows * tallest) + 12
        local cap = 18 + (maxRows * tallest) + 12
        local dynamicHeight = math.max(minH, maxBottom + (inset * 2))
        if dynamicHeight > cap then
            dynamicHeight = cap
        end

        local heightChanged = math.abs((ef:GetHeight() or 0) - dynamicHeight) > 0.5
        if heightChanged then
            ef:SetHeight(dynamicHeight)
        end
        for i, p in ipairs(panels) do
            local xOff = gap + (i - 1) * (panelWidth + gap)
            p:ClearAllPoints()
            p:SetPoint("TOPLEFT", ef, "TOPLEFT", xOff, -inset)
            p:SetPoint("BOTTOMLEFT", ef, "BOTTOMLEFT", xOff, inset)
            p:SetWidth(panelWidth)
        end
        busy = false

        if heightChanged and ef._relayoutRows and not arranging then
            arranging = true
            ef._relayoutRows()
            arranging = false
        end
        return dynamicHeight
    end

    function grid:Finish()
        OneWoW_GUI:RegisterFontRoot(ef, function()
            local parent = ef:GetParent()
            if parent and not parent:IsShown() then
                OneWoW_GUI:UnregisterFontRoot(ef)
                return
            end
            grid:Reflow()
        end)
        ef:SetScript("OnSizeChanged", function()
            grid:Reflow()
        end)
        local h = grid:Reflow()
        C_Timer.After(0, function()
            if ef._gridToken == token then
                grid:Reflow()
            end
        end)
        return h
    end

    return grid
end
