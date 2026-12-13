local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "gemhelper",
    games       = { "retail" },
    title       = "GEMHELPER_TITLE",
    category    = "ECONOMY",
    description = "GEMHELPER_DESC",
    version     = "1.0",
    tags        = { "socket", "gems" },
    toggles     = {
        { id = "showList", games = { "retail" }, label = "GEMHELPER_TOGGLE_LIST", description = "GEMHELPER_TOGGLE_LIST_DESC", default = true },
    },
    defaultEnabled = true,
})
