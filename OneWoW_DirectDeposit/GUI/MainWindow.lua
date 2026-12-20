local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

ns.GUI = ns.GUI or {}

local GUI = ns.GUI
local L = ns.L

local function GetDB()
    return ns.db
end

local strtrim, tonumber, tostring = strtrim, tonumber, tostring
local tinsert = tinsert

local BANK_CHOICES = {
    { bankType = "warband", bindingKey = "canUseWarband", colorKey = "TEXT_FEATURES_ENABLED" },
    { bankType = "personal", bindingKey = "canUsePersonal", colorKey = "ACCENT_PRIMARY" },
    { bankType = "guild", bindingKey = "canUseGuild", colorKey = "ACCENT_SECONDARY" },
}

local function FormatTargetGoldForEditBox(value)
    if value == nil then
        return ""
    end
    return tostring(value)
end

local function CommitTargetGold(bucket, text)
    local trimmed = strtrim(text or "")
    if trimmed == "" then
        bucket.targetGold = nil
        return
    end
    local value = tonumber(trimmed)
    if value ~= nil then
        bucket.targetGold = value
    end
end

local function BankChoiceText(def)
    if def.bankType == "guild" then
        return GUILD
    end
    if def.bankType == "warband" then
        return L["ITEM_DEPOSIT_WARBAND"]
    end
    return L["ITEM_DEPOSIT_PERSONAL"]
end

local function BankDef(bankType)
    for i = 1, #BANK_CHOICES do
        if BANK_CHOICES[i].bankType == bankType then
            return BANK_CHOICES[i]
        end
    end
end

local function LineHeight(fs)
    local h = fs:GetStringHeight() or 0
    if h < 1 then
        local _, size = fs:GetFont()
        h = (size or 12) + 2
    end
    return h
end

local function CardWidth(card)
    local w = card:GetWidth() or 0
    if w >= 80 then
        return w
    end
    local host = card:GetParent()
    while host and w < 80 do
        local hostW = host:GetWidth() or 0
        if hostW > w then
            w = hostW
        end
        host = host:GetParent()
    end
    if w < 80 then
        w = ns.Constants.GUI.WINDOW_WIDTH - OneWoW_GUI:SettingsPageGap() * 4
    end
    return w
end

local function InnerWidth(card)
    local pad = OneWoW_GUI:SettingsPageGap()
    local w = CardWidth(card) - pad * 2
    if w < 40 then
        w = 40
    end
    return w
end

local function WrapHeight(fs, width)
    fs:SetWidth(width)
    local text = fs:GetText()
    if text then
        fs:SetText(text)
    end
    return LineHeight(fs)
end

local function MakeCard(parent)
    return OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
end

local function AddTitle(parent, text)
    local title = OneWoW_GUI:CreateFS(parent, 16)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(true)
    title:SetText(text)
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    return title
end

local function AddBody(parent, text, colorKey)
    local fs = OneWoW_GUI:CreateFS(parent, 12)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", colorKey or "TEXT_SECONDARY")
    return fs
end

local function PlaceCheck(cb, parent, x, y, cardW)
    local pad = OneWoW_GUI:SettingsPageGap()
    cb:ClearAllPoints()
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    local boxW = cb:GetWidth() or OneWoW_GUI.Constants.GUI.CHECKBOX_SIZE
    local labelW = cardW - x - pad - boxW - (cb._labelGap or 4)
    if labelW < 40 then
        labelW = 40
    end
    cb.label:SetWidth(labelW)
    cb.label:SetWordWrap(true)
    local text = cb.label:GetText()
    if text then
        cb.label:SetText(text)
    end
    return cb:GetMeasuredHeight()
end

local function PlaceBand(frame, parent, y, height)
    local pad = OneWoW_GUI:SettingsPageGap()
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", pad, y)
    frame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -pad, y)
    if height then
        frame:SetHeight(height)
    end
end

local function BeginPage(page, name)
    local scroll, content = OneWoW_GUI:CreateSettingsPage(page, name)
    local gap = OneWoW_GUI:SettingsPageGap()
    return scroll, content, gap
end

local function FinishPage(page, scroll, content, cards)
    local laying = false
    local function Relayout()
        if laying then
            return
        end
        laying = true
        OneWoW_GUI:LayoutSettingsCards(content, cards)
        laying = false
    end
    scroll:HookScript("OnSizeChanged", Relayout)
    scroll:HookScript("OnShow", Relayout)
    Relayout()
    C_Timer.After(0, Relayout)
    page.Relayout = Relayout
end

local function NewPage(parent)
    local page = OneWoW_GUI:CreateLayoutFrame(parent)
    page:SetAllPoints()
    page:Hide()
    return page
end

local function ItemLabel(id, storedName)
    return storedName or C_Item.GetItemNameByID(id) or ("Item " .. id)
end

local function BindRuleIcon(button, record, field)
    button.rule = record
    local canvas = OneWoW_GUI:ApplyIconDesign(button, record[field], OneWoW_GUI.Constants.GUI.ENTRY_LIST_ICON_SIZE)
    button.icon:SetShown(not canvas)
end

local function CreateRuleIcon(parent, field, record, refreshList)
    local size = OneWoW_GUI.Constants.GUI.ENTRY_LIST_ROW_HEIGHT
    local button = OneWoW_GUI:CreateTextureIconButton(parent, {
        width = size, height = size,
        iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\tga_32\\pencil.tga",
        onClick = function(myself)
            local rule = myself.rule
            OneWoW_GUI:ShowIconPickerDialog({
                current = rule[field],
                allowClear = true,
                onAccept = function(design)
                    rule[field] = design
                    if refreshList then
                        refreshList()
                    else
                        BindRuleIcon(myself, rule, field)
                    end
                end,
            })
        end,
    })
    OneWoW_GUI:AttachPlatedTooltip(button, { tooltipTitle = L["ICON_DESIGNER"] })
    if record then BindRuleIcon(button, record, field) end
    return button
end

local function PlaceRuleLabel(parent, label, button, x, y, width)
    local inset = button:GetWidth() + OneWoW_GUI:GetSpacing("XS")
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:ClearAllPoints()
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x + inset, y)
    return math.max(button:GetHeight(), WrapHeight(label, width - inset))
end

local function BindItemRule(row, entry, api)
    row._entryID = entry.id
    if not row._ruleIcon then
        row._ruleIcon = CreateRuleIcon(row, "iconDesign", nil, api.RequestRefresh)
    end
    BindRuleIcon(row._ruleIcon, entry.data, "iconDesign")
    row._icon:SetTexture(entry.icon)
    row._icon:SetShown(entry.icon ~= nil)
    local gap = OneWoW_GUI:GetSpacing("XS")
    local left = entry.icon and (row._icon:GetWidth() + gap) or 0
    row._ruleIcon:SetPoint("LEFT", row, "LEFT", left, 0)
    row._nameText:SetText(entry.label)
    OneWoW_GUI:BindThemeColor(row._nameText, "text", "TEXT_PRIMARY")
    return left + row._ruleIcon:GetWidth() + gap
end

---@class DirectDepositMainWindowFrame : Frame
---@field titleBar table
---@field depositNowBtn table
---@field pauseBtn table
---@field progressText FontString
local MainWindow = nil ---@type DirectDepositMainWindowFrame?
local isInitialized = false
local currentTab = 1
local tabPanels = {}
local tabBar
local RelayoutVisible

function GUI:InitMainWindow()
    if isInitialized then
        return
    end

    local C = ns.Constants.GUI
    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoW_DirectDepositMainWindow",
        title = L["ADDON_TITLE"],
        width = C.WINDOW_WIDTH,
        height = C.WINDOW_HEIGHT,
        showBrand = true,
        buttons = {
            {
                text = L["PAUSE"],
                onClick = function()
                    ns.DirectDeposit:StopDeposit()
                end,
            },
            {
                text = L["DEPOSIT_NOW"],
                onClick = function()
                    ns.DirectDeposit:ManualDeposit()
                end,
            },
        },
        relayout = function()
            if RelayoutVisible then
                RelayoutVisible()
            end
        end,
    })

    MainWindow = result.frame
    MainWindow.titleBar = result.titleBar
    OneWoW_GUI:RestoreWindowPosition(MainWindow, GetDB().global.mainFramePosition)
    MainWindow:HookScript("OnHide", function(myself)
        OneWoW_GUI:SaveWindowPosition(myself, GetDB().global.mainFramePosition)
    end)

    local pauseBtn = result.buttons[1]
    local depositNowBtn = result.buttons[2]
    pauseBtn:Hide()
    MainWindow.pauseBtn = pauseBtn
    MainWindow.depositNowBtn = depositNowBtn

    local progressText = OneWoW_GUI:CreateFS(MainWindow, 10)
    progressText:SetPoint("RIGHT", pauseBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    progressText:SetJustifyH("RIGHT")
    progressText:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(progressText, "text", "TEXT_ACCENT")
    progressText:Hide()
    MainWindow.progressText = progressText

    local progressIcon = OneWoW_GUI:CreateLayoutFrame(MainWindow)
    local size = C.ENTRY_LIST_ICON_SIZE
    progressIcon:SetSize(size, size)
    progressIcon:SetPoint("RIGHT", progressText, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    ns.DirectDeposit:SetProgressCallback(function(current, total, itemName, itemID)
        if not current or not total then
            progressIcon:Hide()
            progressText:Hide()
            depositNowBtn:Show()
            pauseBtn:Hide()
        else
            local dd = GetDB().global.directDeposit
            local rule = dd.itemList[tostring(itemID)]
            local design = (rule and rule.iconDesign) or dd.itemIconDesign
            progressIcon:SetShown(OneWoW_GUI:ApplyIconDesign(progressIcon, design, size) ~= nil)
            local shortName = itemName or "..."
            if #shortName > 20 then
                shortName = shortName:sub(1, 17) .. "..."
            end
            progressText:SetText(current .. "/" .. total .. ": " .. shortName)
            progressText:Show()
            depositNowBtn:Hide()
            pauseBtn:Show()
        end
    end)

    local content = result.contentFrame
    local gap = OneWoW_GUI:SettingsPageGap()
    tabBar = OneWoW_GUI:CreateSubTabBar(content, {
        height = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT,
        tabs = {
            { id = 1, label = L["TAB_GOLD"] },
            { id = 2, label = ITEMS },
            { id = 3, label = L["TAB_KEYBINDS"] },
        },
        onSelect = function(id)
            currentTab = id
            for i = 1, #tabPanels do
                tabPanels[i]:SetShown(i == id)
            end
            local panel = tabPanels[id]
            if panel and panel.Relayout then
                panel.Relayout()
            end
        end,
    })
    tabBar:SetPoint("TOPLEFT", content, "TOPLEFT", gap, -gap)
    tabBar:SetPoint("TOPRIGHT", content, "TOPRIGHT", -gap, -gap)

    local pageHost = OneWoW_GUI:CreateLayoutFrame(content)
    pageHost:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, -gap)
    pageHost:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)

    tabPanels[1] = GUI:CreateGoldPanel(pageHost)
    tabPanels[2] = GUI:CreateItemsPanel(pageHost)
    tabPanels[3] = GUI:CreateKeybindsPanel(pageHost)

    RelayoutVisible = function()
        local panel = tabPanels[currentTab]
        if panel and panel.Relayout then
            panel.Relayout()
        end
    end
    MainWindow:HookScript("OnShow", RelayoutVisible)

    GUI:SelectTab(1)
    isInitialized = true
end

function GUI:SelectTab(tabID)
    tabBar:Select(tabID)
end

function GUI:CreateGoldPanel(parent)
    local page = NewPage(parent)
    local scroll, content, gap = BeginPage(page, "OneWoW_DirectDepositGoldSettings")
    local sm = OneWoW_GUI:GetSpacing("SM")
    local inputH = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT
    local cards = {}

    local accountCard = MakeCard(content)
    tinsert(cards, accountCard)
    local accountTitle = AddTitle(accountCard, L["ACCOUNT_SETTINGS"])
    local accountIcon = CreateRuleIcon(accountCard, "goldIconDesign", GetDB().global.directDeposit)
    local accountEnabled = OneWoW_GUI:CreateCheckbox(accountCard, {
        label = L["DIRECT_DEPOSIT_ENABLE"],
        checked = GetDB().global.directDeposit.enabled,
        onClick = function(myself)
            GetDB().global.directDeposit.enabled = myself:GetChecked()
        end,
    })
    local targetGoldLabel = AddBody(accountCard, L["TARGET_GOLD"] .. ":", "TEXT_PRIMARY")
    targetGoldLabel:SetWordWrap(false)
    local targetGoldBox = OneWoW_GUI:CreateEditBox(accountCard, {
        width = ns.Constants.GUI.FIELD_WIDTH,
        height = inputH,
        onTextChanged = function(text)
            CommitTargetGold(GetDB().global.directDeposit, text)
        end,
        onEnterPressed = function(myself)
            myself:ClearFocus()
        end,
    })
    targetGoldBox:SetText(FormatTargetGoldForEditBox(GetDB().global.directDeposit.targetGold))
    local goldText = AddBody(accountCard, L["GOLD"], "TEXT_SECONDARY")
    goldText:SetWordWrap(false)
    local depositCheck = OneWoW_GUI:CreateCheckbox(accountCard, {
        label = L["DEPOSIT_ENABLE"],
        checked = GetDB().global.directDeposit.depositEnabled,
        onClick = function(myself)
            GetDB().global.directDeposit.depositEnabled = myself:GetChecked()
        end,
    })
    local withdrawCheck = OneWoW_GUI:CreateCheckbox(accountCard, {
        label = L["WITHDRAW_ENABLE"],
        checked = GetDB().global.directDeposit.withdrawEnabled,
        onClick = function(myself)
            GetDB().global.directDeposit.withdrawEnabled = myself:GetChecked()
        end,
    })
    page.accountEnabled = accountEnabled
    page.targetGoldBox = targetGoldBox
    page.depositCheck = depositCheck
    page.withdrawCheck = withdrawCheck

    function accountCard:Measure()
        local pad = gap
        local cardW = CardWidth(self)
        local inner = InnerWidth(self)
        local y = -pad
        y = y - PlaceRuleLabel(self, accountTitle, accountIcon, pad, y, inner) - pad

        y = y - PlaceCheck(accountEnabled, self, pad, y, cardW) - pad

        targetGoldLabel:ClearAllPoints()
        targetGoldLabel:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        targetGoldBox:ClearAllPoints()
        targetGoldBox:SetPoint("LEFT", targetGoldLabel, "RIGHT", sm, 0)
        goldText:ClearAllPoints()
        goldText:SetPoint("LEFT", targetGoldBox, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
        local rowH = LineHeight(targetGoldLabel)
        local boxH = targetGoldBox:GetHeight() or inputH
        if boxH > rowH then
            rowH = boxH
        end
        local suffixH = LineHeight(goldText)
        if suffixH > rowH then
            rowH = suffixH
        end
        y = y - rowH - pad

        y = y - PlaceCheck(depositCheck, self, pad * 2, y, cardW) - sm
        y = y - PlaceCheck(withdrawCheck, self, pad * 2, y, cardW) - pad
        return math.abs(y)
    end

    local charCard = MakeCard(content)
    tinsert(cards, charCard)
    local charTitle = AddTitle(charCard, L["CHARACTER_SETTINGS"])
    local charIcon = CreateRuleIcon(charCard, "goldIconDesign", GetDB().char.directDeposit)
    local useCharSettings = OneWoW_GUI:CreateCheckbox(charCard, {
        label = L["USE_CHAR_SETTINGS"],
        checked = not GetDB().char.directDeposit.useAccountSettings,
        onClick = function(myself)
            GetDB().char.directDeposit.useAccountSettings = not myself:GetChecked()
            page:ApplyCharFields()
        end,
    })
    local charTargetGoldLabel = AddBody(charCard, L["TARGET_GOLD"] .. ":", "TEXT_PRIMARY")
    charTargetGoldLabel:SetWordWrap(false)
    local charTargetGoldBox = OneWoW_GUI:CreateEditBox(charCard, {
        width = ns.Constants.GUI.FIELD_WIDTH,
        height = inputH,
        onTextChanged = function(text)
            CommitTargetGold(GetDB().char.directDeposit, text)
        end,
        onEnterPressed = function(myself)
            myself:ClearFocus()
        end,
    })
    charTargetGoldBox:SetText(FormatTargetGoldForEditBox(GetDB().char.directDeposit.targetGold))
    local charGoldText = AddBody(charCard, L["GOLD"], "TEXT_SECONDARY")
    charGoldText:SetWordWrap(false)
    local charDepositCheck = OneWoW_GUI:CreateCheckbox(charCard, {
        label = L["DEPOSIT_ENABLE"],
        checked = GetDB().char.directDeposit.depositEnabled,
        onClick = function(myself)
            GetDB().char.directDeposit.depositEnabled = myself:GetChecked()
        end,
    })
    local charWithdrawCheck = OneWoW_GUI:CreateCheckbox(charCard, {
        label = L["WITHDRAW_ENABLE"],
        checked = GetDB().char.directDeposit.withdrawEnabled,
        onClick = function(myself)
            GetDB().char.directDeposit.withdrawEnabled = myself:GetChecked()
        end,
    })
    local charFields = {
        charTargetGoldLabel,
        charTargetGoldBox,
        charGoldText,
        charDepositCheck,
        charWithdrawCheck,
    }
    page.useCharSettings = useCharSettings
    page.charTargetGoldBox = charTargetGoldBox
    page.charDepositCheck = charDepositCheck
    page.charWithdrawCheck = charWithdrawCheck

    function charCard:Measure()
        local pad = gap
        local cardW = CardWidth(self)
        local inner = InnerWidth(self)
        local y = -pad
        y = y - PlaceRuleLabel(self, charTitle, charIcon, pad, y, inner) - pad
        y = y - PlaceCheck(useCharSettings, self, pad, y, cardW) - pad
        if not charTargetGoldLabel:IsShown() then
            return math.abs(y)
        end

        charTargetGoldLabel:ClearAllPoints()
        charTargetGoldLabel:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        charTargetGoldBox:ClearAllPoints()
        charTargetGoldBox:SetPoint("LEFT", charTargetGoldLabel, "RIGHT", sm, 0)
        charGoldText:ClearAllPoints()
        charGoldText:SetPoint("LEFT", charTargetGoldBox, "RIGHT", OneWoW_GUI:GetSpacing("XS"), 0)
        local rowH = LineHeight(charTargetGoldLabel)
        local boxH = charTargetGoldBox:GetHeight() or inputH
        if boxH > rowH then
            rowH = boxH
        end
        local suffixH = LineHeight(charGoldText)
        if suffixH > rowH then
            rowH = suffixH
        end
        y = y - rowH - pad
        y = y - PlaceCheck(charDepositCheck, self, pad * 2, y, cardW) - sm
        y = y - PlaceCheck(charWithdrawCheck, self, pad * 2, y, cardW) - pad
        return math.abs(y)
    end

    local showChar = not GetDB().char.directDeposit.useAccountSettings
    for i = 1, #charFields do
        charFields[i]:SetShown(showChar)
    end

    function page:ApplyCharFields()
        local show = not GetDB().char.directDeposit.useAccountSettings
        for i = 1, #charFields do
            charFields[i]:SetShown(show)
        end
        if page.Relayout then
            page.Relayout()
        end
    end

    FinishPage(page, scroll, content, cards)
    return page
end

function GUI:RefreshGoldPanel()
    local panel = tabPanels[1]
    if not panel or not panel.ApplyCharFields then
        return
    end
    panel.useCharSettings:SetChecked(not GetDB().char.directDeposit.useAccountSettings)
    panel.charTargetGoldBox:SetText(FormatTargetGoldForEditBox(GetDB().char.directDeposit.targetGold))
    panel.charDepositCheck:SetChecked(GetDB().char.directDeposit.depositEnabled)
    panel.charWithdrawCheck:SetChecked(GetDB().char.directDeposit.withdrawEnabled)
    panel:ApplyCharFields()
end

function GUI:CreateItemsPanel(parent)
    local page = NewPage(parent)
    local scroll, content, gap = BeginPage(page, "OneWoW_DirectDepositItemSettings")
    local cards = {}
    local bankDropWidth

    local function BankDropWidth()
        if bankDropWidth then
            return bankDropWidth
        end
        local widest = 0
        for i = 1, #BANK_CHOICES do
            local w = OneWoW_GUI:MeasureStringWidth(BankChoiceText(BANK_CHOICES[i]), 10) or 0
            if w > widest then
                widest = w
            end
        end
        local extra = OneWoW_GUI:GetSpacing("XL") + OneWoW_GUI:GetSpacing("SM")
        local width = math.ceil(widest + extra)
        local minW = OneWoW_GUI.Constants.GUI.VALUE_ADD_CHIP_WIDTH
        if width < minW then
            width = minW
        end
        bankDropWidth = width
        return width
    end

    local function PaintBankText(row)
        local def = BankDef(row._bankType)
        local info = row._bindingInfo
        local allowed = def and (info == nil or info[def.bindingKey] ~= false)
        row._bankText:SetText(def and BankChoiceText(def) or "")
        OneWoW_GUI:BindThemeColor(row._bankText, "text", allowed and def.colorKey or "TEXT_MUTED")
    end

    local warboundCard = MakeCard(content)
    tinsert(cards, warboundCard)
    local warboundTitle = AddTitle(warboundCard, L["WARBOUND_SECTION"])
    local sweepIcon = CreateRuleIcon(warboundCard, "sweepIconDesign", GetDB().global.directDeposit)
    local warboundCheck = OneWoW_GUI:CreateCheckbox(warboundCard, {
        label = L["WARBOUND_ENABLE"],
        checked = GetDB().global.directDeposit.warboundAutoDeposit,
        onClick = function(myself)
            GetDB().global.directDeposit.warboundAutoDeposit = myself:GetChecked()
        end,
    })
    local warboundDesc = AddBody(warboundCard, L["WARBOUND_ENABLE_DESC"])
    local reagentCheck = OneWoW_GUI:CreateCheckbox(warboundCard, {
        label = L["REAGENT_ENABLE"],
        checked = GetDB().global.directDeposit.reagentAutoDeposit,
        onClick = function(myself)
            GetDB().global.directDeposit.reagentAutoDeposit = myself:GetChecked()
        end,
    })
    local reagentDesc = AddBody(warboundCard, L["REAGENT_ENABLE_DESC"])
    local excludeKwLabel = AddBody(warboundCard, L["WARBOUND_EXCLUDE_KEYWORD_LABEL"], "TEXT_PRIMARY")
    local excludeKwIcon = CreateRuleIcon(warboundCard, "excludeIconDesign", GetDB().global.directDeposit)
    local excludeKwBox = OneWoW_GUI:CreateEditBox(warboundCard, {
        height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
        onTextChanged = function(text)
            GetDB().global.directDeposit.warboundExcludeExpr = strtrim(text or "")
        end,
        onEnterPressed = function(myself)
            myself:ClearFocus()
        end,
    })
    excludeKwBox:SetText(GetDB().global.directDeposit.warboundExcludeExpr)
    local excludeKwDesc = AddBody(warboundCard, L["WARBOUND_EXCLUDE_KEYWORD_DESC"])
    local excludeItemsLabel = AddBody(warboundCard, L["WARBOUND_EXCLUDE_ITEMS_LABEL"], "TEXT_PRIMARY")

    local excludeDrop = OneWoW_GUI:CreateLayoutFrame(warboundCard)
    local excludeList
    local excludeAdd = OneWoW_GUI:CreateValueAddRow(warboundCard, {
        label = L["ITEM_ID"],
        addText = ADD,
        input = { kind = "itemId", width = ns.Constants.GUI.FIELD_WIDTH },
        drop = {
            mode = "chip",
            text = L["DRAG_ITEM_HERE"],
        },
        onAdd = function(itemID)
            local success, msg = ns.DirectDeposit:AddWarboundExclude(itemID)
            if not success then
                print(L["ADDON_CHAT_PREFIX"] .. " |cFFFF0000" .. (msg or "Failed to add item") .. "|r")
                return false
            end
            if excludeList then
                excludeList:Refresh()
            end
            C_Item.RequestLoadItemDataByID(itemID)
            C_Timer.After(0.3, function()
                if excludeList then
                    excludeList:Refresh()
                end
            end)
        end,
    })
    excludeList = OneWoW_GUI:CreateEntryList(warboundCard, {
        height = ns.Constants.GUI.EXCLUDE_LIST_HEIGHT,
        scrollName = "OneWoW_DirectDepositExcludeList",
        emptyText = L["NO_ITEMS"],
        sortKey = "directdeposit:keep",
        getEntries = function()
            local excludeData = ns.DirectDeposit:GetWarboundExcludeList()
            local entries = {}
            for itemID, itemData in pairs(excludeData) do
                local id = tonumber(itemID)
                C_Item.RequestLoadItemDataByID(id)
                local _, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(id)
                tinsert(entries, {
                    id = id,
                    label = ItemLabel(id, itemData.itemName),
                    icon = icon,
                    data = itemData,
                })
            end
            return entries
        end,
        onRemove = function(itemID)
            ns.DirectDeposit:RemoveWarboundExclude(itemID)
        end,
        bindRow = function(row, entry, api)
            local left = BindItemRule(row, entry, api)
            row._nameText:SetPoint("LEFT", row, "LEFT", left, 0)
            return math.max(row._ruleIcon:GetHeight(), LineHeight(row._nameText)) + OneWoW_GUI:GetSpacing("XS")
        end,
    })
    excludeAdd:AttachDropTarget(excludeDrop)
    excludeAdd:AttachDropTarget(excludeList:GetFrame())
    if excludeList.scrollFrame then
        excludeAdd:AttachDropTarget(excludeList.scrollFrame)
    end
    page.warboundCheck = warboundCheck
    page.excludeKwBox = excludeKwBox
    page.excludeList = excludeList
    page.excludeAdd = excludeAdd

    function warboundCard:Measure()
        local pad = gap
        local cardW = CardWidth(self)
        local inner = InnerWidth(self)
        local y = -pad
        y = y - PlaceRuleLabel(self, warboundTitle, sweepIcon, pad, y, inner) - pad

        y = y - PlaceCheck(warboundCheck, self, pad, y, cardW) - OneWoW_GUI:GetSpacing("XS")
        warboundDesc:ClearAllPoints()
        warboundDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        y = y - WrapHeight(warboundDesc, inner - pad) - pad

        y = y - PlaceCheck(reagentCheck, self, pad, y, cardW) - OneWoW_GUI:GetSpacing("XS")
        reagentDesc:ClearAllPoints()
        reagentDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        y = y - WrapHeight(reagentDesc, inner - pad) - pad

        y = y - PlaceRuleLabel(self, excludeKwLabel, excludeKwIcon, pad * 2, y, inner - pad)
            - OneWoW_GUI:GetSpacing("XS")
        excludeKwBox:ClearAllPoints()
        excludeKwBox:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        excludeKwBox:SetPoint("TOPRIGHT", self, "TOPRIGHT", -pad, y)
        y = y - (excludeKwBox:GetHeight() or OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT) - OneWoW_GUI:GetSpacing("XS")

        excludeKwDesc:ClearAllPoints()
        excludeKwDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        y = y - WrapHeight(excludeKwDesc, inner - pad) - pad

        excludeItemsLabel:ClearAllPoints()
        excludeItemsLabel:SetPoint("TOPLEFT", self, "TOPLEFT", pad, y)
        y = y - WrapHeight(excludeItemsLabel, inner) - OneWoW_GUI:GetSpacing("XS")

        PlaceBand(excludeAdd.frame, self, y)
        y = y - excludeAdd:GetHeight() - OneWoW_GUI:GetSpacing("SM")
        PlaceBand(excludeList:GetFrame(), self, y, ns.Constants.GUI.EXCLUDE_LIST_HEIGHT)
        excludeDrop:ClearAllPoints()
        excludeDrop:SetPoint("TOPLEFT", excludeAdd.frame, "TOPLEFT", 0, 0)
        excludeDrop:SetPoint("BOTTOMRIGHT", excludeList:GetFrame(), "BOTTOMRIGHT", 0, 0)
        y = y - ns.Constants.GUI.EXCLUDE_LIST_HEIGHT - pad
        return math.abs(y)
    end

    local itemCard = MakeCard(content)
    tinsert(cards, itemCard)
    local itemTitle = AddTitle(itemCard, L["ITEM_DEPOSIT"])
    local itemIcon = CreateRuleIcon(itemCard, "itemIconDesign", GetDB().global.directDeposit)
    local itemDepositCheck = OneWoW_GUI:CreateCheckbox(itemCard, {
        label = L["ITEM_DEPOSIT_ENABLE"],
        checked = GetDB().global.directDeposit.itemDepositEnabled,
        onClick = function(myself)
            GetDB().global.directDeposit.itemDepositEnabled = myself:GetChecked()
        end,
    })

    local itemDrop = OneWoW_GUI:CreateLayoutFrame(itemCard)
    local itemList
    local itemAdd = OneWoW_GUI:CreateValueAddRow(itemCard, {
        label = L["ITEM_ID"],
        addText = ADD,
        input = { kind = "itemId", width = ns.Constants.GUI.FIELD_WIDTH },
        drop = {
            mode = "chip",
            text = L["DRAG_ITEM_HERE"],
        },
        onAdd = function(itemID)
            local success, msg = ns.DirectDeposit:AddItemToList(itemID, "personal")
            if not success then
                print(L["ADDON_CHAT_PREFIX"] .. " |cFFFF0000" .. (msg or "Failed to add item") .. "|r")
                return false
            end
            if itemList then
                itemList:Refresh()
            end
            C_Item.RequestLoadItemDataByID(itemID)
            C_Timer.After(0.3, function()
                if itemList then
                    itemList:Refresh()
                end
            end)
        end,
    })
    itemList = OneWoW_GUI:CreateEntryList(itemCard, {
        height = ns.Constants.GUI.DEPOSIT_LIST_HEIGHT,
        scrollName = "OneWoW_DirectDepositItemList",
        emptyText = L["NO_ITEMS"],
        sortKey = "directdeposit:deposit",
        getEntries = function()
            local itemData = ns.DirectDeposit:GetItemList()
            local entries = {}
            for itemID, data in pairs(itemData) do
                local id = tonumber(itemID)
                C_Item.RequestLoadItemDataByID(id)
                local _, _, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(id)
                tinsert(entries, {
                    id = id,
                    label = ItemLabel(id, data.itemName),
                    icon = icon,
                    data = data,
                })
            end
            return entries
        end,
        onRemove = function(itemID)
            ns.DirectDeposit:RemoveItemFromList(itemID)
        end,
        bindRow = function(row, entry, api)
            local left = BindItemRule(row, entry, api)
            row._itemID = entry.id

            if not row._bankDrop then
                local drop, dropText = OneWoW_GUI:CreateDropdown(row, {
                    width = BankDropWidth(),
                    text = "",
                })
                row._bankDrop = drop
                row._bankText = dropText
                local nameFrame = OneWoW_GUI:CreateLayoutFrame(row)
                nameFrame:EnableMouse(true)
                nameFrame:SetScript("OnEnter", function(myself)
                    local itemID = myself:GetParent()._itemID
                    if not itemID then
                        return
                    end
                    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
                    GameTooltip:SetItemByID(itemID)
                    GameTooltip:Show()
                end)
                nameFrame:SetScript("OnLeave", function()
                    GameTooltip:Hide()
                end)
                row._nameText:SetParent(nameFrame)
                row._nameText:SetJustifyH("LEFT")
                row._nameText:SetWordWrap(false)
                row._nameFrame = nameFrame
                OneWoW_GUI:AttachFilterMenu(drop, {
                    searchable = false,
                    buildItems = function()
                        local info = row._bindingInfo
                        local items = {}
                        for i = 1, #BANK_CHOICES do
                            local def = BANK_CHOICES[i]
                            local allowed = info == nil or info[def.bindingKey] ~= false
                            tinsert(items, {
                                value = def.bankType,
                                text = BankChoiceText(def),
                                disabled = not allowed,
                            })
                        end
                        return items
                    end,
                    onSelect = function(value, displayText)
                        if not row._itemID or not value then
                            return
                        end
                        if not ns.DirectDeposit:UpdateItemBankType(row._itemID, value) then
                            return
                        end
                        row._bankType = value
                        row._bankText:SetText(displayText)
                        PaintBankText(row)
                    end,
                    getActiveValue = function()
                        return row._bankType
                    end,
                })
            end

            local bindingInfo = entry.data.bindingInfo
            if not bindingInfo then
                bindingInfo = ns.DirectDeposit:GetItemBindingInfo(entry.id)
            end
            row._bindingInfo = bindingInfo
            row._bankType = entry.data.bankType
            PaintBankText(row)

            row._bankDrop:ClearAllPoints()
            row._bankDrop:SetPoint("RIGHT", row._removeBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
            row._nameFrame:ClearAllPoints()
            row._nameFrame:SetPoint("LEFT", row, "LEFT", left, 0)
            row._nameFrame:SetPoint("RIGHT", row._bankDrop, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
            row._nameText:ClearAllPoints()
            row._nameText:SetPoint("LEFT", row._nameFrame, "LEFT", 0, 0)
            row._nameText:SetPoint("RIGHT", row._nameFrame, "RIGHT", 0, 0)
            local h = math.max(row._bankDrop:GetHeight(), row._ruleIcon:GetHeight(), LineHeight(row._nameText))
            row._nameFrame:SetHeight(h)
            return h + OneWoW_GUI:GetSpacing("XS")
        end,
    })
    itemAdd:AttachDropTarget(itemDrop)
    itemAdd:AttachDropTarget(itemList:GetFrame())
    if itemList.scrollFrame then
        itemAdd:AttachDropTarget(itemList.scrollFrame)
    end
    page.itemDepositCheck = itemDepositCheck
    page.itemList = itemList
    page.itemAdd = itemAdd

    function itemCard:Measure()
        local pad = gap
        local cardW = CardWidth(self)
        local inner = InnerWidth(self)
        local y = -pad
        y = y - PlaceRuleLabel(self, itemTitle, itemIcon, pad, y, inner) - pad
        y = y - PlaceCheck(itemDepositCheck, self, pad, y, cardW) - pad
        PlaceBand(itemAdd.frame, self, y)
        y = y - itemAdd:GetHeight() - OneWoW_GUI:GetSpacing("SM")
        PlaceBand(itemList:GetFrame(), self, y, ns.Constants.GUI.DEPOSIT_LIST_HEIGHT)
        itemDrop:ClearAllPoints()
        itemDrop:SetPoint("TOPLEFT", itemAdd.frame, "TOPLEFT", 0, 0)
        itemDrop:SetPoint("BOTTOMRIGHT", itemList:GetFrame(), "BOTTOMRIGHT", 0, 0)
        y = y - ns.Constants.GUI.DEPOSIT_LIST_HEIGHT - pad
        return math.abs(y)
    end

    FinishPage(page, scroll, content, cards)
    return page
end

function GUI:RefreshItemList(panel)
    if not panel or not panel.itemList then
        return
    end
    panel.itemList:Refresh()
end

function GUI:RefreshExcludeList(panel)
    if not panel or not panel.excludeList then
        return
    end
    panel.excludeList:Refresh()
end

function GUI:CreateKeybindsPanel(parent)
    local page = NewPage(parent)
    local scroll, content, gap = BeginPage(page, "OneWoW_DirectDepositKeybinds")
    local cards = {}

    local tooltipCard = MakeCard(content)
    tinsert(cards, tooltipCard)
    local tooltipTitle = AddTitle(tooltipCard, L["TOOLTIP_SECTION"])
    local tooltipCheck = OneWoW_GUI:CreateCheckbox(tooltipCard, {
        label = L["TOOLTIP_ENABLE"],
        checked = GetDB().global.directDeposit.tooltipEnabled,
        onClick = function(myself)
            GetDB().global.directDeposit.tooltipEnabled = myself:GetChecked()
        end,
    })
    local tooltipDesc = AddBody(tooltipCard, L["TOOLTIP_ENABLE_DESC"])
    page.tooltipCheck = tooltipCheck

    function tooltipCard:Measure()
        local pad = gap
        local cardW = CardWidth(self)
        local inner = InnerWidth(self)
        local y = -pad
        tooltipTitle:ClearAllPoints()
        tooltipTitle:SetPoint("TOPLEFT", self, "TOPLEFT", pad, y)
        y = y - WrapHeight(tooltipTitle, inner) - pad
        y = y - PlaceCheck(tooltipCheck, self, pad, y, cardW) - OneWoW_GUI:GetSpacing("XS")
        tooltipDesc:ClearAllPoints()
        tooltipDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad * 2, y)
        y = y - WrapHeight(tooltipDesc, inner - pad) - pad
        return math.abs(y)
    end

    local keyCard = MakeCard(content)
    tinsert(cards, keyCard)
    local keyTitle = AddTitle(keyCard, L["KEYBIND_SECTION"])
    local keyDesc = AddBody(keyCard, L["KEYBIND_DESC"])
    local bindingDefs = {
        { nameKey = "KEYBIND_ADD_PERSONAL", binding = "ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL" },
        { nameKey = "KEYBIND_ADD_WARBAND", binding = "ONEWOW_DIRECTDEPOSIT_ADD_WARBAND" },
        { nameKey = "KEYBIND_ADD_GUILD", binding = "ONEWOW_DIRECTDEPOSIT_ADD_GUILD" },
    }
    local keyRows = {}
    for i = 1, #bindingDefs do
        local def = bindingDefs[i]
        local nameText = AddBody(keyCard, L[def.nameKey], "TEXT_PRIMARY")
        local keyText = AddBody(keyCard, "", "TEXT_ACCENT")
        keyText:SetJustifyH("RIGHT")
        keyText:SetWordWrap(false)
        local key1, key2 = GetBindingKey(def.binding)
        if key1 and key2 then
            keyText:SetText(key1 .. " / " .. key2)
            OneWoW_GUI:BindThemeColor(keyText, "text", "TEXT_ACCENT")
        elseif key1 or key2 then
            keyText:SetText(key1 or key2)
            OneWoW_GUI:BindThemeColor(keyText, "text", "TEXT_ACCENT")
        else
            keyText:SetText(NOT_BOUND)
            OneWoW_GUI:BindThemeColor(keyText, "text", "TEXT_MUTED")
        end
        keyRows[i] = { name = nameText, key = keyText }
    end

    function keyCard:Measure()
        local pad = gap
        local inner = InnerWidth(self)
        local y = -pad
        keyTitle:ClearAllPoints()
        keyTitle:SetPoint("TOPLEFT", self, "TOPLEFT", pad, y)
        y = y - WrapHeight(keyTitle, inner) - pad
        keyDesc:ClearAllPoints()
        keyDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad, y)
        y = y - WrapHeight(keyDesc, inner) - pad

        for i = 1, #keyRows do
            local row = keyRows[i]
            row.key:ClearAllPoints()
            row.key:SetPoint("TOPRIGHT", self, "TOPRIGHT", -pad, y)
            local keyW = row.key:GetStringWidth() or 0
            local nameW = inner - keyW - OneWoW_GUI:GetSpacing("MD")
            if nameW < 40 then
                nameW = 40
            end
            row.name:ClearAllPoints()
            row.name:SetPoint("TOPLEFT", self, "TOPLEFT", pad, y)
            row.name:SetWidth(nameW)
            local nameCopy = row.name:GetText()
            if nameCopy then
                row.name:SetText(nameCopy)
            end
            local h = LineHeight(row.name)
            local keyH = LineHeight(row.key)
            if keyH > h then
                h = keyH
            end
            y = y - h - OneWoW_GUI:GetSpacing("SM")
        end
        return math.abs(y) + pad
    end

    FinishPage(page, scroll, content, cards)
    return page
end

function GUI:RefreshCurrentTab()
    if currentTab == 1 then
        GUI:RefreshGoldPanel()
    elseif currentTab == 2 then
        GUI:RefreshItemList(tabPanels[2])
    end
end

function GUI:Show()
    if not isInitialized then
        GUI:InitMainWindow()
    end
    MainWindow:Show()
end

function GUI:Hide()
    if not MainWindow then
        return
    end
    MainWindow:Hide()
end

function GUI:Toggle()
    if MainWindow and MainWindow:IsShown() then
        GUI:Hide()
    else
        GUI:Show()
    end
end

function GUI:GetMainWindow()
    return MainWindow
end

function GUI:FullReset()
    if MainWindow then
        OneWoW_GUI:RetireFrame(MainWindow)
    end
    MainWindow = nil
    isInitialized = false
    currentTab = 1
    tabPanels = {}
    tabBar = nil
    RelayoutVisible = nil
end
