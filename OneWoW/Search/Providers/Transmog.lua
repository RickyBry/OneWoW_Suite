-- ============================================================================
-- Transmog appearance provider
-- ============================================================================
-- Appearance names from the wardrobe. The list is built once, a slice at a
-- time, with collected and uncollected filters both on. Click opens that
-- appearance in the Collections journal.
-- ============================================================================

local _, ns = ...

local strlower, strfind = strlower, strfind
local tinsert = tinsert
local sort = sort
local C_Timer = C_Timer

local WORD_MIN = 2
local CAP = 12

local records = {}
local words = {}
local seen = {}
local indexJob
local started = false

local function AddWord(word, index)
    if #word < WORD_MIN then
        return
    end
    local list = words[word]
    if not list then
        list = {}
        words[word] = list
    end
    tinsert(list, index)
end

local function AddRecord(sourceID, name, icon, itemID)
    if type(name) ~= "string" or name == "" or seen[sourceID] then
        return
    end
    seen[sourceID] = true
    local index = #records + 1
    records[index] = {
        id = sourceID,
        name = name,
        nameLower = strlower(name),
        icon = icon,
        itemID = itemID,
    }
    for word in strlower(name):gmatch("[%a%d]+") do
        AddWord(word, index)
    end
end

local function AppearanceCategories()
    local cats = {}
    local seenCat = {}
    for _, value in pairs(Enum.TransmogCollectionType) do
        if type(value) == "number" and value ~= Enum.TransmogCollectionType.None and not seenCat[value] then
            seenCat[value] = true
            tinsert(cats, value)
        end
    end
    sort(cats)
    return cats
end

local function WithAppearanceFiltersAll(fn)
    local collected = C_TransmogCollection.GetCollectedShown()
    local uncollected = C_TransmogCollection.GetUncollectedShown()
    C_TransmogCollection.SetCollectedShown(true)
    C_TransmogCollection.SetUncollectedShown(true)
    C_TransmogCollection.ClearSearch(Enum.TransmogSearchType.Items)
    fn()
    C_TransmogCollection.SetCollectedShown(collected)
    C_TransmogCollection.SetUncollectedShown(uncollected)
end

local function IndexLoaded(shouldYield)
    local cats = AppearanceCategories()
    for c = 1, #cats do
        WithAppearanceFiltersAll(function()
            local appearances = C_TransmogCollection.GetCategoryAppearances(cats[c])
            if not appearances then
                return
            end
            for i = 1, #appearances do
                local visual = appearances[i]
                if visual and not visual.isHideVisual then
                    local sources = C_TransmogCollection.GetAllAppearanceSources(visual.visualID)
                    local sourceID = sources and sources[1]
                    if sourceID then
                        local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID)
                        local appearanceInfo = C_TransmogCollection.GetAppearanceSourceInfo(sourceID)
                        local name = sourceInfo and sourceInfo.name
                        local icon = appearanceInfo and appearanceInfo.icon
                        local itemID = sourceInfo and sourceInfo.itemID
                            or C_TransmogCollection.GetSourceItemID(sourceID)
                        if (not name or not icon) and itemID then
                            name = name or C_Item.GetItemNameByID(itemID)
                            icon = icon or C_Item.GetItemIconByID(itemID)
                        end
                        AddRecord(sourceID, name, icon, itemID)
                    end
                end
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end)
        ns.ChunkedJob.YieldIfNeeded(shouldYield)
    end
end

local function EnsureIndex()
    if started then
        return
    end
    started = true
    indexJob = ns.ChunkedJob.Start({
        budgetMs = 6,
        run = IndexLoaded,
        onComplete = function()
            indexJob = nil
            C_Timer.After(0, function()
                ns.Search:RefreshQuery()
            end)
        end,
        onCancel = function()
            indexJob = nil
        end,
    })
end

local function IdsFor(tokens)
    local first = words[tokens[1]]
    if not first then
        return nil
    end
    if #tokens == 1 then
        return first
    end
    local set = {}
    for i = 1, #first do
        set[first[i]] = true
    end
    for t = 2, #tokens do
        local list = words[tokens[t]]
        if not list then
            return nil
        end
        local nextSet = {}
        for i = 1, #list do
            local index = list[i]
            if set[index] then
                nextSet[index] = true
            end
        end
        set = nextSet
    end
    local out = {}
    for index in pairs(set) do
        tinsert(out, index)
    end
    return out
end

local function OpenAppearance(sourceID)
    CollectionsJournal_LoadUI()
    TransmogUtil.OpenCollectionToItem(sourceID)
end

ns.SearchRegistry:RegisterProvider({
    id = "transmog",
    games = { "retail", "forever" },
    always = true,
    rows = function(_, content)
        local tokens = {}
        for i = 1, #content do
            local tok = content[i]
            if #tok >= WORD_MIN then
                tinsert(tokens, tok)
            end
        end
        if #tokens == 0 then
            return nil
        end
        EnsureIndex()
        local ids = IdsFor(tokens)
        if not ids then
            -- Word index misses substrings that are not a full word. Fall back
            -- to a short scan of names already indexed.
            ids = {}
            for i = 1, #records do
                local rec = records[i]
                local ok = true
                for t = 1, #tokens do
                    if not strfind(rec.nameLower, tokens[t], 1, true) then
                        ok = false
                        break
                    end
                end
                if ok then
                    tinsert(ids, i)
                    if #ids >= CAP then
                        break
                    end
                end
            end
            if #ids == 0 then
                return nil
            end
        end
        local hits = {}
        local n = #ids
        if n > CAP then
            n = CAP
        end
        for i = 1, n do
            local rec = records[ids[i]]
            if rec then
                local sourceID = rec.id
                local itemID = rec.itemID
                local collected = false
                local sourceInfo = C_TransmogCollection.GetSourceInfo(sourceID)
                if sourceInfo then
                    collected = sourceInfo.isCollected and true or false
                end
                tinsert(hits, {
                    entry = {
                        id = "tmog:" .. sourceID,
                        tipKind = itemID and "item" or nil,
                        tipID = itemID,
                        owned = collected,
                        hintKey = "SEARCH_HINT_TRANSMOG",
                        control = {
                            kind = "press",
                            press = function()
                                OpenAppearance(sourceID)
                            end,
                        },
                    },
                    score = 101,
                    installed = true,
                    path = rec.name,
                    title = rec.name,
                    desc = ns.L["SEARCH_LINE_TRANSMOG"],
                    icon = rec.icon,
                })
            end
        end
        return hits
    end,
})
