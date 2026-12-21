-- ============================================================================
-- Catalog name provider
-- ============================================================================
-- A typed name looks up items, NPCs, and quests from Catalog. The word lists
-- are built once from those tables, a slice at a time, and grow as later
-- expansions finish loading. Click opens that Catalog page.
-- ============================================================================

local _, ns = ...

local strlower, format = strlower, format
local pairs = pairs
local tinsert = tinsert
local tconcat = table.concat
local C_Timer = C_Timer

local WORD_MIN = 2
local PER_KIND = 12

local itemWords, npcWords, questWords = {}, {}, {}
local placeWords, encWords, recipeWords = {}, {}, {}
local seenItem, seenNpc, seenQuest = {}, {}, {}
local seenPlace, seenEnc, seenRecipe = {}, {}, {}
local placeMeta, encMeta, recipeItem = {}, {}, {}
local indexJob
local indexAgain = false
local shardsAsked = false
local refreshQueued = false
local dirtyItems, dirtyNpcs, dirtyQuests = true, true, true
local dirtyPlaces, dirtyRecipes = true, false
local recipesArmed = false
local SKIP_WORD = { ["the"] = true, ["and"] = true, ["for"] = true }

local function AddWord(bucket, word, id)
    if #word < WORD_MIN or SKIP_WORD[word] then
        return
    end
    local list = bucket[word]
    if not list then
        list = {}
        bucket[word] = list
    end
    tinsert(list, id)
end

local function IndexName(bucket, seen, id, name)
    if not id or seen[id] or type(name) ~= "string" or name == "" then
        return
    end
    seen[id] = true
    for word in strlower(name):gmatch("[%a%d]+") do
        AddWord(bucket, word, id)
    end
end

local function ScheduleRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.4, function()
        refreshQueued = false
        ns.Search:RefreshQuery()
    end)
end

local function IndexPlaces(shouldYield)
    local zones = OneWoW_CatDB_ZoneDB_API
    if not zones then
        return
    end
    dirtyPlaces = false
    local places = zones.GetSortedInstances(nil, "")
    for i = 1, #places do
        local inst = places[i]
        local key = inst.placeKey
        if key then
            IndexName(placeWords, seenPlace, key, inst.name)
            if not placeMeta[key] then
                placeMeta[key] = {
                    instanceID = inst.instanceID,
                    name = inst.name,
                    expansionName = inst.expansionName,
                }
            end
            local eids = inst.encounterIDs
            if eids then
                for e = 1, #eids do
                    local encID = eids[e]
                    local enc = zones.GetEncounter(encID)
                    if enc and enc.name then
                        IndexName(encWords, seenEnc, encID, enc.name)
                        if not encMeta[encID] then
                            encMeta[encID] = {
                                placeKey = key,
                                instanceID = inst.instanceID,
                                placeName = inst.name,
                            }
                        end
                    end
                    ns.ChunkedJob.YieldIfNeeded(shouldYield)
                end
            end
        end
        ns.ChunkedJob.YieldIfNeeded(shouldYield)
    end
end

local function IndexRecipes(shouldYield)
    local ts = OneWoW_CatDB_TradeSkillDB_API
    if not ts then
        return
    end
    dirtyRecipes = false
    local profs = ts.GetProfessions()
    for p = 1, #profs do
        local recipes = ts.GetRecipesByProfession(profs[p].name, nil, nil)
        for i = 1, #recipes do
            local recipe = recipes[i]
            local name = C_Spell.GetSpellName(recipe.id)
            if not name and recipe.item then
                name = C_Item.GetItemNameByID(recipe.item)
            end
            if name then
                IndexName(recipeWords, seenRecipe, recipe.id, name)
                recipeItem[recipe.id] = recipe.item
            end
            ns.ChunkedJob.YieldIfNeeded(shouldYield)
        end
    end
end

local function IndexLoaded(shouldYield)
    if dirtyItems then
        dirtyItems = false
        local items = OneWoW_CatDB_ItemDB_API
        if items then
            local names = items.GetItemNameIndex()
            for itemID, name in pairs(names) do
                IndexName(itemWords, seenItem, itemID, name)
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end
    end

    if dirtyNpcs then
        dirtyNpcs = false
        local npcs = OneWoW_CatDB_NPCDB_API
        if npcs then
            local all = npcs.GetAllNPCs()
            for npcID, npc in pairs(all) do
                IndexName(npcWords, seenNpc, npcID, npc.name)
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end
    end

    if dirtyQuests then
        dirtyQuests = false
        local quests = OneWoW_CatDB_QuestDBCurrent_API
        if quests then
            local all = quests.GetAllQuests()
            for questID, quest in pairs(all) do
                local name = quest.name
                if name and not quests.IsInternalQuestName(name, questID) then
                    IndexName(questWords, seenQuest, questID, name)
                else
                    seenQuest[questID] = true
                end
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end
    end

    if dirtyPlaces then
        IndexPlaces(shouldYield)
    end
    if dirtyRecipes then
        IndexRecipes(shouldYield)
    end
end

local function IndexMore()
    if indexJob then
        indexAgain = true
        return
    end
    indexJob = ns.ChunkedJob.Start({
        budgetMs = 6,
        run = IndexLoaded,
        onProgress = ScheduleRefresh,
        onComplete = function()
            indexJob = nil
            if indexAgain then
                indexAgain = false
                C_Timer.After(0.4, IndexMore)
            end
            ScheduleRefresh()
        end,
        onCancel = function()
            indexJob = nil
            indexAgain = false
        end,
    })
end

local function MarkDirty(which)
    if which == "items" then
        dirtyItems = true
    elseif which == "npcs" then
        dirtyNpcs = true
    elseif which == "quests" then
        dirtyQuests = true
    elseif which == "places" then
        dirtyPlaces = true
    end
    if indexJob then
        indexAgain = true
        return
    end
    if not MarkDirty.timer then
        MarkDirty.timer = true
        C_Timer.After(0.4, function()
            MarkDirty.timer = false
            IndexMore()
        end)
    end
end

local function EnsureShards()
    if shardsAsked then
        return
    end
    shardsAsked = true
    ns.CatalogData:EnsureRoleShardsForFilter("items", 0, function() MarkDirty("items") end)
    ns.CatalogData:EnsureRoleShardsForFilter("npcs", 0, function() MarkDirty("npcs") end)
    ns.CatalogData:EnsureRoleShardsForFilter("quests", 0, function() MarkDirty("quests") end)
    ns.CatalogData:EnsureRoleShardsForFilter("zones", 0, function() MarkDirty("places") end)
    IndexMore()
end

local function ArmRecipes()
    if recipesArmed or not OneWoW_CatDB_TradeSkillDB_API then
        return
    end
    recipesArmed = true
    dirtyRecipes = true
    MarkDirty("recipes")
end

local function FirstZone(locations)
    if not locations then
        return nil
    end
    for mapID, loc in pairs(locations) do
        if type(loc) == "table" and loc.zone and loc.zone ~= "" then
            return loc.zone
        end
        if type(mapID) == "number" then
            local info = C_Map.GetMapInfo(mapID)
            if info and info.name and info.name ~= "" then
                return info.name
            end
        end
    end
    return nil
end

local function ItemDesc(itemID)
    local lines = {}
    local _, itemType, itemSubType = C_Item.GetItemInfoInstant(itemID)
    if itemSubType and itemSubType ~= "" then
        tinsert(lines, itemSubType)
    elseif itemType and itemType ~= "" then
        tinsert(lines, itemType)
    end
    local ilvl = C_Item.GetDetailedItemLevelInfo(itemID)
    if type(ilvl) == "number" and ilvl > 1 then
        tinsert(lines, format(ns.L["SEARCH_LINE_ILVL"], ilvl))
    end
    local count = C_Item.GetItemCount(itemID, true)
    if type(count) == "number" and count > 0 then
        tinsert(lines, format(ns.L["SEARCH_LINE_COUNT"], count))
    end
    local npcs = OneWoW_CatDB_NPCDB_API
    if npcs then
        local vendors = npcs.GetVendorsByItem(itemID)
        local vendor = vendors and vendors[1]
        if vendor then
            if vendor.name and vendor.name ~= "" then
                tinsert(lines, format(ns.L["SEARCH_LINE_VENDOR"], vendor.name))
            end
            local zone = FirstZone(vendor.locations)
            if zone then
                tinsert(lines, format(ns.L["SEARCH_LINE_ZONE"], zone))
            end
            local stock = vendor.items and vendor.items[itemID]
            if stock and stock.cost and stock.cost > 0 then
                tinsert(lines, format(ns.L["SEARCH_LINE_COST"], OneWoW.Format.FormatGold(stock.cost)))
            end
        end
    end
    if #lines == 0 then
        return nil
    end
    return tconcat(lines, "\n")
end

local function IdsFor(bucket, tokens)
    local first = bucket[tokens[1]]
    if not first then
        return nil
    end
    if #tokens == 1 then
        return first
    end
    local allow = first
    for i = 2, #tokens do
        local list = bucket[tokens[i]]
        if not list then
            return nil
        end
        local set = {}
        for j = 1, #list do
            set[list[j]] = true
        end
        local nextIds = {}
        for j = 1, #allow do
            if set[allow[j]] then
                tinsert(nextIds, allow[j])
            end
        end
        allow = nextIds
    end
    return allow
end

local function Take(ids, limit)
    local out = {}
    if not ids then
        return out
    end
    local n = #ids
    if n > limit then
        n = limit
    end
    for i = 1, n do
        out[i] = ids[i]
    end
    return out
end

local function CatalogTokens(content)
    local tokens = {}
    for i = 1, #content do
        local tok = content[i]
        if #tok >= WORD_MIN and tok ~= "mount" and tok ~= "mounts" then
            tinsert(tokens, tok)
        end
    end
    return tokens
end

ns.SearchRegistry:RegisterProvider({
    id = "catalog",
    games = { "retail", "forever" },
    always = true,
    rows = function(_, content)
        local tokens = CatalogTokens(content)
        if #tokens == 0 then
            return nil
        end
        EnsureShards()
        ArmRecipes()

        local hits = {}
        local items = OneWoW_CatDB_ItemDB_API
        if items then
            local ids = Take(IdsFor(itemWords, tokens), PER_KIND)
            for i = 1, #ids do
                local itemID = ids[i]
                local name = items.GetItemName(itemID)
                if name then
                    local id = itemID
                    local title = name
                    tinsert(hits, {
                        entry = {
                            id = "item:" .. id,
                            tipKind = "item",
                            tipID = id,
                            hintKey = "SEARCH_HINT_CATALOG",
                            control = {
                                kind = "press",
                                press = function()
                                    if OneWoW_Catalog_API then
                                        OneWoW_Catalog_API.OpenItemSearch(id, title)
                                    end
                                end,
                            },
                        },
                        score = 110,
                        installed = true,
                        path = name,
                        title = name,
                        desc = ItemDesc(itemID),
                        icon = C_Item.GetItemIconByID(itemID),
                    })
                end
            end
        end

        local npcs = OneWoW_CatDB_NPCDB_API
        if npcs then
            local ids = Take(IdsFor(npcWords, tokens), PER_KIND)
            for i = 1, #ids do
                local npcID = ids[i]
                local npc = npcs.GetNPC(npcID)
                if npc and npc.name and npc.name ~= "" then
                    local id = npcID
                    local zone = FirstZone(npc.locations)
                    local desc = zone and format(ns.L["SEARCH_LINE_ZONE"], zone) or ns.L["SEARCH_LINE_NPC"]
                    tinsert(hits, {
                        entry = {
                            id = "npc:" .. id,
                            tipKind = "npc",
                            tipID = id,
                            hintKey = "SEARCH_HINT_NPC",
                            control = {
                                kind = "press",
                                press = function()
                                    if OneWoW_Catalog_API then
                                        OneWoW_Catalog_API.OpenToVendor(id, npc)
                                    end
                                end,
                            },
                        },
                        score = 108,
                        installed = true,
                        path = npc.name,
                        title = npc.name,
                        desc = desc,
                    })
                end
            end
        end

        local quests = OneWoW_CatDB_QuestDBCurrent_API
        if quests then
            local ids = Take(IdsFor(questWords, tokens), PER_KIND)
            for i = 1, #ids do
                local questID = ids[i]
                local quest = quests.GetQuest(questID)
                local name = quest and quest.name
                if name and name ~= "" then
                    local id = questID
                    local zone = quest.zoneName
                    local desc = (zone and zone ~= "") and format(ns.L["SEARCH_LINE_ZONE"], zone) or ns.L["SEARCH_LINE_QUEST"]
                    tinsert(hits, {
                        entry = {
                            id = "quest:" .. id,
                            tipKind = "quest",
                            tipID = id,
                            hintKey = "SEARCH_HINT_QUEST",
                            control = {
                                kind = "press",
                                press = function()
                                    if OneWoW_Catalog_API then
                                        OneWoW_Catalog_API.OpenQuest(id)
                                    end
                                end,
                            },
                        },
                        score = 106,
                        installed = true,
                        path = name,
                        title = name,
                        desc = desc,
                    })
                end
            end
        end

        local zones = OneWoW_CatDB_ZoneDB_API
        if zones then
            local ids = Take(IdsFor(placeWords, tokens), PER_KIND)
            for i = 1, #ids do
                local key = ids[i]
                local meta = placeMeta[key]
                local name = meta and meta.name
                if name and name ~= "" then
                    local placeKey = key
                    local spec = { placeKey = placeKey, instanceID = meta.instanceID }
                    local desc = meta.expansionName
                    if desc and desc ~= "" then
                        desc = format(ns.L["SEARCH_LINE_ZONE"], desc)
                    else
                        desc = ns.L["SEARCH_LINE_PLACE"]
                    end
                    tinsert(hits, {
                        entry = {
                            id = "place:" .. placeKey,
                            hintKey = "SEARCH_HINT_ZONE",
                            control = {
                                kind = "press",
                                press = function()
                                    if OneWoW_Catalog_API then
                                        OneWoW_Catalog_API.OpenToInstance(spec)
                                    end
                                end,
                            },
                        },
                        score = 104,
                        installed = true,
                        path = name,
                        title = name,
                        desc = desc,
                    })
                end
            end

            ids = Take(IdsFor(encWords, tokens), PER_KIND)
            for i = 1, #ids do
                local encID = ids[i]
                local enc = zones.GetEncounter(encID)
                local name = enc and enc.name
                local meta = encMeta[encID]
                if name and name ~= "" and meta then
                    local id = encID
                    local spec = {
                        placeKey = meta.placeKey,
                        instanceID = meta.instanceID,
                        encounterID = id,
                    }
                    local desc = meta.placeName
                    if desc and desc ~= "" then
                        desc = format("%s: %s", ns.L["SEARCH_LINE_BOSS"], desc)
                    else
                        desc = ns.L["SEARCH_LINE_BOSS"]
                    end
                    tinsert(hits, {
                        entry = {
                            id = "boss:" .. id,
                            hintKey = "SEARCH_HINT_ZONE",
                            control = {
                                kind = "press",
                                press = function()
                                    if OneWoW_Catalog_API then
                                        OneWoW_Catalog_API.OpenToInstance(spec)
                                    end
                                end,
                            },
                        },
                        score = 103,
                        installed = true,
                        path = name,
                        title = name,
                        desc = desc,
                    })
                end
            end
        end

        local ts = OneWoW_CatDB_TradeSkillDB_API
        if ts then
            local ids = Take(IdsFor(recipeWords, tokens), PER_KIND)
            for i = 1, #ids do
                local recipeID = ids[i]
                local name = C_Spell.GetSpellName(recipeID)
                local itemID = recipeItem[recipeID]
                if not name and itemID then
                    name = C_Item.GetItemNameByID(itemID)
                end
                if name and name ~= "" then
                    local id = recipeID
                    local item = itemID
                    local entry = {
                        id = "recipe:" .. id,
                        tipKind = item and "item" or "spell",
                        tipID = item or id,
                    }
                    if item then
                        entry.hintKey = "SEARCH_HINT_CATALOG"
                        entry.control = {
                            kind = "press",
                            press = function()
                                if OneWoW_Catalog_API then
                                    OneWoW_Catalog_API.OpenItemSearch(item, name)
                                end
                            end,
                        }
                    end
                    tinsert(hits, {
                        entry = entry,
                        score = 102,
                        installed = true,
                        path = name,
                        title = name,
                        desc = ns.L["SEARCH_LINE_RECIPE"],
                        icon = item and C_Item.GetItemIconByID(item) or nil,
                    })
                end
            end
        end

        return hits
    end,
})
