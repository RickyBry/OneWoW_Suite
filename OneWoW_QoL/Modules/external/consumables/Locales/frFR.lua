local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["CONSUMABLES_TITLE"] = "Consommables de niveau",
    ["CONSUMABLES_DESC"] = "Des boutons securises utilisent la meilleure nourriture, boisson, bandage ou objet de mana de vos sacs pour votre niveau. Aucune touche n'est assignee.",
    ["CONSUMABLES_FOOD"] = "Bouton de nourriture",
    ["CONSUMABLES_FOOD_DESC"] = "Utilise la nourriture de vos sacs dont le niveau requis est le plus eleve parmi ceux que vous pouvez utiliser.",
    ["CONSUMABLES_DRINK"] = "Bouton de boisson",
    ["CONSUMABLES_DRINK_DESC"] = "Utilise la boisson de vos sacs dont le niveau requis est le plus eleve parmi ceux que vous pouvez utiliser.",
    ["CONSUMABLES_BANDAGE"] = "Bouton de bandage",
    ["CONSUMABLES_BANDAGE_DESC"] = "Utilise le bandage de vos sacs dont le niveau requis est le plus eleve parmi ceux que vous pouvez utiliser.",
    ["CONSUMABLES_MANA"] = "Bouton de mana",
    ["CONSUMABLES_MANA_DESC"] = "Utilise la potion de mana de vos sacs dont le niveau requis est le plus eleve parmi ceux que vous pouvez utiliser.",
})
