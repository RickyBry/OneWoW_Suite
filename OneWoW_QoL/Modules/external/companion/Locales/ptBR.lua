local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["COMPANION_TITLE"] = "Mascote de companhia",
    ["COMPANION_DESC"] = "Evoca um mascote favorito aleatório alguns segundos depois que o jogo remove o seu. Morte, telas de carregamento, rotas de voo e veículos contam. Se você dispensar o mascote, ele fica ausente até você evocar um de novo. Não faz nada em combate, masmorras, raides, JxJ, furtividade ou sobre uma montaria.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Evocar favorito de novo",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Traz de volta um mascote favorito aleatório depois que o jogo remove o seu mascote.",
})
