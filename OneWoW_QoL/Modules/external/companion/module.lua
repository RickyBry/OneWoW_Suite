local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "companion",
    games       = { "retail", "forever" },
    title       = "COMPANION_TITLE",
    category    = "UTILITY",
    description = "COMPANION_DESC",
    version     = "1.0",
    tags        = { "pet", "favorite", "summon" },
    toggles     = {
        { id = "resummon", games = { "retail", "forever" }, label = "COMPANION_TOGGLE_RESUMMON", description = "COMPANION_TOGGLE_RESUMMON_DESC", default = true },
    },
    defaultEnabled = true,
})
