local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["FASTFORWARD_TITLE"] = "Avanço rápido",
    ["FASTFORWARD_DESC"] = "Pula automaticamente os filmes e cinemáticas do jogo e pode ocultar ou silenciar os retratos da Cabeça Falante. Segure qualquer tecla modificadora enquanto um filme ou cinemática começa para assisti-lo.",
    ["FASTFORWARD_TOGGLE_MOVIES"] = "Pular filmes",
    ["FASTFORWARD_TOGGLE_MOVIES_DESC"] = "Para automaticamente os filmes do jogo quando começam a tocar.",
    ["FASTFORWARD_TOGGLE_CINEMATICS"] = "Pular cinemáticas",
    ["FASTFORWARD_TOGGLE_CINEMATICS_DESC"] = "Cancela automaticamente as sequências cinemáticas do jogo quando começam.",
    ["FASTFORWARD_TOGGLE_INSTANCE"] = "Apenas em instâncias",
    ["FASTFORWARD_TOGGLE_INSTANCE_DESC"] = "Só pula filmes e cinemáticas enquanto você está dentro de uma masmorra, raide ou outra instância.",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE"] = "Respeitar as não canceláveis",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE_DESC"] = "Não tenta pular cinemáticas que o jogo marca como não canceláveis.",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD"] = "Ocultar Cabeça Falante",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD_DESC"] = "Oculta o retrato da Cabeça Falante quando ele for aparecer e silencia a voz. O quadro permanece no lugar para a interface ao redor não se deslocar.",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD"] = "Silenciar Cabeça Falante",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD_DESC"] = "Silencia a voz da Cabeça Falante e deixa o retrato visível.",
})
