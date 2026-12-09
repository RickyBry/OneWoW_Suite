local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id             = "inspectmog",
    games       = { "retail", "forever" },
    title          = "INSPECTMOG_TITLE",
    category       = "INTERFACE",
    description    = "INSPECTMOG_DESC",
    version        = "1.1",
    author         = "OneWoW",
    contact        = "https://onewow.net/",
    link           = "https://onewow.net/",
    toggles        = {
        { id = "route_to_collectibles", games = { "retail", "forever" }, label = "INSPECTMOG_ROUTE_COLLECTIBLES", default = false },
    },
    preview        = true,
    defaultEnabled = false,
})
