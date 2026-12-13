local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["FISHING_TITLE"] = "Fishing tools",
    ["FISHING_DESC"] = "A secure button equips a pole from your bags, applies a lure from your bags, and casts. Music, ambience, and dialog are lowered while you fish and restored when you stop. Nothing runs in combat, and stopping is left alone.",
    ["FISHING_CAST"] = "Cast fishing",
    ["FISHING_CAST_DESC"] = "Each click does the next step: equip a fishing pole from your bags, apply a lure when that option is on, then cast. One click cannot finish a lure and start fishing.",
    ["FISHING_LURE"] = "Apply lure",
    ["FISHING_LURE_DESC"] = "When the pole has no enchant, the cast button applies a fishing lure from your bags before it will cast.",
    ["FISHING_REEL"] = "Reel bobber",
    ["FISHING_REEL_DESC"] = "Addon code cannot securely click the bobber, so this does not press it for you.",
    ["FISHING_SOUNDS"] = "Duck other audio",
    ["FISHING_SOUNDS_DESC"] = "While you are fishing, lower music, ambience, and dialog, then restore them when you stop. Sound effects stay up so the bobber is still audible.",
})
