local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["AFKPANEL_TITLE"] = "Pannello AFK",
    ["AFKPANEL_DESC"] = "Sovrapposizione AFK a schermo intero con le stesse scheda personaggio e scheda zona del menu ESC, piu una scheda Info per avvisi, timer di reset, professioni e altro. Sfondo del dock opzionale.",
    ["AFKPANEL_CAMERA_SPIN"] = "Rotazione della telecamera",
    ["AFKPANEL_SHOW_DOCK"] = "Mostra sfondo del dock",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Mostra la barra dorata dietro le schede AFK. Disattiva per far fluttuare le schede sul personaggio.",
    ["AFKPANEL_SHOW_MODEL"] = "Mostra personaggio",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Mostra il personaggio tra le schede AFK. Disattiva per tenere solo le schede e la rotazione della telecamera.",
    ["AFKPANEL_ACTION"] = "Azione del personaggio",
    ["AFKPANEL_ACTION_DESC"] = "Cosa fa il personaggio nella schermata AFK. Predefinito saluta, poi balla.",
    ["AFKPANEL_ACTION_DANCE"] = "Balla",
    ["AFKPANEL_ACTION_SIT"] = "Siedi",
    ["AFKPANEL_ACTION_STAND"] = "In piedi",
    ["AFKPANEL_ACTION_WAVE"] = "Saluta",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - Modalità AFK",
})
