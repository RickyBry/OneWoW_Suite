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
