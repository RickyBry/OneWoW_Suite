local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["WAYGUIDE_TITLE"] = "Guide de route",
    ["WAYGUIDE_DESC"] = "Affiche la distance et un marqueur qui laisse passer les clics pour la quete suivie ou le point de passage personnel. Une fleche se place au bord de l'ecran quand la cible est hors ecran, et le marqueur se cache a l'arrivee.",
    ["WAYGUIDE_GUIDE"] = "Guide de direction",
    ["WAYGUIDE_GUIDE_DESC"] = "Suit la quete suivie ou le point de passage personnel avec la distance et un marqueur qui ne bloque pas les clics.",
    ["WAYGUIDE_DISTANCE"] = "%d m",
})
