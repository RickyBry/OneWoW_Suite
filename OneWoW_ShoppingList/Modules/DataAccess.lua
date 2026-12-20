local _, ns = ...
local OneWoW_GUI = OneWoW_GUI

ns.DataAccess = {}
local DataAccess = ns.DataAccess

local qvCache = {}
local bagCounts, storageCounts
local storageWatchRegistered = false
local storageChangedSubscribed = false
local tradeskillsWatchRegistered = false

local function NotifyStorageChanged()
    bagCounts, storageCounts = nil, nil
    if ns.ShoppingList and ns.ShoppingList.RequestRefresh then
        ns.ShoppingList:RequestRefresh()
    end
end

local function SubscribeStorageChanged()
    if storageChangedSubscribed then return end
    local api = OneWoW_AltTracker_Storage_API
    if not api or not api.RegisterStorageChanged then return end
    storageChangedSubscribed = true
    api.RegisterStorageChanged(NotifyStorageChanged)
end

local function OnStorageReady()
    SubscribeStorageChanged()
    NotifyStorageChanged()
    if ns.MainWindow and ns.MainWindow.RefreshAddonStatus then
        ns.MainWindow:RefreshAddonStatus()
    end
end

local function OnTradeskillsReady()
    wipe(qvCache)
    if ns.ShoppingList and ns.ShoppingList.InvalidateCraftableCache then
        ns.ShoppingList:InvalidateCraftableCache()
    end
    if ns.ShoppingList and ns.ShoppingList.RequestRefresh then
        ns.ShoppingList:RequestRefresh()
    end
    if ns.MainWindow and ns.MainWindow.RefreshAddonStatus then
        ns.MainWindow:RefreshAddonStatus()
    end
end

function DataAccess:Initialize()
    qvCache = {}
    bagCounts, storageCounts = nil, nil
    if not storageWatchRegistered then
        storageWatchRegistered = true
        OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", OnStorageReady)
    end
    if not tradeskillsWatchRegistered then
        tradeskillsWatchRegistered = true
        OneWoW:RegisterDataReadyWatcher(OneWoW:ResolveCatalogPack("tradeskills"), OnTradeskillsReady)
    end
end

function DataAccess:HasAltData()
    return OneWoW_AltTracker_Storage_API ~= nil
end

function DataAccess:HasRecipeData()
    return OneWoW:IsCatalogPackAvailable("tradeskills")
end

-- Live bags can change without the optional Storage unit. Its saved copy
-- of this character's bags must never be added to the live counts.
function DataAccess:InvalidateBags()
    bagCounts = nil
end

---@return table<number, number>
local function IndexBags()
    local counts = {}
    for bagID = 0, 5 do
        for slotID = 1, C_Container.GetContainerNumSlots(bagID) do
            local info = C_Container.GetContainerItemInfo(bagID, slotID)
            if info and info.itemID then
                counts[info.itemID] = (counts[info.itemID] or 0) + (info.stackCount or 1)
            end
        end
    end
    return counts
end

---@param containers table|nil
---@return table<number, number>
local function IndexContainers(containers)
    local counts = {}
    for _, container in pairs(containers or {}) do
        for _, slot in pairs(container.slots or container.items or {}) do
            local id = slot.itemID
            if id then
                counts[id] = (counts[id] or 0) + (slot.stackCount or slot.count or 1)
            end
        end
    end
    return counts
end

---@param char table|nil
---@return table<number, number>
local function IndexPersonalBank(char)
    local bank = char and (char.personalBank or char.bankData)
    return IndexContainers(bank and bank.tabs)
end

-- Only index other characters and guilds when a list includes them.
---@param api table
---@param storage table
local function IndexAlts(api, storage)
    storage.characters, storage.guilds = {}, {}
    for key, char in pairs(api.GetCharacters()) do
        if key ~= storage.currentChar then
            tinsert(storage.characters, {
                name = key:match("([^%-]+)") or key,
                bags = IndexContainers(char.bags or (char.bagData and char.bagData.bags)),
                bank = IndexPersonalBank(char),
            })
        end
    end
    for name, guild in pairs(api.GetGuildBanks() or {}) do
        storage.guilds[name] = IndexContainers(guild.tabs)
    end
end

---@param counts table<number, number>|nil
---@param ids number[]
---@return number
local function CountVariants(counts, ids)
    if not counts then return 0 end
    local total = 0
    for i = 1, #ids do
        total = total + (counts[ids[i]] or 0)
    end
    return total
end

function DataAccess:GetQualityVariants(itemID)
    if qvCache[itemID] then return qvCache[itemID] end
    local variants = { itemID }
    OneWoW:EnsureCatalogPack("tradeskills")
    local tsAPI = OneWoW:GetCatalogPackAPI("tradeskills")
    if tsAPI then
        variants = tsAPI.GetCraftingQualityVariants(itemID)
    end
    qvCache[itemID] = variants
    return variants
end

---@param itemID number
---@param list table|nil
---@return table
function DataAccess:GetItemInventoryData(itemID, list)
    local itemIDs   = self:GetQualityVariants(itemID)
    local searchAlts = list and list.searchAlts or false

    if not bagCounts then bagCounts = IndexBags() end
    local owned     = CountVariants(bagCounts, itemIDs)
    local altOwned  = 0
    local locations = {}

    local currentName = UnitName("player")
    if owned > 0 then
        tinsert(locations, string.format("%s Bags x%d", currentName, owned))
    end

    local api = OneWoW_AltTracker_Storage_API
    if api then
        if not storageCounts then
            local currentChar = OneWoW_GUI:BuildCharKey()
            local warband = api.GetWarbandBank()
            storageCounts = {
                currentChar = currentChar,
                bank = IndexPersonalBank(api.GetCharacters()[currentChar]),
                warband = IndexContainers(warband and warband.tabs),
            }
        end
        local currentBank = CountVariants(storageCounts.bank, itemIDs)
        if currentBank > 0 then
            owned = owned + currentBank
            tinsert(locations, string.format("%s %s x%d", currentName, BANK, currentBank))
        end
        local wbCount = CountVariants(storageCounts.warband, itemIDs)
        if wbCount > 0 then
            owned = owned + wbCount
            tinsert(locations, string.format("%s x%d", ACCOUNT_BANK_PANEL_TITLE, wbCount))
        end
    end

    if searchAlts and api then
        if not storageCounts.characters then IndexAlts(api, storageCounts) end
        for _, char in ipairs(storageCounts.characters) do
            local bagCount = CountVariants(char.bags, itemIDs)
            local bankCount = CountVariants(char.bank, itemIDs)
            altOwned = altOwned + bagCount + bankCount
            if bagCount > 0 then
                tinsert(locations, string.format("%s Bags x%d", char.name, bagCount))
            end
            if bankCount > 0 then
                tinsert(locations, string.format("%s %s x%d", char.name, BANK, bankCount))
            end
        end
        for guildName, counts in pairs(storageCounts.guilds) do
            local cnt = CountVariants(counts, itemIDs)
            if cnt > 0 then
                altOwned = altOwned + cnt
                if guildName == "Guild" then
                    tinsert(locations, string.format("Guild x%d", cnt))
                else
                    tinsert(locations, string.format("Guild<%s> x%d", guildName, cnt))
                end
            end
        end
    end

    return {
        owned     = owned,
        altOwned  = altOwned,
        locations = locations,
    }
end
