local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local PE = OneWoW.PredicateEngine
local SE = OneWoW.SearchExpand
local Job = OneWoW.ChunkedJob
local Prices = OneWoW.ItemPrices
local ROW_HEIGHT = 32

ns.UI = ns.UI or {}

local itemColumnCatalog = {
    {key = "expand", label = "",                      width = 25,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_EXPAND"],          ttDesc = L["TT_COL_EXPAND_DESC"]},
    {key = "favorite", label = L["ITEMS_COL_FAVORITE"], width = 28, fixed = true, align = "center", sortable = false, ttTitle = L["TT_ITEMS_COL_FAVORITE"], ttDesc = L["TT_ITEMS_COL_FAVORITE_DESC"]},
    {key = "item",   label = L["ITEM"],     width = 150, fixed = false, align = "left",                     ttTitle = L["ITEM"],     ttDesc = L["TT_COL_ITEM_DESC"]},
    {key = "total",  label = TOTAL,    width = 45,  fixed = true,  align = "center",                   ttTitle = TOTAL,    ttDesc = L["TT_ITEMS_COL_TOTAL_DESC"]},
    {key = "vendor", label = L["ITEMS_COL_VENDOR"],   width = 80,  fixed = false, align = "right",                    ttTitle = L["TT_ITEMS_COL_VENDOR"],   ttDesc = L["TT_ITEMS_COL_VENDOR_DESC"]},
    {key = "ah",     label = L["ITEMS_COL_AH"],       width = 80,  fixed = false, align = "right",                    ttTitle = L["TT_ITEMS_COL_AH"],       ttDesc = L["TT_ITEMS_COL_AH_DESC"]},
    {key = "lastseen", label = L["COL_LAST_SEEN"], width = 85, fixed = true, align = "center",                  ttTitle = L["COL_LAST_SEEN"], ttDesc = L["TT_ITEMS_COL_LAST_SEEN_DESC"]},
}

local onHeaderCreate = function(btn, col, _)
    if col.key == "expand" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        icon:SetAtlas("Gamepad_Rev_Plus_64")
        btn.icon = icon
        if btn.text then btn.text:SetText("") end
    elseif col.key == "favorite" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        OneWoW_GUI:SetFavoriteAtlasTexture(icon)
        if btn.text then btn.text:SetText("") end
    end
end

local dupeSpec

local dupeColumnCatalog = {
    {key = "expand",    label = "",                     width = 25,  fixed = true,  align = "icon",   sortable = false, ttTitle = L["TT_COL_EXPAND"],     ttDesc = L["TT_COL_EXPAND_DESC"]},
    {key = "item",      label = L["ITEM"],              width = 140, fixed = false, align = "left",   sortable = false, ttTitle = L["ITEM"],              ttDesc = L["TT_COL_ITEM_DESC"]},
    {key = "itemid",    label = L["ITEMS_COL_ITEMID"],  width = 55,  fixed = true,  align = "center", sortable = false, ttTitle = L["ITEMS_COL_ITEMID"],  ttDesc = L["TT_ITEMS_COL_ITEMID_DESC"]},
    {key = "ilvl",      label = ITEM_LEVEL_ABBR,        width = 55,  fixed = true,  align = "center", sortable = false, ttTitle = ITEM_LEVEL_ABBR,        ttDesc = L["TT_ITEMS_COL_ILVL_DESC"]},
    {key = "copies",    label = L["ITEMS_COL_COPIES"],  width = 50,  fixed = true,  align = "center", sortable = false, ttTitle = L["ITEMS_COL_COPIES"],  ttDesc = L["TT_ITEMS_COL_COPIES_DESC"]},
    {key = "total",     label = TOTAL,                  width = 50,  fixed = true,  align = "center", sortable = false, ttTitle = TOTAL,                  ttDesc = L["TT_ITEMS_COL_TOTAL_DESC"]},
    {key = "primary",   label = PRIMARY,                width = 70,  fixed = true,  align = "center", sortable = false, ttTitle = PRIMARY,                ttDesc = L["TT_ITEMS_COL_PRIMARY_DESC"]},
    {key = "secondary", label = SECONDARY,              width = 80,  fixed = false, align = "left",   sortable = false, ttTitle = SECONDARY,              ttDesc = L["TT_ITEMS_COL_SECONDARY_DESC"]},
    {key = "socket",    label = L["DUPE_OPT_SOCKET"],   width = 50,  fixed = true,  align = "center", sortable = false, ttTitle = L["DUPE_OPT_SOCKET"],   ttDesc = L["TT_ITEMS_COL_SOCKET_DESC"]},
    {key = "track",     label = L["DUPE_OPT_TRACK"],    width = 85,  fixed = true,  align = "center", sortable = false, ttTitle = L["DUPE_OPT_TRACK"],    ttDesc = L["TT_ITEMS_COL_TRACK_DESC"]},
    {key = "lastseen",  label = L["COL_LAST_SEEN"],     width = 85,  fixed = true,  align = "center", sortable = false, ttTitle = L["COL_LAST_SEEN"],     ttDesc = L["TT_ITEMS_COL_LAST_SEEN_DESC"]},
}

local ITEM_TABLE_ID = "AltTracker.items"
local DUPE_TABLE_ID = "AltTracker.items.dupes"

local function ColumnKeys(cols)
    local keys = {}
    for i = 1, #cols do
        keys[i] = cols[i].key
    end
    return keys
end

local function ColumnsFromKeys(catalog, keys)
    local byKey = {}
    for i = 1, #catalog do
        byKey[catalog[i].key] = catalog[i]
    end
    local source = keys
    if type(source) ~= "table" or #source == 0 then
        source = ColumnKeys(catalog)
    end
    local out = {}
    local seen = {}
    for i = 1, #source do
        local key = source[i]
        local def = byKey[key]
        if def and not seen[key] then
            out[#out + 1] = def
            seen[key] = true
        end
    end
    if byKey.expand and not seen.expand then
        tinsert(out, 1, byKey.expand)
    end
    return out
end

local function SavedColumnKeys(tableId)
    local store = ns.db.global.viewColumns
    if type(store) ~= "table" then
        return nil
    end
    local keys = store[tableId]
    if type(keys) == "table" and #keys > 0 then
        return keys
    end
end

local function SaveColumnKeys(tableId, keys)
    if type(ns.db.global.viewColumns) ~= "table" then
        ns.db.global.viewColumns = {}
    end
    ns.db.global.viewColumns[tableId] = keys
end

local function OwnColumnMenu(col, menu, catalog, getKeys, setKeys)
    local fieldId = col and col.key
    if fieldId == "expand" then
        fieldId = nil
    end
    local function indexOf(ids, id)
        for i = 1, #ids do
            if ids[i] == id then
                return i
            end
        end
    end
    local function menuLabel(def)
        if def.ttTitle and def.ttTitle ~= "" then
            return def.ttTitle
        end
        if def.label and def.label ~= "" then
            return def.label
        end
        return def.key
    end
    local function listEntries(mode)
        local ids = getKeys()
        local entries = {}
        for i = 1, #catalog do
            local def = catalog[i]
            if def.key ~= "expand" then
                local id = def.key
                local entry = {
                    label = menuLabel(def),
                    action = function()
                        local current = getKeys()
                        if mode == "change" then
                            local at = indexOf(current, fieldId)
                            if not at or id == fieldId then
                                return
                            end
                            local other = indexOf(current, id)
                            if other then
                                current[at], current[other] = current[other], current[at]
                            else
                                current[at] = id
                            end
                        else
                            if indexOf(current, id) then
                                return
                            end
                            local at = fieldId and indexOf(current, fieldId) or #current
                            tinsert(current, (at or #current) + 1, id)
                        end
                        setKeys(current)
                    end,
                }
                if mode == "add" and indexOf(ids, id) then
                    entry.kind = "check"
                    entry.checked = true
                end
                entries[#entries + 1] = entry
            end
        end
        return entries
    end
    local remove
    local change
    if fieldId then
        remove = function()
            local ids = getKeys()
            local at = indexOf(ids, fieldId)
            if at then
                tremove(ids, at)
                setKeys(ids)
            end
        end
        change = {
            kind = "submenu",
            label = L["COL_MENU_CHANGE"],
            openSub = function(row)
                menu:ShowFlyout(1, row, listEntries("change"))
            end,
        }
    end
    return {
        remove = remove,
        change = change,
        add = {
            kind = "submenu",
            label = L["COL_MENU_ADD"],
            openSub = function(row)
                menu:ShowFlyout(1, row, listEntries("add"))
            end,
        },
    }
end

local DUPE_PRESETS = {
    {value = "same_item",      key = "DUPE_PRESET_SAME_ITEM",      descKey = "TT_DUPE_PRESET_SAME_ITEM_DESC"},
    {value = "same_item_ilvl", key = "DUPE_PRESET_SAME_ITEM_ILVL", descKey = "TT_DUPE_PRESET_SAME_ITEM_ILVL_DESC"},
    {value = "same_gear",      key = "DUPE_PRESET_SAME_GEAR",      descKey = "TT_DUPE_PRESET_SAME_GEAR_DESC"},
    {value = "similar_gear",   key = "DUPE_PRESET_SIMILAR_GEAR",   descKey = "TT_DUPE_PRESET_SIMILAR_GEAR_DESC"},
}

-- Attach a hover tooltip to a control without clobbering its existing OnEnter
-- (dropdowns set a border-focus handler; HookScript preserves it).
local function AttachTooltip(frame, title, desc)
    frame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        GameTooltip:SetText(title or "", tr, tg, tb)
        if desc and desc ~= "" then GameTooltip:AddLine(desc, dr, dg, db, true) end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local DUPE_ILVL_MODES = {
    {value = "off",   key = "DUPE_ILVL_OFF"},
    {value = "exact", key = "DUPE_ILVL_EXACT"},
    {value = "range", key = "DUPE_ILVL_RANGE"},
}

local function IlvlModeLabel(mode)
    for _, m in ipairs(DUPE_ILVL_MODES) do
        if m.value == mode then return L[m.key] end
    end
    return L["DUPE_ILVL_RANGE"]
end

-- The grouping-relevant fields decide whether a spec equals a named preset;
-- ilvlTolerance and minCount don't affect identity, so they're left out.
local function SpecMatchesPreset(spec, preset)
    return spec.mode == preset.mode
        and spec.ilvlMode == preset.ilvlMode
        and spec.matchPrimary == preset.matchPrimary
        and spec.matchSecondary == preset.matchSecondary
        and spec.matchSocket == preset.matchSocket
        and (spec.matchTrack and true or false) == (preset.matchTrack and true or false)
end

local function ActivePreset(spec)
    local presets = OneWoW_AltTracker_Storage_API.GetDupePresets()
    for _, def in ipairs(DUPE_PRESETS) do
        if SpecMatchesPreset(spec, presets[def.value]) then return def end
    end
end

local function PresetLabelForSpec(spec)
    local def = ActivePreset(spec)
    return def and L[def.key] or CUSTOM
end

-- Load the persisted dupe spec (account-wide), seeding from the Storage default
-- on first use and back-filling newly added fields so older saves stay valid.
-- dupeSpec aliases the SavedVariables table, so toggle changes persist directly.
local function EnsureDupeSpec()
    local defaults = OneWoW_AltTracker_Storage_API.GetDefaultDupeSpec()
    local stored = ns.db.global.dupeSpec
    for k, v in pairs(defaults) do
        if stored[k] == nil then stored[k] = v end
    end
    dupeSpec = stored
end

-- Build the dupe controls row (preset + iLvl mode dropdowns, stat/socket/similar
-- toggles). Lives below the filter bar and is shown only in dupe mode. onChanged
-- is called after any control change so the caller re-renders the dupe view.
local function BuildDupeControls(parent, anchorBar, onChanged)
    local api = OneWoW_AltTracker_Storage_API
    EnsureDupeSpec()

    local bar = OneWoW_GUI:CreateFilterBar(parent, { height = 32, anchorBelow = anchorBar, offset = -5 })

    local presetDropdown, presetText
    local ilvlDropdown, ilvlText
    local cbPrimary, cbSecondary, cbSocket, cbSimilar, cbTrack

    local function SyncControls()
        cbPrimary:SetChecked(dupeSpec.matchPrimary)
        cbSecondary:SetChecked(dupeSpec.matchSecondary)
        cbSocket:SetChecked(dupeSpec.matchSocket)
        cbSimilar:SetChecked(dupeSpec.mode == "similar")
        cbTrack:SetChecked(dupeSpec.matchTrack)
        ilvlText:SetText(IlvlModeLabel(dupeSpec.ilvlMode))
        ilvlDropdown._activeValue = dupeSpec.ilvlMode
        presetText:SetText(PresetLabelForSpec(dupeSpec))
    end

    -- A manual toggle change may no longer match any preset -> relabel to Custom.
    local function OnToggleChanged()
        presetText:SetText(PresetLabelForSpec(dupeSpec))
        onChanged()
    end

    presetDropdown, presetText = OneWoW_GUI:CreateDropdown(bar, { width = 130, height = 22, text = PresetLabelForSpec(dupeSpec) })
    presetDropdown:SetPoint("LEFT", bar, "LEFT", 8, 0)
    OneWoW_GUI:AttachFilterMenu(presetDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, def in ipairs(DUPE_PRESETS) do
                items[#items + 1] = {
                    text = L[def.key], value = def.value,
                    onEnter = function(b)
                        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
                        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                        local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                        GameTooltip:SetText(L[def.key], tr, tg, tb)
                        GameTooltip:AddLine(L[def.descKey], dr, dg, db, true)
                        GameTooltip:Show()
                    end,
                    onLeave = function() GameTooltip:Hide() end,
                }
            end
            return items
        end,
        onSelect = function(value)
            local preset = api.GetDupePresets()[value]
            for k, v in pairs(preset) do dupeSpec[k] = v end
            SyncControls()
            onChanged()
        end,
    })
    -- Closed-control tooltip: explain the currently active preset (or the feature
    -- when the spec is Custom).
    presetDropdown:HookScript("OnEnter", function(self)
        local preset = ActivePreset(dupeSpec)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local dr, dg, db = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        GameTooltip:SetText(L["DUPE_TOGGLE"], tr, tg, tb)
        GameTooltip:AddLine(preset and L[preset.descKey] or L["TT_DUPE_TOGGLE_DESC"], dr, dg, db, true)
        GameTooltip:Show()
    end)
    presetDropdown:HookScript("OnLeave", function() GameTooltip:Hide() end)

    ilvlDropdown, ilvlText = OneWoW_GUI:CreateDropdown(bar, { width = 95, height = 22, text = IlvlModeLabel(dupeSpec.ilvlMode) })
    ilvlDropdown:SetPoint("LEFT", presetDropdown, "RIGHT", 6, 0)
    ilvlDropdown._activeValue = dupeSpec.ilvlMode
    OneWoW_GUI:AttachFilterMenu(ilvlDropdown, {
        searchable = false,
        getActiveValue = function() return ilvlDropdown._activeValue end,
        buildItems = function()
            local items = {}
            for _, m in ipairs(DUPE_ILVL_MODES) do
                items[#items + 1] = { text = L[m.key], value = m.value }
            end
            return items
        end,
        onSelect = function(value, text)
            dupeSpec.ilvlMode = value
            ilvlDropdown._activeValue = value
            ilvlText:SetText(text)
            OnToggleChanged()
        end,
    })
    AttachTooltip(ilvlDropdown, ITEM_LEVEL_ABBR, L["TT_DUPE_ILVL_DESC"])

    cbPrimary = OneWoW_GUI:CreateCheckbox(bar, {
        label = PRIMARY,
        checked = dupeSpec.matchPrimary,
        onClick = function(myself)
            dupeSpec.matchPrimary = myself:GetChecked() and true or false
            OnToggleChanged()
        end,
    })
    cbPrimary:SetPoint("LEFT", ilvlDropdown, "RIGHT", 10, 0)
    AttachTooltip(cbPrimary, PRIMARY, L["TT_ITEMS_COL_PRIMARY_DESC"])

    cbSecondary = OneWoW_GUI:CreateCheckbox(bar, {
        label = SECONDARY,
        checked = dupeSpec.matchSecondary,
        onClick = function(myself)
            dupeSpec.matchSecondary = myself:GetChecked() and true or false
            OnToggleChanged()
        end,
    })
    cbSecondary:SetPoint("LEFT", cbPrimary.label, "RIGHT", 10, 0)
    AttachTooltip(cbSecondary, SECONDARY, L["TT_ITEMS_COL_SECONDARY_DESC"])

    cbSocket = OneWoW_GUI:CreateCheckbox(bar, {
        label = L["DUPE_OPT_SOCKET"],
        checked = dupeSpec.matchSocket,
        onClick = function(myself)
            dupeSpec.matchSocket = myself:GetChecked() and true or false
            OnToggleChanged()
        end,
    })
    cbSocket:SetPoint("LEFT", cbSecondary.label, "RIGHT", 10, 0)
    AttachTooltip(cbSocket, L["DUPE_OPT_SOCKET"], L["TT_ITEMS_COL_SOCKET_DESC"])

    cbTrack = OneWoW_GUI:CreateCheckbox(bar, {
        label = L["DUPE_OPT_TRACK"],
        checked = dupeSpec.matchTrack,
        onClick = function(myself)
            dupeSpec.matchTrack = myself:GetChecked() and true or false
            OnToggleChanged()
        end,
    })
    cbTrack:SetPoint("LEFT", cbSocket.label, "RIGHT", 10, 0)
    AttachTooltip(cbTrack, L["DUPE_OPT_TRACK"], L["TT_ITEMS_COL_TRACK_DESC"])

    cbSimilar = OneWoW_GUI:CreateCheckbox(bar, {
        label = L["DUPE_OPT_SIMILAR"],
        checked = dupeSpec.mode == "similar",
        onClick = function(myself)
            dupeSpec.mode = myself:GetChecked() and "similar" or "item"
            OnToggleChanged()
        end,
    })
    cbSimilar:SetPoint("LEFT", cbTrack.label, "RIGHT", 10, 0)
    AttachTooltip(cbSimilar, L["DUPE_OPT_SIMILAR"], L["TT_DUPE_OPT_SIMILAR_DESC"])

    return bar
end

local function FormatLastSeen(timestamp)
    if not timestamp or timestamp == 0 then return NEVER end
    local hours = (time() - timestamp) / 3600
    if hours < 24 then
        return math.max(1, math.floor(hours)) .. L["FMT_HOUR_SHORT"]
    else
        local days = math.floor(hours / 24)
        if days <= 365 then
            return days .. L["FMT_DAY_SHORT"]
        else
            return L["ITEMS_OVER_ONE_YEAR"]
        end
    end
end

local function ResolveItem(inst)
    local name, texture, quality, link = inst.name, inst.texture, inst.quality, inst.itemLink
    -- A link carries variant-specific sell prices that an item ID alone loses.
    local n, l, q, _, _, _, _, _, _, tex, sell = C_Item.GetItemInfo(link or inst.itemID)
    return {
        itemID = inst.itemID, itemLink = link or l, itemName = name or n or L["Unknown"],
        texture = texture or tex, quality = quality or q,
        vendorPrice = sell and sell > 0 and sell or inst.vendorPrice or 0,
    }
end

-- Primary stat (the single highest of Int/Str/Agi) as a localized short name.
-- Stamina is a fallback only -- it's on nearly all gear and would otherwise win on
-- raw magnitude, so it shows only when the item has no Int/Str/Agi.
local DUPE_PRIMARY = {
    {field = "statIntellect", short = ITEM_MOD_INTELLECT_SHORT},
    {field = "statStrength",  short = ITEM_MOD_STRENGTH_SHORT},
    {field = "statAgility",   short = ITEM_MOD_AGILITY_SHORT},
}
local function PrimaryDisplay(p)
    local best, bestVal
    for _, s in ipairs(DUPE_PRIMARY) do
        local v = p[s.field] or 0
        if v > 0 and (not bestVal or v > bestVal) then best, bestVal = s.short, v end
    end
    if best then return best end
    if (p.statStamina or 0) > 0 then return ITEM_MOD_STAMINA_SHORT end
    return "-"
end

local DUPE_SECONDARY = {
    {field = "statCrit",        short = ITEM_MOD_CRIT_RATING_SHORT},
    {field = "statHaste",       short = ITEM_MOD_HASTE_RATING_SHORT},
    {field = "statMastery",     short = ITEM_MOD_MASTERY_RATING_SHORT},
    {field = "statVersatility", short = ITEM_MOD_VERSATILITY},
}
local function SecondaryDisplay(p)
    local parts = {}
    for _, s in ipairs(DUPE_SECONDARY) do
        if (p[s.field] or 0) > 0 then parts[#parts + 1] = s.short end
    end
    if #parts == 0 then return "-" end
    return table.concat(parts, "/")
end

-- Location-type -> display label, shared by the default and dupe views (the
-- default view's gather adds the "auction" source the dupe view never groups on).
local LOC_LABEL = {
    bags    = L["BANK_BAGS"],
    bank    = L["BANK_PERSONAL"],
    warband = L["BANK_WARBAND"],
    guild   = GUILD,
    mail    = L["MAIL"],
    auction = L["ITEMS_LOCATION_AH"],
}

-- "Hero 2/6" style track label from PE upgrade props, "-" when the item has no
-- upgrade track. upgradeTrackString is localized by the game.
local function TrackDisplay(p)
    local track = p.upgradeTrackString
    if track and track ~= "" then
        local mx = p.upgradeMax or 0
        if mx > 0 then
            return track .. " " .. (p.upgradeLevel or 0) .. "/" .. mx
        end
        return track
    end
    return "-"
end

-- Expanded copies roll up per location ("location totals"): every copy held in
-- one place becomes a single line with the summed quantity, regardless of
-- ilvl/track differences. Character bags/bank/mail bucket per character; the
-- Warband bank is one shared account-wide bucket (no character name); guild banks
-- bucket per guild (shared across that guild's members, not per alt).
local function LocationSignature(m)
    local w = m.where or {}
    if w.type == "warband" then return "warband" end
    if w.type == "guild" then return "guild|" .. (w.guildName or "?") end
    return (w.charName or w.guildName or "account") .. "|" .. (w.type or "")
end

-- Display label for a rolled-up location line, matching how the place is owned:
-- Warband is account-wide (no name), guild banks show the guild name (what
-- matters when alts span several guilds), everything else is "Character - Place".
local function LocationLabel(m)
    local w = m.where or {}
    local loc = LOC_LABEL[w.type] or (w.type or "")
    if w.type == "warband" then
        return loc
    elseif w.type == "guild" then
        return (w.guildName or "?") .. " - " .. loc
    end
    return (w.charName or L["ITEMS_ACCOUNT"]) .. " - " .. loc
end

-- Order rolled-up location lines: character-owned places first (grouped by
-- character), then the shared Warband bank, then guild banks.
local LOC_OWNER_RANK = { warband = 2, guild = 3 }

-- Distinct rolled-up locations in a group == the number of lines the expanded
-- section shows (one per LocationSignature bucket). Drives the "Locs" column so
-- the count always matches what the user sees when they expand the row.
local function CountLocations(group)
    local seen, n = {}, 0
    for _, m in ipairs(group.members) do
        local sig = LocationSignature(m)
        if not seen[sig] then
            seen[sig] = true
            n = n + 1
        end
    end
    return n
end

-- One expand line per rolled-up location: label + summed qty, then the
-- representative copy's detail (ilvl -> fully-upgraded ceiling, track, primary,
-- secondary, socket) so it's clear what the best copy there looks like.
local function ComposeCopyLine(m, qty)
    local storageAPI = OneWoW_AltTracker_Storage_API
    local p = PE:BuildProps(m.itemID, nil, nil, m.itemLink)

    local ilvl = storageAPI.GetEffectiveILvl(m)
    local ceiling = p.maxLevel or ilvl
    local ilvlStr = tostring(ilvl)
    if ceiling > ilvl then ilvlStr = ilvl .. " >> " .. ceiling end

    -- Name leads the detail: in Similar mode a group spans different items that
    -- only share a slot, so the row title isn't the copy's actual item.
    local nm = m.name or C_Item.GetItemInfo(m.itemLink or m.itemID)
    local detail = {}
    if nm then detail[#detail + 1] = nm end
    detail[#detail + 1] = "#" .. m.itemID
    detail[#detail + 1] = ilvlStr
    local track = TrackDisplay(p)
    if track ~= "-" then detail[#detail + 1] = track end
    local prim = PrimaryDisplay(p)
    if prim ~= "-" then detail[#detail + 1] = prim end
    local sec = SecondaryDisplay(p)
    if sec ~= "-" then detail[#detail + 1] = sec end
    if p.hasSocket then detail[#detail + 1] = L["DUPE_OPT_SOCKET"] end

    return LocationLabel(m) .. "  x" .. qty .. "   " .. table.concat(detail, ", ")
end

-- Collapse a group's members into one line per character + location, with the
-- quantity summed across every copy there. The representative copy (highest
-- effective ilvl at that location) supplies the differentiating detail, so a
-- location holding mixed-ilvl copies still surfaces the best one. The anchor item
-- (the one the group is titled by) sorts first, then by name -> itemID -> highest
-- ilvl, so related locations sit together -- useful in Similar mode where a group
-- mixes different items sharing a slot.
local function BuildCopyLines(group, anchorName)
    local api = OneWoW_AltTracker_Storage_API
    local order, bySig = {}, {}
    for _, m in ipairs(group.members) do
        local sig = LocationSignature(m)
        local agg = bySig[sig]
        if not agg then
            agg = { m = m, qty = 0, name = m.name or C_Item.GetItemInfo(m.itemLink or m.itemID) or "" }
            bySig[sig] = agg
            order[#order + 1] = agg
        end
        agg.qty = agg.qty + (m.count or 1)
        -- Keep the highest-ilvl copy at this location as the line's representative.
        if api.GetEffectiveILvl(m) > api.GetEffectiveILvl(agg.m) then
            agg.m = m
            agg.name = m.name or agg.name
        end
    end
    sort(order, function(a, b)
        local aAnchor = anchorName ~= nil and a.name == anchorName
        local bAnchor = anchorName ~= nil and b.name == anchorName
        if aAnchor ~= bAnchor then return aAnchor end
        local aw, bw = a.m.where or {}, b.m.where or {}
        local ar = LOC_OWNER_RANK[aw.type] or 1
        local br = LOC_OWNER_RANK[bw.type] or 1
        if ar ~= br then return ar < br end
        local an = aw.charName or aw.guildName or ""
        local bn = bw.charName or bw.guildName or ""
        if an ~= bn then return an < bn end
        if (aw.type or "") ~= (bw.type or "") then return (aw.type or "") < (bw.type or "") end
        if a.name ~= b.name then return a.name < b.name end
        return a.m.itemID < b.m.itemID
    end)
    local lines = {}
    for _, agg in ipairs(order) do
        lines[#lines + 1] = { text = ComposeCopyLine(agg.m, agg.qty), link = agg.m.itemLink, where = agg.m.where, itemID = agg.m.itemID }
    end
    return lines
end

-- Storage snapshots and view projections have separate lifetimes. A search or
-- sort can replace the projection while the initial inventory is still loading.
local containers = { "bags", "personal", "warband", "guild", "mail", "auction" }

---@param snapshot table
---@param inst table
local function AddInstance(snapshot, inst)
    local item = snapshot.byID[inst.itemID]
    if not item then
        item = ResolveItem(inst)
        item.totalQty, item.lastSeen = 0, 0
        item.locations, item.byLocation = {}, {}
        snapshot.byID[inst.itemID] = item
        tinsert(snapshot.items, item)
    end
    local qty = inst.count
    item.totalQty = item.totalQty + qty
    item.lastSeen = math.max(item.lastSeen, inst.lastSeen)
    if not item.bound and (inst.isBound or inst.isWarbound) then
        item.bound = true
        snapshot.bound = snapshot.bound + 1
    end
    snapshot.quantity = snapshot.quantity + qty
    snapshot.vendor = snapshot.vendor + item.vendorPrice * qty

    local key = LocationSignature(inst)
    local loc = item.byLocation[key]
    if not loc then
        loc = { label = LocationLabel(inst), qty = 0, where = inst.where, itemID = inst.itemID }
        item.byLocation[key] = loc
        tinsert(item.locations, loc)
    end
    loc.qty = loc.qty + qty
end

---@param shouldYield fun(): boolean
---@return table
local function GatherItems(shouldYield)
    local snapshot = { byID = {}, items = {}, quantity = 0, vendor = 0, bound = 0 }
    -- Gather is synchronous. Limit each call to one source and release its
    -- normalized slots before starting the next one.
    for _, source in ipairs(containers) do
        Job.YieldIfNeeded(shouldYield)
        local slots = OneWoW_AltTracker_Storage_API.Gather({
            chars = "all", containers = { [source] = true },
        })
        for _, inst in ipairs(slots) do
            AddInstance(snapshot, inst)
            Job.YieldIfNeeded(shouldYield)
        end
    end
    snapshot.byID = nil
    for _, item in ipairs(snapshot.items) do
        item.byLocation = nil
    end
    return snapshot
end

-- Filtering can only shrink a duplicate group. Keep Storage's identity rules
-- and recompute the visible count, level range and representative from matches.
---@param group table
---@param predicate function|nil
---@param shouldYield fun(): boolean
---@return table|nil
local function FilterGroup(group, predicate, shouldYield)
    if not predicate then return group end
    local members, total = {}, 0
    for _, inst in ipairs(group.members) do
        if PE:SafeEvaluate(predicate, PE:BuildProps(inst.itemID, nil, nil, inst.itemLink)) then
            tinsert(members, inst)
            total = total + inst.count
        end
        Job.YieldIfNeeded(shouldYield)
    end
    if #members < (dupeSpec.minCount or 2) then return nil end
    return { key = group.key, members = members, totalCount = total, slotCount = #members }
end

-- Resolve the expensive display fields only for groups that reach the viewport.
---@param group table
---@return table
local function DupeItem(group)
    if group.display then return group.display end
    local api = OneWoW_AltTracker_Storage_API
    local best, low, high, lastSeen = nil, math.huge, -1, 0
    for _, inst in ipairs(group.members) do
        local level = api.GetEffectiveILvl(inst)
        if level > high then best, high = inst, level end
        low = math.min(low, level)
        lastSeen = math.max(lastSeen, inst.lastSeen)
    end
    local item = ResolveItem(best)
    local props = PE:BuildProps(best.itemID, nil, nil, best.itemLink)
    item.ilvl = high > 0 and tostring(high) or "-"
    if dupeSpec.ilvlMode == "range" and low < high then
        item.ilvl = low .. "-" .. high
    end
    item.copies, item.totalQty = CountLocations(group), group.totalCount
    item.primary, item.secondary = PrimaryDisplay(props), SecondaryDisplay(props)
    item.socket, item.track = props.hasSocket and YES or NO, TrackDisplay(props)
    item.lastSeen = lastSeen
    group.display = item
    return item
end

local function DetailLines(entry)
    if entry.members then return BuildCopyLines(entry, DupeItem(entry).itemName) end
    local lines = {}
    for _, loc in ipairs(entry.locations) do
        tinsert(lines, { text = loc.label .. " x" .. loc.qty, where = loc.where, itemID = loc.itemID })
    end
    return lines
end

local function ShowRows(tab)
    local view = tab.itemsView
    view.rows = view.results
    if next(view.expanded) then
        local rows = {}
        for _, entry in ipairs(view.results) do
            tinsert(rows, entry)
            if view.expanded[entry] then
                for _, line in ipairs(view.expanded[entry]) do
                    tinsert(rows, line)
                end
            end
        end
        view.rows = rows
    end
    tab.listAPI.Refresh()
    tab.dataTable.UpdateColumnLayout()
end

local function PaintName(row)
    local color = row.item and ITEM_QUALITY_COLORS[row.item.quality]
    if color then
        OneWoW_GUI:UnbindThemeSubtree(row.nameText)
        row.nameText:SetTextColor(color.r, color.g, color.b)
    else
        OneWoW_GUI:BindThemeColor(row.nameText, "text", "TEXT_PRIMARY")
    end
end

local function LinkEnter(button)
    if not button.link then return end
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(button.link)
    GameTooltip:Show()
end

local function LinkLeave(button)
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
end

local function LinkClick(button)
    if button.link and IsModifiedClick("CHATLINK") then
        ChatEdit_InsertLink(button.link)
    end
end

-- Register each pool slot once. The data table owns column geometry and
-- reorders the tagged cells; detail lines occupy the full width instead.
local function SetRowColumns(row, columns)
    for _, cell in pairs(row.fields) do cell:Hide() end
    wipe(row.cells)
    for i, col in ipairs(columns) do
        local cell = row.fields[col.key]
        if not cell then
            cell = OneWoW_GUI:CreateFS(row.main, 12)
            cell:SetWordWrap(false)
            cell:SetJustifyH(string.upper(col.align))
            OneWoW_GUI:BindThemeColor(cell, "text", "TEXT_PRIMARY")
            row.fields[col.key] = cell
        end
        cell.columnKey = col.key
        row.cells[i] = cell
    end
end

local function CreateItemRow(tab, content)
    local row = OneWoW_GUI:CreateDataRow(content, { expandable = false })
    local main = OneWoW_GUI:CreateLayoutFrame(row)
    main:SetAllPoints()
    row.main = main
    local view = tab.itemsView
    local function Toggle()
        local entry = row.entry
        if not entry or entry.text then return end
        if view.expanded[entry] then
            view.expanded[entry] = nil
        else
            view.expanded[entry] = DetailLines(entry)
        end
        ShowRows(tab)
    end
    row:HookScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        local entry = row.entry
        if entry and entry.text and entry.where then
            local w = entry.where
            if w.type == "mail" or w.type == "auction" then
                return
            end
            OneWoW:EnsureLoaded("OneWoW_Bags")
            if not OneWoW_Bags_API then
                print(L["ITEMS_EXPLORER_REQUIRED"])
                return
            end
            local container = w.type
            if container == "bank" then
                container = "personal"
            end
            OneWoW_Bags_API.OpenInventory({
                charKey = w.charKey,
                container = container,
                guildName = w.guildName,
                tab = w.tabIndex or w.bagID,
                highlightItemID = entry.itemID,
            })
            return
        end
        Toggle()
    end)
    local expand = OneWoW_GUI:CreateChromeButton(main, { chrome = false, onClick = Toggle })
    expand.icon = expand:CreateTexture(nil, "ARTWORK")
    expand.icon:SetSize(14, 14)
    expand.icon:SetPoint("CENTER")
    local favorite = OneWoW_GUI:CreateFavoriteToggleButton(main, {
        size = 18, tooltipTitle = L["TT_ITEMS_COL_FAVORITE"], tooltipText = L["TT_ITEMS_COL_FAVORITE_DESC"],
        onClick = function(_, on)
            ns.SetFavoriteItem(row.item.itemID, on)
            ns.UI.RefreshItemsTab(tab)
        end,
    })
    local button = OneWoW_GUI:CreateChromeButton(main, {
        chrome = false,
        onEnter = function(myself)
            OneWoW_GUI:BindThemeColor(row.nameText, "text", "ACCENT_PRIMARY")
            LinkEnter(myself)
        end,
        onLeave = function(myself)
            LinkLeave(myself)
            PaintName(row)
        end,
        onClick = LinkClick,
    })
    row.icon = OneWoW_GUI:CreateSkinnedIcon(button, { size = ROW_HEIGHT - 6, preset = "clean" })
    row.icon:SetPoint("LEFT", 2, 0)
    row.nameText = OneWoW_GUI:CreateFS(button, 12)
    row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
    row.nameText:SetPoint("RIGHT", -4, 0)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)
    row.fields = { expand = expand, favorite = favorite, item = button }
    row.detail = OneWoW_GUI:CreateChromeButton(row, {
        chrome = false, onEnter = LinkEnter, onLeave = LinkLeave, onClick = LinkClick,
    })
    row.detail:SetPoint("TOPLEFT", 32, 0)
    row.detail:SetPoint("BOTTOMRIGHT", -6, 0)
    row.line = OneWoW_GUI:CreateFS(row.detail, 12)
    row.line:SetAllPoints()
    row.line:SetJustifyH("LEFT")
    row.line:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(row.line, "text", "TEXT_SECONDARY")
    SetRowColumns(row, tab.columnsConfig)
    tab.dataTable:RegisterRow(row)
    return row
end

local dupeFields = { "ilvl", "copies", "primary", "secondary", "socket", "track" }

local function PaintMoney(cell, value)
    if not cell then return end
    local priced = value and value > 0
    if priced then
        cell:SetText(OneWoW.Format.FormatGold(value))
    elseif value then
        cell:SetText(L["ITEMS_NO_VALUE"])
    else
        cell:SetText("...")
    end
    OneWoW_GUI:BindThemeColor(cell, "text", priced and "TEXT_PRIMARY" or "TEXT_SECONDARY")
end

---@param row table
---@param entry table
---@param expanded boolean
local function BindItemRow(row, entry, expanded)
    local fields = row.fields
    if row.entry ~= entry then
        LinkLeave(fields.item)
        LinkLeave(row.detail)
    end
    row.entry = entry
    row.main:SetShown(not entry.text)
    row.detail:SetShown(entry.text ~= nil)
    if entry.text then
        row.line:SetText(entry.text)
        row.detail.link = entry.link
        return
    end
    local item = entry.members and DupeItem(entry) or entry
    row.item = item
    fields.item:SetHeight(row:GetHeight())
    local iconSize = math.min(ROW_HEIGHT - 6, row:GetHeight() - 2)
    row.icon:SetSize(iconSize, iconSize)
    fields.expand.icon:SetAtlas(expanded and "Gamepad_Rev_Minus_64" or "Gamepad_Rev_Plus_64")
    fields.item.link = item.itemLink
    row.nameText:SetText(item.itemName)
    PaintName(row)
    OneWoW_GUI:UpdateIconTexture(row.icon, item.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
    OneWoW_GUI:UpdateIconQuality(row.icon, item.quality)
    if fields.total then fields.total:SetText(tostring(item.totalQty)) end
    if fields.lastseen then fields.lastseen:SetText(FormatLastSeen(item.lastSeen)) end
    if entry.members then
        if fields.itemid then fields.itemid:SetText(tostring(item.itemID)) end
        for _, key in ipairs(dupeFields) do
            if fields[key] then fields[key]:SetText(tostring(item[key])) end
        end
    else
        fields.favorite:SetFavorite(item.favorite)
        PaintMoney(fields.vendor, item.vendorPrice)
        PaintMoney(fields.ah, item.ahPrice)
    end
end

local sortFields = { item = "itemName", total = "totalQty", vendor = "vendorPrice", ah = "ahPrice", lastseen = "lastSeen" }

local function CompareItems(view)
    local field, ascending = sortFields[view.sortKey], view.ascending
    return function(a, b)
        if a.favorite ~= b.favorite then return a.favorite end
        if a[field] == b[field] then return a.itemID < b.itemID end
        if ascending then return a[field] < b[field] end
        return a[field] > b[field]
    end
end

local function CompareGroups(a, b)
    if a.slotCount ~= b.slotCount then return a.slotCount > b.slotCount end
    return a.key < b.key
end

---@param item table
---@param predicate function
---@return boolean
local function MatchesSearch(item, predicate)
    local info = {
        hyperlink = item.itemLink, count = item.totalQty, quality = item.quality,
        vendorprice = item.vendorPrice > 0 and item.vendorPrice or nil,
    }
    local props = PE:BuildProps(item.itemID, nil, nil, info)
    return PE:SafeEvaluate(predicate, props) == true
end

local function ShowResults(tab, results, value)
    local view = tab.itemsView
    view.results = results
    if view.dupes then
        tab.statusText:SetText(#results > 0 and string.format(L["DUPE_STATUS"], #results) or L["DUPE_NONE"])
    else
        local snapshot = view.snapshot
        local boxes = tab.statBoxes
        boxes[1].value:SetText(tostring(#snapshot.items))
        boxes[2].value:SetText(tostring(snapshot.quantity))
        boxes[3].value:SetText(OneWoW.Format.FormatGold(snapshot.vendor, nil, 10))
        boxes[4].value:SetText(value and OneWoW.Format.FormatGold(value, nil, 10) or "...")
        boxes[5].value:SetText(tostring(snapshot.bound))
        local status = L["ITEMS_NO_ITEMS"]
        if #results == #snapshot.items and #results > 0 then
            status = string.format(L["ITEMS_STATUS"], #results)
        elseif #results > 0 then
            status = string.format(L["D_OF_D_ITEMS"], #results, #snapshot.items)
        end
        local hidden = {}
        if view.hideBound then tinsert(hidden, L["ITEMS_FILTER_BOUND"]) end
        if view.hideNoVendor then tinsert(hidden, L["ITEMS_FILTER_NO_VENDOR"]) end
        if #hidden > 0 then status = status .. " (" .. table.concat(hidden, " | ") .. ")" end
        if view.search ~= "" then status = status .. " - " .. L["SEARCH_ITEMS"] .. ": " .. view.search end
        tab.statusText:SetText(status)
    end
    ShowRows(tab)
end

---@param results table[]
---@param shouldYield fun(): boolean
---@return number
local function PriceItems(results, shouldYield)
    local value = 0
    for _, item in ipairs(results) do
        if item.ahPrice == nil then
            item.ahPrice = Prices:GetUnitAHPrice(item.itemID, item.itemLink) or 0
        end
        value = value + item.ahPrice * item.totalQty
        Job.YieldIfNeeded(shouldYield)
    end
    return value
end

local function CancelWork(view)
    view.loading = false
    if view.job then
        view.job:Cancel()
        view.job = nil
    end
end

local itemsTabRef
local storageReady, watching = false, false

-- Active auctions are supplied by the Auctions store, not the storage bus.
-- Track its per-character update stamps without retaining any slot arrays.
local function AuctionsChanged(view)
    local api = OneWoW_AltTracker_Auctions_API
    if not api then return false end
    local previous = view.auctions
    local stamps, count, changed = {}, 0, false
    for key, data in pairs(api.GetCharacters()) do
        local stamp = data.lastAuctionUpdate or 0
        stamps[key] = stamp
        count = count + 1
        if previous and previous[key] ~= stamp then changed = true end
    end
    changed = changed or (previous and view.auctionCount ~= count)
    view.auctions, view.auctionCount = stamps, count
    return changed
end

--- Refresh the active projection without rescanning unchanged storage.
---@param tab table
function ns.UI.RefreshItemsTab(tab)
    local view = tab.itemsView
    if tab ~= itemsTabRef or not storageReady or not tab:IsVisible() then return end
    if view.loading and view.job and view.job:IsActive() then return end
    CancelWork(view)
    local results = {}
    local presented = false
    local function Progress()
        if not presented then
            tab.statusText:SetText(string.format(L["AUCTIONS_STATUS_LOADING"], #results))
        end
    end
    Progress()
    view.job = Job.Start({
        budgetMs = 4,
        run = function(shouldYield)
            view.loading = true
            if view.dupes then
                if not view.groups then
                    view.groups = OneWoW_AltTracker_Storage_API.FindDuplicates({
                        chars = "all", dupe = dupeSpec,
                        containers = { bags = true, personal = true, warband = true, guild = true, mail = true },
                    })
                end
            elseif not view.snapshot then
                view.snapshot = GatherItems(shouldYield)
            end
            view.loading = false
            local search = view.search
            local predicate = SE:Compile(search)
            local value = 0
            if search == "" or predicate then
                if view.dupes then
                    for _, group in ipairs(view.groups) do
                        local filtered = FilterGroup(group, predicate, shouldYield)
                        if filtered then tinsert(results, filtered) end
                        Job.YieldIfNeeded(shouldYield)
                    end
                else
                    for _, item in ipairs(view.snapshot.items) do
                        if view.resetPrices then item.ahPrice = nil end
                        if not (view.hideBound and item.bound)
                            and not (view.hideNoVendor and item.vendorPrice <= 0)
                            and (not predicate or MatchesSearch(item, predicate)) then
                            item.favorite = ns.IsFavoriteItem(item.itemID)
                            tinsert(results, item)
                            if value and item.ahPrice then
                                value = value + item.ahPrice * item.totalQty
                            else
                                value = nil
                            end
                        end
                        Job.YieldIfNeeded(shouldYield)
                    end
                    view.resetPrices = false
                end
            end
            -- Only AH sort needs all prices before the first paint.
            if not value and view.sortKey == "ah" then
                value = PriceItems(results, shouldYield)
            end
            Job.Sort(results, view.dupes and CompareGroups or CompareItems(view), shouldYield)
            ShowResults(tab, results, value)
            presented = true
            if not value then
                value = PriceItems(results, shouldYield)
                tab.listAPI.Refresh()
                tab.dataTable.UpdateColumnLayout()
                tab.statBoxes[4].value:SetText(OneWoW.Format.FormatGold(value, nil, 10))
            end
        end,
        onProgress = Progress,
        onComplete = function() view.job = nil end,
    })
end

local function StorageChanged()
    local tab = itemsTabRef
    local view = tab.itemsView
    view.dirty = true
    if view.pending or not tab:IsVisible() then return end
    view.pending = true
    C_Timer.After(0.3, function()
        view.pending = false
        if tab == itemsTabRef and view.dirty and tab:IsVisible() then
            tab:RefreshInventory()
        end
    end)
end

--- Roster tab: overview host, filter bar, notice, table, status.
--- The host gets an explicit height so the bars and roster can pin to a
--- finished rectangle on first open. CreateDataTable owns the table wait.
---@param parent Frame
function ns.UI.CreateItemsTab(parent)
    local view = {
        search = "", sortKey = "item", ascending = true, dupes = false, rows = {}, results = {}, expanded = {},
    }
    parent.itemsView = view

    local SetDupeMode
    local function FilterChanged()
        wipe(view.expanded)
        parent.dataTable.scrollFrame:SetVerticalScroll(0)
        ns.UI.RefreshItemsTab(parent)
    end

    local topHost = OneWoW_GUI:CreateLayoutFrame(parent)
    topHost:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    topHost:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)

    local overview = OneWoW_GUI:CreateOverviewPanel(topHost, {
        height = 70,
        columns = 5,
        stats = {
            {label = L["ITEMS_STAT_UNIQUE"],       value = "0", ttTitle = L["ITEMS_STAT_UNIQUE"],       ttDesc = L["TT_ITEMS_STAT_UNIQUE_DESC"]},
            {label = L["ITEMS_STAT_TOTAL_QTY"],    value = "0", ttTitle = L["TT_ITEMS_STAT_TOTAL_QTY"],    ttDesc = L["TT_ITEMS_STAT_TOTAL_QTY_DESC"]},
            {label = L["ITEMS_STAT_VENDOR_VALUE"],  value = "0", ttTitle = L["TT_ITEMS_STAT_VENDOR_VALUE"], ttDesc = L["TT_ITEMS_STAT_VENDOR_VALUE_DESC"]},
            {label = L["ITEMS_STAT_AH_VALUE"],     value = "0", ttTitle = L["ITEMS_STAT_AH_VALUE"],     ttDesc = L["TT_ITEMS_STAT_AH_VALUE_DESC"]},
            {label = L["ITEMS_STAT_BOUND"],        value = "0", ttTitle = L["ITEMS_STAT_BOUND"],        ttDesc = L["TT_ITEMS_STAT_BOUND_DESC"]},
        },
    })

    local function SyncOverviewHost()
        local h = overview.panel:GetHeight()
        if h > 10 then
            topHost:SetHeight(h)
        end
    end
    overview.panel._syncHost = SyncOverviewHost
    SyncOverviewHost()

    local filterBar = OneWoW_GUI:CreateFilterBar(parent, { height = 32, anchorBelow = topHost, offset = -8 })

    local searchBox = OneWoW_GUI:CreateEditBox(filterBar, {
        height = 20,
        placeholderText = L["SEARCH_ITEMS"],
        onTextChanged = function(text)
            view.searchRequest = (view.searchRequest or 0) + 1
            local request = view.searchRequest
            C_Timer.After(0.15, function()
                if request ~= view.searchRequest or parent ~= itemsTabRef or text == view.search then return end
                view.search = text
                FilterChanged()
            end)
        end,
    })
    OneWoW_GUI:AttachSearchTooltip(searchBox)
    local searchHelpBtn = OneWoW_GUI:CreateKeywordHelpButton(filterBar, { editBox = searchBox, size = 20 })

    local filterCluster = OneWoW_GUI:CreateLayoutFrame(filterBar)
    filterCluster:SetPoint("TOPRIGHT", filterBar, "TOPRIGHT", -8, -6)
    filterCluster:SetPoint("BOTTOMRIGHT", filterBar, "BOTTOMRIGHT", -8, 6)

    local checkBound = OneWoW_GUI:CreateCheckbox(filterCluster, {
        label = L["ITEMS_FILTER_BOUND"],
        onClick = function(myself)
            view.hideBound = myself:GetChecked()
            FilterChanged()
        end,
    })
    checkBound:SetPoint("LEFT", filterCluster, "LEFT", 0, 0)

    local checkVendor = OneWoW_GUI:CreateCheckbox(filterCluster, {
        label = L["ITEMS_FILTER_NO_VENDOR"],
        onClick = function(myself)
            view.hideNoVendor = myself:GetChecked()
            FilterChanged()
        end,
    })
    checkVendor:SetPoint("LEFT", checkBound.label, "RIGHT", 15, 0)

    local checkDupes = OneWoW_GUI:CreateCheckbox(filterCluster, {
        label = L["DUPE_TOGGLE"],
        onClick = function(myself)
            SetDupeMode(myself:GetChecked() and true or false)
        end,
    })
    checkDupes:SetPoint("LEFT", checkVendor.label, "RIGHT", 15, 0)
    AttachTooltip(checkDupes, L["TT_DUPE_TOGGLE"], L["TT_DUPE_TOGGLE_DESC"])
    parent.checkDupes = checkDupes

    local function SizeFilterCluster()
        filterCluster:SetWidth(checkBound:GetMeasuredWidth() + 15 + checkVendor:GetMeasuredWidth() + 15 + checkDupes:GetMeasuredWidth())
    end
    SizeFilterCluster()

    searchBox:SetPoint("TOPLEFT", filterBar, "TOPLEFT", 8, -6)
    searchBox:SetPoint("BOTTOMLEFT", filterBar, "BOTTOMLEFT", 8, 6)
    searchHelpBtn:SetPoint("RIGHT", filterCluster, "LEFT", -8, 0)
    searchBox:SetPoint("RIGHT", searchHelpBtn, "LEFT", -4, 0)

    local noticeBar = OneWoW_GUI:CreateFilterBar(parent, { height = 28, anchorBelow = filterBar, offset = -5 })
    parent.noticeBar = noticeBar

    local noticeText = OneWoW_GUI:CreateFS(noticeBar, 12)
    noticeText:SetPoint("LEFT", noticeBar, "LEFT", 12, 0)
    noticeText:SetPoint("RIGHT", noticeBar, "RIGHT", -12, 0)
    noticeText:SetJustifyH("LEFT")
    noticeText:SetWordWrap(true)
    noticeText:SetText(L["ITEMS_NOTICE"])
    OneWoW_GUI:BindThemeColor(noticeText, "text", "TEXT_WARNING")
    parent.noticeText = noticeText

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, noticeBar)

    local function AnchorRoster(anchor)
        rosterPanel:ClearAllPoints()
        rosterPanel:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8)
        rosterPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 30)
    end

    local function ColumnSet()
        if view.dupes then return dupeColumnCatalog, DUPE_TABLE_ID end
        return itemColumnCatalog, ITEM_TABLE_ID
    end
    local function GetKeys()
        return ColumnKeys(parent.columnsConfig)
    end
    local function ApplyColumns(keys)
        local catalog = ColumnSet()
        parent.columnsConfig = ColumnsFromKeys(catalog, keys)
        for _, row in ipairs(parent.dataTable.state.rows) do
            SetRowColumns(row, parent.columnsConfig)
        end
        parent.dataTable:SetColumns(parent.columnsConfig)
        parent.listAPI.Refresh()
        parent.dataTable.UpdateColumnLayout()
    end
    local function SaveColumns(keys)
        local _, id = ColumnSet()
        SaveColumnKeys(id, keys)
        ApplyColumns(keys)
    end

    parent.columnsConfig = ColumnsFromKeys(itemColumnCatalog, SavedColumnKeys(ITEM_TABLE_ID))
    local dt = OneWoW_GUI:CreateDataTable(rosterPanel, {
        columns = parent.columnsConfig,
        headerHeight = 26,
        tableId = ITEM_TABLE_ID,
        tabName = ITEMS,
        reorderColumns = true,
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onHeaderCreate = onHeaderCreate,
        onColumnsReordered = function(cols)
            local _, id = ColumnSet()
            SaveColumnKeys(id, ColumnKeys(cols))
        end,
        buildColumnMenu = function(col, menu)
            return OwnColumnMenu(col, menu, ColumnSet(), GetKeys, SaveColumns)
        end,
        onResetColumns = function() SaveColumns(nil) end,
        onReady = function()
            parent:RefreshInventory()
        end,
        onSort = function(key, ascending)
            view.sortKey, view.ascending = key, ascending
            FilterChanged()
        end,
    })

    local status = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = "",
    })

    parent.overviewPanel = overview.panel
    parent.statBoxes = overview.statBoxes
    parent.topHost = topHost
    parent.filterBar = filterBar
    parent.searchBox = searchBox
    parent.checkBound = checkBound
    parent.checkVendor = checkVendor
    parent.rosterPanel = rosterPanel
    parent.dataTable = dt
    parent.headerRow = dt.headerRow
    parent.scrollFrame = dt.scrollFrame
    parent.scrollContent = dt.scrollContent
    parent.statusBar = status.bar
    parent.statusText = status.text

    parent.listAPI = OneWoW_GUI:CreateVirtualizer(rosterPanel, {
        name = "AltTrackerItemsList",
        scrollFrame = dt.scrollFrame,
        content = dt.scrollContent,
        rowHeight = ROW_HEIGHT,
        minRowHeight = ROW_HEIGHT,
        rowInset = 0,
        numVisibleRows = 16,
        selectOnClick = false,
        getCount = function() return #view.rows end,
        getEntry = function(i) return view.rows[i] end,
        createRow = function(content) return CreateItemRow(parent, content) end,
        bindRow = function(row, _, entry)
            BindItemRow(row, entry, view.expanded[entry] ~= nil)
        end,
    })
    local origUpdateColumnLayout = dt.UpdateColumnLayout
    dt.UpdateColumnLayout = function(...)
        origUpdateColumnLayout(...)
        parent.listAPI.Refresh()
    end

    SetDupeMode = function(on)
        if on == view.dupes or not storageReady then return end
        CancelWork(view)
        view.dupes = on
        wipe(view.expanded)
        wipe(view.results)
        ShowRows(parent)
        if on and not parent.dupeControls then
            parent.dupeControls = BuildDupeControls(parent, filterBar, function()
                view.groups = nil
                FilterChanged()
            end)
        end
        noticeBar:SetShown(not on)
        if parent.dupeControls then
            parent.dupeControls:SetShown(on)
        end
        AnchorRoster(on and parent.dupeControls or noticeBar)
        local _, id = ColumnSet()
        ApplyColumns(SavedColumnKeys(id))
        dt:SetSortState(on and "" or view.sortKey, view.ascending)
        FilterChanged()
        if parent.LayoutItemsChrome then
            parent.LayoutItemsChrome()
        end
    end

    function parent:RefreshInventory()
        if self ~= itemsTabRef or not storageReady or not self:IsVisible() then return end
        if AuctionsChanged(view) then view.dirty = true end
        if view.dirty then
            CancelWork(view)
            view.snapshot, view.groups, view.dirty = nil, nil, false
            wipe(view.expanded)
        end
        local notice = "ITEMS_NOTICE"
        if Prices:IsAuctionatorAHSourceActive() then
            notice = "ITEMS_NOTICE_AUCTIONATOR"
        elseif Prices:IsTSMAHSourceActive() then
            notice = "ITEMS_NOTICE_TSM"
        end
        noticeText:SetText(L[notice])
        ns.UI.RefreshItemsTab(self)
    end

    if itemsTabRef then
        local old = itemsTabRef.itemsView
        CancelWork(old)
        old.snapshot, old.groups = nil, nil
        wipe(old.expanded)
        wipe(old.results)
        wipe(old.rows)
    end
    itemsTabRef = parent
    ns.UI.RegisterRosterTabFrame("items", parent)
    checkDupes:SetEnabled(storageReady)
    OneWoW_GUI:ApplyFontToFrame(parent)
    SizeFilterCluster()

    local layingChrome = false
    local function PinBelow(frame, anchor, offset)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, offset)
        frame:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, offset)
    end
    function parent.LayoutItemsChrome()
        if layingChrome then
            return
        end
        layingChrome = true
        SyncOverviewHost()
        SizeFilterCluster()
        filterCluster:ClearAllPoints()
        filterCluster:SetPoint("TOPRIGHT", filterBar, "TOPRIGHT", -8, -6)
        filterCluster:SetPoint("BOTTOMRIGHT", filterBar, "BOTTOMRIGHT", -8, 6)
        searchHelpBtn:ClearAllPoints()
        searchHelpBtn:SetPoint("RIGHT", filterCluster, "LEFT", -8, 0)
        searchBox:ClearAllPoints()
        searchBox:SetPoint("TOPLEFT", filterBar, "TOPLEFT", 8, -6)
        searchBox:SetPoint("BOTTOMLEFT", filterBar, "BOTTOMLEFT", 8, 6)
        searchBox:SetPoint("RIGHT", searchHelpBtn, "LEFT", -4, 0)
        PinBelow(filterBar, topHost, -8)
        local below = noticeBar
        if view.dupes and parent.dupeControls then
            PinBelow(parent.dupeControls, filterBar, -5)
            below = parent.dupeControls
        else
            PinBelow(noticeBar, filterBar, -5)
        end
        AnchorRoster(below)
        if parent.dataTable then
            parent.dataTable.UpdateColumnLayout()
        end
        layingChrome = false
    end

    filterBar:HookScript("OnSizeChanged", function()
        parent.LayoutItemsChrome()
    end)
    topHost:HookScript("OnSizeChanged", function()
        parent.LayoutItemsChrome()
    end)

    parent.Activate = function()
        parent.LayoutItemsChrome()
        parent:RefreshInventory()
    end
    parent:HookScript("OnHide", function()
        CancelWork(view)
        view.resetPrices = true
    end)
    parent:HookScript("OnShow", function()
        parent.LayoutItemsChrome()
        parent:RefreshInventory()
    end)

    if not watching then
        watching = true
        OneWoW.SettingsFeatureRegistry:RegisterListener("AltTracker.Items", function(section, feature, key)
            if section ~= "tooltips" or (feature and feature ~= "value") then return end
            if not key or key == "ahPriceSource" or key == "tsmPriceString" or key == "showAHValue" then
                itemsTabRef.itemsView.resetPrices = true
                itemsTabRef:RefreshInventory()
            end
        end)
        OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Auctions", function()
            if itemsTabRef.itemsView.snapshot or itemsTabRef.itemsView.loading then StorageChanged() end
        end)
        OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Storage", function()
            if storageReady then return end
            storageReady = true
            OneWoW_AltTracker_Storage_API.RegisterStorageChanged(StorageChanged)
            itemsTabRef.checkDupes:SetEnabled(true)
            itemsTabRef:RefreshInventory()
        end)
    end

    parent.LayoutItemsChrome()
end
