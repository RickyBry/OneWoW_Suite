local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "questplates",
    games       = { "retail", "forever" },
    title       = "QUESTPLATES_TITLE",
    category    = "COMBAT",
    description = "QUESTPLATES_DESC",
    version     = "1.0",
    toggles = {
        {
            id          = "showProgress",
            games       = { "retail", "forever" },
            label       = "QUESTPLATES_TOGGLE_PROGRESS",
            description = "QUESTPLATES_TOGGLE_PROGRESS_DESC",
            default     = true,
        },
    },
    defaultEnabled = true,
})
