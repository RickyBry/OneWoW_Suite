-- Character fields. One record per column the menu can place.
local _, ns = ...

local L = ns.L
local Fields = ns.Fields

local function CD(charKey, charData)
    return Fields:Character(charKey, charData)
end

local function Reg(def)
    def.category = "character"
    Fields:Register(def)
end

Reg({
    id = "name",
    width = 140,
    align = "left",
    label = function() return CHARACTER end,
    tip = L["TT_COL_CHARACTER_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local name = (data and data.name) or charKey or ""
        local realm = (data and data.realm) or ""
        local style = Fields:NameStyle()
        if style == "nameSmall" then
            local ok, stopAt = pcall(utf8.offset, name, 6)
            if ok and stopAt then
                return name:sub(1, stopAt - 1)
            end
            return name:sub(1, 5)
        end
        if realm ~= "" and style == "nameServer" then
            return name .. " - " .. realm
        end
        if realm ~= "" and style == "serverName" then
            return realm .. " - " .. name
        end
        return name
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.name) or charKey or ""
    end,
})

Reg({
    id = "server",
    width = 90,
    label = function() return L["COL_SERVER"] end,
    tip = L["TT_COL_SERVER_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.realm) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.realm) or ""
    end,
})

Reg({
    id = "level",
    width = 48,
    fixed = true,
    align = "center",
    label = function() return L["COL_LEVEL"] end,
    tip = L["TT_COL_LEVEL_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local level = (data and data.level) or 0
        return tostring(level)
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.level) or 0
    end,
})

Reg({
    id = "class",
    width = 70,
    label = function() return CLASS end,
    tip = L["TT_COL_CLASS_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local fmt = ns.AltTrackerFormatters
        if fmt and fmt.GetCompactClassName then
            return fmt:GetCompactClassName((data and (data.class or data.className)) or "")
        end
        return (data and data.className) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.className) or ""
    end,
})

Reg({
    id = "spec",
    width = 80,
    label = function() return L["COL_SPEC"] end,
    tip = L["TT_COL_SPEC_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local spec = data and data.stats and data.stats.specName
        if type(spec) == "table" then
            return spec.name or ""
        end
        return spec or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        local spec = data and data.stats and data.stats.specName
        if type(spec) == "table" then
            return spec.name or ""
        end
        return spec or ""
    end,
})

Reg({
    id = "race",
    width = 70,
    label = function() return RACE end,
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and (data.race or data.raceName)) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and (data.race or data.raceName)) or ""
    end,
})

Reg({
    id = "faction",
    width = 28,
    fixed = true,
    align = "center",
    sortable = false,
    label = function() return FACTION end,
    tip = L["TT_COL_FACTION_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.faction) or ""
    end,
})

Reg({
    id = "star",
    width = 30,
    fixed = true,
    align = "icon",
    sortable = false,
    label = function() return L["TT_COL_STAR"] end,
    tip = L["TT_COL_STAR_DESC"],
    text = function(charKey)
        if ns.IsFavoriteChar and ns.IsFavoriteChar(charKey) then
            return "1"
        end
        return "0"
    end,
    sort = function(charKey)
        if ns.IsFavoriteChar and ns.IsFavoriteChar(charKey) then
            return 1
        end
        return 0
    end,
})

Reg({
    id = "mail",
    width = 36,
    fixed = true,
    align = "center",
    sortable = false,
    label = function() return L["MAIL"] end,
    tip = L["TT_COL_MAIL_DESC"],
    text = function(charKey)
        local summary = ns.UI.GetMailSummaryForChar(charKey)
        if not summary or not summary.hasAnyMail then return "-" end
        if summary.inTransitCount > 0 then
            local incoming = L["MAIL_DETAIL_IN_TRANSIT"] .. ": " .. summary.inTransitCount
            if summary.status == "transit" then return incoming end
            return L["MAIL"] .. " + " .. incoming
        end
        return L["MAIL"]
    end,
})

Reg({
    id = "guild",
    width = 120,
    align = "left",
    label = function() return GUILD end,
    tip = L["TT_COL_GUILD_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local guild = data and data.guild
        return (guild and guild.name) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        local guild = data and data.guild
        -- "\255" sorts after every real guild name when A to Z.
        return (guild and guild.name and guild.name ~= "" and guild.name) or "\255"
    end,
})

Reg({
    id = "rank",
    width = 90,
    label = function() return RANK end,
    tip = L["TT_COL_RANK_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local guild = data and data.guild
        return (guild and guild.rank) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        local guild = data and data.guild
        if not guild or not guild.name or guild.name == "" then
            return 999
        end
        return guild.rankIndex or 100
    end,
})

Reg({
    id = "rested",
    width = 56,
    fixed = true,
    align = "center",
    label = function() return L["COL_RESTED_XP"] end,
    tip = L["TT_COL_RESTED_XP_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local fmt = ns.AltTrackerFormatters
        local percent = 0
        if fmt and data and data.xp and data.xp.maxXP and data.xp.maxXP > 0 then
            local estimated = fmt:EstimateRestedXP(data, charKey)
            percent = math.floor((estimated / data.xp.maxXP) * 100)
            local race = data.race or data.raceName or ""
            local cap = (race == "Pandaren") and 300 or 150
            if percent > cap then
                percent = cap
            end
        end
        return percent .. "%"
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        local fmt = ns.AltTrackerFormatters
        if fmt and data and data.xp and data.xp.maxXP and data.xp.maxXP > 0 then
            return (fmt:EstimateRestedXP(data, charKey) / data.xp.maxXP) * 100
        end
        return 0
    end,
})

local function InTransitGold(charKey)
    local api = OneWoW_AltTracker_Storage_API
    if not api or not api.GetInTransitShipments or not charKey then
        return 0
    end
    local total = 0
    for _, ship in ipairs(api.GetInTransitShipments(charKey) or {}) do
        total = total + (ship.money or 0)
    end
    return total
end

Reg({
    id = "money",
    width = 110,
    align = "right",
    label = function() return L["COL_GOLD"] end,
    tip = L["TT_COL_GOLD_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local fmt = ns.AltTrackerFormatters
        local copper = (data and data.money) or 0
        if fmt and fmt.FormatGold then
            return fmt:FormatGold(copper)
        end
        return tostring(copper)
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return ((data and data.money) or 0) + InTransitGold(charKey)
    end,
})

Reg({
    id = "bags",
    width = 48,
    fixed = true,
    align = "center",
    label = function() return L["COL_BAGS"] end,
    tip = L["TT_COL_BAGS_DESC"],
    text = function(charKey)
        local free = 0
        local api = OneWoW_AltTracker_Storage_API
        if api and api.GetBags and charKey then
            local bags = api.GetBags(charKey)
            if bags then
                for bagID = 0, 4 do
                    local bag = bags[bagID]
                    if bag then
                        local slots = bag.numSlots or 0
                        local used = 0
                        if bag.slots then
                            for _, item in pairs(bag.slots) do
                                if item then
                                    used = used + 1
                                end
                            end
                        end
                        free = free + (slots - used)
                    end
                end
            end
        end
        return tostring(free)
    end,
    sort = function(charKey)
        return tonumber(Fields:Text("bags", charKey)) or 0
    end,
})

Reg({
    id = "hearth",
    width = 100,
    label = function() return L["COL_HEARTH"] end,
    tip = L["TT_COL_HEARTH_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local loc = data and data.location
        return (loc and loc.bindLocation) or ""
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        local loc = data and data.location
        return (loc and loc.bindLocation) or ""
    end,
})

Reg({
    id = "lastSeen",
    width = 90,
    label = function() return L["COL_LAST_SEEN"] end,
    tip = L["TT_COL_LAST_SEEN_DESC"],
    text = function(charKey, charData)
        local data = CD(charKey, charData)
        local current = OneWoW_GUI:GetCharacterKey()
        if charKey == current then
            return L["FMT_NOW"]
        end
        local last = (data and data.lastLogin) or 0
        if last <= 0 then
            return "-"
        end
        local diff = time() - last
        if diff < 3600 then
            return tostring(math.max(1, math.floor(diff / 60))) .. L["FMT_MINUTE_SHORT"]
        end
        local days = math.floor(diff / 86400)
        local hours = math.floor((diff % 86400) / 3600)
        return tostring(days) .. L["FMT_DAY_SHORT"] .. " " .. tostring(hours) .. L["FMT_HOUR_SHORT"]
    end,
    sort = function(charKey, charData)
        local data = CD(charKey, charData)
        return (data and data.lastLogin) or 0
    end,
})
