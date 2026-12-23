local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["AUTOREPAIR_TITLE"] = "Reparo automático",
    ["AUTOREPAIR_DESC"] = "Repara automaticamente todo o seu equipamento quando você visita um comerciante que oferece reparos. Mostra o custo no chat.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Usar reparo do banco da guilda",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Tenta usar o banco da guilda para os custos de reparo antes de usar o seu próprio ouro.",
    ["AUTOREPAIR_TOGGLE_FALLBACK"] = "Tentar a outra bolsa",
    ["AUTOREPAIR_TOGGLE_FALLBACK_DESC"] = "Se a primeira fonte de reparo nao puder pagar, tente seu ouro ou o banco da guilda.",

    ["AUTOREPAIR_GUILD"] = "Reparo automático usando o banco da guilda por %s",
    ["AUTOREPAIR_DONE"] = "Reparo automático por %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Fundos insuficientes para o reparo automático",

})
