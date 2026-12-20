local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id             = "iconbrowser",
    games          = { "retail", "forever" },
    title          = "ICONBROWSER_TITLE",
    tags           = { "icon browser", "macro", "bank", "equipment", "outfit" },
    category       = "INTERFACE",
    description    = "ICONBROWSER_DESC",
    version        = "1.0",
    author         = "OneWoW",
    contact        = "https://onewow.net/",
    link           = "https://onewow.net/",
    defaultEnabled = true,
})
