local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id          = "cursorenhancer",
    games       = { "retail", "forever" },
    title       = "CURSORENHANCER_TITLE",
    category    = "INTERFACE",
    description = "CURSORENHANCER_DESC",
    version     = "1.0",
    author      = "Ricky",
    contact     = "ricky@onewow.net",
    link        = "https://www.onewow.net",
    toggles     = {
        { id = "outer_ring", games = { "retail", "forever" }, label = "CURSORENHANCER_OUTER_RING",    default = true,  group = "CURSORENHANCER_MARKER_TOGGLES" },
        { id = "middle_ring", games = { "retail", "forever" }, label = "CURSORENHANCER_MIDDLE_RING",   default = false, group = "CURSORENHANCER_MARKER_TOGGLES" },
        { id = "center_marker", games = { "retail", "forever" }, label = "CURSORENHANCER_CENTER_MARKER", default = true,  group = "CURSORENHANCER_MARKER_TOGGLES" },
        { id = "mouse_trail", games = { "retail", "forever" }, label = "CURSORENHANCER_MOUSE_TRAIL",   default = false, group = "CURSORENHANCER_MARKER_TOGGLES" },
    },
    preview        = true,
    _moduleEnabled = false,
    _eventFrame    = nil,
})
