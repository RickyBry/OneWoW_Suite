local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local BankTypes = OneWoW.Inventory.BankTypes
local BankSet = ns.BankSet
local WH = ns.WindowHelpers
local BH = ns.BarHelpers

local pairs, ipairs, tinsert = pairs, ipairs, tinsert
local strtrim = strtrim

local C_Bank = C_Bank

ns.BankBar = {}
local BankBar = ns.BankBar

---@class BankBarFrame : Frame
---@field withdrawBtn table
---@field depositGoldBtn table
---@field depositReagentsBtn table
---@field warbandBtn table
---@field personalBtn table
---@field goldText FontString
---@field freeSlots FontString
local bagsBarFrame = nil ---@type BankBarFrame?
local tabButtons = {}

local ROW1_Y = 12
local ROW2_Y = -14
local BAR_HEIGHT = 58

local function GetDB()
    return ns:GetDB()
end

local function GetController()
    return ns.BankController
end

function BankBar:Create(parent)
    if bagsBarFrame then
        bagsBarFrame:SetParent(parent)
        bagsBarFrame:ClearAllPoints()
        bagsBarFrame:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
        bagsBarFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
        return bagsBarFrame
    end

    bagsBarFrame = BH:CreateBarFrame(parent, "OneWoW_BankBagsBar", BAR_HEIGHT)

    local leftInsetCreate, rightInsetCreate = WH:GetItemGridChromeInsets(GetDB().global.bankHideScrollBar)

    local allItemsBtn = BH:CreateAllItemsButton(bagsBarFrame, function()
        local controller = GetController()
        if controller and controller.ShowAllTabs then
            controller:ShowAllTabs()
        end
    end)
    bagsBarFrame.allItemsBtn = allItemsBtn

    BankBar:BuildTabButtons()

    local withdrawBtn = OneWoW_GUI:CreateFitTextButton(bagsBarFrame, { text = BANK_WITHDRAW_MONEY_BUTTON_LABEL, height = 22 })
    withdrawBtn:SetPoint("RIGHT", bagsBarFrame, "RIGHT", -rightInsetCreate, ROW1_Y)
    withdrawBtn:SetScript("OnClick", function(myself)
        local controller = GetController()
        if controller and controller.ShowWithdrawMoney then
            controller:ShowWithdrawMoney(myself)
        end
    end)
    bagsBarFrame.withdrawBtn = withdrawBtn

    local depositGoldBtn = OneWoW_GUI:CreateFitTextButton(bagsBarFrame, { text = BANK_DEPOSIT_MONEY_BUTTON_LABEL, height = 22 })
    depositGoldBtn:SetPoint("RIGHT", withdrawBtn, "LEFT", -4, 0)
    depositGoldBtn:SetScript("OnClick", function(myself)
        local controller = GetController()
        if controller and controller.ShowDepositMoney then
            controller:ShowDepositMoney(myself)
        end
    end)
    bagsBarFrame.depositGoldBtn = depositGoldBtn

    BH:CreateGoldDisplay(bagsBarFrame, depositGoldBtn)

    local depositReagentsBtn = OneWoW_GUI:CreateFitTextButton(bagsBarFrame, { text = CHARACTER_BANK_DEPOSIT_BUTTON_LABEL, height = 22 })
    depositReagentsBtn:SetPoint("LEFT", bagsBarFrame, "LEFT", leftInsetCreate, ROW2_Y)
    depositReagentsBtn:SetScript("OnClick", function()
        local controller = GetController()
        if controller and controller.DepositReagents then
            controller:DepositReagents()
        end
    end)
    bagsBarFrame.depositReagentsBtn = depositReagentsBtn

    local warbandBtn = OneWoW_GUI:CreateFitTextButton(bagsBarFrame, { text = ACCOUNT_BANK_PANEL_TITLE, height = 22 })
    warbandBtn:SetPoint("RIGHT", bagsBarFrame, "RIGHT", -rightInsetCreate, ROW2_Y)
    warbandBtn._defaultEnter = warbandBtn:GetScript("OnEnter")
    warbandBtn._defaultLeave = warbandBtn:GetScript("OnLeave")
    warbandBtn:SetScript("OnEnter", function(myself)
        if not myself._isActive and myself._defaultEnter then myself._defaultEnter(myself) end
    end)
    warbandBtn:SetScript("OnLeave", function(myself)
        if not myself._isActive and myself._defaultLeave then myself._defaultLeave(myself) end
    end)
    warbandBtn:SetScript("OnClick", function()
        local controller = GetController()
        if controller and controller.SetBankMode then
            controller:SetBankMode(true)
        end
    end)
    bagsBarFrame.warbandBtn = warbandBtn

    local personalBtn = OneWoW_GUI:CreateFitTextButton(bagsBarFrame, { text = CHARACTER_BANK_PANEL_TITLE, height = 22 })
    personalBtn:SetPoint("RIGHT", warbandBtn, "LEFT", -4, 0)
    personalBtn._defaultEnter = personalBtn:GetScript("OnEnter")
    personalBtn._defaultLeave = personalBtn:GetScript("OnLeave")
    personalBtn:SetScript("OnEnter", function(myself)
        if not myself._isActive and myself._defaultEnter then myself._defaultEnter(myself) end
    end)
    personalBtn:SetScript("OnLeave", function(myself)
        if not myself._isActive and myself._defaultLeave then myself._defaultLeave(myself) end
    end)
    personalBtn:SetScript("OnClick", function()
        local controller = GetController()
        if controller and controller.SetBankMode then
            controller:SetBankMode(false)
        end
    end)
    bagsBarFrame.personalBtn = personalBtn

    BankBar:UpdateBankTypeButtons()
    BankBar:UpdateGold()
    BankBar:Reflow()

    return bagsBarFrame
end

function BankBar:Reflow()
    if not bagsBarFrame then return end
    local rowH = 26
    local buttons = {
        bagsBarFrame.withdrawBtn,
        bagsBarFrame.depositGoldBtn,
        bagsBarFrame.depositReagentsBtn,
        bagsBarFrame.warbandBtn,
        bagsBarFrame.personalBtn,
    }
    for _, btn in ipairs(buttons) do
        if btn and btn:IsShown() then
            local h = btn:GetHeight()
            if h and h > rowH then rowH = h end
        end
    end
    local gap = OneWoW_GUI:GetSpacing("XS")
    local pad = OneWoW_GUI:GetSpacing("SM")
    bagsBarFrame:SetHeight(pad + rowH + gap + rowH + pad)
    ROW1_Y = (gap + rowH) / 2
    ROW2_Y = -ROW1_Y
    BankBar:RefreshChromeAnchors()
end

function BankBar:RefreshChromeAnchors()
    if not bagsBarFrame then return end
    local db = GetDB()
    local leftInset, rightInset = WH:GetItemGridChromeInsets(ns.BankController:Get("hideScrollBar"))
    if bagsBarFrame.withdrawBtn then
        bagsBarFrame.withdrawBtn:ClearAllPoints()
        bagsBarFrame.withdrawBtn:SetPoint("RIGHT", bagsBarFrame, "RIGHT", -rightInset, ROW1_Y)
    end
    if bagsBarFrame.warbandBtn then
        bagsBarFrame.warbandBtn:ClearAllPoints()
        bagsBarFrame.warbandBtn:SetPoint("RIGHT", bagsBarFrame, "RIGHT", -rightInset, ROW2_Y)
    end
    if bagsBarFrame.personalBtn and bagsBarFrame.warbandBtn then
        bagsBarFrame.personalBtn:ClearAllPoints()
        bagsBarFrame.personalBtn:SetPoint("RIGHT", bagsBarFrame.warbandBtn, "LEFT", -4, 0)
    end
    if bagsBarFrame.depositReagentsBtn then
        bagsBarFrame.depositReagentsBtn:ClearAllPoints()
        bagsBarFrame.depositReagentsBtn:SetPoint("LEFT", bagsBarFrame, "LEFT", leftInset, ROW2_Y)
    end
    local showWarband = db.global.bankShowWarband
    local bagList = showWarband and BankTypes:GetWarbandTabIDs() or BankTypes:GetBankTabIDs()
    local xOffset = leftInset
    if bagsBarFrame.allItemsBtn then
        bagsBarFrame.allItemsBtn:ClearAllPoints()
        bagsBarFrame.allItemsBtn:SetPoint("LEFT", bagsBarFrame, "LEFT", xOffset, ROW1_Y)
        BH:ApplyAllItemsIcon(bagsBarFrame.allItemsBtn)
        xOffset = xOffset + BH:AllItemsStride()
    end
    for _, bagID in ipairs(bagList) do
        local btn = tabButtons[bagID]
        if btn then
            btn:ClearAllPoints()
            btn:SetPoint("LEFT", bagsBarFrame, "LEFT", xOffset, ROW1_Y)
        end
        xOffset = xOffset + 30
    end
end

function BankBar:BuildTabButtons()
    if not bagsBarFrame then return end
    local db = GetDB()
    local showWarband = db.global.bankShowWarband

    BH:RecycleTabButtons(tabButtons)
    tabButtons = {}

    local bagList = showWarband and BankTypes:GetWarbandTabIDs() or BankTypes:GetBankTabIDs()
    local xOffset = select(1, WH:GetItemGridChromeInsets(ns.BankController:Get("hideScrollBar")))
    xOffset = xOffset + BH:AllItemsStride()

    local numPurchased = 0
    if ns.bankOpen then
        local bankType = showWarband and Enum.BankType.Account or Enum.BankType.Character
        numPurchased = C_Bank.FetchNumPurchasedBankTabs(bankType) or 0
    end

    for i, bagID in ipairs(bagList) do
        local isPurchased = (i <= numPurchased)
        local btn = BankBar:CreateTabButton(bagsBarFrame, bagID, i, isPurchased)
        btn:SetPoint("LEFT", bagsBarFrame, "LEFT", xOffset, ROW1_Y)
        tabButtons[bagID] = btn
        xOffset = xOffset + 30
    end
    BankBar:UpdateTabHighlights()
end

function BankBar:CreateTabButton(parent, bagID, tabIndex, isPurchased)
    local db = GetDB()
    local btn = CreateFrame("Button", "OneWoW_BankTab" .. bagID, parent)
    btn:SetSize(26, 26)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    btn.icon = icon
    btn.Icon = icon
    btn.bagID = bagID
    btn.tabIndex = tabIndex
    btn.isPurchased = isPurchased

    if isPurchased then
        local tabData = BankBar:GetTabData(bagID, tabIndex)
        if tabData and tabData.icon and tabData.icon > 0 then
            icon:SetTexture(tabData.icon)
        else
            icon:SetAtlas("Banker")
        end
    else
        icon:SetTexture("Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag")
        icon:SetDesaturated(true)
    end

    btn._skinnedIcon = icon
    OneWoW_GUI:SkinIconFrame(btn, { preset = "clean" })
    if ns.Masque then
        local showWarband = db.global.bankShowWarband
        ns.Masque:SkinBagBarButton(btn, showWarband and "warband" or "bank")
    end

    btn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_TOP")
        if myself.isPurchased then
            local tabData = BankBar:GetTabData(myself.bagID, myself.tabIndex)
            local tabName = (tabData and tabData.name and tabData.name ~= "") and tabData.name or GUILDBANK_TAB_NUMBER:format(myself.tabIndex)
            GameTooltip:SetText(tabName, 1, 1, 1)
            if BankSet.slots[myself.bagID] then
                local usedSlots, totalSlots = 0, 0
                for _, button in pairs(BankSet.slots[myself.bagID]) do
                    totalSlots = totalSlots + 1
                    if button.owb_hasItem then usedSlots = usedSlots + 1 end
                end
                if totalSlots > 0 then
                    GameTooltip:AddLine(string.format("%d/%d", usedSlots, totalSlots), 0.7, 0.7, 0.7)
                end
            end
        else
            local showWarband = db.global.bankShowWarband
            local bType = showWarband and Enum.BankType.Account or Enum.BankType.Character
            if ns.bankOpen and C_Bank.CanPurchaseBankTab(bType) and not C_Bank.HasMaxBankTabs(bType) then
                local tabData = C_Bank.FetchNextPurchasableBankTabData(bType)
                if tabData and tabData.tabCost then
                    GameTooltip:SetText(BANKSLOTPURCHASE, 1, 0.82, 0)
                    GameTooltip:AddLine(OneWoW.Format.FormatGold(tabData.tabCost), 1, 1, 1)
                else
                    GameTooltip:SetText(BANK_TAB_NOT_UNLOCKED, 0.5, 0.5, 0.5)
                end
            else
                GameTooltip:SetText(BANK_TAB_NOT_UNLOCKED, 0.5, 0.5, 0.5)
            end
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    if not isPurchased then
        local showWarband = db.global.bankShowWarband
        local bType = showWarband and Enum.BankType.Account or Enum.BankType.Character
        btn:RegisterForClicks("LeftButtonUp")
        btn:SetAttribute("overrideBankType", nil)
        btn.GetBankTypeForTabPurchase = nil
        btn:SetScript("OnClick", function()
            if not ns.bankOpen then return end
            if ns.BankGUI and ns.BankGUI.ShowPurchasePrompt then
                ns.BankGUI:ShowPurchasePrompt(bType)
            end
        end)
        return btn
    end

    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:SetAttribute("overrideBankType", nil)
    btn.GetBankTypeForTabPurchase = nil
    btn:SetScript("OnClick", function(myself, mouseButton)
        if ns.BankGUI and ns.BankGUI.ClearForcedPurchasePrompt then
            ns.BankGUI:ClearForcedPurchasePrompt()
        end

        if mouseButton == "RightButton" and ns.bankOpen then
            local showWarband = db.global.bankShowWarband
            local bType = showWarband and Enum.BankType.Account or Enum.BankType.Character
            local tabData = BankBar:GetTabData(myself.bagID, myself.tabIndex)
            BankBar:OpenTabSettings(tabData, bType, myself.bagID)
            return
        end

        local controller = GetController()
        if controller and controller.ToggleSelectedTab then
            controller:ToggleSelectedTab(myself.bagID)
        end
    end)

    return btn
end

local tabSettingsDialog

local DEPOSIT_FLAGS = {
    { key = "equipment", flag = Enum.BagSlotFlags.ClassEquipment, label = BANK_TAB_ASSIGN_EQUIPMENT_CHECKBOX },
    { key = "consumables", flag = Enum.BagSlotFlags.ClassConsumables, label = BANK_TAB_ASSIGN_CONSUMABLES_CHECKBOX },
    { key = "profession", flag = Enum.BagSlotFlags.ClassProfessionGoods, label = BANK_TAB_ASSIGN_PROFESSION_GOODS_CHECKBOX },
    { key = "reagents", flag = Enum.BagSlotFlags.ClassReagents, label = BANK_TAB_ASSIGN_REAGENTS_CHECKBOX },
    { key = "junk", flag = Enum.BagSlotFlags.ClassJunk, label = BANK_TAB_ASSIGN_JUNK_CHECKBOX },
}

local EXPANSION_FILTERS = {
    { value = 0, text = BANK_TAB_EXPANSION_FILTER_ALL },
    { value = Enum.BagSlotFlags.ExpansionCurrent, text = BANK_TAB_EXPANSION_FILTER_CURRENT },
    { value = Enum.BagSlotFlags.ExpansionLegacy, text = BANK_TAB_EXPANSION_FILTER_LEGACY },
}

local function ExpansionFilterValue(flags)
    if FlagsUtil.IsSet(flags, Enum.BagSlotFlags.ExpansionCurrent) then
        return Enum.BagSlotFlags.ExpansionCurrent
    end
    if FlagsUtil.IsSet(flags, Enum.BagSlotFlags.ExpansionLegacy) then
        return Enum.BagSlotFlags.ExpansionLegacy
    end
    return 0
end

local function ExpansionFilterText(value)
    for _, entry in ipairs(EXPANSION_FILTERS) do
        if entry.value == value then
            return entry.text
        end
    end
    return BANK_TAB_EXPANSION_FILTER_ALL
end

local function EnsureTabSettingsDialog()
    if tabSettingsDialog then return tabSettingsDialog end
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_BankTabSettings",
        title = SETTINGS,
        width = 420,
        height = 340,
        movable = true,
        escClose = true,
        buttons = {
            {
                text = OKAY,
                onClick = function(frame)
                    local tabID = frame._tabID
                    local bankType = frame._bankType
                    if not tabID or not bankType then
                        frame:Hide()
                        return
                    end
                    local tabName = strtrim(tabSettingsDialog.nameBox:GetSearchText() or "")
                    local tabIcon = frame._tabIcon or QUESTION_MARK_ICON
                    local depositFlags = 0
                    for _, spec in ipairs(DEPOSIT_FLAGS) do
                        local cb = tabSettingsDialog.flagChecks[spec.key]
                        depositFlags = FlagsUtil.Combine(depositFlags, spec.flag, cb:GetChecked() and true or false)
                    end
                    depositFlags = FlagsUtil.Combine(
                        depositFlags,
                        Enum.BagSlotFlags.DisableAutoSort,
                        tabSettingsDialog.cleanupCheck:GetChecked() and true or false
                    )
                    local expansion = frame._expansion or 0
                    if expansion ~= 0 then
                        depositFlags = FlagsUtil.Combine(depositFlags, expansion, true)
                    end
                    C_Bank.UpdateBankTabSettings(bankType, tabID, tabName, tabIcon, depositFlags)
                    frame:Hide()
                end,
            },
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
        },
    }, function(built)
        local content = built.contentFrame
        built.nameHint = OneWoW_GUI:CreateFS(content, 12)
        built.nameHint:SetPoint("TOPLEFT", content, "TOPLEFT", 15, -12)
        built.nameHint:SetPoint("TOPRIGHT", content, "TOPRIGHT", -15, -12)
        built.nameHint:SetJustifyH("LEFT")
        OneWoW_GUI:BindThemeColor(built.nameHint, "text", "TEXT_SECONDARY")

        built.nameBox = OneWoW_GUI:CreateEditBox(content, { height = 24 })
        built.nameBox:SetPoint("TOPLEFT", built.nameHint, "BOTTOMLEFT", 0, -6)
        built.nameBox:SetPoint("RIGHT", content, "RIGHT", -60, 0)

        built.iconBtn = OneWoW_GUI:CreateSkinnedIcon(content, {
            size = 36,
            iconTexture = QUESTION_MARK_ICON,
            onClick = function()
                OneWoW_GUI:ShowIconPickerDialog({
                    fileIDOnly = true,
                    currentFileID = built.frame._tabIcon,
                    onAccept = function(fileID)
                        if not fileID then return end
                        built.frame._tabIcon = fileID
                        built.iconBtn._skinnedIcon:SetTexture(fileID)
                    end,
                })
            end,
        })
        built.iconBtn:SetPoint("LEFT", built.nameBox, "RIGHT", 8, 0)

        built.expansionLabel = OneWoW_GUI:CreateFS(content, 12)
        built.expansionLabel:SetPoint("TOPLEFT", built.nameBox, "BOTTOMLEFT", 0, -14)
        built.expansionLabel:SetText(BANK_TAB_ASSIGN_EXPANSION_HEADER)
        OneWoW_GUI:BindThemeColor(built.expansionLabel, "text", "TEXT_SECONDARY")

        local expansionDrop, expansionText = OneWoW_GUI:CreateDropdown(content, {
            width = 160,
            text = BANK_TAB_EXPANSION_FILTER_ALL,
        })
        expansionDrop:SetPoint("TOPLEFT", built.expansionLabel, "BOTTOMLEFT", 0, -4)
        built.expansionDrop = expansionDrop
        built.expansionText = expansionText
        OneWoW_GUI:AttachFilterMenu(expansionDrop, {
            searchable = false,
            buildItems = function()
                local items = {}
                for _, entry in ipairs(EXPANSION_FILTERS) do
                    tinsert(items, { value = entry.value, text = entry.text })
                end
                return items
            end,
            onSelect = function(value, displayText)
                built.frame._expansion = value
                expansionText:SetText(displayText)
            end,
            getActiveValue = function()
                return built.frame._expansion or 0
            end,
        })

        built.assignLabel = OneWoW_GUI:CreateFS(content, 12)
        built.assignLabel:SetPoint("TOPLEFT", expansionDrop, "BOTTOMLEFT", 0, -12)
        built.assignLabel:SetText(BANK_TAB_DEPOSIT_SETTINGS_HEADER)
        OneWoW_GUI:BindThemeColor(built.assignLabel, "text", "TEXT_SECONDARY")

        built.flagChecks = {}
        local prev
        for i, spec in ipairs(DEPOSIT_FLAGS) do
            local cb = OneWoW_GUI:CreateCheckbox(content, { label = spec.label })
            if i == 1 then
                cb:SetPoint("TOPLEFT", built.assignLabel, "BOTTOMLEFT", 0, -6)
            elseif i == 4 then
                cb:SetPoint("TOPLEFT", built.flagChecks.equipment, "TOPRIGHT", 24, 0)
            else
                cb:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -4)
            end
            built.flagChecks[spec.key] = cb
            prev = cb
        end

        built.cleanupLabel = OneWoW_GUI:CreateFS(content, 12)
        built.cleanupLabel:SetPoint("TOPLEFT", built.flagChecks.profession, "BOTTOMLEFT", 0, -12)
        built.cleanupLabel:SetText(BANK_TAB_CLEANUP_SETTINGS_HEADER)
        OneWoW_GUI:BindThemeColor(built.cleanupLabel, "text", "TEXT_SECONDARY")

        built.cleanupCheck = OneWoW_GUI:CreateCheckbox(content, {
            label = BANK_TAB_IGNORE_IN_CLEANUP_CHECKBOX,
        })
        built.cleanupCheck:SetPoint("TOPLEFT", built.cleanupLabel, "BOTTOMLEFT", 0, -6)
    end)
    tabSettingsDialog = result
    return result
end

function BankBar:OpenTabSettings(tabData, bankType, tabID)
    if not tabID then return end
    local dialog = EnsureTabSettingsDialog()
    if dialog.frame:IsShown() and dialog.frame._tabID == tabID then
        dialog.frame:Hide()
        return
    end
    dialog.frame._tabID = tabID
    dialog.frame._bankType = bankType
    dialog.frame._tabIcon = (tabData and tabData.icon) or QUESTION_MARK_ICON
    dialog.frame._expansion = ExpansionFilterValue(tabData and tabData.depositFlags or 0)
    dialog.nameHint:SetText(
        bankType == Enum.BankType.Account and ACCOUNT_BANK_TAB_NAME_PROMPT or CHARACTER_BANK_TAB_NAME_PROMPT
    )
    dialog.nameBox:SetText((tabData and tabData.name) or "")
    dialog.iconBtn._skinnedIcon:SetTexture(dialog.frame._tabIcon)
    dialog.expansionText:SetText(ExpansionFilterText(dialog.frame._expansion))
    local flags = tabData and tabData.depositFlags or 0
    for _, spec in ipairs(DEPOSIT_FLAGS) do
        dialog.flagChecks[spec.key]:SetChecked(FlagsUtil.IsSet(flags, spec.flag))
    end
    dialog.cleanupCheck:SetChecked(FlagsUtil.IsSet(flags, Enum.BagSlotFlags.DisableAutoSort))
    dialog.frame:Show()
    dialog.nameBox:SetFocus()
    dialog.nameBox:HighlightText()
end

function BankBar:GetTabData(_, tabIndex)
    local db = GetDB()
    local showWarband = db.global.bankShowWarband
    local bankType = showWarband and Enum.BankType.Account or Enum.BankType.Character
    local tabDataList = C_Bank.FetchPurchasedBankTabData(bankType)
    if tabDataList and tabDataList[tabIndex] then return tabDataList[tabIndex] end
    return nil
end

function BankBar:UpdateTabHighlights()
    local controller = GetController()
    local selected = controller and controller.Get and controller:Get("selectedTab") or nil
    BH:UpdateTabHighlights(tabButtons, selected)
    BH:UpdateAllItemsHighlight(bagsBarFrame and bagsBarFrame.allItemsBtn, selected == nil)
end

function BankBar:UpdateBankTypeButtons()
    if not bagsBarFrame then return end
    local db = GetDB()
    local showWarband = db.global.bankShowWarband
    local warbandOnly = ns.isWarbandOnlyBankAccess == true

    local function setActive(btn)
        if not btn then return end
        btn._isActive = true
        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
        btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        if btn.text then btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT")) end
    end

    local function setInactive(btn)
        if not btn then return end
        btn._isActive = false
        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_NORMAL"))
        btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER"))
        if btn.text then btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")) end
    end

    if bagsBarFrame.personalBtn then
        bagsBarFrame.personalBtn:SetShown(not warbandOnly)
    end
    if bagsBarFrame.warbandBtn then
        bagsBarFrame.warbandBtn:Show()
    end

    if showWarband or warbandOnly then
        setActive(bagsBarFrame.warbandBtn)
        setInactive(bagsBarFrame.personalBtn)
    else
        setActive(bagsBarFrame.personalBtn)
        setInactive(bagsBarFrame.warbandBtn)
    end

    BankBar:UpdateDepositWithdrawVisibility()
end

function BankBar:UpdateModeButtons()
    BankBar:UpdateBankTypeButtons()
end

function BankBar:UpdateDepositWithdrawVisibility()
    if not bagsBarFrame then return end
    local db = GetDB()
    local showWarband = db.global.bankShowWarband
    if bagsBarFrame.depositGoldBtn then bagsBarFrame.depositGoldBtn:SetShown(showWarband == true) end
    if bagsBarFrame.withdrawBtn then bagsBarFrame.withdrawBtn:SetShown(showWarband == true) end
end

function BankBar:UpdateGold()
    if not bagsBarFrame or not bagsBarFrame.goldText then return end
    local db = GetDB()
    local showWarband = db.global.bankShowWarband
    if showWarband then
        local money = C_Bank.FetchDepositedMoney(Enum.BankType.Account) or 0
        bagsBarFrame.goldText:SetText(OneWoW.Format.FormatGold(money))
        bagsBarFrame.goldText:Show()
    else
        bagsBarFrame.goldText:SetText("")
        bagsBarFrame.goldText:Hide()
    end
end

function BankBar:UpdateFreeSlots(free, total)
    BH:UpdateFreeSlots(bagsBarFrame, free, total)
end

function BankBar:GetFrame()
    return bagsBarFrame
end

function BankBar:SetShown(show)
    if bagsBarFrame then
        bagsBarFrame:SetShown(show)
    end
end

function BankBar:Reset()
    BH:ResetBar(bagsBarFrame)
    bagsBarFrame = nil
    tabButtons = {}
end
