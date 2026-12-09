local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "reputation",
    games       = { "retail", "forever" },
    title       = "REP_TITLE",
    category    = "INTERFACE",
    description = "REP_DESC",
    version     = "1.0",
    tags        = { "reputation", "faction", "renown", "paragon", "exalted" },
    toggles = {
        { id = "detailedChat", games = { "retail", "forever" }, label = "REP_TOGGLE_CHAT", description = "REP_TOGGLE_CHAT_DESC", default = true },
        { id = "skipGuildChat", games = { "retail", "forever" }, label = "REP_TOGGLE_GUILD_CHAT", description = "REP_TOGGLE_GUILD_CHAT_DESC", default = false },
        { id = "showHidden", games = { "retail", "forever" }, label = "REP_TOGGLE_HIDDEN", description = "REP_TOGGLE_HIDDEN_DESC", default = false },
        { id = "switchBar", games = { "retail", "forever" }, label = "REP_TOGGLE_SWITCH", description = "REP_TOGGLE_SWITCH_DESC", default = false },
        { id = "skipGuildSwitch", games = { "retail", "forever" }, label = "REP_TOGGLE_GUILD_SWITCH", description = "REP_TOGGLE_GUILD_SWITCH_DESC", default = true },
        { id = "silentSwitch", games = { "retail", "forever" }, label = "REP_TOGGLE_SILENT", description = "REP_TOGGLE_SILENT_DESC", default = true },
        { id = "altTooltip", games = { "retail", "forever" }, label = "REP_TOGGLE_ALTS", description = "REP_TOGGLE_ALTS_DESC", default = true },
    },
    defaultEnabled = false,
})
