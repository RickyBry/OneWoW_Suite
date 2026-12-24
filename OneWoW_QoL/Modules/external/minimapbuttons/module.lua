local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id             = "minimapbuttons",
    games       = { "retail", "forever" },
    title          = "MMBTNS_TITLE",
    category       = "INTERFACE",
    description    = "MMBTNS_DESC",
    version        = "1.0",
    author         = "Ricky",
    contact        = "ricky@onewow.net",
    link           = "https://www.onewow.net",
    tags           = { "addons", "collector", "icon drawer", "minimap buttons", "button collector" },
    toggles        = {
        { id = "layoutFan", games = { "retail", "forever" }, label = "MMBTNS_LAYOUT_FAN", description = "MMBTNS_LAYOUT_FAN_DESC", default = false },
    },
    preview        = false,
    defaultEnabled = true,
})
