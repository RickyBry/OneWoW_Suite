local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["SPELLRANKS_TITLE"] = "Rangs de sorts",
    ["SPELLRANKS_DESC"] = "Quand vous apprenez un rang plus eleve d'un sort present sur une barre d'action, le rang inferieur est remplace apres le combat. Les macros ne sont pas modifiees.",
    ["SPELLRANKS_UPGRADE"] = "Mettre a jour les rangs",
    ["SPELLRANKS_UPGRADE_DESC"] = "Apres le combat, place le rang le plus eleve connu sur les cases qui ont encore un rang inferieur de ce sort.",
})
