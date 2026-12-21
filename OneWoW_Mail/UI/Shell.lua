local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.Shell = {}
local Shell = ns.Shell

local MT = ns.MailTrace
local function Trace(event, fields)
    if MT.enabled then
        MT:Record("shell", event, fields)
    end
end

local shellFrame
local currentTab = "inbox"
local selected = {}
local blizzardHidden = false
local hideFromMailClosed = false
local hideFromChromeSwap = false
local blizzardModeBtn
local switchDialog

local TAB_ORDER = { "inbox", "compose", "shipments", "activity" }

local function HideBlizzardMail()
    if not MailFrame or blizzardHidden then
        return
    end
    MailFrame:SetAlpha(0)
    MailFrame:EnableMouse(false)
    if OpenAllMail then
        OpenAllMail:Hide()
        OpenAllMail:SetAlpha(0)
    end
    blizzardHidden = true
end

local function RestoreOpenAllMail()
    if not OpenAllMail then
        return
    end
    OpenAllMail:SetAlpha(1)
    if InboxFrame and InboxFrame:IsShown() then
        OpenAllMail:Show()
    end
end

local function RestoreBlizzardMail()
    if not MailFrame or not blizzardHidden then
        return
    end
    MailFrame:SetAlpha(1)
    MailFrame:EnableMouse(true)
    RestoreOpenAllMail()
    blizzardHidden = false
end

-- MAIL_CLOSED: put MailFrame back to a normal hidden state so the next open
-- is not stuck at alpha 0. Do not Show() it — Blizzard is already hiding it.
local function ResetBlizzardPark()
    if not blizzardHidden then
        return
    end
    if MailFrame then
        MailFrame:SetAlpha(1)
        MailFrame:EnableMouse(true)
    end
    if OpenAllMail then
        OpenAllMail:SetAlpha(1)
    end
    blizzardHidden = false
end

function Shell:UsesBlizzardUI()
    return ns.db.global.mail.useBlizzardUI and true or false
end

function Shell:IsMailboxOpen()
    return C_PlayerInteractionManager.IsInteractingWithNpcOfType(
        Enum.PlayerInteractionType.MailInfo
    )
end

local function HideSettingsPopover()
    if not shellFrame then
        return
    end
    if shellFrame.settingsDismisser then
        shellFrame.settingsDismisser:Hide()
    end
    if shellFrame.settingsPopover then
        shellFrame.settingsPopover:Hide()
    end
end

local function ShowMailIconMenu(button)
    local entries = {
        { kind = "title", label = L["TT_ADDRESS_BROWSE"] },
    }
    local function AddSlot(label, key, onAccept)
        tinsert(entries, {
            label = label,
            action = function()
                HideSettingsPopover()
                OneWoW_GUI:ShowIconSlotPicker(key, {
                    allowClear = true,
                    onAccept = onAccept,
                })
            end,
        })
    end
    for _, source in ipairs({ "alt", "favorite", "recent", "contact", "friend", "guild" }) do
        AddSlot(L["SRC_" .. strupper(source)], "mail:source:" .. source)
    end
    tinsert(entries, { kind = "title", label = L["TAB_ACTIVITY"] })
    local function RefreshActivity()
        if currentTab == "activity" then
            ns.ActivityUI:Refresh()
        else
            Shell:UpdateActivityBadge()
        end
    end
    AddSlot(L["ACTIVITY_PENDING_HEADER"], "mail:pending", RefreshActivity)
    AddSlot(L["ACTIVITY_LOG_HEADER"], "mail:log", RefreshActivity)
    OneWoW_GUI:ShowContextMenu(button, entries)
end

local function SelectTab(tab)
    currentTab = tab
    if not shellFrame then
        return
    end
    HideSettingsPopover()
    for _, id in ipairs(TAB_ORDER) do
        shellFrame.panels[id]:SetShown(id == tab)
    end
    Shell:UpdateActivityBadge()

    if tab == "compose" then
        if ns.Compose and ns.Compose.OnShow then
            ns.Compose:OnShow()
        end
    else
        if ns.Compose and ns.Compose.OnHide then
            ns.Compose:OnHide()
        end
    end

    if tab == "inbox" and ns.Inbox and ns.Inbox.Refresh then
        ns.Inbox:Refresh()
    elseif tab == "shipments" and ns.ShipmentsUI and ns.ShipmentsUI.Refresh then
        ns.ShipmentsUI:Refresh()
    elseif tab == "activity" and ns.ActivityUI and ns.ActivityUI.Refresh then
        ns.ActivityUI:Refresh()
    end
end

function Shell:GetSelected()
    return selected
end

function Shell:ClearSelected()
    wipe(selected)
end

function Shell:RefreshInbox()
    if ns.Inbox and ns.Inbox.Refresh then
        ns.Inbox:Refresh()
    end
end

--- Intentional close (X / Escape / Toggle): confirm if Activity has pending review.
function Shell:RequestClose()
    Trace("request_close", { pending = ns.AutoRun and ns.AutoRun:HasPending() or false })
    local function proceed()
        -- Prefer CloseMail so Blizzard tears down the mailbox session (MAIL_CLOSED).
        -- Always hide our shell too: CloseMail can be a no-op while the chrome is
        -- still up (missed interaction end, /1wmail-only, etc.), which made the X
        -- look dead.
        local interacting = C_PlayerInteractionManager.IsInteractingWithNpcOfType(
            Enum.PlayerInteractionType.MailInfo
        )
        Trace("proceed_close", { interacting = interacting and true or false })
        if interacting then
            CloseMail()
        end
        if shellFrame and shellFrame:IsShown() then
            hideFromMailClosed = true
            Shell:Hide()
            hideFromMailClosed = false
            Shell:ClearSelected()
        end
    end
    if ns.AutoRun then
        ns.AutoRun:RequestClose(proceed)
    else
        proceed()
    end
end

local function HideSwitchDialog()
    if switchDialog and switchDialog.frame then
        switchDialog.frame:Hide()
    end
end

function Shell:UpdateModeChrome()
    local useBlizzard = self:UsesBlizzardUI()
    local mailboxOpen = self:IsMailboxOpen()
    if shellFrame and shellFrame.settingsUseWowUIRefresh then
        shellFrame.settingsUseWowUIRefresh(true, useBlizzard)
    end
    if blizzardModeBtn then
        if useBlizzard and mailboxOpen then
            blizzardModeBtn:Show()
        else
            blizzardModeBtn:Hide()
        end
    end
end

function Shell:EnsureModeButtons()
    if not MailFrame then
        return
    end
    if not blizzardModeBtn then
        local closeBtn = MailFrame.CloseButton
        local btn = OneWoW_GUI:CreateFitTextButton(MailFrame, {
            text = L["USE_ONEUI"],
            height = 22,
            minWidth = 48,
            paddingX = 16,
        })
        if closeBtn then
            btn:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
        else
            btn:SetPoint("TOPRIGHT", MailFrame, "TOPRIGHT", -28, -8)
        end
        btn:SetFrameStrata("HIGH")
        btn:SetFrameLevel((MailFrame:GetFrameLevel() or 0) + 10)
        btn:SetScript("OnClick", function()
            Shell:SetUseBlizzardUI(false)
        end)
        btn:SetScript("OnEnter", function(myself)
            GameTooltip:SetOwner(myself, "ANCHOR_BOTTOM")
            GameTooltip:SetText(L["USE_ONEUI"])
            GameTooltip:AddLine(L["TT_USE_ONEUI"], OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", GameTooltip_Hide)
        blizzardModeBtn = btn
        OneWoW_GUI:RegisterFontRoot(btn, function()
            if blizzardModeBtn then
                blizzardModeBtn:SetFitText(L["USE_ONEUI"])
            end
        end)
    else
        blizzardModeBtn:SetFitText(L["USE_ONEUI"])
    end
    self:UpdateModeChrome()
end

local function HideShellChrome()
    HideSettingsPopover()
    HideSwitchDialog()
    if ns.Compose and ns.Compose.OnHide then
        ns.Compose:OnHide()
    end
    if shellFrame then
        hideFromChromeSwap = true
        shellFrame:Hide()
        hideFromChromeSwap = false
    end
end

local function ApplyBlizzardMode()
    ns.db.global.mail.useBlizzardUI = true
    if ns.AutoRun and ns.AutoRun.StandDownEngine then
        ns.AutoRun:StandDownEngine()
    end
    if ns.NativeSend then
        ns.NativeSend:DeactivateAll()
    end
    HideShellChrome()
    RestoreBlizzardMail()
    Shell:EnsureModeButtons()
    Shell:UpdateModeChrome()
end

local function ConfirmSwitchToBlizzard()
    if not switchDialog then
        switchDialog = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_MailSwitchPending",
            title = L["CLOSE_PENDING_TITLE"],
            message = L["SWITCH_PENDING_BODY"],
            buttons = {
                {
                    text = L["CLOSE_PENDING_BACK"],
                    onClick = function(frame)
                        frame:Hide()
                        Shell:UpdateModeChrome()
                    end,
                },
                {
                    text = SWITCH,
                    onClick = function(frame)
                        frame:Hide()
                        if ns.AutoRun then
                            ns.AutoRun:Discard()
                        end
                        ApplyBlizzardMode()
                    end,
                },
            },
        })
    end
    switchDialog.frame:Show()
    switchDialog.frame:Raise()
end

function Shell:SetUseBlizzardUI(wantBlizzard)
    wantBlizzard = wantBlizzard and true or false
    if wantBlizzard == self:UsesBlizzardUI() then
        self:UpdateModeChrome()
        return
    end
    if not wantBlizzard then
        ns.db.global.mail.useBlizzardUI = false
        self:UpdateModeChrome()
        if self:IsMailboxOpen() then
            self:Show()
            if ns.AutoRun and ns.AutoRun.ArmEngineIfNeeded then
                ns.AutoRun:ArmEngineIfNeeded()
            end
        end
        return
    end
    if ns.SendQueue:IsBusy() then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["ERR_SWITCH_SEND_RUNNING"])
        self:UpdateModeChrome()
        return
    end
    if ns.AutoRun and ns.AutoRun.IsProcessing and ns.AutoRun:IsProcessing() then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["ERR_SWITCH_SEND_RUNNING"])
        self:UpdateModeChrome()
        return
    end
    if ns.Collect and ns.Collect:IsRunning() then
        ns.Collect:Cancel()
    end
    if not self:IsMailboxOpen() then
        ns.db.global.mail.useBlizzardUI = true
        self:UpdateModeChrome()
        return
    end
    if ns.AutoRun and ns.AutoRun:HasPending() then
        ConfirmSwitchToBlizzard()
        self:UpdateModeChrome()
        return
    end
    ApplyBlizzardMode()
end

function Shell:CreateSettingsButton(parent)
    return OneWoW_GUI:CreateSettingsButton(parent)
end

function Shell:Ensure()
    if shellFrame then
        return shellFrame
    end

    local C = ns.Constants.GUI
    local position = ns.db.global.mainFramePosition
    shellFrame = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_MailShell",
        width = math.max(C.MIN_WIDTH, position.width or C.WINDOW_WIDTH),
        height = math.max(C.MIN_HEIGHT, position.height or C.WINDOW_HEIGHT),
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
    })
    do
        local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
        shellFrame:SetBackdropColor(r, g, b, 1)
    end
    shellFrame:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    shellFrame:SetResizable(true)
    OneWoW_GUI:BindWindowFit(shellFrame, {
        setBounds = function(frame, sw, sh)
            frame:SetResizeBounds(C.MIN_WIDTH, C.MIN_HEIGHT, math.max(C.MIN_WIDTH, sw), math.max(C.MIN_HEIGHT, sh))
        end,
    })
    OneWoW_GUI:RestoreWindowAnchor(shellFrame, position)
    shellFrame:SetFrameStrata("HIGH")
    shellFrame:SetToplevel(true)
    shellFrame:Hide()

    -- Escape (UISpecialFrames) hides the shell without CloseMail, which used to
    -- leave AutoRun.mailOpen stuck. Route through RequestClose / CloseMail.
    shellFrame:HookScript("OnHide", function(myself)
        if hideFromMailClosed or hideFromChromeSwap then
            return
        end
        if ns.AutoRun and ns.AutoRun:HasPending() then
            C_Timer.After(0, function()
                if myself then
                    myself:Show()
                end
                Shell:RequestClose()
            end)
            return
        end
        CloseMail()
    end)

    local titleBar = OneWoW_GUI:CreateTitleBar(shellFrame, {
        title = L["ADDON_TITLE"],
        showBrand = true,
        shortBrand = true,
        onClose = function()
            Shell:RequestClose()
        end,
    })
    shellFrame.titleBar = titleBar
    -- Keep the X above title-bar drag chrome so clicks always reach it.
    if titleBar._closeBtn then
        titleBar._closeBtn:SetFrameLevel(titleBar:GetFrameLevel() + 10)
    end
    OneWoW_GUI:BindWindowDrag(shellFrame, {
        handles = { shellFrame, titleBar },
        onStop = function(myself)
            OneWoW_GUI:SaveWindowPosition(myself, ns.db.global.mainFramePosition)
        end,
    })
    local grip = OneWoW_GUI:CreateResizeGrip(shellFrame, {
        onMouseUp = function()
            OneWoW_GUI:SaveWindowPosition(shellFrame, ns.db.global.mainFramePosition)
            -- Expanded rows measure their details at the current content width.
            if currentTab == "inbox" then
                ns.Inbox:Refresh()
            elseif currentTab == "activity" then
                ns.ActivityUI:Refresh()
            end
        end,
    })

    local tabBar = OneWoW_GUI:CreateLayoutFrame(shellFrame)
    local tabH = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    tabBar:SetHeight(tabH)
    local pageHost = OneWoW_GUI:CreatePageHost(shellFrame, {
        titleBar = titleBar, tabs = tabBar, topGap = OneWoW_GUI:GetSpacing("XS"),
        bottomInset = grip:GetHeight(),
    })
    local settingsBtn = self:CreateSettingsButton(shellFrame)
    titleBar:SetDockInsetTarget(tabBar, settingsBtn)

    local packed = OneWoW_GUI:CreatePackedTabBar(tabBar, {
        height = tabH,
        menuWidth = 320,
        onSelect = SelectTab,
    })
    packed:SetAllPoints(tabBar)
    shellFrame.tabBar = tabBar
    shellFrame.packed = packed

    shellFrame.panels = {}
    for _, id in ipairs(TAB_ORDER) do
        local panel = OneWoW_GUI:CreateLayoutFrame(pageHost)
        panel:SetAllPoints()
        panel:Hide()
        shellFrame.panels[id] = panel
    end

    local pending = OneWoW_GUI:CreateFitTextButton(tabBar, {
        text = L["TAB_ACTIVITY"],
        height = tabH,
        toggleable = true,
        tooltipTitle = L["ACTIVITY_PENDING_HEADER"],
        onClick = function() SelectTab("activity") end,
    })
    pending:SetPoint("RIGHT", tabBar, "RIGHT", 0, 0)
    pending:Hide()
    shellFrame.pending = pending
    shellFrame.settingsBtn = settingsBtn
    self:UpdateActivityBadge()

    local settingsDismisser = CreateFrame("Button", nil, shellFrame)
    settingsDismisser:SetAllPoints(shellFrame)
    settingsDismisser:SetFrameLevel(tabBar:GetFrameLevel() + 20)
    settingsDismisser:Hide()
    settingsDismisser:SetScript("OnClick", HideSettingsPopover)
    shellFrame.settingsDismisser = settingsDismisser

    local popover = OneWoW_GUI:CreateFrame(shellFrame, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    popover:SetPoint("TOPRIGHT", settingsBtn, "BOTTOMRIGHT", 0, -4)
    popover:SetFrameLevel(settingsDismisser:GetFrameLevel() + 1)
    popover:EnableMouse(true)
    popover:Hide()
    shellFrame.settingsPopover = popover

    local inset = OneWoW_GUI:GetSpacing("MD")
    local gap = OneWoW_GUI:GetSpacing("SM")
    local _, content = OneWoW_GUI:CreateScrollFrame(popover, { edge = inset })
    local popTitle = OneWoW_GUI:CreateFS(content, 12)
    OneWoW_GUI:BindThemeColor(popTitle, "text", "ACCENT_PRIMARY")
    local popRows

    local function PlacePopRow(row, y)
        row.refs.label:ClearAllPoints()
        row.refs.label:SetPoint("TOPLEFT", content, "TOPLEFT", 12, y)
        row.refs.button:ClearAllPoints()
        row.refs.button:SetPoint("TOPRIGHT", content, "TOPRIGHT", -12, y)
        return row.nextY + (y - row.y)
    end

    local function EnsurePopRows(width)
        if popRows then
            return
        end
        popRows = {}
        local function Add(key, label, description, value, onValueChange)
            local nextY, refresh, refs = OneWoW_GUI:CreateToggleRow(content, {
                yOffset = 0,
                contentWidth = width,
                label = label,
                description = description,
                isEnabled = true,
                value = value,
                onValueChange = onValueChange,
            })
            popRows[key] = { refresh = refresh, refs = refs, nextY = nextY, y = 0 }
        end
        Add("useWowUI", L["SETTINGS_USE_WOWUI"], L["TT_USE_WOWUI"], Shell:UsesBlizzardUI(), function(newVal)
            Shell:SetUseBlizzardUI(newVal)
        end)
        Add("autoGold", L["FILTER_GOLD"], L["TT_AUTO_COLLECT_GOLD"], ns.db.global.mail.autoCollectGold, function(newVal)
            ns.db.global.mail.autoCollectGold = newVal == true
        end)
        Add("autoItems", L["FILTER_ITEMS"], L["TT_AUTO_COLLECT_ITEMS"], ns.db.global.mail.autoCollectItems, function(newVal)
            ns.db.global.mail.autoCollectItems = newVal == true
        end)
        shellFrame.settingsUseWowUIRefresh = popRows.useWowUI.refresh
    end

    local autoLabel = OneWoW_GUI:CreateFS(content, 11)
    OneWoW_GUI:BindThemeColor(autoLabel, "text", "TEXT_PRIMARY")

    local ackLabel = OneWoW_GUI:CreateFS(content, 11)
    OneWoW_GUI:BindThemeColor(ackLabel, "text", "TEXT_PRIMARY")
    local Const = ns.Constants
    local ackSlider = OneWoW_GUI:CreateSlider(content, {
        minVal = Const.SEND_ACK_TIMEOUT_MIN,
        maxVal = Const.SEND_ACK_TIMEOUT_MAX,
        step = 1,
        currentVal = ns.SendResult:GetAckTimeout(),
        getLabel = function(pos)
            return string.format("%ds", pos)
        end,
        onChange = function(seconds)
            ns.db.global.mail.sendAckTimeout = seconds
        end,
    })
    local ackTip = OneWoW_GUI:CreateFS(content, 10)
    OneWoW_GUI:BindThemeColor(ackTip, "text", "TEXT_MUTED")
    local designer = OneWoW_GUI:CreateFitTextButton(content, {
        text = L["ICON_DESIGNER"],
        height = Const.GUI.BUTTON_HEIGHT,
        onClick = ShowMailIconMenu,
    })
    local function LayoutPopover()
        if not popover:IsShown() then return end
        local width = math.min(tabBar:GetWidth() - 2 * inset, math.max(360, designer:GetWidth(),
            OneWoW_GUI:MeasureStringWidth(L["SETTINGS_SEND_ACK_TIMEOUT"], 11)))
        EnsurePopRows(width)
        content:SetWidth(width)
        local y = 0
        local function Place(widget, x, top)
            widget:ClearAllPoints()
            widget:SetPoint("TOPLEFT", content, "TOPLEFT", x, -top)
        end
        local function Label(fs, text)
            Place(fs, 0, y)
            fs:SetJustifyH("LEFT")
            fs:SetWordWrap(true)
            fs:SetWidth(width)
            fs:SetText(text)
            y = y + fs:GetStringHeight() + gap
        end
        Label(popTitle, SETTINGS)
        popRows.useWowUI.refresh(true, Shell:UsesBlizzardUI())
        popRows.autoGold.refresh(true, ns.db.global.mail.autoCollectGold == true)
        popRows.autoItems.refresh(true, ns.db.global.mail.autoCollectItems == true)
        y = -PlacePopRow(popRows.useWowUI, -y)
        Label(autoLabel, L["AUTO_COLLECT"])
        y = -PlacePopRow(popRows.autoGold, -y)
        y = -PlacePopRow(popRows.autoItems, -y)
        Label(ackLabel, L["SETTINGS_SEND_ACK_TIMEOUT"])
        Place(ackSlider, 0, y)
        ackSlider:SetWidth(width)
        y = y + ackSlider:GetHeight() + gap
        Label(ackTip, L["TT_SETTINGS_SEND_ACK_TIMEOUT"])
        Place(designer, 0, y)
        y = y + designer:GetHeight()
        content:SetHeight(y)
        local maxHeight = shellFrame:GetHeight() - titleBar:GetHeight() - tabBar:GetHeight() - grip:GetHeight() - 2 * inset
        popover:SetSize(width + 2 * inset, math.min(maxHeight, y + 2 * inset))
    end
    popover:HookScript("OnShow", LayoutPopover)
    shellFrame:HookScript("OnSizeChanged", LayoutPopover)

    -- Keep the gear above the dismisser so toggle still works while open.
    settingsBtn:SetFrameLevel(settingsDismisser:GetFrameLevel() + 2)
    settingsBtn:HookScript("OnClick", function()
        if popover:IsShown() then
            HideSettingsPopover()
            return
        end
        ackSlider.slider:SetValue(ns.SendResult:GetAckTimeout())
        settingsDismisser:Show()
        popover:Show()
    end)

    if ns.Inbox and ns.Inbox.Create then
        ns.Inbox:Create(shellFrame.panels.inbox)
    end
    if ns.Compose and ns.Compose.Create then
        ns.Compose:Create(shellFrame.panels.compose)
    end
    if ns.ShipmentsUI and ns.ShipmentsUI.Create then
        ns.ShipmentsUI:Create(shellFrame.panels.shipments)
    end
    if ns.ActivityUI and ns.ActivityUI.Create then
        ns.ActivityUI:Create(shellFrame.panels.activity)
    end

    tinsert(UISpecialFrames, "OneWoW_MailShell")
    -- Standalone mailbox window is outside the hub rebuild; opt in to live font changes.
    OneWoW_GUI:RegisterFontRoot(shellFrame, function()
        Shell:UpdateActivityBadge()
        LayoutPopover()
    end)
    self:EnsureModeButtons()
    return shellFrame
end

function Shell:Show()
    if self:UsesBlizzardUI() and self:IsMailboxOpen() then
        self:EnsureModeButtons()
        Trace("show_blizzard", {})
        self:UpdateModeChrome()
        return
    end
    self:Ensure()
    self:EnsureModeButtons()
    HideBlizzardMail()
    Trace("show", { tab = currentTab })
    shellFrame:Show()
    if currentTab == "other" then
        currentTab = "inbox"
    end
    SelectTab(currentTab or "inbox")
    self:UpdateModeChrome()
    if currentTab == "compose" and ns.NativeSend then
        C_Timer.After(0, function()
            ns.NativeSend:ReassertPark()
        end)
    end
end

-- Pin Activity outside the overflow menu while it has reviews waiting.
function Shell:UpdateActivityBadge()
    if not shellFrame then return end
    local tabs = {
        { id = "inbox", label = INBOX },
        { id = "compose", label = L["TAB_COMPOSE"] },
        { id = "shipments", label = L["TAB_SHIPMENTS"] },
    }
    local count = ns.AutoRun:GetPendingGroupCount()
    local pending = shellFrame.pending
    local gap = OneWoW_GUI:GetSpacing("SM")
    local reserve = 0
    pending:SetShown(count > 0)
    if count > 0 then
        pending:SetFitText(string.format("%s (%d)", L["TAB_ACTIVITY"], count))
        pending:SetActive(currentTab == "activity")
        reserve = reserve + pending:GetWidth() + gap
        local canvas = OneWoW_GUI:ApplyIconDesign(pending, OneWoW_GUI:GetIconSlot("mail:pending"), 16)
        if canvas then
            canvas:ClearAllPoints()
            canvas:SetPoint("RIGHT", pending, "LEFT", -gap, 0)
            reserve = reserve + canvas:GetWidth() + gap
        end
    else
        tinsert(tabs, { id = "activity", label = L["TAB_ACTIVITY"] })
    end
    pending:FitToFont()
    shellFrame.tabBar:SetHeight(pending:GetHeight())
    shellFrame.packed:SetState({ tabs = tabs, selected = currentTab, reserveRight = reserve })
end

function Shell:Hide()
    HideSwitchDialog()
    if not shellFrame or not shellFrame:IsShown() then
        ResetBlizzardPark()
        self:UpdateModeChrome()
        return
    end
    Trace("hide", {})
    HideSettingsPopover()
    if ns.Compose and ns.Compose.OnMailboxClosed then
        ns.Compose:OnMailboxClosed()
    elseif ns.Compose and ns.Compose.OnHide then
        ns.Compose:OnHide()
    end
    shellFrame:Hide()
    ResetBlizzardPark()
    self:UpdateModeChrome()
end

function Shell:Toggle()
    if self:IsMailboxOpen() and self:UsesBlizzardUI() then
        self:SetUseBlizzardUI(false)
        return
    end
    if shellFrame and shellFrame:IsShown() then
        self:RequestClose()
    else
        self:Show()
    end
end

function Shell:IsShown()
    return shellFrame and shellFrame:IsShown()
end

function Shell:FullReset()
    HideSwitchDialog()
    if switchDialog then
        switchDialog = nil
    end
    if ns.Compose and ns.Compose.OnHide then
        ns.Compose:OnHide()
    end
    if shellFrame then
        OneWoW_GUI:UnregisterFontRoot(shellFrame)
        hideFromMailClosed = true
        shellFrame:Hide()
        hideFromMailClosed = false
        OneWoW_GUI:RetireFrame(shellFrame)
        for i = #UISpecialFrames, 1, -1 do
            if UISpecialFrames[i] == "OneWoW_MailShell" then
                tremove(UISpecialFrames, i)
            end
        end
        if OneWoW_MailShell == shellFrame then
            OneWoW_MailShell = nil
        end
        shellFrame = nil
    end
    if blizzardModeBtn then
        OneWoW_GUI:UnregisterFontRoot(blizzardModeBtn)
        blizzardModeBtn:Hide()
        OneWoW_GUI:RetireFrame(blizzardModeBtn)
        blizzardModeBtn = nil
    end
    if ns.Inbox and ns.Inbox.Reset then
        ns.Inbox:Reset()
    end
    if ns.Compose and ns.Compose.Reset then
        ns.Compose:Reset()
    end
    if ns.ShipmentsUI and ns.ShipmentsUI.Reset then
        ns.ShipmentsUI:Reset()
    end
    if ns.ActivityUI and ns.ActivityUI.Reset then
        ns.ActivityUI:Reset()
    end
end

function Shell:ApplyTheme()
    if not shellFrame then
        return
    end
    local r, g, b = OneWoW_GUI:GetThemeColor("BG_PRIMARY")
    shellFrame:SetBackdropColor(r, g, b, 1)
    shellFrame:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    OneWoW_GUI:ApplyFontToFrame(shellFrame)
end

ns.Shell.SelectTab = SelectTab

function Shell:Initialize()
    if self._wired then
        return
    end
    self._wired = true

    local f = CreateFrame("Frame")
    f:RegisterEvent("MAIL_SHOW")
    f:RegisterEvent("MAIL_CLOSED")
    f:RegisterEvent("MAIL_INBOX_UPDATE")
    f:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_HIDE")
    f:SetScript("OnEvent", function(_, event, ...)
        if event == "MAIL_SHOW" then
            Shell:Show()
        elseif event == "MAIL_CLOSED" then
            hideFromMailClosed = true
            Shell:Hide()
            hideFromMailClosed = false
            Shell:ClearSelected()
        elseif event == "MAIL_INBOX_UPDATE" then
            if Shell:IsShown() then
                Shell:RefreshInbox()
            end
        elseif event == "PLAYER_INTERACTION_MANAGER_FRAME_HIDE" then
            local itype = ...
            if itype == Enum.PlayerInteractionType.MailInfo then
                hideFromMailClosed = true
                Shell:Hide()
                hideFromMailClosed = false
            end
        end
    end)
end
