local _, ns = ...

local Search = OneWoW.Search

local function ShowSettings()
    if not ns.Settings:IsShown() then
        ns.Settings:Toggle()
    end
end

local settingsNav = { open = ShowSettings }

local function PathFor(leaf, titleKey)
    return {
        function() return ns.L["ADDON_TITLE"] end,
        function() return SETTINGS end,
        function() return ns.L[leaf] end,
        function() return ns.L[titleKey] end,
    }
end

local function DB()
    return ns:GetDB().global
end

local function Apply(key, value)
    ns.SettingsController:Apply(key, value)
end

Search:Register({
    id = "bags:settings",
    title = function() return SETTINGS end,
    tags = { "bags settings", "options" },
    addonKey = "OneWoW_Bags",
    scope = "OneWoW_Bags",
    path = {
        function() return ns.L["ADDON_TITLE"] end,
        function() return SETTINGS end,
    },
    nav = settingsNav,
})

local checks = {
    { id = "bags:enable", title = "SETTING_ENABLE_BAGS", description = "DESC_ENABLE_BAGS", tags = { "enable bags", "replace bags" }, leaf = "TAB_GENERAL", key = "enableBagsUI", get = function() return DB().enableBagsUI end },
    { id = "bags:enable-bank", title = "SETTING_ENABLE_BANK", description = "DESC_ENABLE_BANK", tags = { "enable bank" }, leaf = "TAB_GENERAL", key = "enableBankUI", get = function() return DB().enableBankUI end },
    { id = "bags:enable-guild", title = "SETTING_ENABLE_GUILD_BANK", description = "DESC_ENABLE_GUILD_BANK", tags = { "guild bank" }, leaf = "TAB_GENERAL", key = "enableGuildBankUI", get = function() return DB().enableGuildBankUI end },
    { id = "bags:auto-open", title = "SETTING_AUTO_OPEN", description = "DESC_AUTO_OPEN", tags = { "auto open", "vendor", "merchant" }, leaf = "TAB_GENERAL", key = "autoOpen", get = function() return DB().autoOpen end },
    { id = "bags:auto-close", title = "SETTING_AUTO_CLOSE", description = "DESC_AUTO_CLOSE", tags = { "auto close" }, leaf = "TAB_GENERAL", key = "autoClose", get = function() return DB().autoClose end },
    { id = "bags:auto-open-bank", title = "SETTING_AUTO_OPEN_WITH_BANK", description = "DESC_AUTO_OPEN_WITH_BANK", tags = { "auto open bank" }, leaf = "TAB_GENERAL", key = "autoOpenWithBank", get = function() return DB().autoOpenWithBank end },
    { id = "bags:lock", title = "SETTING_LOCK", description = "DESC_LOCK", tags = { "lock bags" }, leaf = "TAB_GENERAL", key = "locked", get = function() return DB().locked end },
    { id = "bags:junk-cat", title = "SETTING_ENABLE_JUNK_CAT", description = "DESC_ENABLE_JUNK_CAT", tags = { "junk", "grey", "gray", "vendor" }, leaf = "TAB_CATEGORIES", key = "enableJunkCategory", get = function() return DB().enableJunkCategory end },
    { id = "bags:upgrade-cat", title = "SETTING_ENABLE_UPGRADE_CAT", description = "DESC_ENABLE_UPGRADE_CAT", tags = { "upgrade category" }, leaf = "TAB_CATEGORIES", key = "enableUpgradeCategory", get = function() return DB().enableUpgradeCategory end },
    { id = "bags:unusable-overlay", title = "SETTING_UNUSABLE_OVERLAY", description = "DESC_UNUSABLE_OVERLAY", tags = { "overlay", "red", "unusable" }, leaf = "TAB_BAGS", key = "showUnusableOverlay", get = function() return DB().showUnusableOverlay end },
    { id = "bags:dim-junk", title = "SETTING_DIM_JUNK", description = "DESC_DIM_JUNK", tags = { "junk", "grey", "gray", "dim" }, leaf = "TAB_BAGS", key = "dimJunkItems", get = function() return DB().dimJunkItems end },
    { id = "bags:strip-junk", title = "SETTING_STRIP_JUNK_OVERLAYS", description = "DESC_STRIP_JUNK_OVERLAYS", tags = { "junk overlay" }, leaf = "TAB_BAGS", key = "stripJunkOverlays", get = function() return DB().stripJunkOverlays end },
    { id = "bags:show-new", title = "SETTING_SHOW_NEW", description = "DESC_SHOW_NEW", tags = { "new items" }, leaf = "TAB_BAGS", key = "showNewItems", get = function() return DB().showNewItems end },
    { id = "bags:hide-blizzard-bar", title = "SETTING_HIDE_BLIZZARD_BAGS_BAR", description = "DESC_HIDE_BLIZZARD_BAGS_BAR", tags = { "blizzard bags bar" }, leaf = "TAB_BAGS", key = "hideBlizzardBagsBar", get = function() return DB().hideBlizzardBagsBar end },
    { id = "bags:stack", title = "SETTING_STACK_ITEMS", description = "DESC_STACK_ITEMS", tags = { "stack items" }, leaf = "TAB_BAGS", key = "stackItems", get = function() return DB().stackItems end },
    { id = "bags:empty-slots", title = "SETTING_SHOW_EMPTY_SLOTS", description = "DESC_SHOW_EMPTY_SLOTS", tags = { "empty slots" }, leaf = "TAB_DISPLAY", key = "showEmptySlots", get = function() return DB().showEmptySlots end },
    { id = "bags:search-bar", title = "SETTING_SHOW_SEARCH_BAR", description = "DESC_SHOW_SEARCH_BAR", tags = { "search bar" }, leaf = "TAB_CHROME", key = "showSearchBar", get = function() return DB().showSearchBar end },
    { id = "bags:header-bar", title = "SETTING_SHOW_HEADER_BAR", description = "DESC_SHOW_HEADER_BAR", tags = { "header bar" }, leaf = "TAB_CHROME", key = "showHeaderBar", get = function() return DB().showHeaderBar end },
    { id = "bags:bags-bar", title = "SETTING_SHOW_BAGS_BAR", description = "DESC_SHOW_BAGS_BAR", tags = { "bags bar" }, leaf = "TAB_CHROME", key = "showBagsBar", get = function() return DB().showBagsBar end },
    { id = "bags:money-bar", title = "SETTING_SHOW_MONEY_BAR", description = "DESC_SHOW_MONEY_BAR", tags = { "money bar", "gold" }, leaf = "TAB_CHROME", key = "showMoneyBar", get = function() return DB().showMoneyBar end },
    { id = "bags:masque", title = "SETTING_USE_MASQUE", description = "DESC_USE_MASQUE", tags = { "masque" }, leaf = "TAB_INTEGRATIONS", key = "useMasque", get = function() return DB().useMasque ~= false end },
    { id = "bags:overlays", title = "OVERLAY_SECTION", description = "DESC_OVERLAY", tags = { "overlays" }, leaf = "TAB_BAGS", key = "overlaysEnabled", get = function() return DB().enableBagsOverlays ~= false end },
}

for i = 1, #checks do
    local row = checks[i]
    Search:Register({
        id = row.id,
        title = row.title,
        description = row.description,
        scope = "OneWoW_Bags",
        tags = row.tags,
        addonKey = "OneWoW_Bags",
        path = PathFor(row.leaf, row.title),
        nav = settingsNav,
        hintKey = "SEARCH_HINT_CHECK",
        control = {
            kind = "check",
            get = function()
                return row.get() and true or false
            end,
            set = function(on)
                Apply(row.key, on and true or false)
            end,
        },
    })
end

Search:Register({
    id = "bags:scale",
    title = "SETTING_SCALE",
    description = "SETTING_SCALE",
    scope = "OneWoW_Bags",
    tags = { "bag scale", "size" },
    addonKey = "OneWoW_Bags",
    path = PathFor("TAB_DISPLAY", "SETTING_SCALE"),
    nav = settingsNav,
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
        kind = "slider",
        min = 50,
        max = 200,
        step = 5,
        fmt = "%d%%",
        get = function()
            return DB().bagScale
        end,
        set = function(value)
            Apply("bagScale", value)
            Apply("bankScale", value)
            Apply("warbandBankScale", value)
            Apply("guildBankScale", value)
        end,
    },
})

Search:Register({
    id = "bags:columns",
    title = "SETTING_BAG_COLUMNS",
    description = "SETTING_BAG_COLUMNS",
    scope = "OneWoW_Bags",
    tags = { "columns", "bag columns" },
    addonKey = "OneWoW_Bags",
    path = PathFor("TAB_DISPLAY", "SETTING_BAG_COLUMNS"),
    nav = settingsNav,
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
        kind = "slider",
        min = 10,
        max = 30,
        step = 1,
        get = function()
            return DB().bagColumns
        end,
        set = function(value)
            Apply("bagColumns", value)
            Apply("bankColumns", value)
            Apply("warbandBankColumns", value)
        end,
    },
})

local function PathForItems(titleKey)
    return {
        function() return ns.L["ADDON_TITLE"] end,
        function() return SETTINGS end,
        function() return ITEMS end,
        function() return ns.L[titleKey] end,
    }
end

Search:RegisterSettings({
    {
        id = "bags:usage-preset",
        title = "SETTING_USAGE_PRESET",
        description = "DESC_USAGE_PRESET",
        scope = "OneWoW_Bags",
        tags = { "usage", "explorer only", "full replacement" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_USAGE", "SETTING_USAGE_PRESET"),
        nav = settingsNav,
        kind = "dropdown",
        get = function()
            return DB().usagePreset
        end,
        set = function(value)
            Apply("usagePreset", value)
        end,
        options = function()
            return {
                { value = "full", text = ns.L["USAGE_FULL"] },
                { value = "explorer", text = ns.L["USAGE_EXPLORER_ONLY"] },
                { value = "custom", text = CUSTOM },
            }
        end,
        valueLabel = function(value)
            if value == "explorer" then
                return ns.L["USAGE_EXPLORER_ONLY"]
            end
            if value == "custom" then
                return CUSTOM
            end
            return ns.L["USAGE_FULL"]
        end,
    },
    {
        id = "bags:icon-size",
        title = "SETTING_ICON_SIZE",
        scope = "OneWoW_Bags",
        tags = { "icon size", "bags" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_ICON_SIZE"),
        nav = settingsNav,
        kind = "dropdown",
        get = function()
            return DB().iconSize
        end,
        set = function(value)
            Apply("iconSize", value)
        end,
        options = function()
            return {
                { value = 1, text = SMALL },
                { value = 2, text = ns.L["ICON_SIZE_M"] },
                { value = 3, text = LARGE },
                { value = 4, text = ns.L["ICON_SIZE_XL"] },
            }
        end,
        valueLabel = function(value)
            if value == 1 then
                return SMALL
            end
            if value == 2 then
                return ns.L["ICON_SIZE_M"]
            end
            if value == 4 then
                return ns.L["ICON_SIZE_XL"]
            end
            return LARGE
        end,
    },
    {
        id = "bags:item-sort",
        title = "SETTING_ITEM_SORT",
        scope = "OneWoW_Bags",
        tags = { "item sort", "bags" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_ITEM_SORT"),
        nav = settingsNav,
        kind = "dropdown",
        get = function()
            return DB().itemSort
        end,
        set = function(value)
            Apply("itemSort", value)
        end,
        options = function()
            return {
                { value = "none", text = OFF },
                { value = "default", text = ns.L["SORT_DEFAULT"] },
                { value = "name", text = NAME },
                { value = "rarity", text = RARITY },
                { value = "ilvl", text = ns.L["SORT_ITEM_LEVEL"] },
                { value = "type", text = TYPE },
            }
        end,
        valueLabel = function(value)
            if value == "default" then
                return ns.L["SORT_DEFAULT"]
            end
            if value == "name" then
                return NAME
            end
            if value == "rarity" then
                return RARITY
            end
            if value == "ilvl" then
                return ns.L["SORT_ITEM_LEVEL"]
            end
            if value == "type" then
                return TYPE
            end
            return OFF
        end,
    },
    {
        id = "bags:short-expac",
        title = "SETTING_SHORT_EXPAC_NAMES",
        description = "DESC_SHORT_EXPAC_NAMES",
        scope = "OneWoW_Bags",
        tags = { "expansion names", "short names" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_SHORT_EXPAC_NAMES"),
        nav = settingsNav,
        get = function()
            return DB().useShortExpansionNames == true
        end,
        set = function(on)
            Apply("useShortExpansionNames", on and true or false)
        end,
    },
    {
        id = "bags:show-scrollbar",
        title = "SETTING_SHOW_SCROLLBAR",
        description = "DESC_SHOW_SCROLLBAR",
        scope = "OneWoW_Bags",
        tags = { "scrollbar", "scroll bar" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_SHOW_SCROLLBAR"),
        nav = settingsNav,
        get = function()
            return not DB().hideScrollBar
        end,
        set = function(on)
            Apply("showScrollBar", on and true or false)
        end,
    },
    {
        id = "bags:compact-categories",
        title = "SETTING_COMPACT_CATEGORIES",
        description = "DESC_COMPACT_CATEGORIES",
        scope = "OneWoW_Bags",
        tags = { "compact categories" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_COMPACT_CATEGORIES"),
        nav = settingsNav,
        get = function()
            return DB().compactCategories == true
        end,
        set = function(on)
            Apply("compactCategories", on and true or false)
        end,
    },
    {
        id = "bags:show-cat-headers",
        title = "SETTING_SHOW_CAT_HEADERS",
        description = "DESC_SHOW_CAT_HEADERS",
        scope = "OneWoW_Bags",
        tags = { "category headers" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_SHOW_CAT_HEADERS"),
        nav = settingsNav,
        get = function()
            return DB().showCategoryHeaders ~= false
        end,
        set = function(on)
            Apply("showCategoryHeaders", on and true or false)
        end,
    },
    {
        id = "bags:category-spacing",
        title = "SETTING_CATEGORY_SPACING",
        description = "DESC_CATEGORY_SPACING",
        scope = "OneWoW_Bags",
        tags = { "category spacing" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_DISPLAY", "SETTING_CATEGORY_SPACING"),
        nav = settingsNav,
        kind = "slider",
        min = 0.1,
        max = 2.0,
        step = 0.1,
        fmt = "%.1f",
        get = function()
            return DB().categorySpacing
        end,
        set = function(value)
            Apply("categorySpacing", value)
            Apply("bankCategorySpacing", value)
            Apply("warbandBankCategorySpacing", value)
        end,
    },
    {
        id = "bags:keywords-tooltip",
        title = "SETTING_SHOW_KEYWORDS_TOOLTIP",
        description = "DESC_SHOW_KEYWORDS_TOOLTIP",
        scope = "OneWoW_Bags",
        tags = { "keywords", "tooltip" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_SHOW_KEYWORDS_TOOLTIP"),
        nav = settingsNav,
        get = function()
            return DB().showKeywordsInTooltips ~= false
        end,
        set = function(on)
            Apply("showKeywordsInTooltips", on and true or false)
        end,
    },
    {
        id = "bags:recent-top",
        title = "SETTING_MOVE_UPGRADES_TOP",
        description = "DESC_MOVE_UPGRADES_TOP",
        scope = "OneWoW_Bags",
        tags = { "recent items", "pin top" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_MOVE_UPGRADES_TOP"),
        nav = settingsNav,
        get = function()
            return DB().moveRecentToTop == true
        end,
        set = function(on)
            Apply("moveRecentToTop", on and true or false)
        end,
    },
    {
        id = "bags:other-bottom",
        title = "SETTING_MOVE_OTHER_BOTTOM",
        description = "DESC_MOVE_OTHER_BOTTOM",
        scope = "OneWoW_Bags",
        tags = { "other category", "bottom" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_MOVE_OTHER_BOTTOM"),
        nav = settingsNav,
        get = function()
            return DB().moveOtherToBottom == true
        end,
        set = function(on)
            Apply("moveOtherToBottom", on and true or false)
        end,
    },
    {
        id = "bags:pinned-disabled",
        title = "SETTING_PINNED_CATEGORY_SHOWS_WHEN_DISABLED",
        description = "DESC_PINNED_CATEGORY_SHOWS_WHEN_DISABLED",
        scope = "OneWoW_Bags",
        tags = { "pinned items", "disabled categories" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_PINNED_CATEGORY_SHOWS_WHEN_DISABLED"),
        nav = settingsNav,
        get = function()
            return DB().pinnedCategoryShowsWhenDisabled ~= false
        end,
        set = function(on)
            Apply("pinnedCategoryShowsWhenDisabled", on and true or false)
        end,
    },
    {
        id = "bags:recent-duration",
        title = "SETTING_RECENT_DURATION",
        description = "DESC_RECENT_DURATION",
        scope = "OneWoW_Bags",
        tags = { "recent items", "duration" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_RECENT_DURATION"),
        nav = settingsNav,
        kind = "slider",
        min = 15,
        max = 600,
        step = 15,
        get = function()
            return DB().recentItemDuration
        end,
        set = function(value)
            Apply("recentItemDuration", value)
        end,
    },
    {
        id = "bags:search-history",
        title = "SETTING_SEARCH_HISTORY_LIMIT",
        description = "DESC_SEARCH_HISTORY_LIMIT",
        scope = "OneWoW_Bags",
        tags = { "search history" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CATEGORIES", "SETTING_SEARCH_HISTORY_LIMIT"),
        nav = settingsNav,
        kind = "slider",
        min = 0,
        max = 50,
        step = 1,
        get = function()
            return DB().searchHistoryLimit
        end,
        set = function(value)
            Apply("searchHistoryLimit", value)
        end,
    },
    {
        id = "bags:expac-filter",
        title = "SETTING_ENABLE_EXPAC_FILTER",
        description = "DESC_ENABLE_EXPAC_FILTER",
        scope = "OneWoW_Bags",
        tags = { "expansion filter" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CHROME", "SETTING_ENABLE_EXPAC_FILTER"),
        nav = settingsNav,
        get = function()
            return DB().enableExpansionFilter == true
        end,
        set = function(on)
            Apply("enableExpansionFilter", on and true or false)
        end,
    },
    {
        id = "bags:explorer-sidebar",
        title = "SETTING_SHOW_EXPLORER_SIDEBAR",
        description = "DESC_SHOW_EXPLORER_SIDEBAR",
        scope = "OneWoW_Bags",
        tags = { "explorer", "sidebar" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CHROME", "SETTING_SHOW_EXPLORER_SIDEBAR"),
        nav = settingsNav,
        get = function()
            return DB().showExplorerSidebar ~= false
        end,
        set = function(on)
            Apply("showExplorerSidebar", on and true or false)
        end,
    },
    {
        id = "bags:alt-to-show",
        title = "SETTING_ALT_TO_SHOW",
        description = "DESC_ALT_TO_SHOW",
        scope = "OneWoW_Bags",
        tags = { "alt", "hidden chrome" },
        addonKey = "OneWoW_Bags",
        path = PathFor("TAB_CHROME", "SETTING_ALT_TO_SHOW"),
        nav = settingsNav,
        get = function()
            return DB().altToShow == true
        end,
        set = function(on)
            Apply("altToShow", on and true or false)
        end,
    },
    {
        id = "bags:tracker-cap",
        title = "SETTING_TRACKER_CAP_HIGHLIGHT",
        description = "DESC_TRACKER_CAP_HIGHLIGHT",
        scope = "OneWoW_Bags",
        tags = { "currency tracker", "cap highlight" },
        addonKey = "OneWoW_Bags",
        path = PathForItems("SETTING_TRACKER_CAP_HIGHLIGHT"),
        nav = settingsNav,
        get = function()
            return DB().showCurrencyTrackerCapHighlight ~= false
        end,
        set = function(on)
            Apply("showCurrencyTrackerCapHighlight", on and true or false)
        end,
    },
    {
        id = "bags:inventory-slots",
        title = "SETTING_INVENTORY_SLOTS",
        description = "DESC_INVENTORY_SLOTS",
        scope = "OneWoW_Bags",
        tags = { "equipment slot", "inventory slots" },
        addonKey = "OneWoW_Bags",
        path = PathForItems("SETTING_INVENTORY_SLOTS"),
        nav = settingsNav,
        get = function()
            return DB().enableInventorySlots == true
        end,
        set = function(on)
            Apply("enableInventorySlots", on and true or false)
        end,
    },
})
