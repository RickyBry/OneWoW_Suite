local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["CONSUMABLES_TITLE"] = "Consumiveis de nivel",
    ["CONSUMABLES_DESC"] = "Botoes seguros usam a melhor comida, bebida, bandagem ou item de mana das bolsas para o seu nivel. Nenhuma tecla e vinculada.",
    ["CONSUMABLES_FOOD"] = "Botao de comida",
    ["CONSUMABLES_FOOD_DESC"] = "Usa a comida das bolsas com o maior nivel exigido que voce atende.",
    ["CONSUMABLES_DRINK"] = "Botao de bebida",
    ["CONSUMABLES_DRINK_DESC"] = "Usa a bebida das bolsas com o maior nivel exigido que voce atende.",
    ["CONSUMABLES_BANDAGE"] = "Botao de bandagem",
    ["CONSUMABLES_BANDAGE_DESC"] = "Usa a bandagem das bolsas com o maior nivel exigido que voce atende.",
    ["CONSUMABLES_MANA"] = "Botao de mana",
    ["CONSUMABLES_MANA_DESC"] = "Usa a pocao de mana das bolsas com o maior nivel exigido que voce atende.",
})
