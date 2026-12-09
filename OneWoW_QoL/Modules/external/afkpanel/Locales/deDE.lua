local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["AFKPANEL_TITLE"] = "AFK-Panel",
    ["AFKPANEL_DESC"] = "Vollbild-AFK-Overlay mit derselben Charakterkarte und Zonenkarte wie das ESC-Menue, plus einer Infokarte fuer Hinweise, Reset-Timer, Berufe und mehr. Optionaler Dock-Hintergrund.",
    ["AFKPANEL_CAMERA_SPIN"] = "Kameradrehung",
    ["AFKPANEL_SHOW_DOCK"] = "Dock-Hintergrund anzeigen",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Die goldene Leiste hinter den AFK-Karten anzeigen. Ausschalten, damit die Karten ueber dem Charakter schweben.",
    ["AFKPANEL_SHOW_MODEL"] = "Charakter anzeigen",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Zeigt deinen Charakter zwischen den AFK-Karten. Ausschalten, um nur die Karten und die Kameradrehung zu behalten.",
    ["AFKPANEL_ACTION"] = "Charakteraktion",
    ["AFKPANEL_ACTION_DESC"] = "Was dein Charakter im AFK-Bildschirm macht. Standard winkt und tanzt dann.",
    ["AFKPANEL_ACTION_DANCE"] = "Tanzen",
    ["AFKPANEL_ACTION_SIT"] = "Sitzen",
    ["AFKPANEL_ACTION_STAND"] = "Aufstehen",
    ["AFKPANEL_ACTION_WAVE"] = "Winken",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - AFK-Modus",
})
