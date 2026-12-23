local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["AUTOREPAIR_TITLE"] = "Réparation auto",
    ["AUTOREPAIR_DESC"] = "Répare automatiquement tout votre équipement lorsque vous visitez un marchand qui propose des réparations. Affiche le coût dans le chat.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Utiliser la réparation par la banque de guilde",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Tente d'utiliser la banque de guilde pour les coûts de réparation avant d'utiliser votre propre or.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Essayer l'autre bourse",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "Si la premiere source de reparation ne peut pas payer, essayer votre or ou la banque de guilde.",

    ["AUTOREPAIR_GUILD"] = "Réparation auto avec la banque de guilde pour %s",
    ["AUTOREPAIR_DONE"] = "Réparation auto pour %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Fonds insuffisants pour la réparation auto",

})
