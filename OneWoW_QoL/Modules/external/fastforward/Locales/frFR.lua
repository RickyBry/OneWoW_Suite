local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["FASTFORWARD_TITLE"] = "Avance rapide",
    ["FASTFORWARD_DESC"] = "Passe automatiquement les films et cinématiques du jeu, et peut cacher ou couper le son du portrait de la tête parlante. Maintenez une touche de modification pendant qu'un film ou une cinématique démarre pour la regarder à la place.",
    ["FASTFORWARD_TOGGLE_MOVIES"] = "Passer les films",
    ["FASTFORWARD_TOGGLE_MOVIES_DESC"] = "Arrête automatiquement les films du jeu lorsqu'ils commencent à être lus.",
    ["FASTFORWARD_TOGGLE_CINEMATICS"] = "Passer les cinématiques",
    ["FASTFORWARD_TOGGLE_CINEMATICS_DESC"] = "Annule automatiquement les séquences cinématiques du jeu lorsqu'elles commencent.",
    ["FASTFORWARD_TOGGLE_INSTANCE"] = "Instances uniquement",
    ["FASTFORWARD_TOGGLE_INSTANCE_DESC"] = "Ne passe les films et cinématiques que lorsque vous êtes dans un donjon, un raid ou une autre instance.",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE"] = "Respecter les non-annulables",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE_DESC"] = "Ne tente pas de passer les cinématiques que le jeu marque comme ne pouvant pas être annulées.",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD"] = "Cacher la tête parlante",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD_DESC"] = "Cache le portrait de la tête parlante lorsqu'il devrait apparaître, et coupe sa voix. Le cadre reste en place pour que le reste de l'interface ne bouge pas.",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD"] = "Rendre la tête parlante muette",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD_DESC"] = "Coupe la voix de la tête parlante et laisse le portrait visible.",
})
