local _, ns = ...

local ipairs = ipairs

-- ============================================================================
-- Snapshot
-- ============================================================================
-- Read-only inventory snapshot for Bags Explorer. Storage remains the only
-- save; this module only reshapes stored bags, banks, warband, and guild
-- records into one group list. Empty slots are reconstructed from
-- numSlots / totalSlots so Explorer can draw empty buttons.
-- ============================================================================

ns.Snapshot = {}
local Snapshot = ns.Snapshot

local tinsert = tinsert

local function AddGroup(groups, id, name, icon, numSlots, slots)
    tinsert(groups, {
        id = id,
        name = name,
        icon = icon,
        numSlots = numSlots or 0,
        slots = slots or {},
    })
end

--- Build a read-only inventory snapshot from stored Storage records.
---@param opts table { container, charKey, guildName }
---@return table|nil snapshot
function Snapshot:Build(opts)
    if not opts or not opts.container then return nil end

    local db = OneWoW_AltTracker_Storage_DB
    local container = opts.container
    local snapshot = {
        container = container,
        charKey = opts.charKey,
        guildName = opts.guildName,
        lastUpdate = 0,
        money = nil,
        groups = {},
    }

    if container == "bags" then
        local charData = opts.charKey and db.characters[opts.charKey]
        local bags = charData and charData.bags
        snapshot.lastUpdate = (charData and charData.bagsLastUpdate) or 0
        if bags then
            local BagTypes = OneWoW.Inventory.BagTypes
            for _, bagID in ipairs(BagTypes:GetPlayerBagIDs()) do
                local bagData = bags[bagID]
                if bagData then
                    AddGroup(snapshot.groups, bagID, bagData.name, bagData.icon, bagData.numSlots, bagData.slots)
                end
            end
        end
        return snapshot
    end

    if container == "personal" then
        local charData = opts.charKey and db.characters[opts.charKey]
        local bank = charData and charData.personalBank
        snapshot.lastUpdate = (charData and charData.personalBankLastUpdate) or 0
        if bank and bank.tabs then
            for tabIndex, tabData in ipairs(bank.tabs) do
                AddGroup(snapshot.groups, tabIndex, tabData.name, tabData.icon, tabData.totalSlots, tabData.items)
            end
        end
        return snapshot
    end

    if container == "warband" then
        local bank = db.warbandBank
        if bank then
            snapshot.lastUpdate = bank.lastUpdateTime or 0
            snapshot.money = bank.money or 0
            if bank.tabs then
                for tabIndex = 1, 5 do
                    local tabData = bank.tabs[tabIndex]
                    if tabData and (tabData.totalSlots or 0) > 0 then
                        AddGroup(snapshot.groups, tabIndex, tabData.name, tabData.icon, tabData.totalSlots, tabData.items)
                    end
                end
            end
        end
        return snapshot
    end

    if container == "guild" then
        local guildName = opts.guildName
        local bank = guildName and db.guildBanks and db.guildBanks[guildName]
        if bank then
            snapshot.lastUpdate = bank.lastUpdateTime or 0
            snapshot.money = bank.money or 0
            snapshot.guildName = bank.guildName or guildName
            if bank.tabs then
                for tabID = 1, 8 do
                    local tabData = bank.tabs[tabID]
                    if tabData then
                        AddGroup(snapshot.groups, tabID, tabData.name, tabData.icon, 98, tabData.slots)
                    end
                end
            end
        end
        return snapshot
    end

    return nil
end
