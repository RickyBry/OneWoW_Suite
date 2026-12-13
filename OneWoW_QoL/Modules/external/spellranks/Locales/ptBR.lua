local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["SPELLRANKS_TITLE"] = "Graus de feitico",
    ["SPELLRANKS_DESC"] = "Quando voce aprende um grau mais alto de um feitico que esta numa barra de acoes, o grau menor e trocado depois do combate. Macros nao sao alteradas.",
    ["SPELLRANKS_UPGRADE"] = "Atualizar graus da barra",
    ["SPELLRANKS_UPGRADE_DESC"] = "Depois do combate, coloca o maior grau que voce conhece nos espacos que ainda tem um grau menor desse feitico.",
})
