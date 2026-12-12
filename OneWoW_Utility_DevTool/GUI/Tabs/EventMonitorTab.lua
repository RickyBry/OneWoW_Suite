local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local L = ns.L

function ns.UI:CreateEventMonitorTab(parent)
    local DU = ns.Constants.DEVTOOL_UI
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
    local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT

    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    tab:Hide()

    local startStopBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = START,
        height = btnH,
        toggleable = true,
        onClick = function()
            if ns.EventMonitor.monitoring then
                ns.EventMonitor:Stop()
            else
                ns.EventMonitor:Start()
            end
        end,
    })
    startStopBtn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)

    local pauseBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["PAUSE"],
        height = btnH,
        toggleable = true,
        onClick = function()
            ns.EventMonitor:TogglePause()
        end,
    })
    pauseBtn:SetPoint("LEFT", startStopBtn, "RIGHT", xs, 0)

    local clearBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_CLEAR"],
        height = btnH,
        onClick = function()
            if not tab._clearConfirm then
                tab._clearConfirm = OneWoW_GUI:CreateConfirmDialog({
                    name = "OneWoW_DevTool_ClearEvents",
                    title = L["ADDON_TITLE"],
                    message = L["DEVTOOL_CONFIRM_CLEAR_EVENTS"],
                    buttons = {
                        {
                            text = L["BTN_CLEAR"],
                            danger = true,
                            onClick = function(d)
                                d:Hide()
                                ns.EventMonitor:Clear()
                            end,
                        },
                        { text = CANCEL, onClick = function(d) d:Hide() end },
                    },
                })
            end
            tab._clearConfirm.frame:Show()
        end,
    })
    clearBtn:SetPoint("LEFT", pauseBtn, "RIGHT", xs, 0)

    local configBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_SELECT_EVENTS"],
        height = btnH,
        onClick = function()
            ns.UI:ShowEventSelector()
        end,
    })
    configBtn:SetPoint("LEFT", clearBtn, "RIGHT", xs, 0)

    local importBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_IMPORT_EVENTS"],
        height = btnH,
        onClick = function()
            ns.UI:ShowEventImportDialog()
        end,
    })
    importBtn:SetPoint("LEFT", configBtn, "RIGHT", xs, 0)

    local firehoseBtn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["BTN_FIREHOSE"],
        height = btnH,
        toggleable = true,
        onClick = function()
            ns.EventMonitor:FirehoseToggle()
        end,
    })
    firehoseBtn:SetPoint("LEFT", importBtn, "RIGHT", xs, 0)

    local filterLabel = OneWoW_GUI:CreateFS(tab, 12)
    filterLabel:SetPoint("TOPLEFT", startStopBtn, "BOTTOMLEFT", 0, -pad)
    filterLabel:SetText(L["FILTER"])
    OneWoW_GUI:BindThemeColor(filterLabel, "text", "TEXT_PRIMARY")

    local filterBox = OneWoW_GUI:CreateEditBox(tab, {
        width = OneWoW_GUI.Constants.GUI.SEARCH_WIDTH,
        height = btnH,
        placeholderText = L["FILTER"],
        onTextChanged = function()
            ns.EventMonitor:UpdateUI()
        end,
    })
    filterBox:SetPoint("LEFT", filterLabel, "RIGHT", xs, 0)

    local panel = OneWoW_GUI:CreateFrame(tab, {
        shadow = true,
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        width = 100,
        height = 100,
    })
    panel:ClearAllPoints()
    panel:SetPoint("TOPLEFT", filterLabel, "BOTTOMLEFT", 0, -pad)
    panel:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -pad, pad)

    local scroll, content = OneWoW_GUI:CreateScrollFrame(panel, {})
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", barW, -barW)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, pad)

    tab.maxRowWidth = 0
    scroll:HookScript("OnSizeChanged", function(_, w)
        content:SetWidth(math.max(w, tab.maxRowWidth or 0))
    end)

    local COL_EVENT = ns.Constants.EVENT_VIEWER_COL_EVENT
    local COL_ARGS = ns.Constants.EVENT_VIEWER_COL_ARGS
    local MAX_EVENT_ROWS = DU.EVENT_MONITOR_MAX_ROWS

    tab.emptyStateText = OneWoW_GUI:CreateFS(scroll, 12)
    tab.emptyStateText:SetPoint("CENTER", scroll, "CENTER", 0, 0)
    tab.emptyStateText:SetJustifyH("CENTER")
    tab.emptyStateText:SetText(L["MSG_CLICK_START"])
    OneWoW_GUI:BindThemeColor(tab.emptyStateText, "text", "TEXT_MUTED")

    local function makeCol(row)
        local fs = OneWoW_GUI:CreateFS(row, 12)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        return fs
    end

    tab.rowPool = {}
    for i = 1, MAX_EVENT_ROWS do
        local row = OneWoW_GUI:CreateLayoutFrame(content)
        row.eventCol = makeCol(row)
        row.eventCol:SetPoint("LEFT", row, "LEFT", 0, 0)
        row.argsCol = makeCol(row)
        row.argsCol:SetPoint("LEFT", row, "LEFT", COL_EVENT, 0)
        row.countCol = makeCol(row)
        row.countCol:SetPoint("LEFT", row, "LEFT", COL_EVENT + COL_ARGS, 0)
        row:Hide()
        tab.rowPool[i] = row
    end

    local function measureRow()
        local probe = tab.rowPool[1].eventCol
        local prev = probe:GetText()
        probe:SetText("Ag")
        local h = probe:GetStringHeight()
        probe:SetText(prev or "")
        if not h or h < 1 then h = 14 end
        return math.ceil(h + xs)
    end

    tab.content = content
    tab.ROW_HEIGHT = measureRow()
    tab.COL_EVENT = COL_EVENT
    tab.COL_ARGS = COL_ARGS
    content:SetHeight(math.max(1, scroll:GetHeight() or 1))

    tab.startStopBtn = startStopBtn
    tab.pauseBtn = pauseBtn
    tab.firehoseBtn = firehoseBtn
    tab.filterBox = filterBox
    tab.scroll = scroll

    pauseBtn:SetActive(false)
    pauseBtn:Disable()

    function tab:Reflow()
        self.ROW_HEIGHT = measureRow()
        ns.EventMonitor:UpdateUI()
    end

    function tab:Teardown()
        if ns.EventMonitor.monitoring then
            ns.EventMonitor:Stop()
        end
        if ns.EventMonitorTab == self then
            ns.EventMonitorTab = nil
        end
    end

    ns.EventMonitorTab = tab
    return tab
end

function ns.UI:ShowEventSelector()
    if not self.eventSelector then
        local DU = ns.Constants.DEVTOOL_UI
        local pad = OneWoW_GUI:GetSpacing("SM")
        local xs = OneWoW_GUI:GetSpacing("XS")
        local barW = OneWoW_GUI.Constants.GUI.SCROLLBAR_WIDTH
        local btnH = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT
        local result = OneWoW_GUI:CreateDialog({
            name = "OneWoW_DevTool_EventSelector",
            title = L["DIALOG_TITLE_SELECT_EVENTS"],
            width = DU.EVENT_SELECTOR_WIDTH,
            height = DU.EVENT_SELECTOR_HEIGHT,
            showBrand = true,
        })
        local frame = result.frame
        local host = result.contentFrame

        local commonBtn = OneWoW_GUI:CreateFitTextButton(host, {
            text = L["BTN_COMMON_EVENTS"],
            height = btnH,
            onClick = function()
                ns.EventMonitor:RegisterCommonEvents()
                ns.UI:UpdateEventSelector()
                ns:Print((L["MSG_ADDED_COMMON_EVENTS"]):gsub("{count}", ns.EventMonitor:GetEventCount()))
            end,
        })
        commonBtn:SetPoint("TOPLEFT", host, "TOPLEFT", pad, -pad)

        local selectAllBtn = OneWoW_GUI:CreateFitTextButton(host, {
            text = L["BTN_SELECT_ALL"],
            height = btnH,
            onClick = function()
                ns.UI:SelectAllEvents()
                ns:Print((L["MSG_SELECTED_ALL_EVENTS"]):gsub("{count}", ns.EventMonitor:GetEventCount()))
            end,
        })
        selectAllBtn:SetPoint("LEFT", commonBtn, "RIGHT", xs, 0)

        local clearAllBtn = OneWoW_GUI:CreateFitTextButton(host, {
            text = CLEAR_ALL,
            height = btnH,
            onClick = function()
                ns.EventMonitor.selectedEvents = {}
                ns.UI:UpdateEventSelector()
                ns:Print(L["MSG_CLEARED_ALL_EVENTS"])
            end,
        })
        clearAllBtn:SetPoint("LEFT", selectAllBtn, "RIGHT", xs, 0)

        local searchBox = OneWoW_GUI:CreateEditBox(host, {
            width = OneWoW_GUI.Constants.GUI.SEARCH_WIDTH,
            height = btnH,
            placeholderText = L["FILTER"],
            onTextChanged = function()
                ns.UI:UpdateEventSelector()
            end,
        })
        searchBox:SetPoint("RIGHT", host, "RIGHT", -pad, 0)
        searchBox:SetPoint("TOP", commonBtn, "TOP", 0, 0)

        local eventCount = OneWoW_GUI:CreateFS(host, 12)
        eventCount:SetPoint("TOPLEFT", commonBtn, "BOTTOMLEFT", 0, -pad)
        eventCount:SetText(L["LABEL_SELECTED"] .. " 0")
        OneWoW_GUI:BindThemeColor(eventCount, "text", "TEXT_PRIMARY")

        local leftPanel = OneWoW_GUI:CreateFrame(host, {
            shadow = true,
            backdrop = BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            borderColor = "BORDER_SUBTLE",
            width = 280,
            height = 100,
        })
        leftPanel:ClearAllPoints()
        leftPanel:SetPoint("TOPLEFT", eventCount, "BOTTOMLEFT", 0, -pad)
        leftPanel:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", pad, pad)
        leftPanel:SetWidth(280)

        local leftTitle = OneWoW_GUI:CreateFS(leftPanel, 12)
        leftTitle:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", pad, -pad)
        leftTitle:SetText(L["LABEL_EVENT_LIST"])
        OneWoW_GUI:BindThemeColor(leftTitle, "text", "TEXT_PRIMARY")

        local leftScroll, leftContent = OneWoW_GUI:CreateScrollFrame(leftPanel, {})
        leftScroll:ClearAllPoints()
        local titleH = leftTitle:GetStringHeight()
        if not titleH or titleH < 1 then titleH = 14 end
        leftScroll:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", barW, -(titleH + pad * 2))
        leftScroll:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", 0, pad)

        frame.eventButtons = {}
        frame.eventRowHeight = OneWoW_GUI.Constants.GUI.CHECKBOX_SIZE
        local commonCount = #ns.EventMonitor:GetCommonEvents()
        local poolSize = commonCount + ns.Constants.EVENT_SELECTOR_CUSTOM_BUFFER
        for i = 1, poolSize do
            local btn = OneWoW_GUI:CreateCheckbox(leftContent, {
                label = "",
                onClick = function(btnSelf)
                    if btnSelf.eventName then
                        ns.EventMonitor:ToggleEvent(btnSelf.eventName)
                        ns.UI:UpdateEventSelector()
                    end
                end,
            })
            btn:SetPoint("TOPLEFT", leftContent, "TOPLEFT", 0, -(i - 1) * frame.eventRowHeight)
            frame.eventButtons[i] = btn
        end

        local rightPanel = OneWoW_GUI:CreateFrame(host, {
            shadow = true,
            backdrop = BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            borderColor = "BORDER_SUBTLE",
            width = 100,
            height = 100,
        })
        rightPanel:ClearAllPoints()
        rightPanel:SetPoint("TOPLEFT", leftPanel, "TOPRIGHT", pad, 0)
        rightPanel:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -pad, pad)

        local rightTitle = OneWoW_GUI:CreateFS(rightPanel, 12)
        rightTitle:SetPoint("TOPLEFT", rightPanel, "TOPLEFT", pad, -pad)
        rightTitle:SetText(L["LABEL_CUSTOM_ATLAS"])
        OneWoW_GUI:BindThemeColor(rightTitle, "text", "TEXT_PRIMARY")

        local customLabel = OneWoW_GUI:CreateFS(rightPanel, 12)
        customLabel:SetPoint("TOPLEFT", rightTitle, "BOTTOMLEFT", 0, -pad)
        customLabel:SetText(L["LABEL_ENTER_EVENT"])
        OneWoW_GUI:BindThemeColor(customLabel, "text", "TEXT_PRIMARY")

        local customBox
        local addBtn = OneWoW_GUI:CreateFitTextButton(rightPanel, {
            text = ADD,
            height = btnH,
            onClick = function()
                local eventName = customBox:GetSearchText()
                if eventName and eventName ~= "" then
                    ns.EventMonitor:ToggleEvent(eventName:upper())
                    customBox:SetText("")
                    customBox:RestorePlaceholder()
                    ns.UI:UpdateEventSelector()
                    ns:Print((L["MSG_ADDED_EVENT"]):gsub("{event}", eventName:upper()))
                end
            end,
        })
        addBtn:SetPoint("TOP", customLabel, "BOTTOM", 0, -xs)
        addBtn:SetPoint("RIGHT", rightPanel, "RIGHT", -pad, 0)

        customBox = OneWoW_GUI:CreateEditBox(rightPanel, {
            height = btnH,
            placeholderText = L["LABEL_ENTER_EVENT"],
        })
        customBox:SetPoint("TOPLEFT", customLabel, "BOTTOMLEFT", 0, -xs)
        customBox:SetPoint("RIGHT", addBtn, "LEFT", -xs, 0)

        local helpText = OneWoW_GUI:CreateFS(rightPanel, 12)
        helpText:SetPoint("TOPLEFT", customBox, "BOTTOMLEFT", 0, -pad)
        helpText:SetPoint("RIGHT", rightPanel, "RIGHT", -pad, 0)
        helpText:SetJustifyH("LEFT")
        helpText:SetWordWrap(true)
        helpText:SetText(L["HELP_TEXT_EVENTS"])
        OneWoW_GUI:BindThemeColor(helpText, "text", "TEXT_SECONDARY")

        frame.leftScroll = leftScroll
        frame.searchBox = searchBox
        frame.eventCount = eventCount
        self.eventSelector = frame
        ns.EventMonitor:RegisterCommonEvents()
    end

    self:UpdateEventSelector()
    self.eventSelector:Show()
end

function ns.UI:SelectAllEvents()
    for _, event in ipairs(ns.EventMonitor:GetCommonEvents()) do
        ns.EventMonitor.selectedEvents[event] = true
    end

    self:UpdateEventSelector()
end

function ns.UI:UpdateEventSelector()
    if not self.eventSelector then return end

    local frame = self.eventSelector
    local searchText = (frame.searchBox:GetSearchText() or ""):upper()

    local allEvents = {}
    for _, event in ipairs(ns.EventMonitor:GetCommonEvents()) do
        tinsert(allEvents, event)
    end

    for event in pairs(ns.EventMonitor.selectedEvents) do
        local exists = false
        for _, e in ipairs(allEvents) do
            if e == event then
                exists = true
                break
            end
        end
        if not exists then
            tinsert(allEvents, event)
        end
    end

    sort(allEvents)

    local filteredEvents = {}
    for _, event in ipairs(allEvents) do
        if searchText == "" or string.find(event, searchText, 1, true) then
            tinsert(filteredEvents, event)
        end
    end

    local rowHeight = frame.eventRowHeight or 26
    for i, btn in ipairs(frame.eventButtons) do
        local event = filteredEvents[i]
        if event then
            btn.eventName = event
            btn.label:SetText(event)
            btn:SetChecked(ns.EventMonitor:IsEventRegistered(event))
            btn:Show()
        else
            btn:Hide()
        end
    end

    local height = math.max(#filteredEvents * rowHeight + 10, frame.leftScroll:GetHeight())
    frame.leftScroll:GetScrollChild():SetHeight(height)

    frame.eventCount:SetText((L["LABEL_SELECTED"]) .. " " .. ns.EventMonitor:GetEventCount())
end

function ns.UI:ShowEventImportDialog()
    if not self.importDialog then
        local DU = ns.Constants.DEVTOOL_UI
        local pad = OneWoW_GUI:GetSpacing("SM")
        local editBox
        local statusLabel
        local result = OneWoW_GUI:CreateDialog({
            name = "OneWoW_DevTool_EventImport",
            title = L["EVENT_IMPORT_TITLE"],
            width = DU.EVENT_IMPORT_WIDTH,
            height = DU.EVENT_IMPORT_HEIGHT,
            showBrand = true,
            buttons = {
                {
                    text = L["BTN_IMPORT_EVENTS"],
                    onClick = function()
                        local text = editBox:GetText()
                        if not text or text == "" then
                            statusLabel:SetText(L["EVENT_IMPORT_NOTHING"])
                            return
                        end
                        local count = ns.EventMonitor:ImportEvents(text)
                        if count == 0 then
                            statusLabel:SetText(L["EVENT_IMPORT_NONE_FOUND"])
                        else
                            statusLabel:SetText((L["EVENT_IMPORT_SUCCESS"]):gsub("{count}", tostring(count)))
                            if not ns.EventMonitor.monitoring then
                                ns.EventMonitor:Start()
                            end
                        end
                    end,
                },
                { text = CLOSE, onClick = function(dialog) dialog:Hide() end },
            },
        })
        local frame = result.frame
        local host = result.contentFrame

        local instrLabel = OneWoW_GUI:CreateFS(host, 12)
        instrLabel:SetPoint("TOPLEFT", host, "TOPLEFT", pad, -pad)
        instrLabel:SetPoint("TOPRIGHT", host, "TOPRIGHT", -pad, -pad)
        instrLabel:SetJustifyH("LEFT")
        instrLabel:SetWordWrap(true)
        instrLabel:SetText(L["EVENT_IMPORT_INSTRUCTIONS"])
        OneWoW_GUI:BindThemeColor(instrLabel, "text", "TEXT_SECONDARY")

        statusLabel = OneWoW_GUI:CreateFS(host, 12)
        statusLabel:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", pad, pad)
        statusLabel:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", -pad, pad)
        statusLabel:SetJustifyH("LEFT")
        statusLabel:SetText("")
        OneWoW_GUI:BindThemeColor(statusLabel, "text", "TEXT_ACCENT")

        local editScroll
        editScroll, editBox = OneWoW_GUI:CreateScrollEditBox(host, { fontSize = 12 })
        editScroll:ClearAllPoints()
        editScroll:SetPoint("TOPLEFT", instrLabel, "BOTTOMLEFT", 0, -pad)
        editScroll:SetPoint("BOTTOMRIGHT", statusLabel, "TOPRIGHT", 0, pad)

        frame.editBox = editBox
        frame.statusLabel = statusLabel
        self.importDialog = frame
    end

    self.importDialog.editBox:SetText("")
    self.importDialog.statusLabel:SetText("")
    self.importDialog:Show()
    self.importDialog.editBox:SetFocus()
end
