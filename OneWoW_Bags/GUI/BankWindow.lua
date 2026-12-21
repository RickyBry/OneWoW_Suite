local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local Constants = ns.Constants
local WH = ns.WindowHelpers
local BankInfoBar = ns.BankInfoBar
local BankSet = ns.BankSet
local BankCategoryManager = ns.BankCategoryManager
local BankCategoryView = ns.BankCategoryView
local BankBar = ns.BankBar
local BankTabView = ns.BankTabView
local ListView = ns.ListView
local Explorer = ns.Explorer
local InventoryDisplay = ns.InventoryDisplay
local GuildBankSet = ns.GuildBankSet
local GuildBankBar = ns.GuildBankBar
local GuildBankInfoBar = ns.GuildBankInfoBar
local GuildBankTabView = ns.GuildBankTabView
local GuildBankCategoryManager = ns.GuildBankCategoryManager
local CategoryView = ns.CategoryView
local GuildBankLog = ns.GuildBankLog

local ipairs, pcall = ipairs, pcall

local C_Bank = C_Bank
local C_Timer = C_Timer
local C_PlayerInteractionManager = C_PlayerInteractionManager
local max = math.max

ns.BankGUI = ns.BankGUI or {}
local BankGUI = ns.BankGUI

local MainWindow = nil
local isInitialized = false
local contentScrollFrame = nil
local contentFrame = nil
local titleBar = nil
local contentArea = nil
local purchasePromptFrame = nil
local lastBuiltBankType = nil
local lastPurchasedTabCount = nil
local forcedPurchasePromptBankType = nil

local PURCHASE_PROMPT_HEIGHT = 280

local function GetDB()
    return ns:GetDB()
end

local function GetLayoutController()
    return ns.WindowLayoutController
end

local function GetActiveBankType()
    local db = GetDB()
    if db and db.global.bankShowWarband then
        return Enum.BankType.Account
    end
    return Enum.BankType.Character
end

local function IsExplorerBank()
    return Explorer:IsBankActive()
end

local function IsGuildLive()
    return (ns.guildBankOpen == true or ns.bankWindowSource == "guild") and not IsExplorerBank()
end

local function RaiseChrome(frame)
    if not frame or not contentArea or not MainWindow then return end
    frame:SetFrameStrata(MainWindow:GetFrameStrata())
    frame:SetFrameLevel(contentArea:GetFrameLevel() + 20)
end

local function ApplyBankSourceChrome()
    if not contentArea then return end
    if contentScrollFrame then
        contentScrollFrame:SetFrameLevel(contentArea:GetFrameLevel() + 1)
    end
    if IsExplorerBank() then
        BankInfoBar:UpdateVisibility()
        GuildBankInfoBar:GetFrame():Hide()
        BankBar:SetShown(false)
        GuildBankBar:SetShown(false)
        RaiseChrome(BankInfoBar:GetFrame())
        return
    end
    if IsGuildLive() then
        BankInfoBar:GetFrame():Hide()
        BankBar:SetShown(false)
        GuildBankInfoBar:GetFrame():Show()
        GuildBankInfoBar:UpdateVisibility()
        GuildBankInfoBar:Reflow()
        GuildBankBar:SetShown(ns:GetDB().global.showBankBagsBar ~= false)
        GuildBankBar:Reflow()
        GuildBankBar:UpdateTabHighlights()
        GuildBankBar:UpdateGold()
        RaiseChrome(GuildBankInfoBar:GetFrame())
        RaiseChrome(GuildBankBar:GetFrame())
        return
    end
    GuildBankInfoBar:GetFrame():Hide()
    GuildBankBar:SetShown(false)
    BankInfoBar:GetFrame():Show()
    BankInfoBar:UpdateVisibility()
    BankBar:SetShown(ns.BankController:Get("showBagsBar") ~= false)
    BankBar:Reflow()
    RaiseChrome(BankInfoBar:GetFrame())
    RaiseChrome(BankBar:GetFrame())
end

local function GetPurchasedTabCount(bankType)
    return C_Bank.FetchNumPurchasedBankTabs(bankType) or 0
end

local function GetPurchasePromptData(bankType, allowPurchasedTabs)
    if not bankType then
        return nil
    end
    if not allowPurchasedTabs and GetPurchasedTabCount(bankType) > 0 then
        return nil
    end
    if not C_Bank.CanPurchaseBankTab(bankType) then
        return nil
    end
    return C_Bank.FetchNextPurchasableBankTabData(bankType)
end

local function GetRequestedPurchasePrompt()
    local activeBankType = GetActiveBankType()
    if forcedPurchasePromptBankType and forcedPurchasePromptBankType == activeBankType then
        return activeBankType, true
    end

    if GetPurchasedTabCount(activeBankType) == 0 then
        return activeBankType, false
    end

    return nil, false
end

local function ShouldShowPurchasePrompt()
    local bankType, allowPurchasedTabs = GetRequestedPurchasePrompt()
    local tabData = GetPurchasePromptData(bankType, allowPurchasedTabs)
    return tabData ~= nil, tabData, bankType
end

local function TrackBuiltBankState()
    lastBuiltBankType = GetActiveBankType()
    lastPurchasedTabCount = GetPurchasedTabCount(lastBuiltBankType)
end

local function ApplyPurchasePromptTheme(promptFrame)
    if not promptFrame then return end

    promptFrame:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
    promptFrame:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    promptFrame.inner:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
    promptFrame.inner:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
end

local function UpdatePurchasePromptFrameLevel(promptFrame)
    if not promptFrame or not contentFrame then return end

    local targetLevel = max(contentFrame:GetFrameLevel() + 100, 100)
    promptFrame:SetFrameStrata(MainWindow and MainWindow:GetFrameStrata() or "DIALOG")
    promptFrame:SetFrameLevel(targetLevel)

    if promptFrame.inner then
        promptFrame.inner:SetFrameStrata(promptFrame:GetFrameStrata())
        promptFrame.inner:SetFrameLevel(targetLevel + 1)
    end

    if promptFrame.TabCostFrame then
        promptFrame.TabCostFrame:SetFrameStrata(promptFrame:GetFrameStrata())
        promptFrame.TabCostFrame:SetFrameLevel(targetLevel + 2)
    end
end

function BankGUI:InitMainWindow()
    if isInitialized then return end

    local db = GetDB()
    MainWindow = WH:CreateWindowShell({
        name = "OneWoW_BankMainWindow",
        positionDBKey = "bankFramePosition",
        defaultHeight = Constants.GUI.WINDOW_HEIGHT,
        onHide = function()
            if not isInitialized then return end
            BankGUI._layoutInProgress = false
            forcedPurchasePromptBankType = nil
            BankGUI:RestoreBlizzardPurchaseButton()
            if purchasePromptFrame then
                purchasePromptFrame:Hide()
            end
            BankGUI:CleanupAllViews()
            BankInfoBar:ClearSearch()
            GuildBankInfoBar:ClearSearch()
            GuildBankLog:Hide()
            ns.activeBankExpansionFilter = nil
            OneWoW_GUI:SaveWindowPosition(MainWindow, db.global.bankFramePosition)
            if Explorer:IsBankActive() then
                Explorer:LeaveBank()
            end
            if ns.guildBankOpen then
                ns.guildBankOpen = false
                GuildBankSet:ReleaseAll()
                GuildBankSet:ClearCache()
                if ns.RestoreGuildBankFrame then
                    ns:RestoreGuildBankFrame()
                end
                C_Timer.After(0, function()
                    C_PlayerInteractionManager.ClearInteraction(Enum.PlayerInteractionType.GuildBanker)
                end)
            end
            if ns.bankOpen then
                ns.bankOpen = false
                ns:ReleaseBlizzardBankPanel()
                BankSet:ReleaseAll()
                C_Timer.After(0, function()
                    C_Bank.CloseBankFrame()
                end)
            end
        end,
        onDragStop = function()
            if isInitialized then ns:RequestLayoutRefresh("bank", "drag_stop") end
        end,
        getScale = function()
            return ns.BankController:Get("scale")
        end,
    })

    if not MainWindow then return end

    local factionTheme = OneWoW_GUI:GetSetting("minimap.theme") or "horde"
    local bankSettingsBtn
    titleBar, bankSettingsBtn = WH:CreateWindowTitleBar(MainWindow, {
        title = BANK,
        factionTheme = factionTheme,
        onClose = function() MainWindow:Hide() end,
        settingsText = SETTINGS,
        onSettings = function()
            if ns.Settings then
                ns.Settings:Toggle()
            end
        end,
    })
    WH:AttachSuiteTitleBarButtons(titleBar, bankSettingsBtn)
    contentArea = WH:CreateContentArea(MainWindow)

    local infoBar = BankInfoBar:Create(contentArea)
    GuildBankInfoBar:Create(contentArea)
    GuildBankInfoBar:GetFrame():Hide()
    if titleBar and infoBar then
        titleBar:SetDockInsetTarget(function(inset)
            local docks = titleBar._owbInfoBarDocks
            if docks then
                for _, applyDock in ipairs(docks) do
                    applyDock(inset)
                end
            end
        end, bankSettingsBtn)
    end
    local bankBar = BankBar:Create(contentArea)
    GuildBankBar:Create(contentArea)
    GuildBankBar:SetShown(false)
    BankInfoBar:UpdateVisibility()
    BankBar:SetShown(ns.BankController:Get("showBagsBar") ~= false)

    local hideScrollBar = ns.BankController:Get("hideScrollBar")
    contentScrollFrame, contentFrame = WH:CreateScrollScaffold({
        contentArea = contentArea,
        scrollName = "OneWoW_BankContentScroll",
        topAnchor = infoBar,
        bottomAnchor = bankBar,
        hideScrollBar = hideScrollBar,
    })

    WH:SetupResizeButton(MainWindow, BankGUI, "bankFramePosition")
    WH:AttachLayoutOnShow(MainWindow, "bank", function()
        if Explorer:IsBankActive() then
            return ns.SavedInventoryBank:IsBuilt()
        end
        if ns.guildBankOpen then
            return GuildBankSet.isBuilt
        end
        return BankSet.isBuilt
    end)
    OneWoW_GUI:RegisterFontRoot(MainWindow, function()
        BankInfoBar:Reflow()
        BankBar:Reflow()
        if purchasePromptFrame and purchasePromptFrame:IsShown() then
            BankGUI:ReflowPurchasePrompt(purchasePromptFrame)
        end
        ns:RequestLayoutRefresh("bank", "font")
    end)
    isInitialized = true
end

function BankGUI:EnsurePurchasePrompt()
    if purchasePromptFrame or not contentFrame then
        return purchasePromptFrame
    end

    local promptFrame = OneWoW_GUI:CreateFrame(contentFrame, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    promptFrame:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, 0)
    promptFrame:SetPoint("TOPRIGHT", contentFrame, "TOPRIGHT", 0, 0)
    promptFrame:SetHeight(PURCHASE_PROMPT_HEIGHT)
    promptFrame:Hide()

    local inner = OneWoW_GUI:CreateFrame(promptFrame, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_DEFAULT",
        shadow = true,
    })
    inner:SetPoint("TOPLEFT", promptFrame, "TOPLEFT", 18, -18)
    inner:SetPoint("TOPRIGHT", promptFrame, "TOPRIGHT", -18, -18)
    inner:SetPoint("BOTTOMLEFT", promptFrame, "BOTTOMLEFT", 18, 18)
    inner:SetPoint("BOTTOMRIGHT", promptFrame, "BOTTOMRIGHT", -18, 18)
    promptFrame.inner = inner

    local pad = OneWoW_GUI:GetSpacing("LG")
    local title = OneWoW_GUI:CreateFS(inner, 16)
    title:SetPoint("TOPLEFT", inner, "TOPLEFT", pad, -pad)
    title:SetPoint("TOPRIGHT", inner, "TOPRIGHT", -pad, -pad)
    title:SetJustifyH("CENTER")
    title:SetJustifyV("MIDDLE")
    title:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    promptFrame.Title = title

    local promptText = OneWoW_GUI:CreateFS(inner, 14)
    promptText:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -pad)
    promptText:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", 0, -pad)
    promptText:SetJustifyH("CENTER")
    promptText:SetJustifyV("TOP")
    promptText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(promptText, "text", "TEXT_PRIMARY")
    promptFrame.PromptText = promptText

    local tabCostFrame = OneWoW_GUI:CreateLayoutFrame(inner)
    tabCostFrame:SetHeight(30)
    tabCostFrame:SetPoint("TOPLEFT", promptText, "BOTTOMLEFT", 0, -pad)
    tabCostFrame:SetPoint("TOPRIGHT", promptText, "BOTTOMRIGHT", 0, -pad)
    promptFrame.TabCostFrame = tabCostFrame

    local moneyDisplay = OneWoW_GUI:CreateFS(tabCostFrame, 13)
    moneyDisplay:SetPoint("CENTER", tabCostFrame, "CENTER", -30, 0)
    moneyDisplay:SetJustifyH("CENTER")
    OneWoW_GUI:BindThemeColor(moneyDisplay, "text", "TEXT_PRIMARY")
    tabCostFrame.MoneyDisplay = moneyDisplay

    local purchaseButtonAnchor = OneWoW_GUI:CreateLayoutFrame(tabCostFrame)
    purchaseButtonAnchor:SetSize(105, 21)
    purchaseButtonAnchor:SetPoint("LEFT", moneyDisplay, "RIGHT", 12, 0)
    tabCostFrame.PurchaseButtonAnchor = purchaseButtonAnchor

    local tabCost = OneWoW_GUI:CreateFS(tabCostFrame, 13)
    tabCost:SetPoint("RIGHT", moneyDisplay, "LEFT", -10, 0)
    tabCost:SetJustifyH("RIGHT")
    tabCost:SetText(COSTS_LABEL)
    OneWoW_GUI:BindThemeColor(tabCost, "text", "ACCENT_PRIMARY")
    tabCostFrame.TabCost = tabCost

    promptFrame:SetScript("OnShow", function(myself)
        myself:RegisterEvent("PLAYER_MONEY")
    end)
    promptFrame:SetScript("OnHide", function(myself)
        myself:UnregisterEvent("PLAYER_MONEY")
    end)
    promptFrame:SetScript("OnEvent", function()
        if MainWindow and MainWindow:IsShown() then
            ns:RequestLayoutRefresh("bank", "purchase_money")
        end
    end)

    ApplyPurchasePromptTheme(promptFrame)
    UpdatePurchasePromptFrameLevel(promptFrame)
    purchasePromptFrame = promptFrame
    return purchasePromptFrame
end

function BankGUI:AttachBlizzardPurchaseButton(bankType)
    local promptFrame = self:EnsurePurchasePrompt()
    if not promptFrame then return nil end
    if not (BankFrame and BankFrame.BankPanel and BankFrame.BankPanel.PurchasePrompt) then return nil end

    local blizzardButton = BankFrame.BankPanel.PurchasePrompt.TabCostFrame and BankFrame.BankPanel.PurchasePrompt.TabCostFrame.PurchaseButton
    if not blizzardButton then return nil end

    if not promptFrame._originalPurchaseButtonParent then
        promptFrame._originalPurchaseButtonParent = blizzardButton:GetParent()
    end

    blizzardButton:SetParent(promptFrame.TabCostFrame)
    blizzardButton:ClearAllPoints()
    blizzardButton:SetPoint("TOPLEFT", promptFrame.TabCostFrame.PurchaseButtonAnchor, "TOPLEFT", 0, 0)
    blizzardButton:SetPoint("BOTTOMRIGHT", promptFrame.TabCostFrame.PurchaseButtonAnchor, "BOTTOMRIGHT", 0, 0)
    blizzardButton:SetAttribute("overrideBankType", bankType)
    blizzardButton:SetFrameStrata(promptFrame:GetFrameStrata())
    blizzardButton:SetFrameLevel(promptFrame.TabCostFrame:GetFrameLevel() + 1)
    -- Host neutralize disables mouse on the BankPanel tree; re-enable after
    -- hitchhiking the secure purchase button into our prompt.
    blizzardButton:EnableMouse(true)
    blizzardButton:Show()
    promptFrame.TabCostFrame.PurchaseButton = blizzardButton

    return blizzardButton
end

function BankGUI:RestoreBlizzardPurchaseButton()
    if not purchasePromptFrame then return end
    local blizzardButton = purchasePromptFrame.TabCostFrame and purchasePromptFrame.TabCostFrame.PurchaseButton
    local originalParent = purchasePromptFrame._originalPurchaseButtonParent
    if not blizzardButton or not originalParent then return end

    blizzardButton:SetParent(originalParent)
    blizzardButton:ClearAllPoints()
    blizzardButton:SetPoint("LEFT", originalParent.MoneyDisplay, "RIGHT", 12, 0)
    purchasePromptFrame.TabCostFrame.PurchaseButton = nil
end

function BankGUI:ShowPurchasePrompt(bankType)
    forcedPurchasePromptBankType = bankType or GetActiveBankType()
    ns:RequestLayoutRefresh("bank", "purchase_prompt")
end

function BankGUI:ClearForcedPurchasePrompt()
    forcedPurchasePromptBankType = nil
end

function BankGUI:ReflowPurchasePrompt(promptFrame)
    if not promptFrame or not promptFrame.Title then return end
    local pad = OneWoW_GUI:GetSpacing("LG")
    local titleH = promptFrame.Title:GetStringHeight()
    local bodyH = promptFrame.PromptText:GetStringHeight()
    if not titleH or titleH < 1 or not bodyH or bodyH < 1 then
        promptFrame:SetHeight(PURCHASE_PROMPT_HEIGHT)
        promptFrame._measuredHeight = PURCHASE_PROMPT_HEIGHT
        return
    end
    local costH = promptFrame.TabCostFrame:GetHeight()
    if not costH or costH < 1 then costH = pad * 2 end
    -- Inner card is inset from the prompt on every side, then the text stack.
    local height = (pad * 2) + pad + titleH + pad + bodyH + pad + costH + pad
    promptFrame:SetHeight(height)
    promptFrame._measuredHeight = height
end

function BankGUI:GetPurchasePromptLayoutHeight()
    local shouldShow = ShouldShowPurchasePrompt()
    if shouldShow then
        if purchasePromptFrame and purchasePromptFrame._measuredHeight then
            return purchasePromptFrame._measuredHeight
        end
        return PURCHASE_PROMPT_HEIGHT
    end
    return 0
end

function BankGUI:RefreshPurchasePrompt(layoutHeight)
    if not contentFrame then return false end

    local promptFrame = self:EnsurePurchasePrompt()
    if not promptFrame then
        return false
    end

    local shouldShow, tabData, bankType = ShouldShowPurchasePrompt()
    if not shouldShow or not tabData then
        forcedPurchasePromptBankType = nil
        self:RestoreBlizzardPurchaseButton()
        promptFrame:Hide()
        return false
    end

    local purchaseButton = self:AttachBlizzardPurchaseButton(bankType)
    promptFrame:SetHeight(max(layoutHeight or 0, PURCHASE_PROMPT_HEIGHT))
    UpdatePurchasePromptFrameLevel(promptFrame)
    promptFrame.Title:SetText(tabData.purchasePromptTitle or "")
    promptFrame.PromptText:SetText(tabData.purchasePromptBody or "")
    self:ReflowPurchasePrompt(promptFrame)
    promptFrame.TabCostFrame.MoneyDisplay:SetText(OneWoW.Format.FormatGold(tabData.tabCost or 0))
    OneWoW_GUI:BindThemeColor(
        promptFrame.TabCostFrame.MoneyDisplay,
        "text",
        tabData.canAfford and "TEXT_PRIMARY" or "TEXT_WARNING"
    )
    if purchaseButton then
        purchaseButton:SetEnabled(tabData.canAfford and true or false)
        purchaseButton:SetAttribute("overrideBankType", bankType)
    end
    ApplyPurchasePromptTheme(promptFrame)
    promptFrame:Show()

    return true
end

function BankGUI:SyncBuiltTabState()
    local bankType = GetActiveBankType()
    local purchasedTabCount = GetPurchasedTabCount(bankType)

    if not BankSet.isBuilt then
        lastBuiltBankType = bankType
        lastPurchasedTabCount = purchasedTabCount
        return
    end

    if lastBuiltBankType ~= bankType or lastPurchasedTabCount ~= purchasedTabCount then
        forcedPurchasePromptBankType = nil
        -- Build() materializes any newly-purchased tabs and keeps the
        -- cached opposite mode resident; on a pure type change it's a
        -- near no-op that just toggles container-frame visibility.
        BankSet:Build()
    end

    lastBuiltBankType = bankType
    lastPurchasedTabCount = purchasedTabCount
end

local function HideButtonList(buttons)
    for _, button in ipairs(buttons) do
        button:Hide()
        button:ClearAllPoints()
    end
end

local function ReleaseAllViews()
    if BankSet.isBuilt then
        HideButtonList(BankSet:GetAllButtons())
    end
    if GuildBankSet.isBuilt then
        HideButtonList(GuildBankSet:GetAllButtons())
    end
    if ns.SavedInventoryBank:IsBuilt() then
        HideButtonList(ns.SavedInventoryBank:GetAllButtons())
    end

    BankCategoryView:ReleaseCompactLabels()
    InventoryDisplay:ReleaseCompactLabels()
    BankCategoryManager:ReleaseAllSections()
    GuildBankCategoryManager:ReleaseAllSections()
end

function BankGUI:CleanupAllViews()
    -- Section frames are not protected. Layout must release them on every
    -- refresh, including in combat, or tab headers stay on screen when the
    -- view switches to category or list.
    ReleaseAllViews()
end

function BankGUI:UpdateWindowWidth()
    if not MainWindow then return end
    local controller = GetLayoutController()
    if controller and controller.UpdateFixedWidth then
        local activeKeys = ns.BankController:ActiveKeys()
        controller:UpdateFixedWidth({
            mainWindow = MainWindow,
            columnsKey = activeKeys.columns,
            defaultColumns = 15,
            hideScrollKey = activeKeys.hideScrollBar,
            outerPadding = OneWoW_GUI:GetSpacing("XS"),
        })
        if Explorer:IsBankActive() and GetDB().global.showExplorerSidebar ~= false then
            MainWindow:SetWidth(MainWindow:GetWidth() + Explorer:GetSidebarWidth() + 8)
        end
    end
end

function BankGUI:RefreshLayout()
    local LD = ns.LayoutDebug
    if not isInitialized or not MainWindow then
        if LD and LD.enabled then LD:Record("refresh_early", { target = "bank", note = "not initialized" }) end
        return
    end
    if not MainWindow:IsShown() then
        if LD and LD.enabled then LD:Record("refresh_early", { target = "bank", note = "frame hidden" }) end
        return
    end
    local db = GetDB()
    local controller = GetLayoutController()
    if not controller or not controller.Refresh then
        if LD and LD.enabled then LD:Record("refresh_early", { target = "bank", note = "no controller" }) end
        return
    end

    local Profile = ns.Profile
    Profile:Start("BankGUI:RefreshLayout")

    WH:RunGuardedLayoutRefresh(BankGUI, "bank", function()
    if not IsExplorerBank() and not IsGuildLive() then
        self:SyncBuiltTabState()
    end

    controller:Refresh({
        layoutDebugTarget = "bank",
        mainWindow = MainWindow,
        isBuilt = function()
            if IsExplorerBank() then
                return ns.SavedInventoryBank:IsBuilt()
            end
            if IsGuildLive() then
                return GuildBankSet.isBuilt
            end
            return BankSet.isBuilt
        end,
        updateWindowWidth = function()
            BankGUI:UpdateWindowWidth()
        end,
        beforeLayout = function()
            Profile:Start("BankGUI:RefreshLayout.beforeLayout")
            Explorer:ApplyBankChrome(MainWindow, contentArea, titleBar, BankBar)
            ApplyBankSourceChrome()
            if IsExplorerBank() then
                controller:BindScrollFrame({
                    scrollFrame = contentScrollFrame,
                    hideScrollBar = ns.BankController:Get("hideScrollBar"),
                    topAnchor = BankInfoBar:GetFrame(),
                    bottomAnchor = nil,
                    contentArea = contentArea,
                })
            elseif IsGuildLive() then
                controller:BindScrollFrame({
                    scrollFrame = contentScrollFrame,
                    hideScrollBar = db.global.bankHideScrollBar,
                    topAnchor = GuildBankInfoBar:GetFrame(),
                    bottomAnchor = GuildBankBar:GetFrame(),
                    contentArea = contentArea,
                })
            else
                controller:BindScrollFrame({
                    scrollFrame = contentScrollFrame,
                    hideScrollBar = ns.BankController:Get("hideScrollBar"),
                    topAnchor = BankInfoBar:GetFrame(),
                    bottomAnchor = BankBar:GetFrame(),
                    contentArea = contentArea,
                })
            end
            Profile:Stop("BankGUI:RefreshLayout.beforeLayout")
        end,
        contentFrame = contentFrame,
        containerFrames = IsExplorerBank() and ns.SavedInventoryBank.containerFrames or (IsGuildLive() and GuildBankSet.bagContainerFrames or BankSet.bagContainerFrames),
        cleanup = function()
            Profile:Start("BankGUI:RefreshLayout.cleanup")
            BankGUI:CleanupAllViews()
            Profile:Stop("BankGUI:RefreshLayout.cleanup")
        end,
        getButtons = function()
            Profile:Start("BankGUI:RefreshLayout.getButtons")
            local buttons
            if IsExplorerBank() then
                buttons = ns.SavedInventoryBank:GetAllButtons()
            elseif IsGuildLive() then
                buttons = GuildBankSet:GetAllButtons()
            else
                buttons = BankSet:GetAllButtons()
            end
            Profile:Stop("BankGUI:RefreshLayout.getButtons")
            return buttons
        end,
        filterButtons = function(allButtons)
            Profile:Start("BankGUI:RefreshLayout.filterButtons")
            if IsExplorerBank() then
                local target = Explorer:GetBankTarget()
                local selected = target and target.tab or nil
                local visibleButtons = WH:FilterByTab(allButtons, selected, WH:GetScratchTable("bankTab"))
                local filteredButtons = WH:FilterBySearch(visibleButtons, BankInfoBar:GetSearchText(), WH:GetScratchTable("bankSearch"))
                Profile:Stop("BankGUI:RefreshLayout.filterButtons")
                return filteredButtons
            end
            if IsGuildLive() then
                local visibleButtons = WH:FilterByTab(allButtons, db.global.guildBankSelectedTab, WH:GetScratchTable("guildBankTab"))
                local result = WH:FilterBySearch(visibleButtons, GuildBankInfoBar:GetSearchText(), WH:GetScratchTable("guildBankSearch"))
                Profile:Stop("BankGUI:RefreshLayout.filterButtons")
                return result
            end
            if ShouldShowPurchasePrompt() then
                Profile:Stop("BankGUI:RefreshLayout.filterButtons")
                return {}
            end
            local visibleButtons = WH:FilterByTab(allButtons, ns.BankController:Get("selectedTab"), WH:GetScratchTable("bankTab"))
            local filteredButtons = WH:FilterBySearch(visibleButtons, BankInfoBar:GetSearchText(), WH:GetScratchTable("bankSearch"))
            local result = WH:FilterByExpansion(filteredButtons, ns.activeBankExpansionFilter, WH:GetScratchTable("bankExpansion"))
            Profile:Stop("BankGUI:RefreshLayout.filterButtons")
            return result
        end,
        layoutButtons = function(filteredButtons)
            Profile:Start("BankGUI:RefreshLayout.layoutButtons")
            if IsExplorerBank() then
                local columnsKey = ns.BankController:ActiveKeys().columns
                local cols, _, _, contentWidth = WH:GetLayoutMetrics(columnsKey)
                local viewMode = ns.BankController:Get("viewMode")
                local target = Explorer:GetBankTarget()
                local containerType = "character_bank"
                if target and target.container == "bags" then
                    containerType = "backpack"
                elseif target and target.container == "warband" then
                    containerType = "warband_bank"
                elseif target and target.container == "guild" then
                    containerType = "guild_bank"
                end
                local viewContext = controller:CreateViewContext({
                    sectionManager = BankCategoryManager,
                    containerType = containerType,
                    showEmptySlots = ns:GetDB().global.showExplorerEmptySlots ~= false,
                    sortMode = db.global.itemSort,
                    getCollapsed = function(kind, key)
                        if kind == "category" then
                            return db.global.collapsedBankCategorySections[key] or db.global.collapsedBankSections[key]
                        end
                        if kind == "tab" or kind == "bag" then
                            local tabsKey = ns.BankController:ActiveKeys().collapsedTabs
                            local tabs = db.global[tabsKey]
                            return (tabs and tabs[key]) or db.global.collapsedBankSections[key]
                        end
                    end,
                    setCollapsed = function(kind, key, collapsed)
                        if kind == "category" then
                            db.global.collapsedBankCategorySections[key] = collapsed or nil
                        elseif kind == "tab" or kind == "bag" then
                            local tabsKey = ns.BankController:ActiveKeys().collapsedTabs
                            db.global[tabsKey] = db.global[tabsKey] or {}
                            db.global[tabsKey][key] = collapsed or nil
                        end
                    end,
                    requestRelayout = function()
                        ns:RequestLayoutRefresh("bank", "relayout")
                    end,
                })
                viewContext.savedInventory = ns.SavedInventoryBank
                viewContext.selectedGroup = target and target.tab or nil
                viewContext.columns = cols
                local savedMode = viewMode == "tab" and "tab" or viewMode
                local layoutHeight = InventoryDisplay:LayoutSaved(contentFrame, contentWidth, filteredButtons, savedMode, viewContext)
                Profile:Stop("BankGUI:RefreshLayout.layoutButtons")
                return layoutHeight
            end
            if IsGuildLive() then
                local _, _, _, contentWidth = WH:GetLayoutMetrics("bankColumns")
                local tabViewContext = controller:CreateViewContext({
                    sectionManager = GuildBankCategoryManager,
                    containerType = "guild_bank",
                    showEmptySlots = ns.GuildBankController:GetShowEmptySlots(),
                    sortMode = db.global.itemSort,
                    getCollapsed = function(kind, key)
                        if kind == "tab" then
                            return db.global.collapsedGuildBankTabSections[key] or db.global.collapsedGuildBankSections[key]
                        end
                        if kind == "category" then
                            return db.global.collapsedBankCategorySections[key]
                        end
                    end,
                    setCollapsed = function(kind, key, collapsed)
                        if kind == "tab" then
                            db.global.collapsedGuildBankTabSections[key] = collapsed or nil
                        elseif kind == "category" then
                            db.global.collapsedBankCategorySections[key] = collapsed or nil
                        end
                    end,
                    requestRelayout = function()
                        ns:RequestLayoutRefresh("bank", "relayout")
                    end,
                })
                local layoutHeight
                if db.global.guildBankViewMode == "tab" then
                    layoutHeight = GuildBankTabView:Layout(contentFrame, contentWidth, filteredButtons, tabViewContext)
                elseif db.global.guildBankViewMode == "category" then
                    layoutHeight = CategoryView:Layout(contentFrame, contentWidth, filteredButtons, "guild_bank", tabViewContext)
                else
                    layoutHeight = ListView:Layout(contentFrame, filteredButtons, contentWidth, tabViewContext)
                end
                Profile:Stop("BankGUI:RefreshLayout.layoutButtons")
                return layoutHeight
            end
            if ShouldShowPurchasePrompt() then
                Profile:Stop("BankGUI:RefreshLayout.layoutButtons")
                local _, tabData = ShouldShowPurchasePrompt()
                local prompt = BankGUI:EnsurePurchasePrompt()
                if prompt and tabData then
                    prompt.Title:SetText(tabData.purchasePromptTitle or "")
                    prompt.PromptText:SetText(tabData.purchasePromptBody or "")
                    BankGUI:ReflowPurchasePrompt(prompt)
                end
                return BankGUI:GetPurchasePromptLayoutHeight()
            end
            local columnsKey = ns.BankController:ActiveKeys().columns
            local _, _, _, contentWidth = WH:GetLayoutMetrics(columnsKey)
            local viewMode = ns.BankController:Get("viewMode")
            local layoutHeight
            local bankShowEmpty = ns.BankController:GetShowEmptySlots()
            local categoryViewContext = controller:CreateViewContext({
                sectionManager = BankCategoryManager,
                containerType = db.global.bankShowWarband and "warband_bank" or "character_bank",
                showEmptySlots = bankShowEmpty,
                sortMode = db.global.itemSort,
                getCollapsed = function(kind, key)
                    if kind == "category" then
                        return db.global.collapsedBankCategorySections[key] or db.global.collapsedBankSections[key]
                    end
                    if kind == "section" then
                        local section = db.global.categorySections and db.global.categorySections[key]
                        return section and section.collapsed or false
                    end
                end,
                setCollapsed = function(kind, key, collapsed)
                    if kind == "category" then
                        db.global.collapsedBankCategorySections[key] = collapsed or nil
                    elseif kind == "section" then
                        local section = db.global.categorySections and db.global.categorySections[key]
                        if section then
                            section.collapsed = collapsed
                        end
                    end
                end,
                requestRelayout = function()
                    ns:RequestLayoutRefresh("bank", "relayout")
                end,
            })
            local tabViewContext = controller:CreateViewContext({
                sectionManager = BankCategoryManager,
                showEmptySlots = bankShowEmpty,
                sortMode = db.global.itemSort,
                getCollapsed = function(kind, key)
                    if kind == "tab" then
                        local tabsKey = ns.BankController:ActiveKeys().collapsedTabs
                        local tabs = db.global[tabsKey]
                        return (tabs and tabs[key]) or db.global.collapsedBankSections[key]
                    end
                end,
                setCollapsed = function(kind, key, collapsed)
                    if kind == "tab" then
                        local tabsKey = ns.BankController:ActiveKeys().collapsedTabs
                        db.global[tabsKey] = db.global[tabsKey] or {}
                        db.global[tabsKey][key] = collapsed or nil
                    end
                end,
                requestRelayout = function()
                    ns:RequestLayoutRefresh("bank", "relayout")
                end,
            })

            if viewMode == "category" then
                layoutHeight = BankCategoryView:Layout(contentFrame, contentWidth, filteredButtons, categoryViewContext)
            elseif viewMode == "tab" then
                layoutHeight = BankTabView:Layout(contentFrame, contentWidth, filteredButtons, tabViewContext)
            else
                layoutHeight = ListView:Layout(contentFrame, filteredButtons, contentWidth, categoryViewContext)
            end

            local result = max(layoutHeight, BankGUI:GetPurchasePromptLayoutHeight())
            Profile:Stop("BankGUI:RefreshLayout.layoutButtons")
            return result
        end,
        afterLayout = function(buttons, layoutHeight)
            if IsExplorerBank() then
                return
            end
            if IsGuildLive() then
                BankGUI._overlayFilterToken = buttons and buttons._owb_filterToken
                GuildBankBar:UpdateFreeSlots(GuildBankSet:GetFreeSlotCount(), GuildBankSet:GetSlotCount())
                return
            end
            BankBar:UpdateFreeSlots(BankSet:GetFreeSlotCount(), BankSet:GetSlotCount())
            BankGUI:RefreshPurchasePrompt(layoutHeight)
        end,
    })
    end)

    Profile:Stop("BankGUI:RefreshLayout")
end

function BankGUI:OnSearchChanged(text)
    -- Dedupe: the search box fires onTextChanged once during open with empty
    -- text, and can re-fire with unchanged text. Those produce a byte-identical
    -- filter result to the layout that already ran (build_done / warm open), so
    -- skip the redundant full relayout. Search text only ever changes through
    -- this handler, so tracking it here stays in sync with GetSearchText().
    text = text or ""
    if text == (self._lastSearchText or "") then return end
    self._lastSearchText = text
    if IsGuildLive() then
        ns:MarkGuildOverlaysDirty("search")
    end
    ns:RequestLayoutRefresh("bank", "search")
end

function BankGUI:OnBankTypeChanged()
    local db = GetDB()
    ns.BankController:Set("selectedTab", nil)

    local showWarband = db.global.bankShowWarband

    local newBankType = showWarband and Enum.BankType.Account or Enum.BankType.Character
    ns:PrepareBlizzardBankPanel(newBankType)

    -- Mode toggle: Build() now keeps both modes' buttons resident across
    -- toggles (see BankSet.builtTabs). On the first toggle to a given mode
    -- it materializes that mode's tabs; on subsequent toggles it's a near
    -- no-op that just flips container-frame visibility.
    BankSet:Build()
    TrackBuiltBankState()

    BankBar:BuildTabButtons()
    BankBar:UpdateModeButtons()
end

function BankGUI:Show()
    if not isInitialized then
        local ok, initErr = pcall(function() BankGUI:InitMainWindow() end)
        if not ok then
            print(L["BANKWINDOW_INIT_FAILED"], initErr)
            return
        end
    end

    if not MainWindow then return end

    WH:ApplySavedScaleToWindow(self, ns.BankController:Get("scale"))

    if IsExplorerBank() then
        MainWindow:Show()
        ns.SavedInventoryBank:Build(Explorer:BuildBankSnapshot())
        ns:ClearPendingLayoutRefresh("BankGUI")
        ns:RequestLayoutRefreshNow("bank")
        return
    end

    if IsGuildLive() then
        local warm = GuildBankSet.isBuilt
        if warm then
            ns:SetOnShowLayoutSuppressed("bank", true)
        end
        MainWindow:Show()
        ApplyBankSourceChrome()
        if not warm then
            GuildBankSet:Build()
        else
            ns:ClearPendingLayoutRefresh("BankGUI")
            ns:RequestLayoutRefreshNow("bank")
            ns:SetOnShowLayoutSuppressed("bank", false)
        end
        ApplyBankSourceChrome()
        GuildBankBar:BuildTabButtons()
        GuildBankInfoBar:UpdateViewButtons()
        return
    end

    -- Warm path lays out synchronously below, so suppress the OnShow hook's
    -- redundant coalesced refresh that would otherwise fire during Show().
    local warm = BankSet.isBuilt
    if warm then
        ns:SetOnShowLayoutSuppressed("bank", true)
    end

    MainWindow:Show()

    -- BankSet:Build() emits its own RequestLayoutRefresh("bank") on completion.
    -- For the warm path (already built), lay out synchronously so the open is
    -- independent of the coalescer (which can be wedged after a zone load).
    if not warm then
        BankSet:Build()
    else
        ns:ClearPendingLayoutRefresh("BankGUI")
        ns:RequestLayoutRefreshNow("bank")
        ns:SetOnShowLayoutSuppressed("bank", false)
    end
    TrackBuiltBankState()

    ns.BankBar:UpdateModeButtons()
    ns.BankBar:BuildTabButtons()
    ns.BankBar:UpdateGold()

    -- Safety-net refresh: catches late GET_ITEM_INFO_RECEIVED arrivals that
    -- slipped in around Build, and recovers a blank window if the coalescer
    -- latch was wedged. Runs synchronously so it works even when wedged.
    ns:ScheduleOpenSafetyNet("bank", function()
        return MainWindow and MainWindow:IsShown()
    end)
end

function BankGUI:Hide()
    if MainWindow then
        MainWindow:Hide()
    end
    self:RestoreBlizzardPurchaseButton()
    forcedPurchasePromptBankType = nil
    if purchasePromptFrame then
        purchasePromptFrame:Hide()
    end
end

function BankGUI:Toggle()
    if MainWindow and MainWindow:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function BankGUI:IsShown()
    return MainWindow and MainWindow:IsShown()
end

function BankGUI:FullReset()
    BankGUI._layoutInProgress = false
    OneWoW.Restriction.CancelWhenUnrestricted("OneWoW_Bags.cleanup.bank")
    BankSet:ReleaseAll()
    BankInfoBar:Reset()
    BankBar:Reset()
    GuildBankInfoBar:Reset()
    GuildBankBar:Reset()
    GuildBankLog:Hide()

    if MainWindow then
        MainWindow:Hide()
        MainWindow = nil
    end

    titleBar = nil
    contentArea = nil
    contentScrollFrame = nil
    contentFrame = nil
    purchasePromptFrame = nil
    lastBuiltBankType = nil
    lastPurchasedTabCount = nil
    forcedPurchasePromptBankType = nil
    isInitialized = false
end

function BankGUI:ApplyTheme()
    if not MainWindow then return end

    WH:ApplyBaseTheme(MainWindow, titleBar, BankInfoBar, BankBar)
    WH:ApplyBaseTheme(MainWindow, titleBar, GuildBankInfoBar, GuildBankBar)
    ApplyPurchasePromptTheme(purchasePromptFrame)
    BankInfoBar:UpdateViewButtons()
    GuildBankInfoBar:UpdateViewButtons()
    ns:RequestLayoutRefresh("bank", "theme")
end

function BankGUI:GetMainWindow()
    return MainWindow
end
