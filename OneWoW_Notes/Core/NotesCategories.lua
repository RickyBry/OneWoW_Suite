local _, ns = ...
local L = ns.L

local tinsert, sort = tinsert, sort

local NotesCategories = {}
ns.NotesCategories = NotesCategories

local CATEGORY_LABEL_KEYS = {
    ["General"] = "CAT_GENERAL",
    ["Personal"] = "CAT_PERSONAL",
    ["Guild"] = "CAT_GUILD",
    ["Raid"] = "CAT_RAID",
    ["Dungeon"] = "CAT_DUNGEON",
    ["Quest"] = "CAT_QUEST",
    ["Achievement"] = "CAT_ACHIEVEMENT",
    ["Profession"] = "CAT_PROFESSION",
    ["Gold Making"] = "CAT_GOLD_MAKING",
    ["PvP"] = "CAT_PVP",
    ["Shopping List"] = "CAT_SHOPPING_LIST",
    ["Farming"] = "CAT_FARMING",
    ["Friend"] = "CAT_FRIEND",
    ["Guild Member"] = "CAT_GUILD_MEMBER",
    ["Acquaintance"] = "CAT_ACQUAINTANCE",
    ["Trader"] = "CAT_TRADER",
    ["Blacklist"] = "CAT_BLACKLIST",
    ["Interesting"] = "CAT_INTERESTING",
    ["Officer"] = "CAT_OFFICER",
    ["Crafter"] = "CAT_CRAFTER",
    ["Helper"] = "CAT_HELPER",
    ["Auctioneers"] = "CAT_AUCTIONEERS",
    ["Bosses"] = "CAT_BOSSES",
    ["Event NPCs"] = "CAT_EVENT_NPCS",
    ["Flight Masters"] = "CAT_FLIGHT_MASTERS",
    ["Pet Trainers"] = "CAT_PET_TRAINERS",
    ["Portals"] = "CAT_PORTALS",
    ["Profession NPCs"] = "CAT_PROFESSION_NPCS",
    ["PvP Vendors"] = "CAT_PVP_VENDORS",
    ["Quartermaster"] = "CAT_QUARTERMASTER",
    ["Quest Givers"] = "CAT_QUEST_GIVERS",
    ["Rare Elites"] = "CAT_RARE_ELITES",
    ["Repair"] = "CAT_REPAIR",
    ["Trainers"] = "CAT_TRAINERS",
    ["Transmog"] = "CAT_TRANSMOG",
    ["Vendors"] = "CAT_VENDORS",
    ["Rare"] = "CAT_RARE",
    ["Treasure"] = "CAT_TREASURE",
    ["Event"] = "CAT_EVENT",
    ["Crafting"] = "CAT_CRAFTING",
    ["Want List"] = "CAT_WANT_LIST",
    ["Delete List"] = "CAT_DELETE_LIST",
    ["Other"] = "CAT_OTHER",
}

function ns.CategoryLabel(name)
    if not name or name == "" then
        name = "General"
    end
    local key = CATEGORY_LABEL_KEYS[name]
    if key then
        return L[key]
    end
    return name
end

local BUILT_IN_CATEGORIES = {
    "General",
    "Personal",
    "Guild",
    "Raid",
    "Dungeon",
    "Quest",
    "Achievement",
    "Profession",
    "Gold Making",
    "PvP",
    "Shopping List",
    "Farming"
}

function NotesCategories:GetCategories()
    local allCategories = {}

    for _, category in ipairs(BUILT_IN_CATEGORIES) do
        tinsert(allCategories, category)
    end

    for _, customCategory in ipairs(ns.db.global.notesCustomCategories) do
        tinsert(allCategories, customCategory)
    end

    sort(allCategories)
    return allCategories
end

function NotesCategories:GetCustomCategories()
    return ns.db.global.notesCustomCategories
end

function NotesCategories:IsBuiltInCategory(categoryName)
    for _, builtin in ipairs(BUILT_IN_CATEGORIES) do
        if builtin == categoryName then
            return true
        end
    end
    return false
end

function NotesCategories:AddCustomCategory(categoryName)
    if not categoryName or categoryName == "" then
        return false, L["NOTES_CATEGORY_EMPTY"]
    end

    local allCategories = self:GetCategories()
    for _, existing in ipairs(allCategories) do
        if existing:lower() == categoryName:lower() then
            return false, L["NOTES_CATEGORY_EXISTS"]
        end
    end

    tinsert(ns.db.global.notesCustomCategories, categoryName)
    return true
end

function NotesCategories:RemoveCustomCategory(categoryName)
    if not categoryName or categoryName == "" then
        return false, L["NOTES_CATEGORY_EMPTY"]
    end

    if self:IsBuiltInCategory(categoryName) then
        return false, L["NOTES_CATEGORY_BUILTIN"]
    end

    local addon = ns
    for i = #addon.db.global.notesCustomCategories, 1, -1 do
        if addon.db.global.notesCustomCategories[i] == categoryName then
            table.remove(addon.db.global.notesCustomCategories, i)
            return true
        end
    end

    return false, L["NOTES_CATEGORY_NOT_IN_CUSTOM"]
end
