local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "autodelete",
    games       = { "retail", "forever" },
    title       = "AUTODELETE_TITLE",
    category    = "INTERFACE",
    description = "AUTODELETE_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles = {
        { id = "skip_typing", games = { "retail", "forever" }, label = "AUTODELETE_TOGGLE_SKIP", description = "AUTODELETE_TOGGLE_SKIP_DESC", default = true },
        { id = "show_link", games = { "retail", "forever" }, label = "AUTODELETE_TOGGLE_LINK", description = "AUTODELETE_TOGGLE_LINK_DESC", default = true },
    },
    preview         = false,
    _frame          = nil,
    _linkFontString = nil,
})
