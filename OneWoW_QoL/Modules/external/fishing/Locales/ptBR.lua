local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["FISHING_TITLE"] = "Ferramentas de pesca",
    ["FISHING_DESC"] = "Um botao seguro equipa uma vara das bolsas, aplica uma isca das bolsas e lanca. Musica, ambiente e dialogo baixam enquanto voce pesca e voltam quando voce para. Nada roda em combate, e parar fica por sua conta.",
    ["FISHING_CAST"] = "Lancar pesca",
    ["FISHING_CAST_DESC"] = "Cada clique faz o proximo passo: equipar uma vara de pescar das bolsas, aplicar uma isca se essa opcao estiver ligada e entao lancar. Um clique nao pode terminar uma isca e comecar a pescar.",
    ["FISHING_LURE"] = "Aplicar isca",
    ["FISHING_LURE_DESC"] = "Se a vara nao tem encantamento, o botao de lancar aplica uma isca de pesca das bolsas antes de lancar.",
    ["FISHING_REEL"] = "Recolher a boia",
    ["FISHING_REEL_DESC"] = "O codigo de um addon nao pode clicar na boia com seguranca, entao isto nao a pressiona por voce.",
    ["FISHING_SOUNDS"] = "Baixar o outro audio",
    ["FISHING_SOUNDS_DESC"] = "Enquanto voce pesca, baixa musica, ambiente e dialogo e restaura ao parar. Os efeitos sonoros continuam altos para ouvir a boia.",
})
