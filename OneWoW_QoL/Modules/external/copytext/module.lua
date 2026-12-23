local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "copytext",
    games       = { "retail", "forever" },
    title       = "COPYTEXT_TITLE",
    category    = "UTILITY",
    description = "COPYTEXT_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    tags        = { "chat", "discord", "item level", "url" },
    toggles = {
        { id = "mode_tooltips", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_TOOLTIPS", description = "COPYTEXT_TOGGLE_TOOLTIPS_DESC", default = true  },
        { id = "mode_anything", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_ANYTHING", description = "COPYTEXT_TOGGLE_ANYTHING_DESC", default = false },
        { id = "fast_copy", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_FAST",     description = "COPYTEXT_TOGGLE_FAST_DESC",     default = false },
        { id = "copyChat", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_CHAT", description = "COPYTEXT_TOGGLE_CHAT_DESC", default = true },
        { id = "copyLinks", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_LINKS", description = "COPYTEXT_TOGGLE_LINKS_DESC", default = true },
        { id = "chatItemLevel", games = { "retail", "forever" }, label = "COPYTEXT_TOGGLE_ITEMLEVEL", description = "COPYTEXT_TOGGLE_ITEMLEVEL_DESC", default = true },
    },
    preview        = false,
    defaultEnabled = true,
})
