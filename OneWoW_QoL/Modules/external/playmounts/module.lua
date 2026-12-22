local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "playmounts",
    games       = { "retail", "forever" },
    title       = "PLAYMOUNTS_TITLE",
    category    = "INTERFACE",
    description = "PLAYMOUNTS_DESC",
    version     = "1.1",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "announce_chat", games = { "retail", "forever" }, label = "PLAYMOUNTS_TOGGLE_CHAT",       description = "PLAYMOUNTS_TOGGLE_CHAT_DESC",       default = false },
        { id = "enableMatchMount", games = { "retail", "forever" }, label = "PLAYMOUNTS_TOGGLE_MATCHMOUNT", description = "PLAYMOUNTS_TOGGLE_MATCHMOUNT_DESC", default = true  },
        { id = "shiftDetails", games = { "retail", "forever" }, label = "PLAYMOUNTS_TOGGLE_SHIFTDETAILS", description = "PLAYMOUNTS_TOGGLE_SHIFTDETAILS_DESC", default = false },
    },
    preview        = false,
    defaultEnabled = true,
    _frame = nil,
})
