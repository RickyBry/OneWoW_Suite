local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "fastloot",
    games       = { "retail", "forever" },
    title       = "FASTLOOT_TITLE",
    category    = "AUTOMATION",
    description = "FASTLOOT_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {
        { id = "hide_loot_window", games = { "retail", "forever" }, label = "FASTLOOT_TOGGLE_HIDE", description = "FASTLOOT_TOGGLE_HIDE_DESC", default = false },
        { id = "confirmBoP", games = { "retail", "forever" }, label = "FASTLOOT_TOGGLE_CONFIRM_BOP", description = "FASTLOOT_TOGGLE_CONFIRM_BOP_DESC", default = false },
    },
    preview     = false,
    _frame      = nil,
    _epoch      = 0,
})
