local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["CONSUMABLES_TITLE"] = "Consumabili di livello",
    ["CONSUMABLES_DESC"] = "Pulsanti sicuri usano il miglior cibo, bevanda, benda o oggetto di mana nelle borse per il tuo livello. Nessun tasto viene assegnato.",
    ["CONSUMABLES_FOOD"] = "Pulsante del cibo",
    ["CONSUMABLES_FOOD_DESC"] = "Usa il cibo nelle borse con il livello richiesto piu alto che puoi soddisfare.",
    ["CONSUMABLES_DRINK"] = "Pulsante della bevanda",
    ["CONSUMABLES_DRINK_DESC"] = "Usa la bevanda nelle borse con il livello richiesto piu alto che puoi soddisfare.",
    ["CONSUMABLES_BANDAGE"] = "Pulsante della benda",
    ["CONSUMABLES_BANDAGE_DESC"] = "Usa la benda nelle borse con il livello richiesto piu alto che puoi soddisfare.",
    ["CONSUMABLES_MANA"] = "Pulsante del mana",
    ["CONSUMABLES_MANA_DESC"] = "Usa la pozione di mana nelle borse con il livello richiesto piu alto che puoi soddisfare.",
})
