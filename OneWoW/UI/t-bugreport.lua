local _, ns = ...

local UI = ns.UI
local OneWoW_GUI = OneWoW_GUI

local C_Timer = C_Timer
local format = string.format

local DISCORD_URL = "https://discord.gg/6vnabDVnDu"
local GITHUB_URL = "https://github.com/RickyBry/OneWoW_Suite/issues"

local function MakeCard(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        shadow = true,
    })
end

local function MakeTitle(parent, size)
    local fs = OneWoW_GUI:CreateFS(parent, size or 16)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
    return fs
end

local function MakeBody(parent, size)
    local fs = OneWoW_GUI:CreateFS(parent, size or 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    return fs
end

local function OpenCopy(text)
    ns.CopyPaste:Copy(ns.L["BUG_REPORT_COPY_TITLE"], text, { readOnly = true })
end

local function CopyReport()
    OpenCopy(ns.BugReport:MakeReport())
    UI:RefreshBugReportTab()
end

--- Settings >> BUG REPORT. One description box, a paste-ready dump, an
--- advanced debug session, and the last three reports.
---@param parent Frame
function UI:CreateBugReportTab(parent)
    local L = ns.L
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_BugReportScroll")
    local cards = {}
    local layingOut = false
    local lastW

    local function CardWidth(card)
        local w = card and card:GetWidth() or 0
        if w < 80 then
            w = content:GetWidth() or 0
        end
        w = w - 30
        if w < 40 then w = 180 end
        return w
    end

    local statusCard = MakeCard(content)
    local statusTitle = MakeTitle(statusCard, 16)
    statusTitle:SetText(L["BUG_REPORT_TITLE"])
    local statusIntro = MakeBody(statusCard, 12)
    statusIntro:SetText(L["BUG_REPORT_INTRO"])
    local statusLine = MakeBody(statusCard, 12)
    local taintLine = MakeBody(statusCard, 12)
    local privacyLine = MakeBody(statusCard, 12)
    privacyLine:SetText(L["BUG_REPORT_PRIVACY"])
    cards[#cards + 1] = statusCard

    local reportCard = MakeCard(content)
    local reportTitle = MakeTitle(reportCard, 16)
    reportTitle:SetText(L["BUG_REPORT_QUICK_TITLE"])
    local reportDesc = MakeBody(reportCard, 12)
    reportDesc:SetText(L["BUG_REPORT_QUICK_DESC"])
    local detailsHost = OneWoW_GUI:CreateFrame(reportCard, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
    })
    detailsHost:SetHeight(96)
    local _, detailsBox = OneWoW_GUI:CreateScrollEditBox(detailsHost, {
        maxLetters = 2000,
        onTextChanged = function(myself, userInput)
            if userInput then
                ns.BugReport:SetFormField("details", myself:GetText() or "")
            end
        end,
    })
    local saved = ns.BugReport:GetForm().details
    if saved and saved ~= "" then
        detailsBox:SetText(saved)
    end
    local copyBtn = OneWoW_GUI:CreateFitTextButton(reportCard, {
        text = L["BUG_REPORT_COPY_BTN"],
        height = 28,
        danger = true,
        onClick = CopyReport,
    })
    local discordBtn = OneWoW_GUI:CreateFitTextButton(reportCard, {
        text = L["BUG_REPORT_COPY_DISCORD"],
        height = 28,
        onClick = function()
            ns.CopyPaste:Copy(L["BUG_REPORT_COPY_DISCORD"], DISCORD_URL, { readOnly = true })
        end,
    })
    local githubBtn = OneWoW_GUI:CreateFitTextButton(reportCard, {
        text = L["BUG_REPORT_COPY_GITHUB"],
        height = 28,
        onClick = function()
            ns.CopyPaste:Copy(L["BUG_REPORT_COPY_GITHUB"], GITHUB_URL, { readOnly = true })
        end,
    })
    cards[#cards + 1] = reportCard

    local debugCard = MakeCard(content)
    local debugTitle = MakeTitle(debugCard, 16)
    debugTitle:SetText(L["BUG_REPORT_DEBUG_TITLE"])
    local debugDesc = MakeBody(debugCard, 12)
    debugDesc:SetText(L["BUG_REPORT_DEBUG_DESC"])
    local debugHint = MakeBody(debugCard, 12)
    local startBtn = OneWoW_GUI:CreateFitTextButton(debugCard, {
        text = L["BUG_REPORT_START_DEBUG"],
        height = 28,
        onClick = function()
            ns.BugReport:StartDebug()
            UI:RefreshBugReportTab()
        end,
    })
    local stopBtn = OneWoW_GUI:CreateFitTextButton(debugCard, {
        text = L["BUG_REPORT_STOP_DEBUG"],
        height = 28,
        onClick = function()
            ns.BugReport:StopDebug()
            UI:RefreshBugReportTab()
        end,
    })
    local makeBtn = OneWoW_GUI:CreateFitTextButton(debugCard, {
        text = L["BUG_REPORT_MAKE_REPORT"],
        height = 28,
        onClick = CopyReport,
    })
    cards[#cards + 1] = debugCard

    local historyCard = MakeCard(content)
    local historyTitle = MakeTitle(historyCard, 16)
    historyTitle:SetText(HISTORY)
    local historyDesc = MakeBody(historyCard, 12)
    historyDesc:SetText(L["BUG_REPORT_HISTORY_DESC"])
    local historyEmpty = MakeBody(historyCard, 12)
    historyEmpty:SetText(L["BUG_REPORT_HISTORY_EMPTY"])
    local historyRows = {}
    local HISTORY_LABELS = {
        "BUG_REPORT_HISTORY_LATEST",
        "PREVIOUS",
        "BUG_REPORT_HISTORY_OLD",
    }
    for i = 1, 3 do
        local row = OneWoW_GUI:CreateListingRow(historyCard, {
            linesSize = 2,
            linesText = 2,
        })
        local copyHist = OneWoW_GUI:CreateFitTextButton(row, {
            text = L["FEATURE_GET_COPY"],
            height = 22,
            onClick = function()
                local text = ns.BugReport:GetHistoryText(i)
                if text then
                    OpenCopy(text)
                end
            end,
        })
        row._copyBtn = copyHist
        historyRows[i] = row
    end
    cards[#cards + 1] = historyCard

    local noteCard = MakeCard(content)
    local noteTitle = MakeTitle(noteCard, 16)
    noteTitle:SetText(L["BUG_REPORT_AFTER_TITLE"])
    local noteBody = MakeBody(noteCard, 12)
    noteBody:SetText(L["BUG_REPORT_AFTER_BODY"])
    cards[#cards + 1] = noteCard

    local function PaintStatus()
        local version, build = GetBuildInfo()
        statusLine:SetText(format(
            L["BUG_REPORT_STATUS_LINE"],
            version,
            build,
            ns.BugReport:GetErrorCount(),
            ns.BugReport:IsDebugActive() and L["BUG_REPORT_STATUS_DEBUG_ON"] or L["BUG_REPORT_STATUS_DEBUG_IDLE"]
        ))
        if ns.BugReport:IsTaintLogOn() then
            taintLine:SetText(format(L["BUG_REPORT_STATUS_TAINT_ON"], ns.BugReport:GetTaintLogValue()))
            OneWoW_GUI:BindThemeColor(taintLine, "text", "TEXT_WARNING")
        else
            taintLine:SetText(L["BUG_REPORT_STATUS_TAINT_OFF"])
            OneWoW_GUI:BindThemeColor(taintLine, "text", "TEXT_SECONDARY")
        end
        if ns.BugReport:IsDebugActive() then
            debugHint:SetText(L["BUG_REPORT_DEBUG_STARTED"])
        else
            debugHint:SetText(L["BUG_REPORT_DEBUG_STOPPED"])
        end
        startBtn:SetEnabled(not ns.BugReport:IsDebugActive())
        stopBtn:SetEnabled(ns.BugReport:IsDebugActive())
    end

    local function PaintHistory()
        local history = ns.BugReport:GetHistory()
        historyEmpty:SetShown(#history == 0)
        for i = 1, 3 do
            local row = historyRows[i]
            local entry = history[i]
            if entry then
                row:Show()
                row:SetText(1, HISTORY_LABELS[i] == "PREVIOUS" and PREVIOUS or L[HISTORY_LABELS[i]])
                local stamp = date("%Y-%m-%d %H:%M", entry.at)
                row:SetText(2, stamp .. " - " .. entry.kind)
                row._copyBtn:Show()
            else
                row:Hide()
                row._copyBtn:Hide()
            end
        end
    end

    function statusCard:Measure()
        local width = CardWidth(self)
        statusTitle:SetWidth(width)
        statusTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        statusIntro:SetWidth(width)
        statusIntro:SetPoint("TOPLEFT", statusTitle, "BOTTOMLEFT", 0, -6)
        statusLine:SetWidth(width)
        statusLine:SetPoint("TOPLEFT", statusIntro, "BOTTOMLEFT", 0, -8)
        taintLine:SetWidth(width)
        taintLine:SetPoint("TOPLEFT", statusLine, "BOTTOMLEFT", 0, -4)
        privacyLine:SetWidth(width)
        privacyLine:SetPoint("TOPLEFT", taintLine, "BOTTOMLEFT", 0, -8)
        return 14 + statusTitle:GetStringHeight() + 6 + statusIntro:GetStringHeight()
            + 8 + statusLine:GetStringHeight() + 4 + taintLine:GetStringHeight()
            + 8 + privacyLine:GetStringHeight() + 14
    end

    function reportCard:Measure()
        local width = CardWidth(self)
        reportTitle:SetWidth(width)
        reportTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        reportDesc:SetWidth(width)
        reportDesc:SetPoint("TOPLEFT", reportTitle, "BOTTOMLEFT", 0, -6)
        detailsHost:ClearAllPoints()
        detailsHost:SetPoint("TOPLEFT", reportDesc, "BOTTOMLEFT", 0, -8)
        detailsHost:SetPoint("TOPRIGHT", self, "TOPRIGHT", -15, 0)
        copyBtn:ClearAllPoints()
        copyBtn:SetPoint("TOPLEFT", detailsHost, "BOTTOMLEFT", 0, -10)
        discordBtn:ClearAllPoints()
        discordBtn:SetPoint("LEFT", copyBtn, "RIGHT", 8, 0)
        githubBtn:ClearAllPoints()
        githubBtn:SetPoint("LEFT", discordBtn, "RIGHT", 8, 0)
        return 14 + reportTitle:GetStringHeight() + 6 + reportDesc:GetStringHeight()
            + 8 + 96 + 10 + copyBtn:GetHeight() + 14
    end

    function debugCard:Measure()
        local width = CardWidth(self)
        debugTitle:SetWidth(width)
        debugTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        debugDesc:SetWidth(width)
        debugDesc:SetPoint("TOPLEFT", debugTitle, "BOTTOMLEFT", 0, -6)
        debugHint:SetWidth(width)
        debugHint:SetPoint("TOPLEFT", debugDesc, "BOTTOMLEFT", 0, -8)
        startBtn:ClearAllPoints()
        startBtn:SetPoint("TOPLEFT", debugHint, "BOTTOMLEFT", 0, -10)
        stopBtn:ClearAllPoints()
        stopBtn:SetPoint("LEFT", startBtn, "RIGHT", 8, 0)
        makeBtn:ClearAllPoints()
        makeBtn:SetPoint("LEFT", stopBtn, "RIGHT", 8, 0)
        return 14 + debugTitle:GetStringHeight() + 6 + debugDesc:GetStringHeight()
            + 8 + debugHint:GetStringHeight() + 10 + startBtn:GetHeight() + 14
    end

    function historyCard:Measure()
        local width = CardWidth(self)
        historyTitle:SetWidth(width)
        historyTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        historyDesc:SetWidth(width)
        historyDesc:SetPoint("TOPLEFT", historyTitle, "BOTTOMLEFT", 0, -6)
        local y = 14 + historyTitle:GetStringHeight() + 6 + historyDesc:GetStringHeight() + 8
        if historyEmpty:IsShown() then
            historyEmpty:SetWidth(width)
            historyEmpty:SetPoint("TOPLEFT", historyDesc, "BOTTOMLEFT", 0, -8)
            y = y + historyEmpty:GetStringHeight()
        end
        local anchor = historyEmpty:IsShown() and historyEmpty or historyDesc
        for i = 1, 3 do
            local row = historyRows[i]
            if row:IsShown() then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -6)
                row:SetPoint("RIGHT", self, "RIGHT", -15, 0)
                row:Layout()
                row._copyBtn:ClearAllPoints()
                row._copyBtn:SetPoint("RIGHT", row, "RIGHT", -8, 0)
                y = y + 6 + row:GetHeight()
                anchor = row
            end
        end
        return y + 14
    end

    function noteCard:Measure()
        local width = CardWidth(self)
        noteTitle:SetWidth(width)
        noteTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        noteBody:SetWidth(width)
        noteBody:SetPoint("TOPLEFT", noteTitle, "BOTTOMLEFT", 0, -6)
        return 14 + noteTitle:GetStringHeight() + 6 + noteBody:GetStringHeight() + 14
    end

    local function LayoutPage()
        if layingOut then return end
        layingOut = true
        lastW = content:GetWidth() or 0
        PaintStatus()
        PaintHistory()
        OneWoW_GUI:LayoutSettingsCards(content, cards)
        layingOut = false
    end

    function UI:RefreshBugReportTab()
        LayoutPage()
    end

    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        C_Timer.After(0, LayoutPage)
    end)

    LayoutPage()
    parent.Activate = LayoutPage
    C_Timer.After(0, LayoutPage)
end
