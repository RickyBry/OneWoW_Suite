local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "fishing",
    games       = { "forever" },
    title       = "FISHING_TITLE",
    category    = "UTILITY",
    description = "FISHING_DESC",
    version     = "1.0",
    defaultEnabled = true,
    tags        = { "fishing", "lure", "bobber", "pole" },
    toggles = {
        { id = "cast", games = { "forever" }, label = "FISHING_CAST", description = "FISHING_CAST_DESC", default = false },
        { id = "lure", games = { "forever" }, label = "FISHING_LURE", description = "FISHING_LURE_DESC", default = false },
        { id = "reel", games = { "forever" }, label = "FISHING_REEL", description = "FISHING_REEL_DESC", default = false },
        { id = "sounds", games = { "forever" }, label = "FISHING_SOUNDS", description = "FISHING_SOUNDS_DESC", default = false },
    },
})
