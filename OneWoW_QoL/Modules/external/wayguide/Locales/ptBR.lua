local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["WAYGUIDE_TITLE"] = "Guia de rota",
    ["WAYGUIDE_DESC"] = "Mostra a distancia e um marcador que deixa os cliques passarem para a missao rastreada ou o ponto pessoal. Uma seta fica na borda da tela quando o alvo esta fora dela, e o marcador some ao chegar.",
    ["WAYGUIDE_GUIDE"] = "Guia de direcao",
    ["WAYGUIDE_GUIDE_DESC"] = "Segue a missao rastreada ou o ponto pessoal com a distancia e um marcador que nao bloqueia cliques.",
    ["WAYGUIDE_DISTANCE"] = "%d m",
})
