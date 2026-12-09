local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["AFKPANEL_TITLE"] = "Panel AFK",
    ["AFKPANEL_DESC"] = "Superposicion AFK a pantalla completa con las mismas carta de personaje y carta de zona que el menu ESC, mas una carta Info para alertas, temporizadores de reinicio, profesiones y mas. Fondo del muelle opcional.",
    ["AFKPANEL_CAMERA_SPIN"] = "Giro de cámara",
    ["AFKPANEL_SHOW_DOCK"] = "Mostrar fondo del muelle",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Muestra la barra dorada detras de las cartas AFK. Desactivalo para que las cartas floten sobre tu personaje.",
    ["AFKPANEL_SHOW_MODEL"] = "Mostrar personaje",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Muestra tu personaje entre las cartas AFK. Desactivalo para dejar solo las cartas y el giro de camara.",
    ["AFKPANEL_ACTION"] = "Accion del personaje",
    ["AFKPANEL_ACTION_DESC"] = "Lo que hace tu personaje en la pantalla AFK. Predeterminado saluda y luego baila.",
    ["AFKPANEL_ACTION_DANCE"] = "Bailar",
    ["AFKPANEL_ACTION_SIT"] = "Sentarse",
    ["AFKPANEL_ACTION_STAND"] = "Levantarse",
    ["AFKPANEL_ACTION_WAVE"] = "Saludar",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - Modo AFK",
})
