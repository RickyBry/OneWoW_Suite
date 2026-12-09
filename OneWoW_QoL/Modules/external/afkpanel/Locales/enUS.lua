local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["AFKPANEL_TITLE"] = "AFK Panel",
    ["AFKPANEL_DESC"] = "Full-screen AFK overlay with the same Character Card and Zone Card as the ESC menu, plus an Info card for alerts, reset timers, professions, and more. Optional dock background.",
    ["AFKPANEL_CAMERA_SPIN"] = "Camera Spin",
    ["AFKPANEL_SHOW_DOCK"] = "Show dock background",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Show the gold bar behind the AFK cards. Turn this off to float the cards on your character.",
    ["AFKPANEL_SHOW_MODEL"] = "Show character",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Show your character between the AFK cards. Turn this off to keep only the cards and camera spin.",
    ["AFKPANEL_ACTION"] = "Character action",
    ["AFKPANEL_ACTION_DESC"] = "What your character does on the AFK screen. Default waves, then dances.",
    ["AFKPANEL_ACTION_DANCE"] = "Dance",
    ["AFKPANEL_ACTION_SIT"] = "Sit",
    ["AFKPANEL_ACTION_STAND"] = "Stand",
    ["AFKPANEL_ACTION_WAVE"] = "Wave",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - AFK Mode",
})
