local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "keystone",
    games       = { "retail" },
    title       = "KEYSTONE_TITLE",
    category    = "AUTOMATION",
    description = "KEYSTONE_DESC",
    version     = "1.0",
    toggles     = {
        { id = "autoSlot", games = { "retail" }, label = "KEYSTONE_TOGGLE_AUTOSLOT", description = "KEYSTONE_TOGGLE_AUTOSLOT_DESC", default = true },
    },
    defaultEnabled = true,
})
