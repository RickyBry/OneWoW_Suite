local _, ns = ...

-- ============================================================================
-- What's New — in-progress release highlight list
-- ============================================================================
-- Concise summary of root CHANGELOG.md for the current cycle (not a full
-- mirror). Up to 7 { titleKey, bodyKey } entries — fewer is fine; do not
-- pad. Reassess when CHANGELOG changes; edit only when the set or wording
-- should change. titleKey/bodyKey resolve through ns.L at show time.
-- Auto-show keys off OneWoW TOC ## Version vs account dismiss
-- (whatsNewDismissedVersion). Policy: OneWoW-Changelog.mdc § What's New /
-- onewow-changelog skill.
-- ============================================================================

ns.WhatsNewData = {
    highlights = {
        { titleKey = "WHATS_NEW_H_AHPRICES_TITLE", bodyKey = "WHATS_NEW_H_AHPRICES_BODY" },
        { titleKey = "WHATS_NEW_H_SEARCH_TITLE", bodyKey = "WHATS_NEW_H_SEARCH_BODY" },
        { titleKey = "WHATS_NEW_H_MAPPINS_TITLE", bodyKey = "WHATS_NEW_H_MAPPINS_BODY" },
        { titleKey = "WHATS_NEW_H_QUESTS_TITLE", bodyKey = "WHATS_NEW_H_RETAILQUESTS_BODY" },
        { titleKey = "WHATS_NEW_H_CATALOG_ERA_TITLE", bodyKey = "WHATS_NEW_H_CATALOG_ERA_BODY" },
        { titleKey = "WHATS_NEW_H_QUESTDIALOG_TITLE", bodyKey = "WHATS_NEW_H_QUESTDIALOG_BODY" },
        { titleKey = "CAT_MOD_ERA_FOREVER", bodyKey = "WHATS_NEW_H_FOREVER_BODY" },
    },
}
