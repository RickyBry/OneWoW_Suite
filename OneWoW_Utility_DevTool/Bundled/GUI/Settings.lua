-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- ============================================================================
-- Shared settings store
-- ============================================================================
-- Suite appearance settings (theme, language, font keys, minimap, money display)
-- live in core OneWoW_DB. This file owns the get/set/migrate/callback API on
-- OneWoW_GUI. Font application lives in GUI/Fonts.lua.
-- ============================================================================

local _, ns = ...
local OneWoW_GUI = OneWoW_GUI
local Constants = OneWoW_GUI.Constants

OneWoW_GUI._settingsDB = nil

local DEFAULT_THEME_KEY = Constants.DEFAULT_THEME_KEY

-- callbacks[event][owner] = func. Weak keys: a discarded owner frame drops out
-- without an explicit unregister. Fire order is unspecified.
local callbacks = {}

function OneWoW_GUI:RegisterSettingsCallback(event, owner, func)
    local bucket = callbacks[event]
    if not bucket then
        bucket = setmetatable({}, { __mode = "k" })
        callbacks[event] = bucket
    end
    bucket[owner] = func
end

function OneWoW_GUI:UnregisterSettingsCallback(event, owner)
    local bucket = callbacks[event]
    if bucket then
        bucket[owner] = nil
    end
end

local function FireCallbacks(event, value)
    local bucket = callbacks[event]
    if not bucket then return end
    -- Snapshot: a callback may rebuild UI that registers new owners mid-fire.
    local owners, funcs, n = {}, {}, 0
    for owner, func in pairs(bucket) do
        n = n + 1
        owners[n], funcs[n] = owner, func
    end
    for i = 1, n do
        local owner = owners[i]
        if bucket[owner] == funcs[i] then
            funcs[i](owner, value)
        end
    end
end

--- Custom header for one data-table column. Nil when the column uses its default label.
---@param tableId string
---@param key string
---@return string|nil
function OneWoW_GUI:ColumnTitle(tableId, key)
    local titles = self._settingsDB.columnTitles[tableId]
    local title = titles and titles[key]
    if type(title) == "string" and title ~= "" then
        return title
    end
end

--- Store or clear one column header. An empty title restores the default label.
---@param tableId string
---@param key string
---@param title string|nil
function OneWoW_GUI:SetColumnTitle(tableId, key, title)
    local all = self._settingsDB.columnTitles
    local titles = all[tableId]
    if not titles then
        titles = {}
        all[tableId] = titles
    end
    if type(title) ~= "string" or title == "" then
        titles[key] = nil
    else
        titles[key] = title
    end
end

--- Drop every custom header for one data table.
---@param tableId string
function OneWoW_GUI:ResetColumnTitles(tableId)
    self._settingsDB.columnTitles[tableId] = nil
end

function OneWoW_GUI:GetSetting(key)
    local db = self._settingsDB

    if key == "theme" then return db.theme
    elseif key == "popupTrim" then return db.popupTrim ~= false
    elseif key == "dropShadow" then return db.dropShadow ~= false
    elseif key == "titleBarFill" then return db.titleBarFill == true
    elseif key == "titleBarMode" then
        if db.titleBarMode == "normal" or db.titleBarMode == "none" or db.titleBarMode == "thin" then
            return db.titleBarMode
        end
        return "thin"
    elseif key == "hubNav" then
        if db.hubNav == "tabs" then return "tabs" end
        return "dropdown"
    elseif key == "language" then return db.language
    elseif key == "font" then return db.font
    elseif key == "fontSizeOffset" then return db.fontSizeOffset
    elseif key == "minimap.hide" then return db.minimap.hide
    elseif key == "minimap.theme" then return db.minimap.theme
    elseif key == "minimap.seasonalRegion" then return db.minimap.seasonalRegion
    elseif key == "minimap.seasonalCalendar" then return db.minimap.seasonalCalendar ~= false
    elseif key == "minimap.seasonalBackup" then return db.minimap.seasonalBackup
    elseif key == "moneyDisplay.useLetters" then
        return db.moneyDisplay.useLetters == true
    elseif key == "moneyDisplay.useGrouping" then
        return db.moneyDisplay.useGrouping ~= false
    elseif key == "moneyDisplay.useRegionalNumbers" then
        return db.moneyDisplay.useRegionalNumbers ~= false
    elseif key == "moneyDisplay.useWhiteValues" then
        return db.moneyDisplay.useWhiteValues == true
    end
end

function OneWoW_GUI:SetSetting(key, value)
    local db = self._settingsDB

    if key == "theme" then
        db.theme = value
        self:ApplyTheme()
        FireCallbacks("OnThemeChanged", value)
    elseif key == "popupTrim" then
        db.popupTrim = value and true or false
        FireCallbacks("OnPopupTrimChanged", db.popupTrim)
    elseif key == "dropShadow" then
        db.dropShadow = value and true or false
        self:ApplyDropShadows()
        FireCallbacks("OnDropShadowChanged", db.dropShadow)
    elseif key == "titleBarFill" then
        db.titleBarFill = value and true or false
        self:ApplyTitleBarFills()
        FireCallbacks("OnTitleBarFillChanged", db.titleBarFill)
    elseif key == "titleBarMode" then
        if value ~= "normal" and value ~= "none" then
            value = "thin"
        end
        db.titleBarMode = value
        db.titleBarModes = {}
        self:ApplyTitleBarModes()
        FireCallbacks("OnTitleBarModeChanged", value)
    elseif key == "hubNav" then
        if value ~= "tabs" then value = "dropdown" end
        if db.hubNav == value then return end
        db.hubNav = value
        FireCallbacks("OnHubNavChanged", value)
    elseif key == "language" then
        db.language = value
        FireCallbacks("OnLanguageChanged", value)
    elseif key == "font" then
        db.font = value
        FireCallbacks("OnFontChanged", value)
    elseif key == "fontSizeOffset" then
        db.fontSizeOffset = value
        -- Size reflows the open page. OnFontChanged rebuilds hub tabs.
        FireCallbacks("OnFontSizeChanged", value)
    elseif key == "minimap.hide" then
        if not db.minimap then db.minimap = {} end
        db.minimap.hide = value
        FireCallbacks("OnMinimapChanged", value)
    elseif key == "minimap.theme" then
        if not db.minimap then db.minimap = {} end
        db.minimap.theme = value
        if value == "seasonal" then
            self:InvalidateSeasonalCrest()
            C_Calendar.OpenCalendar()
        end
        FireCallbacks("OnIconThemeChanged", value)
    elseif key == "minimap.seasonalRegion" then
        if not db.minimap then db.minimap = {} end
        if value ~= "us" and value ~= "eu" and value ~= "asia" then
            value = "auto"
        end
        db.minimap.seasonalRegion = value
        self:InvalidateSeasonalCrest()
        FireCallbacks("OnIconThemeChanged", db.minimap.theme)
    elseif key == "minimap.seasonalCalendar" then
        if not db.minimap then db.minimap = {} end
        db.minimap.seasonalCalendar = value and true or false
        self:InvalidateSeasonalCrest()
        FireCallbacks("OnIconThemeChanged", db.minimap.theme)
    elseif key == "minimap.seasonalBackup" then
        if not db.minimap then db.minimap = {} end
        if value == "seasonal" or not Constants.ICON_TEXTURES[value] then
            value = Constants.DEFAULT_THEME_ICON
        end
        db.minimap.seasonalBackup = value
        self:InvalidateSeasonalCrest()
        FireCallbacks("OnIconThemeChanged", db.minimap.theme)
    elseif key == "moneyDisplay.useLetters" then
        db.moneyDisplay.useLetters = value and true or false
        FireCallbacks("OnMoneyDisplayChanged", value)
    elseif key == "moneyDisplay.useGrouping" then
        db.moneyDisplay.useGrouping = value and true or false
        FireCallbacks("OnMoneyDisplayChanged", value)
    elseif key == "moneyDisplay.useRegionalNumbers" then
        db.moneyDisplay.useRegionalNumbers = value and true or false
        FireCallbacks("OnMoneyDisplayChanged", value)
    elseif key == "moneyDisplay.useWhiteValues" then
        db.moneyDisplay.useWhiteValues = value and true or false
        FireCallbacks("OnMoneyDisplayChanged", value)
    end
end

function OneWoW_GUI:MigrateSettings(sourceGlobal)
    local db = self._settingsDB
    if not sourceGlobal then return end
    if db._migrated then return end
    db._migrated = true

    if sourceGlobal.theme and sourceGlobal.theme ~= DEFAULT_THEME_KEY then
        db.theme = sourceGlobal.theme
    end
    if sourceGlobal.language then
        db.language = sourceGlobal.language
    end
    if sourceGlobal.font then
        db.font = sourceGlobal.font
    end
    if sourceGlobal.fontSizeOffset ~= nil then
        db.fontSizeOffset = sourceGlobal.fontSizeOffset
    end
    if sourceGlobal.minimap then
        if sourceGlobal.minimap.hide ~= nil then db.minimap.hide = sourceGlobal.minimap.hide end
        if sourceGlobal.minimap.theme then db.minimap.theme = sourceGlobal.minimap.theme end
        if sourceGlobal.minimap.seasonalRegion then db.minimap.seasonalRegion = sourceGlobal.minimap.seasonalRegion end
        if sourceGlobal.minimap.seasonalCalendar ~= nil then db.minimap.seasonalCalendar = sourceGlobal.minimap.seasonalCalendar end
        if sourceGlobal.minimap.seasonalBackup then db.minimap.seasonalBackup = sourceGlobal.minimap.seasonalBackup end
    end
    if sourceGlobal.moneyDisplay then
        if sourceGlobal.moneyDisplay.useLetters ~= nil then db.moneyDisplay.useLetters = sourceGlobal.moneyDisplay.useLetters end
        if sourceGlobal.moneyDisplay.useGrouping ~= nil then db.moneyDisplay.useGrouping = sourceGlobal.moneyDisplay.useGrouping end
        if sourceGlobal.moneyDisplay.useRegionalNumbers ~= nil then db.moneyDisplay.useRegionalNumbers = sourceGlobal.moneyDisplay.useRegionalNumbers end
        if sourceGlobal.moneyDisplay.useWhiteValues ~= nil then db.moneyDisplay.useWhiteValues = sourceGlobal.moneyDisplay.useWhiteValues end
    end
end

-- Settings DB bootstrap. Called by core's OnAddonLoaded right after
-- InitializeDatabase, before any theme/font reads. Shared settings live in
-- core's OneWoW_DB, so the toolkit binds to core's db handle instead of
-- owning its own.
---@param db table the core OneWoW db handle returned by DB:Init
function OneWoW_GUI:InitializeSettings(db)
    OneWoW_GUI._settingsDBHandle = db
    OneWoW_GUI._settingsDB = db.global
    OneWoW_GUI:ApplyTheme()
    OneWoW_GUI:PrewarmFonts()
    OneWoW_GUI:StartSeasonalWatch()
end

function OneWoW_GUI:NotifyIconThemeChanged()
    local db = self._settingsDB
    FireCallbacks("OnIconThemeChanged", db.minimap.theme)
end

local function FindLook(key)
    local looks = Constants.LOOKS
    for i = 1, #looks do
        if looks[i].key == key then
            return looks[i]
        end
    end
end

local function LookMatches(look)
    local order = Constants.LOOK_SETTING_ORDER
    local settings = look.settings
    for i = 1, #order do
        local field = order[i]
        if OneWoW_GUI:GetSetting(field) ~= settings[field] then
            return false
        end
    end
    return true
end

--- Look key whose settings all match, or nil when the current mix is Custom.
---@return string|nil
function OneWoW_GUI:GetActiveLookKey()
    local looks = Constants.LOOKS
    for i = 1, #looks do
        if LookMatches(looks[i]) then
            return looks[i].key
        end
    end
end

--- Localized look name. Unknown keys return the key.
---@param key string
---@return string
function OneWoW_GUI:GetLookName(key)
    local look = FindLook(key)
    if look then
        local name = ns.Locale:GetOptional("OneWoW", look.labelKey)
        if name then return name end
    end
    return key
end

--- Closed-dropdown label: the matching look, or Custom.
---@return string
function OneWoW_GUI:GetLookDisplayName()
    local key = self:GetActiveLookKey()
    if key then
        return self:GetLookName(key)
    end
    return CUSTOM
end

--- Write one look's settings. Unchanged fields are left alone so a matching
--- title bar does not clear per-window overrides.
---@param key string
function OneWoW_GUI:ApplyLook(key)
    local look = FindLook(key)
    if not look then return end
    local order = Constants.LOOK_SETTING_ORDER
    local settings = look.settings
    for i = 1, #order do
        local field = order[i]
        local value = settings[field]
        if self:GetSetting(field) ~= value then
            self:SetSetting(field, value)
        end
    end
    FireCallbacks("OnLookChanged", key)
end
