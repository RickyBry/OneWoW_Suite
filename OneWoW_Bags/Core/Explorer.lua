local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L

local ipairs, pairs = ipairs, pairs
local tinsert, sort, wipe = tinsert, sort, wipe

-- ============================================================================
-- Explorer
-- ============================================================================
-- Read-only mode of the Bags and Bank windows. Saved Storage records feed
-- SavedInventory buttons. Live BagSet / BankSet / GuildBankSet stay on the
-- live path and are never used to draw another character's inventory.
-- ============================================================================

ns.Explorer = {
    bagsActive = false,
    bankActive = false,
    highlightItemID = nil,
    bagsTarget = nil,
    bankTarget = nil,
}

local Explorer = ns.Explorer

local SIDEBAR_WIDTH = 168
local bagsSidebar = nil
local bankSidebar = nil
local storageWatchRegistered = false
local pendingOpen = nil
local bagsSearchText = ""
local bankSearchText = ""

local function StorageAPI()
    return OneWoW_AltTracker_Storage_API
end

local function CharacterAPI()
    return OneWoW_AltTracker_Character_API
end

local function CurrentCharKey()
    return OneWoW_GUI:GetCharacterKey()
end

local function EnsureStorageReady()
    if StorageAPI() then
        return true
    end
    if not storageWatchRegistered then
        storageWatchRegistered = true
        OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", function()
            if pendingOpen then
                local opts = pendingOpen
                pendingOpen = nil
                Explorer:OpenInventory(opts)
                return
            end
            if Explorer.bagsActive and ns.GUI and ns.GUI:IsShown() then
                ns:RequestLayoutRefresh("bags", "explorer_storage")
            end
            if Explorer.bankActive and ns.BankGUI and ns.BankGUI:IsShown() then
                ns:RequestLayoutRefresh("bank", "explorer_storage")
            end
        end)
    end
    OneWoW:EnsureLoaded("OneWoW_AltTracker_Storage")
    OneWoW:EnsureLoaded("OneWoW_AltTracker_Character")
    return StorageAPI() ~= nil
end

local function CharDisplayName(charKey, charData)
    if charData and charData.name then
        return charData.name
    end
    return charKey
end

local function NameForCharKey(charKey)
    local api = CharacterAPI()
    if api then
        local chars = api.GetAllCharacters()
        local charData = chars and chars[charKey]
        if charData then
            return CharDisplayName(charKey, charData)
        end
    end
    return charKey
end

local function MatchesSearch(text, query)
    if not query or query == "" then
        return true
    end
    return text:lower():find(query:lower(), 1, true) ~= nil
end

local function CharGuildName(charData)
    if charData and charData.guild and charData.guild.name and charData.guild.name ~= "" then
        return charData.guild.name
    end
    return nil
end

local function CollectCharacters()
    local list = {}
    local api = CharacterAPI()
    if api then
        for charKey, charData in pairs(api.GetAllCharacters()) do
            tinsert(list, {
                charKey = charKey,
                name = CharDisplayName(charKey, charData),
                guildName = CharGuildName(charData),
            })
        end
    elseif StorageAPI() then
        for charKey, charData in pairs(StorageAPI().GetCharacters()) do
            tinsert(list, {
                charKey = charKey,
                name = CharDisplayName(charKey, charData),
                guildName = CharGuildName(charData),
            })
        end
    end
    sort(list, function(a, b) return a.name < b.name end)
    return list
end

local function CollectGuilds()
    local list = {}
    local api = StorageAPI()
    if not api then return list end
    for guildName, guildData in pairs(api.GetGuildBanks()) do
        if guildData and guildData.tabs then
            tinsert(list, guildName)
        end
    end
    sort(list)
    return list
end

function Explorer:IsBagsActive()
    return self.bagsActive == true
end

function Explorer:IsBankActive()
    return self.bankActive == true
end

function Explorer:GetBagsTarget()
    return self.bagsTarget
end

function Explorer:GetBankTarget()
    return self.bankTarget
end

function Explorer:BuildSnapshot(panel)
    local api = StorageAPI()
    if not api then return nil end
    local target
    if panel == "bags" then
        target = self.bagsTarget or { charKey = CurrentCharKey(), container = "bags" }
    else
        target = self.bankTarget or { container = "personal", charKey = CurrentCharKey() }
    end
    return api.GetInventorySnapshot({
        container = target.container or "bags",
        charKey = target.charKey,
        guildName = target.guildName,
    })
end

function Explorer:BuildBagsSnapshot()
    return self:BuildSnapshot("bags")
end

function Explorer:BuildBankSnapshot()
    return self:BuildSnapshot("bank")
end

local function FormatLastUpdated(timestamp)
    if not timestamp or timestamp == 0 then
        return L["EXPLORER_NEVER_UPDATED"]
    end
    return L["EXPLORER_LAST_UPDATED"]:format(date("%Y-%m-%d %H:%M", timestamp))
end

local function TargetHeader(target, snapshot)
    local name
    if target.container == "warband" then
        name = ACCOUNT_BANK_PANEL_TITLE
    elseif target.container == "guild" then
        name = target.guildName or GUILD_BANK
    elseif target.container == "personal" then
        name = NameForCharKey(target.charKey) .. "  " .. BANK
    else
        name = NameForCharKey(target.charKey)
    end
    return name .. "  " .. L["EXPLORER_READ_ONLY"] .. "  " .. FormatLastUpdated(snapshot and snapshot.lastUpdate)
end

function Explorer:GetBagsHeaderText()
    local target = self.bagsTarget or { charKey = CurrentCharKey(), container = "bags" }
    return TargetHeader(target, ns.SavedInventory:GetSnapshot())
end

function Explorer:GetBankHeaderText()
    local target = self.bankTarget or { container = "personal", charKey = CurrentCharKey() }
    return TargetHeader(target, ns.SavedInventoryBank:GetSnapshot())
end

local function ClearSidebarButtons(sidebar)
    if not sidebar then return end
    if sidebar.buttons then
        for _, btn in ipairs(sidebar.buttons) do
            btn:Hide()
        end
        wipe(sidebar.buttons)
    end
    if sidebar.labels then
        for _, label in ipairs(sidebar.labels) do
            label:Hide()
        end
        wipe(sidebar.labels)
    end
end

local function SidebarRowY(sidebar)
    return -4 - ((#sidebar.buttons + #sidebar.labels) * 24)
end

local function AddSidebarButton(sidebar, text, onClick, selected, indent)
    local btn = OneWoW_GUI:CreateFitTextButton(sidebar.content, {
        text = text,
        height = 22,
    })
    btn:SetPoint("TOPLEFT", sidebar.content, "TOPLEFT", 4 + (indent or 0), SidebarRowY(sidebar))
    btn:SetPoint("RIGHT", sidebar.content, "RIGHT", -4, 0)
    btn:SetScript("OnClick", onClick)
    if selected then
        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
    elseif indent and indent > 0 then
        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_TERTIARY"))
    end
    tinsert(sidebar.buttons, btn)
    sidebar.content:SetHeight(8 + ((#sidebar.buttons + #sidebar.labels) * 24))
    return btn
end

local function AddSidebarDivider(sidebar, text)
    local label = OneWoW_GUI:CreateFS(sidebar.content, 11)
    label:SetPoint("TOPLEFT", sidebar.content, "TOPLEFT", 8, SidebarRowY(sidebar) - 4)
    label:SetPoint("RIGHT", sidebar.content, "RIGHT", -4, 0)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    label:Show()
    tinsert(sidebar.labels, label)
    sidebar.content:SetHeight(8 + ((#sidebar.buttons + #sidebar.labels) * 24))
    return label
end

local function CreateSidebar(parent, name)
    local sidebar = OneWoW_GUI:CreateChromeBar(parent, {
        name = name,
        bgColor = "BG_SECONDARY",
    })
    sidebar:SetWidth(SIDEBAR_WIDTH)

    local search = OneWoW_GUI:CreateEditBox(sidebar, {
        name = name .. "Search",
        height = 22,
        placeholderText = L["EXPLORER_SEARCH"],
        onTextChanged = function(text)
            if sidebar.kind == "bags" then
                bagsSearchText = text or ""
                Explorer:RefreshBagsSidebar()
            else
                bankSearchText = text or ""
                Explorer:RefreshBankSidebar()
            end
        end,
    })
    search:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 4, -4)
    search:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -4, -4)

    local scroll, content = OneWoW_GUI:CreateScrollFrame(sidebar, {
        name = name .. "Scroll",
        place = false,
        edge = 0,
    })
    scroll:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -4, 4)
    content:SetWidth(SIDEBAR_WIDTH - 24)

    sidebar.scroll = scroll
    sidebar.content = content
    sidebar.search = search
    sidebar.buttons = {}
    sidebar.labels = {}
    sidebar:Hide()
    return sidebar
end

local function TargetMatches(target, container, charKey, guildName)
    if not target or target.container ~= container then
        return false
    end
    if container == "warband" then
        return true
    end
    if container == "guild" then
        return target.guildName == guildName
    end
    return target.charKey == charKey
end

function Explorer:RefreshSidebar(sidebar, panel)
    if not sidebar then return end
    ClearSidebarButtons(sidebar)
    local searchText = panel == "bags" and bagsSearchText or bankSearchText
    local target = panel == "bags"
        and (self.bagsTarget or { charKey = CurrentCharKey(), container = "bags" })
        or (self.bankTarget or { charKey = CurrentCharKey(), container = "personal" })

    if MatchesSearch(ACCOUNT_BANK_PANEL_TITLE, searchText) then
        AddSidebarButton(sidebar, ACCOUNT_BANK_PANEL_TITLE, function()
            Explorer:OpenInventory({
                panel = panel,
                container = "warband",
            })
        end, TargetMatches(target, "warband"))
    end

    local playerGuild = GetGuildInfo("player")
    if playerGuild and MatchesSearch(GUILD_BANK, searchText) then
        AddSidebarButton(sidebar, GUILD_BANK, function()
            Explorer:OpenInventory({
                panel = panel,
                container = "guild",
                guildName = playerGuild,
            })
        end, TargetMatches(target, "guild", nil, playerGuild))
    end

    local currentKey = CurrentCharKey()
    local currentRow = nil
    local alts = {}
    for _, row in ipairs(CollectCharacters()) do
        if row.charKey == currentKey then
            currentRow = row
        else
            tinsert(alts, row)
        end
    end
    if not currentRow then
        currentRow = { charKey = currentKey, name = NameForCharKey(currentKey) }
    end

    local function AddCharacter(row)
        local guildLabel = row.guildName and L["EXPLORER_GUILD_FORMAT"]:format(row.guildName) or nil
        local rowMatches = MatchesSearch(row.name, searchText)
            or MatchesSearch(L["TAB_BAGS"], searchText)
            or MatchesSearch(BANK, searchText)
            or (guildLabel and MatchesSearch(guildLabel, searchText))
        if not rowMatches then
            return
        end
        local charKey = row.charKey
        local expanded = sidebar.expandedCharKey == charKey
        AddSidebarButton(sidebar, row.name, function()
            if sidebar.expandedCharKey == charKey then
                sidebar.expandedCharKey = nil
            else
                sidebar.expandedCharKey = charKey
            end
            Explorer:RefreshSidebar(sidebar, panel)
        end, false)
        if not expanded then
            return
        end
        AddSidebarButton(sidebar, L["TAB_BAGS"], function()
            Explorer:OpenInventory({
                panel = panel,
                charKey = charKey,
                container = "bags",
            })
        end, TargetMatches(target, "bags", charKey), 18)
        AddSidebarButton(sidebar, BANK, function()
            Explorer:OpenInventory({
                panel = panel,
                charKey = charKey,
                container = "personal",
            })
        end, TargetMatches(target, "personal", charKey), 18)
        if guildLabel then
            AddSidebarButton(sidebar, guildLabel, function()
                Explorer:OpenInventory({
                    panel = panel,
                    container = "guild",
                    guildName = row.guildName,
                })
            end, TargetMatches(target, "guild", nil, row.guildName), 18)
        end
    end

    AddCharacter(currentRow)
    if #alts > 0 then
        AddSidebarDivider(sidebar, L["EXPLORER_ALTS"])
        for _, row in ipairs(alts) do
            AddCharacter(row)
        end
    end
end

function Explorer:RefreshBagsSidebar()
    self:RefreshSidebar(bagsSidebar, "bags")
end

function Explorer:RefreshBankSidebar()
    self:RefreshSidebar(bankSidebar, "bank")
end

function Explorer:AttachBagsSidebar(mainWindow)
    if not bagsSidebar then
        bagsSidebar = CreateSidebar(mainWindow, "OneWoW_BagsExplorerSidebar")
        bagsSidebar.kind = "bags"
        self.bagsSidebar = bagsSidebar
    else
        bagsSidebar:SetParent(mainWindow)
        self.bagsSidebar = bagsSidebar
    end
    local show = self.bagsActive and ns:GetDB().global.showExplorerSidebar ~= false
    bagsSidebar:SetShown(show)
    if show then
        self:RefreshBagsSidebar()
    end
    return bagsSidebar
end

function Explorer:AttachBankSidebar(mainWindow)
    if not bankSidebar then
        bankSidebar = CreateSidebar(mainWindow, "OneWoW_BankExplorerSidebar")
        bankSidebar.kind = "bank"
        self.bankSidebar = bankSidebar
    else
        bankSidebar:SetParent(mainWindow)
        self.bankSidebar = bankSidebar
    end
    local show = self.bankActive and ns:GetDB().global.showExplorerSidebar ~= false
    bankSidebar:SetShown(show)
    if show then
        self:RefreshBankSidebar()
    end
    return bankSidebar
end

function Explorer:GetSidebarWidth()
    return SIDEBAR_WIDTH
end

function Explorer:ApplyBagsChrome(mainWindow, contentArea, titleBar, bagsBar)
    ns.WindowHelpers:LayoutInventoryChrome({
        kind = "bags",
        mainWindow = mainWindow,
        contentArea = contentArea,
        titleBar = titleBar,
        explorerActive = self.bagsActive,
        bottomBar = bagsBar,
        liveTitle = L["ADDON_TITLE"],
    })
end

function Explorer:ApplyBankChrome(mainWindow, contentArea, titleBar, bankBar)
    local liveTitle = BANK
    if ns.guildBankOpen or ns.bankWindowSource == "guild" then
        liveTitle = GUILD_BANK
    end
    ns.WindowHelpers:LayoutInventoryChrome({
        kind = "bank",
        mainWindow = mainWindow,
        contentArea = contentArea,
        titleBar = titleBar,
        explorerActive = self.bankActive,
        bottomBar = bankBar,
        guildBottomBar = ns.GuildBankBar,
        liveTitle = liveTitle,
    })
end

function Explorer:LeaveBags()
    self.bagsActive = false
    self.bagsTarget = nil
    if bagsSidebar then bagsSidebar:Hide() end
    ns.SavedInventory:Release()
end

function Explorer:LeaveBank()
    self.bankActive = false
    self.bankTarget = nil
    if bankSidebar then bankSidebar:Hide() end
    ns.SavedInventoryBank:Release()
end

--- Open a saved inventory in Explorer mode.
---@param opts table { charKey?, container, guildName?, tab?, highlightItemID? }
function Explorer:OpenInventory(opts)
    opts = opts or {}
    local container = opts.container or "bags"
    if container == "bank" then
        container = "personal"
    end
    self.highlightItemID = opts.highlightItemID

    if not EnsureStorageReady() then
        pendingOpen = opts
        print(L["EXPLORER_STORAGE_REQUIRED"])
        return
    end
    pendingOpen = nil

    local panel = opts.panel
    if panel ~= "bags" and panel ~= "bank" then
        panel = container == "bags" and "bags" or "bank"
    end

    local target = {
        charKey = opts.charKey or CurrentCharKey(),
        container = container,
        guildName = opts.guildName,
        tab = opts.tab,
    }

    if panel == "bags" then
        self.bagsActive = true
        self.bagsTarget = target
        if ns.GUI then
            ns.GUI:Show()
        end
        return
    end

    self.bankActive = true
    self.bankTarget = target
    if ns.BankGUI then
        ns.BankGUI:Show()
    end
end

function Explorer:ToggleBagsExplorer()
    if self.bagsActive and ns.GUI and ns.GUI:IsShown() then
        self:LeaveBags()
        ns.GUI:Hide()
        return
    end
    self:OpenInventory({
        charKey = CurrentCharKey(),
        container = "bags",
    })
end
