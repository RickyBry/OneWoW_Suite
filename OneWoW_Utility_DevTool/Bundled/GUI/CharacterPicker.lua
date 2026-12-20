-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- ============================================================================
-- Character picker
-- ============================================================================
-- Resolve optional providers on each open. Only recipient lists opt into the
-- guild roster; account edits must never target a guild-only character.
-- ============================================================================

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI

---@class OneWoWCharacterRow
---@field key string
---@field name string
---@field realm string
---@field class? string
---@field level? number
---@field rank? string
---@field source "alt"|"guild"
---@field text string

---@class OneWoWCharacterPickerOptions
---@field characters? table[]|fun(): table[]
---@field includeGuild? boolean
---@field prefixItems? fun(): table[]
---@field buildItems? fun(rows: OneWoWCharacterRow[]): table[] Merge other eligible players in the caller's preferred order.
---@field makeItem? fun(row: OneWoWCharacterRow): table|nil
---@field getActiveValue? fun(): any
---@field onSelect? fun(value: any, text: string)
---@field menuWidth? number

--- Format a character label without changing its selection key.
---@param row table
---@param forceRealm? boolean
---@return string text
function OneWoW_GUI:FormatCharacter(row, forceRealm)
    local settings = ns.db.global.characterLists
    local text = row.name
    if (forceRealm or settings.realm) and row.realm and row.realm ~= "" then
        text = text .. "-" .. row.realm
    end
    local color = settings.color and RAID_CLASS_COLORS[row.class]
    if color then
        text = "|c" .. color.colorStr .. text .. "|r"
    end
    if settings.level and row.level and row.level > 0 then
        text = "[" .. row.level .. "] " .. text
    end
    if settings.rank and row.rank and row.rank ~= "" then
        text = text .. " (" .. row.rank .. ")"
    end
    return text
end

local function AddGuildMembers(add)
    if not IsInGuild() then return end
    for i = 1, GetNumGuildMembers() do
        local fullName, rank, _, level, _, _, _, _, _, _, class = GetGuildRosterInfo(i)
        if not OneWoW.Restriction.IsSecretValue(fullName) and fullName and fullName ~= "" then
            local name, realm = strsplit("-", fullName, 2)
            add(OneWoW_GUI:GetCharacterKey(name, realm), {
                source = "guild",
                class = not OneWoW.Restriction.IsSecretValue(class) and class or nil,
                level = not OneWoW.Restriction.IsSecretValue(level) and level or nil,
                rank = not OneWoW.Restriction.IsSecretValue(rank) and rank or nil,
            })
        end
    end
end

--- Return a fresh list, current character first, then by name and realm.
--- An explicit character list is authoritative, including an empty list.
---@param opts? OneWoWCharacterPickerOptions
---@return OneWoWCharacterRow[] rows
function OneWoW_GUI:GetCharacterRows(opts)
    opts = opts or {}
    local current = self:BuildCharKey()
    local includeGuild = opts.includeGuild and ns.db.global.characterLists.guild
    local rows, byKey, names = {}, {}, {}

    local function add(key, data)
        if data.source == "guild" and not includeGuild then return end
        key = self:CanonicalizeCharacterKey(key)
        if not key then return end
        local name, realm = strsplit("-", key, 2)
        if name:find("[%s%p%d]") or realm == "" or realm:find("[|:_]") then return end

        local id = strlower(key)
        local row = byKey[id]
        if not row then
            row = { key = key, name = name, realm = realm, source = data.source or "alt" }
            byKey[id] = row
            tinsert(rows, row)
            local short = strlower(name)
            names[short] = (names[short] or 0) + 1
        elseif data.source ~= "guild" then
            row.source = "alt"
        end
        -- Keep live player data and the account identity when a guild row
        -- contributes rank or fills a missing class/level.
        for field, value in pairs(data) do
            if row[field] == nil then row[field] = value end
        end
    end

    local function addCharacters(characters)
        for _, data in ipairs(characters) do
            local key = data.key
            if not key and data.name and data.realm then
                key = self:GetCharacterKey(data.name, data.realm)
            end
            add(key, data)
        end
    end

    if opts.characters then
        local characters = opts.characters
        if type(characters) == "function" then characters = characters() end
        addCharacters(characters)
    else
        local _, class = UnitClass("player")
        add(current, { class = class, level = UnitLevel("player") })
        if OneWoW_AltTracker_API then
            addCharacters(OneWoW_AltTracker_API.CollectAllCharacters())
        end
        for key, data in pairs(ns.db.root.chars) do
            if type(data) == "table" then
                add(key, { class = data.class, level = data.level })
            end
        end
    end
    if includeGuild then AddGuildMembers(add) end

    sort(rows, function(a, b)
        if a.key == current then return b.key ~= current end
        if b.key == current then return false end
        return strlower(a.key) < strlower(b.key)
    end)
    for _, row in ipairs(rows) do
        row.text = self:FormatCharacter(row, names[strlower(row.name)] > 1)
    end
    return rows
end

--- Bind a searchable filter menu. Custom item builders may omit a row by returning nil.
---@param dropdown Button
---@param opts? OneWoWCharacterPickerOptions
function OneWoW_GUI:AttachCharacterPicker(dropdown, opts)
    opts = opts or {}
    self:AttachFilterMenu(dropdown, {
        searchable = true,
        menuWidth = opts.menuWidth,
        getActiveValue = opts.getActiveValue,
        onSelect = opts.onSelect,
        buildItems = function()
            local rows = self:GetCharacterRows(opts)
            if opts.buildItems then return opts.buildItems(rows) end
            local items = {}
            if opts.prefixItems then
                for _, item in ipairs(opts.prefixItems()) do
                    tinsert(items, item)
                end
            end
            for _, row in ipairs(rows) do
                if opts.makeItem then
                    local item = opts.makeItem(row)
                    if item then tinsert(items, item) end
                else
                    tinsert(items, { value = row.key, text = row.text, filterKey = row.key })
                end
            end
            return items
        end,
    })
end
