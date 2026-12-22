local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "vendorpanel",
    games       = { "retail", "forever" },
    title       = "VENDORPANEL_TITLE",
    category    = "ECONOMY",
    description = "VENDORPANEL_DESC",
    version     = "1.0",
    author      = "MichinMuggin / Ricky",
    contact     = "https://onewow.net/",
    link        = "https://onewow.net/",
    toggles     = {
        { id = "show_panel", games = { "retail", "forever" }, label = "VENDORPANEL_SHOW_PANEL", description = "VENDORPANEL_SHOW_PANEL_DESC", default = true },
        { id = "show_blizz_junk", games = { "retail", "forever" }, label = "VENDORPANEL_SHOW_BLIZZ_JUNK", description = "VENDORPANEL_SHOW_BLIZZ_JUNK_DESC", default = false },
    },
    preview        = false,
    defaultEnabled = true,
})
