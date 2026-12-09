local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["AFKPANEL_TITLE"] = "Panneau AFK",
    ["AFKPANEL_DESC"] = "Superposition AFK plein ecran avec les memes carte Personnage et carte Zone que le menu ECHAP, plus une carte Info pour les alertes, les timers de reset, les metiers et plus. Fond du dock optionnel.",
    ["AFKPANEL_CAMERA_SPIN"] = "Rotation de la caméra",
    ["AFKPANEL_SHOW_DOCK"] = "Afficher le fond du dock",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Afficher la barre doree derriere les cartes AFK. Desactivez pour faire flotter les cartes sur le personnage.",
    ["AFKPANEL_SHOW_MODEL"] = "Afficher le personnage",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Affiche votre personnage entre les cartes AFK. Desactivez pour ne garder que les cartes et la rotation de la camera.",
    ["AFKPANEL_ACTION"] = "Action du personnage",
    ["AFKPANEL_ACTION_DESC"] = "Ce que fait votre personnage sur l'ecran AFK. Defaut fait signe, puis danse.",
    ["AFKPANEL_ACTION_DANCE"] = "Danser",
    ["AFKPANEL_ACTION_SIT"] = "Assis",
    ["AFKPANEL_ACTION_STAND"] = "Debout",
    ["AFKPANEL_ACTION_WAVE"] = "Faire signe",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - Mode AFK",
})
