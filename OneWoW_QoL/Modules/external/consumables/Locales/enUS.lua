local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["CONSUMABLES_TITLE"] = "Level consumables",
    ["CONSUMABLES_DESC"] = "Secure buttons use the best food, drink, bandage, or mana item in your bags for your level. No key is bound.",
    ["CONSUMABLES_FOOD"] = "Food button",
    ["CONSUMABLES_FOOD_DESC"] = "Use the food in your bags with the highest required level you meet.",
    ["CONSUMABLES_DRINK"] = "Drink button",
    ["CONSUMABLES_DRINK_DESC"] = "Use the drink in your bags with the highest required level you meet.",
    ["CONSUMABLES_BANDAGE"] = "Bandage button",
    ["CONSUMABLES_BANDAGE_DESC"] = "Use the bandage in your bags with the highest required level you meet.",
    ["CONSUMABLES_MANA"] = "Mana button",
    ["CONSUMABLES_MANA_DESC"] = "Use the mana potion in your bags with the highest required level you meet.",
})
