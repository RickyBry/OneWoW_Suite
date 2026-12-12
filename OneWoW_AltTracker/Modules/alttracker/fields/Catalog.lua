-- Field catalog for AltTracker columns. Tabs ask here for a cell.
-- Stores stay the record. This file is the list and the call.
local _, ns = ...

local L = ns.L

local Fields = {
    byId = {},
    order = {},
    categories = {
        { id = "character",   label = function() return CHARACTER end },
        { id = "progress",    label = function() return L["PROGRESS"] end },
        { id = "equipment",   label = function() return L["SUBTAB_EQUIPMENT"] end },
        { id = "professions", label = function() return L["SUBTAB_PROFESSIONS"] end },
        { id = "lockouts",    label = function() return L["LOCKOUTS"] end },
    },
}

local DEFAULT_SUMMARY = {
    "star", "faction", "mail", "name", "server", "level", "class", "spec",
    "guild", "rank", "rested", "itemLevel", "bags", "money", "hearth", "lastSeen",
}

local function Runs(games)
    if type(games) ~= "table" then
        return true
    end
    local flavor = ns.Flavor
    for i = 1, #games do
        if games[i] == flavor then
            return true
        end
    end
    return false
end

local function View()
    local global = ns.db and ns.db.global
    local view = global and global.fieldView
    if type(view) ~= "table" then
        view = { nameStyle = "name", nameClassColor = true }
        if global then
            global.fieldView = view
        end
    end
    if view.nameStyle ~= "name" and view.nameStyle ~= "nameServer"
        and view.nameStyle ~= "serverName" and view.nameStyle ~= "nameSmall" then
        view.nameStyle = "name"
    end
    if view.nameClassColor == nil then
        view.nameClassColor = true
    end
    return view
end

function Fields:Character(charKey, charData)
    if charData then
        return charData
    end
    if OneWoW_AltTracker_Character_API and charKey then
        return OneWoW_AltTracker_Character_API.GetCharacterData(charKey)
    end
end

function Fields:Endgame(charKey)
    local api = OneWoW_AltTracker_Endgame_API
    if api and api.GetCharacterData and charKey then
        return api.GetCharacterData(charKey)
    end
end

function Fields:Professions(charKey)
    local api = OneWoW_AltTracker_Professions_API
    if api and api.GetCharacterData and charKey then
        return api.GetCharacterData(charKey)
    end
end

function Fields:Register(def)
    self.byId[def.id] = def
    self.order[#self.order + 1] = def.id
end

function Fields:Get(id)
    return self.byId[id]
end

function Fields:Runs(def)
    return def and Runs(def.games)
end

function Fields:MenuLabel(id)
    local def = self.byId[id]
    if def and def.menuLabel then
        if type(def.menuLabel) == "function" then
            return def.menuLabel()
        end
        return def.menuLabel
    end
    return self:Label(id)
end

function Fields:Label(id)
    local def = self.byId[id]
    if not def then
        return id
    end
    if type(def.label) == "function" then
        return def.label()
    end
    return def.label or id
end

function Fields:Text(id, charKey, charData)
    local def = self.byId[id]
    if not def or not def.text then
        return ""
    end
    charData = self:Character(charKey, charData)
    local text = def.text(charKey, charData)
    if text == nil or text == "" then
        return "-"
    end
    return text
end

function Fields:SortValue(id, charKey, charData)
    local def = self.byId[id]
    charData = self:Character(charKey, charData)
    if def and def.sort then
        return def.sort(charKey, charData)
    end
    return self:Text(id, charKey, charData)
end

function Fields:Categories()
    return self.categories
end

-- Summary picker order. Combined profession skill and the lockout count are
-- listed with the split columns.
local PICKER_ORDER = {
    server = 20, level = 30, itemLevel = 40, rating = 50, bestTime = 60, keystone = 70,
    mail = 80, faction = 90, durability = 100, class = 110, race = 120, rested = 130,
    bags = 140, money = 150, lastSeen = 160, enchants = 170, gems = 180, tierSet = 190,
    str = 200, agi = 210, int = 220, armor = 230, ap = 240, crit = 250, haste = 260,
    mastery = 270, vers = 280, primary1name = 290, primary2name = 300, primary1lvl = 310,
    primary2lvl = 320, conc1 = 330, conc2 = 340, cooking = 350, fishing = 360,
    archeology = 370, gear = 380, lockout1 = 390, lockout2 = 400, lockout3 = 410,
    lockout4 = 420, expires = 430,
    spec = 500, guild = 510, rank = 520, hearth = 530, star = 540, sta = 550,
    vaultRaid = 560, vaultDungeon = 570, vaultWorld = 580, worldBoss = 590,
}

local PICKER_SKIP = {
    name = true,
}

function Fields:InCategory(catId)
    local list = {}
    for i = 1, #self.order do
        local def = self.byId[self.order[i]]
        if def.category == catId and Runs(def.games) and not PICKER_SKIP[def.id] then
            list[#list + 1] = def
        end
    end
    sort(list, function(a, b)
        local ao = PICKER_ORDER[a.id] or 1000
        local bo = PICKER_ORDER[b.id] or 1000
        if ao == bo then
            return a.id < b.id
        end
        return ao < bo
    end)
    return list
end

function Fields:NameStyle()
    return View().nameStyle
end

function Fields:SetNameStyle(style)
    View().nameStyle = style
end

function Fields:NameUsesClassColor()
    return View().nameClassColor ~= false
end

function Fields:SetNameClassColor(on)
    View().nameClassColor = on and true or false
end

local function CopyIds(src)
    local out = {}
    for i = 1, #src do
        out[i] = src[i]
    end
    return out
end

function Fields:DefaultSummaryIds()
    return CopyIds(DEFAULT_SUMMARY)
end

function Fields:SummaryIds()
    local saved = ns.db and ns.db.global and ns.db.global.summaryColumns
    local ids
    if type(saved) == "table" and #saved > 0 then
        ids = CopyIds(saved)
    else
        ids = CopyIds(DEFAULT_SUMMARY)
    end
    local hasName = false
    local kept = {}
    for i = 1, #ids do
        local id = ids[i]
        local def = self.byId[id]
        if id ~= "expand" and def and Runs(def.games) then
            kept[#kept + 1] = id
            if id == "name" then
                hasName = true
            end
        end
    end
    if not hasName then
        local at = 1
        for i = 1, #kept do
            local def = self.byId[kept[i]]
            if def and def.align == "icon" then
                at = i + 1
            end
        end
        table.insert(kept, at, "name")
    end
    return kept
end

function Fields:SetSummaryIds(ids)
    local copy = {}
    for i = 1, #ids do
        copy[i] = ids[i]
    end
    ns.db.global.summaryColumns = copy
end

function Fields:ColumnDef(id)
    if id == "expand" then
        return {
            key = "expand",
            label = "",
            width = 25,
            fixed = true,
            align = "icon",
            sortable = false,
            ttTitle = L["TT_COL_EXPAND"],
            ttDesc = L["TT_COL_EXPAND_DESC"],
        }
    end
    local def = self.byId[id]
    local label = self:Label(id)
    if id == "name" and self:NameStyle() == "nameSmall" then
        label = L["COL_NAME_SMALL"]
    end
    local tip = label
    if def and def.tip then
        tip = type(def.tip) == "function" and def.tip() or def.tip
    end
    return {
        key = id,
        label = def and def.align == "icon" and "" or label,
        width = (def and def.width) or 80,
        minWidth = (def and def.minWidth) or (def and def.width) or 40,
        fixed = def and def.fixed or false,
        align = (def and def.align) or "left",
        sortable = not (def and def.sortable == false),
        ttTitle = label,
        ttDesc = tip,
        dungData = def and def.dungData,
        raidData = def and def.raidData,
        currencyData = def and def.currencyData,
    }
end

function Fields:SummaryColumnDefs()
    local cols = { self:ColumnDef("expand") }
    local ids = self:SummaryIds()
    for i = 1, #ids do
        cols[#cols + 1] = self:ColumnDef(ids[i])
    end
    return cols
end

function Fields.ProfessionSkill(profData)
    if not profData or not profData.name then
        return 0, 0
    end
    local totalCurrent = profData.currentSkill or 0
    local totalMax = profData.maxSkill or 0
    if profData.expansions and #profData.expansions > 0 then
        totalCurrent = 0
        totalMax = 0
        for _, exp in ipairs(profData.expansions) do
            totalCurrent = totalCurrent + (exp.currentSkill or 0)
            totalMax = totalMax + (exp.maxSkill or 0)
        end
    end
    return totalCurrent, totalMax
end

ns.Fields = Fields
