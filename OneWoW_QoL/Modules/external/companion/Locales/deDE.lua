local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["COMPANION_TITLE"] = "Begleithaustier",
    ["COMPANION_DESC"] = "Beschwört ein paar Sekunden später ein zufälliges Lieblingshaustier, nachdem das Spiel eures entfernt hat. Tod, Ladebildschirme, Flugrouten und Fahrzeuge zählen. Wenn Ihr das Haustier selbst wegschickt, bleibt es weg, bis Ihr wieder eines beschwört. Tut nichts im Kampf, in Dungeons, Schlachtzügen, PvP, Verstohlenheit oder während Ihr auf einem Reittier sitzt.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Lieblingshaustier erneut beschwören",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Holt ein zufälliges Lieblingshaustier zurück, nachdem das Spiel euren Begleiter entfernt hat.",
})
