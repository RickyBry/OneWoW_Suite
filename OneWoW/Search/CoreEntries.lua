-- ============================================================================
-- Search CoreEntries
-- ============================================================================
-- Hub tabs, Settings row-2, overlay presets, and standalone windows that are
-- not produced by RegisterModule / Define. Display crumbs resolve live so a
-- language change does not freeze English paths.
-- ============================================================================

local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local reg = ns.SearchRegistry
local tinsert = tinsert

local function Label(key)
    return function()
        return ns.L[key]
    end
end

local Shared = Label

local displayNav = { module = "settings", subtab = "settings" }

local function DisplayPath(title)
    return { function() return SETTINGS end, function() return DISPLAY end, title }
end

local function ThemeLabel(key)
    if key == "random" then
        return ns.L["THEME_RANDOM"]
    end
    return ns.L["THEME_" .. string.upper(key)] or key
end

local function ThemeOptions()
    local out = { { value = "random", text = ns.L["THEME_RANDOM"] } }
    local groups = OneWoW_GUI.Constants.THEME_MENU_GROUPS
    for g = 1, #groups do
        local keys = groups[g].keys
        for i = 1, #keys do
            tinsert(out, { value = keys[i], text = ThemeLabel(keys[i]) })
        end
    end
    return out
end

local function FontOptions()
    local out = {}
    local list = OneWoW_GUI:GetFontList()
    for i = 1, #list do
        tinsert(out, { value = list[i].key, text = list[i].label })
    end
    return out
end

local function LanguageOptions()
    local out = {}
    for i = 1, #ns.Locale.SUPPORTED do
        local row = ns.Locale.SUPPORTED[i]
        tinsert(out, { value = row.code, text = row.native })
    end
    return out
end

-- ---- Home + core Settings tabs ----

reg:Register({
    id = "hub:home",
    title = Label("HOME_TAB"),
    tags = { "home", "start" },
    path = { Label("HOME_TAB") },
    nav = { module = "home" },
})

local coreTabs = {
    {
        id = "settings:settings",
        title = function() return DISPLAY end,
        tags = { "display", "settings", "theme", "language", "font", "minimap" },
        subtab = "settings",
    },
    {
        id = "settings:rolesandalts",
        title = Label("ROLES_ALTS_SUBTAB"),
        tags = { "roles", "alts", "characters" },
        subtab = "rolesandalts",
    },
    {
        id = "settings:searchshortcuts",
        title = Label("SEARCH_SHORTCUTS_SUBTAB"),
        tags = { "search shortcuts", "saved search", "aliases" },
        subtab = "searchshortcuts",
    },
    {
        id = "settings:profiles",
        title = Label("PROFILES_SUBTAB"),
        tags = { "profiles", "backup" },
        subtab = "profiles",
    },
    {
        id = "settings:managefeatures",
        title = Label("MANAGE_FEATURES_SUBTAB"),
        tags = { "manage features", "enable", "disable", "load", "opt out" },
        subtab = "managefeatures",
    },
}

for i = 1, #coreTabs do
    local t = coreTabs[i]
    reg:Register({
        id = t.id,
        title = t.title,
        tags = t.tags,
        path = { function() return SETTINGS end, t.title },
        nav = { module = "settings", subtab = t.subtab },
    })
end

-- ---- Display page rows (language / theme / font / minimap / money) ----

local displayRows = {
    {
        id = "settings:language",
        title = Shared("LANGUAGE_SELECTION"),
        description = Shared("LANGUAGE_DESC"),
        tags = { "language", "locale", "translation" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("language") or "enUS"
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("language", value)
            end,
            options = LanguageOptions,
            label = function(value)
                for i = 1, #ns.Locale.SUPPORTED do
                    if ns.Locale.SUPPORTED[i].code == value then
                        return ns.Locale.SUPPORTED[i].native
                    end
                end
                return value
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:look",
        title = Shared("LOOK_SECTION"),
        description = Shared("LOOK_DESC"),
        tags = { "look", "theme", "appearance", "night court" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetActiveLookKey() or "custom"
            end,
            set = function(value)
                if value ~= "custom" then
                    OneWoW_GUI:ApplyLook(value)
                end
            end,
            options = function()
                local out = {}
                local looks = OneWoW_GUI.Constants.LOOKS
                for i = 1, #looks do
                    tinsert(out, { value = looks[i].key, text = OneWoW_GUI:GetLookName(looks[i].key) })
                end
                return out
            end,
            label = function(value)
                if value == "custom" or not value then
                    return CUSTOM
                end
                return OneWoW_GUI:GetLookName(value)
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:theme",
        title = Shared("THEME_SECTION"),
        description = Shared("THEME_DESC"),
        tags = { "theme", "color", "appearance" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("theme")
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("theme", value)
            end,
            options = ThemeOptions,
            label = ThemeLabel,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:icon",
        title = Shared("MINIMAP_ICON_SECTION"),
        description = Shared("MINIMAP_ICON_DESC"),
        tags = { "icon", "crest", "faction", "minimap", "theme", "seasonal", "holiday" },
    },
    {
        id = "settings:seasonal-region",
        title = Shared("SEASONAL_REGION"),
        tags = { "seasonal", "holiday", "region", "us", "eu", "asia" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("minimap.seasonalRegion") or "auto"
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("minimap.seasonalRegion", value)
            end,
            options = function()
                return {
                    { value = "auto", text = ns.L["SEASONAL_REGION_AUTO"] },
                    { value = "us", text = ns.L["SEASONAL_REGION_US"] },
                    { value = "eu", text = ns.L["SEASONAL_REGION_EU"] },
                    { value = "asia", text = ns.L["SEASONAL_REGION_ASIA"] },
                }
            end,
            label = function(value)
                if value == "us" then return ns.L["SEASONAL_REGION_US"] end
                if value == "eu" then return ns.L["SEASONAL_REGION_EU"] end
                if value == "asia" then return ns.L["SEASONAL_REGION_ASIA"] end
                return ns.L["SEASONAL_REGION_AUTO"]
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:seasonal-calendar",
        title = Shared("SEASONAL_CALENDAR"),
        description = Shared("SEASONAL_CALENDAR_DESC"),
        tags = { "seasonal", "holiday", "calendar", "wow" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("minimap.seasonalCalendar") ~= false
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("minimap.seasonalCalendar", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:seasonal-backup",
        title = Shared("SEASONAL_BACKUP"),
        description = Shared("SEASONAL_BACKUP_DESC"),
        tags = { "seasonal", "holiday", "backup", "crest" },
    },
    {
        id = "settings:font",
        title = Shared("FONT_SECTION"),
        description = Shared("FONT_DESC"),
        tags = { "font", "typeface", "size" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("font") or "default"
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("font", value)
            end,
            options = FontOptions,
            label = function(value)
                local info = OneWoW_GUI:GetFontInfoByKey(value or "default")
                return info and info.label or value
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:fontsize",
        title = Shared("FONT_SIZE_SECTION"),
        description = Shared("FONT_SIZE_DESC"),
        tags = { "font size", "text size", "scale" },
        control = {
            kind = "slider",
            min = -10,
            max = 32,
            step = 1,
            get = function()
                return OneWoW_GUI:GetSetting("fontSizeOffset") or 0
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("fontSizeOffset", value)
            end,
        },
        hintKey = "SEARCH_HINT_SLIDER",
    },
    {
        id = "settings:minimap",
        title = Shared("MINIMAP_SHOW_BTN"),
        description = Shared("MINIMAP_SECTION_DESC"),
        tags = { "minimap", "minimap button", "ldb" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("minimap.hide") ~= true
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("minimap.hide", not on)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:dropshadow",
        title = Label("DROP_SHADOW"),
        tags = { "shadow", "drop shadow", "drop shadows" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("dropShadow") ~= false
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("dropShadow", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:popuptrim",
        title = Label("POPUP_TRIM"),
        tags = { "trim", "popup", "accent" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("popupTrim") ~= false
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("popupTrim", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:titlebarfill",
        title = Label("TITLE_BAR_FILL"),
        tags = { "title bar", "fill" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("titleBarFill") == true
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("titleBarFill", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:titlebarmode",
        title = Shared("TITLE_BAR_STYLE"),
        description = Shared("TITLE_BAR_STYLE_NOTICE"),
        tags = { "title bar", "thin", "normal" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("titleBarMode") or "thin"
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("titleBarMode", value)
            end,
            options = function()
                return {
                    { value = "thin", text = ns.L["TITLE_BAR_THIN"] },
                    { value = "normal", text = ns.L["TITLE_BAR_NORMAL"] },
                }
            end,
            label = function(value)
                if value == "normal" then
                    return ns.L["TITLE_BAR_NORMAL"]
                end
                return ns.L["TITLE_BAR_THIN"]
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:hubnav",
        title = Label("HUB_NAV"),
        description = Label("HUB_NAV_DESC"),
        tags = { "hub navigation", "tabs", "dropdowns" },
        control = {
            kind = "dropdown",
            get = function()
                return OneWoW_GUI:GetSetting("hubNav") or "dropdown"
            end,
            set = function(value)
                OneWoW_GUI:SetSetting("hubNav", value)
            end,
            options = function()
                return {
                    { value = "dropdown", text = ns.L["HUB_NAV_DROPDOWNS"] },
                    { value = "tabs", text = ns.L["HUB_NAV_TABS"] },
                }
            end,
            label = function(value)
                if value == "tabs" then
                    return ns.L["HUB_NAV_TABS"]
                end
                return ns.L["HUB_NAV_DROPDOWNS"]
            end,
        },
        hintKey = "SEARCH_HINT_DROPDOWN",
    },
    {
        id = "settings:money-letters",
        title = Shared("VALUE_DISPLAY_LETTERS"),
        description = Shared("VALUE_DISPLAY_DESC"),
        tags = { "gold", "money", "letters", "coins" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("moneyDisplay.useLetters") == true
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("moneyDisplay.useLetters", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:money-grouping",
        title = Shared("VALUE_DISPLAY_GROUPING"),
        tags = { "gold", "comma", "separator", "thousands" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("moneyDisplay.useGrouping") ~= false
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("moneyDisplay.useGrouping", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:money-regional",
        title = Shared("VALUE_DISPLAY_REGIONAL"),
        tags = { "gold", "regional", "locale" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") ~= false
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("moneyDisplay.useRegionalNumbers", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
    {
        id = "settings:money-white",
        title = Shared("VALUE_DISPLAY_WHITE"),
        tags = { "gold", "white", "classic" },
        control = {
            kind = "check",
            get = function()
                return OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues") == true
            end,
            set = function(on)
                OneWoW_GUI:SetSetting("moneyDisplay.useWhiteValues", on and true or false)
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    },
}

for i = 1, #displayRows do
    local row = displayRows[i]
    reg:Register({
        id = row.id,
        title = row.title,
        description = row.description,
        tags = row.tags,
        path = DisplayPath(row.title),
        nav = displayNav,
        control = row.control,
        hintKey = row.hintKey,
    })
end

reg:RegisterOverlayPresets()

-- ---- Roles & Alts character-list display ----

local rolesNav = { module = "settings", subtab = "rolesandalts" }

local charListRows = {
    { id = "settings:char-list-guild", title = "CHAR_LIST_GUILD", key = "guild", tags = { "guild", "character list" } },
    { id = "settings:char-list-color", title = "CHAR_LIST_COLOR", key = "color", tags = { "class color", "character list" } },
    { id = "settings:char-list-realm", title = "CHAR_LIST_REALM", key = "realm", tags = { "realm", "character list" } },
    { id = "settings:char-list-level", title = "CHAR_LIST_LEVEL", key = "level", tags = { "level", "character list" } },
    { id = "settings:char-list-rank", title = "CHAR_LIST_RANK", key = "rank", tags = { "guild rank", "character list" } },
}

for i = 1, #charListRows do
    local row = charListRows[i]
    local key = row.key
    reg:Register({
        id = row.id,
        title = Label(row.title),
        tags = row.tags,
        path = { function() return SETTINGS end, Label("ROLES_ALTS_SUBTAB"), Label(row.title) },
        nav = rolesNav,
        control = {
            kind = "check",
            get = function()
                return ns.db.global.characterLists[key] and true or false
            end,
            set = function(on)
                ns.db.global.characterLists[key] = on and true or false
            end,
        },
        hintKey = "SEARCH_HINT_CHECK",
    })
end

-- ---- Standalone windows (searchable even before the LoD unit loads) ----

local standalones = {
    {
        id = "standalone:bags",
        title = Label("MODULE_BAGS"),
        tags = { "bags", "inventory", "backpack" },
        addonKey = "OneWoW_Bags",
        addonName = "OneWoW_Bags",
        apiName = "OneWoW_Bags_API",
    },
    {
        id = "standalone:mail",
        title = function() return MAIL_LABEL end,
        tags = { "mail", "mailbox", "post" },
        addonKey = "OneWoW_Mail",
        addonName = "OneWoW_Mail",
        apiName = "OneWoW_Mail_API",
    },
    {
        id = "standalone:directdeposit",
        title = Label("MODULE_DIRECTDEPOSIT"),
        tags = { "direct deposit", "warband bank", "gold" },
        addonKey = "OneWoW_DirectDeposit",
        addonName = "OneWoW_DirectDeposit",
        apiName = "OneWoW_DirectDeposit_API",
    },
    {
        id = "standalone:shoppinglist",
        title = Label("MODULE_SHOPPINGLIST"),
        tags = { "shopping list", "reagents", "crafting list" },
        addonKey = "OneWoW_ShoppingList",
        addonName = "OneWoW_ShoppingList",
        apiName = "OneWoW_ShoppingList_API",
    },
}

local function MakeOpen(addonName, apiName)
    return function()
        ns:BringUp(addonName)
        _G[apiName].Show()
    end
end

for i = 1, #standalones do
    local s = standalones[i]
    reg:Register({
        id = s.id,
        title = s.title,
        tags = s.tags,
        addonKey = s.addonKey,
        path = { s.title },
        nav = { open = MakeOpen(s.addonName, s.apiName) },
    })
end
