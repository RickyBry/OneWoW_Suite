local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "consumables",
    games       = { "forever" },
    title       = "CONSUMABLES_TITLE",
    category    = "UTILITY",
    description = "CONSUMABLES_DESC",
    version     = "1.0",
    defaultEnabled = true,
    tags        = { "food", "drink", "bandage", "mana", "potion" },
    toggles = {
        { id = "food", games = { "forever" }, label = "CONSUMABLES_FOOD", description = "CONSUMABLES_FOOD_DESC", default = true },
        { id = "drink", games = { "forever" }, label = "CONSUMABLES_DRINK", description = "CONSUMABLES_DRINK_DESC", default = true },
        { id = "bandage", games = { "forever" }, label = "CONSUMABLES_BANDAGE", description = "CONSUMABLES_BANDAGE_DESC", default = true },
        { id = "mana", games = { "forever" }, label = "CONSUMABLES_MANA", description = "CONSUMABLES_MANA_DESC", default = true },
    },
})
