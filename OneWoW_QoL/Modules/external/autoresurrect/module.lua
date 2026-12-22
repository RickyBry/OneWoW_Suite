local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autoresurrect",
    games       = { "retail", "forever" },
    title       = "AUTORESURRECT_TITLE",
    category    = "SOCIAL",
    description = "AUTORESURRECT_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "skip_in_instance", games = { "retail", "forever" }, label = "AUTORESURRECT_TOGGLE_SKIP_INSTANCE", description = "AUTORESURRECT_TOGGLE_SKIP_INSTANCE_DESC", default = false },
    },
    preview = false,
    defaultEnabled = false,
    _frame = nil,
})
