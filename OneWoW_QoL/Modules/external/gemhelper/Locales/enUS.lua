local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["GEMHELPER_TITLE"] = "Gem Helper",
    ["GEMHELPER_DESC"] = "Lists gems in your bags that fit the open socket. Click a gem to pick it up.",
    ["GEMHELPER_TOGGLE_LIST"] = "Show gem list",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Shows matching gems beside the socketing window.",
    ["GEMHELPER_EMPTY"] = "No matching gems in your bags.",
})
