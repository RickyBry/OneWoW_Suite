local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "escpanel",
    games       = { "retail", "forever" },
    title       = "ESCPANEL_TITLE",
    category    = "INTERFACE",
    description = "ESCPANEL_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {
        { id = "esc_show_character_info", games = { "retail", "forever" }, label = "ESCPANEL_TOGGLE_SHOW_CHARACTER", description = "ESCPANEL_TOGGLE_SHOW_CHARACTER_DESC", default = true },
        { id = "esc_show_here", games = { "retail", "forever" }, label = "ESCPANEL_TOGGLE_SHOW_HERE",      description = "ESCPANEL_TOGGLE_SHOW_HERE_DESC",      default = true },
        { id = "esc_show_portals", games = { "retail", "forever" }, label = "ESCPANEL_TOGGLE_SHOW_PORTALS",   description = "ESCPANEL_TOGGLE_SHOW_PORTALS_DESC",   default = true },
    },
    tags           = { "esc", "you", "here", "character", "zone", "portals" },
    preview        = true,
    defaultEnabled = true,
})
