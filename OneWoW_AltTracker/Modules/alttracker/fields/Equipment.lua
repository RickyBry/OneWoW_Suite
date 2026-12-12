-- Equipment fields. Slot scan matches the equipment tab's worn-slot set.
local _, ns = ...

local L = ns.L
local Fields = ns.Fields

local function Slots(charKey, charData)
    local data = Fields:Character(charKey, charData)
    return data and data.equipment
end

local function EachWorn(equipment, fn)
    if type(equipment) ~= "table" then
        return
    end
    for slotId = 1, 19 do
        if slotId ~= 4 and slotId ~= 18 and slotId ~= 19 then
            local item = equipment[slotId]
            if item then
                fn(slotId, item)
            end
        end
    end
end

function Fields.DurabilityPercent(charKey, charData)
    local total, count = 0, 0
    EachWorn(Slots(charKey, charData), function(_, item)
        if item.durability and item.maxDurability and item.maxDurability > 0 then
            total = total + (item.durability / item.maxDurability * 100)
            count = count + 1
        end
    end)
    if count == 0 then
        return 100
    end
    return math.floor(total / count)
end

local function Reg(def)
    def.category = "equipment"
    Fields:Register(def)
end

Reg({
    id = "durability",
    width = 52,
    align = "center",
    label = function() return L["EQUIPMENT_COL_DURABILITY"] end,
    text = function(charKey, charData)
        return tostring(Fields.DurabilityPercent(charKey, charData)) .. "%"
    end,
    sort = function(charKey, charData)
        return Fields.DurabilityPercent(charKey, charData)
    end,
})

Reg({
    id = "enchants",
    width = 56,
    align = "center",
    label = function() return L["EQUIPMENT_COL_ENCHANTS"] end,
    text = function(charKey, charData)
        local data = Fields:Character(charKey, charData)
        local level = (data and data.level) or 0
        local total, missing = 0, 0
        EachWorn(Slots(charKey, charData), function(_, item)
            if level >= 70 and (item.enchantID or item.enchantable) then
                total = total + 1
                if not item.enchantID or item.enchantID == 0 then
                    missing = missing + 1
                end
            end
        end)
        if total == 0 then
            return "-"
        end
        return tostring(total - missing) .. "/" .. tostring(total)
    end,
})

Reg({
    id = "gems",
    width = 56,
    align = "center",
    label = function() return L["EQUIPMENT_COL_GEMS"] end,
    text = function(charKey, charData)
        local total, filled = 0, 0
        EachWorn(Slots(charKey, charData), function(_, item)
            local sockets = item.numSockets or 0
            if sockets > 0 then
                total = total + sockets
                filled = filled + (item.socketsWithGems or 0)
            end
        end)
        if total == 0 then
            return "-"
        end
        return tostring(filled) .. "/" .. tostring(total)
    end,
})

Reg({
    id = "tierSet",
    games = { "retail" },
    width = 48,
    align = "center",
    label = function() return L["EQUIPMENT_COL_TIER_SET"] end,
    text = function(charKey, charData)
        local count = 0
        EachWorn(Slots(charKey, charData), function(_, item)
            if item.setID and item.setID > 0 then
                count = count + 1
            end
        end)
        return tostring(count) .. "/5"
    end,
    sort = function(charKey, charData)
        local text = Fields:Text("tierSet", charKey, charData)
        return tonumber(text:match("^%d+")) or 0
    end,
})

local function Stat(id, label, key, width, percent)
    Reg({
        id = id,
        width = width or 48,
        fixed = true,
        align = "center",
        label = label,
        text = function(charKey, charData)
            local data = Fields:Character(charKey, charData)
            local value = data and data.stats and data.stats[key]
            value = value or 0
            if percent then
                return string.format("%.1f%%", value)
            end
            return tostring(value)
        end,
        sort = function(charKey, charData)
            local data = Fields:Character(charKey, charData)
            return (data and data.stats and data.stats[key]) or 0
        end,
    })
end

Stat("str", function() return STR end, "strength")
Stat("agi", function() return AGI end, "agility")
Stat("sta", function() return STA end, "stamina")
Stat("int", function() return INT end, "intellect")
Stat("armor", function() return ARMOR end, "armor", 52, false)
Stat("ap", function() return L["EQUIPMENT_COL_AP"] end, "attackPower", 52, false)
Stat("crit", function() return L["EQUIPMENT_COL_CRIT"] end, "critChance", 48, true)
Stat("haste", function() return L["TT_COL_HASTE"] end, "haste", 52, true)
Stat("mastery", function() return L["EQUIPMENT_COL_MASTERY"] end, "mastery", 52, true)
Fields.byId.mastery.games = { "retail" }
Stat("vers", function() return L["EQUIPMENT_COL_VERS"] end, "versatility", 48, true)
Fields.byId.vers.games = { "retail" }
Fields.byId.str.menuLabel = function() return ITEM_MOD_STRENGTH_SHORT end
Fields.byId.agi.menuLabel = function() return ITEM_MOD_AGILITY_SHORT end
Fields.byId.sta.menuLabel = function() return ITEM_MOD_STAMINA_SHORT end
Fields.byId.int.menuLabel = function() return ITEM_MOD_INTELLECT_SHORT end
Fields.byId.armor.menuLabel = function() return ARMOR end
Fields.byId.ap.menuLabel = function() return STAT_ATTACK_POWER end
Fields.byId.crit.menuLabel = function() return ITEM_MOD_CRIT_RATING_SHORT end
Fields.byId.haste.menuLabel = function() return ITEM_MOD_HASTE_RATING_SHORT end
Fields.byId.mastery.menuLabel = function() return ITEM_MOD_MASTERY_RATING_SHORT end
Fields.byId.vers.menuLabel = function() return ITEM_MOD_VERSATILITY end
Fields.byId.durability.menuLabel = function() return DURABILITY end
Fields.byId.enchants.menuLabel = function() return ENCHANTS end
Fields.byId.gems.menuLabel = function() return AUCTION_CATEGORY_GEMS end
Fields.byId.tierSet.menuLabel = function() return L["EQUIPMENT_MENU_TIER_SET"] end

local function MissingEnchants(charKey, charData)
    local data = Fields:Character(charKey, charData)
    local level = (data and data.level) or 0
    local missing = 0
    EachWorn(Slots(charKey, charData), function(_, item)
        if level >= 70 and (item.enchantID or item.enchantable) then
            if not item.enchantID or item.enchantID == 0 then
                missing = missing + 1
            end
        end
    end)
    return missing
end

local function MissingGems(charKey, charData)
    local missing = 0
    EachWorn(Slots(charKey, charData), function(_, item)
        local sockets = item.numSockets or 0
        if sockets > 0 then
            missing = missing + math.max(0, sockets - (item.socketsWithGems or 0))
        end
    end)
    return missing
end

local function StatusState(charKey, charData)
    local durability = Fields.DurabilityPercent(charKey, charData)
    local enchants = MissingEnchants(charKey, charData)
    local gems = MissingGems(charKey, charData)
    if durability < 30 or enchants >= 5 or gems >= 5 then
        return "attention", 2
    end
    if enchants > 0 or gems > 0 or durability < 70 then
        return "review", 1
    end
    return "ok", 0
end

Reg({
    id = "status",
    width = 40,
    align = "center",
    label = function() return STATUS end,
    menuLabel = function() return STATUS end,
    tip = function() return L["TT_COL_STATUS_DESC"] end,
    text = function(charKey, charData)
        local state = StatusState(charKey, charData)
        if state == "attention" then
            return L["STATUS_ATTENTION"]
        end
        if state == "review" then
            return L["STATUS_REVIEW"]
        end
        return L["STATUS_OK"]
    end,
    sort = function(charKey, charData)
        local _, score = StatusState(charKey, charData)
        return score
    end,
})
