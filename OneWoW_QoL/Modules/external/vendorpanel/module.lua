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
        { id = "shiftBuy", games = { "retail", "forever" }, label = "VENDORPANEL_SHIFT_BUY", description = "VENDORPANEL_SHIFT_BUY_DESC", default = true },
        { id = "refillAmmo", games = { "forever" }, label = "VENDORPANEL_REFILL_AMMO", description = "VENDORPANEL_REFILL_AMMO_DESC", default = false },
    },
    preview        = false,
    defaultEnabled = true,
})
