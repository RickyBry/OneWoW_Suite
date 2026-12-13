local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "wayguide",
    games       = { "forever" },
    title       = "WAYGUIDE_TITLE",
    category    = "INTERFACE",
    description = "WAYGUIDE_DESC",
    version     = "1.0",
    defaultEnabled = true,
    tags        = { "waypoint", "quest", "arrow", "distance" },
    toggles = {
        { id = "guide", games = { "forever" }, label = "WAYGUIDE_GUIDE", description = "WAYGUIDE_GUIDE_DESC", default = true },
    },
})
