local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["COMPANION_TITLE"] = "Mascotte de compagnie",
    ["COMPANION_DESC"] = "Invoque une mascotte favorite aléatoire quelques secondes après que le jeu a retiré la vôtre. La mort, les écrans de chargement, les trajets en vol et les véhicules comptent. Si vous renvoyez la mascotte vous-même, elle reste absente jusqu'à ce que vous en invoquiez une à nouveau. Ne fait rien en combat, dans les donjons, les raids, en JcJ, en camouflage ou sur une monture.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Réinvoquer une favorite",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Ramène une mascotte favorite aléatoire après que le jeu a retiré votre mascotte.",
})
