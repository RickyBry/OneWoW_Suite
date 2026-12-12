local ADDON_NAME, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local SE = OneWoW.SearchExpand
local Inventory = OneWoW.Inventory

local INVENTORY_OWNER = "AltTracker_BankTab"

local function FitStatusBar(bar, text)
    local h = (text:GetStringHeight() or 10) + 10
    if h < 25 then h = 25 end
    bar:SetHeight(h)
end

ns.UI = ns.UI or {}

local selectedCharacterKey = nil
local currentBankType = "personal"
local selectedGuildName = nil

local function MatchesSearch(itemData, searchText)
    if not searchText or searchText == "" then return true end
    if itemData.itemID then
        local itemInfo = {
            hyperlink = itemData.itemLink,
            count = itemData.count or itemData.quantity or 1,
            quality = itemData.quality,
        }
        local ok, matched = pcall(SE.CheckItem, SE, searchText, itemData.itemID, nil, nil, itemInfo)
        if ok then return matched == true end
    end
    local name = itemData.name or itemData.itemName
    return name and name:lower():find(searchText:lower(), 1, true) ~= nil
end

function ns.UI.CreateBankTab(parent)
    local currentChar = UnitName("player")
    selectedCharacterKey = OneWoW_GUI:GetCharacterKey()

    local gap = OneWoW_GUI:SettingsPageGap()
    local controlPanel = OneWoW_GUI:CreateFrame(parent, {
        height = 85,
        bgColor = "BG_SECONDARY",
        shadow = true,
    })
    controlPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", gap, -gap)
    controlPanel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -gap, -gap)

    local controlTitle = OneWoW_GUI:CreateFS(controlPanel, 12)
    controlTitle:SetPoint("TOP", controlPanel, "TOP", 0, -8)
    controlTitle:SetText(currentChar .. " - " .. L["BANK_PERSONAL"])
    OneWoW_GUI:BindThemeColor(controlTitle, "text", "ACCENT_PRIMARY")

    local charDropdown, charDropdownText = OneWoW_GUI:CreateDropdown(controlPanel, {
        width = 170, height = 28, text = ""
    })
    charDropdown:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 10, -28)

    local guildDropdown, guildDropdownText = OneWoW_GUI:CreateDropdown(controlPanel, {
        width = 170, height = 28, text = ""
    })
    guildDropdown:SetPoint("LEFT", charDropdown, "RIGHT", 6, 0)
    guildDropdown:Hide()

    local typeTabs = {
        { id = "personal", label = L["BANK_PERSONAL"] },
        { id = "warband", label = L["BANK_WARBAND"] },
        { id = "guild", label = GUILD },
        { id = "bags", label = L["BANK_BAGS"] },
    }
    local typeBar
    local function PlaceTypeBar()
        typeBar:ClearAllPoints()
        typeBar:SetHeight(28)
        if currentBankType == "guild" then
            guildDropdown:Show()
            typeBar:SetPoint("TOPLEFT", guildDropdown, "TOPRIGHT", 8, 0)
            typeBar:SetPoint("RIGHT", controlPanel, "RIGHT", -10, 0)
        else
            guildDropdown:Hide()
            typeBar:SetPoint("TOPLEFT", charDropdown, "TOPRIGHT", 8, 0)
            typeBar:SetPoint("RIGHT", controlPanel, "RIGHT", -10, 0)
        end
    end
    typeBar = OneWoW_GUI:CreateSubTabBar(controlPanel, {
        height = 28,
        tabs = typeTabs,
        onSelect = function(id)
            currentBankType = id
            PlaceTypeBar()
            ns.UI.RefreshBankDisplay(parent)
        end,
    })
    local bankButtons = {}
    for i = 1, #typeTabs do
        local id = typeTabs[i].id
        local btn = typeBar.buttons[id]
        btn.bankType = id
        bankButtons[i] = btn
    end
    parent.bankTypeButtons = bankButtons
    typeBar.buttons.personal:SetActive(true)
    PlaceTypeBar()

    local searchBox = OneWoW_GUI:CreateEditBox(controlPanel, {
        placeholderText = L["SEARCH"],
        onTextChanged = function(text)
            ns.UI.FilterBankItems(parent, text)
        end,
    })

    OneWoW_GUI:AttachSearchTooltip(searchBox)
    local bankHelpBtn = OneWoW_GUI:CreateKeywordHelpButton(controlPanel, { editBox = searchBox, size = 22 })
    bankHelpBtn:SetPoint("LEFT", searchBox, "RIGHT", 4, 0)

    local layingOutControl = false
    local function LayoutControl()
        if layingOutControl then return end
        layingOutControl = true
        controlTitle:ClearAllPoints()
        controlTitle:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 10, -8)
        controlTitle:SetPoint("TOPRIGHT", controlPanel, "TOPRIGHT", -10, -8)
        local titleCopy = controlTitle:GetText()
        if titleCopy then controlTitle:SetText(titleCopy) end
        local y = -8 - (controlTitle:GetStringHeight() or 14) - 6
        charDropdown:ClearAllPoints()
        charDropdown:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 10, y)
        guildDropdown:ClearAllPoints()
        guildDropdown:SetPoint("LEFT", charDropdown, "RIGHT", 6, 0)
        PlaceTypeBar()
        y = y - 28 - 6
        searchBox:ClearAllPoints()
        searchBox:SetPoint("TOPLEFT", controlPanel, "TOPLEFT", 10, y)
        searchBox:SetPoint("TOPRIGHT", controlPanel, "TOPRIGHT", -38, y)
        y = y - (searchBox:GetHeight() or 22) - 8
        controlPanel:SetHeight(math.abs(y))
        layingOutControl = false
    end
    LayoutControl()
    controlPanel:HookScript("OnSizeChanged", LayoutControl)

    local statusBar = OneWoW_GUI:CreateFrame(parent, {
        height = 25,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    statusBar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", gap, gap)
    statusBar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -gap, gap)

    local bankViewPanel = OneWoW_GUI:CreateFrame(parent, { shadow = true })
    bankViewPanel:SetPoint("TOPLEFT", controlPanel, "BOTTOMLEFT", 0, -gap)
    bankViewPanel:SetPoint("BOTTOMRIGHT", statusBar, "TOPRIGHT", 0, gap)

    local bagScrollFrame, bagScrollContent = OneWoW_GUI:CreateScrollFrame(bankViewPanel)
    bagScrollFrame:ClearAllPoints()
    bagScrollFrame:SetPoint("TOPLEFT", bankViewPanel, "TOPLEFT", 10, -10)
    bagScrollFrame:SetPoint("BOTTOMRIGHT", bankViewPanel, "BOTTOMRIGHT", -10, 10)
    bagScrollFrame:Hide()
    local bagScrollBar = bagScrollFrame.ScrollBar

    local statusText = OneWoW_GUI:CreateFS(statusBar, 10)
    statusText:SetPoint("LEFT", statusBar, "LEFT", 10, 0)
    statusText:SetPoint("RIGHT", statusBar, "RIGHT", -10, 0)
    OneWoW_GUI:BindThemeColor(statusText, "text", "TEXT_SECONDARY")
    statusText:SetText(L["BANK_VIEWING"] .. ": " .. currentChar .. " - " .. L["BANK_PERSONAL"])
    FitStatusBar(statusBar, statusText)

    parent.controlPanel = controlPanel
    parent.controlTitle = controlTitle
    parent.bankViewPanel = bankViewPanel
    parent.statusBar = statusBar
    parent.statusText = statusText
    parent.charDropdown = charDropdown
    parent.guildDropdown = guildDropdown
    parent.searchBox = searchBox
    parent.bagScrollFrame = bagScrollFrame
    parent.bagScrollContent = bagScrollContent
    parent.bagScrollBar = bagScrollBar
    parent.bagItemFramePool = {}

    local function InitializeCharacterDropdown()
        if not OneWoW_AltTracker_Character_API then
            charDropdownText:SetText(L["BANK_NO_CHARACTERS"])
            return
        end

        local characterList = {}
        for charKey, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
            table.insert(characterList, {
                text = charData.name or charKey,
                key = charKey,
                name = charData.name or charKey
            })
        end

        table.sort(characterList, function(a, b)
            return a.name < b.name
        end)

        for _, charInfo in ipairs(characterList) do
            if charInfo.key == selectedCharacterKey then
                charDropdownText:SetText(charInfo.text)
                break
            end
        end

        OneWoW_GUI:AttachFilterMenu(charDropdown, {
            searchable = true,
            menuHeight = 314,
            maxVisible = 150,
            buildItems = function()
                local items = {}
                for _, charInfo in ipairs(characterList) do
                    table.insert(items, {
                        text = charInfo.text,
                        value = charInfo.key,
                    })
                end
                return items
            end,
            getActiveValue = function()
                return selectedCharacterKey
            end,
            onSelect = function(value, text)
                selectedCharacterKey = value
                charDropdown._text:SetText(text)
                ns.UI.RefreshBankDisplay(parent)
            end,
        })
    end

    local function InitializeGuildDropdown()
        if not OneWoW_AltTracker_Storage_API then
            guildDropdownText:SetText(L["BANK_NO_GUILDS"])
            return
        end

        local guildList = {}
        for guildName, guildData in pairs(OneWoW_AltTracker_Storage_API.GetGuildBanks()) do
            if guildData and guildData.tabs and next(guildData.tabs) then
                table.insert(guildList, {
                    name = guildName,
                    lastUpdate = guildData.lastScan or 0
                })
            end
        end

        table.sort(guildList, function(a, b)
            return a.name < b.name
        end)

        if #guildList > 0 then
            if not selectedGuildName or selectedGuildName == "" then
                local currentPlayerGuild = IsInGuild() and GetGuildInfo("player")
                selectedGuildName = currentPlayerGuild or guildList[1].name
            end

            local foundGuild = false
            for _, guildInfo in ipairs(guildList) do
                if guildInfo.name == selectedGuildName then
                    guildDropdownText:SetText(guildInfo.name)
                    foundGuild = true
                    break
                end
            end

            if not foundGuild then
                selectedGuildName = guildList[1].name
                guildDropdownText:SetText(guildList[1].name)
            end

            OneWoW_GUI:AttachFilterMenu(guildDropdown, {
                searchable = true,
                menuHeight = 314,
                buildItems = function()
                    local items = {}
                    for _, guildInfo in ipairs(guildList) do
                        table.insert(items, {
                            text = guildInfo.name,
                            value = guildInfo.name,
                        })
                    end
                    return items
                end,
                getActiveValue = function()
                    return selectedGuildName
                end,
                onSelect = function(value, text)
                    selectedGuildName = value
                    guildDropdown._text:SetText(text)
                    ns.UI.RefreshBankDisplay(parent)
                end,
            })
        else
            selectedGuildName = nil
            guildDropdownText:SetText(L["BANK_NO_GUILDS"])
        end
    end

    InitializeCharacterDropdown()
    InitializeGuildDropdown()

    parent.RebuildGuildDropdown = InitializeGuildDropdown

    -- Guild slot/tab updates via Inventory; keep a ≥2s UI throttle so Storage
    -- collects can settle before the AltTracker bank tab repaints.
    parent.lastGuildBankUpdate = 0
    local function OnGuildBankInventoryUpdate()
        local now = GetTime()
        if (now - parent.lastGuildBankUpdate) <= 2 then return end
        parent.lastGuildBankUpdate = now
        C_Timer.After(1.5, function()
            if parent:IsVisible() then
                ns.UI.RefreshBankDisplay(parent)
            end
        end)
    end
    Inventory.RegisterGuildSlotsCallback(INVENTORY_OWNER, OnGuildBankInventoryUpdate)
    Inventory.RegisterGuildTabsCallback(INVENTORY_OWNER, OnGuildBankInventoryUpdate)

    parent:SetScript("OnSizeChanged", function(self)
        if not self.bagScrollFrame then return end
        if self._bagResizeTimer then
            self._bagResizeTimer:Cancel()
            self._bagResizeTimer = nil
        end
        self._bagResizeTimer = C_Timer.NewTimer(1, function()
            self._bagResizeTimer = nil
            ns.UI.RefreshBankDisplay(self)
        end)
    end)

    parent.RefreshData = function()
        ns.UI.RefreshBankDisplay(parent)
    end

    parent.Activate = function()
        ns.UI.RefreshBankDisplay(parent)
    end

    parent:SetScript("OnShow", function(self)
        ns.UI.RefreshBankDisplay(self)
    end)

    if not ns.UI.BankTabReference then
        ns.UI.BankTabReference = {}
    end
    ns.UI.BankTabReference.parent = parent

    OneWoW_AltTracker.UI = OneWoW_AltTracker.UI or {}
    OneWoW_AltTracker.UI.RefreshBankDisplay = ns.UI.RefreshBankDisplay
    OneWoW_AltTracker.UI.BankTab = parent

    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", function()
        parent.RebuildGuildDropdown()
        ns.UI.RefreshBankDisplay(parent)
    end)
end

-- Bank-type button -> Query container descriptor id (they line up 1:1).
local CONTAINER_FOR_BANKTYPE = {
    personal = "personal",
    warband  = "warband",
    guild    = "guild",
    bags     = "bags",
}

-- Gather the slots for the currently selected bank view through the shared
-- Storage Query layer. Per-character containers are scoped to the selected
-- character; warband is account-wide (ignores chars) and guild is scoped to the
-- selected guild. Returns normalized OneWoWItemInstance[].
local function GatherBankItems()
    local storageAPI = OneWoW_AltTracker_Storage_API
    if not storageAPI or not storageAPI.Gather then return {} end

    local id = CONTAINER_FOR_BANKTYPE[currentBankType]
    if not id then return {} end

    local scope = { containers = { [id] = true } }
    if id == "guild" then
        if not selectedGuildName then return {} end
        scope.guilds = { selectedGuildName }
    else
        scope.chars = { selectedCharacterKey }
    end

    return storageAPI.Gather(scope)
end

function ns.UI.RefreshBankDisplay(parent)
    if not parent or not parent.bankViewPanel then return end

    local charName = selectedCharacterKey:match("([^-]+)") or selectedCharacterKey
    local bankTypeName = OneWoW.Locale:GetOptional(ADDON_NAME, "BANK_" .. currentBankType:upper()) or currentBankType

    if parent.bagScrollFrame then parent.bagScrollFrame:Show() end
    if parent.bagScrollBar then parent.bagScrollBar:Show() end

    if currentBankType == "guild" then
        parent.RebuildGuildDropdown()
    end

    ns.UI.CleanupBankFrames(parent)

    local sortedItems = GatherBankItems()

    table.sort(sortedItems, function(a, b)
        local nameA = a.name
        local nameB = b.name
        if nameA and nameB then
            return nameA < nameB
        elseif nameA then
            return true
        elseif nameB then
            return false
        else
            return (a.itemID or 0) < (b.itemID or 0)
        end
    end)

    parent._allItems = sortedItems

    if parent.searchBox then
        local searchText = parent.searchBox:GetSearchText()
        if searchText and searchText ~= "" then
            local filtered = {}
            for _, itemData in ipairs(sortedItems) do
                if MatchesSearch(itemData, searchText) then
                    table.insert(filtered, itemData)
                end
            end
            sortedItems = filtered
        end
    end

    ns.UI.DisplayOneBagGrid(parent, sortedItems)

    if parent.controlTitle then
        if currentBankType == "guild" and selectedGuildName then
            parent.controlTitle:SetText(selectedGuildName .. " - " .. GUILD)
        else
            parent.controlTitle:SetText(charName .. " - " .. bankTypeName)
        end
    end

    if parent.statusText then
        parent.statusText:SetText(L["BANK_VIEWING"] .. ": " .. charName .. " - " .. bankTypeName .. " - " .. #sortedItems .. " " .. ITEMS)
        FitStatusBar(parent.statusBar, parent.statusText)
    end
end

function ns.UI.FilterBankItems(parent, searchText)
    if not parent or not parent._allItems then return end

    local items = parent._allItems
    if searchText and searchText ~= "" then
        local filtered = {}
        for _, itemData in ipairs(items) do
            if MatchesSearch(itemData, searchText) then
                table.insert(filtered, itemData)
            end
        end
        items = filtered
    end

    ns.UI.CleanupBankFrames(parent)
    ns.UI.DisplayOneBagGrid(parent, items)

    local charName = selectedCharacterKey:match("([^-]+)") or selectedCharacterKey
    local bankTypeName = OneWoW.Locale:GetOptional(ADDON_NAME, "BANK_" .. currentBankType:upper()) or currentBankType
    if parent.statusText then
        parent.statusText:SetText(L["BANK_VIEWING"] .. ": " .. charName .. " - " .. bankTypeName .. " - " .. #items .. " " .. ITEMS)
        FitStatusBar(parent.statusBar, parent.statusText)
    end
end

function ns.UI.DisplayOneBagGrid(parent, sortedItems)
    if not parent.bagScrollFrame or not parent.bagScrollContent then return end

    if parent.bagItemFramePool then
        for _, f in ipairs(parent.bagItemFramePool) do
            if f then
                f:Hide()
                f:ClearAllPoints()
            end
        end
    else
        parent.bagItemFramePool = {}
    end

    local itemSize = 40
    local itemSpacing = 2
    local step = itemSize + itemSpacing
    local panelWidth = parent.bagScrollFrame:GetWidth()
    if panelWidth <= 0 then panelWidth = 840 end
    local xPad = step
    local columns = math.max(1, math.floor((panelWidth - xPad * 2) / step))

    parent.bagScrollContent:SetWidth(panelWidth)

    for i, itemData in ipairs(sortedItems) do
        local col = (i - 1) % columns
        local row = math.floor((i - 1) / columns)
        local x = xPad + col * step
        local y = -row * step

        local itemFrame = ns.UI.GetBagItemFrame(parent)
        itemFrame:SetSize(itemSize, itemSize)
        itemFrame:SetPoint("TOPLEFT", parent.bagScrollContent, "TOPLEFT", x, y)
        itemFrame:Show()

        itemFrame._itemInfo = itemData

        local itemTexture = C_Item.GetItemIconByID(itemData.itemID)
        OneWoW_GUI:UpdateIconTexture(itemFrame, itemTexture or "Interface\\Icons\\INV_Misc_QuestionMark")
        OneWoW_GUI:UpdateIconQuality(itemFrame, itemData.quality)

        local stack = itemData.stackCount or itemData.count
        if itemFrame._countText then
            itemFrame._countText:SetText((stack and stack > 1) and tostring(stack) or "")
        end
    end

    local numRows = math.ceil(math.max(1, #sortedItems) / columns)
    local contentHeight = numRows * step + itemSpacing
    parent.bagScrollContent:SetHeight(contentHeight)

    if parent.bagScrollBar then
        local frameHeight = parent.bagScrollFrame:GetHeight()
        local maxScroll = math.max(0, contentHeight - frameHeight)
        parent.bagScrollBar:SetMinMaxValues(0, maxScroll)
        parent.bagScrollBar:SetValue(0)
        parent.bagScrollFrame:SetVerticalScroll(0)
    end
end

local function SetupItemTooltipScripts(frame)
    frame:EnableMouse(true)
    frame:SetScript("OnEnter", function(self)
        if self._skinBorder then
            local q = self._skinQuality
            if not (q and q > 1) then
                OneWoW_GUI:BindThemeColor(self._skinBorder, "border", "BORDER_ACCENT")
            end
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local info = self._itemInfo
        if info and info.itemID then
            if info.itemLink then
                GameTooltip:SetHyperlink(info.itemLink)
            else
                GameTooltip:SetItemByID(info.itemID)
            end
        else
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(L["BANK_EMPTY_SLOT"], r, g, b)
            local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(L["SLOT"] .. " " .. (self._slotIndex or 0), sr, sg, sb, true)
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function(self)
        if self._skinBorder then
            local q = self._skinQuality
            if q and q > 1 then
                self._skinBorder:SetBackdropBorderColor(OneWoW_GUI:GetItemQualityColor(q))
            else
                OneWoW_GUI:BindThemeColor(self._skinBorder, "border", "BORDER_DEFAULT")
            end
        end
        GameTooltip:Hide()
    end)
end

function ns.UI.GetBagItemFrame(parent)
    for _, pooledFrame in ipairs(parent.bagItemFramePool) do
        if pooledFrame and not pooledFrame:IsShown() then
            return pooledFrame
        end
    end

    local newFrame = OneWoW_GUI:CreateSkinnedIcon(parent.bagScrollContent, {
        size = 40,
        preset = "clean",
        showCount = true,
    })
    SetupItemTooltipScripts(newFrame)
    table.insert(parent.bagItemFramePool, newFrame)

    return newFrame
end

function ns.UI.CleanupBankFrames(parent)
    if not parent then return end

    if parent.bagItemFramePool then
        for _, itemFrame in ipairs(parent.bagItemFramePool) do
            if itemFrame then
                itemFrame:Hide()
                itemFrame:ClearAllPoints()
            end
        end
    end
end
