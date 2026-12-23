local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["FASTFORWARD_TITLE"] = "Vorspulen",
    ["FASTFORWARD_DESC"] = "Überspringt automatisch Spielfilme und Zwischensequenzen und kann Porträts des sprechenden Kopfes ausblenden oder stummschalten. Halte eine beliebige Zusatztaste, während ein Film oder eine Zwischensequenz startet, um sie stattdessen anzusehen.",
    ["FASTFORWARD_TOGGLE_MOVIES"] = "Filme überspringen",
    ["FASTFORWARD_TOGGLE_MOVIES_DESC"] = "Stoppt automatisch Spielfilme, wenn sie zu spielen beginnen.",
    ["FASTFORWARD_TOGGLE_CINEMATICS"] = "Zwischensequenzen überspringen",
    ["FASTFORWARD_TOGGLE_CINEMATICS_DESC"] = "Bricht automatisch Zwischensequenzen ab, wenn sie beginnen.",
    ["FASTFORWARD_TOGGLE_INSTANCE"] = "Nur in Instanzen",
    ["FASTFORWARD_TOGGLE_INSTANCE_DESC"] = "Überspringt Filme und Zwischensequenzen nur, während du dich in einem Dungeon, Schlachtzug oder einer anderen Instanz befindest.",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE"] = "Nicht abbrechbare respektieren",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE_DESC"] = "Versucht nicht, Zwischensequenzen zu überspringen, die das Spiel als nicht abbrechbar markiert.",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD"] = "Sprechenden Kopf ausblenden",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD_DESC"] = "Blendet das Porträt des sprechenden Kopfes aus, wenn es erscheinen würde, und schaltet seine Stimme stumm. Der Rahmen bleibt an seinem Platz, damit sich die übrige Oberfläche nicht verschiebt.",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD"] = "Sprechenden Kopf stummschalten",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD_DESC"] = "Schaltet die Stimme des sprechenden Kopfes stumm und lässt das Porträt sichtbar.",
})
