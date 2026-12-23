local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["AUTOREPAIR_TITLE"] = "Auto Repair",
    ["AUTOREPAIR_DESC"] = "Automatically repairs all your equipment when you visit a merchant that supports repairs. Prints the cost to chat.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Use Guild Bank Repair",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Attempt to use the guild bank for repair costs before using your own gold.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Try the other purse",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "If the first repair source cannot pay, try your gold or the guild bank.",

    ["AUTOREPAIR_GUILD"] = "Auto-repaired using guild bank for %s",
    ["AUTOREPAIR_DONE"] = "Auto-repaired for %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Insufficient funds for auto-repair",

})
