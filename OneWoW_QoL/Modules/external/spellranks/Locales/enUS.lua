local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["SPELLRANKS_TITLE"] = "Spell Ranks",
    ["SPELLRANKS_DESC"] = "When you learn a higher rank of a spell that is on an action bar, the lower rank is replaced after combat. Macros are left unchanged.",
    ["SPELLRANKS_UPGRADE"] = "Upgrade action bar ranks",
    ["SPELLRANKS_UPGRADE_DESC"] = "After combat, put the highest rank you know on action bar slots that still have a lower rank of that spell.",
})
