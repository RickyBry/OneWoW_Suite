local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
ns.UI = ns.UI or {}

local HEADER_HEIGHT = 30
local DUNGEON_ICON_FALLBACK = "Interface\\Icons\\INV_Misc_Map01"
local CURRENCY_ICON_FALLBACK = "Interface\\Icons\\INV_Misc_QuestionMark"

local function GetSeasonData()
    return ns.SeasonData
end

local function GetSeasonDungeons()
    local sd = GetSeasonData()
    local list = sd.dungeons
    for _, dung in ipairs(list) do
        sd:ResolveDungeonMapID(dung)
    end
    return list
end

local function GetSeasonRaids()
    local sd = GetSeasonData()
    return (sd and sd.raids) or {}
end

local function GetRaidDifficulties(raid)
    local sd = GetSeasonData()
    if not sd then
        return {}
    end
    return sd:GetRaidDifficulties(raid)
end

local function RaidDisplayName(raid)
    local sd = GetSeasonData()
    if sd then
        local journalInstanceID = sd:ResolveRaid(raid)
        if journalInstanceID then
            local name = EJ_GetInstanceInfo(journalInstanceID)
            if name then
                return name
            end
        end
    end
    return raid.label
end

local function DifficultyDisplayName(diff)
    local name = GetDifficultyInfo(diff.id)
    if name and name ~= "" then
        return name
    end
    return diff.label
end

local CURRENCY_COL_WIDTH = 45

local function CurrencyDisplayName(id)
    local info = C_CurrencyInfo.GetCurrencyInfo(id)
    if info and info.name and info.name ~= "" then
        return info.name
    end
    return CURRENCY .. " " .. id
end

--- Progress Currencies columns follow the same effective list as collection.
local function GetCurrencyColumnDefs()
    local cols = {}
    local ids = ns:GetProgressList("trackedCurrencyIDs")
    for i = 1, #ids do
        local id = ids[i]
        table.insert(cols, {
            key = "cur_" .. id,
            currencyID = id,
            name = CurrencyDisplayName(id),
            width = CURRENCY_COL_WIDTH,
        })
    end
    return cols
end

local subTabState = {
    mythicplus = { sortColumn = nil, sortAscending = true, rows = {}, columns = {} },
    raids      = { sortColumn = nil, sortAscending = true, rows = {}, columns = {} },
    currencies = { sortColumn = nil, sortAscending = true, rows = {}, columns = {} },
    weekly     = { sortColumn = nil, sortAscending = true, rows = {}, columns = {} },
}
local currentSubTab = "mythicplus"

local function GetWeeklyActivitiesList()
    return ns:GetProgressList("weeklyActivityQuests")
end

local function GetWeeklyActivityLabel(entry)
    if entry.localeKey and L[entry.localeKey] then
        return L[entry.localeKey]
    end
    if entry.name then
        return entry.name
    end
    local ids = entry.questIDs
    if type(ids) == "table" and ids[1] then
        return C_QuestLog.GetTitleForQuestID(ids[1]) or entry.key or "?"
    end
    if entry.questID then
        return C_QuestLog.GetTitleForQuestID(entry.questID) or entry.key or "?"
    end
    return entry.key or "?"
end

local function GetWeeklyActivityCompleted(endgameData, activityKey)
    if not activityKey or not endgameData or not endgameData.weeklyActivities or not endgameData.weeklyActivities.activities then
        return false
    end
    local a = endgameData.weeklyActivities.activities[activityKey]
    return a and a.completed or false
end

local function GetWeeklyActivityCounts(endgameData)
    local activities = GetWeeklyActivitiesList()
    local done = 0
    local total = #activities
    for _, entry in ipairs(activities) do
        if GetWeeklyActivityCompleted(endgameData, entry.key) then
            done = done + 1
        end
    end
    return done, total
end

local function GetBestTimedRun(endgameData)
    if not endgameData or not endgameData.mythicPlus or not endgameData.mythicPlus.seasonBest then
        return nil, nil
    end
    local bestLevel = 0
    local bestMapID = nil
    for mapID, mapInfo in pairs(endgameData.mythicPlus.seasonBest) do
        if mapInfo.intime and mapInfo.intime.level and mapInfo.intime.level > bestLevel then
            bestLevel = mapInfo.intime.level
            bestMapID = mapID
        end
    end
    if bestLevel > 0 and bestMapID then
        return bestLevel, bestMapID
    end
    return nil, nil
end

local function GetBestRunString(endgameData)
    local level = GetBestTimedRun(endgameData)
    if not level then return "--" end
    return "+" .. level
end

local function GetBestRunFullString(endgameData)
    local level, mapID = GetBestTimedRun(endgameData)
    if not level then return nil end
    local mapName = mapID and C_ChallengeMode.GetMapUIInfo(mapID)
    if mapName then return "+" .. level .. " " .. mapName end
    return "+" .. level
end

local function ThemeWrap(key, text)
    local r, g, b = OneWoW_GUI:GetThemeColor(key)
    return string.format("|cFF%02x%02x%02x%s|r", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5), text)
end

local function VaultTypeStr(grid, panel, list, label)
    if not list or #list == 0 then
        grid:AddLine(panel, label .. ": --", "TEXT_SECONDARY")
        return
    end
    local fs = grid:AddLine(panel, "", "TEXT_PRIMARY")
    local function Paint()
        local painted = {}
        for _, act in ipairs(list) do
            local prog = act.progress or 0
            local thresh = act.threshold or 0
            if prog >= thresh and thresh > 0 then
                painted[#painted + 1] = ThemeWrap("TEXT_FEATURES_ENABLED", prog .. "/" .. thresh)
            else
                painted[#painted + 1] = prog .. "/" .. thresh
            end
        end
        fs:SetText(label .. ": " .. table.concat(painted, "  "))
    end
    OneWoW_GUI:BindThemePainter(fs, Paint)
end

local function GetVaultTrackTotal(list)
    if not list then return 0 end
    local highest = 0
    for _, act in ipairs(list) do
        local prog = act.progress or 0
        if prog > highest then highest = prog end
    end
    return highest
end

local function GetHoveredColumnKey(self, columns, contentFrame)
    local x = GetCursorPosition() / UIParent:GetEffectiveScale()
    local rowLeft = self:GetLeft()
    if not rowLeft then return nil end
    local relX = x - rowLeft
    local hdrRow = contentFrame.headerRow
    if hdrRow and hdrRow.columnButtons then
        for i, btn in ipairs(hdrRow.columnButtons) do
            if btn.columnX and btn.columnWidth then
                if relX >= btn.columnX and relX <= btn.columnX + btn.columnWidth then
                    if columns[i] then return columns[i].key end
                    return nil
                end
            end
        end
    end
    return nil
end

local function GetTrackedCurrencyData(endgameData)
    local lines = {}
    if endgameData and endgameData.currencies and endgameData.currencies.tracked then
        local order = {}
        for id, info in pairs(endgameData.currencies.tracked) do
            if info and info.name then
                table.insert(order, {id = id, info = info})
            end
        end
        table.sort(order, function(a, b) return (a.id or 0) < (b.id or 0) end)
        for _, entry in ipairs(order) do
            local info = entry.info
            local qty = info.quantity or 0
            local maxQty = info.maxQuantity or 0
            local weeklyEarned = info.quantityEarnedThisWeek
            local weeklyCap = info.maxWeeklyQuantity
            local displayStr
            if weeklyCap and weeklyCap > 0 then
                displayStr = (weeklyEarned or qty) .. "/" .. weeklyCap .. " " .. L["PROGRESS_THIS_WEEK"]
            elseif maxQty > 0 then
                displayStr = qty .. "/" .. maxQty
            else
                displayStr = tostring(qty)
            end
            table.insert(lines, {name = info.name, text = displayStr, qty = qty, cap = maxQty})
        end
    end
    return lines
end

local function GetVaultTypeString(endgameData, vaultType)
    if not endgameData or not endgameData.greatVault or not endgameData.greatVault.activities then
        return "--"
    end
    local list = endgameData.greatVault.activities[vaultType]
    if not list or #list == 0 then return "--" end
    local completed = 0
    local total = #list
    for _, act in ipairs(list) do
        if (act.threshold or 0) > 0 and (act.progress or 0) >= act.threshold then
            completed = completed + 1
        end
    end
    return completed .. "/" .. total
end

local function GetWorldBossKilled(endgameData)
    if not endgameData or not endgameData.worldBoss then return false, nil end
    local wb = endgameData.worldBoss
    if wb.questCompleted then
        return true, wb.questBossName
    end
    if wb.killedBosses and #wb.killedBosses > 0 then
        return true, wb.killedBosses[1].name
    end
    return false, nil
end

local function GetProgressSortValue(charKey, charData, sortColumn)
    local endgameDB = OneWoW_AltTracker_Endgame_API and OneWoW_AltTracker_Endgame_API.GetAllCharacters()
    local edg = endgameDB and endgameDB[charKey]

    if sortColumn == "name" then
        return charData.name or ""
    elseif sortColumn == "server" then
        return charData.realm or ""
    elseif sortColumn == "level" then
        return charData.level or 0
    elseif sortColumn == "ilvl" then
        return charData.itemLevel or 0
    elseif sortColumn == "rating" then
        return (edg and edg.mythicPlus and edg.mythicPlus.overallScore) or 0
    elseif sortColumn == "bestTime" then
        return GetBestTimedRun(edg) or 0
    elseif sortColumn == "keystone" then
        return (edg and edg.mythicPlus and edg.mythicPlus.currentKeystone and edg.mythicPlus.currentKeystone.level) or 0
    elseif sortColumn == "worldBoss" then
        return GetWorldBossKilled(edg) and 1 or 0
    elseif sortColumn:sub(1, 4) == "cur_" then
        local cid = tonumber(sortColumn:sub(5))
        if not edg or not edg.currencies or not edg.currencies.tracked then return 0 end
        local c = edg.currencies.tracked[cid]
        return c and (c.quantity or 0) or 0
    elseif sortColumn == "vaultRaid" then
        return GetVaultTypeString(edg, "raid")
    elseif sortColumn == "vaultDungeon" then
        return GetVaultTypeString(edg, "dungeon")
    elseif sortColumn == "vaultWorld" then
        return GetVaultTypeString(edg, "world")
    elseif sortColumn == "weeklyCount" then
        local done = GetWeeklyActivityCounts(edg)
        return done or 0
    elseif sortColumn:sub(1, 3) == "wa_" then
        return GetWeeklyActivityCompleted(edg, sortColumn:sub(4)) and 1 or 0
    elseif sortColumn:sub(1, 5) == "raid_" then
        local raidKey = sortColumn:sub(6)
        if edg and edg.raids and edg.raids.bosses and edg.raids.bosses[raidKey] then
            local prog = edg.raids.bosses[raidKey].progress or {}
            local best = 0
            for _, p in pairs(prog) do
                if p > best then best = p end
            end
            return best
        end
        return 0
    else
        for _, dung in ipairs(GetSeasonDungeons()) do
            if dung.key == sortColumn then
                if not edg or not edg.mythicPlus or not edg.mythicPlus.seasonBest then return 0 end
                local best = edg.mythicPlus.seasonBest[dung.mapID]
                if best and best.intime then return best.intime.level or 0 end
                return 0
            end
        end
        if ns.Fields:Get(sortColumn) then
            return ns.Fields:SortValue(sortColumn, charKey, charData)
        end
    end
    return charData.name or ""
end

local function GetSortedCharacters(subTabKey)
    if not OneWoW_AltTracker_Endgame_API then return {} end
    local state = subTabState[subTabKey]
    return ns.UI.GetSortedCharacters(GetProgressSortValue, state.sortColumn, state.sortAscending)
end

local function UpdateCharServerMinWidths(contentFrame, allChars)
    local cols = contentFrame.headerRow and contentFrame.headerRow.columns
    if not cols then return end

    local nameIdx, serverIdx = nil, nil
    for i, c in ipairs(cols) do
        if c.key == "name" then nameIdx = i
        elseif c.key == "server" then serverIdx = i end
    end

    local maxName = 0
    local maxServer = 0
    for _, charInfo in ipairs(allChars) do
        local charData = charInfo.data or {}
        local nameW = ns.UI.RosterNameWidth(charInfo.key, charData)
        if nameW > maxName then maxName = nameW end
        local serverW = OneWoW_GUI:MeasureStringWidth(charData.realm or "", 12)
        if serverW > maxServer then maxServer = serverW end
    end

    if nameIdx and cols[nameIdx] then
        cols[nameIdx].minWidth = math.max(cols[nameIdx].width or 135, maxName + 16)
    end
    if serverIdx and cols[serverIdx] then
        cols[serverIdx].minWidth = math.max(cols[serverIdx].width or 50, maxServer + 12)
    end
end

local function ProgressTableId(subTabKey)
    return "AltTracker.progress." .. subTabKey
end

local function ColumnKeys(cols)
    local keys = {}
    for i = 1, #cols do
        keys[i] = cols[i].key
    end
    return keys
end

local function SavedProgressKeys(subTabKey)
    local all = ns.db and ns.db.global and ns.db.global.progressColumns
    if type(all) ~= "table" then
        return nil
    end
    local keys = all[subTabKey]
    if type(keys) == "table" and #keys > 0 then
        return keys
    end
end

local function SaveProgressKeys(subTabKey, keys)
    if not ns.db or not ns.db.global then
        return
    end
    if type(ns.db.global.progressColumns) ~= "table" then
        ns.db.global.progressColumns = {}
    end
    ns.db.global.progressColumns[subTabKey] = keys
end

local function DefForKey(key, byKey)
    if byKey[key] then
        return byKey[key]
    end
    if key == "expand" or (ns.Fields:Get(key)) then
        return ns.Fields:ColumnDef(key)
    end
end

local function ResolveColumns(catalog, savedKeys)
    if ns.Fields.RegisterRosterColumns then
        ns.Fields:RegisterRosterColumns()
    end
    local byKey = {}
    for i = 1, #catalog do
        byKey[catalog[i].key] = catalog[i]
    end
    local source = savedKeys
    if type(source) ~= "table" or #source == 0 then
        source = {}
        for i = 1, #catalog do
            source[i] = catalog[i].key
        end
    end
    local out = {}
    local seen = {}
    for i = 1, #source do
        local def = DefForKey(source[i], byKey)
        if def and not seen[def.key] then
            out[#out + 1] = def
            seen[def.key] = true
        end
    end
    if not seen.expand then
        local expandDef = DefForKey("expand", byKey)
        if expandDef then
            table.insert(out, 1, expandDef)
            seen.expand = true
        end
    end
    if not seen.name then
        local nameDef = DefForKey("name", byKey)
        if nameDef then
            local at = 1
            for i = 1, #out do
                if out[i].key == "expand" or out[i].align == "icon" then
                    at = i + 1
                end
            end
            table.insert(out, at, nameDef)
        end
    end
    if #out == 0 then
        return ResolveColumns(catalog, nil)
    end
    return out
end


local function CreateSubTabContent(contentFrame, columnsConfig, subTabKey, tabName)
    columnsConfig = ns.UI.ColumnsForFlavor(columnsConfig)
    local state = subTabState[subTabKey]
    local catalog = {}
    for i = 1, #columnsConfig do
        catalog[i] = columnsConfig[i]
    end
    state.catalog = catalog
    columnsConfig = ResolveColumns(catalog, SavedProgressKeys(subTabKey))
    state.columns = columnsConfig

    local function onHeaderCreate(btn, col, _)
        if col.key == "expand" then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(14, 14)
            icon:SetPoint("CENTER")
            icon:SetAtlas("Gamepad_Rev_Plus_64")
            btn.icon = icon
        elseif col.key == "mail" then
            local mail = OneWoW_GUI:CreateMailIcon(btn, { size = 12, plain = true })
            mail:SetPoint("CENTER")
            btn.icon = mail
        elseif col.key == "star" then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(12, 12)
            icon:SetPoint("CENTER")
            OneWoW_GUI:SetFavoriteAtlasTexture(icon)
            btn.icon = icon
        elseif col.dungData then
            local dung = col.dungData
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(22, 22)
            icon:SetPoint("CENTER")
            local tex = nil
            if dung.mapID and dung.mapID > 0 then
                local _, _, _, texture = C_ChallengeMode.GetMapUIInfo(dung.mapID)
                if texture and texture > 0 then tex = texture end
            end
            if tex then
                icon:SetTexture(tex)
            else
                icon:SetTexture(DUNGEON_ICON_FALLBACK)
            end
            btn.icon = icon
            if btn.text then btn.text:SetText("") end
        elseif col.raidData then
            local raid = col.raidData
            local tex = nil
            local sd = GetSeasonData()
            if sd then
                local _, _, buttonImage = sd:ResolveRaid(raid)
                if buttonImage and buttonImage > 0 then
                    tex = buttonImage
                end
            end
            if tex then
                local icon = btn:CreateTexture(nil, "ARTWORK")
                icon:SetSize(22, 22)
                icon:SetPoint("CENTER")
                icon:SetTexture(tex)
                btn.icon = icon
                if btn.text then btn.text:SetText("") end
            end
        elseif col.currencyData then
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(18, 18)
            icon:SetPoint("CENTER")
            local iconID = nil
            if col.currencyData.currencyID then
                local info = C_CurrencyInfo.GetCurrencyInfo(col.currencyData.currencyID)
                if info and info.iconFileID and info.iconFileID > 0 then
                    iconID = info.iconFileID
                end
            end
            icon:SetTexture(iconID or CURRENCY_ICON_FALLBACK)
            btn.icon = icon
            if btn.text then btn.text:SetText("") end
        end
        local custom = col.key and OneWoW_GUI:ColumnTitle(ProgressTableId(subTabKey), col.key)
        if custom and custom ~= "" then
            if btn.text then
                btn.text:SetText(custom)
            end
            if btn.icon then
                btn.icon:Hide()
            end
        end
    end

    local dt
    dt = OneWoW_GUI:CreateDataTable(contentFrame, {
        columns = columnsConfig,
        headerHeight = HEADER_HEIGHT,
        rowHeight = 32,
        reorderColumns = true,
        tableId = ProgressTableId(subTabKey),
        tabName = tabName,
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onHeaderCreate = onHeaderCreate,
        buildColumnMenu = function(col, menu)
            local function IdsWithoutExpand()
                local keys = {}
                local cols = state.columns or {}
                for i = 1, #cols do
                    if cols[i].key ~= "expand" then
                        keys[#keys + 1] = cols[i].key
                    end
                end
                return keys
            end
            local function ExpandIndex()
                local cols = state.columns or {}
                for i = 1, #cols do
                    if cols[i].key == "expand" then
                        return i
                    end
                end
                return 1
            end
            return ns.UI.RosterColumnMenuEntries(col and col.key, menu, {
                getIds = IdsWithoutExpand,
                setIds = function(ids)
                    local expandAt = ExpandIndex()
                    local keys = {}
                    for i = 1, #ids do
                        keys[i] = ids[i]
                    end
                    if expandAt < 1 then
                        expandAt = 1
                    end
                    if expandAt > #keys + 1 then
                        expandAt = #keys + 1
                    end
                    table.insert(keys, expandAt, "expand")
                    local hasName = false
                    for i = 1, #keys do
                        if keys[i] == "name" then
                            hasName = true
                            break
                        end
                    end
                    if not hasName then
                        local at = expandAt + 1
                        if at > #keys + 1 then
                            at = #keys + 1
                        end
                        table.insert(keys, at, "name")
                    end
                    SaveProgressKeys(subTabKey, keys)
                    local cols = ResolveColumns(state.catalog, keys)
                    state.columns = cols
                    dt:SetColumns(cols)
                end,
                refresh = function()
                    if contentFrame.refreshFunc then
                        contentFrame.refreshFunc(contentFrame)
                    end
                end,
            })
        end,
        onColumnsReordered = function(cols)
            state.columns = cols
            SaveProgressKeys(subTabKey, ColumnKeys(cols))
        end,
        onResetColumns = function()
            SaveProgressKeys(subTabKey, nil)
            local fresh = ResolveColumns(state.catalog, nil)
            state.columns = fresh
            dt:SetColumns(fresh)
            local refreshFunc = contentFrame.refreshFunc
            if refreshFunc then
                refreshFunc(contentFrame)
            end
        end,
        onSort = function(sortColumn, sortAscending)
            state.sortColumn = sortColumn
            state.sortAscending = sortAscending
            local refreshFunc = contentFrame.refreshFunc
            if refreshFunc then
                refreshFunc(contentFrame)
                C_Timer.After(0.1, function() dt.UpdateSortIndicators() end)
            end
        end,
    })

    contentFrame.dataTable = dt
    contentFrame.headerRow = dt.headerRow
    contentFrame.scrollContent = dt.scrollContent
    contentFrame.UpdateColumnLayout = dt.UpdateColumnLayout
    contentFrame.UpdateSortIndicators = dt.UpdateSortIndicators

    return contentFrame
end

local EXPAND_LINE_H = 14
local EXPAND_PAD = 6

local RAID_EXPAND_DIFF_COL = 18

local VAULT_EXPAND_SLOT_COL = 54
local VAULT_EXPAND_TOTAL_COL = 28
local VAULT_EXPAND_SLOTS = 3

local EXPAND_VALUE_COL = 44

local function ExpandVaultReservedWidth()
    return EXPAND_PAD + VAULT_EXPAND_TOTAL_COL + VAULT_EXPAND_SLOTS * VAULT_EXPAND_SLOT_COL
end

local function ExpandVaultSlotRightOffset(slotIndex)
    return EXPAND_PAD + (VAULT_EXPAND_SLOTS - slotIndex) * VAULT_EXPAND_SLOT_COL
end

local function ExpandVaultTotalRightOffset()
    return EXPAND_PAD + VAULT_EXPAND_SLOTS * VAULT_EXPAND_SLOT_COL + VAULT_EXPAND_TOTAL_COL
end

local function ExpandFS(panel)
    local fs = OneWoW_GUI:CreateFS(panel, 10)
    fs:SetWordWrap(false)
    return fs
end

local function AddExpandMutedLine(panel, text)
    local fs = ExpandFS(panel)
    fs:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, panel.dy)
    fs:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -6, panel.dy)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_MUTED")
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function AddExpandLabelValueRow(panel, label, value, color, valueColWidth)
    local valueWidth = valueColWidth or EXPAND_VALUE_COL
    local labelFS = ExpandFS(panel)
    labelFS:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, panel.dy)
    labelFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -(EXPAND_PAD + valueWidth), panel.dy)
    labelFS:SetJustifyH("LEFT")
    labelFS:SetText(label)
    OneWoW_GUI:BindThemeColor(labelFS, "text", "TEXT_PRIMARY")

    local valueFS = ExpandFS(panel)
    valueFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -EXPAND_PAD, panel.dy)
    valueFS:SetWidth(valueWidth)
    valueFS:SetJustifyH("RIGHT")
    valueFS:SetText(value)
    if type(color) == "string" then
        OneWoW_GUI:BindThemeColor(valueFS, "text", color)
    else
        OneWoW_GUI:BindThemeColor(valueFS, "text", "TEXT_PRIMARY")
    end
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function FormatVaultSlotDisplay(act)
    if not act then return "-", false end
    local prog = act.progress or 0
    local thresh = act.threshold or 0
    if thresh <= 0 then return "-", false end
    local met = prog >= thresh
    local itemLevel = act.itemLevel
    if met and itemLevel then
        return "[" .. thresh .. "=" .. itemLevel .. "]", true
    elseif met then
        return "[" .. thresh .. "]", true
    end
    return "[" .. prog .. "/" .. thresh .. "]", false
end

local function AddExpandVaultTrackHeader(panel)
    local headers = {
        {text = "T", offset = ExpandVaultTotalRightOffset(), width = VAULT_EXPAND_TOTAL_COL},
        {text = "1", offset = ExpandVaultSlotRightOffset(1), width = VAULT_EXPAND_SLOT_COL},
        {text = "2", offset = ExpandVaultSlotRightOffset(2), width = VAULT_EXPAND_SLOT_COL},
        {text = "3", offset = ExpandVaultSlotRightOffset(3), width = VAULT_EXPAND_SLOT_COL},
    }
    for _, hdr in ipairs(headers) do
        local fs = ExpandFS(panel)
        fs:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -hdr.offset, panel.dy)
        fs:SetWidth(hdr.width)
        fs:SetJustifyH("CENTER")
        fs:SetText(hdr.text)
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    end
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function AddExpandVaultTrackRow(panel, label, list)
    local reserved = ExpandVaultReservedWidth()
    local labelFS = ExpandFS(panel)
    labelFS:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, panel.dy)
    labelFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -reserved, panel.dy)
    labelFS:SetJustifyH("LEFT")
    labelFS:SetText(label)
    OneWoW_GUI:BindThemeColor(labelFS, "text", "TEXT_PRIMARY")

    if not list or not (list[1] or list[2] or list[3]) then
        local emptyFS = ExpandFS(panel)
        emptyFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -EXPAND_PAD, panel.dy)
        emptyFS:SetWidth(reserved - EXPAND_PAD)
        emptyFS:SetJustifyH("RIGHT")
        emptyFS:SetText("--")
        OneWoW_GUI:BindThemeColor(emptyFS, "text", "TEXT_MUTED")
        panel.dy = panel.dy - EXPAND_LINE_H
        return
    end

    local totalFS = ExpandFS(panel)
    totalFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -ExpandVaultTotalRightOffset(), panel.dy)
    totalFS:SetWidth(VAULT_EXPAND_TOTAL_COL)
    totalFS:SetJustifyH("CENTER")
    totalFS:SetText(tostring(GetVaultTrackTotal(list)))
    OneWoW_GUI:BindThemeColor(totalFS, "text", "TEXT_SECONDARY")

    for j = 1, VAULT_EXPAND_SLOTS do
        local text, met = FormatVaultSlotDisplay(list[j])
        local slotFS = ExpandFS(panel)
        slotFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -ExpandVaultSlotRightOffset(j), panel.dy)
        slotFS:SetWidth(VAULT_EXPAND_SLOT_COL)
        slotFS:SetJustifyH("CENTER")
        slotFS:SetText(text)
        OneWoW_GUI:BindThemeColor(slotFS, "text", met and "TEXT_FEATURES_ENABLED" or "TEXT_WARNING")
    end
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function RaidExpandDiffRightOffset(diffIndex, numDiffs)
    return EXPAND_PAD + (numDiffs - diffIndex) * RAID_EXPAND_DIFF_COL
end

local function AddRaidExpandDifficultyHeader(panel, difficulties)
    local numDiffs = #difficulties
    for i, diff in ipairs(difficulties) do
        local fs = ExpandFS(panel)
        fs:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -RaidExpandDiffRightOffset(i, numDiffs), panel.dy)
        fs:SetWidth(RAID_EXPAND_DIFF_COL)
        fs:SetJustifyH("CENTER")
        fs:SetText(diff.label)
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
    end
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function AddRaidExpandBossRow(panel, enc, difficulties)
    local numDiffs = #difficulties
    local nameFS = ExpandFS(panel)
    nameFS:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, panel.dy)
    nameFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -(EXPAND_PAD + numDiffs * RAID_EXPAND_DIFF_COL), panel.dy)
    nameFS:SetJustifyH("LEFT")
    nameFS:SetText(enc.name or UNKNOWN)
    OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")

    for i, diff in ipairs(difficulties) do
        local killed = enc.killed and enc.killed[diff.id]
        local markFS = ExpandFS(panel)
        markFS:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -RaidExpandDiffRightOffset(i, numDiffs), panel.dy)
        markFS:SetWidth(RAID_EXPAND_DIFF_COL)
        markFS:SetJustifyH("CENTER")
        if killed then
            markFS:SetText("X")
            OneWoW_GUI:BindThemeColor(markFS, "text", "TEXT_FEATURES_ENABLED")
        else
            markFS:SetText("-")
            OneWoW_GUI:BindThemeColor(markFS, "text", "TEXT_MUTED")
        end
    end
    panel.dy = panel.dy - EXPAND_LINE_H
end

local function BuildExpandedPanels(ef, endgameData, _, subTabKey)
    local grid = OneWoW_GUI:CreateExpandedPanelGrid(ef)

    if subTabKey == "mythicplus" then
        local p1 = grid:AddPanel(L["PROGRESS_GREAT_VAULT_DETAIL"])
        if endgameData and endgameData.greatVault and endgameData.greatVault.activities then
            local acts = endgameData.greatVault.activities
            VaultTypeStr(grid, p1, acts.raid, RAID)
            VaultTypeStr(grid, p1, acts.dungeon, L["PROGRESS_VAULT_DUNGEON"])
            VaultTypeStr(grid, p1, acts.world, WORLD)
        else
            grid:AddLine(p1, RAID .. ": --", "TEXT_SECONDARY")
            grid:AddLine(p1, L["PROGRESS_VAULT_DUNGEON"] .. ": --", "TEXT_SECONDARY")
            grid:AddLine(p1, WORLD .. ": --", "TEXT_SECONDARY")
        end

        local p2 = grid:AddPanel(L["PROGRESS_MPLUS_SEASON_BEST"])
        if endgameData and endgameData.mythicPlus then
            local mp = endgameData.mythicPlus
            local bestStr = GetBestRunString(endgameData)
            grid:AddLine(p2, L["PROGRESS_BEST_RUN"] .. " " .. bestStr)
            local score = (mp.overallScore and mp.overallScore > 0) and tostring(mp.overallScore) or "--"
            grid:AddLine(p2, L["PROGRESS_SCORE"] .. " " .. score)
            if mp.currentKeystone and mp.currentKeystone.level and mp.currentKeystone.level > 0 then
                local ksName = mp.currentKeystone.mapName or ""
                local ksStr = "+" .. mp.currentKeystone.level
                if ksName ~= "" then ksStr = ksStr .. " " .. ksName end
                grid:AddLine(p2, L["PROGRESS_CURRENT_KEY"] .. " " .. ksStr)
            else
                grid:AddLine(p2, L["PROGRESS_CURRENT_KEY"] .. " --", "TEXT_MUTED")
            end
        else
            grid:AddLine(p2, L["PROGRESS_BEST_RUN"] .. " --", "TEXT_MUTED")
            grid:AddLine(p2, L["PROGRESS_SCORE"] .. " --", "TEXT_MUTED")
            grid:AddLine(p2, L["PROGRESS_CURRENT_KEY"] .. " --", "TEXT_MUTED")
        end

        local p3 = grid:AddPanel(L["PROGRESS_CURRENCY_TRACKER"])
        local currLines = GetTrackedCurrencyData(endgameData)
        if #currLines > 0 then
            for _, cl in ipairs(currLines) do
                local capPct = (cl.cap and cl.cap > 0) and (cl.qty / cl.cap) or nil
                local color = "TEXT_PRIMARY"
                if capPct and capPct >= 1 then color = "TEXT_FEATURES_ENABLED"
                elseif capPct and capPct >= 0.7 then color = "ACCENT_PRIMARY"
                end
                grid:AddLine(p3, cl.name .. ": " .. cl.text, color)
            end
        else
            grid:AddLine(p3, "--", "TEXT_MUTED")
        end

    elseif subTabKey == "raids" then
        for _, raid in ipairs(GetSeasonRaids()) do
            local difficulties = GetRaidDifficulties(raid)
            local raidBlock = endgameData and endgameData.raids and endgameData.raids.bosses and endgameData.raids.bosses[raid.key]
            local total = (raidBlock and raidBlock.numEncounters) or 0
            local bestKilled = 0
            if raidBlock and raidBlock.progress then
                for _, diff in ipairs(difficulties) do
                    local k = raidBlock.progress[diff.id] or 0
                    if k > bestKilled then bestKilled = k end
                end
            end
            local header = RaidDisplayName(raid) .. "  " .. bestKilled .. "/" .. total
            local panel = grid:AddPanel(header)

            AddRaidExpandDifficultyHeader(panel, difficulties)

            if raidBlock and raidBlock.encounters then
                local ordered = {}
                for _, enc in pairs(raidBlock.encounters) do
                    tinsert(ordered, enc)
                end
                sort(ordered, function(a, b)
                    return (a.journalEncounterID or 0) < (b.journalEncounterID or 0)
                end)
                for _, enc in ipairs(ordered) do
                    AddRaidExpandBossRow(panel, enc, difficulties)
                end
            else
                AddExpandMutedLine(panel, L["PROGRESS_RAID_NO_DATA"])
            end
        end

    elseif subTabKey == "weekly" then
        local p1 = grid:AddPanel(L["PROGRESS_GREAT_VAULT_DETAIL"])
        AddExpandVaultTrackHeader(p1)
        if endgameData and endgameData.greatVault and endgameData.greatVault.activities then
            local acts = endgameData.greatVault.activities
            AddExpandVaultTrackRow(p1, RAID, acts.raid)
            AddExpandVaultTrackRow(p1, L["PROGRESS_VAULT_DUNGEON"], acts.dungeon)
            AddExpandVaultTrackRow(p1, WORLD, acts.world)
        else
            AddExpandVaultTrackRow(p1, RAID, nil)
            AddExpandVaultTrackRow(p1, L["PROGRESS_VAULT_DUNGEON"], nil)
            AddExpandVaultTrackRow(p1, WORLD, nil)
        end

        local resetSec = C_DateAndTime.GetSecondsUntilWeeklyReset()
        if resetSec and resetSec > 0 then
            local days = math.floor(resetSec / 86400)
            local hours = math.floor((resetSec % 86400) / 3600)
            local mins = math.floor((resetSec % 3600) / 60)
            local resetStr = string.format("%dd %dh %dm", days, hours, mins)
            grid:AddLine(p1, (L["PROGRESS_WEEKLY_RESET"]) .. " " .. resetStr, "ACCENT_PRIMARY")
        end

        local p2 = grid:AddPanel(L["PROGRESS_WEEKLY_ACTIVITIES"])
        local activities = GetWeeklyActivitiesList()
        if #activities > 0 then
            for _, entry in ipairs(activities) do
                local done = GetWeeklyActivityCompleted(endgameData, entry.key)
                local label = GetWeeklyActivityLabel(entry)
                local value = done and DONE or L["PROGRESS_WEEKLY_NOT_DONE"]
                local color = done
                    and "TEXT_FEATURES_ENABLED"
                    or  "TEXT_MUTED"
                AddExpandLabelValueRow(p2, label, value, color)
            end
        else
            AddExpandMutedLine(p2, "--")
        end
        local bossKilled, bossName = GetWorldBossKilled(endgameData)
        if bossKilled then
            AddExpandLabelValueRow(p2, L["TT_COL_WORLD_BOSS"], bossName or L["PROGRESS_BOSS_KILLED"], "TEXT_FEATURES_ENABLED", 120)
        else
            AddExpandLabelValueRow(p2, L["TT_COL_WORLD_BOSS"], NONE, "TEXT_MUTED")
        end

    elseif subTabKey == "currencies" then
        local p1 = grid:AddPanel(L["PROGRESS_CURRENCY_TRACKER"])
        local currLines = GetTrackedCurrencyData(endgameData)
        if #currLines > 0 then
            for _, cl in ipairs(currLines) do
                local capPct = (cl.cap and cl.cap > 0) and (cl.qty / cl.cap) or nil
                local color = "TEXT_PRIMARY"
                if capPct and capPct >= 1 then color = "TEXT_FEATURES_ENABLED"
                elseif capPct and capPct >= 0.7 then color = "ACCENT_PRIMARY"
                end
                grid:AddLine(p1, cl.name .. ": " .. cl.text, color)
            end
        else
            grid:AddLine(p1, "--", "TEXT_MUTED")
        end

        local p2 = grid:AddPanel(L["PROGRESS_GREAT_VAULT_DETAIL"])
        if endgameData and endgameData.greatVault and endgameData.greatVault.activities then
            local acts = endgameData.greatVault.activities
            VaultTypeStr(grid, p2, acts.raid, RAID)
            VaultTypeStr(grid, p2, acts.dungeon, L["PROGRESS_VAULT_DUNGEON"])
            VaultTypeStr(grid, p2, acts.world, WORLD)
        else
            grid:AddLine(p2, RAID .. ": --", "TEXT_SECONDARY")
            grid:AddLine(p2, L["PROGRESS_VAULT_DUNGEON"] .. ": --", "TEXT_SECONDARY")
            grid:AddLine(p2, WORLD .. ": --", "TEXT_SECONDARY")
        end
    end

    grid:Finish()
end

local CreateCellForColumn

local function RefreshSubTabContent(contentFrame, subTabKey, progressTab, buildTooltipFunc)
    local state = subTabState[subTabKey]
    local scrollContent = contentFrame.scrollContent
    if not scrollContent then return end

    OneWoW_GUI:ClearDataRows(scrollContent)
    wipe(state.rows)

    local dt = contentFrame.dataTable
    if dt then dt:ClearRows() end

    local allChars = GetSortedCharacters(subTabKey)
    if progressTab and progressTab.statusText then
        progressTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end
    if #allChars == 0 then return end

    UpdateCharServerMinWidths(contentFrame, allChars)
    if contentFrame.UpdateColumnLayout then
        contentFrame.UpdateColumnLayout()
    end

    local rowHeight = 32
    local rowGap = 2
    local columnsConfig = state.columns

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data
        local endgameData = OneWoW_AltTracker_Endgame_API and OneWoW_AltTracker_Endgame_API.GetCharacterData(charKey)

        local charRow = OneWoW_GUI:CreateDataRow(scrollContent, {
            rowHeight = rowHeight,
            expandedHeight = 160,
            rowGap = rowGap,
            data = { charKey = charKey, charData = charData, endgameData = endgameData, subTabKey = subTabKey },
            createDetails = function(ef, d)
                BuildExpandedPanels(ef, d.endgameData, d.charData, d.subTabKey)
                OneWoW_GUI:ApplyFontToFrame(ef)
            end,
            onEnter = function(self)
                if buildTooltipFunc then
                    buildTooltipFunc(self, endgameData, charData, charKey, contentFrame)
                end
            end,
            onLeave = function()
                GameTooltip:Hide()
            end,
        })
        charRow.charKey = charKey

        if charRow.cells[1] then
            charRow.cells[1].columnKey = "expand"
        end
        for _, col in ipairs(columnsConfig) do
            CreateCellForColumn(charRow, col, charKey, charData, endgameData)
        end

        local hdrRow = contentFrame.headerRow
        local byKey = {}
        for _, cell in ipairs(charRow.cells) do
            if cell.columnKey then
                byKey[cell.columnKey] = cell
                cell:Hide()
            end
        end
        if hdrRow and hdrRow.columnButtons then
            for i, col in ipairs(columnsConfig) do
                local cell = byKey[col.key]
                local btn = hdrRow.columnButtons[i]
                if cell and btn and btn.columnWidth and btn.columnX then
                    local width = btn.columnWidth
                    local x = btn.columnX
                    cell:Show()
                    cell:ClearAllPoints()
                    if col.align == "icon" then
                        cell:SetSize(width, rowHeight)
                        cell:SetPoint("LEFT", charRow, "LEFT", x, 0)
                    elseif col.align == "center" then
                        cell:SetWidth(width - 6)
                        cell:SetPoint("CENTER", charRow, "LEFT", x + width / 2, 0)
                    else
                        cell:SetWidth(width - 6)
                        cell:SetPoint("LEFT", charRow, "LEFT", x + 3, 0)
                    end
                end
            end
        end

        table.insert(state.rows, charRow)
        if dt then dt:RegisterRow(charRow) end
    end

    OneWoW_GUI:LayoutDataRows(scrollContent, { rowHeight = rowHeight, rowGap = rowGap })

    -- First-open hint: auto-expand row 1 the first time each sub-tab renders
    -- rows in the current session so users discover the per-character expand
    -- panel. Per-session and per-sub-tab; the flag lives on the sub-tab state
    -- (resets on /reload). User-initiated collapse/expand is preserved on
    -- subsequent refreshes.
    if not state._didInitialExpand and state.rows[1] then
        state.rows[1]:Expand()
        state._didInitialExpand = true
    end

    if progressTab and progressTab.statusText then
        progressTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    OneWoW_GUI:ApplyFontToFrame(contentFrame)
end

local function BuildCommonColumns()
    return {
        {key = "expand",  label = "",                  width = 25,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_EXPAND"],    ttDesc = L["TT_COL_EXPAND_DESC"]},
        {key = "star",    label = "",                  width = 30,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_STAR"],      ttDesc = L["TT_COL_STAR_DESC"]},
        {key = "faction", label = "F",                 width = 25,  fixed = true,  align = "center", sortable = false, ttTitle = FACTION,   ttDesc = L["TT_COL_FACTION_DESC"]},
        {key = "mail",    label = "",                  width = 35,  fixed = true,  align = "center", sortable = false, ttTitle = L["MAIL"],      ttDesc = L["TT_COL_MAIL_DESC"]},
        {key = "name",    label = CHARACTER,  width = 135, minWidth = 135, flexWeight = 4, align = "left",                  ttTitle = CHARACTER, ttDesc = L["TT_COL_CHARACTER_DESC"]},
        {key = "server",  label = L["COL_SERVER"],     width = 50,  minWidth = 50,  flexWeight = 3, align = "left",                  ttTitle = L["COL_SERVER"],    ttDesc = L["TT_COL_SERVER_DESC"]},
        {key = "level",   label = L["COL_LEVEL"],      width = 40,  minWidth = 40,  flexWeight = 1, align = "center",                ttTitle = LEVEL,     ttDesc = L["TT_COL_LEVEL_DESC"]},
        {key = "ilvl",    label = L["COL_ITEM_LEVEL"], width = 55, minWidth = 55, flexWeight = 1, align = "center",              ttTitle = L["TT_COL_ILVL"],      ttDesc = L["TT_COL_ILVL_DESC"]},
        {key = "rating",  label = RATING, width = 50, minWidth = 50, flexWeight = 1, align = "center",            ttTitle = RATING,    ttDesc = L["TT_COL_RATING_DESC"]},
    }
end

local function CreateMythicPlusColumns()
    local cols = BuildCommonColumns()
    table.insert(cols, {key = "bestTime", label = L["PROGRESS_COL_BEST_RUN"], width = 55, minWidth = 55, flexWeight = 1, align = "left", ttTitle = L["TT_COL_BEST_TIME"], ttDesc = L["TT_COL_BEST_TIME_DESC"]})
    table.insert(cols, {key = "keystone", label = L["PROGRESS_COL_KEYSTONE"],               width = 65, minWidth = 65, flexWeight = 1, align = "left", ttTitle = L["TT_COL_KEYSTONE"],  ttDesc = L["TT_COL_KEYSTONE_DESC"]})
    for _, dung in ipairs(GetSeasonDungeons()) do
        table.insert(cols, {
            key        = dung.key,
            label      = dung.short,
            width      = 40,
            minWidth   = 40,
            flexWeight = 1,
            align      = "center",
            ttTitle    = dung.name,
            ttDesc     = dung.name,
            dungData   = dung,
        })
    end
    return cols
end

local function GetRaidProgressSummary(endgameData, raidKey)
    if not endgameData or not endgameData.raids or not endgameData.raids.bosses then
        return nil
    end
    return endgameData.raids.bosses[raidKey]
end

local function CreateRaidsColumns()
    local cols = BuildCommonColumns()
    for _, raid in ipairs(GetSeasonRaids()) do
        table.insert(cols, {
            key        = "raid_" .. raid.key,
            label      = raid.short or raid.label,
            width      = 80,
            minWidth   = 80,
            flexWeight = 1,
            align      = "center",
            ttTitle    = RaidDisplayName(raid),
            ttDesc     = RaidDisplayName(raid),
            raidData   = raid,
        })
    end
    return cols
end

local function CreateRaidDotCell(parent, raidBlock, difficulties)
    local cell = OneWoW_GUI:CreateLayoutFrame(parent, { width = 80, height = 18 })
    cell.dots = {}
    local dotSize = 10
    local spacing = 4
    local total = (raidBlock and raidBlock.numEncounters) or 0
    local numDiffs = #difficulties
    local totalWidth = numDiffs * dotSize + (numDiffs - 1) * spacing
    local startX = -totalWidth / 2
    for i, diff in ipairs(difficulties) do
        local colorKey = "TEXT_MUTED"
        if raidBlock and raidBlock.progress and total > 0 then
            local killed = raidBlock.progress[diff.id] or 0
            if killed >= total then
                colorKey = "TEXT_FEATURES_ENABLED"
            elseif killed > 0 then
                colorKey = "ACCENT_PRIMARY"
            else
                colorKey = "TEXT_WARNING"
            end
        end
        local dot = OneWoW_GUI:CreateStatusDot(cell, { size = dotSize, colorKey = colorKey })
        dot:SetPoint("CENTER", cell, "CENTER", startX + (i - 1) * (dotSize + spacing) + dotSize / 2, 0)
        cell.dots[i] = dot
    end
    return cell
end

local function GetVaultActivities(endgameData, vaultType)
    if not endgameData or not endgameData.greatVault or not endgameData.greatVault.activities then
        return nil
    end
    return endgameData.greatVault.activities[vaultType]
end

local function CreateVaultTrackCell(parent, list)
    local cell = OneWoW_GUI:CreateLayoutFrame(parent, { width = 110, height = 18 })

    local total = GetVaultTrackTotal(list)
    local tPrefix = (L["PROGRESS_VAULT_TOTAL"]) .. total
    local tText = OneWoW_GUI:CreateFS(cell, 12)
    tText:SetPoint("LEFT", cell, "LEFT", 2, 0)
    tText:SetText(tPrefix)
    OneWoW_GUI:BindThemeColor(tText, "text", "TEXT_PRIMARY")

    local boxWidth, boxHeight = 22, 14
    local spacing = 2
    local startX = 36
    for i = 1, 3 do
        local act = list and list[i]
        local thresh = act and (act.threshold or 0) or 0
        local prog = act and (act.progress or 0) or 0
        local itemLevel = act and act.itemLevel
        local met = thresh > 0 and prog >= thresh

        local box = OneWoW_GUI:CreateLayoutFrame(cell, { width = boxWidth, height = boxHeight })
        box:SetPoint("LEFT", cell, "LEFT", startX + (i - 1) * (boxWidth + spacing), 0)

        local boxKey = "TEXT_MUTED"
        if thresh > 0 then
            boxKey = met and "TEXT_FEATURES_ENABLED" or "TEXT_WARNING"
        end
        OneWoW_GUI:PaintRoundBox(box, 4, boxKey, 1, "BACKGROUND", -6)

        local label = OneWoW_GUI:CreateFS(box, 10)
        label:SetPoint("CENTER")
        if thresh <= 0 then
            label:SetText("-")
        elseif met and itemLevel then
            label:SetText(tostring(itemLevel))
        else
            label:SetText(tostring(thresh))
        end
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
    end

    return cell
end

local function RestedThemeKey(charKey, charData)
    local fmt = ns.AltTrackerFormatters
    local percent = 0
    if fmt and charData and charData.xp and charData.xp.maxXP and charData.xp.maxXP > 0 then
        percent = math.floor((fmt:EstimateRestedXP(charData, charKey) / charData.xp.maxXP) * 100)
        local race = charData.race or charData.raceName or ""
        local cap = (race == "Pandaren") and 300 or 150
        if percent > cap then
            percent = cap
        end
    end
    if percent >= 150 then
        return "TEXT_FEATURES_ENABLED"
    elseif percent >= 60 then
        return "ACCENT_SECONDARY"
    elseif percent >= 30 then
        return "ACCENT_PRIMARY"
    end
    return "TEXT_WARNING"
end

local function PaintFieldCell(fs, key, charKey, charData)
    if key == "itemLevel" and charData.itemLevelColor then
        fs:SetTextColor(charData.itemLevelColor.r, charData.itemLevelColor.g, charData.itemLevelColor.b)
        return
    end
    if key == "class" or (key == "name" and ns.Fields:NameUsesClassColor()) then
        local classColor = RAID_CLASS_COLORS[charData.class]
        if classColor then
            fs:SetTextColor(classColor.r, classColor.g, classColor.b)
            return
        end
    end
    local colorKey = "TEXT_PRIMARY"
    if key == "server" or key == "lastSeen" then
        colorKey = "TEXT_SECONDARY"
    elseif key == "guild" or key == "rank" then
        local guild = charData.guild
        local has = guild and ((key == "guild" and guild.name and guild.name ~= "") or (key == "rank" and guild.rank and guild.rank ~= ""))
        colorKey = has and "TEXT_PRIMARY" or "TEXT_MUTED"
    elseif key == "bags" then
        colorKey = "TEXT_FEATURES_ENABLED"
    elseif key == "rested" then
        colorKey = RestedThemeKey(charKey, charData)
    end
    OneWoW_GUI:BindThemeColor(fs, "text", colorKey)
end

CreateCellForColumn = function(charRow, col, charKey, charData, endgameData)
    local key = col.key
    if key == "expand" then
        local cell = charRow.cells[1]
        if cell then
            cell.columnKey = "expand"
        end
        return
    end
    if key == "star" then
        local starBtn = ns.UI.CreateFavoriteStarButton(charRow, charKey)
        starBtn.columnKey = "star"
        table.insert(charRow.cells, starBtn)
        return
    end
    if key == "name" then
        table.insert(charRow.cells, ns.UI.CreateRosterNameCell(charRow, charKey, charData))
        return
    end
    if key == "faction" then
        local factionCell = OneWoW_GUI:CreateFactionIcon(charRow, { faction = charData.faction })
        factionCell.columnKey = "faction"
        table.insert(charRow.cells, factionCell)
        return
    end
    if key == "mail" then
        local hasMail = ns.UI.GetHasMailForChar(charKey)
        local mailCell = OneWoW_GUI:CreateMailIcon(charRow, { hasMail = hasMail })
        mailCell.columnKey = "mail"
        table.insert(charRow.cells, mailCell)
        charRow.mailCell = mailCell
        if ns.UI.RegisterMailIconCell then
            ns.UI.RegisterMailIconCell(mailCell, charKey)
        end
        return
    end
    if key == "vaultRaid" or key == "vaultDungeon" or key == "vaultWorld" then
        local kind = (key == "vaultRaid" and "raid") or (key == "vaultDungeon" and "dungeon") or "world"
        local cell = CreateVaultTrackCell(charRow, GetVaultActivities(endgameData, kind))
        cell.columnKey = key
        table.insert(charRow.cells, cell)
        return
    end
    if type(key) == "string" and key:sub(1, 5) == "raid_" then
        local raidKey = key:sub(6)
        local raid
        for _, entry in ipairs(GetSeasonRaids()) do
            if entry.key == raidKey then
                raid = entry
                break
            end
        end
        local cell = CreateRaidDotCell(charRow, GetRaidProgressSummary(endgameData, raidKey), raid and GetRaidDifficulties(raid) or {})
        cell.columnKey = key
        table.insert(charRow.cells, cell)
        return
    end
    local fs = OneWoW_GUI:CreateFS(charRow, 12)
    fs.columnKey = key
    fs:SetText(ns.Fields:Text(key, charKey, charData))
    PaintFieldCell(fs, key, charKey, charData)
    local align = col.align
    fs:SetJustifyH(align == "right" and "RIGHT" or (align == "center" and "CENTER" or "LEFT"))
    fs:SetWordWrap(false)
    table.insert(charRow.cells, fs)
end

local function CreateWeeklyColumns()
    local cols = BuildCommonColumns()
    table.insert(cols, {key = "vaultRaid",    label = L["PROGRESS_COL_VAULT_R"], width = 115, minWidth = 115, flexWeight = 1, align = "left", ttTitle = RAID,    ttDesc = L["TT_COL_VAULT_R_DESC"]})
    table.insert(cols, {key = "vaultDungeon", label = L["PROGRESS_COL_VAULT_D"], width = 115, minWidth = 115, flexWeight = 1, align = "left", ttTitle = L["PROGRESS_VAULT_DUNGEON"], ttDesc = L["TT_COL_VAULT_D_DESC"]})
    table.insert(cols, {key = "vaultWorld",   label = L["PROGRESS_COL_VAULT_W"], width = 115, minWidth = 115, flexWeight = 1, align = "left", ttTitle = WORLD,   ttDesc = L["TT_COL_VAULT_W_DESC"]})
    table.insert(cols, {key = "worldBoss",    label = L["PROGRESS_COL_WORLD_BOSS"], width = 65, minWidth = 65, flexWeight = 1, align = "left", ttTitle = L["TT_COL_WORLD_BOSS"], ttDesc = L["TT_COL_WORLD_BOSS_DESC"]})
    for _, entry in ipairs(GetWeeklyActivitiesList()) do
        local fullName = GetWeeklyActivityLabel(entry)
        local label = ns.ShortNames:GetShortName(fullName, 8)
        table.insert(cols, {
            key          = "wa_" .. entry.key,
            label        = label,
            width        = 70,
            minWidth     = 70,
            flexWeight   = 1,
            align        = "center",
            ttTitle      = fullName,
            ttDesc       = fullName,
            activityData = entry,
        })
    end
    return cols
end

local function CreateCurrenciesColumns()
    local cols = BuildCommonColumns()
    for _, cur in ipairs(GetCurrencyColumnDefs()) do
        table.insert(cols, {
            key          = cur.key,
            label        = "",
            width        = cur.width,
            minWidth     = cur.width,
            flexWeight   = 1,
            align        = "center",
            ttTitle      = cur.name,
            ttDesc       = cur.name,
            currencyData = cur,
        })
    end
    return cols
end

--- Rebuild Currencies headers and rows after Override on/off or add/remove.
function ns.UI.NotifyTrackedCurrenciesChanged()
    local progressTab = ns.UI.progressTabFrame
    if not progressTab then return end

    local catalog = ns.UI.ColumnsForFlavor(CreateCurrenciesColumns())
    local state = subTabState.currencies
    state.catalog = catalog
    local newCols = ResolveColumns(catalog, SavedProgressKeys("currencies"))
    state.columns = newCols
    local sortCol = state.sortColumn
    if sortCol and sortCol:sub(1, 4) == "cur_" then
        local found = false
        for i = 1, #newCols do
            if newCols[i].key == sortCol then
                found = true
                break
            end
        end
        if not found then
            state.sortColumn = nil
        end
    end

    local frame = progressTab.subTabFrames and progressTab.subTabFrames.currencies
    if frame and frame.dataTable then
        frame.dataTable:SetColumns(newCols)
        if not state.sortColumn then
            frame.dataTable:SetSortState(nil, true)
        end
        if currentSubTab == "currencies" and frame.refreshFunc then
            frame.refreshFunc(frame)
        end
    end
    ns.UI.RefreshTrackingBar(progressTab)
end

local function BuildMythicPlusTooltip(self, edg, chd, chk, contentFrame)
    local cols = subTabState["mythicplus"].columns
    local colKey = GetHoveredColumnKey(self, cols, contentFrame)
    if not colKey or colKey == "expand" or colKey == "faction" or colKey == "mail" or colKey == "star" then
        GameTooltip:Hide()
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if colKey == "name" then
        GameTooltip:SetText(chd.name or chk, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if chd.class then GameTooltip:AddLine(chd.class, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")) end
        if chd.guild and chd.guild.name then GameTooltip:AddLine("<" .. chd.guild.name .. ">", OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")) end
    elseif colKey == "level" then
        GameTooltip:SetText(L["COL_LEVEL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.level or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "ilvl" then
        GameTooltip:SetText(L["TT_COL_ILVL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.itemLevel or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "rating" then
        GameTooltip:SetText(RATING, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring((edg and edg.mythicPlus and edg.mythicPlus.overallScore) or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "bestTime" then
        GameTooltip:SetText(L["TT_COL_BEST_TIME"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        local full = GetBestRunFullString(edg)
        if full then GameTooltip:AddLine(full, OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")) end
        if edg and edg.mythicPlus and edg.mythicPlus.seasonBest then
            local entries = {}
            for mapID, mapInfo in pairs(edg.mythicPlus.seasonBest) do
                if mapInfo.intime then
                    local mapName = C_ChallengeMode.GetMapUIInfo(mapID)
                    table.insert(entries, {level = mapInfo.intime.level, name = mapName or "?"})
                end
            end
            table.sort(entries, function(a, b) return a.level > b.level end)
            if #entries > 0 then GameTooltip:AddLine(" ") end
            for j = 1, math.min(8, #entries) do
                GameTooltip:AddLine("+" .. entries[j].level .. " " .. entries[j].name, OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
            end
        end
    elseif colKey == "keystone" then
        GameTooltip:SetText(L["TT_COL_KEYSTONE"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if edg and edg.mythicPlus and edg.mythicPlus.currentKeystone then
            local ks = edg.mythicPlus.currentKeystone
            if (ks.level or 0) > 0 then
                GameTooltip:AddLine(L["PROGRESS_CURRENT_KEY"] .. " +" .. ks.level .. " " .. (ks.mapName or ""), OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            else
                GameTooltip:AddLine(L["PROGRESS_CURRENT_KEY"] .. " --", OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            end
        end
        local mapTable = C_ChallengeMode.GetMapTable()
        if mapTable and edg then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["PROGRESS_MPLUS_SEASON_BEST"], OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            local seasonBest = (edg.mythicPlus and edg.mythicPlus.seasonBest) or {}
            for _, mapID in ipairs(mapTable) do
                local mapName = C_ChallengeMode.GetMapUIInfo(mapID)
                if mapName then
                    local bestData = seasonBest[mapID]
                    if bestData and bestData.intime then
                        local level = bestData.intime.level or 0
                        local hasOvertime = bestData.overtime ~= nil
                        local suffix = hasOvertime and " *" or ""
                        GameTooltip:AddLine("  " .. mapName .. ": +" .. level .. suffix, OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
                    else
                        GameTooltip:AddLine("  " .. mapName .. ": --", OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                    end
                end
            end
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["PROGRESS_OVERTIME"], OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    else
        for _, dung in ipairs(GetSeasonDungeons()) do
            if dung.key == colKey then
                GameTooltip:SetText(dung.name, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                local dungLevel = nil
                if dung.mapID and dung.mapID > 0 and edg and edg.mythicPlus and edg.mythicPlus.seasonBest then
                    local best = edg.mythicPlus.seasonBest[dung.mapID]
                    if best and best.intime then dungLevel = best.intime.level end
                end
                if dungLevel then
                    GameTooltip:AddLine(string.format(L["PROGRESS_BEST_PLUS"], dungLevel), OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
                else
                    GameTooltip:AddLine(L["PROGRESS_BEST_NONE"], OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                end
                break
            end
        end
    end
    GameTooltip:Show()
end

local function BuildRaidsTooltip(self, edg, chd, chk, contentFrame)
    local cols = subTabState["raids"].columns
    local colKey = GetHoveredColumnKey(self, cols, contentFrame)
    if not colKey or colKey == "expand" or colKey == "star" or colKey == "faction" or colKey == "mail" then
        GameTooltip:Hide()
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if colKey == "name" then
        GameTooltip:SetText(chd.name or chk, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if chd.class then GameTooltip:AddLine(chd.class, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")) end
        if chd.guild and chd.guild.name then GameTooltip:AddLine("<" .. chd.guild.name .. ">", OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")) end
    elseif colKey == "rating" then
        GameTooltip:SetText(RATING, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring((edg and edg.mythicPlus and edg.mythicPlus.overallScore) or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "ilvl" then
        GameTooltip:SetText(L["TT_COL_ILVL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.itemLevel or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "level" then
        GameTooltip:SetText(L["COL_LEVEL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.level or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey:sub(1, 5) == "raid_" then
        local raidKey = colKey:sub(6)
        local raidEntry
        for _, r in ipairs(GetSeasonRaids()) do
            if r.key == raidKey then raidEntry = r; break end
        end
        if raidEntry then
            GameTooltip:SetText(RaidDisplayName(raidEntry), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            local raidBlock = GetRaidProgressSummary(edg, raidKey)
            local total = raidBlock and raidBlock.numEncounters or 0
            GameTooltip:AddLine(string.format(L["PROGRESS_RAID_BOSSES"], total), OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            GameTooltip:AddLine(" ")
            local difficulties = GetRaidDifficulties(raidEntry)
            for _, diff in ipairs(difficulties) do
                local killed = (raidBlock and raidBlock.progress and raidBlock.progress[diff.id]) or 0
                local line = DifficultyDisplayName(diff) .. ": " .. killed .. "/" .. total
                if total > 0 and killed >= total then
                    GameTooltip:AddLine(line, OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
                elseif killed > 0 then
                    GameTooltip:AddLine(line, OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
                else
                    GameTooltip:AddLine(line, OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                end
            end
        else
            GameTooltip:SetText(colKey, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        end
    else
        GameTooltip:SetText(colKey, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    end
    GameTooltip:Show()
end

local function BuildCurrenciesTooltip(self, edg, chd, chk, contentFrame)
    local cols = subTabState["currencies"].columns
    local colKey = GetHoveredColumnKey(self, cols, contentFrame)
    if not colKey or colKey == "expand" or colKey == "star" or colKey == "faction" or colKey == "mail" then
        GameTooltip:Hide()
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if colKey == "name" then
        GameTooltip:SetText(chd.name or chk, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if chd.class then GameTooltip:AddLine(chd.class, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")) end
        if chd.guild and chd.guild.name then GameTooltip:AddLine("<" .. chd.guild.name .. ">", OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")) end
    elseif colKey:sub(1, 4) == "cur_" then
        local cid = tonumber(colKey:sub(5))
        local curName = cid and CurrencyDisplayName(cid) or colKey
        GameTooltip:SetText(curName, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if edg and edg.currencies and edg.currencies.tracked then
            local cData = edg.currencies.tracked[cid]
            if cData then
                local qty = cData.quantity or 0
                local maxQty = cData.maxQuantity or 0
                local weeklyEarned = cData.quantityEarnedThisWeek
                local weeklyCap = cData.maxWeeklyQuantity
                GameTooltip:AddLine(TOTAL .. ": " .. qty, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                if maxQty > 0 then
                    GameTooltip:AddLine(L["PROGRESS_CURRENCY_CAP"] .. " " .. maxQty, OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                end
                if weeklyCap and weeklyCap > 0 then
                    GameTooltip:AddLine(WEEKLY .. ": " .. (weeklyEarned or 0) .. "/" .. weeklyCap, OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                end
            else
                GameTooltip:AddLine("--", OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            end
        else
            GameTooltip:AddLine("--", OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    else
        GameTooltip:SetText(colKey, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    end
    GameTooltip:Show()
end

local function BuildWeeklyTooltip(self, edg, chd, chk, contentFrame)
    local cols = subTabState["weekly"].columns
    local colKey = GetHoveredColumnKey(self, cols, contentFrame)
    if not colKey or colKey == "expand" or colKey == "star" or colKey == "faction" or colKey == "mail" then
        GameTooltip:Hide()
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if colKey == "name" then
        GameTooltip:SetText(chd.name or chk, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        if chd.class then GameTooltip:AddLine(chd.class, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")) end
        if chd.guild and chd.guild.name then GameTooltip:AddLine("<" .. chd.guild.name .. ">", OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")) end
    elseif colKey == "worldBoss" then
        GameTooltip:SetText(L["TT_COL_WORLD_BOSS"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        local killed, bossName = GetWorldBossKilled(edg)
        if killed then
            GameTooltip:AddLine(L["PROGRESS_BOSS_KILLED"] .. ": " .. (bossName or ""), OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
        else
            GameTooltip:AddLine(NONE, OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    elseif colKey == "vaultRaid" or colKey == "vaultDungeon" or colKey == "vaultWorld" then
        local vaultType = (colKey == "vaultRaid" and "raid") or (colKey == "vaultDungeon" and "dungeon") or "world"
        local headerL = (vaultType == "raid" and RAID) or (vaultType == "dungeon" and L["PROGRESS_VAULT_DUNGEON"]) or WORLD
        GameTooltip:SetText(headerL, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        local list = GetVaultActivities(edg, vaultType)
        if list and (list[1] or list[2] or list[3]) then
            local total = GetVaultTrackTotal(list)
            GameTooltip:AddLine((L["PROGRESS_VAULT_TOTAL"]) .. total, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            GameTooltip:AddLine(" ")

            local unlockVerb
            if vaultType == "raid" then
                unlockVerb = L["PROGRESS_VAULT_UNLOCK_RAID"]
            elseif vaultType == "dungeon" then
                unlockVerb = L["PROGRESS_VAULT_UNLOCK_DUNGEON"]
            else
                unlockVerb = L["PROGRESS_VAULT_UNLOCK_WORLD"]
            end

            for j = 1, 3 do
                local act = list[j]
                if act then
                    local prog = act.progress or 0
                    local thresh = act.threshold or 0
                    local met = thresh > 0 and prog >= thresh
                    local itemLevel = act.itemLevel
                    local upgradeItemLevel = act.upgradeItemLevel

                    if met then
                        local header = string.format(L["PROGRESS_VAULT_SLOT_OPEN"], j)
                        GameTooltip:AddLine(header, OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
                        if vaultType == "world" and act.level and act.level > 0 then
                            if itemLevel then
                                GameTooltip:AddLine(string.format(L["PROGRESS_VAULT_ILVL_TIER"], itemLevel, act.level), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                            else
                                GameTooltip:AddLine(string.format(L["PROGRESS_VAULT_TIER"], act.level), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                            end
                        elseif itemLevel then
                            GameTooltip:AddLine(string.format(L["PROGRESS_VAULT_ILVL"], itemLevel), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                        end
                        if upgradeItemLevel and itemLevel and upgradeItemLevel > itemLevel then
                            GameTooltip:AddLine(string.format(L["PROGRESS_VAULT_UPGRADE"], upgradeItemLevel), OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
                        elseif itemLevel then
                            GameTooltip:AddLine(L["PROGRESS_VAULT_MAX"], OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
                        end
                    else
                        local header = string.format(L["PROGRESS_VAULT_SLOT_PROGRESS"], j, prog, thresh)
                        GameTooltip:AddLine(header, OneWoW_GUI:GetThemeColor("TEXT_WARNING"))
                        if thresh > 0 then
                            local remaining = thresh - prog
                            GameTooltip:AddLine(string.format("  " .. unlockVerb, thresh), OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                            if remaining > 0 then
                                GameTooltip:AddLine("  " .. string.format(L["PROGRESS_VAULT_REMAINING"], remaining), OneWoW_GUI:GetThemeColor("TEXT_WARNING"))
                            end
                        end
                        if itemLevel then
                            GameTooltip:AddLine("  " .. string.format(L["PROGRESS_VAULT_PREVIEW"], itemLevel), OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                        end
                    end

                    if j < 3 and list[j + 1] then
                        GameTooltip:AddLine(" ")
                    end
                end
            end
        else
            GameTooltip:AddLine(L["PROGRESS_NO_VAULT_YET"], OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    elseif colKey:sub(1, 3) == "wa_" then
        local activityKey = colKey:sub(4)
        local entry
        for _, e in ipairs(GetWeeklyActivitiesList()) do
            if e.key == activityKey then entry = e; break end
        end
        local label = entry and GetWeeklyActivityLabel(entry) or activityKey
        GameTooltip:SetText(label, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        local completed = GetWeeklyActivityCompleted(edg, activityKey)
        if completed then
            GameTooltip:AddLine(DONE, OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
        else
            GameTooltip:AddLine(L["PROGRESS_WEEKLY_NOT_DONE"], OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
        local ids = entry and (entry.questIDs or (entry.questID and { entry.questID }))
        if ids and #ids > 0 then
            GameTooltip:AddLine(string.format(L["PROGRESS_QUEST_IDS"], table.concat(ids, ", ")), OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    elseif colKey == "rating" then
        GameTooltip:SetText(RATING, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring((edg and edg.mythicPlus and edg.mythicPlus.overallScore) or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "ilvl" then
        GameTooltip:SetText(L["TT_COL_ILVL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.itemLevel or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif colKey == "level" then
        GameTooltip:SetText(L["COL_LEVEL"], OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        GameTooltip:AddLine(tostring(chd.level or 0), OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    else
        GameTooltip:SetText(colKey, OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    end
    GameTooltip:Show()
end

function ns.UI.ApplyProgressNameStyle()
    local text = ns.Fields:NameStyle() == "nameSmall" and L["COL_NAME_SMALL"] or CHARACTER
    for _, state in pairs(subTabState) do
        local cols = state.columns
        if cols then
            for i = 1, #cols do
                if cols[i].key == "name" then
                    cols[i].label = text
                end
            end
        end
    end
    local parent = ns.UI.progressTabFrame
    if not parent or not parent.subTabFrames then
        return
    end
    for _, frame in pairs(parent.subTabFrames) do
        if frame.dataTable then
            frame.dataTable:ApplyColumnTitles()
        end
        if frame:IsShown() and frame.refreshFunc then
            frame.refreshFunc(frame)
        end
    end
end

function ns.UI.CreateProgressTab(parent)
    local progressStats = ns.UI.ColumnsForFlavor({
        {label = L["CHARACTERS"], value = "0", ttTitle = L["CHARACTERS"], ttDesc = L["TT_PROGRESS_CHARACTERS_DESC"]},
        {games = { "retail" }, label = L["PROGRESS_KEYS"], value = "0", ttTitle = L["PROGRESS_KEYS"], ttDesc = L["TT_PROGRESS_KEYS_DESC"]},
        {games = { "retail" }, label = L["PROGRESS_VAULT"], value = "0", ttTitle = L["PROGRESS_VAULT"], ttDesc = L["TT_PROGRESS_VAULT_DESC"]},
        {games = { "retail" }, label = L["PROGRESS_HIGHEST_KEY"], value = "0", ttTitle = L["TT_PROGRESS_HIGHEST_KEY"], ttDesc = L["TT_PROGRESS_HIGHEST_KEY_DESC"]},
        {games = { "retail" }, label = L["PROGRESS_AVG_RATING"], value = "0", ttTitle = L["PROGRESS_AVG_RATING"], ttDesc = L["TT_PROGRESS_AVG_RATING_DESC"]},
        {label = L["PROGRESS_AVG_ILVL"], value = "0", ttTitle = L["PROGRESS_AVG_ILVL"], ttDesc = L["TT_PROGRESS_AVG_ILVL_DESC"]},
        {games = { "retail" }, label = L["PROGRESS_WORLD_BOSSES"], value = "0", ttTitle = L["TT_PROGRESS_WORLD_BOSSES"], ttDesc = L["TT_PROGRESS_WORLD_BOSSES_DESC"]},
    })
    local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
        height = 70,
        columns = #progressStats,
        stats = progressStats,
    })

    local trackingBar = OneWoW_GUI:CreateFrame(parent, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    trackingBar:SetPoint("TOPLEFT", overview.panel, "BOTTOMLEFT", 0, -4)
    trackingBar:SetPoint("TOPRIGHT", overview.panel, "BOTTOMRIGHT", 0, -4)
    trackingBar:SetHeight(36)

    local trackingPad = OneWoW_GUI:GetSpacing("SM")
    local trackingConfigBtn = OneWoW_GUI:CreateFitTextButton(trackingBar, {
        text = OPTIONS,
        height = 24,
        onClick = function()
            ns.UI.ShowProgressTrackingDialog()
        end,
    })
    trackingConfigBtn:SetPoint("RIGHT", trackingBar, "RIGHT", -trackingPad, 0)

    local seasonTitle = OneWoW_GUI:CreateFS(trackingBar, 13)
    seasonTitle:SetJustifyH("LEFT")
    seasonTitle:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(seasonTitle, "text", "TEXT_PRIMARY")

    local seasonVersion = OneWoW_GUI:CreateFS(trackingBar, 11)
    seasonVersion:SetJustifyH("RIGHT")
    seasonVersion:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(seasonVersion, "text", "TEXT_MUTED")

    local function LayoutTrackingBar()
        local verW = math.max(seasonVersion:GetStringWidth() or 0, 1)
        seasonVersion:ClearAllPoints()
        seasonVersion:SetPoint("RIGHT", trackingConfigBtn, "LEFT", -trackingPad, 0)
        seasonVersion:SetWidth(verW)
        seasonTitle:ClearAllPoints()
        seasonTitle:SetPoint("LEFT", trackingBar, "LEFT", trackingPad, 0)
        seasonTitle:SetPoint("RIGHT", seasonVersion, "LEFT", -trackingPad, 0)
    end

    trackingBar:SetScript("OnSizeChanged", LayoutTrackingBar)
    C_Timer.After(0.05, LayoutTrackingBar)

    parent.trackingBar = trackingBar
    parent.seasonTitleText = seasonTitle
    parent.seasonVersionText = seasonVersion
    parent.LayoutTrackingBar = LayoutTrackingBar
    ns.UI.RefreshTrackingBar(parent)

    local subTabFrames = {}
    local subTabGames = {
        mythicplus = { "retail" },
        raids = { "retail", "forever" },
        weekly = { "retail" },
        currencies = { "retail", "forever" },
    }
    local subTabOrder = {}
    for _, key in ipairs({ "mythicplus", "raids", "weekly", "currencies" }) do
        if ns.UI.RunsOn(subTabGames[key]) then
            subTabOrder[#subTabOrder + 1] = key
        end
    end
    local subTabNames = {
        mythicplus = L["SUBTAB_MYTHICPLUS"],
        raids      = RAIDS,
        weekly     = WEEKLY,
        currencies = L["SUBTAB_CURRENCIES"],
    }
    local subTabs = {}
    for i = 1, #subTabOrder do
        local key = subTabOrder[i]
        subTabs[i] = { id = key, label = subTabNames[key] }
    end

    local subTabBar = OneWoW_GUI:CreateSubTabBar(parent, {
        height = 28,
        tabs = subTabs,
        onSelect = function(name)
            currentSubTab = name
            for n, frame in pairs(subTabFrames) do
                if n == name then frame:Show() else frame:Hide() end
            end
            local frame = subTabFrames[name]
            if frame and frame.refreshFunc then
                frame.refreshFunc(frame)
            end
        end,
    })
    subTabBar:SetPoint("TOPLEFT", trackingBar, "BOTTOMLEFT", 0, -4)
    subTabBar:SetPoint("TOPRIGHT", trackingBar, "BOTTOMRIGHT", 0, -4)

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, subTabBar)
    local status = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = ns.UI.CharactersTrackedText(0),
    })

    for _, tabKey in ipairs(subTabOrder) do
        local contentFrame = CreateFrame("Frame", nil, rosterPanel)
        contentFrame:SetAllPoints(rosterPanel)
        contentFrame:Hide()
        subTabFrames[tabKey] = contentFrame
    end

    if subTabFrames["mythicplus"] then
        local mpCols = CreateMythicPlusColumns()
        CreateSubTabContent(subTabFrames["mythicplus"], mpCols, "mythicplus", subTabNames.mythicplus)
        subTabFrames["mythicplus"].refreshFunc = function(frame)
            RefreshSubTabContent(frame, "mythicplus", parent, BuildMythicPlusTooltip)
        end
    end

    if subTabFrames["raids"] then
        local raidCols = CreateRaidsColumns()
        CreateSubTabContent(subTabFrames["raids"], raidCols, "raids", subTabNames.raids)
        subTabFrames["raids"].refreshFunc = function(frame)
            RefreshSubTabContent(frame, "raids", parent, BuildRaidsTooltip)
        end
    end

    if subTabFrames["weekly"] then
        local weeklyCols = CreateWeeklyColumns()
        CreateSubTabContent(subTabFrames["weekly"], weeklyCols, "weekly", subTabNames.weekly)
        subTabFrames["weekly"].refreshFunc = function(frame)
            RefreshSubTabContent(frame, "weekly", parent, BuildWeeklyTooltip)
        end
    end

    if subTabFrames["currencies"] then
        local curCols = CreateCurrenciesColumns()
        CreateSubTabContent(subTabFrames["currencies"], curCols, "currencies", subTabNames.currencies)
        subTabFrames["currencies"].refreshFunc = function(frame)
            RefreshSubTabContent(frame, "currencies", parent, BuildCurrenciesTooltip)
        end
    end

    parent.overviewPanel = overview.panel
    parent.statsContainer = overview.statsContainer
    parent.statBoxes = overview.statBoxes
    parent.trackingBar = trackingBar
    parent.rosterPanel = rosterPanel
    parent.subTabBar = subTabBar
    parent.subTabButtons = subTabBar.buttons
    parent.subTabFrames = subTabFrames
    parent.statusBar = status.bar
    parent.statusText = status.text

    OneWoW_GUI:ApplyFontToFrame(parent)

    C_Timer.After(0.5, function()
        if subTabOrder[1] then
            subTabBar:Select(subTabOrder[1])
        end
        if ns.UI.RefreshProgressStats then
            ns.UI.RefreshProgressStats(parent)
        end
    end)

    local function RefreshProgress()
        if ns.UI.RefreshProgressTab then
            ns.UI.RefreshProgressTab(parent)
        end
    end
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", RefreshProgress)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Endgame", RefreshProgress)

    if ns.UI.RegisterRosterTabFrame then
        ns.UI.RegisterRosterTabFrame("progress", parent)
    end
    ns.UI.progressTabFrame = parent
    ns.UI.ApplyProgressNameStyle()
end

function ns.UI.RefreshProgressTab(progressTab)
    if not progressTab then return end

    ns.UI.RefreshProgressStats(progressTab)
    ns.UI.RefreshTrackingBar(progressTab)

    if progressTab.subTabFrames and progressTab.subTabFrames[currentSubTab] then
        local frame = progressTab.subTabFrames[currentSubTab]
        if frame.refreshFunc then
            frame.refreshFunc(frame)
        end
    end

    OneWoW_GUI:ApplyFontToFrame(progressTab)
end

function ns.UI.RefreshProgressStats(progressTab)
    if not progressTab or not progressTab.statBoxes then return end
    if not OneWoW_AltTracker_Character_API then return end

    local charDB = OneWoW_AltTracker_Character_API.GetAllCharacters()
    local endgameDB = OneWoW_AltTracker_Endgame_API and OneWoW_AltTracker_Endgame_API.GetAllCharacters()

    local stats = {
        total = 0,
        keysHeld = 0,
        vaultReady = 0,
        bestRunLevel = 0,
        bestRunName = nil,
        bestRunChar = nil,
        bestRating = 0,
        bestRatingChar = nil,
        totalIlvl = 0,
        ilvlCount = 0,
        worldBossDone = 0,
    }

    for charKey, charData in pairs(charDB) do
        stats.total = stats.total + 1
        local edg = endgameDB and endgameDB[charKey]

        if edg and edg.mythicPlus then
            local mp = edg.mythicPlus
            if mp.currentKeystone and (mp.currentKeystone.level or 0) > 0 then
                stats.keysHeld = stats.keysHeld + 1
            end
            if mp.overallScore and mp.overallScore > stats.bestRating then
                stats.bestRating = mp.overallScore
                stats.bestRatingChar = charData.name or charKey
            end
            if mp.seasonBest then
                for mapID, mapInfo in pairs(mp.seasonBest) do
                    if mapInfo.intime and (mapInfo.intime.level or 0) > stats.bestRunLevel then
                        stats.bestRunLevel = mapInfo.intime.level
                        local mapName = C_ChallengeMode.GetMapUIInfo(mapID)
                        stats.bestRunName = mapName
                        stats.bestRunChar = charData.name or charKey
                    end
                end
            end
        end

        if edg and edg.greatVault and edg.greatVault.activities then
            local acts = edg.greatVault.activities
            local function HasCompleted(list)
                if not list then return false end
                for _, act in ipairs(list) do
                    if (act.threshold or 0) > 0 and (act.progress or 0) >= act.threshold then
                        return true
                    end
                end
                return false
            end
            if HasCompleted(acts.raid) or HasCompleted(acts.dungeon) or HasCompleted(acts.world) then
                stats.vaultReady = stats.vaultReady + 1
            end
        end

        if charData.itemLevel and charData.itemLevel > 0 then
            stats.totalIlvl = stats.totalIlvl + charData.itemLevel
            stats.ilvlCount = stats.ilvlCount + 1
        end

        local wbKilled = GetWorldBossKilled(edg)
        if wbKilled then stats.worldBossDone = stats.worldBossDone + 1 end
    end

    local avgIlvl = stats.ilvlCount > 0 and math.floor(stats.totalIlvl / stats.ilvlCount) or 0
    local total = stats.total

    local statBoxes = progressTab.statBoxes
    if not statBoxes then return end

    if statBoxes[1] then
        statBoxes[1].value:SetText(tostring(total))
        statBoxes[1].extraTooltipLines = nil
    end

    if statBoxes[2] then
        statBoxes[2].value:SetText(total > 0 and (stats.keysHeld .. "/" .. total) or "0")
        statBoxes[2].extraTooltipLines = nil
    end

    if statBoxes[3] then
        statBoxes[3].value:SetText(total > 0 and (stats.vaultReady .. "/" .. total) or "0")
        statBoxes[3].extraTooltipLines = nil
    end

    if statBoxes[4] then
        if stats.bestRunLevel > 0 then
            statBoxes[4].value:SetText("+" .. stats.bestRunLevel)
            statBoxes[4].extraTooltipLines = {}
            if stats.bestRunName then
                table.insert(statBoxes[4].extraTooltipLines, {text = "+" .. stats.bestRunLevel .. " " .. stats.bestRunName, r = 1, g = 1, b = 0})
            end
            if stats.bestRunChar then
                table.insert(statBoxes[4].extraTooltipLines, {text = stats.bestRunChar, r = 0.7, g = 0.7, b = 0.7})
            end
        else
            statBoxes[4].value:SetText("--")
            statBoxes[4].extraTooltipLines = nil
        end
    end

    if statBoxes[5] then
        if stats.bestRating > 0 then
            statBoxes[5].value:SetText(tostring(stats.bestRating))
            statBoxes[5].extraTooltipLines = {}
            if stats.bestRatingChar then
                table.insert(statBoxes[5].extraTooltipLines, {text = stats.bestRatingChar, r = 0.7, g = 0.7, b = 0.7})
            end
        else
            statBoxes[5].value:SetText("--")
            statBoxes[5].extraTooltipLines = nil
        end
    end

    if statBoxes[6] then
        statBoxes[6].value:SetText(avgIlvl > 0 and tostring(avgIlvl) or "--")
        statBoxes[6].extraTooltipLines = nil
    end

    if statBoxes[7] then
        statBoxes[7].value:SetText(total > 0 and (stats.worldBossDone .. "/" .. total) or "0")
        statBoxes[7].extraTooltipLines = nil
    end

    ns.UI.RefreshTrackingBar(progressTab)
end

function ns.UI.RefreshTrackingBar(progressTab)
    if not progressTab then return end
    local title, version = ns.UI.GetSeasonIdentity()
    if progressTab.seasonTitleText then
        progressTab.seasonTitleText:SetText(title)
    end
    if progressTab.seasonVersionText then
        progressTab.seasonVersionText:SetText(version)
    end
    if progressTab.LayoutTrackingBar then
        progressTab.LayoutTrackingBar()
    end
end
