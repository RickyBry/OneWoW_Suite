local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["AFKPANEL_TITLE"] = "Painel AFK",
    ["AFKPANEL_DESC"] = "Sobreposicao AFK em tela cheia com os mesmos cartao de personagem e cartao de zona do menu ESC, mais um cartao Info para alertas, timers de reinicio, profissoes e mais. Fundo da barra opcional.",
    ["AFKPANEL_CAMERA_SPIN"] = "Giro de câmera",
    ["AFKPANEL_SHOW_DOCK"] = "Mostrar fundo da barra",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Mostra a barra dourada atras dos cartoes AFK. Desative para os cartoes flutuarem sobre o personagem.",
    ["AFKPANEL_SHOW_MODEL"] = "Mostrar personagem",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Mostra seu personagem entre os cartoes AFK. Desative para manter so os cartoes e o giro de camera.",
    ["AFKPANEL_ACTION"] = "Acao do personagem",
    ["AFKPANEL_ACTION_DESC"] = "O que seu personagem faz na tela AFK. Padrao acena e depois danca.",
    ["AFKPANEL_ACTION_DANCE"] = "Dançar",
    ["AFKPANEL_ACTION_SIT"] = "Sentar",
    ["AFKPANEL_ACTION_STAND"] = "Levantar",
    ["AFKPANEL_ACTION_WAVE"] = "Acenar",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - Modo AFK",
})
