local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local GUI = OneWoW_GUI.Constants.GUI
local L = ns.L
local format = string.format
local max = math.max
local ceil = math.ceil
local tinsert, wipe = tinsert, wipe
local strsub = string.sub
local GetTime = GetTime

local PANEL_BACKDROP = {
    backdrop = BACKDROP_INNER_NO_INSETS,
    bgColor = "BG_SECONDARY",
    borderColor = "BORDER_SUBTLE",
}

local INDENT_SIZES = { 2, 3, 4 }
local FONT_SIZES = { 10, 12, 14, 16, 18 }

function ns.UI:CreateEditorTab(parent)
    local DU = ns.Constants.DEVTOOL_UI
    local ES = ns.EditorSyntax
    local EE = ns.EditorEngine
    local D = ns.EditorSyntaxData

    local LEFT_DEFAULT = DU.EDITOR_LEFT_PANE_DEFAULT_WIDTH
    local LEFT_MIN = DU.EDITOR_LEFT_PANE_MIN_WIDTH
    local RIGHT_MIN = DU.EDITOR_RIGHT_PANE_MIN_WIDTH
    local DIVIDER_W = DU.EDITOR_DIVIDER_WIDTH
    local OUTPUT_DEFAULT_H = DU.EDITOR_OUTPUT_DEFAULT_HEIGHT
    local OUTPUT_MIN_H = DU.EDITOR_OUTPUT_MIN_HEIGHT
    local EDITOR_MIN_H = DU.EDITOR_EDITOR_MIN_HEIGHT
    local GUTTER_MIN_W = DU.EDITOR_GUTTER_MIN_WIDTH
    local DEFAULT_FONT_SIZE = DU.EDITOR_DEFAULT_FONT_SIZE
    local DEFAULT_INDENT = DU.EDITOR_DEFAULT_INDENT
    local COLORIZE_DEBOUNCE = DU.EDITOR_COLORIZE_DEBOUNCE
    local UNDO_DEBOUNCE = DU.EDITOR_UNDO_DEBOUNCE
    local STATUS_BAR_H = DU.EDITOR_STATUS_BAR_HEIGHT
    local SYNTAX_CHECK_DEBOUNCE = DU.EDITOR_SYNTAX_CHECK_DEBOUNCE
    local STATUS_CLEAR_DELAY = DU.EDITOR_STATUS_CLEAR_DELAY

    local MONOKAI_BG = D.MONOKAI.BACKGROUND
    local GUTTER_BG = D.MONOKAI.GUTTER_BG
    local EDITOR_TEXT_COLOR = { 0.97, 0.97, 0.95, 1 }

    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local btnH = GUI.SEARCH_HEIGHT

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local activeSnippetId = nil
    local activeDialog = nil
    local findBarVisible = false
    local lastUndoTime = 0
    local apiDocLoaded = false
    local statusClearTimer = nil
    local syntaxCheckTimer = nil
    local syntaxCheckDirty = false
    local lastCheckedText = nil
    local refreshListTimer = nil
    local pendingUndoTimer = nil
    local pendingUndoText = nil
    local listEntries = {}
    local listRowH = 12
    local listAPI
    local toolbarH = btnH
    local errorLine = nil

    local scrollFrame, editBox
    local updateGutter, updateFontSize, updateStatusMessage, updateLnCol, refreshSnippetList
    local doFindNext, doFindPrev, doReplaceNext, doReplaceAll
    local closeFindBar, updateFindBarLayout, layoutNameDialog

    local function getDB()
        return ns.db.global.editor
    end

    local function getFont()
        return OneWoW_GUI:GetFont() or "Fonts\\FRIZQT__.TTF"
    end

    local function getFontSize()
        local db = getDB()
        return db and db.fontSize or DEFAULT_FONT_SIZE
    end

    local function getIndentSize()
        local db = getDB()
        return db and db.indentSize or DEFAULT_INDENT
    end

    local function getDefaultCategoryName()
        if EE and EE.GetDefaultCategory then
            return EE:GetDefaultCategory()
        end
        return L["EDITOR_CATEGORY_DEFAULT"]
    end

    local function setDialogError(dialog, message)
        if dialog and dialog.errorLabel then
            dialog.errorLabel:SetText(message or "")
            layoutNameDialog(dialog)
        end
    end

    local function getSnippetRenameError(snippetId, newName)
        local snippet = EE:GetSnippet(snippetId)
        newName = strtrim(newName or "")
        if not snippet or newName == "" then
            return L["EDITOR_MSG_NAME_REQUIRED"]
        end
        if EE:IsSnippetNameTakenInCategory(snippet.category, newName, snippetId) then
            return L["EDITOR_ERROR_SNIPPET_NAME_EXISTS"]
        end
        return nil, newName
    end

    local function getCategoryNameError(oldName, newName)
        newName = strtrim(newName or "")
        if newName == "" then
            return L["EDITOR_ERROR_CATEGORY_NAME_REQUIRED"]
        end
        if oldName and oldName == getDefaultCategoryName() and newName ~= oldName then
            return L["EDITOR_ERROR_CATEGORY_DEFAULT_RENAME"]
        end
        for _, cat in ipairs(EE:GetCategories()) do
            if cat == newName and cat ~= oldName then
                return L["EDITOR_ERROR_CATEGORY_NAME_EXISTS"]
            end
        end
        return nil, newName
    end

    local function clearPendingUndo()
        if pendingUndoTimer then
            pendingUndoTimer:Cancel()
            pendingUndoTimer = nil
        end
        pendingUndoText = nil
    end

    local function loadAPIDocs()
        if apiDocLoaded then return end
        apiDocLoaded = true
        if D and D.LoadAPIDocumentation then
            D:LoadAPIDocumentation()
        end
    end

    local autoSaveTicker = nil

    local function indentLabel(size)
        return (L["EDITOR_LABEL_INDENT"]) .. " " .. tostring(size)
    end

    local function fontSizeLabel(size)
        return (L["FONT_LABEL_SIZE"]) .. " " .. tostring(size)
    end

    local function addDropdownSetText(dropdown)
        function dropdown:SetText(text)
            self._text:SetText(text or "")
        end
    end

    local function fitDropdown(dropdown)
        dropdown:SetWidth(400)
        local textW = dropdown._text:GetStringWidth() or 0
        dropdown:SetWidth(max(ceil(textW + pad * 4), btnH * 3))
    end

    local newBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = NEW,
        height = btnH,
        onClick = function()
            local id = EE:CreateSnippet()
            if id then
                updateStatusMessage(L["EDITOR_STATUS_SNIPPET_CREATED"])
                refreshSnippetList()
                tab:SwitchToSnippet(id, true)
            end
        end,
    })
    newBtn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)

    local renameBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["RENAME"],
        height = btnH,
        onClick = function()
            if activeSnippetId then
                tab:ShowRenameDialog(activeSnippetId)
            end
        end,
    })
    renameBtn:SetPoint("LEFT", newBtn, "RIGHT", xs, 0)

    local dupBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["DUPLICATE"],
        height = btnH,
        onClick = function()
            if not activeSnippetId then return end
            local newId = EE:DuplicateSnippet(activeSnippetId)
            if newId then
                local s = EE:GetSnippet(newId)
                updateStatusMessage(format(L["EDITOR_STATUS_SNIPPET_DUPLICATED"], s and s.name or ""))
                refreshSnippetList()
                tab:SwitchToSnippet(newId, true)
            end
        end,
    })
    dupBtn:SetPoint("LEFT", renameBtn, "RIGHT", xs, 0)

    local saveBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = SAVE,
        height = btnH,
        onClick = function()
            tab:SaveCurrentSnippet()
        end,
    })
    saveBtn:SetPoint("LEFT", dupBtn, "RIGHT", xs, 0)

    local deleteBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = DELETE,
        height = btnH,
        danger = true,
        onClick = function()
            if activeSnippetId then
                tab:ShowDeleteConfirm(activeSnippetId)
            end
        end,
    })
    deleteBtn:SetPoint("LEFT", saveBtn, "RIGHT", xs, 0)

    local runBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["EDITOR_BTN_RUN"],
        height = btnH,
        onClick = function()
            tab:RunCurrentSnippet()
        end,
    })
    runBtn:SetPoint("TOPRIGHT", tab, "TOPRIGHT", -pad, -pad)

    local autoSaveBox
    local stopAutoSaveTicker, startAutoSaveTicker

    stopAutoSaveTicker = function()
        if autoSaveTicker then
            autoSaveTicker:Cancel()
            autoSaveTicker = nil
        end
    end

    startAutoSaveTicker = function()
        stopAutoSaveTicker()
        local edb = getDB()
        local interval = edb and edb.autoSaveInterval
        if not interval then return end
        autoSaveTicker = C_Timer.NewTicker(interval * 60, function()
            if activeSnippetId and tab.editBox then
                local snippet = EE:GetSnippet(activeSnippetId)
                if snippet and not snippet.untitled and EE:IsModified(activeSnippetId, tab.editBox:GetText()) then
                    tab:SaveCurrentSnippet()
                end
            end
        end)
    end

    local function clampAutoSaveInterval()
        local edb = getDB()
        if not edb or not edb.autoSaveInterval then return end
        local val = tonumber(autoSaveBox:GetText()) or 5
        if val < 1 then val = 1 end
        if val > 60 then val = 60 end
        edb.autoSaveInterval = val
        autoSaveBox:SetText(tostring(val))
        OneWoW_GUI:BindThemeColor(autoSaveBox, "text", "TEXT_PRIMARY")
        startAutoSaveTicker()
    end

    autoSaveBox = OneWoW_GUI:CreateEditBox(tab, {
        width = 30,
        height = btnH,
        maxLetters = 2,
        onEnterPressed = function(myself)
            myself:ClearFocus()
            clampAutoSaveInterval()
        end,
    })
    autoSaveBox:SetNumeric(true)
    autoSaveBox:Hide()
    autoSaveBox:HookScript("OnEditFocusLost", clampAutoSaveInterval)

    local autoSaveBtn
    local function refreshAutoSaveLayout()
        local edb = getDB()
        local interval = edb and edb.autoSaveInterval
        autoSaveBtn:ClearAllPoints()
        if interval then
            autoSaveBox:ClearAllPoints()
            autoSaveBox:SetPoint("RIGHT", runBtn, "LEFT", -pad, 0)
            autoSaveBox:SetText(tostring(interval))
            OneWoW_GUI:BindThemeColor(autoSaveBox, "text", "TEXT_PRIMARY")
            autoSaveBox:Show()
            autoSaveBtn:SetPoint("RIGHT", autoSaveBox, "LEFT", -xs, 0)
            autoSaveBtn:SetActive(true)
        else
            autoSaveBox:Hide()
            autoSaveBtn:SetPoint("RIGHT", runBtn, "LEFT", -pad, 0)
            autoSaveBtn:SetActive(false)
        end
    end

    autoSaveBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["EDITOR_BTN_AUTOSAVE"],
        height = btnH,
        toggleable = true,
        onClick = function()
            local edb = getDB()
            if not edb then return end
            if edb.autoSaveInterval then
                edb.autoSaveInterval = nil
                stopAutoSaveTicker()
            else
                edb.autoSaveInterval = 5
                startAutoSaveTicker()
            end
            refreshAutoSaveLayout()
        end,
    })
    autoSaveBtn:SetPoint("RIGHT", runBtn, "LEFT", -pad, 0)

    local indentDrop = OneWoW_GUI:CreateDropdown(tab, { width = btnH * 4, height = btnH, text = "" })
    addDropdownSetText(indentDrop)
    local sizeDrop = OneWoW_GUI:CreateDropdown(tab, { width = btnH * 4, height = btnH, text = "" })
    addDropdownSetText(sizeDrop)
    sizeDrop:SetPoint("RIGHT", autoSaveBtn, "LEFT", -pad, 0)
    indentDrop:SetPoint("RIGHT", sizeDrop, "LEFT", -xs, 0)

    local function syncCodeDropdowns()
        indentDrop:SetText(indentLabel(getIndentSize()))
        sizeDrop:SetText(fontSizeLabel(getFontSize()))
        fitDropdown(indentDrop)
        fitDropdown(sizeDrop)
    end

    OneWoW_GUI:AttachFilterMenu(indentDrop, {
        searchable = false,
        menuHeight = 140,
        getActiveValue = function()
            return getIndentSize()
        end,
        buildItems = function()
            local items = {}
            for _, size in ipairs(INDENT_SIZES) do
                tinsert(items, { value = size, text = tostring(size) })
            end
            return items
        end,
        onSelect = function(size)
            local edb = getDB()
            if edb then edb.indentSize = size end
            if ES and tab.editBox then
                ES.setTabWidth(tab.editBox, size)
                if activeSnippetId then
                    local code = tab.editBox:GetText()
                    if code and code ~= "" then
                        local reformatted = ES.indentCode(code, size)
                        tab.editBox:SetText(reformatted)
                        ES.forceDirty(tab.editBox)
                        if updateGutter then updateGutter() end
                    end
                    EE:SetSnippetIndent(activeSnippetId, size)
                end
            end
            syncCodeDropdowns()
        end,
    })

    OneWoW_GUI:AttachFilterMenu(sizeDrop, {
        searchable = false,
        menuHeight = 180,
        getActiveValue = function()
            return getFontSize()
        end,
        buildItems = function()
            local items = {}
            for _, size in ipairs(FONT_SIZES) do
                tinsert(items, { value = size, text = tostring(size) })
            end
            return items
        end,
        onSelect = function(size)
            local edb = getDB()
            if edb then edb.fontSize = size end
            if updateFontSize then updateFontSize(size) end
            syncCodeDropdowns()
        end,
    })

    local statusMsgFS, lnColFS, syntaxErrFS
    local statusBar = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = PANEL_BACKDROP.backdrop,
        bgColor = PANEL_BACKDROP.bgColor,
        borderColor = PANEL_BACKDROP.borderColor,
        height = STATUS_BAR_H,
    })
    statusBar:ClearAllPoints()
    statusBar:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)
    statusBar:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)

    statusMsgFS = OneWoW_GUI:CreateFS(statusBar, 12)
    statusMsgFS:SetPoint("LEFT", statusBar, "LEFT", pad, 0)
    statusMsgFS:SetJustifyH("LEFT")
    statusMsgFS:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(statusMsgFS, "text", "TEXT_MUTED")
    statusMsgFS:SetText("")

    lnColFS = OneWoW_GUI:CreateFS(statusBar, 12)
    lnColFS:SetPoint("RIGHT", statusBar, "RIGHT", -pad, 0)
    lnColFS:SetJustifyH("RIGHT")
    lnColFS:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(lnColFS, "text", "TEXT_MUTED")
    lnColFS:SetText("")

    syntaxErrFS = OneWoW_GUI:CreateFS(statusBar, 12)
    syntaxErrFS:SetPoint("LEFT", statusMsgFS, "RIGHT", xs, 0)
    syntaxErrFS:SetPoint("RIGHT", lnColFS, "LEFT", -xs, 0)
    syntaxErrFS:SetJustifyH("LEFT")
    syntaxErrFS:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(syntaxErrFS, "text", "TEXT_FEATURES_DISABLED")
    syntaxErrFS:SetText("")

    local function measureStatusHeight()
        local prev = statusMsgFS:GetText()
        statusMsgFS:SetText("Ag")
        local h = statusMsgFS:GetStringHeight()
        statusMsgFS:SetText(prev or "")
        if not h or h < 1 then h = STATUS_BAR_H end
        return ceil(h + xs)
    end
    statusBar:SetHeight(measureStatusHeight())

    local db = getDB()
    local leftPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = PANEL_BACKDROP.backdrop,
        bgColor = PANEL_BACKDROP.bgColor,
        borderColor = PANEL_BACKDROP.borderColor,
        width = db and db.leftPaneWidth or LEFT_DEFAULT,
        height = 100,
    })
    leftPanel:ClearAllPoints()
    leftPanel:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -(pad + btnH + xs))
    leftPanel:SetPoint("BOTTOM", statusBar, "TOP", 0, 0)
    leftPanel:SetWidth(db and db.leftPaneWidth or LEFT_DEFAULT)

    local rightPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = PANEL_BACKDROP.backdrop,
        bgColor = PANEL_BACKDROP.bgColor,
        borderColor = PANEL_BACKDROP.borderColor,
        width = 100,
        height = 100,
    })

    local paneDivider = OneWoW_GUI:CreateVerticalPaneResizer({
        parent = tab,
        leftPanel = leftPanel,
        rightPanel = rightPanel,
        dividerWidth = DIVIDER_W,
        leftMinWidth = LEFT_MIN,
        rightMinWidth = RIGHT_MIN,
        splitPadding = DIVIDER_W + pad,
        bottomOuterInset = statusBar:GetHeight() + pad,
        rightOuterInset = pad,
        onWidthChanged = function(w)
            local edb = getDB()
            if edb then edb.leftPaneWidth = w end
        end,
    })

    local editorPanel = OneWoW_GUI:CreateLayoutFrame(rightPanel)
    editorPanel:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", 0, 0)
    editorPanel:SetPoint("RIGHT", rightPanel, "RIGHT", 0, 0)
    local savedOutputH = db and db.outputHeight
    editorPanel:SetHeight(EDITOR_MIN_H)

    local initialLayoutDone = false
    rightPanel:HookScript("OnSizeChanged", function(_, _, h)
        if initialLayoutDone or not h or h < 1 then return end
        initialLayoutDone = true
        local outputH = savedOutputH or OUTPUT_DEFAULT_H
        if outputH < OUTPUT_MIN_H then outputH = OUTPUT_MIN_H end
        local topH = max(EDITOR_MIN_H, h - outputH - DIVIDER_W)
        editorPanel:SetHeight(topH)
    end)

    local outputPanel = OneWoW_GUI:CreateFrame(rightPanel, {
        shadow = true,
        backdrop = PANEL_BACKDROP.backdrop,
        bgColor = PANEL_BACKDROP.bgColor,
        borderColor = PANEL_BACKDROP.borderColor,
        height = OUTPUT_DEFAULT_H,
    })

    OneWoW_GUI:CreateHorizontalPaneResizer({
        parent = rightPanel,
        topPanel = editorPanel,
        bottomPanel = outputPanel,
        dividerHeight = DIVIDER_W,
        topMinHeight = EDITOR_MIN_H,
        bottomMinHeight = OUTPUT_MIN_H,
        onHeightChanged = function(h)
            local edb = getDB()
            if edb then edb.outputHeight = h end
        end,
    })

    local function paintSurface(frame, color)
        local tex = frame:CreateTexture(nil, "BACKGROUND")
        tex:SetAllPoints()
        tex:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
        return tex
    end

    local gutterFrame = OneWoW_GUI:CreateLayoutFrame(editorPanel)
    gutterFrame:SetClipsChildren(true)
    gutterFrame:SetWidth(GUTTER_MIN_W)
    paintSurface(gutterFrame, GUTTER_BG)

    -- Line numbers track the editor font size, so this string is not a chrome label.
    local gutterHex = tonumber(D.MONOKAI.GUTTER_TEXT, 16)
    local gutterFS = OneWoW_GUI:CreateFixedFS(gutterFrame, getFont(), getFontSize(), "", {
        math.floor(gutterHex / 65536) % 256 / 255,
        math.floor(gutterHex / 256) % 256 / 255,
        gutterHex % 256 / 255,
        1,
    })
    gutterFS:SetJustifyH("LEFT")
    gutterFS:SetJustifyV("TOP")
    gutterFS:SetPoint("TOPRIGHT", gutterFrame, "TOPRIGHT", -xs, -pad)
    gutterFS:SetPoint("LEFT", gutterFrame, "LEFT", xs, 0)

    local editorBg = OneWoW_GUI:CreateLayoutFrame(editorPanel)
    paintSurface(editorBg, MONOKAI_BG)

    local findBar = OneWoW_GUI:CreateFrame(editorPanel, {
        shadow = true,
        backdrop = PANEL_BACKDROP.backdrop,
        bgColor = PANEL_BACKDROP.bgColor,
        borderColor = PANEL_BACKDROP.borderColor,
        height = btnH + xs * 2,
    })
    findBar:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 0, 0)
    findBar:SetPoint("RIGHT", editorPanel, "RIGHT", 0, 0)
    findBar:Hide()

    local findBox = OneWoW_GUI:CreateEditBox(findBar, {
        width = 150,
        height = btnH,
        placeholderText = L["EDITOR_FIND_PLACEHOLDER"],
        onEnterPressed = function()
            doFindNext()
        end,
    })
    findBox:SetPoint("LEFT", findBar, "LEFT", xs, 0)

    local findNextBtn = OneWoW_GUI:CreateFitTextButton(findBar, {
        text = NEXT,
        height = btnH,
        onClick = function()
            doFindNext()
        end,
    })
    findNextBtn:SetPoint("LEFT", findBox, "RIGHT", xs, 0)

    local findPrevBtn = OneWoW_GUI:CreateFitTextButton(findBar, {
        text = PREV,
        height = btnH,
        onClick = function()
            doFindPrev()
        end,
    })
    findPrevBtn:SetPoint("LEFT", findNextBtn, "RIGHT", xs, 0)

    local replaceBox = OneWoW_GUI:CreateEditBox(findBar, {
        width = 120,
        height = btnH,
        placeholderText = L["EDITOR_REPLACE_PLACEHOLDER"],
    })
    replaceBox:SetPoint("LEFT", findPrevBtn, "RIGHT", pad, 0)

    local replaceBtn = OneWoW_GUI:CreateFitTextButton(findBar, {
        text = REPLACE,
        height = btnH,
        onClick = function()
            doReplaceNext()
        end,
    })
    replaceBtn:SetPoint("LEFT", replaceBox, "RIGHT", xs, 0)

    local replaceAllBtn = OneWoW_GUI:CreateFitTextButton(findBar, {
        text = ALL,
        height = btnH,
        onClick = function()
            doReplaceAll()
        end,
    })
    replaceAllBtn:SetPoint("LEFT", replaceBtn, "RIGHT", xs, 0)

    local findCloseBtn = OneWoW_GUI:CreateFitTextButton(findBar, {
        text = CLOSE,
        height = btnH,
        onClick = function()
            closeFindBar()
        end,
    })
    findCloseBtn:SetPoint("RIGHT", findBar, "RIGHT", -xs, 0)

    updateFindBarLayout = function()
        gutterFrame:ClearAllPoints()
        gutterFrame:SetPoint("BOTTOM", editorPanel, "BOTTOM", 0, 0)
        if findBarVisible then
            findBar:Show()
            gutterFrame:SetPoint("TOPLEFT", findBar, "BOTTOMLEFT", 0, 0)
        else
            findBar:Hide()
            gutterFrame:SetPoint("TOPLEFT", editorPanel, "TOPLEFT", 0, 0)
        end
        editorBg:ClearAllPoints()
        editorBg:SetPoint("TOPLEFT", gutterFrame, "TOPRIGHT", 0, 0)
        editorBg:SetPoint("BOTTOMRIGHT", editorPanel, "BOTTOMRIGHT", 0, 0)
    end
    updateFindBarLayout()

    closeFindBar = function()
        findBarVisible = false
        updateFindBarLayout()
        if editBox and editBox:IsShown() then
            editBox:SetFocus()
        end
    end
    findBox:HookScript("OnEscapePressed", closeFindBar)
    replaceBox:HookScript("OnEscapePressed", closeFindBar)

    scrollFrame, editBox = OneWoW_GUI:CreateScrollEditBox(editorBg, {
        font = getFont(),
        fontSize = getFontSize(),
        maxLetters = 0,
        textColor = EDITOR_TEXT_COLOR,
        textInsets = { xs, xs, xs, xs },
    })
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", editorBg, "TOPLEFT", xs, -xs)
    scrollFrame:SetPoint("BOTTOMRIGHT", editorBg, "BOTTOMRIGHT", -xs, xs)
    tab.editBox = editBox

    local noSnippetMsg = OneWoW_GUI:CreateFS(editorBg, 12)
    noSnippetMsg:SetPoint("CENTER", editorBg, "CENTER", 0, 0)
    noSnippetMsg:SetJustifyH("CENTER")
    noSnippetMsg:SetWordWrap(true)
    noSnippetMsg:SetText(L["EDITOR_MSG_NO_SNIPPET"])
    OneWoW_GUI:BindThemeColor(noSnippetMsg, "text", "TEXT_MUTED")

    local outputLabel = OneWoW_GUI:CreateFS(outputPanel, 12)
    outputLabel:SetJustifyH("LEFT")
    outputLabel:SetWordWrap(false)
    outputLabel:SetText(L["EDITOR_LABEL_OUTPUT"])
    OneWoW_GUI:BindThemeColor(outputLabel, "text", "TEXT_MUTED")

    local outputScroll = CreateFrame("ScrollingMessageFrame", nil, outputPanel)
    outputScroll:SetFont(getFont(), getFontSize(), "")
    outputScroll:SetJustifyH("LEFT")
    outputScroll:SetMaxLines(500)
    outputScroll:SetFading(false)
    outputScroll:SetInsertMode(SCROLLING_MESSAGE_FRAME_INSERT_MODE_BOTTOM)
    outputScroll:EnableMouseWheel(true)
    OneWoW_GUI:BindThemeColor(outputScroll, "text", "TEXT_MUTED")
    outputScroll:SetScript("OnMouseWheel", function(myself, delta)
        if delta > 0 then
            myself:ScrollUp()
        else
            myself:ScrollDown()
        end
    end)

    local outputBuffer = {}

    local function addOutput(msg, msgType)
        if not msg then return end
        tinsert(outputBuffer, tostring(msg))
        local color
        if msgType == "error" then
            color = "|cFFFF0000"
        elseif msgType == "success" then
            color = "|cFF00FF00"
        else
            color = "|cFF999999"
        end
        outputScroll:AddMessage(color .. tostring(msg) .. "|r")
    end

    local clearOutputBtn = OneWoW_GUI:CreateFitTextButton(outputPanel, {
        text = L["EDITOR_BTN_CLEAR_OUTPUT"],
        height = btnH,
        onClick = function()
            outputScroll:Clear()
            wipe(outputBuffer)
        end,
    })

    local copyOutputBtn = OneWoW_GUI:CreateFitTextButton(outputPanel, {
        text = L["COPY_DEFAULT_TITLE"],
        height = btnH,
        onClick = function()
            if #outputBuffer == 0 then return end
            ns:CopyToClipboard(table.concat(outputBuffer, "\n"), L["EDITOR_LABEL_OUTPUT"])
        end,
    })

    local commandBox = OneWoW_GUI:CreateEditBox(outputPanel, {
        height = btnH,
        placeholderText = L["EDITOR_PROMPT_COMMAND"],
        onEnterPressed = function(myself)
            local text = myself:GetSearchText()
            if not text or text == "" then
                myself:ClearFocus()
                return
            end
            addOutput("> " .. text, "print")
            EE:RunCommand(text)
            myself:SetText("")
            myself:ClearFocus()
        end,
    })

    EE:SetOutputHandler(addOutput)

    local function layoutOutputChrome()
        clearOutputBtn:ClearAllPoints()
        clearOutputBtn:SetPoint("TOPRIGHT", outputPanel, "TOPRIGHT", -pad, -pad)
        copyOutputBtn:ClearAllPoints()
        copyOutputBtn:SetPoint("RIGHT", clearOutputBtn, "LEFT", -xs, 0)
        outputLabel:ClearAllPoints()
        outputLabel:SetPoint("TOPLEFT", outputPanel, "TOPLEFT", pad, -pad)
        outputLabel:SetPoint("BOTTOMRIGHT", copyOutputBtn, "BOTTOMLEFT", -xs, 0)
        outputLabel:SetJustifyV("MIDDLE")
        local headerH = (clearOutputBtn:GetHeight() or toolbarH) + pad * 2
        commandBox:ClearAllPoints()
        commandBox:SetPoint("BOTTOMLEFT", outputPanel, "BOTTOMLEFT", pad, pad)
        commandBox:SetPoint("BOTTOMRIGHT", outputPanel, "BOTTOMRIGHT", -pad, pad)
        outputScroll:ClearAllPoints()
        outputScroll:SetPoint("TOPLEFT", outputPanel, "TOPLEFT", pad, -headerH)
        outputScroll:SetPoint("BOTTOMRIGHT", commandBox, "TOPRIGHT", 0, xs)
    end

    updateFontSize = function(sz)
        local font = getFont()
        editBox:SetFont(font, sz, "")
        gutterFS:SetFont(font, sz, "")
        outputScroll:SetFont(font, sz, "")
        OneWoW_GUI:SetFontBaseSize(editBox, sz)
        OneWoW_GUI:SetFontBaseSize(gutterFS, sz)
        OneWoW_GUI:SetFontBaseSize(outputScroll, sz)
    end

    updateStatusMessage = function(msg)
        if statusClearTimer then
            statusClearTimer:Cancel()
            statusClearTimer = nil
        end
        statusMsgFS:SetText(msg or "")
        if msg and msg ~= "" then
            statusClearTimer = C_Timer.NewTimer(STATUS_CLEAR_DELAY, function()
                statusMsgFS:SetText("")
                statusClearTimer = nil
            end)
        end
    end

    local function restorePlainCursor(plainCursor)
        if plainCursor < 0 then
            plainCursor = 0
        end
        local rawCursor = plainCursor
        if ES and ES.plainRangeToRaw then
            local _, mappedCursor = ES.plainRangeToRaw(editBox, plainCursor, plainCursor)
            rawCursor = mappedCursor
        end
        editBox:SetCursorPosition(rawCursor)
        updateLnCol()
    end

    local function highlightPlainRange(plainStart, plainEnd)
        editBox:SetFocus()
        if plainEnd < plainStart then
            local plainCursor = plainStart - 1
            if plainCursor < 0 then
                plainCursor = 0
            end
            restorePlainCursor(plainCursor)
            editBox:HighlightText(editBox:GetCursorPosition(), editBox:GetCursorPosition())
            return
        end
        local rawStart, rawEnd
        if ES then
            rawStart, rawEnd = ES.plainRangeToRaw(editBox, plainStart - 1, plainEnd)
        else
            rawStart, rawEnd = plainStart - 1, plainEnd
        end
        editBox:SetCursorPosition(rawEnd)
        editBox:HighlightText(rawStart, rawEnd)
    end

    local function queueUndoSnapshot(snippetId, text)
        if not snippetId or not text then return end

        local now = GetTime()
        if now - lastUndoTime >= UNDO_DEBOUNCE then
            EE:QueueUndo(snippetId, text)
            lastUndoTime = now
            clearPendingUndo()
            return
        end

        pendingUndoText = text
        if pendingUndoTimer then
            pendingUndoTimer:Cancel()
        end

        pendingUndoTimer = C_Timer.NewTimer(UNDO_DEBOUNCE, function()
            pendingUndoTimer = nil
            if activeSnippetId ~= snippetId or not pendingUndoText then
                pendingUndoText = nil
                return
            end
            EE:QueueUndo(snippetId, pendingUndoText)
            pendingUndoText = nil
            lastUndoTime = GetTime()
        end)
    end

    updateLnCol = function()
        if not activeSnippetId then
            lnColFS:SetText("")
            return
        end
        local plainPos = ES and ES.getPlainCursorPos(editBox) or editBox:GetCursorPosition()
        local text = editBox:GetText()
        local line = 1
        local col = plainPos + 1
        local pos = 0
        for lineText in text:gmatch("([^\n]*)\n") do
            local lineEnd = pos + #lineText + 1
            if plainPos < lineEnd then
                col = plainPos - pos + 1
                break
            end
            pos = lineEnd
            line = line + 1
        end
        if pos <= plainPos then
            col = plainPos - pos + 1
        end
        lnColFS:SetText(format(L["EDITOR_STATUS_LN_COL"], line, col))
    end

    local function doSyntaxCheck()
        if not activeSnippetId then
            syntaxErrFS:SetText("")
            return
        end
        local text = editBox:GetText()
        if text == lastCheckedText then return end
        lastCheckedText = text
        local fn, err = loadstring(text, "syntax_check")
        if fn then
            syntaxErrFS:SetText("")
            if errorLine then
                errorLine = nil
                updateGutter()
            end
        else
            local msg = err or ""
            msg = msg:gsub("^%[string \"syntax_check\"%]:", "")
            syntaxErrFS:SetText(msg)
        end
    end

    local function resetSyntaxCheck()
        syntaxErrFS:SetText("")
        lastCheckedText = nil
        syntaxCheckDirty = false
        if syntaxCheckTimer then
            syntaxCheckTimer:Cancel()
            syntaxCheckTimer = nil
        end
    end

    local function scheduleSyntaxCheck()
        syntaxCheckDirty = true
        if syntaxCheckTimer then
            syntaxCheckTimer:Cancel()
        end
        syntaxCheckTimer = C_Timer.NewTimer(SYNTAX_CHECK_DEBOUNCE, function()
            syntaxCheckTimer = nil
            if syntaxCheckDirty then
                syntaxCheckDirty = false
                doSyntaxCheck()
            end
        end)
    end

    updateGutter = function()
        if not tab.editBox then return end
        local text = ES and ES.getPlainTextForSearch(editBox) or editBox:GetText()
        local lines = {}
        local count = 1
        local gutterColor = D.MONOKAI.GUTTER_TEXT
        local errColor = D.MONOKAI.ERROR_LINE

        for _ in text:gmatch("([^\n]*)\n") do
            if count == errorLine then
                tinsert(lines, "|cFF" .. errColor .. count .. "|r")
            else
                tinsert(lines, "|cFF" .. gutterColor .. count .. "|r")
            end
            count = count + 1
        end

        if count == errorLine then
            tinsert(lines, "|cFF" .. errColor .. count .. "|r")
        else
            tinsert(lines, "|cFF" .. gutterColor .. count .. "|r")
        end

        gutterFS:SetText(table.concat(lines, "\n"))

        local digits = max(2, #tostring(count))
        local numbered = gutterFS:GetText()
        gutterFS:SetText(string.rep("8", digits))
        local textW = gutterFS:GetStringWidth() or 0
        gutterFS:SetText(numbered)
        local gutterW = max(GUTTER_MIN_W, ceil(textW + xs * 2))
        gutterFrame:SetWidth(gutterW)
    end

    local function syncGutterScroll()
        local offset = scrollFrame:GetVerticalScroll()
        gutterFS:ClearAllPoints()
        gutterFS:SetPoint("TOPRIGHT", gutterFrame, "TOPRIGHT", -xs, -pad + offset)
        gutterFS:SetPoint("LEFT", gutterFrame, "LEFT", xs, 0)
    end

    scrollFrame:HookScript("OnVerticalScroll", function()
        syncGutterScroll()
    end)

    editBox:SetScript("OnCursorChanged", function(myself, x, y, w, h)
        ScrollingEdit_OnCursorChanged(myself, x, y, w, h)
        updateGutter()
        updateLnCol()
    end)

    editBox:SetScript("OnTextSet", function()
        updateGutter()
    end)

    local rowProbe = OneWoW_GUI:CreateFS(leftPanel, 12)
    rowProbe:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", pad, -pad)
    rowProbe:SetAlpha(0)
    rowProbe:SetWordWrap(false)
    rowProbe:SetText("Ag")

    local function measureEditorRow()
        local prev = rowProbe:GetText()
        rowProbe:SetText("Ag")
        local h = rowProbe:GetStringHeight()
        rowProbe:SetText(prev or "")
        if not h or h < 1 then h = 12 end
        local rowH = ceil(h + xs)
        if rowH < 12 then rowH = 12 end
        return rowH
    end

    local function rebuildListEntries()
        wipe(listEntries)
        local edb = getDB()
        if not edb then return end
        for _, catName in ipairs(EE:GetCategories()) do
            local snippets = EE:GetSnippetsByCategory(catName)
            local collapsed = edb.categoryCollapsed[catName] and true or false
            tinsert(listEntries, {
                kind = "category",
                name = catName,
                count = #snippets,
                collapsed = collapsed,
            })
            if not collapsed then
                for _, snippet in ipairs(snippets) do
                    tinsert(listEntries, {
                        kind = "snippet",
                        snippet = snippet,
                    })
                end
            end
        end
    end

    local function paintListRow(row, entry)
        if not entry then return end
        row.entry = entry
        if entry.kind == "category" then
            row.indicator:Hide()
            row.nameLabel:Hide()
            row.arrow:Show()
            row.catLabel:Show()
            row.countLabel:Show()
            row.arrow:SetText(entry.collapsed and "+" or "-")
            row.catLabel:SetText(entry.name or "-")
            row.countLabel:SetText("(" .. entry.count .. ")")
            OneWoW_GUI:BindThemeColor(row.bg, "texture", "BG_TERTIARY")
            OneWoW_GUI:BindThemeColor(row.arrow, "text", "TEXT_MUTED")
            OneWoW_GUI:BindThemeColor(row.catLabel, "text", "TEXT_PRIMARY")
            OneWoW_GUI:BindThemeColor(row.countLabel, "text", "TEXT_MUTED")
            return
        end

        local snippet = entry.snippet
        local isActive = snippet.id == activeSnippetId
        local compareText = isActive and editBox:GetText() or snippet.code
        local isModified = EE:IsModified(snippet.id, compareText)
        row.indicator:Show()
        row.arrow:Hide()
        row.catLabel:Hide()
        row.countLabel:Hide()
        row.nameLabel:Show()
        row.nameLabel:SetText(snippet.name or "-")
        local bgKey = isActive and "BG_ACTIVE" or "BG_SECONDARY"
        local textKey = isActive and "TEXT_ACCENT" or "TEXT_PRIMARY"
        OneWoW_GUI:BindThemeColor(row.bg, "texture", bgKey)
        OneWoW_GUI:BindThemeColor(row.nameLabel, "text", textKey)
        OneWoW_GUI:BindThemeColor(row.indicator, "texture", isModified and "TEXT_FEATURES_DISABLED" or bgKey)
    end

    local listHost = OneWoW_GUI:CreateLayoutFrame(leftPanel)
    listHost:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", 0, -(pad + btnH + pad))
    listHost:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", 0, 0)

    local newCatBtn = OneWoW_GUI:CreateFitTextButton(leftPanel, {
        text = L["NEW_CATEGORY"],
        height = btnH,
        onClick = function()
            tab:ShowNewCategoryDialog()
        end,
    })
    newCatBtn:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", pad, -pad)

    local helpBtn = OneWoW_GUI:CreateFitTextButton(leftPanel, {
        text = HELP_LABEL,
        height = btnH,
        onClick = function()
            tab:ShowShortcutsDialog()
        end,
    })
    helpBtn:SetPoint("TOPRIGHT", leftPanel, "TOPRIGHT", -pad, -pad)

    listRowH = measureEditorRow()
    listAPI = OneWoW_GUI:CreateVirtualizer(listHost, {
        name = "DevToolEditorSnippetScroll",
        rowHeight = 12,
        minRowHeight = 12,
        getRowHeight = function()
            return listRowH
        end,
        rowInset = GUI.SCROLLBAR_WIDTH,
        getCount = function()
            return #listEntries
        end,
        getEntry = function(index)
            return listEntries[index]
        end,
        createRow = function(content)
            local row = OneWoW_GUI:CreateChromeButton(content, {
                chrome = false,
                height = listRowH,
                clicks = { "LeftButtonUp", "RightButtonUp" },
            })
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.indicator = row:CreateTexture(nil, "ARTWORK")
            row.indicator:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
            row.indicator:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
            row.indicator:SetWidth(pad)
            row.arrow = OneWoW_GUI:CreateFS(row, 12)
            row.arrow:SetPoint("LEFT", row, "LEFT", xs, 0)
            row.arrow:SetJustifyH("LEFT")
            row.arrow:SetWordWrap(false)
            row.catLabel = OneWoW_GUI:CreateFS(row, 12)
            row.catLabel:SetPoint("LEFT", row.arrow, "RIGHT", xs, 0)
            row.catLabel:SetJustifyH("LEFT")
            row.catLabel:SetWordWrap(false)
            row.countLabel = OneWoW_GUI:CreateFS(row, 12)
            row.countLabel:SetPoint("RIGHT", row, "RIGHT", -xs, 0)
            row.countLabel:SetJustifyH("RIGHT")
            row.countLabel:SetWordWrap(false)
            row.nameLabel = OneWoW_GUI:CreateFS(row, 12)
            row.nameLabel:SetPoint("LEFT", row.indicator, "RIGHT", xs, 0)
            row.nameLabel:SetPoint("RIGHT", row, "RIGHT", -xs, 0)
            row.nameLabel:SetJustifyH("LEFT")
            row.nameLabel:SetWordWrap(false)
            OneWoW_GUI:HandleButton(row, {
            onClick = function(myself, button)
                local entry = myself.entry
                if not entry then return end
                if entry.kind == "category" then
                    if button == "RightButton" then
                        local catName = entry.name
                        if catName == getDefaultCategoryName() then return end
                        OneWoW_GUI:ShowContextMenu(myself, {
                            { label = L["EDITOR_CTX_RENAME_CATEGORY"], action = function()
                                tab:ShowCategoryRenameDialog(catName)
                            end },
                            { label = L["EDITOR_CTX_DELETE_CATEGORY"], action = function()
                                tab:ShowCategoryDeleteConfirm(catName)
                            end },
                        })
                        return
                    end
                    local edb = getDB()
                    if not edb then return end
                    edb.categoryCollapsed[entry.name] = not edb.categoryCollapsed[entry.name]
                    refreshSnippetList()
                    return
                end
                local snippetId = entry.snippet.id
                if button == "RightButton" then
                    local snippet = EE:GetSnippet(snippetId)
                    if not snippet then return end
                    local moveEntries = {}
                    for _, cat in ipairs(EE:GetCategories()) do
                        if cat ~= snippet.category then
                            tinsert(moveEntries, {
                                label = cat,
                                action = function()
                                    if EE:MoveSnippet(snippetId, cat) then
                                        refreshSnippetList()
                                    else
                                        updateStatusMessage(format(L["EDITOR_ERROR_SNIPPET_MOVE_EXISTS"], cat))
                                    end
                                end,
                            })
                        end
                    end
                    local entries = {
                        { label = L["RENAME"], action = function()
                            tab:ShowRenameDialog(snippetId)
                        end },
                        { label = L["DUPLICATE"], action = function()
                            local newId = EE:DuplicateSnippet(snippetId)
                            if newId then
                                local duplicatedSnippet = EE:GetSnippet(newId)
                                updateStatusMessage(format(L["EDITOR_STATUS_SNIPPET_DUPLICATED"], duplicatedSnippet and duplicatedSnippet.name or ""))
                                refreshSnippetList()
                                tab:SwitchToSnippet(newId, true)
                            end
                        end },
                        { kind = "submenu", label = L["EDITOR_CTX_MOVE_TO"] },
                        { label = DELETE, action = function()
                            tab:ShowDeleteConfirm(snippetId)
                        end },
                    }
                    local menu
                    entries[3].openSub = function(row)
                        menu:ShowFlyout(1, row, moveEntries)
                    end
                    menu = OneWoW_GUI:ShowContextMenu(myself, entries)
                    return
                end
                tab:SwitchToSnippet(snippetId)
            end,
            onEnter = function(myself)
                local entry = myself.entry
                if not entry or entry.kind ~= "snippet" then return end
                if entry.snippet.id == activeSnippetId then return end
                OneWoW_GUI:BindThemeColor(myself.bg, "texture", "BG_HOVER")
            end,
            onLeave = function(myself)
                if myself.entry then
                    paintListRow(myself, myself.entry)
                end
            end,
            })
            return row
        end,
        bindRow = function(row, _, entry)
            row:SetHeight(listRowH)
            paintListRow(row, entry)
        end,
    })

    refreshSnippetList = function()
        rebuildListEntries()
        if listAPI then
            listAPI.Refresh()
        end
    end

    local function loadSnippetIntoEditor(id)
        local snippet = EE:GetSnippet(id)
        if not snippet then return end

        activeSnippetId = id
        EE:InitSavedSnapshot(id)

        local code = snippet.code or ""
        local currentIndent = getIndentSize()

        clearPendingUndo()
        editBox:SetText(code)
        EE:ClearUndo(id)
        EE:QueueUndo(id, code)
        lastUndoTime = GetTime()
        errorLine = nil
        resetSyntaxCheck()

        noSnippetMsg:Hide()
        editBox:Show()
        scrollFrame:Show()
        gutterFrame:Show()

        if ES and ES.isEnabled and not ES.isEnabled(editBox) then
            ES.enable(editBox, currentIndent)
        end
        if ES then
            ES.setTabWidth(editBox, currentIndent)
            ES.forceDirty(editBox)
        end

        updateGutter()
        refreshSnippetList()
        scrollFrame:SetVerticalScroll(0)
        editBox:SetCursorPosition(0)
        editBox:HighlightText(0, 0)
        editBox:SetFocus()

        local edb = getDB()
        if edb then edb.lastOpenSnippet = id end
    end

    function tab:SwitchToSnippet(id, skipUnsavedCheck)
        if id == activeSnippetId then return end

        if not skipUnsavedCheck and activeSnippetId then
            local currentText = editBox:GetText()
            if EE:IsModified(activeSnippetId, currentText) then
                self:ShowUnsavedDialog(function()
                    EE:SaveSnippet(activeSnippetId, currentText)
                    loadSnippetIntoEditor(id)
                end, function()
                    loadSnippetIntoEditor(id)
                end)
                return
            end
        end

        loadSnippetIntoEditor(id)
    end

    function tab:SaveCurrentSnippet()
        if not activeSnippetId then return end
        local snippet = EE:GetSnippet(activeSnippetId)
        if not snippet then return end

        if snippet.untitled then
            self:ShowRenameDialog(activeSnippetId, function()
                local s = EE:GetSnippet(activeSnippetId)
                local text = editBox:GetText()
                local trimmed = (text or ""):gsub("\n+$", "\n")
                if text ~= trimmed then
                    editBox:SetText(trimmed)
                    if ES then ES.forceDirty(editBox) end
                    updateGutter()
                end
                EE:SaveSnippet(activeSnippetId, trimmed)
                doSyntaxCheck()
                updateStatusMessage(format(L["EDITOR_STATUS_SAVED"], s and s.name or ""))
                refreshSnippetList()
            end)
            return
        end

        local text = editBox:GetText()
        local trimmed = (text or ""):gsub("\n+$", "\n")
        if text ~= trimmed then
            editBox:SetText(trimmed)
            if ES then ES.forceDirty(editBox) end
            updateGutter()
        end
        EE:SaveSnippet(activeSnippetId, trimmed)
        doSyntaxCheck()
        updateStatusMessage(format(L["EDITOR_STATUS_SAVED"], snippet.name))
        refreshSnippetList()
    end

    function tab:RunCurrentSnippet()
        if not activeSnippetId then return end
        errorLine = nil
        local text = editBox:GetText()
        local snippet = EE:GetSnippet(activeSnippetId)
        local name = snippet and snippet.name or "editor"
        local ok, _, errLineNum = EE:RunSnippet(text, name)
        if ok then
            updateStatusMessage(format(L["EDITOR_STATUS_RUN_COMPLETED"], name))
        else
            errorLine = errLineNum
        end
        updateGutter()
    end

    local function trackDialog(dialog)
        activeDialog = dialog.frame
        dialog.frame:HookScript("OnHide", function()
            if activeDialog == dialog.frame then activeDialog = nil end
        end)
    end

    local function dismissActiveDialog()
        if activeDialog then
            activeDialog:Hide()
            activeDialog = nil
        end
    end

    local layingOutName = false
    layoutNameDialog = function(dialog)
        if layingOutName or not dialog or not dialog.renameBox or not dialog.errorLabel then
            return
        end
        layingOutName = true
        local content = dialog.contentFrame
        local box = dialog.renameBox
        local errLabel = dialog.errorLabel
        local width = content:GetWidth() or 0
        if width < 2 then
            width = (dialog.frame:GetWidth() or 0) - pad * 2
        end
        local inner = max(40, width - pad * 2)
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", content, "TOPLEFT", pad, -pad)
        box:SetWidth(inner)
        errLabel:ClearAllPoints()
        errLabel:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -xs)
        errLabel:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -xs)
        local errText = errLabel:GetText() or ""
        errLabel:SetText(errText)
        local errH = 0
        if errText ~= "" then
            errH = errLabel:GetStringHeight() or 0
            if errH < 1 then errH = btnH end
        end
        local boxH = box:GetHeight() or btnH
        local needed = pad + boxH + xs + errH + pad
        local have = content:GetHeight() or 0
        if have > 1 and needed > have + 0.5 then
            dialog.frame:SetHeight((dialog.frame:GetHeight() or 0) + (needed - have))
        end
        layingOutName = false
    end

    local function openNameDialog(opts)
        local dialog
        local function tryCommit()
            local box = dialog and dialog.renameBox
            if not box then return end
            local err, newName = opts.validate(box:GetText())
            local placeholder = box.placeholderText or ""
            local accepted = not err and newName and newName ~= placeholder
            if accepted and opts.commit then
                accepted = opts.commit(newName) and true or false
            end
            if accepted then
                setDialogError(dialog, "")
                dialog.frame:Hide()
                if opts.onSuccess then
                    opts.onSuccess(newName)
                end
            else
                setDialogError(dialog, err or opts.fallbackError or "")
                box:SetFocus()
            end
        end

        dialog = OneWoW_GUI:CreateDialog({
            title = opts.title,
            width = 420,
            height = 230,
            shadow = true,
            buttons = {
                { text = SAVE, onClick = function() tryCommit() end },
                { text = CANCEL, onClick = function(d) d:Hide() end },
            },
            relayout = function()
                layoutNameDialog(dialog)
            end,
        })

        local box = OneWoW_GUI:CreateEditBox(dialog.contentFrame, {
            height = btnH,
            placeholderText = opts.placeholder,
            onTextChanged = function()
                setDialogError(dialog, "")
            end,
            onEnterPressed = function()
                tryCommit()
            end,
        })
        local errLabel = OneWoW_GUI:CreateFS(dialog.contentFrame, 12)
        errLabel:SetJustifyH("LEFT")
        errLabel:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(errLabel, "text", "TEXT_FEATURES_DISABLED")
        errLabel:SetText("")
        dialog.renameBox = box
        dialog.errorLabel = errLabel
        if opts.text and opts.text ~= "" then
            box:SetText(opts.text)
            OneWoW_GUI:BindThemeColor(box, "text", "TEXT_PRIMARY")
        end
        layoutNameDialog(dialog)
        dialog.frame:HookScript("OnShow", function()
            layoutNameDialog(dialog)
            box:SetFocus()
        end)
        trackDialog(dialog)
        dialog.frame:Show()
    end

    function tab:ShowUnsavedDialog(onSave, onDiscard)
        local dialog = OneWoW_GUI:CreateConfirmDialog({
            title = L["EDITOR_UNSAVED_TITLE"],
            message = L["EDITOR_UNSAVED_MESSAGE"],
            shadow = true,
            buttons = {
                { text = SAVE, onClick = function(d) d:Hide(); if onSave then onSave() end end },
                { text = L["DISCARD"], onClick = function(d) d:Hide(); if onDiscard then onDiscard() end end },
                { text = CANCEL, onClick = function(d) d:Hide() end },
            },
        })
        trackDialog(dialog)
        dialog.frame:Show()
    end

    function tab:ShowRenameDialog(snippetId, afterRename)
        local snippet = EE:GetSnippet(snippetId)
        if not snippet then return end
        openNameDialog({
            title = L["EDITOR_RENAME_TITLE"],
            placeholder = L["EDITOR_RENAME_PLACEHOLDER"],
            text = snippet.name or "",
            validate = function(raw)
                return getSnippetRenameError(snippetId, raw)
            end,
            onSuccess = function(newName)
                EE:RenameSnippet(snippetId, newName)
                updateStatusMessage(format(L["EDITOR_STATUS_RENAMED"], newName))
                refreshSnippetList()
                if afterRename then afterRename() end
            end,
        })
    end

    function tab:ShowCategoryRenameDialog(catName)
        openNameDialog({
            title = L["EDITOR_CTX_RENAME_CATEGORY"],
            placeholder = L["EDITOR_NEW_CATEGORY_PLACEHOLDER"],
            text = catName or "",
            fallbackError = L["EDITOR_ERROR_CATEGORY_NAME_EXISTS"],
            validate = function(raw)
                return getCategoryNameError(catName, raw)
            end,
            commit = function(newName)
                return EE:RenameCategory(catName, newName)
            end,
            onSuccess = function(newName)
                updateStatusMessage(format(L["EDITOR_STATUS_CATEGORY_RENAMED"], newName))
                refreshSnippetList()
            end,
        })
    end

    function tab:ShowNewCategoryDialog()
        openNameDialog({
            title = L["NEW_CATEGORY"],
            placeholder = L["EDITOR_NEW_CATEGORY_PLACEHOLDER"],
            fallbackError = L["EDITOR_ERROR_CATEGORY_NAME_EXISTS"],
            validate = function(raw)
                return getCategoryNameError(nil, raw)
            end,
            commit = function(newName)
                return EE:CreateCategory(newName)
            end,
            onSuccess = function(newName)
                updateStatusMessage(format(L["EDITOR_STATUS_CATEGORY_CREATED"], newName))
                refreshSnippetList()
            end,
        })
    end

    function tab:ShowDeleteConfirm(snippetId)
        local snippet = EE:GetSnippet(snippetId)
        if not snippet then return end
        local deleteName = snippet.name
        local dialog = OneWoW_GUI:CreateConfirmDialog({
            title = DELETE,
            message = format(L["EDITOR_SNIPPET_DELETE_CONFIRM"], deleteName),
            shadow = true,
            buttons = {
                { text = DELETE, onClick = function(d)
                    d:Hide()
                    EE:DeleteSnippet(snippetId)
                    if activeSnippetId == snippetId then
                        clearPendingUndo()
                        activeSnippetId = nil
                        editBox:SetText("")
                        editBox:Hide()
                        scrollFrame:Hide()
                        gutterFrame:Hide()
                        noSnippetMsg:Show()
                        resetSyntaxCheck()
                        lnColFS:SetText("")
                        local edb = getDB()
                        if edb then edb.lastOpenSnippet = nil end
                    end
                    updateStatusMessage(format(L["EDITOR_STATUS_DELETED"], deleteName))
                    refreshSnippetList()
                end },
                { text = CANCEL, onClick = function(d) d:Hide() end },
            },
        })
        trackDialog(dialog)
        dialog.frame:Show()
    end

    function tab:ShowCategoryDeleteConfirm(catName)
        local dialog = OneWoW_GUI:CreateConfirmDialog({
            title = L["EDITOR_CTX_DELETE_CATEGORY"],
            message = format(L["EDITOR_CATEGORY_DELETE_CONFIRM"], catName),
            shadow = true,
            buttons = {
                { text = DELETE, onClick = function(d)
                    d:Hide()
                    EE:DeleteCategory(catName)
                    updateStatusMessage(format(L["EDITOR_STATUS_CATEGORY_DELETED"], catName))
                    refreshSnippetList()
                end },
                { text = CANCEL, onClick = function(d) d:Hide() end },
            },
        })
        trackDialog(dialog)
        dialog.frame:Show()
    end

    function tab:ShowShortcutsDialog()
        local dialog = OneWoW_GUI:CreateConfirmDialog({
            title = L["EDITOR_SHORTCUTS_TITLE"],
            message = table.concat({
                L["EDITOR_SHORTCUT_SAVE"],
                L["EDITOR_SHORTCUT_UNDO"],
                L["EDITOR_SHORTCUT_REDO"],
                L["EDITOR_SHORTCUT_FIND"],
                L["EDITOR_SHORTCUT_RUN"],
                L["EDITOR_SHORTCUT_INDENT"],
                L["EDITOR_SHORTCUT_CLOSE_FIND"],
            }, "\n"),
            shadow = true,
            buttons = {
                { text = CLOSE, onClick = function(d) d:Hide() end },
            },
        })
        trackDialog(dialog)
        dialog.frame:Show()
    end

    local function getFindPattern()
        return findBox:GetSearchText()
    end

    local function getReplacePattern()
        return replaceBox:GetSearchText()
    end

    doFindNext = function()
        local pattern = getFindPattern()
        if not pattern or pattern == "" then return end
        local text = ES and ES.getPlainTextForSearch(editBox) or editBox:GetText()
        local cursorPos = ES and ES.getPlainCursorPos(editBox) or editBox:GetCursorPosition()
        local s, e = EE:FindNext(text, pattern, cursorPos + 1, true)
        if s then
            highlightPlainRange(s, e)
        else
            updateStatusMessage(L["EDITOR_NO_MATCH"])
        end
    end

    doFindPrev = function()
        local pattern = getFindPattern()
        if not pattern or pattern == "" then return end
        local text = ES and ES.getPlainTextForSearch(editBox) or editBox:GetText()
        local cursorPos = (ES and ES.getPlainCursorPos(editBox) or editBox:GetCursorPosition()) + 1
        local searchFrom = cursorPos
        local selectedStart = cursorPos - #pattern
        if selectedStart >= 1 and strsub(text, selectedStart, cursorPos - 1) == pattern then
            searchFrom = selectedStart
        end
        local s, e = EE:FindPrevious(text, pattern, searchFrom, true)
        if s then
            highlightPlainRange(s, e)
        else
            updateStatusMessage(L["EDITOR_NO_MATCH"])
        end
    end

    doReplaceNext = function()
        if not activeSnippetId then return end
        local pattern = getFindPattern()
        local replacement = getReplacePattern()
        if not pattern or pattern == "" then return end
        local text = ES and ES.getPlainTextForSearch(editBox) or editBox:GetText()
        local cursorPos = (ES and ES.getPlainCursorPos(editBox) or editBox:GetCursorPosition()) + 1
        local searchFrom = cursorPos
        local selectedStart = cursorPos - #pattern
        if selectedStart >= 1 and strsub(text, selectedStart, cursorPos - 1) == pattern then
            searchFrom = selectedStart
        end
        local newText, replaced, replacedStart, replacedEnd = EE:ReplaceNext(text, pattern, replacement or "", searchFrom)
        if replaced then
            editBox:SetText(newText)
            if ES then ES.forceDirty(editBox) end
            updateGutter()
            updateLnCol()
            scheduleSyntaxCheck()
            highlightPlainRange(replacedStart, replacedEnd)
            local nextS, nextE = EE:FindNext(newText, pattern, replacedEnd + 1, true)
            if nextS then
                highlightPlainRange(nextS, nextE)
            else
                updateStatusMessage(L["EDITOR_NO_MATCH"])
            end
        else
            updateStatusMessage(L["EDITOR_NO_MATCH"])
        end
    end

    doReplaceAll = function()
        if not activeSnippetId then return end
        local pattern = getFindPattern()
        local replacement = getReplacePattern()
        if not pattern or pattern == "" then return end
        local text = ES and ES.getPlainTextForSearch(editBox) or editBox:GetText()
        local newText, count = EE:ReplaceAll(text, pattern, replacement or "")
        editBox:SetText(newText)
        if ES then ES.forceDirty(editBox) end
        updateGutter()
        updateLnCol()
        scheduleSyntaxCheck()
        refreshSnippetList()
        addOutput(format(L["EDITOR_REPLACE_COUNT"], count), "print")
    end

    editBox:HookScript("OnTextChanged", function(myself, userInput)
        if not userInput then return end
        updateGutter()
        updateLnCol()
        scheduleSyntaxCheck()
        if activeSnippetId then
            queueUndoSnapshot(activeSnippetId, myself:GetText())
            if refreshListTimer then refreshListTimer:Cancel() end
            refreshListTimer = C_Timer.NewTimer(COLORIZE_DEBOUNCE, function()
                refreshListTimer = nil
                if refreshSnippetList then refreshSnippetList() end
            end)
        end
    end)

    editBox:SetScript("OnKeyDown", function(myself, key)
        if IsControlKeyDown() then
            if key == "S" then
                myself:SetPropagateKeyboardInput(false)
                tab:SaveCurrentSnippet()
                return
            elseif key == "Z" then
                myself:SetPropagateKeyboardInput(false)
                if activeSnippetId then
                    clearPendingUndo()
                    local plainCursor = ES and ES.getPlainCursorPos(myself) or 0
                    local text = EE:Undo(activeSnippetId, myself:GetText())
                    if text then
                        myself:SetText(text)
                        if plainCursor > #text then plainCursor = #text end
                        restorePlainCursor(plainCursor)
                        if ES then ES.forceDirty(myself) end
                        updateGutter()
                        scheduleSyntaxCheck()
                        refreshSnippetList()
                    end
                end
                return
            elseif key == "Y" then
                myself:SetPropagateKeyboardInput(false)
                if activeSnippetId then
                    clearPendingUndo()
                    local plainCursor = ES and ES.getPlainCursorPos(myself) or 0
                    local text = EE:Redo(activeSnippetId)
                    if text then
                        myself:SetText(text)
                        if plainCursor > #text then plainCursor = #text end
                        restorePlainCursor(plainCursor)
                        if ES then ES.forceDirty(myself) end
                        updateGutter()
                        scheduleSyntaxCheck()
                        refreshSnippetList()
                    end
                end
                return
            elseif key == "F" then
                myself:SetPropagateKeyboardInput(false)
                if not findBarVisible then
                    findBarVisible = true
                    updateFindBarLayout()
                end
                findBox:SetFocus()
                return
            elseif key == "ENTER" then
                myself:SetPropagateKeyboardInput(false)
                local savedText = myself:GetText()
                local savedPos = myself:GetCursorPosition()
                C_Timer.After(0, function()
                    editBox:SetText(savedText)
                    editBox:SetCursorPosition(savedPos)
                    if ES then ES.forceDirty(editBox) end
                    updateGutter()
                end)
                tab:RunCurrentSnippet()
                return
            end
        end
    end)

    editBox:SetScript("OnEscapePressed", function()
        if findBarVisible then
            findBarVisible = false
            updateFindBarLayout()
        end
    end)

    local function layoutSnippetPane()
        newCatBtn:ClearAllPoints()
        helpBtn:ClearAllPoints()
        newCatBtn:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", pad, -pad)
        helpBtn:SetPoint("TOPRIGHT", leftPanel, "TOPRIGHT", -pad, -pad)
        local headerH = max(newCatBtn:GetHeight() or 0, helpBtn:GetHeight() or 0) + pad * 2
        listHost:ClearAllPoints()
        listHost:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", 0, -headerH)
        listHost:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", 0, 0)
    end

    local function layoutToolbar()
        local prev = newBtn.text:GetText()
        newBtn.text:SetText("Ag")
        local textH = newBtn.text:GetStringHeight() or 0
        newBtn.text:SetText(prev or "")
        toolbarH = btnH
        if textH + xs > toolbarH then
            toolbarH = ceil(textH + xs)
        end
        local buttons = {
            newBtn, renameBtn, dupBtn, saveBtn, deleteBtn, runBtn, autoSaveBtn,
            helpBtn, newCatBtn, clearOutputBtn, copyOutputBtn,
            findNextBtn, findPrevBtn, replaceBtn, replaceAllBtn, findCloseBtn,
        }
        for _, button in ipairs(buttons) do
            button:SetHeight(toolbarH)
            if button.SetFitText and button.text then
                button:SetFitText(button.text:GetText() or "")
            end
        end
        autoSaveBox:SetHeight(toolbarH)
        findBox:SetHeight(toolbarH)
        replaceBox:SetHeight(toolbarH)
        commandBox:SetHeight(toolbarH)
        indentDrop:SetHeight(toolbarH)
        sizeDrop:SetHeight(toolbarH)
    end

    local layingOutFind = false
    local function layoutFindBar()
        if layingOutFind then return end
        layingOutFind = true
        findBar:SetHeight(toolbarH + xs * 2)
        local barW = findBar:GetWidth() or 0
        if barW > 1 then
            local chrome = (findCloseBtn:GetWidth() or 0) + pad + xs * 6
                + (findNextBtn:GetWidth() or 0)
                + (findPrevBtn:GetWidth() or 0)
                + (replaceBtn:GetWidth() or 0)
                + (replaceAllBtn:GetWidth() or 0)
            local remain = barW - chrome
            if remain < btnH * 2 then remain = btnH * 2 end
            findBox:SetWidth(remain * 0.55)
            replaceBox:SetWidth(remain * 0.45)
        end
        layingOutFind = false
    end
    findBar:HookScript("OnSizeChanged", layoutFindBar)

    local function layoutEmptyMessage()
        local w = editorBg:GetWidth() or 0
        if w > pad * 2 then
            noSnippetMsg:SetWidth(w - pad * 2)
            noSnippetMsg:SetText(L["EDITOR_MSG_NO_SNIPPET"])
        end
    end

    function tab:Reflow()
        layoutToolbar()
        refreshAutoSaveLayout()
        syncCodeDropdowns()
        statusBar:SetHeight(measureStatusHeight())
        local inset = statusBar:GetHeight() + pad
        rightPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, inset)
        paneDivider:SetPoint("BOTTOM", tab, "BOTTOM", 0, inset)
        leftPanel:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -(pad + toolbarH + xs))
        layoutSnippetPane()
        listRowH = measureEditorRow()
        refreshSnippetList()
        layoutOutputChrome()
        layoutFindBar()
        updateFontSize(getFontSize())
        updateGutter()
        layoutEmptyMessage()
    end

    tab:SetScript("OnShow", function()
        loadAPIDocs()
        refreshAutoSaveLayout()
        local edb = getDB()
        if edb and edb.autoSaveInterval then startAutoSaveTicker() end
        refreshSnippetList()

        if not activeSnippetId then
            local lastId = edb and edb.lastOpenSnippet
            if lastId and EE:GetSnippet(lastId) then
                loadSnippetIntoEditor(lastId)
            else
                noSnippetMsg:Show()
                editBox:Hide()
                scrollFrame:Hide()
                gutterFrame:Hide()
                lnColFS:SetText("")
                syntaxErrFS:SetText("")
            end
        end
    end)

    local function cleanupTab()
        dismissActiveDialog()
        clearPendingUndo()
        if statusClearTimer then
            statusClearTimer:Cancel()
            statusClearTimer = nil
        end
        if syntaxCheckTimer then
            syntaxCheckTimer:Cancel()
            syntaxCheckTimer = nil
        end
        if refreshListTimer then
            refreshListTimer:Cancel()
            refreshListTimer = nil
        end
        stopAutoSaveTicker()
    end

    function tab:Teardown()
        cleanupTab()
    end

    tab:SetScript("OnHide", function()
        cleanupTab()
    end)

    tab:Reflow()
    return tab
end
