local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["CONSUMABLES_TITLE"] = "Consumibles de nivel",
    ["CONSUMABLES_DESC"] = "Unos botones seguros usan la mejor comida, bebida, venda u objeto de mana de tus bolsas para tu nivel. No se asigna ninguna tecla.",
    ["CONSUMABLES_FOOD"] = "Boton de comida",
    ["CONSUMABLES_FOOD_DESC"] = "Usa la comida de tus bolsas con el nivel requerido mas alto que puedes cumplir.",
    ["CONSUMABLES_DRINK"] = "Boton de bebida",
    ["CONSUMABLES_DRINK_DESC"] = "Usa la bebida de tus bolsas con el nivel requerido mas alto que puedes cumplir.",
    ["CONSUMABLES_BANDAGE"] = "Boton de venda",
    ["CONSUMABLES_BANDAGE_DESC"] = "Usa la venda de tus bolsas con el nivel requerido mas alto que puedes cumplir.",
    ["CONSUMABLES_MANA"] = "Boton de mana",
    ["CONSUMABLES_MANA_DESC"] = "Usa la pocion de mana de tus bolsas con el nivel requerido mas alto que puedes cumplir.",
})
