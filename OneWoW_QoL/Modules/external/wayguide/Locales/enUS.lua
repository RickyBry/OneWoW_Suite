local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["WAYGUIDE_TITLE"] = "Wayguide",
    ["WAYGUIDE_DESC"] = "Shows the distance and a click-through marker for your tracked quest or user waypoint. An arrow sits at the screen edge when that target is off screen, and the marker hides when you arrive.",
    ["WAYGUIDE_GUIDE"] = "Direction guide",
    ["WAYGUIDE_GUIDE_DESC"] = "Follow the tracked quest or user waypoint with a distance readout and a marker that does not block clicks.",
    ["WAYGUIDE_DISTANCE"] = "%d yd",
})
