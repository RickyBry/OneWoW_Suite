local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "spellranks",
    games       = { "forever" },
    title       = "SPELLRANKS_TITLE",
    category    = "AUTOMATION",
    description = "SPELLRANKS_DESC",
    version     = "1.0",
    defaultEnabled = true,
    tags        = { "rank", "action bar", "spell" },
    toggles = {
        { id = "upgrade", games = { "forever" }, label = "SPELLRANKS_UPGRADE", description = "SPELLRANKS_UPGRADE_DESC", default = true },
    },
})
