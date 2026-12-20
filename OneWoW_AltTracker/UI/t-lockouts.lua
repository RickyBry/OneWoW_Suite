local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local TABLE_ID = "AltTracker.lockouts"
local HEADER_H = 26
local ROW_H = 32
local ROW_GAP = 2

local currentSortColumn = nil
local currentSortAscending = true
local characterRows = {}

local LOCKOUT_INDEX = {
    lockout1 = 1,
    lockout2 = 2,
    lockout3 = 3,
    lockout4 = 4,
}

local function SavedColumnKeys()
    local keys = ns.db and ns.db.global and ns.db.global.lockoutColumns
    if type(keys) == "table" and #keys > 0 then
        return keys
    end
end

local function SaveColumnKeys(tab, keys)
    tab.columnKeys = keys
    if ns.db and ns.db.global then
        ns.db.global.lockoutColumns = keys
    end
end

local function ColumnKeys(cols)
    local keys = {}
    for i = 1, #cols do
        keys[i] = cols[i].key
    end
    return keys
end

local function CopyCol(col)
    return {
        key = col.key,
        label = col.label,
        width = col.width,
        minWidth = col.minWidth or col.width,
        fixed = col.fixed,
        align = col.align,
        sortable = col.sortable,
        flexWeight = col.flexWeight,
        ttTitle = col.ttTitle,
        ttDesc = col.ttDesc,
        headerIcon = col.headerIcon,
        headerIconAtlas = col.headerIconAtlas,
        headerIconSize = col.headerIconSize,
        dungData = col.dungData,
        raidData = col.raidData,
        currencyData = col.currencyData,
    }
end

local function DefForKey(key, byKey)
    if byKey[key] then
        return byKey[key]
    end
    if key == "expand" then
        return ns.Fields:ColumnDef("expand")
    end
    local def = ns.Fields:Get(key)
    if def and ns.Fields:Runs(def) then
        return ns.Fields:ColumnDef(key)
    end
end

local function ResolveColumns(catalog, savedKeys)
    ns.Fields:RegisterRosterColumns()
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
            out[#out + 1] = CopyCol(def)
            seen[def.key] = true
        end
    end
    if not seen.expand then
        local expandDef = DefForKey("expand", byKey)
        if expandDef then
            tinsert(out, 1, CopyCol(expandDef))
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
            tinsert(out, at, CopyCol(nameDef))
        end
    end
    if #out == 0 and savedKeys ~= nil then
        return ResolveColumns(catalog, nil)
    end
    return out
end

local function IdsWithoutExpand(tab)
    local keys = {}
    local cols = tab.columnsConfig or {}
    for i = 1, #cols do
        if cols[i].key ~= "expand" then
            keys[#keys + 1] = cols[i].key
        end
    end
    return keys
end

local function ExpandIndex(tab)
    local cols = tab.columnsConfig or {}
    for i = 1, #cols do
        if cols[i].key == "expand" then
            return i
        end
    end
    return 1
end

local function KeysFromMenu(tab, ids)
    local expandAt = ExpandIndex(tab)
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
    tinsert(keys, expandAt, "expand")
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
        tinsert(keys, at, "name")
    end
    return keys
end

local function DefaultColumns()
    return {
        {key = "expand", label = "", width = 25, fixed = true, align = "icon", sortable = false, ttTitle = L["TT_COL_EXPAND"], ttDesc = L["TT_COL_EXPAND_DESC"]},
        {key = "star", label = "", width = 30, fixed = true, align = "icon", sortable = false, ttTitle = L["TT_COL_STAR"], ttDesc = L["TT_COL_STAR_DESC"]},
        {key = "faction", label = L["COL_FACTION"], width = 25, fixed = true, align = "icon", sortable = false, ttTitle = FACTION, ttDesc = L["TT_COL_FACTION_DESC"]},
        {key = "mail", label = L["COL_MAIL"], width = 35, fixed = true, align = "icon", sortable = false, ttTitle = L["MAIL"], ttDesc = L["TT_COL_MAIL_DESC"]},
        {key = "name", label = CHARACTER, width = 135, fixed = false, align = "left", ttTitle = CHARACTER, ttDesc = L["TT_COL_CHARACTER_DESC"]},
        {key = "level", label = L["COL_LEVEL"], width = 40, fixed = true, align = "center", ttTitle = LEVEL, ttDesc = L["TT_COL_LEVEL_DESC"]},
        {key = "lockout1", label = L["LOCKOUTS_COL_LOCKOUT_1"], width = 120, fixed = false, align = "left", ttTitle = L["TT_COL_LOCKOUT_1"], ttDesc = L["TT_COL_LOCKOUT_1_DESC"]},
        {key = "lockout2", label = L["LOCKOUTS_COL_LOCKOUT_2"], width = 120, fixed = false, align = "left", ttTitle = L["TT_COL_LOCKOUT_2"], ttDesc = L["TT_COL_LOCKOUT_2_DESC"]},
        {key = "lockout3", label = L["TT_COL_LOCKOUT_3"], width = 120, fixed = false, align = "left", ttTitle = L["TT_COL_LOCKOUT_3"], ttDesc = L["TT_COL_LOCKOUT_3_DESC"]},
        {key = "lockout4", label = L["TT_COL_LOCKOUT_4"], width = 120, fixed = false, align = "left", ttTitle = L["TT_COL_LOCKOUT_4"], ttDesc = L["TT_COL_LOCKOUT_4_DESC"]},
        {key = "expires", label = L["TT_COL_EXPIRES"], width = 80, fixed = false, align = "left", ttTitle = L["TT_COL_EXPIRES"], ttDesc = L["TT_COL_EXPIRES_DESC"]},
    }
end

local function OnHeaderCreate(btn, col)
    if col.key == "expand" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        icon:SetAtlas("Gamepad_Rev_Plus_64")
        btn.icon = icon
        if btn.text then btn.text:SetText("") end
    elseif col.key == "faction" then
        if btn.text then btn.text:SetText("") end
    elseif col.key == "mail" then
        local mail = OneWoW_GUI:CreateMailIcon(btn, { size = 12, plain = true })
        mail:SetPoint("CENTER")
        btn.icon = mail
        if btn.text then btn.text:SetText("") end
    elseif col.key == "star" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(12, 12)
        icon:SetPoint("CENTER")
        OneWoW_GUI:SetFavoriteAtlasTexture(icon)
        btn.icon = icon
        if btn.text then btn.text:SetText("") end
    end
    local custom = col.key and OneWoW_GUI:ColumnTitle(TABLE_ID, col.key)
    if custom and custom ~= "" then
        if btn.text then
            btn.text:SetText(custom)
        end
        if btn.icon then
            btn.icon:Hide()
        end
    end
end

local function ApplyNameLabel(tab)
    local cols = tab.columnsConfig
    if not cols then
        return
    end
    local label = (ns.Fields:NameStyle() == "nameSmall") and L["COL_NAME_SMALL"] or CHARACTER
    for i = 1, #cols do
        if cols[i].key == "name" then
            cols[i].label = label
        end
    end
    if tab.dataTable then
        tab.dataTable:ApplyColumnTitles()
    end
end

local function MeasureColumns(tab, allChars)
    local cols = tab.columnsConfig
    if not cols then
        return
    end
    local nameCol, serverCol
    for i = 1, #cols do
        if cols[i].key == "name" then
            nameCol = cols[i]
        elseif cols[i].key == "server" then
            serverCol = cols[i]
        end
    end
    local maxName = nameCol and (nameCol.width or 135) or 0
    local maxServer = serverCol and (serverCol.width or 90) or 0
    for i = 1, #allChars do
        local info = allChars[i]
        if nameCol then
            local w = ns.UI.RosterNameWidth(info.key, info.data) + 16
            if w > maxName then
                maxName = w
            end
        end
        if serverCol then
            local text = ns.Fields:Text("server", info.key, info.data)
            local w = OneWoW_GUI:MeasureStringWidth(text, 12) + 12
            if w > maxServer then
                maxServer = w
            end
        end
    end
    if nameCol then
        nameCol.minWidth = maxName
    end
    if serverCol then
        serverCol.minWidth = maxServer
    end
    for i = 1, #cols do
        local col = cols[i]
        if LOCKOUT_INDEX[col.key] or col.key == "expires" then
            local maxW = col.width or 80
            for j = 1, #allChars do
                local info = allChars[j]
                local text = ns.Fields:Text(col.key, info.key, info.data)
                local w = OneWoW_GUI:MeasureStringWidth(text, 12) + 12
                if w > maxW then
                    maxW = w
                end
            end
            col.minWidth = maxW
        end
    end
end

local function ActiveLockouts(charKey)
    local data = ns.Fields:Endgame(charKey)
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
                difficulty = lock.difficultyName,
                progress = lock.encounterProgress or 0,
                total = lock.numEncounters or 0,
                left = lock.reset,
                expires = now + lock.reset,
                isRaid = lock.isRaid ~= false,
            }
        end
    end
    sort(out, function(a, b)
        return a.left < b.left
    end)
    return out
end

local function FormatRemain(seconds)
    seconds = seconds or 0
    if seconds < 0 then
        seconds = 0
    end
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    if days > 0 then
        return string.format("%dd %dh", days, hours)
    elseif hours > 0 then
        return string.format("%dh %dm", hours, minutes)
    end
    return string.format("%dm", minutes)
end

local function FormatRemainHours(seconds)
    seconds = seconds or 0
    if seconds < 0 then
        seconds = 0
    end
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    if days > 0 then
        return string.format("%dd %dh", days, hours)
    end
    return string.format("%dh", hours)
end

local function Justify(fs, align)
    fs:SetWordWrap(false)
    if align == "right" then
        fs:SetJustifyH("RIGHT")
    elseif align == "center" then
        fs:SetJustifyH("CENTER")
    else
        fs:SetJustifyH("LEFT")
    end
end

local function PaintRosterText(fs, key, charData)
    if key == "itemLevel" and charData.itemLevelColor then
        local c = charData.itemLevelColor
        fs:SetTextColor(c.r, c.g, c.b)
        return
    end
    if key == "class" or (key == "name" and ns.Fields:NameUsesClassColor()) then
        local classColor = RAID_CLASS_COLORS[charData.class]
        if classColor then
            fs:SetTextColor(classColor.r, classColor.g, classColor.b)
            return
        end
    end
    if key == "server" or key == "lastSeen" then
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        return
    end
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
end

local function Tag(cell, key)
    if cell then
        cell.columnKey = key
    end
    return cell
end

local function AttachTooltip(region, fill)
    region:EnableMouse(true)
    region:SetScript("OnEnter", function(self)
        fill(self)
    end)
    region:SetScript("OnLeave", GameTooltip_Hide)
end

local function AddLockoutTooltip(fs, lock)
    AttachTooltip(fs, function(self)
        local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(lock.name or "", pr, pg, pb)
        GameTooltip:AddLine(string.format("%s: %s", L["LOCKOUTS_DIFFICULTY"], lock.difficulty or ""), sr, sg, sb)
        if lock.total and lock.total > 0 then
            GameTooltip:AddLine(string.format("%s: %d/%d", L["PROGRESS"], lock.progress or 0, lock.total), ar, ag, ab)
        end
        GameTooltip:AddLine(string.format("%s: %s", L["LOCKOUTS_UNLOCKS_IN"], FormatRemain(lock.left)), tr, tg, tb)
        GameTooltip:Show()
    end)
end

local function CreateTextCell(charRow, col, text)
    local fs = OneWoW_GUI:CreateFS(charRow, 12)
    fs:SetText(text)
    Justify(fs, col.align)
    return fs
end

local function CreateCell(charRow, col, ctx)
    local key = col.key
    if key == "expand" then
        return Tag(charRow.cells[1], "expand")
    end
    if key == "star" then
        return Tag(ns.UI.CreateFavoriteStarButton(charRow, ctx.charKey), key)
    end
    if key == "name" then
        return ns.UI.CreateRosterNameCell(charRow, ctx.charKey, ctx.charData)
    end
    if key == "faction" then
        return Tag(OneWoW_GUI:CreateFactionIcon(charRow, { faction = ctx.charData.faction }), key)
    end
    if key == "mail" then
        local hasMail = ns.UI.GetHasMailForChar(ctx.charKey)
        local mailCell = OneWoW_GUI:CreateMailIcon(charRow, { hasMail = hasMail })
        charRow.mailCell = mailCell
        ns.UI.RegisterMailIconCell(mailCell, ctx.charKey)
        return Tag(mailCell, key)
    end
    local index = LOCKOUT_INDEX[key]
    if index then
        local lock = ctx.lockouts[index]
        local fs = CreateTextCell(charRow, col, lock and ns.Fields:Text(key, ctx.charKey, ctx.charData) or "-")
        if lock then
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
            AddLockoutTooltip(fs, lock)
        else
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        end
        return Tag(fs, key)
    end
    if key == "expires" then
        local fs
        if #ctx.lockouts > 0 then
            fs = CreateTextCell(charRow, col, ns.Fields:Text("expires", ctx.charKey, ctx.charData))
            OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_SECONDARY")
        else
            fs = CreateTextCell(charRow, col, "-")
            OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        end
        return Tag(fs, key)
    end
    if key == "money" then
        local copper = ctx.charData.money or 0
        local fs = CreateTextCell(charRow, col, OneWoW.Format.FormatGold(copper))
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        return Tag(fs, key)
    end
    local fs = CreateTextCell(charRow, col, ns.Fields:Text(key, ctx.charKey, ctx.charData))
    PaintRosterText(fs, key, ctx.charData)
    return Tag(fs, key)
end

local function SortValue(charKey, charData, col)
    if ns.Fields:Get(col) then
        return ns.Fields:SortValue(col, charKey, charData)
    end
    return charData.name or ""
end

local function BuildExpandedPanels(ef, data)
    local grid = OneWoW_GUI:CreateExpandedPanelGrid(ef)
    local raidList = {}
    local dungeonList = {}
    for _, lockout in ipairs(data.lockouts) do
        if lockout.isRaid then
            tinsert(raidList, lockout)
        else
            tinsert(dungeonList, lockout)
        end
    end

    local pRaids = grid:AddPanel(RAIDS)
    local pDungeons = grid:AddPanel(DUNGEONS)

    if #raidList > 0 then
        for _, lockout in ipairs(raidList) do
            local timeLeftText = FormatRemainHours(lockout.left)
            local progressText = string.format("(%d/%d)", lockout.progress, lockout.total)
            grid:AddLine(pRaids, string.format("%s %s", lockout.difficulty or "", lockout.name or ""))
            grid:AddLine(pRaids, "  " .. progressText .. " - " .. timeLeftText, "ACCENT_SECONDARY")
        end
    else
        grid:AddLine(pRaids, L["LOCKOUTS_NO_RAID"], "TEXT_SECONDARY")
    end

    if #dungeonList > 0 then
        for _, lockout in ipairs(dungeonList) do
            local timeLeftText = FormatRemainHours(lockout.left)
            grid:AddLine(pDungeons, string.format("%s %s", lockout.difficulty or "", lockout.name or ""))
            grid:AddLine(pDungeons, "  " .. timeLeftText, "ACCENT_SECONDARY")
        end
    else
        grid:AddLine(pDungeons, L["LOCKOUTS_NO_DUNGEON"], "TEXT_SECONDARY")
    end

    grid:Finish()
end

function ns.UI.CreateLockoutsTab(parent)
    local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
        height = 70,
        columns = 5,
        stats = {
            { label = L["ATTENTION"], value = "0", ttTitle = L["ATTENTION"], ttDesc = L["TT_LOCKOUTS_ATTENTION_DESC"] },
            { label = L["LOCKOUTS_ACTIVE"], value = "0", ttTitle = L["TT_LOCKOUTS_ACTIVE"], ttDesc = L["TT_LOCKOUTS_ACTIVE_DESC"] },
            { label = DUNGEONS, value = "0", ttTitle = DUNGEONS, ttDesc = L["TT_LOCKOUTS_DUNGEONS_DESC"] },
            { label = RAIDS, value = "0", ttTitle = RAIDS, ttDesc = L["TT_LOCKOUTS_RAIDS_DESC"] },
            { label = L["LOCKOUTS_NEXT_IN"], value = "0m", ttTitle = L["LOCKOUTS_NEXT_IN"], ttDesc = L["TT_LOCKOUTS_NEXT_IN_DESC"] },
        },
    })

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, overview.panel)
    local catalog = DefaultColumns()
    parent.columnCatalog = catalog
    parent.columnKeys = SavedColumnKeys()
    local columns = ResolveColumns(catalog, parent.columnKeys)
    parent.columnsConfig = columns

    local dt
    dt = OneWoW_GUI:CreateDataTable(rosterPanel, {
        columns = columns,
        headerHeight = HEADER_H,
        rowHeight = ROW_H,
        reorderColumns = true,
        tableId = TABLE_ID,
        tabName = L["LOCKOUTS"],
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onHeaderCreate = OnHeaderCreate,
        buildColumnMenu = function(col, menu)
            return ns.UI.RosterColumnMenuEntries(col.key, menu, {
                getIds = function()
                    return IdsWithoutExpand(parent)
                end,
                setIds = function(ids)
                    local keys = KeysFromMenu(parent, ids)
                    SaveColumnKeys(parent, keys)
                    local cols = ResolveColumns(parent.columnCatalog, keys)
                    parent.columnsConfig = cols
                    dt:SetColumns(cols)
                end,
                refresh = function()
                    ns.UI.RefreshLockoutsTab(parent)
                end,
            })
        end,
        onColumnsReordered = function(cols)
            parent.columnsConfig = cols
            SaveColumnKeys(parent, ColumnKeys(cols))
        end,
        onResetColumns = function()
            SaveColumnKeys(parent, nil)
            local fresh = ResolveColumns(parent.columnCatalog, nil)
            parent.columnsConfig = fresh
            dt:SetColumns(fresh)
            ns.UI.RefreshLockoutsTab(parent)
        end,
        onSort = function(sortColumn, sortAscending)
            currentSortColumn = sortColumn
            currentSortAscending = sortAscending
            ns.UI.RefreshLockoutsTab(parent)
        end,
    })

    local statusBar = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = ns.UI.CharactersTrackedText(0),
    })

    parent.dataTable = dt
    parent.headerRow = dt.headerRow
    parent.scrollContent = dt.scrollContent
    parent.rosterPanel = rosterPanel
    parent.statBoxes = overview.statBoxes
    parent.statusText = statusBar.text
    parent.statusBar = statusBar.bar

    OneWoW_GUI:ApplyFontToFrame(parent)

    local function RefreshLockouts()
        ns.UI.RefreshLockoutsTab(parent)
    end
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", RefreshLockouts)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Endgame", RefreshLockouts)

    ns.UI.RegisterRosterTabFrame("lockouts", parent)
end

function ns.UI.RefreshLockoutsTab(lockoutsTab)
    if not lockoutsTab then
        return
    end
    if not OneWoW_AltTracker_Character_API then
        return
    end
    if not OneWoW_AltTracker_Endgame_API then
        return
    end
    local columns = lockoutsTab.columnsConfig
    if not columns then
        return
    end

    ApplyNameLabel(lockoutsTab)

    local allChars = ns.UI.GetSortedCharacters(SortValue, currentSortColumn, currentSortAscending)
    if lockoutsTab.statusText then
        lockoutsTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    local scrollContent = lockoutsTab.scrollContent
    local dt = lockoutsTab.dataTable
    if not scrollContent then
        return
    end

    OneWoW_GUI:ClearDataRows(scrollContent)
    wipe(characterRows)
    if dt then
        dt:ClearRows()
    end

    if #allChars == 0 then
        ns.UI.RefreshLockoutsStats(lockoutsTab)
        return
    end

    MeasureColumns(lockoutsTab, allChars)

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data
        local lockouts = ActiveLockouts(charKey)

        local charRow = OneWoW_GUI:CreateDataRow(scrollContent, {
            rowHeight = ROW_H,
            rowGap = ROW_GAP,
            data = {
                charKey = charKey,
                charData = charData,
                lockouts = lockouts,
            },
            createDetails = function(ef, d)
                BuildExpandedPanels(ef, d)
                OneWoW_GUI:ApplyFontToFrame(ef)
            end,
        })
        charRow.charKey = charKey

        local ctx = {
            charKey = charKey,
            charData = charData,
            lockouts = lockouts,
        }
        local ordered = {}
        for i = 1, #columns do
            local cell = CreateCell(charRow, columns[i], ctx)
            if cell then
                ordered[#ordered + 1] = cell
            end
        end
        charRow.cells = ordered

        tinsert(characterRows, charRow)
        if dt then
            dt:RegisterRow(charRow)
        end
    end

    OneWoW_GUI:LayoutDataRows(scrollContent, { rowHeight = ROW_H, rowGap = ROW_GAP })

    if not lockoutsTab._didInitialExpand and characterRows[1] then
        characterRows[1]:Expand()
        lockoutsTab._didInitialExpand = true
    end

    if lockoutsTab.statusText then
        lockoutsTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    ns.UI.RefreshLockoutsStats(lockoutsTab)
    OneWoW_GUI:ApplyFontToFrame(lockoutsTab)
    if dt then
        dt.UpdateColumnLayout()
        dt.UpdateSortIndicators()
    end
end

function ns.UI.RefreshLockoutsStats(lockoutsTab)
    if not lockoutsTab or not lockoutsTab.statBoxes then
        return
    end
    if not OneWoW_AltTracker_Character_API then
        return
    end
    if not OneWoW_AltTracker_Endgame_API then
        return
    end

    local attention = 0
    local active = 0
    local dungeons = 0
    local raids = 0
    local soonestLeft = nil

    for charKey in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        local list = ActiveLockouts(charKey)
        if #list == 0 then
            attention = attention + 1
        end
        for i = 1, #list do
            local lock = list[i]
            active = active + 1
            if lock.isRaid then
                raids = raids + 1
            else
                dungeons = dungeons + 1
            end
            if not soonestLeft or lock.left < soonestLeft then
                soonestLeft = lock.left
            end
        end
    end

    local statBoxes = lockoutsTab.statBoxes
    if not statBoxes then
        return
    end
    if statBoxes[1] then
        statBoxes[1].value:SetText(tostring(attention))
    end
    if statBoxes[2] then
        statBoxes[2].value:SetText(tostring(active))
    end
    if statBoxes[3] then
        statBoxes[3].value:SetText(tostring(dungeons))
    end
    if statBoxes[4] then
        statBoxes[4].value:SetText(tostring(raids))
    end
    if statBoxes[5] then
        if soonestLeft then
            statBoxes[5].value:SetText(FormatRemain(soonestLeft))
        else
            statBoxes[5].value:SetText("-")
        end
    end
end
