local _, ns = ...
local L = ns.L

ns.TrackerPresets = {}
local TP = ns.TrackerPresets

local tinsert, wipe, ipairs, sort, format, tonumber = tinsert, wipe, ipairs, sort, format, tonumber
local C_Map = C_Map
local C_TradeSkillUI = C_TradeSkillUI

local SECTION_PRESETS = {
    {
        id = "farm_value",
        titleKey = "TRACKER_LIST_FARMVALUE",
        listType = "farmvalue",
        category = "Farming",
        sections = {},
    },
    {
        id = "great_vault",
        titleKey = "TRACKER_P_GREAT_VAULT",
        listType = "weekly",
        category = "Gearing",
        sections = {
            {
                labelKey = "TRACKER_P_GREAT_VAULT",
                steps = {
                    { labelKey = "TRACKER_P_RAID_BOSSES",     trackType = "vault_raid",    max = 8 },
                    { labelKey = "TRACKER_P_MYTHIC_DUNGEONS", trackType = "vault_dungeon", max = 8 },
                    { labelKey = "TRACKER_P_WORLD_CONTENT",   trackType = "vault_world",   max = 8 },
                },
            },
        },
    },
    {
        id = "midnight_weeklies",
        titleKey = "TRACKER_P_MIDNIGHT_WEEKLIES",
        listType = "weekly",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_P_WEEKLY_QUESTS",
                steps = {
                    { labelKey = "TRACKER_P_ABUNDANCE",        trackType = "quest", trackParams = { questIDs = { 86387 } }, max = 1 },
                    { labelKey = "TRACKER_P_LOST_LEGENDS",     trackType = "quest", trackParams = { questIDs = { 86388 } }, max = 1 },
                    { labelKey = "TRACKER_P_THEATER_TROUPE",   trackType = "quest", trackParams = { questIDs = { 83240 } }, max = 1 },
                    { labelKey = "TRACKER_P_SPREADING_LIGHT",  trackType = "quest", trackParams = { questIDs = { 82946 } }, max = 1 },
                    { labelKey = "TRACKER_P_WORLD_BOSS",       trackType = "quest", trackParams = { questIDs = { 86389 } }, max = 1 },
                },
            },
        },
    },
    {
        id = "midnight_rares",
        titleKey = "TRACKER_QS_MIDNIGHT_RARES_TITLE",
        listType = "daily",
        category = "General",
    },
    {
        id = "prey_system",
        titleKey = "TRACKER_P_PREY_SYSTEM",
        listType = "weekly",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_P_HUNTS",
                steps = {
                    { labelKey = "TRACKER_P_NORMAL_HUNT",    trackType = "quest", trackParams = { questIDs = { 86313 } }, max = 1 },
                    { labelKey = "TRACKER_P_HARD_HUNT",      trackType = "quest", trackParams = { questIDs = { 86314 } }, max = 1 },
                    { labelKey = "TRACKER_P_NIGHTMARE_HUNT", trackType = "quest", trackParams = { questIDs = { 86315 } }, max = 1 },
                },
            },
            {
                labelKey = "TRACKER_P_REMNANTS",
                steps = {
                    { labelKey = "TRACKER_P_REMNANT_CURRENCY", trackType = "currency", trackParams = { currencyID = 3220 }, max = 0, noMax = true },
                },
            },
        },
    },
    {
        id = "renown_tracking",
        titleKey = "TRACKER_P_RENOWN_TRACKING",
        listType = "weekly",
        category = "Reputation",
        sections = {
            {
                labelKey = "TRACKER_P_MIDNIGHT_FACTIONS",
                steps = {
                    { labelKey = "TRACKER_P_SILVERMOON_COURT", trackType = "renown", trackParams = { factionID = 2710 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_DAWNFALL",         trackType = "renown", trackParams = { factionID = 2711 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_LAMPLIGHTERS",     trackType = "renown", trackParams = { factionID = 2712 }, max = 0, noMax = true },
                    { labelKey = "TRACKER_P_NIGHTWATCH",       trackType = "renown", trackParams = { factionID = 2713 }, max = 0, noMax = true },
                },
            },
        },
    },
    {
        id = "daily_tasks",
        titleKey = "TRACKER_P_DAILY_TEMPLATE",
        listType = "daily",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_QS_DAILY_TITLE",
                steps = {
                    { labelKey = "TRACKER_P_DAILY_HUB",    trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_WORLD_QUESTS", trackType = "manual", max = 4 },
                    { labelKey = "TRACKER_P_DUNGEON_RUN",  trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_PROF_CDS",     trackType = "manual", max = 1 },
                },
            },
        },
    },
    {
        id = "todo_template",
        titleKey = "TRACKER_P_TODO_TEMPLATE",
        listType = "todo",
        category = "General",
        sections = {
            {
                labelKey = "TRACKER_DEFAULT_SECTION",
                steps = {
                    { labelKey = "TRACKER_P_TASK", labelN = 1, trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_TASK", labelN = 2, trackType = "manual", max = 1 },
                    { labelKey = "TRACKER_P_TASK", labelN = 3, trackType = "manual", max = 1 },
                },
            },
        },
    },
}

local PROFESSION_PRESETS = {
    { name = "Alchemy", nameKey = "TRACKER_P_ALCHEMY", baseSkillLineID = 171,  currencyConc = 2871, skillVariant = 2823 },
    { name = "Blacksmithing", nameKey = "TRACKER_P_BLACKSMITHING", baseSkillLineID = 164,  currencyConc = 2872, skillVariant = 2822 },
    { name = "Enchanting", nameKey = "TRACKER_P_ENCHANTING", baseSkillLineID = 333,  currencyConc = 2874, skillVariant = 2825 },
    { name = "Engineering", nameKey = "TRACKER_P_ENGINEERING", baseSkillLineID = 202,  currencyConc = 2875, skillVariant = 2827 },
    { name = "Herbalism", nameKey = "TRACKER_P_HERBALISM", baseSkillLineID = 182,  currencyConc = 2876, skillVariant = 2832 },
    { name = "Inscription", nameKey = "TRACKER_P_INSCRIPTION", baseSkillLineID = 773,  currencyConc = 2877, skillVariant = 2828 },
    { name = "Jewelcrafting", nameKey = "TRACKER_P_JEWELCRAFTING", baseSkillLineID = 755,  currencyConc = 2878, skillVariant = 2829 },
    { name = "Leatherworking", nameKey = "TRACKER_P_LEATHERWORKING", baseSkillLineID = 165,  currencyConc = 2879, skillVariant = 2830 },
    { name = "Mining", nameKey = "TRACKER_P_MINING", baseSkillLineID = 186,  currencyConc = 2880, skillVariant = 2833 },
    { name = "Skinning", nameKey = "TRACKER_P_SKINNING", baseSkillLineID = 393,  currencyConc = 2881, skillVariant = 2834 },
    { name = "Tailoring", nameKey = "TRACKER_P_TAILORING", baseSkillLineID = 197,  currencyConc = 2882, skillVariant = 2831 },
    { name = "Cooking", nameKey = "TRACKER_P_COOKING", baseSkillLineID = 185,  currencyConc = nil,  skillVariant = nil },
}


-- English strings stored by older preset/bundled lists. Display resolves them
-- through the current locale so a language change still updates those labels.
local PRESET_EN = {
    ["Farm value"] = "TRACKER_LIST_FARMVALUE",
    ["Great Vault"] = "TRACKER_P_GREAT_VAULT",
    ["Raid Bosses"] = "TRACKER_P_RAID_BOSSES",
    ["Mythic Dungeons"] = "TRACKER_P_MYTHIC_DUNGEONS",
    ["World Content"] = "TRACKER_P_WORLD_CONTENT",
    ["Midnight Weeklies"] = "TRACKER_P_MIDNIGHT_WEEKLIES",
    ["Weekly Quests"] = "TRACKER_P_WEEKLY_QUESTS",
    ["Abundance"] = "TRACKER_P_ABUNDANCE",
    ["Lost Legends"] = "TRACKER_P_LOST_LEGENDS",
    ["Theater Troupe"] = "TRACKER_P_THEATER_TROUPE",
    ["Spreading the Light"] = "TRACKER_P_SPREADING_LIGHT",
    ["World Boss"] = "TRACKER_P_WORLD_BOSS",
    ["Prey System"] = "TRACKER_P_PREY_SYSTEM",
    ["Hunts"] = "TRACKER_P_HUNTS",
    ["Normal Hunt"] = "TRACKER_P_NORMAL_HUNT",
    ["Hard Hunt"] = "TRACKER_P_HARD_HUNT",
    ["Nightmare Hunt"] = "TRACKER_P_NIGHTMARE_HUNT",
    ["Remnants"] = "TRACKER_P_REMNANTS",
    ["Remnant Currency"] = "TRACKER_P_REMNANT_CURRENCY",
    ["Renown Tracking"] = "TRACKER_P_RENOWN_TRACKING",
    ["Midnight Factions"] = "TRACKER_P_MIDNIGHT_FACTIONS",
    ["Silvermoon Court"] = "TRACKER_P_SILVERMOON_COURT",
    ["Dawnfall"] = "TRACKER_P_DAWNFALL",
    ["Lamplighters"] = "TRACKER_P_LAMPLIGHTERS",
    ["Nightwatch"] = "TRACKER_P_NIGHTWATCH",
    ["Daily Tasks Template"] = "TRACKER_P_DAILY_TEMPLATE",
    ["Daily Tasks"] = "TRACKER_QS_DAILY_TITLE",
    ["Daily Quest Hub"] = "TRACKER_P_DAILY_HUB",
    ["World Quests"] = "TRACKER_P_WORLD_QUESTS",
    ["Dungeon Run"] = "TRACKER_P_DUNGEON_RUN",
    ["Profession CDs"] = "TRACKER_P_PROF_CDS",
    ["To-Do List Template"] = "TRACKER_P_TODO_TEMPLATE",
    ["Tasks"] = "TRACKER_DEFAULT_SECTION",
    ["Knowledge Points"] = "TRACKER_P_KNOWLEDGE",
    ["Weekly Quest"] = "TRACKER_P_WEEKLY_QUEST",
    ["Treatise"] = "TRACKER_P_TREATISE",
    ["Concentration"] = "TRACKER_P_CONCENTRATION",
    ["Profession Tracker"] = "TRACKER_QS_PROF_TITLE",
    ["How to Use the Tracker"] = "TRACKER_P_HOWTO_TITLE",
    ["Learn how to create and use lists, guides, dailies, weeklies, and more."] = "TRACKER_P_HOWTO_DESC",
    ["Getting Started"] = "TRACKER_P_GETTING_STARTED",
    ["Understanding List Types"] = "TRACKER_P_LIST_TYPES",
    ["The Tracker supports five list types:\n- Guide: Step-by-step walkthroughs\n- Daily: Resets every day\n- Weekly: Resets on your region's weekly reset day\n- To-Do: Never resets, check off manually\n- Repeating: Custom interval reset"] = "TRACKER_P_LIST_TYPES_DESC",
    ["Creating Your First List"] = "TRACKER_P_FIRST_LIST",
    ["Click 'New' and choose a list type. Add sections to group related tasks, then add steps to each section."] = "TRACKER_P_FIRST_LIST_DESC",
    ["Auto-Tracking"] = "TRACKER_P_AUTOTRACK",
    ["Steps can auto-detect completion using quest IDs, currency amounts, item counts, coordinates, and more. Set the Track Type when adding a step."] = "TRACKER_P_AUTOTRACK_DESC",
    ["Advanced Features"] = "TRACKER_P_ADVANCED",
    ["Pinned Windows"] = "TRACKER_P_PINNED",
    ["Pin any list to show a floating window on screen. Drag to reposition, resize from the corner, and lock to prevent accidental moves."] = "TRACKER_P_PINNED_DESC",
    ["Map Waypoints"] = "TRACKER_P_WAYPOINTS",
    ["Steps with coordinates show pins on your world map and minimap. Walk near the pin to auto-complete the step."] = "TRACKER_P_WAYPOINTS_DESC",
    ["Import and Export"] = "TRACKER_P_IMPORT_EXPORT",
    ["Share lists with other players. Export produces a text string, Import reads it back. Use the markup format to write guides quickly."] = "TRACKER_P_IMPORT_EXPORT_DESC",
    ["Presets"] = "TRACKER_P_PRESETS",
    ["Use New to quickly add common tracking setups: Great Vault, Renown, Professions, Weeklies, and more."] = "TRACKER_P_PRESETS_DESC",
    ["Dusting for Moths - Collection Tracker"] = "TRACKER_P_MOTH_TITLE",
    ["Track all 120 Glowing Moths for the Dusting for Moths achievement. Auto-tracks warband-wide completion. Click any moth to set a waypoint. Renown gates show if you have unlocked each tier."] = "TRACKER_P_MOTH_DESC",
    ["Campaign Weekly Tracker: Midnight"] = "TRACKER_P_MIDNIGHT_TITLE",
    ["Comprehensive weekly checklist for Midnight expansion content. Tracks weekly quests, Great Vault, crests, hunts, delves, PvP, and renown."] = "TRACKER_P_MIDNIGHT_DESC",
    ["High Esteem"] = "TRACKER_P_HIGH_ESTEEM",
    ["Favor of the Court"] = "TRACKER_P_FAVOR_COURT",
    ["Complete the Silvermoon Court favor quest"] = "TRACKER_P_FAVOR_COURT_DESC",
    ["Saltheril's Soiree"] = "TRACKER_P_SALTHERIL",
    ["Fortify Runestones"] = "TRACKER_P_FORTIFY",
    ["Stand Your Ground"] = "TRACKER_P_STAND_GROUND",
    ["Unity Against Void"] = "TRACKER_P_UNITY_VOID",
    ["Complete via Delves, Dungeons, Raids, or PvP"] = "TRACKER_P_UNITY_VOID_DESC",
    ["Special Assignment"] = "TRACKER_P_SPECIAL_ASSIGN",
    ["Rotating weekly special assignment"] = "TRACKER_P_SPECIAL_ASSIGN_DESC",
    ["Raid: 2 Bosses"] = "TRACKER_P_RAID_2",
    ["Raid: 4 Bosses"] = "TRACKER_P_RAID_4",
    ["Raid: 6 Bosses"] = "TRACKER_P_RAID_6",
    ["Dungeon: 1 Run"] = "TRACKER_P_DUNGEON_1",
    ["Dungeon: 4 Runs"] = "TRACKER_P_DUNGEON_4",
    ["Dungeon: 8 Runs"] = "TRACKER_P_DUNGEON_8",
    ["World: 2 Activities"] = "TRACKER_P_WORLD_2",
    ["World: 4 Activities"] = "TRACKER_P_WORLD_4",
    ["World: 8 Activities"] = "TRACKER_P_WORLD_8",
    ["Crests & Currencies"] = "TRACKER_P_CRESTS",
    ["Adventurer Mistcrest"] = "TRACKER_P_ADV_MISTCREST",
    ["Veteran Mistcrest"] = "TRACKER_P_VET_MISTCREST",
    ["Champion Mistcrest"] = "TRACKER_P_CHAMP_MISTCREST",
    ["Hero Mistcrest"] = "TRACKER_P_HERO_MISTCREST",
    ["Myth Mistcrest"] = "TRACKER_P_MYTH_MISTCREST",
    ["Coffer Key Shards"] = "TRACKER_P_COFFER_SHARDS",
    ["Normal Hunts"] = "TRACKER_P_NORMAL_HUNTS",
    ["Hard Hunts"] = "TRACKER_P_HARD_HUNTS",
    ["Nightmare Hunts"] = "TRACKER_P_NIGHTMARE_HUNTS",
    ["Complete 4 normal hunts"] = "TRACKER_P_HUNTS_NORMAL_DESC",
    ["Complete 4 hard hunts"] = "TRACKER_P_HUNTS_HARD_DESC",
    ["Complete 4 nightmare hunts"] = "TRACKER_P_HUNTS_NIGHTMARE_DESC",
    ["Remnants of Anguish"] = "TRACKER_P_REMNANTS_ANGUISH",
    ["PvP Currencies"] = "TRACKER_P_PVP_CURRENCIES",
    ["Honor"] = "TRACKER_P_HONOR",
    ["Conquest"] = "TRACKER_P_CONQUEST",
    ["Bloody Tokens"] = "TRACKER_P_BLOODY_TOKENS",
    ["PvP Weeklies"] = "TRACKER_P_PVP_WEEKLIES",
    ["Sparks of War"] = "TRACKER_P_SPARKS_WAR",
    ["Preserving: Solo"] = "TRACKER_P_PRESERVE_SOLO",
    ["Preserving: Skirmishes"] = "TRACKER_P_PRESERVE_SKIRMISH",
    ["Preserving: Arenas"] = "TRACKER_P_PRESERVE_ARENAS",
    ["Preserving: Battlegrounds"] = "TRACKER_P_PRESERVE_BG",
    ["Delves"] = "TRACKER_P_DELVES",
    ["Call to Delves"] = "TRACKER_P_CALL_DELVES",
    ["Midnight: Delves"] = "TRACKER_P_MIDNIGHT_DELVES",
    ["Spark-rewarding delve quest"] = "TRACKER_P_MIDNIGHT_DELVES_DESC",
    ["Nullaeus Defeated"] = "TRACKER_P_NULLAEUS",
    ["Renown"] = "TRACKER_P_RENOWN",
    ["Amani Tribe"] = "TRACKER_P_AMANI",
    ["Hara'ti"] = "TRACKER_P_HARATI",
    ["The Singularity"] = "TRACKER_P_SINGULARITY",
}

local function ResolveKeyed(key, n, n2)
    if not key then return nil end
    if n2 then
        return format(L[key], n, n2)
    end
    if n then
        return format(L[key], n)
    end
    return L[key]
end

local function ResolveLabel(data)
    if data.labelProf then
        return format(L["TRACKER_P_PROF_SKILL"], data.labelProf)
    end
    if data.labelKey then
        return ResolveKeyed(data.labelKey, data.labelN, data.labelN2)
    end
    return data.label
end

local function ResolveTitle(data)
    if data.titleKey then
        return L[data.titleKey]
    end
    return data.title
end

local function ResolveDesc(data)
    if data.descKey then
        return ResolveKeyed(data.descKey, data.descN, data.descN2)
    end
    return data.description
end

function TP:GetProfessionDisplayName(prof)
    local name = C_TradeSkillUI.GetTradeSkillDisplayName(prof.baseSkillLineID)
    if name and name ~= "" then
        return name
    end
    return L[prof.nameKey]
end

--- Localize a stored preset/bundled English label or description.
--- Custom player text is returned unchanged.
---@param text string|nil
---@return string|nil
function TP:DisplayText(text)
    if type(text) ~= "string" or text == "" then
        return text
    end
    local key = PRESET_EN[text]
    if key then
        return L[key]
    end
    local n = text:match("^Moth #(%d+)$")
    if n then
        return format(L["TRACKER_P_MOTH"], tonumber(n))
    end
    n = text:match("^Task (%d+)$")
    if n then
        return format(L["TRACKER_P_TASK"], tonumber(n))
    end
    local renown, moths = text:match("^Renown (%d+) %((%d+) Moths%)$")
    if renown then
        return format(L["TRACKER_P_RENOWN_MOTHS"], tonumber(renown), tonumber(moths))
    end
    n = text:match("^Reach Harati Renown (%d+)$")
    if n then
        return format(L["TRACKER_P_REACH_HARATI"], tonumber(n))
    end
    n = text:match("^You must reach Renown (%d+) with the Harati to collect these moths$")
    if n then
        return format(L["TRACKER_P_HARATI_GATE"], tonumber(n))
    end
    for _, prof in ipairs(PROFESSION_PRESETS) do
        if text == prof.name then
            return self:GetProfessionDisplayName(prof)
        end
        if text == prof.name .. " Skill" then
            return format(L["TRACKER_P_PROF_SKILL"], self:GetProfessionDisplayName(prof))
        end
    end
    return text
end

local function RareStepLabel(lock)
    local name = OneWoW.Collectibles.ResolveNPCName(lock.npcID)
    if name then return name end
    return format(L["TRACKER_RARE_FALLBACK"], lock.npcID)
end

local function RareStep(lock)
    local step = {
        label = RareStepLabel(lock),
        trackType = "rare_quest",
        trackParams = { questIDs = { lock.questID } },
        max = 1,
    }
    if lock.mapID and lock.x and lock.y then
        step.mapID = lock.mapID
        step.coordX = lock.x
        step.coordY = lock.y
    end
    return step
end

local function MapName(mapID)
    local info = C_Map.GetMapInfo(mapID)
    return info and info.name or nil
end

local function BuildMidnightRareSections()
    local locks = OneWoW.Collectibles.GetRareLocks({ expansion = Enum.ExpansionLevel.Midnight })
    local dailyByMap = {}
    local dailyOrder = {}
    local weekly = {}
    local noMap = {}
    for _, lock in ipairs(locks) do
        if lock.reset == "weekly" then
            tinsert(weekly, lock)
        elseif lock.mapID then
            if not dailyByMap[lock.mapID] then
                dailyByMap[lock.mapID] = {}
                tinsert(dailyOrder, lock.mapID)
            end
            tinsert(dailyByMap[lock.mapID], lock)
        else
            tinsert(noMap, lock)
        end
    end
    sort(dailyOrder, function(a, b)
        return (MapName(a) or "") < (MapName(b) or "")
    end)

    local sections = {}
    for _, mapID in ipairs(dailyOrder) do
        local steps = {}
        for _, lock in ipairs(dailyByMap[mapID]) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = MapName(mapID) or L["TRACKER_PRESET_RARES_OTHER_ZONE"],
            steps = steps,
        })
    end
    if #noMap > 0 then
        local steps = {}
        for _, lock in ipairs(noMap) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = L["TRACKER_PRESET_RARES_OTHER_ZONE"],
            steps = steps,
        })
    end
    if #weekly > 0 then
        local steps = {}
        for _, lock in ipairs(weekly) do
            tinsert(steps, RareStep(lock))
        end
        tinsert(sections, {
            label = L["TRACKER_PRESET_MIDNIGHT_RARES_WEEKLY"],
            steps = steps,
        })
    end
    return sections
end

for _, preset in ipairs(SECTION_PRESETS) do
    if preset.id == "midnight_rares" then
        preset.buildSections = BuildMidnightRareSections
        break
    end
end

function TP:GetSectionPresets()
    return SECTION_PRESETS
end

function TP:GetProfessionPresets()
    return PROFESSION_PRESETS
end

function TP:BuildProfessionSection(profName)
    for _, prof in ipairs(PROFESSION_PRESETS) do
        if prof.name == profName then
            local displayName = self:GetProfessionDisplayName(prof)
            local section = {
                label = displayName,
                steps = {
                    {
                        label = format(L["TRACKER_P_PROF_SKILL"], displayName),
                        trackType = "prof_skill",
                        trackParams = { baseSkillLineID = prof.baseSkillLineID },
                        max = 100,
                        noMax = true,
                    },
                },
            }

            if prof.currencyConc then
                tinsert(section.steps, {
                    label = L["TRACKER_P_CONCENTRATION"],
                    trackType = "prof_concentration",
                    trackParams = { currencyID = prof.currencyConc },
                    max = 1000,
                    noMax = true,
                })
            end

            if prof.skillVariant then
                tinsert(section.steps, {
                    label = L["TRACKER_P_KNOWLEDGE"],
                    trackType = "prof_knowledge",
                    trackParams = { skillLineVariantID = prof.skillVariant },
                    max = 0,
                    noMax = true,
                })
            end

            tinsert(section.steps, {
                label = L["TRACKER_P_WEEKLY_QUEST"],
                trackType = "manual",
                max = 1,
                resetOverride = "weekly",
            })

            tinsert(section.steps, {
                label = L["TRACKER_P_TREATISE"],
                trackType = "manual",
                max = 1,
                resetOverride = "weekly",
            })

            return section
        end
    end
    return nil
end

function TP:CreateListFromPreset(presetID)
    local TD = ns.TrackerData
    if not TD then return nil end

    for _, preset in ipairs(SECTION_PRESETS) do
        if preset.id == presetID then
            local list = TD:CreateList({
                title = L[preset.titleKey],
                listType = preset.listType,
                category = preset.category or "General",
            })
            if not list then return nil end

            local sections = preset.sections or {}
            if preset.buildSections then
                sections = preset.buildSections()
            end
            for _, secData in ipairs(sections) do
                local sec = TD:AddSection(list.id, { label = ResolveLabel(secData) })
                if sec then
                    for _, stepData in ipairs(secData.steps or {}) do
                        TD:AddStep(list.id, sec.key, {
                            label = ResolveLabel(stepData),
                            description = ResolveDesc(stepData),
                            trackType = stepData.trackType or "manual",
                            trackParams = stepData.trackParams or {},
                            max = stepData.max or 1,
                            noMax = stepData.noMax or false,
                            resetOverride = stepData.resetOverride,
                            mapID = stepData.mapID,
                            coordX = stepData.coordX,
                            coordY = stepData.coordY,
                        })
                    end
                end
            end

            if preset.listType == "farmvalue" then
                list.farmPanel = { mode = "watchlist", items = {} }
            end

            return list
        end
    end
    return nil
end

function TP:CreateProfessionList(professions)
    local TD = ns.TrackerData
    if not TD then return nil end
    if not professions or #professions == 0 then return nil end

    local list = TD:CreateList({
        title = L["TRACKER_QS_PROF_TITLE"],
        listType = "weekly",
        category = "Profession",
    })
    if not list then return nil end

    for _, profName in ipairs(professions) do
        local secData = self:BuildProfessionSection(profName)
        if secData then
            local sec = TD:AddSection(list.id, { label = secData.label })
            if sec then
                for _, stepData in ipairs(secData.steps or {}) do
                    TD:AddStep(list.id, sec.key, {
                        label = stepData.label,
                        trackType = stepData.trackType or "manual",
                        trackParams = stepData.trackParams or {},
                        max = stepData.max or 1,
                        noMax = stepData.noMax or false,
                        resetOverride = stepData.resetOverride,
                    })
                end
            end
        end
    end

    return list
end

local function BuildQuestIDRange(startID, endID, step)
    step = step or 1
    local ids = {}
    for qid = startID, endID, step do
        ids[#ids + 1] = qid
    end
    return ids
end

local function MergeQuestIDs(...)
    local result = {}
    for i = 1, select("#", ...) do
        local tbl = select(i, ...)
        for _, id in ipairs(tbl) do
            result[#result + 1] = id
        end
    end
    return result
end

local PREY_NORMAL_QUESTS = BuildQuestIDRange(91095, 91124)
local PREY_HARD_QUESTS = MergeQuestIDs(BuildQuestIDRange(91210, 91242, 2), BuildQuestIDRange(91243, 91255))
local PREY_NIGHTMARE_QUESTS = MergeQuestIDs(BuildQuestIDRange(91211, 91241, 2), BuildQuestIDRange(91256, 91269))

local BUNDLED_GUIDES = {
    {
        id = "bundled_tracker_howto",
        version = 1,
        data = {
            titleKey = "TRACKER_P_HOWTO_TITLE",
            descKey = "TRACKER_P_HOWTO_DESC",
            listType = "guide",
            category = "General",
            sections = {
                {
                    labelKey = "TRACKER_P_GETTING_STARTED",
                    steps = {
                        {
                            labelKey = "TRACKER_P_LIST_TYPES",
                            descKey = "TRACKER_P_LIST_TYPES_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_FIRST_LIST",
                            descKey = "TRACKER_P_FIRST_LIST_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_AUTOTRACK",
                            descKey = "TRACKER_P_AUTOTRACK_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                    },
                },
                {
                    labelKey = "TRACKER_P_ADVANCED",
                    steps = {
                        {
                            labelKey = "TRACKER_P_PINNED",
                            descKey = "TRACKER_P_PINNED_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_WAYPOINTS",
                            descKey = "TRACKER_P_WAYPOINTS_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_IMPORT_EXPORT",
                            descKey = "TRACKER_P_IMPORT_EXPORT_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                        {
                            labelKey = "TRACKER_P_PRESETS",
                            descKey = "TRACKER_P_PRESETS_DESC",
                            trackType = "manual",
                            max = 1,
                            objectives = {},
                        },
                    },
                },
            },
        },
    },
    {
        id = "bundled_moth_tracker",
        version = 2,
        data = {
            titleKey = "TRACKER_P_MOTH_TITLE",
            descKey = "TRACKER_P_MOTH_DESC",
            listType = "guide",
            category = "Collection",
            author = "OneWoW",
            sections = {
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 1, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 1, descKey = "TRACKER_P_HARATI_GATE", descN = 1, trackType = "renown", trackParams = { factionID = 2704, level = 1 }, max = 1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 1, description = "36.35, 48.39", trackType = "quest_account", trackParams = { questID = 92196 }, max = 1, mapID = 2413, coordX = 36.35, coordY = 48.39 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 3, description = "38.33, 47.44", trackType = "quest_account", trackParams = { questID = 92207 }, max = 1, mapID = 2413, coordX = 38.33, coordY = 47.44 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 5, description = "33.95, 44.04", trackType = "quest_account", trackParams = { questID = 92208 }, max = 1, mapID = 2413, coordX = 33.95, coordY = 44.04 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 6, description = "41.61, 40.12", trackType = "quest_account", trackParams = { questID = 92230 }, max = 1, mapID = 2413, coordX = 41.61, coordY = 40.12 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 13, description = "50.35, 33.6", trackType = "quest_account", trackParams = { questID = 92232 }, max = 1, mapID = 2413, coordX = 50.35, coordY = 33.6 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 15, description = "55.14, 32.88", trackType = "quest_account", trackParams = { questID = 92227 }, max = 1, mapID = 2413, coordX = 55.14, coordY = 32.88 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 17, description = "55.0, 27.55", trackType = "quest_account", trackParams = { questID = 92199 }, max = 1, mapID = 2413, coordX = 55, coordY = 27.55 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 21, description = "49.88, 25.51", trackType = "quest_account", trackParams = { questID = 92198 }, max = 1, mapID = 2413, coordX = 49.88, coordY = 25.51 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 23, description = "46.38, 24.88", trackType = "quest_account", trackParams = { questID = 92225 }, max = 1, mapID = 2413, coordX = 46.38, coordY = 24.88 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 25, description = "41.59, 27.44", trackType = "quest_account", trackParams = { questID = 92301 }, max = 1, mapID = 2413, coordX = 41.59, coordY = 27.44 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 29, description = "36.11, 26.39", trackType = "quest_account", trackParams = { questID = 92197 }, max = 1, mapID = 2413, coordX = 36.11, coordY = 26.39 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 30, description = "40.44, 34.46", trackType = "quest_account", trackParams = { questID = 92300 }, max = 1, mapID = 2413, coordX = 40.44, coordY = 34.46 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 32, description = "47.63, 46.96", trackType = "quest_account", trackParams = { questID = 92231 }, max = 1, mapID = 2413, coordX = 47.63, coordY = 46.96 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 35, description = "52.93, 50.65", trackType = "quest_account", trackParams = { questID = 92214 }, max = 1, mapID = 2413, coordX = 52.93, coordY = 50.65 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 38, description = "53.76, 59.1", trackType = "quest_account", trackParams = { questID = 92229 }, max = 1, mapID = 2413, coordX = 53.76, coordY = 59.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 40, description = "59.44, 54.33", trackType = "quest_account", trackParams = { questID = 92206 }, max = 1, mapID = 2413, coordX = 59.44, coordY = 54.33 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 43, description = "60.34, 48.58", trackType = "quest_account", trackParams = { questID = 92209 }, max = 1, mapID = 2413, coordX = 60.34, coordY = 48.58 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 46, description = "59.98, 43.05", trackType = "quest_account", trackParams = { questID = 92305 }, max = 1, mapID = 2413, coordX = 59.98, coordY = 43.05 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 54, description = "56.58, 47.65", trackType = "quest_account", trackParams = { questID = 92299 }, max = 1, mapID = 2413, coordX = 56.58, coordY = 47.65 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 56, description = "50.63, 40.62", trackType = "quest_account", trackParams = { questID = 92302 }, max = 1, mapID = 2413, coordX = 50.63, coordY = 40.62 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 58, description = "62.34, 37.14", trackType = "quest_account", trackParams = { questID = 92226 }, max = 1, mapID = 2413, coordX = 62.34, coordY = 37.14 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 61, description = "69.03, 31.2", trackType = "quest_account", trackParams = { questID = 92304 }, max = 1, mapID = 2413, coordX = 69.03, coordY = 31.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 63, description = "65.43, 27.12", trackType = "quest_account", trackParams = { questID = 92303 }, max = 1, mapID = 2413, coordX = 65.43, coordY = 27.12 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 68, description = "68.69, 36.33", trackType = "quest_account", trackParams = { questID = 92233 }, max = 1, mapID = 2413, coordX = 68.69, coordY = 36.33 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 76, description = "71.38, 58.63", trackType = "quest_account", trackParams = { questID = 92215 }, max = 1, mapID = 2413, coordX = 71.38, coordY = 58.63 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 79, description = "66.3, 62.82", trackType = "quest_account", trackParams = { questID = 92200 }, max = 1, mapID = 2413, coordX = 66.3, coordY = 62.82 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 83, description = "66.96, 56.57", trackType = "quest_account", trackParams = { questID = 92228 }, max = 1, mapID = 2413, coordX = 66.96, coordY = 56.57 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 86, description = "67.73, 68.86", trackType = "quest_account", trackParams = { questID = 92306 }, max = 1, mapID = 2413, coordX = 67.73, coordY = 68.86 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 89, description = "50.26, 69.66", trackType = "quest_account", trackParams = { questID = 92234 }, max = 1, mapID = 2413, coordX = 50.26, coordY = 69.66 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 92, description = "49.26, 75.52", trackType = "quest_account", trackParams = { questID = 92235 }, max = 1, mapID = 2413, coordX = 49.26, coordY = 75.52 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 95, description = "52.41, 80.78", trackType = "quest_account", trackParams = { questID = 92205 }, max = 1, mapID = 2413, coordX = 52.41, coordY = 80.78 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 98, description = "42.19, 66.51", trackType = "quest_account", trackParams = { questID = 92204 }, max = 1, mapID = 2413, coordX = 42.19, coordY = 66.51 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 103, description = "32.06, 67.08", trackType = "quest_account", trackParams = { questID = 92213 }, max = 1, mapID = 2413, coordX = 32.06, coordY = 67.08 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 106, description = "30.31, 73.39", trackType = "quest_account", trackParams = { questID = 92211 }, max = 1, mapID = 2413, coordX = 30.31, coordY = 73.39 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 107, description = "33.37, 75.61", trackType = "quest_account", trackParams = { questID = 92202 }, max = 1, mapID = 2413, coordX = 33.37, coordY = 75.61 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 110, description = "31.84, 81.76", trackType = "quest_account", trackParams = { questID = 92203 }, max = 1, mapID = 2413, coordX = 31.84, coordY = 81.76 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 111, description = "32.62, 84.77", trackType = "quest_account", trackParams = { questID = 92212 }, max = 1, mapID = 2413, coordX = 32.62, coordY = 84.77 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 114, description = "33.37, 63.49", trackType = "quest_account", trackParams = { questID = 92201 }, max = 1, mapID = 2413, coordX = 33.37, coordY = 63.49 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 118, description = "43.21, 53.65", trackType = "quest_account", trackParams = { questID = 92210 }, max = 1, mapID = 2413, coordX = 43.21, coordY = 53.65 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 120, description = "48.54, 55.35", trackType = "quest_account", trackParams = { questID = 92307 }, max = 1, mapID = 2413, coordX = 48.54, coordY = 55.35 },
                    },
                },
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 4, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 4, descKey = "TRACKER_P_HARATI_GATE", descN = 4, trackType = "renown", trackParams = { factionID = 2704, level = 4 }, max = 4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 2, description = "36.97, 48.3", trackType = "quest_account", trackParams = { questID = 92256 }, max = 1, mapID = 2413, coordX = 36.97, coordY = 48.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 7, description = "43.06, 39.45", trackType = "quest_account", trackParams = { questID = 92224 }, max = 1, mapID = 2413, coordX = 43.06, coordY = 39.45 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 8, description = "43.26, 40.35", trackType = "quest_account", trackParams = { questID = 92242 }, max = 1, mapID = 2413, coordX = 43.26, coordY = 40.35 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 9, description = "44.02, 38.12", trackType = "quest_account", trackParams = { questID = 92223 }, max = 1, mapID = 2413, coordX = 44.02, coordY = 38.12 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 10, description = "41.95, 37.72", trackType = "quest_account", trackParams = { questID = 92241 }, max = 1, mapID = 2413, coordX = 41.95, coordY = 37.72 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 11, description = "44.78, 35.69", trackType = "quest_account", trackParams = { questID = 92236 }, max = 1, mapID = 2413, coordX = 44.78, coordY = 35.69 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 16, description = "58.67, 30.2", trackType = "quest_account", trackParams = { questID = 92238 }, max = 1, mapID = 2413, coordX = 58.67, coordY = 30.2 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 26, description = "42.19, 22.26", trackType = "quest_account", trackParams = { questID = 92259 }, max = 1, mapID = 2413, coordX = 42.19, coordY = 22.26 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 33, description = "46.86, 48.47", trackType = "quest_account", trackParams = { questID = 92243 }, max = 1, mapID = 2413, coordX = 46.86, coordY = 48.47 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 34, description = "48.27, 50.58", trackType = "quest_account", trackParams = { questID = 92251 }, max = 1, mapID = 2413, coordX = 48.27, coordY = 50.58 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 36, description = "54.49, 52.06", trackType = "quest_account", trackParams = { questID = 92258 }, max = 1, mapID = 2413, coordX = 54.49, coordY = 52.06 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 42, description = "61.24, 50.46", trackType = "quest_account", trackParams = { questID = 92252 }, max = 1, mapID = 2413, coordX = 61.24, coordY = 50.46 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 44, description = "60.72, 45.4", trackType = "quest_account", trackParams = { questID = 92253 }, max = 1, mapID = 2413, coordX = 60.72, coordY = 45.4 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 45, description = "62.49, 44.32", trackType = "quest_account", trackParams = { questID = 92254 }, max = 1, mapID = 2413, coordX = 62.49, coordY = 44.32 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 47, description = "62.43, 40.85", trackType = "quest_account", trackParams = { questID = 92245 }, max = 1, mapID = 2413, coordX = 62.43, coordY = 40.85 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 48, description = "63.74, 41.45", trackType = "quest_account", trackParams = { questID = 92216 }, max = 1, mapID = 2413, coordX = 63.74, coordY = 41.45 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 49, description = "65.89, 44.71", trackType = "quest_account", trackParams = { questID = 92261 }, max = 1, mapID = 2413, coordX = 65.89, coordY = 44.71 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 53, description = "63.99, 48.63", trackType = "quest_account", trackParams = { questID = 92262 }, max = 1, mapID = 2413, coordX = 63.99, coordY = 48.63 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 55, description = "54.49, 38.85", trackType = "quest_account", trackParams = { questID = 92255 }, max = 1, mapID = 2413, coordX = 54.49, coordY = 38.85 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 57, description = "61.42, 37.12", trackType = "quest_account", trackParams = { questID = 92244 }, max = 1, mapID = 2413, coordX = 61.42, coordY = 37.12 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 59, description = "61.28, 35.17", trackType = "quest_account", trackParams = { questID = 92217 }, max = 1, mapID = 2413, coordX = 61.28, coordY = 35.17 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 64, description = "67.97, 19.99", trackType = "quest_account", trackParams = { questID = 92257 }, max = 1, mapID = 2413, coordX = 67.97, coordY = 19.99 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 65, description = "60.34, 17.77", trackType = "quest_account", trackParams = { questID = 92222 }, max = 1, mapID = 2413, coordX = 60.34, coordY = 17.77 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 67, description = "51.38, 20.32", trackType = "quest_account", trackParams = { questID = 92237 }, max = 1, mapID = 2413, coordX = 51.38, coordY = 20.32 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 70, description = "72.87, 37.19", trackType = "quest_account", trackParams = { questID = 92260 }, max = 1, mapID = 2413, coordX = 72.87, coordY = 37.19 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 74, description = "74.0, 57.23", trackType = "quest_account", trackParams = { questID = 92220 }, max = 1, mapID = 2413, coordX = 74, coordY = 57.23 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 75, description = "71.71, 58.82", trackType = "quest_account", trackParams = { questID = 92221 }, max = 1, mapID = 2413, coordX = 71.71, coordY = 58.82 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 77, description = "73.71, 61.73", trackType = "quest_account", trackParams = { questID = 92240 }, max = 1, mapID = 2413, coordX = 73.71, coordY = 61.73 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 81, description = "62.49, 58.67", trackType = "quest_account", trackParams = { questID = 92263 }, max = 1, mapID = 2413, coordX = 62.49, coordY = 58.67 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 82, description = "65.3, 57.74", trackType = "quest_account", trackParams = { questID = 92264 }, max = 1, mapID = 2413, coordX = 65.3, coordY = 57.74 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 85, description = "73.71, 68.3", trackType = "quest_account", trackParams = { questID = 92239 }, max = 1, mapID = 2413, coordX = 73.71, coordY = 68.3 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 87, description = "55.79, 66.64", trackType = "quest_account", trackParams = { questID = 92218 }, max = 1, mapID = 2413, coordX = 55.79, coordY = 66.64 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 88, description = "55.61, 64.29", trackType = "quest_account", trackParams = { questID = 92219 }, max = 1, mapID = 2413, coordX = 55.61, coordY = 64.29 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 93, description = "51.88, 76.62", trackType = "quest_account", trackParams = { questID = 92250 }, max = 1, mapID = 2413, coordX = 51.88, coordY = 76.62 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 99, description = "41.34, 66.13", trackType = "quest_account", trackParams = { questID = 92246 }, max = 1, mapID = 2413, coordX = 41.34, coordY = 66.13 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 101, description = "41.34, 68.07", trackType = "quest_account", trackParams = { questID = 92265 }, max = 1, mapID = 2413, coordX = 41.34, coordY = 68.07 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 108, description = "35.89, 74.26", trackType = "quest_account", trackParams = { questID = 92247 }, max = 1, mapID = 2413, coordX = 35.89, coordY = 74.26 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 109, description = "36.09, 81.44", trackType = "quest_account", trackParams = { questID = 92249 }, max = 1, mapID = 2413, coordX = 36.09, coordY = 81.44 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 113, description = "30.8, 63.65", trackType = "quest_account", trackParams = { questID = 92248 }, max = 1, mapID = 2413, coordX = 30.8, coordY = 63.65 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 116, description = "39.09, 55.1", trackType = "quest_account", trackParams = { questID = 92266 }, max = 1, mapID = 2413, coordX = 39.09, coordY = 55.1 },
                    },
                },
                {
                    labelKey = "TRACKER_P_RENOWN_MOTHS", labelN = 9, labelN2 = 40,
                    steps = {
                        { labelKey = "TRACKER_P_REACH_HARATI", labelN = 9, descKey = "TRACKER_P_HARATI_GATE", descN = 9, trackType = "renown", trackParams = { factionID = 2704, level = 9 }, max = 9 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 4, description = "34.61, 48.54", trackType = "quest_account", trackParams = { questID = 92295 }, max = 1, mapID = 2413, coordX = 34.61, coordY = 48.54 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 12, description = "47.73, 32.85", trackType = "quest_account", trackParams = { questID = 92268 }, max = 1, mapID = 2413, coordX = 47.73, coordY = 32.85 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 14, description = "54.54, 31.76", trackType = "quest_account", trackParams = { questID = 92270 }, max = 1, mapID = 2413, coordX = 54.54, coordY = 31.76 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 18, description = "52.42, 29.21", trackType = "quest_account", trackParams = { questID = 92269 }, max = 1, mapID = 2413, coordX = 52.42, coordY = 29.21 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 19, description = "48.49, 28.27", trackType = "quest_account", trackParams = { questID = 92283 }, max = 1, mapID = 2413, coordX = 48.49, coordY = 28.27 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 20, description = "48.55, 26.23", trackType = "quest_account", trackParams = { questID = 92293 }, max = 1, mapID = 2413, coordX = 48.55, coordY = 26.23 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 22, description = "47.76, 23.38", trackType = "quest_account", trackParams = { questID = 92284 }, max = 1, mapID = 2413, coordX = 47.76, coordY = 23.38 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 24, description = "43.18, 27.34", trackType = "quest_account", trackParams = { questID = 92278 }, max = 1, mapID = 2413, coordX = 43.18, coordY = 27.34 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 27, description = "39.21, 18.35", trackType = "quest_account", trackParams = { questID = 92297 }, max = 1, mapID = 2413, coordX = 39.21, coordY = 18.35 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 28, description = "34.63, 24.22", trackType = "quest_account", trackParams = { questID = 92285 }, max = 1, mapID = 2413, coordX = 34.63, coordY = 24.22 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 31, description = "44.43, 45.18", trackType = "quest_account", trackParams = { questID = 92286 }, max = 1, mapID = 2413, coordX = 44.43, coordY = 45.18 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 37, description = "53.01, 55.98", trackType = "quest_account", trackParams = { questID = 92277 }, max = 1, mapID = 2413, coordX = 53.01, coordY = 55.98 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 39, description = "56.58, 57.16", trackType = "quest_account", trackParams = { questID = 92309 }, max = 1, mapID = 2413, coordX = 56.58, coordY = 57.16 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 41, description = "62.51, 53.75", trackType = "quest_account", trackParams = { questID = 92311 }, max = 1, mapID = 2413, coordX = 62.51, coordY = 53.75 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 50, description = "67.04, 48.39", trackType = "quest_account", trackParams = { questID = 92272 }, max = 1, mapID = 2413, coordX = 67.04, coordY = 48.39 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 51, description = "69.44, 48.98", trackType = "quest_account", trackParams = { questID = 92315 }, max = 1, mapID = 2413, coordX = 69.44, coordY = 48.98 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 52, description = "65.14, 50.85", trackType = "quest_account", trackParams = { questID = 92289 }, max = 1, mapID = 2413, coordX = 65.14, coordY = 50.85 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 60, description = "66.5, 33.1", trackType = "quest_account", trackParams = { questID = 92279 }, max = 1, mapID = 2413, coordX = 66.5, coordY = 33.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 62, description = "68.25, 27.78", trackType = "quest_account", trackParams = { questID = 92281 }, max = 1, mapID = 2413, coordX = 68.25, coordY = 27.78 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 66, description = "56.02, 24.52", trackType = "quest_account", trackParams = { questID = 92282 }, max = 1, mapID = 2413, coordX = 56.02, coordY = 24.52 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 69, description = "71.17, 39.1", trackType = "quest_account", trackParams = { questID = 92271 }, max = 1, mapID = 2413, coordX = 71.17, coordY = 39.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 71, description = "72.04, 33.14", trackType = "quest_account", trackParams = { questID = 92280 }, max = 1, mapID = 2413, coordX = 72.04, coordY = 33.14 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 72, description = "75.83, 50.15", trackType = "quest_account", trackParams = { questID = 92316 }, max = 1, mapID = 2413, coordX = 75.83, coordY = 50.15 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 73, description = "74.09, 53.39", trackType = "quest_account", trackParams = { questID = 92310 }, max = 1, mapID = 2413, coordX = 74.09, coordY = 53.39 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 78, description = "69.35, 62.94", trackType = "quest_account", trackParams = { questID = 92292 }, max = 1, mapID = 2413, coordX = 69.35, coordY = 62.94 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 80, description = "62.57, 64.63", trackType = "quest_account", trackParams = { questID = 92290 }, max = 1, mapID = 2413, coordX = 62.57, coordY = 64.63 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 84, description = "71.73, 67.45", trackType = "quest_account", trackParams = { questID = 92291 }, max = 1, mapID = 2413, coordX = 71.73, coordY = 67.45 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 90, description = "49.04, 70.69", trackType = "quest_account", trackParams = { questID = 92294 }, max = 1, mapID = 2413, coordX = 49.04, coordY = 70.69 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 91, description = "46.1, 71.84", trackType = "quest_account", trackParams = { questID = 92276 }, max = 1, mapID = 2413, coordX = 46.1, coordY = 71.84 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 94, description = "50.1, 80.17", trackType = "quest_account", trackParams = { questID = 92275 }, max = 1, mapID = 2413, coordX = 50.1, coordY = 80.17 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 96, description = "54.0, 73.03", trackType = "quest_account", trackParams = { questID = 92274 }, max = 1, mapID = 2413, coordX = 54, coordY = 73.03 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 97, description = "47.24, 66.1", trackType = "quest_account", trackParams = { questID = 92267 }, max = 1, mapID = 2413, coordX = 47.24, coordY = 66.1 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 100, description = "41.06, 67.35", trackType = "quest_account", trackParams = { questID = 92314 }, max = 1, mapID = 2413, coordX = 41.06, coordY = 67.35 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 102, description = "34.48, 68.99", trackType = "quest_account", trackParams = { questID = 92296 }, max = 1, mapID = 2413, coordX = 34.48, coordY = 68.99 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 104, description = "28.83, 66.91", trackType = "quest_account", trackParams = { questID = 92312 }, max = 1, mapID = 2413, coordX = 28.83, coordY = 66.91 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 105, description = "27.39, 70.32", trackType = "quest_account", trackParams = { questID = 92287 }, max = 1, mapID = 2413, coordX = 27.39, coordY = 70.32 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 112, description = "29.84, 87.65", trackType = "quest_account", trackParams = { questID = 92288 }, max = 1, mapID = 2413, coordX = 29.84, coordY = 87.65 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 115, description = "39.36, 61.37", trackType = "quest_account", trackParams = { questID = 92308 }, max = 1, mapID = 2413, coordX = 39.36, coordY = 61.37 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 117, description = "40.88, 51.52", trackType = "quest_account", trackParams = { questID = 92313 }, max = 1, mapID = 2413, coordX = 40.88, coordY = 51.52 },
                        { labelKey = "TRACKER_P_MOTH", labelN = 119, description = "45.01, 58.08", trackType = "quest_account", trackParams = { questID = 92273 }, max = 1, mapID = 2413, coordX = 45.01, coordY = 58.08 },
                    },
                },
            },
        },
    },
    {
        id = "bundled_midnight_routine",
        version = 4,
        data = {
            titleKey = "TRACKER_P_MIDNIGHT_TITLE",
            descKey = "TRACKER_P_MIDNIGHT_DESC",
            listType = "weekly",
            category = "General",
            author = "OneWoW",
            sections = {
                {
                    labelKey = "TRACKER_P_WEEKLY_QUESTS",
                    steps = {
                        { labelKey = "TRACKER_P_ABUNDANCE", trackType = "quest", trackParams = { questID = 89507 }, max = 1 },
                        { labelKey = "TRACKER_P_LOST_LEGENDS", trackType = "quest", trackParams = { questID = 89268 }, max = 1 },
                        { labelKey = "TRACKER_P_HIGH_ESTEEM", trackType = "quest", trackParams = { questID = 91629 }, max = 1 },
                        { labelKey = "TRACKER_P_FAVOR_COURT", descKey = "TRACKER_P_FAVOR_COURT_DESC", trackType = "quest", trackParams = { questID = 89289 }, max = 1 },
                        { labelKey = "TRACKER_P_SALTHERIL", trackType = "quest_pool", trackParams = { questIDs = { 93889, 91966 }, pick = 1 }, max = 1 },
                        { labelKey = "TRACKER_P_FORTIFY", trackType = "quest_pool", trackParams = { questIDs = { 90575, 90576, 90574, 90573 }, pick = 1 }, max = 1 },
                        { labelKey = "TRACKER_P_STAND_GROUND", trackType = "quest", trackParams = { questID = 94581 }, max = 1 },
                        { labelKey = "TRACKER_P_UNITY_VOID", descKey = "TRACKER_P_UNITY_VOID_DESC", trackType = "quest_pool", trackParams = { questIDs = { 93744, 93909, 93911, 93912, 93910 }, pick = 1 }, max = 1 },
                        { labelKey = "TRACKER_P_SPECIAL_ASSIGN", descKey = "TRACKER_P_SPECIAL_ASSIGN_DESC", trackType = "quest_pool", trackParams = { questIDs = { 91390, 91796, 92063, 92139, 92145, 93013, 93244, 93438 }, pick = 1 }, max = 1 },
                    },
                },
                {
                    labelKey = "TRACKER_P_GREAT_VAULT",
                    steps = {
                        { labelKey = "TRACKER_P_RAID_2", trackType = "vault_raid", max = 2 },
                        { labelKey = "TRACKER_P_RAID_4", trackType = "vault_raid", max = 4 },
                        { labelKey = "TRACKER_P_RAID_6", trackType = "vault_raid", max = 6 },
                        { labelKey = "TRACKER_P_DUNGEON_1", trackType = "vault_dungeon", max = 1 },
                        { labelKey = "TRACKER_P_DUNGEON_4", trackType = "vault_dungeon", max = 4 },
                        { labelKey = "TRACKER_P_DUNGEON_8", trackType = "vault_dungeon", max = 8 },
                        { labelKey = "TRACKER_P_WORLD_2", trackType = "vault_world", max = 2 },
                        { labelKey = "TRACKER_P_WORLD_4", trackType = "vault_world", max = 4 },
                        { labelKey = "TRACKER_P_WORLD_8", trackType = "vault_world", max = 8 },
                    },
                },
                {
                    labelKey = "TRACKER_P_CRESTS",
                    steps = {
                        { labelKey = "TRACKER_P_ADV_MISTCREST", trackType = "currency", trackParams = { currencyID = 3442 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_VET_MISTCREST", trackType = "currency", trackParams = { currencyID = 3443 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_CHAMP_MISTCREST", trackType = "currency", trackParams = { currencyID = 3444 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_HERO_MISTCREST", trackType = "currency", trackParams = { currencyID = 3445 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_MYTH_MISTCREST", trackType = "currency", trackParams = { currencyID = 3446 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_COFFER_SHARDS", trackType = "currency", trackParams = { currencyID = 3310 }, max = 0, noMax = true },
                    },
                },
                {
                    labelKey = "TRACKER_P_PREY_SYSTEM",
                    steps = {
                        { labelKey = "TRACKER_P_NORMAL_HUNTS", descKey = "TRACKER_P_HUNTS_NORMAL_DESC", trackType = "quest_pool", trackParams = { questIDs = PREY_NORMAL_QUESTS, pick = 4 }, max = 4 },
                        { labelKey = "TRACKER_P_HARD_HUNTS", descKey = "TRACKER_P_HUNTS_HARD_DESC", trackType = "quest_pool", trackParams = { questIDs = PREY_HARD_QUESTS, pick = 4 }, max = 4 },
                        { labelKey = "TRACKER_P_NIGHTMARE_HUNTS", descKey = "TRACKER_P_HUNTS_NIGHTMARE_DESC", trackType = "quest_pool", trackParams = { questIDs = PREY_NIGHTMARE_QUESTS, pick = 4 }, max = 4 },
                        { labelKey = "TRACKER_P_REMNANTS_ANGUISH", trackType = "currency", trackParams = { currencyID = 3392 }, max = 0, noMax = true },
                    },
                },
                {
                    labelKey = "TRACKER_P_PVP_CURRENCIES",
                    steps = {
                        { labelKey = "TRACKER_P_HONOR", trackType = "currency", trackParams = { currencyID = 1792 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_CONQUEST", trackType = "currency", trackParams = { currencyID = 1602 }, max = 0, noMax = true },
                        { labelKey = "TRACKER_P_BLOODY_TOKENS", trackType = "currency", trackParams = { currencyID = 2123 }, max = 0, noMax = true },
                    },
                },
                {
                    labelKey = "TRACKER_P_PVP_WEEKLIES",
                    steps = {
                        { labelKey = "TRACKER_P_SPARKS_WAR", trackType = "quest_pool", trackParams = { questIDs = { 93424, 93425 }, pick = 1 }, max = 1 },
                        { labelKey = "TRACKER_P_PRESERVE_SOLO", trackType = "quest", trackParams = { questID = 80185 }, max = 1 },
                        { labelKey = "TRACKER_P_PRESERVE_SKIRMISH", trackType = "quest", trackParams = { questID = 80187 }, max = 1 },
                        { labelKey = "TRACKER_P_PRESERVE_ARENAS", trackType = "quest", trackParams = { questID = 80188 }, max = 1 },
                        { labelKey = "TRACKER_P_PRESERVE_BG", trackType = "quest", trackParams = { questID = 80184 }, max = 1 },
                    },
                },
                {
                    labelKey = "TRACKER_P_DELVES",
                    steps = {
                        { labelKey = "TRACKER_P_CALL_DELVES", trackType = "quest", trackParams = { questID = 84776 }, max = 1 },
                        { labelKey = "TRACKER_P_MIDNIGHT_DELVES", descKey = "TRACKER_P_MIDNIGHT_DELVES_DESC", trackType = "quest", trackParams = { questID = 93909 }, max = 1 },
                        { labelKey = "TRACKER_P_NULLAEUS", trackType = "quest", trackParams = { questID = 93525 }, max = 1 },
                    },
                },
                {
                    labelKey = "TRACKER_P_RENOWN",
                    steps = {
                        { labelKey = "TRACKER_P_SILVERMOON_COURT", trackType = "renown", trackParams = { factionID = 2710, level = 20 }, max = 20 },
                        { labelKey = "TRACKER_P_AMANI", trackType = "renown", trackParams = { factionID = 2696, level = 20 }, max = 20 },
                        { labelKey = "TRACKER_P_HARATI", trackType = "renown", trackParams = { factionID = 2704, level = 20 }, max = 20 },
                        { labelKey = "TRACKER_P_SINGULARITY", trackType = "renown", trackParams = { factionID = 2699, level = 20 }, max = 20 },
                    },
                },
            },
        },
    },
}


local function ResolveBundledData(src)
    local data = {
        title = ResolveTitle(src),
        description = ResolveDesc(src) or "",
        listType = src.listType,
        category = src.category,
        author = src.author,
        sections = {},
    }
    for _, secData in ipairs(src.sections) do
        local sec = {
            label = ResolveLabel(secData),
            steps = {},
        }
        for _, stepData in ipairs(secData.steps or {}) do
            tinsert(sec.steps, {
                label = ResolveLabel(stepData),
                description = ResolveDesc(stepData),
                trackType = stepData.trackType,
                trackParams = stepData.trackParams,
                max = stepData.max,
                noMax = stepData.noMax,
                optional = stepData.optional,
                faction = stepData.faction,
                mapID = stepData.mapID,
                coordX = stepData.coordX,
                coordY = stepData.coordY,
                waypointRadius = stepData.waypointRadius,
                objectives = stepData.objectives,
            })
        end
        tinsert(data.sections, sec)
    end
    return data
end

function TP:LoadBundledContent()
    local TD = ns.TrackerData
    if not TD then return end

    local db = ns.db
    local versions = db.global.trackerBundledVersions
    local deleted = db.global.trackerBundledDeleted

    for _, bundled in ipairs(BUNDLED_GUIDES) do
        if not deleted[bundled.id] then
            local existing = nil
            local lists = TD:GetListsDB()
            for _, list in pairs(lists) do
                if list._bundledID == bundled.id then
                    existing = list
                    break
                end
            end

            local currentVer = versions[bundled.id] or 0
            local missing = not existing
            local outdated = existing and bundled.version > currentVer
            if missing or outdated then
                if existing then
                    TD:RemoveList(existing.id)
                end

                local list = nil
                if bundled.data then
                    list = TD:CreateListFromParsed(ResolveBundledData(bundled.data))
                elseif bundled.importString then
                    list = TD:ImportList(bundled.importString)
                end

                if list then
                    list._bundledID = bundled.id
                    list.author = bundled.data and bundled.data.author or list.author or "OneWoW"
                    versions[bundled.id] = bundled.version
                end
            end
        end
    end
end

function TP:OnBundledDeleted(bundledID)
    ns.db.global.trackerBundledDeleted[bundledID] = true
end

function TP:RestoreBundledContent()
    local db = ns.db
    wipe(db.global.trackerBundledVersions)
    wipe(db.global.trackerBundledDeleted)
    self:LoadBundledContent()
end
