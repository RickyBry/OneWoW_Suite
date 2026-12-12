-- Profession fields. Skill totals use Fields.ProfessionSkill.
local _, ns = ...

local L = ns.L
local Fields = ns.Fields

local function Bundle(charKey)
    return Fields:Professions(charKey)
end

local function SkillText(prof)
    if not prof or not prof.name then
        return "-"
    end
    local current, max = Fields.ProfessionSkill(prof)
    return string.format("%d/%d", current, max)
end

local function Reg(def)
    def.category = "professions"
    Fields:Register(def)
end

local function ProfField(id, label, slot)
    Reg({
        id = id,
        width = 80,
        align = "center",
        label = label,
        text = function(charKey)
            local data = Bundle(charKey)
            local profs = data and data.professions
            return SkillText(profs and profs[slot])
        end,
        sort = function(charKey)
            local data = Bundle(charKey)
            local prof = data and data.professions and data.professions[slot]
            local current = select(1, Fields.ProfessionSkill(prof))
            return current or 0
        end,
    })
end

ProfField("primary1", function() return L["PROF_COL_PRIMARY_1"] end, "Primary1")
ProfField("primary2", function() return L["PROF_COL_PRIMARY_2"] end, "Primary2")

local function ProfName(slot)
    return function(charKey)
        local data = Bundle(charKey)
        local prof = data and data.professions and data.professions[slot]
        return (prof and prof.name) or ""
    end
end

Reg({
    id = "primary1name",
    width = 110,
    label = function() return L["COL_PROF_1_NAME"] end,
    text = ProfName("Primary1"),
})

Reg({
    id = "primary2name",
    width = 110,
    label = function() return L["COL_PROF_2_NAME"] end,
    text = ProfName("Primary2"),
})

Reg({
    id = "primary1lvl",
    width = 70,
    align = "center",
    label = function() return L["COL_PROF_1_LEVEL"] end,
    text = function(charKey)
        local data = Bundle(charKey)
        local prof = data and data.professions and data.professions.Primary1
        return SkillText(prof)
    end,
    sort = function(charKey)
        local data = Bundle(charKey)
        local prof = data and data.professions and data.professions.Primary1
        return select(1, Fields.ProfessionSkill(prof)) or 0
    end,
})

Reg({
    id = "primary2lvl",
    width = 70,
    align = "center",
    label = function() return L["COL_PROF_2_LEVEL"] end,
    text = function(charKey)
        local data = Bundle(charKey)
        local prof = data and data.professions and data.professions.Primary2
        return SkillText(prof)
    end,
    sort = function(charKey)
        local data = Bundle(charKey)
        local prof = data and data.professions and data.professions.Primary2
        return select(1, Fields.ProfessionSkill(prof)) or 0
    end,
})
ProfField("cooking", function() return L["PROF_COL_COOKING"] end, "Cooking")
ProfField("fishing", function() return L["PROF_COL_FISHING"] end, "Fishing")
ProfField("archeology", function() return L["PROF_COL_ARCHEOLOGY"] end, "Archaeology")
Fields.byId.archeology.games = { "retail" }

local RATE = 1 / 360

local function Concentration(slot)
    return function(charKey)
        local data = Bundle(charKey)
        local conc = data and data.concentration and data.concentration[slot]
        if not conc or not conc.value then
            return "-"
        end
        local elapsed = time() - (conc.ts or time())
        local estimated = math.min(conc.max or 0, math.floor(conc.value + (elapsed * RATE)))
        return tostring(estimated)
    end
end

Reg({
    id = "conc1",
    games = { "retail" },
    width = 120,
    align = "center",
    label = function() return L["COL_PROF_1_CONC"] end,
    text = Concentration("Primary1"),
})

Reg({
    id = "conc2",
    games = { "retail" },
    width = 120,
    align = "center",
    label = function() return L["COL_PROF_2_CONC"] end,
    text = Concentration("Primary2"),
})

Reg({
    id = "gear",
    games = { "retail" },
    width = 110,
    align = "center",
    label = function() return L["COL_PROF_GEAR"] end,
    text = function(charKey)
        local data = Bundle(charKey)
        local gear = data and data.professionEquipment
        if type(gear) ~= "table" then
            return "-"
        end
        local equipped, total = 0, 0
        local function count(profName, accessories)
            local row = gear[profName]
            if not row then
                return
            end
            total = total + 1 + accessories
            if row.tool then
                equipped = equipped + 1
            end
            if accessories >= 1 and row.accessory1 then
                equipped = equipped + 1
            end
            if accessories >= 2 and row.accessory2 then
                equipped = equipped + 1
            end
        end
        count("Primary1", 2)
        count("Primary2", 2)
        count("Cooking", 1)
        count("Fishing", 0)
        if total == 0 then
            return "-"
        end
        return tostring(equipped) .. "/" .. tostring(total)
    end,
})
