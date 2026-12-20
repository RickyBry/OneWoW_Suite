local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local EQUIPMENT_TABLE_ID = "AltTracker.equipment"

local currentSortColumn = nil
local currentSortAscending = true
local characterRows = {}

-- Defaults match OneWoW_QoL charinfo; user overrides live in that panel and are
-- read via OneWoW_QoL_API.IsEnchantSlotEnabled when QoL is loaded.
local ENCHANT_SLOT_DEFAULTS = {
    [1]  = true,
    [2]  = false,
    [3]  = true,
    [5]  = true,
    [6]  = false,
    [7]  = true,
    [8]  = true,
    [9]  = true,
    [10] = false,
    [11] = true,
    [12] = true,
    [15] = true,
    [16] = true,
    [17] = true,
}

local OFFHAND_SLOT = 17

local function IsEnchantSlotEnabled(slotId)
    local defaultVal = ENCHANT_SLOT_DEFAULTS[slotId]
    if defaultVal == nil then return false end
    if OneWoW_QoL_API and OneWoW_QoL_API.IsEnchantSlotEnabled then
        return OneWoW_QoL_API.IsEnchantSlotEnabled(slotId)
    end
    return defaultVal
end

local function IsOffHandWeapon(item)
    if not item or not item.itemID then return false end
    local invType = C_Item.GetItemInventoryTypeByID(item.itemID)
    if not invType then return false end
    return invType == Enum.InventoryType.IndexWeaponType
        or invType == Enum.InventoryType.IndexWeaponoffhandType
        or invType == Enum.InventoryType.IndexWeaponmainhandType
end

local function IsSlotEnchantable(slotId, equipment)
    if not IsEnchantSlotEnabled(slotId) then return false end
    if slotId == OFFHAND_SLOT then
        return equipment and IsOffHandWeapon(equipment[OFFHAND_SLOT]) or false
    end
    return true
end

-- Prefer scan-time enchantID; fall back to charinfo-style link parse for older SV.
local function ItemHasEnchant(item)
    if type(item.enchantID) == "number" then
        return item.enchantID > 0
    end
    if not item.itemLink then return false end
    local itemString = item.itemLink:match("item:([%-?%d:]+)")
    if not itemString then return false end
    local fields = { strsplit(":", itemString) }
    local enchantID = tonumber(fields[2])
    return enchantID and enchantID > 0
end

-- Today's equipment columns. Added catalog columns use Fields:ColumnDef.
-- The saved key list is ns.db.global.equipmentColumns. Empty means these defaults.
local function EquipmentColumnTemplate()
    return {
    {key = "expand",    label = "",                          width = 25,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_EXPAND"],            ttDesc = L["TT_COL_EXPAND_DESC"]},
    {key = "star",      label = "",                          width = 30,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_STAR"],              ttDesc = L["TT_COL_STAR_DESC"]},
    {key = "faction",   label = L["COL_FACTION"],            width = 25,  fixed = true,  align = "center", sortable = false, ttTitle = FACTION,           ttDesc = L["TT_COL_FACTION_DESC"]},
    {key = "mail",      label = L["COL_MAIL"],               width = 35,  fixed = true,  align = "center", sortable = false, ttTitle = L["MAIL"],              ttDesc = L["TT_COL_MAIL_DESC"]},
    {key = "name",      label = CHARACTER,          width = 135, fixed = false, align = "left",                     ttTitle = CHARACTER,         ttDesc = L["TT_COL_CHARACTER_DESC"]},
    {key = "level",     label = L["COL_LEVEL"],              width = 40,  fixed = true,  align = "center",                   ttTitle = LEVEL,             ttDesc = L["TT_COL_LEVEL_DESC"]},
    {key = "itemLevel", label = L["COL_ITEM_LEVEL"],     width = 50,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_ILVL"],             ttDesc = L["TT_COL_ILVL_DESC"]},
    {key = "durability", label = L["EQUIPMENT_COL_DURABILITY"], width = 50, fixed = false, align = "center",                  ttTitle = DURABILITY,       ttDesc = L["TT_COL_DURABILITY_DESC"]},
    {key = "enchants",  label = L["EQUIPMENT_COL_ENCHANTS"], width = 60,  fixed = false, align = "center",                   ttTitle = ENCHANTS,         ttDesc = L["TT_COL_ENCHANTS_DESC"]},
    {key = "gems",      label = L["EQUIPMENT_COL_GEMS"],    width = 60,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_GEMS"],             ttDesc = L["TT_COL_GEMS_DESC"]},
    {key = "tierSet",   games = { "retail" }, label = L["EQUIPMENT_COL_TIER_SET"], width = 45,  fixed = false, align = "center",                   ttTitle = L["TT_COL_TIER_SET"],         ttDesc = L["TT_COL_TIER_SET_DESC"]},
    {key = "str",       label = STR,      width = 45,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_STR"],              ttDesc = L["TT_COL_STR_DESC"]},
    {key = "agi",       label = AGI,      width = 45,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_AGI"],              ttDesc = L["TT_COL_AGI_DESC"]},
    {key = "sta",       label = STA,      width = 45,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_STA"],              ttDesc = L["TT_COL_STA_DESC"]},
    {key = "int",       label = INT,      width = 45,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_INT"],              ttDesc = L["TT_COL_INT_DESC"]},
    {key = "armor",     label = ARMOR,    width = 50,  fixed = true,  align = "center",                   ttTitle = ARMOR,            ttDesc = L["TT_COL_ARMOR_DESC"]},
    {key = "ap",        label = L["EQUIPMENT_COL_AP"],       width = 50,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_AP"],               ttDesc = L["TT_COL_AP_DESC"]},
    {key = "crit",      label = L["EQUIPMENT_COL_CRIT"],     width = 45,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_CRIT"],             ttDesc = L["TT_COL_CRIT_DESC"]},
    {key = "haste",     label = L["TT_COL_HASTE"],    width = 50,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_HASTE"],            ttDesc = L["TT_COL_HASTE_DESC"]},
    {key = "mastery",   games = { "retail" }, label = L["EQUIPMENT_COL_MASTERY"],  width = 60,  fixed = false, align = "center",                   ttTitle = L["TT_COL_MASTERY"],          ttDesc = L["TT_COL_MASTERY_DESC"]},
    {key = "vers",      games = { "retail" }, label = L["EQUIPMENT_COL_VERS"],     width = 50,  fixed = true,  align = "center",                   ttTitle = L["TT_COL_VERS"],             ttDesc = L["TT_COL_VERS_DESC"]},
    {key = "status",    label = STATUS,   width = 40,  fixed = false, align = "center",                   ttTitle = STATUS,           ttDesc = L["TT_COL_STATUS_DESC"]},
    }
end

local function CopyColumn(col)
    local copy = {}
    for k, v in pairs(col) do
        copy[k] = v
    end
    return copy
end

local function NameLabel()
    if ns.Fields:NameStyle() == "nameSmall" then
        return L["COL_NAME_SMALL"]
    end
    return CHARACTER
end

local function BuildColumns(keys)
    local template = {}
    local flavored = ns.UI.ColumnsForFlavor(EquipmentColumnTemplate())
    for i = 1, #flavored do
        template[flavored[i].key] = flavored[i]
    end

    local function ColumnForKey(key)
        local base = template[key]
        if base then
            return CopyColumn(base)
        end
        local def = ns.Fields:Get(key)
        if not def or not ns.Fields:Runs(def) then
            return nil
        end
        return ns.Fields:ColumnDef(key)
    end

    local cols = {}
    local seen = {}
    local hasName = false
    local expandAt
    for i = 1, #keys do
        local key = keys[i]
        if key and not seen[key] then
            local col = ColumnForKey(key)
            if col then
                seen[key] = true
                if key == "name" then
                    col.label = NameLabel()
                    hasName = true
                end
                cols[#cols + 1] = col
                if key == "expand" then
                    expandAt = #cols
                end
            end
        end
    end
    if not expandAt then
        local expandCol = ColumnForKey("expand")
        if expandCol then
            tinsert(cols, 1, expandCol)
            expandAt = 1
        end
    end
    if not hasName then
        local nameCol = ColumnForKey("name")
        if nameCol then
            nameCol.label = NameLabel()
            local at = (expandAt or 0) + 1
            if at > #cols + 1 then
                at = #cols + 1
            end
            tinsert(cols, at, nameCol)
        end
    end
    return cols
end

local function DefaultEquipmentKeys()
    local keys = {}
    local flavored = ns.UI.ColumnsForFlavor(EquipmentColumnTemplate())
    for i = 1, #flavored do
        keys[i] = flavored[i].key
    end
    return keys
end

local function SavedEquipmentKeys()
    local keys = ns.db and ns.db.global and ns.db.global.equipmentColumns
    if type(keys) == "table" and #keys > 0 then
        return keys
    end
end

local function SaveEquipmentKeys(keys)
    if not ns.db or not ns.db.global then
        return
    end
    ns.db.global.equipmentColumns = keys
end

local function DefaultEquipmentColumns()
    return BuildColumns(SavedEquipmentKeys() or DefaultEquipmentKeys())
end

local function IdsWithoutExpand(cols)
    local keys = {}
    for i = 1, #(cols or {}) do
        if cols[i].key ~= "expand" then
            keys[#keys + 1] = cols[i].key
        end
    end
    return keys
end

local function ExpandIndex(cols)
    for i = 1, #(cols or {}) do
        if cols[i].key == "expand" then
            return i
        end
    end
    return 1
end

local function DurabilityColorKey(pct)
    if pct < 30 then
        return "TEXT_WARNING"
    end
    if pct < 70 then
        return "ACCENT_PRIMARY"
    end
    return "TEXT_FEATURES_ENABLED"
end

local function CountColorKey(missing, total)
    if total == 0 then
        return "TEXT_MUTED"
    end
    if missing == 0 then
        return "TEXT_FEATURES_ENABLED"
    end
    if missing >= 5 then
        return "TEXT_WARNING"
    end
    return "ACCENT_PRIMARY"
end

local function TierColorKey(count)
    if count == 0 then
        return "TEXT_WARNING"
    end
    if count < 5 then
        return "ACCENT_PRIMARY"
    end
    return "TEXT_FEATURES_ENABLED"
end

local function RestedColorKey(charKey, charData)
    local percent = 0
    local xp = charData.xp
    if xp and xp.maxXP and xp.maxXP > 0 then
        percent = math.floor((ns.AltTrackerFormatters:EstimateRestedXP(charData, charKey) / xp.maxXP) * 100)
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

local function PaintField(fs, key, charKey, charData, currentCharKey)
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
        if key == "lastSeen" and charKey == currentCharKey then
            colorKey = "TEXT_FEATURES_ENABLED"
        end
    elseif key == "guild" or key == "rank" then
        local guild = charData.guild
        local name = guild and guild.name
        local rank = guild and guild.rank
        if name == "" then
            name = nil
        end
        if rank == "" then
            rank = nil
        end
        local has = (key == "guild" and name) or (key == "rank" and rank)
        colorKey = has and "TEXT_PRIMARY" or "TEXT_MUTED"
    elseif key == "bags" then
        colorKey = "TEXT_FEATURES_ENABLED"
    elseif key == "rested" then
        colorKey = RestedColorKey(charKey, charData)
    end
    OneWoW_GUI:BindThemeColor(fs, "text", colorKey)
end

local function Justify(fs, align)
    if align == "right" then
        fs:SetJustifyH("RIGHT")
    elseif align == "center" then
        fs:SetJustifyH("CENTER")
    else
        fs:SetJustifyH("LEFT")
    end
    fs:SetWordWrap(false)
end

local function ShowLines(owner, title, titleKey, lines)
    local tr, tg, tb = OneWoW_GUI:GetThemeColor(titleKey)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:SetText(title, tr, tg, tb)
    for i = 1, #lines do
        local line = lines[i]
        local r, g, b = OneWoW_GUI:GetThemeColor(line.color)
        GameTooltip:AddLine(line.text, r, g, b, line.wrap)
    end
    GameTooltip:Show()
end

local function FillEnchantTip(myself)
    local key = CountColorKey(myself.missing, myself.total)
    local title = string.format(L["TT_ENCHANTS_PROGRESS"], myself.done, myself.total)
    ShowLines(myself, title, key, {
        { text = L["TT_ENCHANTS_TRACKED_NOTE"], color = "TEXT_SECONDARY", wrap = true },
        { text = L["TT_ENCHANTS_QUALITY_NOTE"], color = "TEXT_SECONDARY" },
    })
end

local function FillGemTip(myself)
    local key = CountColorKey(myself.missing, myself.total)
    local title = string.format(L["TT_GEMS_PROGRESS"], myself.done, myself.total)
    ShowLines(myself, title, key, {})
end

local function FillTierTip(myself)
    local scan = myself.scan
    local lines = {}
    if #scan.tierPieces > 0 then
        lines[#lines + 1] = { text = L["TT_TIER_FOUND"], color = "TEXT_PRIMARY" }
        for i = 1, #scan.tierPieces do
            lines[#lines + 1] = { text = "  " .. scan.tierPieces[i], color = "TEXT_ACCENT" }
        end
    end
    lines[#lines + 1] = { text = L["TT_TIER_TRACKING"], color = "TEXT_SECONDARY" }
    ShowLines(myself, string.format(L["TT_TIER_TITLE"], scan.tierCount), TierColorKey(scan.tierCount), lines)
end

local function StatusState(scan)
    if scan.durabilityPct < 30 or scan.missingEnchants >= 5 or scan.missingGems >= 5 then
        return "attention"
    end
    if scan.missingEnchants > 0 or scan.missingGems > 0 or scan.durabilityPct < 70 then
        return "review"
    end
    return "ok"
end

local function StatusLabel(state)
    if state == "attention" then
        return L["STATUS_ATTENTION"]
    end
    if state == "review" then
        return L["STATUS_REVIEW"]
    end
    return L["STATUS_OK"]
end

local function StatusColorKey(state)
    if state == "attention" then
        return "TEXT_WARNING"
    end
    if state == "review" then
        return "ACCENT_PRIMARY"
    end
    return "TEXT_FEATURES_ENABLED"
end

local function FillStatusTip(myself)
    local scan = myself.scan
    local lines = {}
    if scan.durabilityPct < 70 then
        lines[#lines + 1] = { text = string.format(L["TT_STATUS_REASON_DUR"], scan.durabilityPct), color = "TEXT_PRIMARY" }
    end
    if scan.missingEnchants > 0 then
        lines[#lines + 1] = { text = string.format(L["TT_STATUS_REASON_ENCHANT"], scan.missingEnchants), color = "TEXT_PRIMARY" }
    end
    if scan.missingGems > 0 then
        lines[#lines + 1] = { text = string.format(L["TT_STATUS_REASON_GEM"], scan.missingGems), color = "TEXT_PRIMARY" }
    end
    if scan.durabilityPct >= 70 and scan.missingEnchants == 0 and scan.missingGems == 0 then
        lines[#lines + 1] = { text = L["TT_STATUS_ALL_OK"], color = "TEXT_FEATURES_ENABLED" }
    end
    local state = StatusState(scan)
    ShowLines(myself, StatusLabel(state), StatusColorKey(state), lines)
end

local function ScanWorn(charKey, charData)
    local cd = OneWoW_AltTracker_Character_API.GetCharacterData(charKey)
    local equipment = cd and cd.equipment
    local totalDurability, durabilityItems = 0, 0
    local missingEnchants, totalEnchantable = 0, 0
    local missingGems, totalGemSlots = 0, 0
    local tierCount = 0
    local tierPieces = {}
    local lowSlots = 0
    if equipment then
        for slotId = 1, 19 do
            if slotId ~= 4 and slotId ~= 18 and slotId ~= 19 then
                local item = equipment[slotId]
                if item and item.itemLink then
                    if item.durability and item.maxDurability then
                        totalDurability = totalDurability + (item.durability / item.maxDurability * 100)
                        durabilityItems = durabilityItems + 1
                        if item.durability < item.maxDurability * 0.3 then
                            lowSlots = lowSlots + 1
                        end
                    end
                    if IsSlotEnchantable(slotId, equipment) and charData.level and charData.level >= 70 then
                        totalEnchantable = totalEnchantable + 1
                        if not ItemHasEnchant(item) then
                            missingEnchants = missingEnchants + 1
                        end
                    end
                    local itemSockets = item.numSockets or 0
                    totalGemSlots = totalGemSlots + itemSockets
                    missingGems = missingGems + math.max(0, itemSockets - (item.socketsWithGems or 0))
                    if item.setID and item.setID > 0 then
                        tierCount = tierCount + 1
                        if item.name then
                            tinsert(tierPieces, item.name)
                        end
                    end
                end
            end
        end
    end
    local durabilityPct = durabilityItems > 0 and math.floor(totalDurability / durabilityItems) or 100
    local statusScore = 0
    if durabilityPct < 30 or missingEnchants >= 5 or missingGems >= 5 then
        statusScore = 2
    elseif missingEnchants > 0 or missingGems > 0 or durabilityPct < 70 then
        statusScore = 1
    end
    return {
        durabilityPct = durabilityPct,
        missingEnchants = missingEnchants,
        totalEnchantable = totalEnchantable,
        missingGems = missingGems,
        totalGemSlots = totalGemSlots,
        tierCount = tierCount,
        tierPieces = tierPieces,
        lowSlots = lowSlots,
        statusScore = statusScore,
    }
end

local function EquipmentSortValue(charKey, charData, col)
    if col == "durability" or col == "enchants" or col == "gems" or col == "tierSet" or col == "status" then
        local scan = ScanWorn(charKey, charData)
        if col == "durability" then
            return scan.durabilityPct
        end
        if col == "enchants" then
            return scan.missingEnchants
        end
        if col == "gems" then
            return scan.missingGems
        end
        if col == "tierSet" then
            return scan.tierCount
        end
        return scan.statusScore
    end
    if ns.Fields:Get(col) then
        return ns.Fields:SortValue(col, charKey, charData)
    end
    return charData.name or ""
end

local function CountCell(charRow, rowHeight, text, colorKey, onEnter)
    local cell = CreateFrame("Frame", nil, charRow)
    cell:SetHeight(rowHeight)
    cell:EnableMouse(true)
    cell:SetScript("OnEnter", onEnter)
    cell:SetScript("OnLeave", GameTooltip_Hide)
    local fs = OneWoW_GUI:CreateFS(cell, 12)
    fs:SetPoint("CENTER")
    fs:SetJustifyH("CENTER")
    fs:SetWordWrap(false)
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", colorKey)
    return cell
end

local function MakeText(charRow, col, charKey, charData, currentCharKey)
    if col.key == "name" then
        return ns.UI.CreateRosterNameCell(charRow, charKey, charData)
    end
    local fs = OneWoW_GUI:CreateFS(charRow, 12)
    fs:SetText(ns.Fields:Text(col.key, charKey, charData))
    PaintField(fs, col.key, charKey, charData, currentCharKey)
    Justify(fs, col.align)
    fs.columnKey = col.key
    return fs
end

local function CreateEquipmentCell(charRow, col, charKey, charData, scan, rowHeight, currentCharKey)
    local key = col.key
    if key == "expand" then
        local cell = charRow.cells[1]
        if cell then
            cell.columnKey = "expand"
        end
        return cell
    end
    if key == "star" then
        local starBtn = ns.UI.CreateFavoriteStarButton(charRow, charKey)
        starBtn.columnKey = "star"
        return starBtn
    end
    if key == "faction" then
        local factionCell = OneWoW_GUI:CreateFactionIcon(charRow, { faction = charData.faction })
        factionCell.columnKey = "faction"
        return factionCell
    end
    if key == "mail" then
        local hasMail = ns.UI.GetHasMailForChar(charKey)
        local mailCell = OneWoW_GUI:CreateMailIcon(charRow, { hasMail = hasMail })
        mailCell.columnKey = "mail"
        charRow.mailCell = mailCell
        ns.UI.RegisterMailIconCell(mailCell, charKey)
        return mailCell
    end
    if key == "enchants" then
        local cell = CountCell(charRow, rowHeight, scan.totalEnchantable - scan.missingEnchants .. "/" .. scan.totalEnchantable, CountColorKey(scan.missingEnchants, scan.totalEnchantable), FillEnchantTip)
        cell.missing = scan.missingEnchants
        cell.total = scan.totalEnchantable
        cell.done = scan.totalEnchantable - scan.missingEnchants
        cell.columnKey = "enchants"
        return cell
    end
    if key == "gems" then
        local cell = CountCell(charRow, rowHeight, scan.totalGemSlots - scan.missingGems .. "/" .. scan.totalGemSlots, CountColorKey(scan.missingGems, scan.totalGemSlots), FillGemTip)
        cell.missing = scan.missingGems
        cell.total = scan.totalGemSlots
        cell.done = scan.totalGemSlots - scan.missingGems
        cell.columnKey = "gems"
        return cell
    end
    if key == "tierSet" then
        local cell = CountCell(charRow, rowHeight, scan.tierCount .. "/5", TierColorKey(scan.tierCount), FillTierTip)
        cell.scan = scan
        cell.columnKey = "tierSet"
        return cell
    end
    if key == "status" then
        local cell = CreateFrame("Frame", nil, charRow)
        cell:SetHeight(rowHeight)
        cell:EnableMouse(true)
        cell.scan = scan
        cell:SetScript("OnEnter", FillStatusTip)
        cell:SetScript("OnLeave", GameTooltip_Hide)
        local state = StatusState(scan)
        local icon = cell:CreateTexture(nil, "OVERLAY")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        if state == "attention" then
            icon:SetTexture("Interface\\FriendsFrame\\StatusIcon-DnD")
        elseif state == "review" then
            icon:SetTexture("Interface\\FriendsFrame\\StatusIcon-Away")
        else
            icon:SetTexture("Interface\\FriendsFrame\\StatusIcon-Online")
        end
        cell.columnKey = "status"
        return cell
    end
    if key == "durability" then
        local fs = OneWoW_GUI:CreateFS(charRow, 12)
        fs:SetText(ns.Fields:Text("durability", charKey, charData))
        OneWoW_GUI:BindThemeColor(fs, "text", DurabilityColorKey(scan.durabilityPct))
        Justify(fs, col.align)
        fs.columnKey = "durability"
        return fs
    end
    return MakeText(charRow, col, charKey, charData, currentCharKey)
end

local function onHeaderCreate(btn, col, _)
    if col.key == "expand" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        icon:SetAtlas("Gamepad_Rev_Plus_64")
        btn.icon = icon
        btn.text:SetText("")
    elseif col.key == "mail" then
        local mail = OneWoW_GUI:CreateMailIcon(btn, { size = 12, plain = true })
        mail:SetPoint("CENTER")
        btn.icon = mail
        btn.text:SetText("")
    elseif col.key == "star" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(12, 12)
        icon:SetPoint("CENTER")
        OneWoW_GUI:SetFavoriteAtlasTexture(icon)
        btn.icon = icon
        btn.text:SetText("")
    end
    local custom = col.key and OneWoW_GUI:ColumnTitle(EQUIPMENT_TABLE_ID, col.key)
    if custom and custom ~= "" then
        btn.text:SetText(custom)
        if btn.icon then
            btn.icon:Hide()
        end
    end
end

function ns.UI.CreateEquipmentTab(parent)
    local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
        height = 110,
        columns = 5,
        stats = {
            {label = L["ATTENTION"],       value = "0", ttTitle = L["ATTENTION"],       ttDesc = L["TT_EQUIPMENT_ATTENTION_DESC"]},
            {label = L["CHARACTERS"],      value = "0", ttTitle = L["CHARACTERS"],      ttDesc = L["TT_EQUIPMENT_CHARACTERS_DESC"]},
            {label = L["PROGRESS_AVG_ILVL"],        value = "0", ttTitle = L["TT_EQUIPMENT_AVG_ILVL"],        ttDesc = L["TT_EQUIPMENT_AVG_ILVL_DESC"]},
            {label = L["EQUIPMENT_HIGHEST_ILVL"],    value = "0", ttTitle = L["EQUIPMENT_HIGHEST_ILVL"],    ttDesc = L["TT_EQUIPMENT_HIGHEST_ILVL_DESC"]},
            {label = L["EQUIPMENT_LOWEST_ILVL"],     value = "0", ttTitle = L["EQUIPMENT_LOWEST_ILVL"],     ttDesc = L["TT_EQUIPMENT_LOWEST_ILVL_DESC"]},
            {label = L["EQUIPMENT_MISSING_ENCHANTS"], value = "0", ttTitle = L["EQUIPMENT_MISSING_ENCHANTS"], ttDesc = L["TT_EQUIPMENT_MISSING_ENCHANTS_DESC"]},
            {label = L["EQUIPMENT_MISSING_GEMS"],    value = "0", ttTitle = L["EQUIPMENT_MISSING_GEMS"],    ttDesc = L["TT_EQUIPMENT_MISSING_GEMS_DESC"]},
            {label = L["EQUIPMENT_LOW_DURABILITY"],  value = "0", ttTitle = L["EQUIPMENT_LOW_DURABILITY"],  ttDesc = L["TT_EQUIPMENT_LOW_DURABILITY_DESC"]},
            {label = L["EQUIPMENT_SET_BONUSES"],     value = "0", ttTitle = L["EQUIPMENT_SET_BONUSES"],     ttDesc = L["TT_EQUIPMENT_SET_BONUSES_DESC"]},
        },
    })

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, overview.panel)
    local columnsConfig = DefaultEquipmentColumns()

    local function SyncNameHeader()
        local cols = parent.columnsConfig
        if cols then
            for i = 1, #cols do
                if cols[i].key == "name" then
                    cols[i].label = NameLabel()
                end
            end
        end
        if parent.dataTable then
            parent.dataTable:ApplyColumnTitles()
        end
    end

    local dt
    dt = OneWoW_GUI:CreateDataTable(rosterPanel, {
        columns = columnsConfig,
        headerHeight = 26,
        rowHeight = 32,
        reorderColumns = true,
        tableId = EQUIPMENT_TABLE_ID,
        tabName = L["SUBTAB_EQUIPMENT"],
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onHeaderCreate = onHeaderCreate,
        buildColumnMenu = function(col, menu)
            return ns.UI.RosterColumnMenuEntries(col and col.key, menu, {
                getIds = function()
                    return IdsWithoutExpand(parent.columnsConfig)
                end,
                setIds = function(ids)
                    local expandAt = ExpandIndex(parent.columnsConfig)
                    local keys = {}
                    for i = 1, #ids do
                        if ids[i] ~= "expand" then
                            keys[#keys + 1] = ids[i]
                        end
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
                    local built = BuildColumns(keys)
                    parent.columnsConfig = built
                    SaveEquipmentKeys(keys)
                    dt:SetColumns(built)
                end,
                refresh = function()
                    SyncNameHeader()
                    ns.UI.RefreshEquipmentTab(parent)
                end,
            })
        end,
        onColumnsReordered = function(cols)
            parent.columnsConfig = cols
            local keys = {}
            for i = 1, #cols do
                keys[i] = cols[i].key
            end
            SaveEquipmentKeys(keys)
        end,
        onResetColumns = function()
            SaveEquipmentKeys(nil)
            local cols = BuildColumns(DefaultEquipmentKeys())
            parent.columnsConfig = cols
            dt:SetColumns(cols)
            ns.UI.RefreshEquipmentTab(parent)
        end,
        onSort = function(sortColumn, sortAscending)
            currentSortColumn = sortColumn
            currentSortAscending = sortAscending
            ns.UI.RefreshEquipmentTab(parent)
        end,
    })

    parent.dataTable = dt
    parent.columnsConfig = columnsConfig

    local status = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = ns.UI.CharactersTrackedText(0),
    })

    parent.overviewPanel = overview.panel
    parent.statsContainer = overview.statsContainer
    parent.statBoxes = overview.statBoxes
    parent.rosterPanel = rosterPanel
    parent.headerRow = dt.headerRow
    parent.scrollContent = dt.scrollContent
    parent.statusBar = status.bar
    parent.statusText = status.text

    OneWoW_GUI:ApplyFontToFrame(parent)

    local function RefreshEquipment()
        ns.UI.RefreshEquipmentTab(parent)
    end
    parent.Activate = RefreshEquipment
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", RefreshEquipment)
    OneWoW_GUI:RegisterSettingsCallback("OnMoneyDisplayChanged", parent, RefreshEquipment)

    local equipEventFrame = CreateFrame("Frame")
    equipEventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    equipEventFrame:RegisterEvent("PLAYER_AVG_ITEM_LEVEL_UPDATE")
    equipEventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
    equipEventFrame:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_INVENTORY_CHANGED" and unit ~= "player" then return end
        if parent:IsVisible() then
            C_Timer.After(1, function()
                if parent:IsVisible() then
                    ns.UI.RefreshEquipmentTab(parent)
                end
            end)
        end
    end)
    parent:HookScript("OnHide", function()
        equipEventFrame:UnregisterAllEvents()
    end)
    parent:HookScript("OnShow", function()
        equipEventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
        equipEventFrame:RegisterEvent("PLAYER_AVG_ITEM_LEVEL_UPDATE")
        equipEventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
        RefreshEquipment()
    end)

    ns.UI.RegisterRosterTabFrame("equipment", parent)
end

function ns.UI.RefreshEquipmentTab(equipmentTab)
    if not equipmentTab then return end
    if not OneWoW_AltTracker_Character_API then return end

    local allChars = ns.UI.GetSortedCharacters(EquipmentSortValue, currentSortColumn, currentSortAscending)
    local scrollContent = equipmentTab.scrollContent
    local dt = equipmentTab.dataTable
    if not scrollContent then return end

    OneWoW_GUI:ClearDataRows(scrollContent)
    wipe(characterRows)
    if dt then dt:ClearRows() end

    if #allChars == 0 then
        if equipmentTab.statusText then
            equipmentTab.statusText:SetText(ns.UI.CharactersTrackedText(0))
        end
        ns.UI.RefreshEquipmentStats(equipmentTab, allChars, 0, 0)
        if dt then dt.UpdateColumnLayout() end
        return
    end

    local columnsConfig = equipmentTab.columnsConfig
    local rowHeight = 32
    local rowGap = 2
    local totalILevel = 0
    local charCount = 0
    local currentCharKey = OneWoW_GUI:GetCharacterKey()

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data
        local ilvl = charData.itemLevel or 0
        if ilvl > 0 then
            totalILevel = totalILevel + ilvl
            charCount = charCount + 1
        end
        local scan = ScanWorn(charKey, charData)

        local charRow = OneWoW_GUI:CreateDataRow(scrollContent, {
            rowHeight = rowHeight,
            expandedHeight = 70,
            rowGap = rowGap,
            data = { charKey = charKey, charData = charData },
            createDetails = function(ef, d)
                local detailChar = OneWoW_AltTracker_Character_API.GetCharacterData(d.charKey)
                local eq = detailChar and detailChar.equipment
                if eq then
                    local slotOrder = {1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 4, 19}
                    local iconSize = 48
                    local iconGap = 4
                    local largeGap = 12
                    local startX = 10
                    local startY = -10

                    for i, slotID in ipairs(slotOrder) do
                        local item = eq[slotID]
                        local xPos = startX + (i - 1) * (iconSize + iconGap)

                        if i == 17 then
                            xPos = xPos + (largeGap - iconGap)
                        elseif i >= 18 then
                            xPos = xPos + (largeGap - iconGap) + (largeGap - iconGap)
                        end

                        local iconFrame = OneWoW_GUI:CreateSkinnedIcon(ef, {
                            size = iconSize,
                            preset = "clean",
                            showIlvl = true,
                            itemLink = item and item.itemLink,
                            itemID = item and item.itemID,
                            quality = item and item.quality or Enum.ItemQuality.Common,
                            itemLevel = item and item.itemLevel,
                            iconTexture = (item and item.itemLink) and C_Item.GetItemIconByID(item.itemID) or nil,
                        })
                        iconFrame:SetPoint("TOPLEFT", ef, "TOPLEFT", xPos, startY)
                    end
                end
                OneWoW_GUI:ApplyFontToFrame(ef)
            end,
        })
        charRow.charKey = charKey

        local orderedCells = {}
        for _, col in ipairs(columnsConfig) do
            local cell = CreateEquipmentCell(charRow, col, charKey, charData, scan, rowHeight, currentCharKey)
            if cell then
                tinsert(orderedCells, cell)
            end
        end
        for i = #charRow.cells, 1, -1 do
            local cell = charRow.cells[i]
            local keep = false
            for j = 1, #orderedCells do
                if orderedCells[j] == cell then
                    keep = true
                    break
                end
            end
            if not keep then
                OneWoW_GUI:RetireFrame(cell)
            end
        end
        charRow.cells = orderedCells

        tinsert(characterRows, charRow)
        if dt then dt:RegisterRow(charRow) end
    end

    OneWoW_GUI:LayoutDataRows(scrollContent, { rowHeight = rowHeight, rowGap = rowGap })

    -- First-open hint: auto-expand row 1 the first time this tab renders rows
    -- in the current session so users discover the per-character expand panel.
    -- Per-session only (flag lives on the tab frame, resets on /reload).
    if not equipmentTab._didInitialExpand and characterRows[1] then
        characterRows[1]:Expand()
        equipmentTab._didInitialExpand = true
    end

    if equipmentTab.statusText then
        equipmentTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    ns.UI.RefreshEquipmentStats(equipmentTab, allChars, charCount, totalILevel)
    OneWoW_GUI:ApplyFontToFrame(equipmentTab)
    if dt then
        dt.UpdateColumnLayout()
    end
end

function ns.UI.RefreshEquipmentStats(equipmentTab, allChars, charCount, totalILevel)
    if not equipmentTab or not equipmentTab.statBoxes then return end

    local stats = {
        attention = 0,
        characters = #allChars,
        avgIlvl = 0,
        highestIlvl = 0,
        lowestIlvl = 999,
        missingEnchants = 0,
        missingGems = 0,
        lowDurability = 0,
        tierSets = 0,
    }

    if charCount > 0 then
        stats.avgIlvl = math.floor(totalILevel / charCount)
    end

    for _, charInfo in ipairs(allChars) do
        local charData = charInfo.data
        local ilvl = charData.itemLevel or 0
        if ilvl > 0 then
            if ilvl > stats.highestIlvl then
                stats.highestIlvl = ilvl
            end
            if ilvl < stats.lowestIlvl then
                stats.lowestIlvl = ilvl
            end
        end

        local scan = ScanWorn(charInfo.key, charData)
        stats.missingEnchants = stats.missingEnchants + scan.missingEnchants
        stats.missingGems = stats.missingGems + scan.missingGems
        if scan.lowSlots >= 3 then
            stats.lowDurability = stats.lowDurability + 1
        end
        if scan.tierCount >= 2 then
            stats.tierSets = stats.tierSets + 1
        end
        if scan.lowSlots >= 3 or scan.missingEnchants >= 5 or scan.missingGems >= 5 then
            stats.attention = stats.attention + 1
        end
    end

    if stats.lowestIlvl == 999 then
        stats.lowestIlvl = 0
    end

    local statBoxes = equipmentTab.statBoxes
    if statBoxes[1] then statBoxes[1].value:SetText(tostring(stats.attention)) end
    if statBoxes[2] then statBoxes[2].value:SetText(tostring(stats.characters)) end
    if statBoxes[3] then statBoxes[3].value:SetText(tostring(stats.avgIlvl)) end
    if statBoxes[4] then statBoxes[4].value:SetText(tostring(stats.highestIlvl)) end
    if statBoxes[5] then statBoxes[5].value:SetText(tostring(stats.lowestIlvl)) end
    if statBoxes[6] then statBoxes[6].value:SetText(tostring(stats.missingEnchants)) end
    if statBoxes[7] then statBoxes[7].value:SetText(tostring(stats.missingGems)) end
    if statBoxes[8] then statBoxes[8].value:SetText(tostring(stats.lowDurability)) end
    if statBoxes[9] then statBoxes[9].value:SetText(tostring(stats.tierSets)) end
end
