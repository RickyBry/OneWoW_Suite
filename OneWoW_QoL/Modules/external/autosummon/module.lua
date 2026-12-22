local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autosummon",
    games       = { "retail", "forever" },
    title       = "AUTOSUMMON_TITLE",
    category    = "SOCIAL",
    description = "AUTOSUMMON_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "skip_in_combat", games = { "retail", "forever" }, label = "AUTOSUMMON_TOGGLE_SKIP_COMBAT", description = "AUTOSUMMON_TOGGLE_SKIP_COMBAT_DESC", default = true },
    },
    preview = false,
    defaultEnabled = false,
    _frame = nil,
})
