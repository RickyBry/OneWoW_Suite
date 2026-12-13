local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["QUESTPLATES_TITLE"] = "Quest Plates",
    ["QUESTPLATES_DESC"] = "Shows a quest icon and objective progress on the nameplate of a mob that still counts for a quest you are on.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Show progress",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Shows how far along the objective is on the nameplate.",
})
