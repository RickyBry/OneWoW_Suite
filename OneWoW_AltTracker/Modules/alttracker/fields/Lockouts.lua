-- Lockout fields. Instance names for the season live in Data/d-season.lua.
local _, ns = ...

local L = ns.L
local Fields = ns.Fields

local function Active(charKey)
    local data = Fields:Endgame(charKey)
    local list = data and data.raids and data.raids.lockouts
    local out = {}
    if type(list) ~= "table" then
        return out
    end
    local now = time()
    for i = 1, #list do
        local lock = list[i]
        if lock and lock.reset and lock.reset > 0 then
            out[#out + 1] = {
                name = lock.name or "",
                progress = lock.encounterProgress or 0,
                total = lock.numEncounters or 0,
                left = lock.reset,
                expires = now + lock.reset,
            }
        end
    end
    table.sort(out, function(a, b)
        return a.left < b.left
    end)
    return out
end

local function Reg(def)
    def.category = "lockouts"
    Fields:Register(def)
end

local function LockText(entry)
    if not entry then
        return "-"
    end
    if entry.total and entry.total > 0 then
        return string.format("%s (%d/%d)", entry.name, entry.progress, entry.total)
    end
    if entry.name ~= "" then
        return entry.name
    end
    return "-"
end

Reg({
    id = "lockouts",
    width = 120,
    label = function() return L["LOCKOUTS"] end,
    text = function(charKey)
        local list = Active(charKey)
        if #list == 0 then
            return "-"
        end
        local soon = list[1]
        local left = soon.left or 0
        local hours = math.floor(left / 3600)
        local days = math.floor(hours / 24)
        local remain
        if days > 0 then
            remain = tostring(days) .. L["FMT_DAY_SHORT"] .. " " .. tostring(hours % 24) .. L["FMT_HOUR_SHORT"]
        else
            remain = tostring(hours) .. L["FMT_HOUR_SHORT"]
        end
        return tostring(#list) .. " - " .. soon.name .. " " .. remain
    end,
    sort = function(charKey)
        return #Active(charKey)
    end,
})

local LOCK_KEY = {
    "LOCKOUTS_COL_LOCKOUT_1",
    "LOCKOUTS_COL_LOCKOUT_2",
    "TT_COL_LOCKOUT_3",
    "TT_COL_LOCKOUT_4",
}

for index = 1, 4 do
    local slot = index
    Reg({
        id = "lockout" .. index,
        width = 140,
        label = function() return L[LOCK_KEY[slot]] end,
        text = function(charKey)
            return LockText(Active(charKey)[slot])
        end,
    })
end

Reg({
    id = "expires",
    width = 140,
    align = "center",
    label = function() return L["COL_NEXT_LOCKOUT"] end,
    text = function(charKey)
        local soon = Active(charKey)[1]
        if not soon then
            return "-"
        end
        local hours = math.floor((soon.left or 0) / 3600)
        local days = math.floor(hours / 24)
        if days > 0 then
            return tostring(days) .. L["FMT_DAY_SHORT"] .. " " .. tostring(hours % 24) .. L["FMT_HOUR_SHORT"]
        end
        return tostring(hours) .. L["FMT_HOUR_SHORT"]
    end,
    sort = function(charKey)
        local soon = Active(charKey)[1]
        return soon and soon.left or 0
    end,
})
