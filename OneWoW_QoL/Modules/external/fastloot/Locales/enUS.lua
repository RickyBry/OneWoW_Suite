local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["FASTLOOT_TITLE"] = "Fast Loot",
    ["FASTLOOT_DESC"] = "Automatically loots all items from a corpse or chest the moment the loot window is ready. Works alongside the game's auto-loot setting.",
    ["FASTLOOT_TOGGLE_HIDE"] = "Hide loot window",
    ["FASTLOOT_TOGGLE_HIDE_DESC"] = "Keeps the loot window hidden while items are looted automatically. If something can't be looted (full bags, a locked item, or an item that needs a roll or confirmation), the window shows right away.",
    ["FASTLOOT_TOGGLE_CONFIRM_BOP"] = "Confirm bind on pickup",
    ["FASTLOOT_TOGGLE_CONFIRM_BOP_DESC"] = "When you are not in a group, accepts loot that binds when picked up. In a group, the confirmation stays up.",
})
