-- ============================================================================
-- Mount provider
-- ============================================================================
-- Collected mounts are a short live list, so a name searches them directly.
-- The word mount lists mounts you own. A name finds that mount even if you
-- do not own it. Click summons through the journal button's call.
-- ============================================================================

local _, ns = ...

local strlower, strfind = strlower, strfind
local tinsert, wipe = tinsert, wipe

local TRIGGER = { mount = true, mounts = true }

local cache

local function NameMatches(nameLower, tokens)
    for i = 1, #tokens do
        if not strfind(nameLower, tokens[i], 1, true) then
            return false
        end
    end
    return true
end

local function EnsureCache()
    if cache then
        return cache
    end
    cache = {}
    local ids = C_MountJournal.GetMountIDs()
    for i = 1, #ids do
        local name, _, icon, _, _, _, isFavorite, _, _, shouldHide, isCollected, mountID =
            C_MountJournal.GetMountInfoByID(ids[i])
        if name and mountID and not shouldHide then
            tinsert(cache, {
                id = mountID,
                name = name,
                nameLower = strlower(name),
                icon = icon,
                isFavorite = isFavorite,
                isCollected = isCollected,
            })
        end
    end
    return cache
end

local function SourceFor(rec)
    if rec.sourceFetched then
        return rec.source
    end
    local _, _, source = C_MountJournal.GetMountInfoExtraByID(rec.id)
    rec.source = source
    rec.sourceFetched = true
    return source
end

local watcher = CreateFrame("Frame")
watcher:RegisterEvent("NEW_MOUNT_ADDED")
watcher:SetScript("OnEvent", function()
    if cache then
        wipe(cache)
    end
    cache = nil
end)

ns.SearchRegistry:RegisterProvider({
    id = "mounts",
    games = { "retail", "forever" },
    always = true,
    words = { "mount", "mounts" },
    rows = function(_, content)
        local filter = {}
        for i = 1, #content do
            if not TRIGGER[content[i]] then
                tinsert(filter, content[i])
            end
        end
        local named = #filter > 0
        local list = EnsureCache()
        local hits = {}
        for i = 1, #list do
            local rec = list[i]
            local show = false
            if named then
                show = NameMatches(rec.nameLower, filter)
            else
                show = rec.isCollected
            end
            if show then
                local id = rec.id
                local collected = rec.isCollected
                local score = 90
                if collected and rec.isFavorite then
                    score = named and 140 or 115
                elseif collected then
                    score = named and 125 or 100
                end
                local _, spellID = C_MountJournal.GetMountInfoByID(id)
                local entry = {
                    id = "mount:" .. id,
                    tipKind = spellID and "spell" or nil,
                    tipID = spellID,
                    owned = collected,
                }
                local function OpenMountJournal()
                    CollectionsJournal_LoadUI()
                    SetCollectionsJournalShown(true, COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS)
                end
                if collected and not OneWoW.Restriction.IsProtectedActionBlocked() then
                    entry.hintKey = "SEARCH_HINT_MOUNT"
                    entry.control = {
                        kind = "press",
                        press = function()
                            if OneWoW.Restriction.IsProtectedActionBlocked() then
                                OpenMountJournal()
                                return
                            end
                            local _, _, _, isActive = C_MountJournal.GetMountInfoByID(id)
                            if isActive then
                                C_MountJournal.Dismiss()
                            else
                                C_MountJournal.SummonByID(id)
                            end
                        end,
                    }
                else
                    entry.hintKey = "SEARCH_HINT_MOUNTS"
                    entry.control = {
                        kind = "press",
                        press = OpenMountJournal,
                    }
                end
                tinsert(hits, {
                    entry = entry,
                    score = score,
                    installed = true,
                    path = rec.name,
                    title = rec.name,
                    desc = SourceFor(rec),
                    icon = rec.icon,
                })
            end
        end
        return hits
    end,
})
