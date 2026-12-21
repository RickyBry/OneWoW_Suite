local _, ns = ...

-- ============================================================================
-- What's New — in-progress release highlight list
-- ============================================================================
-- Short notes per addon for the current cycle (not a full changelog mirror).
-- byAddon keys are TOC addon names. OneWoW is the core hub. An addon with
-- no entry still appears in the dialog, with its version and no notes.
-- A few notes per addon that changed is enough. Do not pad.
-- titleKey/bodyKey resolve through ns.L at show time.
-- Auto-show compares each installed addon's TOC version with the account
-- map whatsNewSeen. Any newer addon reopens the dialog on that addon.
-- Policy: OneWoW-Changelog.mdc § What's New / onewow-changelog skill.
-- ============================================================================

ns.WhatsNewData = {
    byAddon = {
        OneWoW = {
            { titleKey = "MANAGE_FEATURES_SUBTAB", bodyKey = "WHATS_NEW_H_CHARACTER_LISTS_BODY" },
            { titleKey = "ICON_DESIGNER", bodyKey = "WHATS_NEW_H_ICONDESIGN_BODY" },
            { titleKey = "WHATS_NEW_H_SEARCH_TITLE", bodyKey = "WHATS_NEW_H_SEARCH_BODY" },
            { titleKey = "WHATS_NEW_H_SEASONAL_TITLE", bodyKey = "WHATS_NEW_H_SEASONAL_BODY" },
            { titleKey = "LOOK_SECTION", bodyKey = "WHATS_NEW_H_LOOK_BODY" },
            { titleKey = "WHATS_NEW_H_QUESTDIALOG_TITLE", bodyKey = "WHATS_NEW_H_QUESTDIALOG_BODY" },
        },
        OneWoW_AltTracker = {
            { titleKey = "WHATS_NEW_H_AHPRICES_TITLE", bodyKey = "WHATS_NEW_H_AHPRICES_BODY" },
            { titleKey = "WHATS_NEW_H_ATITEMS_TITLE", bodyKey = "WHATS_NEW_H_ATITEMS_BODY" },
        },
        OneWoW_Bags = {
            { titleKey = "WHATS_NEW_H_BAGSEXPLORER_TITLE", bodyKey = "WHATS_NEW_H_BAGSEXPLORER_BODY" },
        },
        OneWoW_Notes = {
            { titleKey = "WHATS_NEW_H_MAPPINS_TITLE", bodyKey = "WHATS_NEW_H_MAPPINS_BODY" },
        },
        OneWoW_ShoppingList = {
            { titleKey = "WHATS_NEW_H_FARMING_LIST_TITLE", bodyKey = "WHATS_NEW_H_FARM_MAIL_BODY" },
        },
        OneWoW_Catalog = {
            { titleKey = "WHATS_NEW_H_QUESTSTATUS_TITLE", bodyKey = "WHATS_NEW_H_QUESTSTATUS_BODY" },
            { titleKey = "WHATS_NEW_H_QUESTS_TITLE", bodyKey = "WHATS_NEW_H_RETAILQUESTS_BODY" },
            { titleKey = "WHATS_NEW_H_CATALOG_ERA_TITLE", bodyKey = "WHATS_NEW_H_CATALOG_ERA_BODY" },
            { titleKey = "CAT_MOD_ERA_FOREVER", bodyKey = "WHATS_NEW_H_FOREVER_BODY" },
        },
    },
}
