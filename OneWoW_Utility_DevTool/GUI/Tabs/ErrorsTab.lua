local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local format = string.format

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS

local function getErrorDB()
    return ns.db.global.errorDB
end

local function soundChoiceLabel(value)
    if value == "devtools_error" then
        return L["ERR_SOUND_DEVTOOL"]
    end
    if value == "raid_warning" then
        return L["ERR_SOUND_RAID_WARNING"]
    end
    if value == "tell_message" then
        return L["ERR_SOUND_TELL"]
    end
    if value == "map_ping" then
        return L["ERR_SOUND_MAP_PING"]
    end
    return OFF
end

local function copyFormatLabel(value)
    if value == "curseforge" then
        return L["ERR_COPY_FMT_CURSEFORGE"]
    end
    if value == "discord" then
        return L["DISCORD"]
    end
    return L["ERR_COPY_FMT_PLAIN"]
end

local function normalizeKeepSessions(n)
    n = tonumber(n) or 10
    if n < 1 then
        return 1
    end
    if n > 20 then
        return 20
    end
    return n
end

local function keepSessionsDropdownText(n)
    n = normalizeKeepSessions(n)
    local fmt = L["ERR_KEEP_SESSIONS_VALUE"]
    return format(fmt, n)
end

local function refreshDropdownLabels(tab)
    local db = getErrorDB()
    if not db then
        return
    end
    if tab.soundDropdown and tab.soundDropdown._text then
        local soundChoice = db.soundChoice or "off"
        tab.soundDropdown._text:SetText(soundChoiceLabel(soundChoice))
        tab.soundDropdown._activeValue = db.soundChoice
    end
    if tab.copyFormatDropdown and tab.copyFormatDropdown._text then
        local copyFormat = db.copyFormat or "plain"
        tab.copyFormatDropdown._text:SetText(copyFormatLabel(copyFormat))
        tab.copyFormatDropdown._activeValue = db.copyFormat
    end
    if tab.keepSessionsDropdown and tab.keepSessionsDropdown._text then
        tab.keepSessionsDropdown._text:SetText(keepSessionsDropdownText(db.keepLastSessions))
        tab.keepSessionsDropdown._activeValue = normalizeKeepSessions(db.keepLastSessions)
    end
end

function ns.UI:CreateErrorsTab(parent)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT
    local footer = pad + btnH + pad

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local bugGrabberNotice = OneWoW_GUI:CreateFS(tab, 12)
    bugGrabberNotice:SetWordWrap(true)
    bugGrabberNotice:SetJustifyH("LEFT")
    bugGrabberNotice:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    bugGrabberNotice:SetPoint("TOPRIGHT", tab, "TOPRIGHT", -pad, -pad)
    OneWoW_GUI:BindThemeColor(bugGrabberNotice, "text", "TEXT_WARNING")
    bugGrabberNotice:Hide()

    tab.bugGrabberNotice = bugGrabberNotice

    local clearBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_CLEAR"],
        height = btnH,
        onClick = function()
            if not tab._clearConfirm then
                tab._clearConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_DevTool_ClearErrors",
                    title = L["ADDON_TITLE"],
                    message = L["DEVTOOL_CONFIRM_CLEAR_ERRORS"],
                    buttons = {
                        {
                            text = L["BTN_CLEAR"],
                            danger = true,
                            onClick = function(d)
                                d:Hide()
                                ns.ErrorLogger:ClearErrors()
                            end,
                        },
                        { text = CANCEL, onClick = function(d) d:Hide() end },
                    },
                })
            end
            tab._clearConfirm.frame:Show()
        end,
    })
    clearBtn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    tab.luaClearBtn = clearBtn

    local countLabel = OneWoW_GUI:CreateFS(tab, 12)
    countLabel:SetPoint("LEFT", clearBtn, "RIGHT", pad, 0)
    countLabel:SetText((L["LABEL_ERRORS"]) .. " 0")
    OneWoW_GUI:BindThemeColor(countLabel, "text", "TEXT_PRIMARY")

    -- Checkbox hit box is only CHECKBOX_SIZE wide; label is cb.label — do not anchor siblings to cb:RIGHT or they overlap the label text.
    local clearReloadCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["ERR_CLEAR_ON_RELOAD"],
        onClick = function(myself)
            local db = getErrorDB()
            if db then
                db.clearOnReload = myself:GetChecked() and true or false
            end
        end,
    })
    clearReloadCheck:SetChecked(getErrorDB() and getErrorDB().clearOnReload or false)

    local soundDrop = OneWoW_GUI:CreateDropdown(tab, { width = 160, height = btnH, text = "" })
    soundDrop:SetPoint("TOPLEFT", clearBtn, "BOTTOMLEFT", 0, -pad)

    local copyDrop = OneWoW_GUI:CreateDropdown(tab, { width = 160, height = btnH, text = "" })

    OneWoW_GUI:AttachFilterMenu(soundDrop, {
        searchable = false,
        menuHeight = 200,
        getActiveValue = function()
            return getErrorDB() and getErrorDB().soundChoice or "off"
        end,
        buildItems = function()
            return {
                { value = "off", text = OFF },
                { value = "devtools_error", text = L["ERR_SOUND_DEVTOOL"] },
                { value = "raid_warning", text = L["ERR_SOUND_RAID_WARNING"] },
                { value = "tell_message", text = L["ERR_SOUND_TELL"] },
                { value = "map_ping", text = L["ERR_SOUND_MAP_PING"] },
            }
        end,
        onSelect = function(value)
            local db = getErrorDB()
            if db then
                db.soundChoice = value
            end
            refreshDropdownLabels(tab)
            if ns.ErrorLogger and ns.ErrorLogger.PreviewSoundChoice then
                ns.ErrorLogger:PreviewSoundChoice(value)
            end
        end,
    })

    OneWoW_GUI:AttachFilterMenu(copyDrop, {
        searchable = false,
        menuHeight = 140,
        getActiveValue = function()
            return getErrorDB() and getErrorDB().copyFormat or "plain"
        end,
        buildItems = function()
            return {
                { value = "plain", text = L["ERR_COPY_FMT_PLAIN"] },
                { value = "curseforge", text = L["ERR_COPY_FMT_CURSEFORGE"] },
                { value = "discord", text = L["DISCORD"] },
            }
        end,
        onSelect = function(value)
            local db = getErrorDB()
            if db then
                db.copyFormat = value
            end
            refreshDropdownLabels(tab)
        end,
    })

    tab.soundDropdown = soundDrop
    tab.copyFormatDropdown = copyDrop

    local keepLabel = OneWoW_GUI:CreateFS(tab, 12)
    keepLabel:SetText(L["ERR_KEEP_SESSIONS_LABEL"])
    OneWoW_GUI:BindThemeColor(keepLabel, "text", "TEXT_MUTED")

    local keepSessionsDrop = OneWoW_GUI:CreateDropdown(tab, { width = 56, height = btnH, text = "" })

    OneWoW_GUI:AttachFilterMenu(keepSessionsDrop, {
        searchable = false,
        menuHeight = 320,
        getActiveValue = function()
            return normalizeKeepSessions(getErrorDB() and getErrorDB().keepLastSessions)
        end,
        buildItems = function()
            local fmt = L["ERR_KEEP_SESSIONS_VALUE"]
            local items = {}
            for i = 1, 20 do
                tinsert(items, { value = i, text = format(fmt, i) })
            end
            return items
        end,
        onSelect = function(value)
            local db = getErrorDB()
            if db then
                db.keepLastSessions = normalizeKeepSessions(value)
            end
            refreshDropdownLabels(tab)
        end,
    })

    tab.keepSessionsDropdown = keepSessionsDrop

    keepLabel:SetPoint("LEFT", soundDrop, "RIGHT", pad, 0)
    keepSessionsDrop:SetPoint("LEFT", keepLabel, "RIGHT", xs, 0)
    copyDrop:SetPoint("LEFT", keepSessionsDrop, "RIGHT", pad, 0)

    local function setDevModeFlashEnabled(on)
        local flash = tab.devModeFlashCheck
        if on then
            flash:Enable()
            OneWoW_GUI:BindThemeColor(flash.label, "text", "TEXT_PRIMARY")
        else
            flash:Disable()
            OneWoW_GUI:BindThemeColor(flash.label, "text", "TEXT_MUTED")
        end
    end
    tab.SetDevModeFlashEnabled = setDevModeFlashEnabled

    local devModeCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["ERR_DEVMODE"],
        onClick = function(myself)
            local db = getErrorDB()
            db.devMode = myself:GetChecked() and true or false
            setDevModeFlashEnabled(db.devMode)
            if db.devMode then
                ns.ErrorFloat:ShowNow()
            else
                ns.ErrorFloat:Hide()
            end
        end,
    })
    devModeCheck:SetPoint("TOPLEFT", soundDrop, "BOTTOMLEFT", 0, -pad)
    devModeCheck:SetChecked(getErrorDB().devMode)
    tab.devModeCheck = devModeCheck

    local flashCheck = OneWoW_GUI:CreateCheckbox(tab, {
        label = L["ERR_DEVMODE_FLASH"],
        onClick = function(myself)
            local db = getErrorDB()
            db.devModeFlash = myself:GetChecked() and true or false
        end,
    })
    flashCheck:SetPoint("LEFT", devModeCheck.label, "RIGHT", pad, 0)
    flashCheck:SetChecked(getErrorDB().devModeFlash)
    tab.devModeFlashCheck = flashCheck
    setDevModeFlashEnabled(getErrorDB().devMode)

    local function layoutLuaErrorRowAnchors()
        if not clearReloadCheck or not countLabel then
            return
        end
        clearReloadCheck:ClearAllPoints()
        clearReloadCheck:SetPoint("LEFT", countLabel, "RIGHT", pad, 0)
    end

    tab.LayoutErrorRowAnchors = layoutLuaErrorRowAnchors

    local listPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 150,
    })
    listPanel:ClearAllPoints()
    listPanel:SetPoint("TOPLEFT", devModeCheck, "BOTTOMLEFT", 0, -pad)
    listPanel:SetPoint("RIGHT", tab, "RIGHT", -pad, 0)
    listPanel:SetHeight(120)

    local listScroll, listContent = OneWoW_GUI:CreateScrollFrame(listPanel, {})
    listScroll:ClearAllPoints()
    listScroll:SetPoint("TOPLEFT", listPanel, "TOPLEFT", barW, -pad)
    listScroll:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", 0, pad)

    listScroll:HookScript("OnSizeChanged", function(_, w)
        listContent:SetWidth(w)
    end)

    tab.errorButtons = {}
    for i = 1, 100 do
        local btn = OneWoW_GUI:CreateListRowBasic(listContent, {
            height = 20,
            label = "",
            onClick = function(myself)
                if ns.ErrorLogger and myself.errorData then
                    ns.ErrorLogger:ShowErrorDetails(myself.errorData)
                end
            end,
        })
        OneWoW_GUI:ApplyFont(btn.label, 12)
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(i - 1) * 20)
        btn:SetPoint("RIGHT", listContent, "RIGHT", -barW, 0)

        tab.errorButtons[i] = btn
    end

    local analysisPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 150,
    })
    analysisPanel:ClearAllPoints()
    analysisPanel:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, footer)
    analysisPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, footer)
    analysisPanel:SetHeight(120)

    local analysisScroll, analysisContent = OneWoW_GUI:CreateScrollFrame(analysisPanel, {})
    analysisScroll:ClearAllPoints()
    analysisScroll:SetPoint("TOPLEFT", analysisPanel, "TOPLEFT", barW, -pad)
    analysisScroll:SetPoint("BOTTOMRIGHT", analysisPanel, "BOTTOMRIGHT", 0, pad)

    analysisScroll:HookScript("OnSizeChanged", function(_, w)
        analysisContent:SetWidth(w)
    end)

    tab.analysisText = OneWoW_GUI:CreateFS(analysisContent, 12)
    tab.analysisText:SetPoint("TOPLEFT", analysisContent, "TOPLEFT", 0, 0)
    tab.analysisText:SetPoint("RIGHT", analysisContent, "RIGHT", -barW, 0)
    tab.analysisText:SetJustifyH("LEFT")
    tab.analysisText:SetWordWrap(true)
    tab.analysisText:SetText(L["ERR_ANALYSIS_NONE"])
    OneWoW_GUI:BindThemeColor(tab.analysisText, "text", "TEXT_PRIMARY")

    tab.analysisPanel = analysisPanel
    tab.analysisScroll = analysisScroll

    local detailsPanel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    detailsPanel:ClearAllPoints()
    detailsPanel:SetPoint("TOPLEFT", listPanel, "BOTTOMLEFT", 0, -pad)
    detailsPanel:SetPoint("TOPRIGHT", listPanel, "BOTTOMRIGHT", 0, -pad)
    detailsPanel:SetPoint("BOTTOMLEFT", analysisPanel, "TOPLEFT", 0, pad)
    detailsPanel:SetPoint("BOTTOMRIGHT", analysisPanel, "TOPRIGHT", 0, pad)

    local detailsScroll, detailsEditBox = OneWoW_GUI:CreateScrollEditBox(detailsPanel, {
        fontSize = 12,
        onTextChanged = function(myself, userInput)
            if userInput and not myself._swappingForCopy then
                myself:SetText(myself._lastSetText or "")
            end
        end,
    })
    detailsScroll:ClearAllPoints()
    detailsScroll:SetPoint("TOPLEFT", detailsPanel, "TOPLEFT", barW, -pad)
    detailsScroll:SetPoint("BOTTOMRIGHT", detailsPanel, "BOTTOMRIGHT", 0, pad)
    detailsEditBox:SetText(L["LABEL_NO_ERROR"])
    detailsEditBox:SetScript("OnKeyDown", function(myself, key)
        if IsControlKeyDown() and key == "C" then
            local err = ns.ErrorLogger and ns.ErrorLogger.currentError
            if err then
                local plainText = ns.ErrorExport.BuildPlainText(err, L, false)
                local colorized = myself._lastSetText
                myself._swappingForCopy = true
                myself:SetText(plainText)
                myself:HighlightText()
                myself:SetPropagateKeyboardInput(false)
                C_Timer.After(0, function()
                    myself._swappingForCopy = nil
                    if colorized then
                        myself:SetText(colorized)
                    end
                end)
            else
                myself:SetPropagateKeyboardInput(true)
            end
            return
        end
        if IsControlKeyDown() and key == "A" then
            myself:SetPropagateKeyboardInput(false)
            myself:HighlightText()
            return
        end
        myself:SetPropagateKeyboardInput(true)
    end)

    detailsEditBox._lastSetText = L["LABEL_NO_ERROR"]
    tab.detailsText = detailsEditBox

    tab.detailsPanel = detailsPanel

    local function setAnalysisVisible(visible)
        if visible then
            analysisPanel:Show()
            detailsPanel:ClearAllPoints()
            detailsPanel:SetPoint("TOPLEFT", listPanel, "BOTTOMLEFT", 0, -pad)
            detailsPanel:SetPoint("TOPRIGHT", listPanel, "BOTTOMRIGHT", 0, -pad)
            detailsPanel:SetPoint("BOTTOMLEFT", analysisPanel, "TOPLEFT", 0, pad)
            detailsPanel:SetPoint("BOTTOMRIGHT", analysisPanel, "TOPRIGHT", 0, pad)
        else
            analysisPanel:Hide()
            detailsPanel:ClearAllPoints()
            detailsPanel:SetPoint("TOPLEFT", listPanel, "BOTTOMLEFT", 0, -pad)
            detailsPanel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, footer)
        end
        if tab.LayoutErrorPanels then
            tab.LayoutErrorPanels()
        end
    end

    local copyBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_COPY_ERROR"],
        height = btnH,
        onClick = function()
            if ns.ErrorLogger then
                ns.ErrorLogger:CopyCurrentError()
            end
        end,
    })
    copyBtn:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", pad, pad)

    local copyAllBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_COPY_DETAILS"],
        height = btnH,
        onClick = function()
            if ns.ErrorLogger then
                ns.ErrorLogger:CopyAllErrors()
            end
        end,
    })
    copyAllBtn:SetPoint("BOTTOMLEFT", copyBtn, "BOTTOMRIGHT", xs, 0)
    tab.copyAllBtn = copyAllBtn

    local analysisToggleBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_TOGGLE_ANALYSIS"],
        height = btnH,
        onClick = function()
            local db = getErrorDB()
            local newState = not analysisPanel:IsShown()
            if db then
                db.showAnalysis = newState
            end
            setAnalysisVisible(newState)
        end,
    })
    analysisToggleBtn:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)

    tab.analysisToggleBtn = analysisToggleBtn

    local db = getErrorDB()
    local showAnalysis = (db and db.showAnalysis ~= false) and true or false
    setAnalysisVisible(showAnalysis)

    tab.listScroll = listScroll
    tab.detailsScroll = detailsScroll
    tab.countLabel = countLabel
    tab.clearReloadCheck = clearReloadCheck

    local function layoutErrorPanels()
        local top = devModeCheck:GetBottom()
        local bottom = copyBtn:GetTop()
        if not top or not bottom or top <= bottom then
            return
        end
        local gaps = analysisPanel:IsShown() and (pad * 4) or (pad * 3)
        local room = top - bottom - gaps
        if room < 120 then
            room = 120
        end
        if analysisPanel:IsShown() then
            local listH = math.floor(room * 0.38)
            local analysisH = math.floor(room * 0.32)
            local detailsH = room - listH - analysisH
            if detailsH < 48 then
                local over = 48 - detailsH
                listH = listH - math.floor(over / 2)
                analysisH = analysisH - (over - math.floor(over / 2))
            end
            listPanel:SetHeight(math.max(64, listH))
            analysisPanel:SetHeight(math.max(64, analysisH))
        else
            listPanel:SetHeight(math.max(64, math.floor(room * 0.42)))
        end
    end
    tab.LayoutErrorPanels = layoutErrorPanels
    tab:HookScript("OnSizeChanged", layoutErrorPanels)
    tab:HookScript("OnShow", function()
        C_Timer.After(0, layoutErrorPanels)
    end)

    tab:SetScript("OnShow", function()
        local showDB = getErrorDB()
        if tab.clearReloadCheck and showDB then
            tab.clearReloadCheck:SetChecked(showDB.clearOnReload and true or false)
        end
        refreshDropdownLabels(tab)
        if tab.devModeCheck and showDB then
            tab.devModeCheck:SetChecked(showDB.devMode)
        end
        if tab.devModeFlashCheck and showDB then
            tab.devModeFlashCheck:SetChecked(showDB.devModeFlash)
        end
        if tab.SetDevModeFlashEnabled and showDB then
            tab.SetDevModeFlashEnabled(showDB.devMode)
        end
        local vis = (showDB and showDB.showAnalysis ~= false) and true or false
        setAnalysisVisible(vis)
        if ns.ErrorLogger then
            ns.ErrorLogger:UpdateLuaTabBugGrabberNotice()
            ns.ErrorLogger:UpdateUI()
        elseif tab.LayoutErrorRowAnchors then
            tab.LayoutErrorRowAnchors()
        end
        if showDB and showDB.devMode then
            ns.ErrorFloat:ShowSessionErrors()
        end
    end)

    local function measureErrorRow()
        local probe = tab.errorButtons[1].label
        local prev = probe:GetText()
        probe:SetText("Ag")
        local h = probe:GetStringHeight()
        probe:SetText(prev or "")
        if not h or h < 1 then h = 14 end
        return math.ceil(h + xs)
    end

    function tab:Reflow()
        local rowH = measureErrorRow()
        self.errorRowHeight = rowH
        for i, btn in ipairs(self.errorButtons) do
            btn:SetHeight(rowH)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(i - 1) * rowH)
            btn:SetPoint("RIGHT", listContent, "RIGHT", -barW, 0)
        end
        if ns.ErrorLogger then
            ns.ErrorLogger:UpdateUI()
        end
    end
    tab:Reflow()

    ns.LuaConsoleTab = tab
    refreshDropdownLabels(tab)
    if ns.ErrorLogger and ns.ErrorLogger.UpdateLuaTabBugGrabberNotice then
        ns.ErrorLogger:UpdateLuaTabBugGrabberNotice()
    end
    C_Timer.After(0, function()
        if tab.LayoutErrorRowAnchors then
            tab.LayoutErrorRowAnchors()
        end
    end)
    return tab
end
