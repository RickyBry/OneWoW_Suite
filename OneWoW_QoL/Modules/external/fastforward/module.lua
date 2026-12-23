local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "fastforward",
    games       = { "retail", "forever" },
    title       = "FASTFORWARD_TITLE",
    category    = "AUTOMATION",
    description = "FASTFORWARD_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "skip_movies", games = { "retail", "forever" }, label = "FASTFORWARD_TOGGLE_MOVIES",           description = "FASTFORWARD_TOGGLE_MOVIES_DESC",           default = true  },
        { id = "skip_cinematics", games = { "retail", "forever" }, label = "FASTFORWARD_TOGGLE_CINEMATICS",       description = "FASTFORWARD_TOGGLE_CINEMATICS_DESC",       default = true  },
        { id = "instance_only", games = { "retail", "forever" }, label = "FASTFORWARD_TOGGLE_INSTANCE",         description = "FASTFORWARD_TOGGLE_INSTANCE_DESC",         default = false },
        { id = "respect_uncancellable", games = { "retail", "forever" }, label = "FASTFORWARD_TOGGLE_UNCANCELLABLE",    description = "FASTFORWARD_TOGGLE_UNCANCELLABLE_DESC",    default = false },
        { id = "hideTalkingHead", games = { "retail" }, label = "FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD", description = "FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD_DESC", default = false },
        { id = "muteTalkingHead", games = { "retail" }, label = "FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD", description = "FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD_DESC", default = false },
    },
    preview = false,
    _frame = nil,
})
