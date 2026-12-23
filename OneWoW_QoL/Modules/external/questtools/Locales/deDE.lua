local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["QUESTTOOLS_TITLE"] = "Quest-Werkzeuge",
    ["QUESTTOOLS_DESC"] = "Automatisiert Questannahme, Abgabe, Belohnungshervorhebung und Gespräch. Unter demselben Modifikator wählt das Gesprächsfenster zuerst eine abgeschlossene Abgabe, dann eine verfügbare Quest und danach eine einzelne Gesprächsoption, die der Client als einzige Wahl markiert. Überspringen lässt tägliche, wöchentliche, niedrigstufige und Quests, die Gold oder eine Währung verlangen. Die Zonenverfolgung begrenzt die Questverfolgung auf die aktuelle Zone.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Quests automatisch annehmen",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Nimmt Quests automatisch an, wenn der Questdialog erscheint. Die Überspringen-Schalter können tägliche, wöchentliche, niedrigstufige oder Quests, die Gold oder eine Währung verlangen, für dich stehen lassen. Quest-Automatisierung legt die Modifikatortaste fest und ob sie die Auto-Annahme überspringt oder vorher gehalten werden muss.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Tägliche Quests überspringen",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "Wenn die automatische Annahme an ist, werden tägliche Quests nicht angenommen.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Wöchentliche Quests überspringen",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "Wenn die automatische Annahme an ist, werden wöchentliche Quests nicht angenommen.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Quests überspringen, die Gold oder eine Währung verlangen",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "Wenn die automatische Annahme an ist, wird eine Quest nicht angenommen, die Gold oder eine Währung verlangt.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Niedrigstufige Quests überspringen",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "Wenn die automatische Annahme an ist, werden niedrigstufige Quests nicht angenommen.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Nur Quests der aktuellen Zone verfolgen",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Entfernt Quests aus der Verfolgung, die nicht in der aktuellen Zone sind, und verfolgt sie wieder, wenn du diese Zone betrittst. Rechtsklick auf eine verfolgte Quest heftet sie an, damit sie verfolgt bleibt. Angeheftete Quests werden gespeichert.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Diese Quest in jeder Zone verfolgt lassen.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Diese Quest nur verfolgen, solange du in ihrer Zone bist.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Quests automatisch abgeben",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Schließt Quests automatisch ab und gibt sie ab, wenn du alle Anforderungen erfüllt hast. Wenn mehrere Belohnungen verfügbar sind, wartet es auf deine Wahl.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Beste Belohnung hervorheben",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Zeigt ein Goldmünzensymbol auf dem Questbelohnungsgegenstand mit dem höchsten Händlerverkaufswert.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto-Gespräch (quest-markierte Zeilen)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Wählt automatisch Gesprächsoptionen aus, die als quest-markiert (QuestLabelPrepend) gekennzeichnet sind, also dieselben Zeilen, die die UI mit dem questartigen Label anzeigt. Wenn mehr als eine infrage kommt, wird anhand des sichtbaren Zeilentexts entschieden. Quest-Automatisierung legt die Modifikatortaste fest und ob sie das Auto-Gespräch überspringt oder vorher gehalten werden muss. Erfordert Unterstützung für C_GossipInfo und QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) auf deinem Client.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Dialog-Tastenbelegung",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Solange ein Gesprächs- oder Questfenster offen ist, wählen die Tasten 1-9 die passende Option oder Quest, und die Leertaste nimmt die Quest an, setzt sie fort oder schließt sie ab. Jede Zeile zeigt eine Nummer. Die Tasten lassen sich in der Tastenbelegung unter OneWoW QoL ändern.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Quest-Automatisierung",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Modifikator zum Automatisieren verlangen",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Wenn aktiv, laufen Auto-Annahme, Abgabe und Quest-Gespräch nur, solange der Modifikator gehalten wird. Wenn inaktiv, laufen sie, sofern du den Modifikator nicht hältst.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modifikator",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "Die Taste, die Quest-Automatisierung prüft. Umschalt, Strg oder Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Gespräch: API-Name vs. UI-Schaltflächentext",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API Reihenfolge %s Name %s Symbol %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (GossipFrame-Scrollschaltflächen):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (keine - ist GossipFrame geöffnet?)",

})
