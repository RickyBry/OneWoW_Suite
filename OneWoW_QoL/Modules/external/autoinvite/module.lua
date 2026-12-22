local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autoinvite",
    games       = { "retail", "forever" },
    title       = "AUTOINVITE_TITLE",
    category    = "SOCIAL",
    description = "AUTOINVITE_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "from_friends", games = { "retail", "forever" }, label = "AUTOINVITE_TOGGLE_FRIENDS", description = "AUTOINVITE_TOGGLE_FRIENDS_DESC", default = true },
        { id = "from_guild", games = { "retail", "forever" }, label = "AUTOINVITE_TOGGLE_GUILD",   description = "AUTOINVITE_TOGGLE_GUILD_DESC",   default = true },
        { id = "from_all", games = { "retail", "forever" }, label = "AUTOINVITE_TOGGLE_ALL",     description = "AUTOINVITE_TOGGLE_ALL_DESC",     default = false },
    },
    preview = false,
    defaultEnabled = false,
    _frame = nil,
})
