-- Progress fields. Season raids and dungeons come from Data/d-season.lua.
local _, ns = ...

local L = ns.L
local Fields = ns.Fields

local function EG(charKey)
    return Fields:Endgame(charKey)
end

local function Reg(def)
    def.category = "progress"
    Fields:Register(def)
end

Reg({
    id = "itemLevel",
    width = 52,
    fixed = true,
    align = "center",
    label = function() return L["COL_ITEM_LEVEL"] end,
    tip = L["TT_COL_ITEM_LEVEL_DESC"],
    text = function(charKey, charData)
        local data = Fields:Character(charKey, charData)
        local ilvl = (data and data.itemLevel) or 0
        if ilvl <= 0 then
            return "-"
        end
        return tostring(ilvl)
    end,
    sort = function(charKey, charData)
        local data = Fields:Character(charKey, charData)
        return (data and data.itemLevel) or 0
    end,
})

Reg({
    id = "rating",
    games = { "retail" },
    width = 52,
    align = "center",
    label = function() return RATING end,
    tip = L["TT_COL_RATING_DESC"],
    text = function(charKey)
        local data = EG(charKey)
        local score = data and data.mythicPlus and data.mythicPlus.overallScore
        return tostring(score or 0)
    end,
    sort = function(charKey)
        local data = EG(charKey)
        return (data and data.mythicPlus and data.mythicPlus.overallScore) or 0
    end,
})

Reg({
    id = "bestTime",
    games = { "retail" },
    width = 56,
    align = "center",
    label = function() return L["PROGRESS_COL_BEST_RUN"] end,
    text = function(charKey)
        local data = EG(charKey)
        local best = 0
        local runs = data and data.mythicPlus and data.mythicPlus.seasonBest
        if runs then
            for _, mapInfo in pairs(runs) do
                local level = mapInfo.intime and mapInfo.intime.level
                if level and level > best then
                    best = level
                end
            end
        end
        if best <= 0 then
            return "-"
        end
        return "+" .. tostring(best)
    end,
    sort = function(charKey)
        local text = Fields:Text("bestTime", charKey)
        return tonumber(text:match("%d+")) or 0
    end,
})

Reg({
    id = "keystone",
    games = { "retail" },
    width = 72,
    label = function() return L["PROGRESS_COL_KEYSTONE"] end,
    text = function(charKey)
        local data = EG(charKey)
        local key = data and data.mythicPlus and data.mythicPlus.currentKeystone
        if not key or not key.level or key.level <= 0 then
            return "-"
        end
        if key.mapName and key.mapName ~= "" then
            return "+" .. tostring(key.level) .. " " .. key.mapName
        end
        return "+" .. tostring(key.level)
    end,
    sort = function(charKey)
        local data = EG(charKey)
        local key = data and data.mythicPlus and data.mythicPlus.currentKeystone
        return (key and key.level) or 0
    end,
})

local function VaultTotal(charKey, kind)
    local data = EG(charKey)
    local acts = data and data.greatVault and data.greatVault.activities
    local list = acts and acts[kind]
    if type(list) ~= "table" then
        return "-"
    end
    local best = 0
    for i = 1, #list do
        local progress = list[i] and list[i].progress or 0
        if progress > best then
            best = progress
        end
    end
    return "T:" .. tostring(best)
end

Reg({
    id = "vaultRaid",
    games = { "retail" },
    width = 70,
    label = function() return L["PROGRESS_COL_VAULT_R"] end,
    text = function(charKey) return VaultTotal(charKey, "raid") end,
})

Reg({
    id = "vaultDungeon",
    games = { "retail" },
    width = 70,
    label = function() return L["PROGRESS_COL_VAULT_D"] end,
    text = function(charKey) return VaultTotal(charKey, "dungeon") end,
})

Reg({
    id = "vaultWorld",
    games = { "retail" },
    width = 70,
    label = function() return L["PROGRESS_COL_VAULT_W"] end,
    text = function(charKey) return VaultTotal(charKey, "world") end,
})

Reg({
    id = "worldBoss",
    games = { "retail" },
    width = 90,
    label = function() return L["PROGRESS_COL_WORLD_BOSS"] end,
    text = function(charKey)
        local data = EG(charKey)
        local boss = data and data.worldBoss
        if boss and boss.questCompleted and boss.questBossName and boss.questBossName ~= "" then
            return boss.questBossName
        end
        local killed = boss and boss.killedBosses
        if type(killed) == "table" and killed[1] and killed[1].name then
            return killed[1].name
        end
        return "-"
    end,
})

local function AddField(def)
    if Fields:Get(def.id) then
        return
    end
    def.category = "progress"
    Fields:Register(def)
end

local function DungeonLevelText(charKey, mapID)
    local data = EG(charKey)
    local runs = data and data.mythicPlus and data.mythicPlus.seasonBest
    local row = runs and mapID and runs[mapID]
    local level = row and row.intime and row.intime.level
    if level and level > 0 then
        return "+" .. tostring(level)
    end
    return "-"
end

local function RaidProgressText(charKey, raidKey)
    local data = EG(charKey)
    local block = data and data.raids and data.raids.bosses and data.raids.bosses[raidKey]
    if not block then
        return "-"
    end
    local total = block.numEncounters or 0
    local best = 0
    if type(block.progress) == "table" then
        for _, killed in pairs(block.progress) do
            if killed > best then
                best = killed
            end
        end
    end
    if total > 0 then
        return tostring(best) .. "/" .. tostring(total)
    end
    return tostring(best)
end

local function ListOrDefaults(key)
    if ns.db and ns.GetProgressList then
        return ns:GetProgressList(key)
    end
    local defaults = ns.OverrideDefaults and ns.OverrideDefaults.progress
    return defaults and defaults[key]
end

function Fields:RegisterRosterColumns()
    local season = ns.SeasonData
    local dungeons = season and season.dungeons
    if type(dungeons) == "table" then
        for i = 1, #dungeons do
            local dung = dungeons[i]
            AddField({
                id = dung.key,
                games = { "retail" },
                width = 40,
                align = "center",
                label = function() return dung.name end,
                tip = dung.name,
                dungData = dung,
                text = function(charKey)
                    return DungeonLevelText(charKey, dung.mapID)
                end,
                sort = function(charKey)
                    local text = DungeonLevelText(charKey, dung.mapID)
                    return tonumber(text:match("%d+")) or 0
                end,
            })
        end
    end
    local raids = season and season.raids
    if type(raids) == "table" then
        for i = 1, #raids do
            local raid = raids[i]
            AddField({
                id = "raid_" .. raid.key,
                width = 80,
                align = "center",
                label = function() return L[raid.labelKey] or raid.short or raid.key end,
                tip = L[raid.labelKey] or raid.key,
                raidData = raid,
                text = function(charKey)
                    return RaidProgressText(charKey, raid.key)
                end,
                sort = function(charKey)
                    local text = RaidProgressText(charKey, raid.key)
                    return tonumber(text:match("%d+")) or 0
                end,
            })
        end
    end
    local weeklies = ListOrDefaults("weeklyActivityQuests")
    if type(weeklies) == "table" then
        for i = 1, #weeklies do
            local entry = weeklies[i]
            if type(entry) == "table" and entry.key then
                AddField({
                    id = "wa_" .. entry.key,
                    games = { "retail" },
                    width = 70,
                    align = "center",
                    label = function()
                        if entry.localeKey and L[entry.localeKey] then
                            return L[entry.localeKey]
                        end
                        return entry.name or entry.key
                    end,
                    text = function(charKey)
                        local data = EG(charKey)
                        local acts = data and data.weeklyActivities and data.weeklyActivities.activities
                        local row = acts and acts[entry.key]
                        if row and row.completed then
                            return "1/1"
                        end
                        return "0/1"
                    end,
                    sort = function(charKey)
                        local text = Fields:Text("wa_" .. entry.key, charKey)
                        return text == "1/1" and 1 or 0
                    end,
                })
            end
        end
    end
    local currencies = ListOrDefaults("trackedCurrencyIDs")
    if type(currencies) == "table" then
        for i = 1, #currencies do
            local currencyID = currencies[i]
            AddField({
                id = "cur_" .. tostring(currencyID),
                width = 45,
                align = "center",
                label = function()
                    local info = C_CurrencyInfo.GetCurrencyInfo(currencyID)
                    if info and info.name and info.name ~= "" then
                        return info.name
                    end
                    return CURRENCY .. " " .. tostring(currencyID)
                end,
                currencyData = { currencyID = currencyID },
                text = function(charKey)
                    local data = EG(charKey)
                    local tracked = data and data.currencies and data.currencies.tracked
                    local row = tracked and tracked[currencyID]
                    local qty = row and row.quantity or 0
                    if qty > 0 then
                        return tostring(qty)
                    end
                    return "-"
                end,
                sort = function(charKey)
                    local data = EG(charKey)
                    local tracked = data and data.currencies and data.currencies.tracked
                    local row = tracked and tracked[currencyID]
                    return (row and row.quantity) or 0
                end,
            })
        end
    end
end
