local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local function GetFontColorFromKey(fontColorKey, pinColorKey)
    return ns.Config:GetResolvedFontColor(fontColorKey, pinColorKey)
end

local function MakeLabel(parent, text, x, y)
    local lbl = OneWoW_GUI:CreateFS(parent, 12)
    lbl:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    lbl:SetText(text)
    OneWoW_GUI:BindThemeColor(lbl, "text", "TEXT_SECONDARY")
    return lbl
end

local function JournalTypeOptions(includeFarming)
    local opts = {
        { text = L["NOTE_TYPE_STANDARD"], value = "standard" },
        { text = DAILY, value = "daily" },
        { text = WEEKLY, value = "weekly" },
    }
    if includeFarming then
        opts[#opts + 1] = { text = L["NOTE_TYPE_FARMING"], value = "farming" }
    end
    return opts
end

local function CreateFilterDropdown(parent, labelPrefix, width, height, previewFont)
    local dropdown, textFS = OneWoW_GUI:CreateDropdown(parent, {
        width = width,
        height = height,
    })
    dropdown._value = nil
    dropdown._displayText = ""
    dropdown._labelPrefix = labelPrefix or ""
    dropdown._options = {}

    local function RefreshText()
        if dropdown._labelPrefix ~= "" then
            textFS:SetText(dropdown._labelPrefix .. ": " .. dropdown._displayText)
        else
            textFS:SetText(dropdown._displayText)
        end
        if previewFont then
            local fontPath
            if dropdown._value and dropdown._value ~= "default" then
                fontPath = OneWoW_GUI:GetFontByKey(dropdown._value)
            end
            OneWoW_GUI:SafeSetFont(textFS, fontPath, 11)
        end
    end

    function dropdown:SetOptions(options)
        self._options = options
    end

    function dropdown:SetSelected(value)
        for _, opt in ipairs(self._options) do
            if opt.value == value then
                self._value = value
                self._displayText = opt.text
                self._activeValue = value
                RefreshText()
                return
            end
        end
    end

    function dropdown:GetValue()
        return self._value
    end

    OneWoW_GUI:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, opt in ipairs(dropdown._options) do
                tinsert(items, {
                    value = opt.value,
                    text = opt.text,
                    rightText = opt.rightText,
                })
            end
            return items
        end,
        onSelect = function(value, displayText)
            dropdown._value = value
            dropdown._displayText = displayText
            dropdown._activeValue = value
            RefreshText()
            if dropdown.onSelect then
                dropdown.onSelect(value, displayText)
            end
        end,
        getActiveValue = function()
            return dropdown._value
        end,
    })
    return dropdown
end

function ns.UI.ShowAddNoteDialog(presetType)
    if presetType == "farming" or presetType == "item" then
        presetType = "standard"
    end
    presetType = presetType or "standard"
    local draft = { category = "General", pinColor = "hunter", noteType = presetType }
    local dialog = ns.UI.CreateThemedDialog({
        name            = "OneWoW_NotesAddNoteDialog",
        title           = L["DIALOG_ADD_NOTE_TITLE"],
        width           = 580,
        height          = 580,
        destroyOnClose  = true,
        buttons = {
            {
                text = L["BUTTON_ADD_NOTE"],
                onClick = function(dlg)
                    local noteTitle = dlg.titleInput and dlg.titleInput:GetText() or ""
                    if noteTitle == "" then
                        print("|cFFFFD100OneWoW - Notes:|r " .. L["ERROR_ENTER_NOTE_TITLE"])
                        return
                    end

                    local selectedCategory = dlg.catDD and dlg.catDD:GetValue() or "General"
                    local selectedStorage  = dlg.storeDD and dlg.storeDD:GetValue() or "account"
                    local selectedColor    = dlg.colorDD and dlg.colorDD:GetValue() or "hunter"
                    local selectedFontColor = dlg.fontColorDD and dlg.fontColorDD:GetValue() or "match"
                    local selectedFontFamily = dlg.fontFamilyDD and dlg.fontFamilyDD:GetValue() or nil
                    local selectedFontOutline = dlg.selectedFontOutline or ""
                    local selectedFontSize  = dlg.selectedFontSize or 12
                    local selectedOpacity   = dlg.selectedOpacity  or 0.9
                    local selectedNoteType  = dlg.presetType or (dlg.noteTypeDD and dlg.noteTypeDD:GetValue()) or "standard"
                    if selectedNoteType == "farming" or selectedNoteType == "item" then
                        selectedNoteType = "standard"
                    end
                    local noteContent = dlg.contentEditBox and dlg.contentEditBox:GetText() or ""

                    local noteData = {
                        content       = noteContent,
                        iconDesign    = draft.iconDesign,
                        category      = selectedCategory,
                        storage       = selectedStorage,
                        pinColor      = selectedColor,
                        fontColor     = selectedFontColor,
                        fontFamily    = selectedFontFamily,
                        fontOutline   = selectedFontOutline,
                        fontSize      = selectedFontSize,
                        opacity       = selectedOpacity,
                        type          = "Note",
                        pinEnabled    = false,
                        todos         = {},
                        tags          = {},
                        tasksOnTop    = false,
                        favorite      = false,
                        created       = GetServerTime(),
                        modified      = GetServerTime(),
                        noteType      = selectedNoteType,
                        lastReset     = 0,
                        autoPinEnabled = dlg.autoPinCheckbox and dlg.autoPinCheckbox:GetChecked() or false,
                        autoUnpinned  = false,
                        pinHideTasksUntilHover = false,
                    }

                    if ns.NotesData then
                        local noteID = ns.NotesData:AddNote(noteTitle, noteData)
                        if noteID then
                            dlg:Hide()
                            if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
                                ns.UI.notesFrame.RefreshNotesList()
                                C_Timer.After(0.1, function()
                                    if ns.UI.notesFrame.setSelectedNote then
                                        ns.UI.notesFrame.setSelectedNote(noteID)
                                    end
                                end)
                            end
                        end
                    end
                end,
            },
            { text = CANCEL, onClick = function(dlg) dlg:Hide() end },
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true
    dialog.presetType = presetType

    local content = dialog.content
    local COL1_X  = 10
    local COL2_X  = 300
    local COL_W   = 260
    local yPos    = -10
    local ROW_H   = 50
    local LBL_GAP = 18

    MakeLabel(content, L["LABEL_NOTE_TITLE"], COL1_X, yPos)
    local titleInput = OneWoW_GUI:CreateEditBox(content, {
        height = 26,
        onEnterPressed = function(myself)
            myself:ClearFocus()
        end,
    })
    titleInput:SetPoint("TOPLEFT",  content, "TOPLEFT",  COL1_X,  yPos - LBL_GAP)
    titleInput:SetWidth(COL_W)
    titleInput:SetAutoFocus(true)
    OneWoW_GUI:BindThemeColor(titleInput, "text", "TEXT_PRIMARY")
    dialog.titleInput = titleInput
    local refreshIcon = ns.UI.CreateNoteIconControls(content, {
        section = "notes", record = draft, x = COL2_X, y = yPos - LBL_GAP,
        fallback = "Interface\\Buttons\\UI-GuildButton-PublicNote-Up",
        save = function(field, value) draft[field] = value end,
    })
    yPos = yPos - ROW_H - 4

    MakeLabel(content, CATEGORY, COL1_X, yPos)
    local catDD = CreateFilterDropdown(content, "", COL_W, 26)
    catDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local catOpts = {}
    if ns.NotesCategories then
        for _, c in ipairs(ns.NotesCategories:GetCategories()) do
            catOpts[#catOpts + 1] = {text = c, value = c}
        end
    end
    catDD:SetOptions(catOpts)
    catDD:SetSelected("General")
    catDD.onSelect = function(value)
        draft.category = value
        refreshIcon()
    end
    dialog.catDD = catDD

    MakeLabel(content, L["LABEL_STORAGE"], COL2_X, yPos)
    local storeDD = CreateFilterDropdown(content, "", COL_W, 26)
    storeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    storeDD:SetOptions({
        {text = L["UI_STORAGE_ACCOUNT"],   value = "account"},
        {text = CHARACTER, value = "character"},
    })
    storeDD:SetSelected("account")
    dialog.storeDD = storeDD
    yPos = yPos - ROW_H

    local currentPinColor   = "hunter"
    local currentFontColor  = "match"
    local contentBg         = nil

    local function UpdatePreview()
        if not contentBg then return end
        local colorConfig = ns.Config:GetResolvedColorConfig(currentPinColor)
        local bgColor     = colorConfig.background
        local borderColor = colorConfig.border
        local opacity     = dialog.selectedOpacity or 0.9
        contentBg:SetBackdropColor(bgColor[1], bgColor[2], bgColor[3], opacity)
        contentBg:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], 0.8)
        if dialog.contentEditBox then
            local fc = GetFontColorFromKey(currentFontColor, currentPinColor)
            dialog.contentEditBox:SetTextColor(fc[1], fc[2], fc[3], 1)
            local fontSize = dialog.selectedFontSize or 12
            local fontPath = ns.Config:ResolveFontPath(dialog.selectedFontFamily)
            dialog.contentEditBox:SetFont(fontPath, fontSize, dialog.selectedFontOutline or "")
        end
    end

    MakeLabel(content, L["LABEL_NOTE_COLOR"], COL1_X, yPos)
    local colorDD = CreateFilterDropdown(content, "", COL_W, 26)
    colorDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local colorOpts = {}
    for key, colorData in pairs(ns.Config.PIN_COLORS) do
        local label = (key == "sync") and L["FONT_COLOR_SYNC"] or colorData.name
        colorOpts[#colorOpts + 1] = {text = label, value = key}
    end
    table.sort(colorOpts, function(a, b) return a.text < b.text end)
    colorDD:SetOptions(colorOpts)
    colorDD:SetSelected("hunter")
    colorDD.onSelect = function(value)
        currentPinColor = value
        draft.pinColor = value
        refreshIcon()
        UpdatePreview()
    end
    dialog.colorDD = colorDD

    MakeLabel(content, L["LABEL_FONT_COLOR"], COL2_X, yPos)
    local fontColorDD = CreateFilterDropdown(content, "", COL_W, 26)
    fontColorDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    fontColorDD:SetOptions({
        {text = L["FONT_COLOR_SYNC"], value = "sync"},
        {text = L["FONT_COLOR_MATCHING"],    value = "match"},
        {text = L["FONT_COLOR_WHITE"],      value = "white"},
        {text = L["FONT_COLOR_BLACK"],      value = "black"},
    })
    fontColorDD:SetSelected("match")
    fontColorDD.onSelect = function(value)
        currentFontColor = value
        UpdatePreview()
    end
    dialog.fontColorDD = fontColorDD
    yPos = yPos - ROW_H

    MakeLabel(content, FONT_SIZE, COL1_X, yPos)
    dialog.selectedFontSize = 12
    local fontSizeContainer = OneWoW_GUI:CreateSlider(content, {
        minVal = 10,
        maxVal = 20,
        step = 1,
        currentVal = 12,
        onChange = function(val)
            dialog.selectedFontSize = val
            UpdatePreview()
        end,
        width = COL_W,
        fmt = "%d",
    })
    fontSizeContainer:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)

    MakeLabel(content, L["LABEL_NOTE_FONT"], COL2_X, yPos)
    local fontOpts = ns.Config:GetFontOptions()
    local fontFamilyDD = CreateFilterDropdown(content, "", COL_W, 26, true)
    fontFamilyDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    fontFamilyDD:SetOptions(fontOpts)
    fontFamilyDD:SetSelected("default")
    fontFamilyDD.onSelect = function(value)
        dialog.selectedFontFamily = (value == "default") and nil or value
        UpdatePreview()
    end
    dialog.fontFamilyDD = fontFamilyDD
    yPos = yPos - ROW_H

    MakeLabel(content, OPACITY, COL1_X, yPos)
    dialog.selectedOpacity = 0.9
    local opacityContainer = OneWoW_GUI:CreateSlider(content, {
        minVal = 50,
        maxVal = 100,
        step = 5,
        currentVal = 90,
        onChange = function(val)
            dialog.selectedOpacity = val / 100
            UpdatePreview()
        end,
        width = COL_W,
        fmt = "%d%%",
    })
    opacityContainer:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)

    MakeLabel(content, L["OVR_FONT_OUTLINE_LABEL"], COL2_X, yPos)
    local outlineDD = CreateFilterDropdown(content, "", COL_W, 26)
    outlineDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    outlineDD:SetOptions({
        {text = NONE, value = ""},
        {text = L["FONT_OUTLINE_NORMAL"], value = "OUTLINE"},
        {text = L["FONT_OUTLINE_THICK"], value = "THICKOUTLINE"},
    })
    outlineDD:SetSelected("")
    outlineDD.onSelect = function(value)
        dialog.selectedFontOutline = value
        UpdatePreview()
    end
    dialog.selectedFontOutline = ""
    dialog.outlineDD = outlineDD
    yPos = yPos - ROW_H

    MakeLabel(content, L["LABEL_NOTE_TYPE"], COL1_X, yPos)
    local noteTypeDD = CreateFilterDropdown(content, "", COL_W, 26)
    noteTypeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    noteTypeDD:SetOptions(JournalTypeOptions(false))
    noteTypeDD:SetSelected(presetType)
    dialog.noteTypeDD = noteTypeDD
    dialog.presetType = presetType

    local autoPinSection = OneWoW_GUI:CreateLayoutFrame(content, { width = COL_W, height = 35 })
    autoPinSection:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - 4)
    autoPinSection:Hide()

    local autoPinCheckbox = OneWoW_GUI:CreateCheckbox(autoPinSection, { label = L["NOTE_AUTOPIN_WHEN_COMPLETE"] })
    autoPinCheckbox:SetPoint("LEFT", autoPinSection, "LEFT", 5, 0)
    dialog.autoPinCheckbox = autoPinCheckbox
    dialog.autoPinSection  = autoPinSection

    noteTypeDD.onSelect = function(value)
        dialog.presetType = value
        draft.noteType = value
        refreshIcon()
        if value == "daily" or value == "weekly" then
            autoPinSection:Show()
        else
            autoPinSection:Hide()
            autoPinCheckbox:SetChecked(false)
        end
    end
    if presetType == "daily" or presetType == "weekly" then
        autoPinSection:Show()
    end
    yPos = yPos - ROW_H + 4

    local previewLabel = OneWoW_GUI:CreateFS(content, 10)
    previewLabel:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos)
    previewLabel:SetText(L["LABEL_NOTE_CONTENT"])
    OneWoW_GUI:BindThemeColor(previewLabel, "text", "TEXT_SECONDARY")
    yPos = yPos - 18

    contentBg = OneWoW_GUI:CreateFrame(content, {
        width = 100,
        height = 100,
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        shadow = true,
    })
    contentBg:ClearAllPoints()
    contentBg:SetPoint("TOPLEFT",     content, "TOPLEFT",     COL1_X,  yPos)
    contentBg:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -COL1_X, 6)
    local initCC = ns.Config.PIN_COLORS["hunter"]
    contentBg:SetBackdropColor(initCC.background[1], initCC.background[2], initCC.background[3], 0.9)
    contentBg:SetBackdropBorderColor(initCC.border[1], initCC.border[2], initCC.border[3], 0.8)

    local contentScroll, contentEditBox = OneWoW_GUI:CreateScrollEditBox(contentBg, {})
    contentScroll:ClearAllPoints()
    contentScroll:SetPoint("TOPLEFT",     contentBg, "TOPLEFT",     4, -4)
    contentScroll:SetPoint("BOTTOMRIGHT", contentBg, "BOTTOMRIGHT", -26, 4)

    contentEditBox:SetHyperlinksEnabled(true)
    contentEditBox:SetScript("OnHyperlinkClick", function(_, link, text, button)
        SetItemRef(link, text, button)
    end)
    contentEditBox:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" and ns.NotesContextMenu then
            ns.NotesContextMenu:ShowEditBoxContextMenu(self)
        end
    end)
    if ns.NotesHyperlinks then ns.NotesHyperlinks:EnhanceEditBox(contentEditBox) end
    contentBg:EnableMouse(true)
    contentBg:SetScript("OnMouseDown", function()
        if contentEditBox:IsEnabled() then
            contentEditBox:SetFocus()
        end
    end)
    contentEditBox._skipGlobalFont = true
    dialog.contentEditBox = contentEditBox

    UpdatePreview()
    dialog:Show()
end

function ns.UI.ShowNotePropertiesDialog(noteID)
    if not noteID or not ns.NotesData then return end

    local allNotes = ns.NotesData:GetAllNotes()
    local noteData = allNotes[noteID]
    if not noteData or type(noteData) ~= "table" then return end

    local pinWasAlreadyVisible = ns.notePins and ns.notePins[noteID] and ns.notePins[noteID]:IsShown()

    local pinOpenedByDialog = false
    if not pinWasAlreadyVisible and ns.NotesPins then
        ns.NotesPins:ShowNotePin(noteID)
        pinOpenedByDialog = true
    end

    local dialog = ns.UI.CreateThemedDialog({
        name            = "OneWoW_NotesNotePropertiesDialog",
        title           = string.format(L["DIALOG_NOTE_PROPERTIES_TITLE"], noteData.title or L["NOTE_UNTITLED"]),
        width           = 580,
        height          = 600,
        destroyOnClose  = true,
        buttons = {
            {
                text = CLOSE,
                onClick = function(dlg)
                    if pinOpenedByDialog and ns.NotesPins then
                        ns.NotesPins:HideNotePin(noteID)
                    end
                    dlg:Hide()
                    _G["OneWoW_NotesNotePropertiesDialog"] = nil
                end
            }
        },
    })

    if dialog.built then dialog:Show() return end
    dialog.built = true

    local content = dialog.content
    local COL1_X  = 10
    local COL2_X  = 300
    local COL_W   = 260
    local yPos    = -10
    local ROW_H   = 50
    local LBL_GAP = 18

    MakeLabel(content, L["LABEL_NOTE_TITLE"], COL1_X, yPos)
    local function CommitTitle(box)
        local newTitle = box:GetText()
        if newTitle ~= "" and ns.NotesData then
            ns.NotesData:UpdateNoteTitle(noteID, newTitle)
            if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
                ns.UI.notesFrame.RefreshNotesList()
            end
            if ns.UI.notesFrame and ns.UI.notesFrame.setSelectedNote then
                ns.UI.notesFrame.setSelectedNote(noteID)
            end
        end
    end
    local titleInput = OneWoW_GUI:CreateEditBox(content, {
        height = 26,
        onEnterPressed = function(myself)
            CommitTitle(myself)
            myself:ClearFocus()
        end,
        onFocusLost = CommitTitle,
    })
    titleInput:SetPoint("TOPLEFT",  content, "TOPLEFT",  COL1_X,  yPos - LBL_GAP)
    titleInput:SetWidth(COL_W)
    titleInput:SetAutoFocus(false)
    OneWoW_GUI:BindThemeColor(titleInput, "text", "TEXT_PRIMARY")
    titleInput:SetText(noteData.title or "")
    local refreshIcon = ns.UI.CreateNoteIconControls(content, {
        section = "notes", record = noteData, x = COL2_X, y = yPos - LBL_GAP,
        fallback = "Interface\\Buttons\\UI-GuildButton-PublicNote-Up",
        save = function(field, value)
            noteData[field] = value
            noteData.modified = GetServerTime()
            if ns.UI.notesFrame then ns.UI.notesFrame.RefreshNotesList() end
        end,
    })
    yPos = yPos - ROW_H - 4

    MakeLabel(content, CATEGORY, COL1_X, yPos)
    local catDD = CreateFilterDropdown(content, "", COL_W, 26)
    catDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local catOpts = {}
    if ns.NotesCategories then
        for _, c in ipairs(ns.NotesCategories:GetCategories()) do
            catOpts[#catOpts + 1] = {text = c, value = c}
        end
    end
    catDD:SetOptions(catOpts)
    catDD:SetSelected(noteData.category or "General")
    catDD.onSelect = function(value)
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].category = value
            notesDB[noteID].modified = GetServerTime()
            refreshIcon()
        end
        if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
            ns.UI.notesFrame.RefreshNotesList()
        end
    end

    MakeLabel(content, L["LABEL_STORAGE"], COL2_X, yPos)
    local storeDD = CreateFilterDropdown(content, "", COL_W, 26)
    storeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    storeDD:SetOptions({
        {text = L["UI_STORAGE_ACCOUNT"],   value = "account"},
        {text = CHARACTER, value = "character"},
    })
    storeDD:SetSelected(noteData.storage or "account")
    storeDD.onSelect = function(value)
        local currentDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if currentDB then currentDB[noteID] = nil end
        noteData.storage = value
        noteData.modified = GetServerTime()
        local newDB = ns.NotesData:GetNotesDB(value)
        if newDB then newDB[noteID] = noteData end
        if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
            ns.UI.notesFrame.RefreshNotesList()
        end
    end
    yPos = yPos - ROW_H

    local currentPinColor    = noteData.pinColor   or "hunter"
    local currentFontColor   = noteData.fontColor  or "match"
    local currentFontFamily  = noteData.fontFamily or nil
    local currentFontOutline = noteData.fontOutline or ""
    local contentBg          = nil

    local function UpdatePreview()
        if not contentBg then return end
        local colorConfig = ns.Config:GetResolvedColorConfig(currentPinColor)
        local bgColor     = colorConfig.background
        local borderColor = colorConfig.border
        local opacity     = noteData.opacity or 0.9
        contentBg:SetBackdropColor(bgColor[1], bgColor[2], bgColor[3], opacity)
        contentBg:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], 0.8)
        if dialog.contentEditBox then
            local fc = GetFontColorFromKey(currentFontColor, currentPinColor)
            dialog.contentEditBox:SetTextColor(fc[1], fc[2], fc[3], 1)
            local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
            local fontSize = 12
            if notesDB and notesDB[noteID] then fontSize = notesDB[noteID].fontSize or 12 end
            local fontPath = ns.Config:ResolveFontPath(currentFontFamily)
            dialog.contentEditBox:SetFont(fontPath, fontSize, currentFontOutline or "")
        end
        if ns.UI.notesFrame and ns.UI.notesFrame.UpdateEditorColors then
            ns.UI.notesFrame.UpdateEditorColors(noteID)
        end
        if ns.NotesPins and ns.NotesPins.RefreshNotePinColors then
            ns.NotesPins:RefreshNotePinColors(noteID)
        end
    end

    MakeLabel(content, L["LABEL_NOTE_COLOR"], COL1_X, yPos)
    local colorDD = CreateFilterDropdown(content, "", COL_W, 26)
    colorDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    local colorOpts = {}
    for key, colorData in pairs(ns.Config.PIN_COLORS) do
        local label = (key == "sync") and L["FONT_COLOR_SYNC"] or colorData.name
        colorOpts[#colorOpts + 1] = {text = label, value = key}
    end
    table.sort(colorOpts, function(a, b) return a.text < b.text end)
    colorDD:SetOptions(colorOpts)
    colorDD:SetSelected(currentPinColor)
    colorDD.onSelect = function(value)
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].pinColor = value
            notesDB[noteID].modified = GetServerTime()
            refreshIcon()
            if ns.UI.notesFrame and ns.UI.notesFrame.selectedNote() == noteID then
                ns.UI.notesFrame.RefreshTodoList()
            end
        end
        currentPinColor = value
        UpdatePreview()
        if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
            ns.UI.notesFrame.RefreshNotesList()
        end
    end

    MakeLabel(content, L["LABEL_FONT_COLOR"], COL2_X, yPos)
    local fontColorDD = CreateFilterDropdown(content, "", COL_W, 26)
    fontColorDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    fontColorDD:SetOptions({
        {text = L["FONT_COLOR_SYNC"], value = "sync"},
        {text = L["FONT_COLOR_MATCHING"],    value = "match"},
        {text = L["FONT_COLOR_WHITE"],      value = "white"},
        {text = L["FONT_COLOR_BLACK"],      value = "black"},
    })
    fontColorDD:SetSelected(currentFontColor)
    fontColorDD.onSelect = function(value)
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].fontColor = value
            notesDB[noteID].modified  = GetServerTime()
        end
        currentFontColor = value
        UpdatePreview()
    end
    yPos = yPos - ROW_H

    MakeLabel(content, FONT_SIZE, COL1_X, yPos)
    local fontSizeContainer = OneWoW_GUI:CreateSlider(content, {
        minVal = 10,
        maxVal = 20,
        step = 1,
        currentVal = noteData.fontSize or 12,
        onChange = function(val)
            local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
            if notesDB and notesDB[noteID] then
                notesDB[noteID].fontSize = val
                notesDB[noteID].modified = GetServerTime()
            end
            UpdatePreview()
            if ns.UI.notesFrame and ns.UI.notesFrame.UpdateEditorColors then
                ns.UI.notesFrame.UpdateEditorColors(noteID)
            end
            if ns.NotesPins and ns.NotesPins.RefreshNotePinColors then
                ns.NotesPins:RefreshNotePinColors(noteID)
            end
        end,
        width = COL_W,
        fmt = "%d",
    })
    fontSizeContainer:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)

    MakeLabel(content, L["LABEL_NOTE_FONT"], COL2_X, yPos)
    local fontOpts2 = ns.Config:GetFontOptions()
    local fontFamilyDD = CreateFilterDropdown(content, "", COL_W, 26, true)
    fontFamilyDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    fontFamilyDD:SetOptions(fontOpts2)
    fontFamilyDD:SetSelected(currentFontFamily or "default")
    fontFamilyDD.onSelect = function(value)
        local fontValue = (value == "default") and nil or value
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].fontFamily = fontValue
            notesDB[noteID].modified  = GetServerTime()
        end
        currentFontFamily = fontValue
        UpdatePreview()
        if ns.NotesPins and ns.NotesPins.RefreshNotePinColors then
            ns.NotesPins:RefreshNotePinColors(noteID)
        end
    end
    yPos = yPos - ROW_H

    MakeLabel(content, OPACITY, COL1_X, yPos)
    local opacityContainer = OneWoW_GUI:CreateSlider(content, {
        minVal = 50,
        maxVal = 100,
        step = 5,
        currentVal = math.floor((noteData.opacity or 0.9) * 100 + 0.5),
        onChange = function(val)
            local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
            if notesDB and notesDB[noteID] then
                notesDB[noteID].opacity = val / 100
                notesDB[noteID].modified = GetServerTime()
            end
            noteData.opacity = val / 100
            UpdatePreview()
        end,
        width = COL_W,
        fmt = "%d%%",
    })
    opacityContainer:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)

    MakeLabel(content, L["OVR_FONT_OUTLINE_LABEL"], COL2_X, yPos)
    local outlinePropDD = CreateFilterDropdown(content, "", COL_W, 26)
    outlinePropDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - LBL_GAP)
    outlinePropDD:SetOptions({
        {text = NONE, value = ""},
        {text = L["FONT_OUTLINE_NORMAL"], value = "OUTLINE"},
        {text = L["FONT_OUTLINE_THICK"], value = "THICKOUTLINE"},
    })
    outlinePropDD:SetSelected(currentFontOutline)
    outlinePropDD.onSelect = function(value)
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].fontOutline = value
            notesDB[noteID].modified = GetServerTime()
        end
        currentFontOutline = value
        UpdatePreview()
        if ns.NotesPins and ns.NotesPins.RefreshNotePinColors then
            ns.NotesPins:RefreshNotePinColors(noteID)
        end
    end
    yPos = yPos - ROW_H

    MakeLabel(content, L["LABEL_NOTE_TYPE"], COL1_X, yPos)
    local noteTypeDD = CreateFilterDropdown(content, "", COL_W, 26)
    noteTypeDD:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos - LBL_GAP)
    noteTypeDD:SetOptions(JournalTypeOptions(noteData.noteType == "farming"))
    noteTypeDD:SetSelected(noteData.noteType or "standard")

    local propAutoPinSection = OneWoW_GUI:CreateLayoutFrame(content, { width = COL_W, height = 35 })
    propAutoPinSection:SetPoint("TOPLEFT", content, "TOPLEFT", COL2_X, yPos - 4)

    local propAutoPinCheckbox = OneWoW_GUI:CreateCheckbox(propAutoPinSection, {
        label = L["NOTE_AUTOPIN_WHEN_COMPLETE"],
        checked = noteData.autoPinEnabled == true,
        onClick = function(myself)
            local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
            if notesDB and notesDB[noteID] then
                notesDB[noteID].autoPinEnabled = myself:GetChecked()
                notesDB[noteID].modified = GetServerTime()
            end
        end,
    })
    propAutoPinCheckbox:SetPoint("LEFT", propAutoPinSection, "LEFT", 5, 0)

    local currentNoteType = noteData.noteType or "standard"
    if currentNoteType == "daily" or currentNoteType == "weekly" then
        propAutoPinSection:Show()
    else
        propAutoPinSection:Hide()
    end

    noteTypeDD.onSelect = function(value)
        local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
        if notesDB and notesDB[noteID] then
            notesDB[noteID].noteType = value
            notesDB[noteID].modified = GetServerTime()
            refreshIcon()
        end
        if value == "daily" or value == "weekly" then
            propAutoPinSection:Show()
        else
            propAutoPinSection:Hide()
            propAutoPinCheckbox:SetChecked(false)
            if notesDB and notesDB[noteID] then
                notesDB[noteID].autoPinEnabled = false
            end
        end
        if ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
            ns.UI.notesFrame.RefreshNotesList()
        end
    end
    yPos = yPos - ROW_H + 4

    local pinTasksHoverRow = OneWoW_GUI:CreateCheckbox(content, {
        label = L["NOTE_PIN_HIDE_TASKS_UNTIL_HOVER"],
        checked = noteData.pinHideTasksUntilHover == true,
        tooltipTitle = L["NOTE_PIN_HIDE_TASKS_UNTIL_HOVER"],
        tooltipText = L["NOTE_PIN_HIDE_TASKS_UNTIL_HOVER_DESC"],
        onClick = function(myself)
            local checked = myself:GetChecked()
            local notesDB = ns.NotesData:GetNotesDB(noteData.storage or "account")
            if notesDB and notesDB[noteID] then
                notesDB[noteID].pinHideTasksUntilHover = checked
                notesDB[noteID].modified = GetServerTime()
            end
            noteData.pinHideTasksUntilHover = checked
            local pf = ns.notePins and ns.notePins[noteID]
            if pf then
                pf._tasksHoverShown = checked and pf:IsMouseOver() or false
                if pf.RefreshLayout then pf:RefreshLayout() end
            end
        end,
    })
    pinTasksHoverRow:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos)
    local labelW = pinTasksHoverRow:GetLabelStringWidth()
    if labelW < 20 then labelW = 20 end
    pinTasksHoverRow:SetLabelWidth(labelW)
    yPos = yPos - 28

    local previewLabel = OneWoW_GUI:CreateFS(content, 10)
    previewLabel:SetPoint("TOPLEFT", content, "TOPLEFT", COL1_X, yPos)
    previewLabel:SetText(L["LABEL_NOTE_PREVIEW"])
    OneWoW_GUI:BindThemeColor(previewLabel, "text", "TEXT_SECONDARY")
    yPos = yPos - 18

    contentBg = OneWoW_GUI:CreateFrame(content, {
        width = 100,
        height = 100,
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        shadow = true,
    })
    contentBg:ClearAllPoints()
    contentBg:SetPoint("TOPLEFT",     content, "TOPLEFT",     COL1_X,  yPos)
    contentBg:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -COL1_X, 6)

    local initFontPath = ns.Config:ResolveFontPath(noteData.fontFamily)
    local contentScroll, contentEditBox = OneWoW_GUI:CreateScrollEditBox(contentBg, {
        font = initFontPath,
        fontSize = noteData.fontSize or 12,
        onTextChanged = function(self, userInput)
            if userInput and ns.NotesData then
                ns.NotesData:UpdateNote(noteID, self:GetText())
            end
        end,
    })
    contentScroll:ClearAllPoints()
    contentScroll:SetPoint("TOPLEFT",     contentBg, "TOPLEFT",     4, -4)
    contentScroll:SetPoint("BOTTOMRIGHT", contentBg, "BOTTOMRIGHT", -26, 4)

    contentEditBox:SetHyperlinksEnabled(true)
    contentEditBox:SetText(noteData.content or "")
    contentEditBox:SetScript("OnHyperlinkClick", function(_, link, text, button)
        SetItemRef(link, text, button)
    end)
    contentEditBox:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" and ns.NotesContextMenu then
            ns.NotesContextMenu:ShowEditBoxContextMenu(self)
        end
    end)
    if ns.NotesHyperlinks then ns.NotesHyperlinks:EnhanceEditBox(contentEditBox) end
    contentBg:EnableMouse(true)
    contentBg:SetScript("OnMouseDown", function()
        if contentEditBox:IsEnabled() then
            contentEditBox:SetFocus()
        end
    end)
    contentEditBox._skipGlobalFont = true
    dialog.contentEditBox = contentEditBox

    UpdatePreview()
    dialog:Show()
end
