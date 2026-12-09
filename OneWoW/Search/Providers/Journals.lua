-- ============================================================================
-- Journal name provider
-- ============================================================================
-- Achievements, toys, pets, spells, and titles from the client journals.
-- The lists are built once, a slice at a time, the first time a name is typed.
-- ============================================================================

local _, ns = ...

local strlower = strlower
local pairs = pairs
local tinsert = tinsert
local C_Timer = C_Timer

local WORD_MIN = 3
local PER_KIND = 8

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

local function AddRecord(kind, id, name, icon, press, tipKind, tipID)
    if type(name) ~= "string" or name == "" then
        return
    end
    local key = kind .. ":" .. tostring(id)
    if seen[key] then
        return
    end
    seen[key] = true
    local index = #records + 1
    records[index] = {
        kind = kind,
        id = id,
        name = name,
        icon = icon,
        press = press,
        tipKind = tipKind,
        tipID = tipID,
    }
    for word in strlower(name):gmatch("[%a%d]+") do
        AddWord(word, index)
    end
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

local function IndexLoaded(shouldYield)
    local cats = GetCategoryList()
    if cats then
        for c = 1, #cats do
            local catID = cats[c]
            local num = GetCategoryNumAchievements(catID) or 0
            for i = 1, num do
                local id, name, _, _, _, _, _, _, _, icon = GetAchievementInfo(catID, i)
                if id and name then
                    local achID = id
                    AddRecord("ach", achID, name, icon, function()
                        AchievementFrame_LoadUI()
                        AchievementFrame_SelectAchievement(achID)
                    end, "achievement", achID)
                end
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end
    end

    local toyCount = C_ToyBox.GetNumToys()
    for i = 1, toyCount do
        local itemID = C_ToyBox.GetToyFromIndex(i)
        if itemID and itemID > 0 then
            local _, name, icon = C_ToyBox.GetToyInfo(itemID)
            local toyID = itemID
            AddRecord("toy", toyID, name, icon, function()
                if C_ToyBox.IsToyUsable(toyID) and not OneWoW.Restriction.IsProtectedActionBlocked() then
                    UseToy(toyID)
                    return
                end
                CollectionsJournal_LoadUI()
                SetCollectionsJournalShown(true, COLLECTIONS_JOURNAL_TAB_INDEX_TOYS)
            end, "item", toyID)
        end
        ns.ChunkedJob.YieldIfNeeded(shouldYield)
    end

    local petCount = C_PetJournal.GetNumPets()
    for i = 1, petCount do
        local petID, speciesID, _, _, _, _, _, name, icon = C_PetJournal.GetPetInfoByIndex(i)
        if name and name ~= "" and (petID or speciesID) then
            local guid = petID
            local key = guid or speciesID
            AddRecord("pet", key, name, icon, function()
                if guid and C_PetJournal.PetIsSummonable(guid) and not OneWoW.Restriction.IsProtectedActionBlocked() then
                    if C_PetJournal.GetSummonedPetGUID() == guid then
                        C_PetJournal.DismissSummonedPet()
                    else
                        C_PetJournal.SummonPetByGUID(guid)
                    end
                    return
                end
                CollectionsJournal_LoadUI()
                SetCollectionsJournalShown(true, COLLECTIONS_JOURNAL_TAB_INDEX_PETS)
            end, speciesID and "battlepet" or nil, speciesID)
        end
        ns.ChunkedJob.YieldIfNeeded(shouldYield)
    end

    local bank = Enum.SpellBookSpellBank.Player
    local lines = C_SpellBook.GetNumSpellBookSkillLines()
    for line = 1, lines do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        if info and not info.shouldHide and info.numSpellBookItems and info.numSpellBookItems > 0 then
            for n = 1, info.numSpellBookItems do
                local slot = info.itemIndexOffset + n
                local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
                if item and item.name and item.name ~= "" and item.spellID then
                    local spellID = item.spellID
                    AddRecord("spell", spellID, item.name, item.iconID, function()
                        PlayerSpellsUtil.ToggleSpellBookFrame()
                    end, "spell", spellID)
                end
                ns.ChunkedJob.YieldIfNeeded(shouldYield)
            end
        end
    end

    local titleCount = GetNumTitles()
    for i = 1, titleCount do
        local name = GetTitleName(i)
        if name and name ~= "" then
            local titleID = i
            AddRecord("title", titleID, name, nil, function()
                if not IsTitleKnown(titleID) or OneWoW.Restriction.IsProtectedActionBlocked() then
                    return
                end
                if GetCurrentTitle() == titleID then
                    SetCurrentTitle(-1)
                else
                    SetCurrentTitle(titleID)
                end
            end)
        end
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

local DESC = {
    ach = "SEARCH_LINE_ACHIEVEMENT",
    toy = "SEARCH_LINE_TOY",
    pet = "SEARCH_LINE_PET",
    spell = "SEARCH_LINE_SPELL",
    title = "SEARCH_LINE_TITLE",
}

local HINT = {
    ach = "SEARCH_HINT_ACHIEVEMENT",
    spell = "SEARCH_HINT_SPELL",
}

ns.SearchRegistry:RegisterProvider({
    id = "journals",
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
            return nil
        end
        local hits = {}
        local n = #ids
        if n > PER_KIND * 4 then
            n = PER_KIND * 4
        end
        for i = 1, n do
            local rec = records[ids[i]]
            if rec then
                local press = rec.press
                local hintKey = HINT[rec.kind]
                if rec.kind == "toy" then
                    if C_ToyBox.IsToyUsable(rec.id) and not OneWoW.Restriction.IsProtectedActionBlocked() then
                        hintKey = "SEARCH_HINT_USE"
                    else
                        hintKey = "SEARCH_HINT_TOYBOX"
                    end
                elseif rec.kind == "pet" then
                    if type(rec.id) == "string" and C_PetJournal.PetIsSummonable(rec.id) and not OneWoW.Restriction.IsProtectedActionBlocked() then
                        hintKey = "SEARCH_HINT_MOUNT"
                    else
                        hintKey = "SEARCH_HINT_PETS"
                    end
                elseif rec.kind == "title" then
                    if IsTitleKnown(rec.id) and not OneWoW.Restriction.IsProtectedActionBlocked() then
                        hintKey = "SEARCH_HINT_TITLE"
                    else
                        press = nil
                    end
                end
                local control = nil
                if press then
                    control = { kind = "press", press = press }
                end
                tinsert(hits, {
                    entry = {
                        id = rec.kind .. ":" .. tostring(rec.id),
                        hintKey = hintKey,
                        control = control,
                        tipKind = rec.tipKind,
                        tipID = rec.tipID,
                    },
                    score = 100,
                    installed = true,
                    path = rec.name,
                    title = rec.name,
                    desc = ns.L[DESC[rec.kind]],
                    icon = rec.icon,
                })
            end
        end
        return hits
    end,
})
