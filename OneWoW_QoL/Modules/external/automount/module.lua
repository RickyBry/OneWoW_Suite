local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "automount",
    games       = { "retail", "forever" },
    title       = "AUTOMOUNT_TITLE",
    category    = "AUTOMATION",
    description = "AUTOMOUNT_DESC",
    version     = "1.1",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {
        { id = "flightEta", games = { "forever" }, label = "AUTOMOUNT_FLIGHT_ETA", description = "AUTOMOUNT_FLIGHT_ETA_DESC", default = true },
    },
    preview     = false,
    _ticker     = nil,
    _eventFrame = nil,
})
