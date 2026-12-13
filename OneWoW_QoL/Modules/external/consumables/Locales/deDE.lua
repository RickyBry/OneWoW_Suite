local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["CONSUMABLES_TITLE"] = "Stufen-Verbrauchsgut",
    ["CONSUMABLES_DESC"] = "Sichere Schaltflaechen benutzen das beste Essen, Getraenk, den besten Verband oder den besten Manatrank in deinen Taschen fuer deine Stufe. Es wird keine Taste belegt.",
    ["CONSUMABLES_FOOD"] = "Essen-Schaltflaeche",
    ["CONSUMABLES_FOOD_DESC"] = "Benutzt das Essen in deinen Taschen mit der hoechsten erforderlichen Stufe, die du erfuellst.",
    ["CONSUMABLES_DRINK"] = "Getraenk-Schaltflaeche",
    ["CONSUMABLES_DRINK_DESC"] = "Benutzt das Getraenk in deinen Taschen mit der hoechsten erforderlichen Stufe, die du erfuellst.",
    ["CONSUMABLES_BANDAGE"] = "Verband-Schaltflaeche",
    ["CONSUMABLES_BANDAGE_DESC"] = "Benutzt den Verband in deinen Taschen mit der hoechsten erforderlichen Stufe, die du erfuellst.",
    ["CONSUMABLES_MANA"] = "Mana-Schaltflaeche",
    ["CONSUMABLES_MANA_DESC"] = "Benutzt den Manatrank in deinen Taschen mit der hoechsten erforderlichen Stufe, die du erfuellst.",
})
