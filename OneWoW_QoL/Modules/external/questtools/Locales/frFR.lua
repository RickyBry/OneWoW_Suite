local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["QUESTTOOLS_TITLE"] = "Outils de quête",
    ["QUESTTOOLS_DESC"] = "Automatise l'acceptation des quêtes, le rendu, la mise en évidence des récompenses et le dialogue. Sous le même modificateur, la fenêtre de dialogue choisit d'abord un rendu terminé, puis une quête disponible, puis une option de dialogue unique que le client marque comme seul choix. Les options d'ignorer laissent les quêtes journalières, hebdomadaires, de bas niveau, et celles qui demandent de l'or ou une monnaie. Le suivi de zone limite la liste de suivi à la zone actuelle.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Accepter les quêtes automatiquement",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Accepte automatiquement les quêtes lorsque le dialogue de quête apparaît. Les options d'ignorer peuvent laisser les quêtes journalières, hebdomadaires, de bas niveau, ou celles qui demandent de l'or ou une monnaie. Automatisation des quêtes choisit le modificateur et s'il ignore l'auto-acceptation ou doit être maintenu d'abord.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Ignorer les quêtes journalières",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "Quand l'acceptation automatique est active, les quêtes journalières ne sont pas acceptées.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Ignorer les quêtes hebdomadaires",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "Quand l'acceptation automatique est active, les quêtes hebdomadaires ne sont pas acceptées.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Ignorer les quêtes qui coûtent de l'or ou une monnaie",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "Quand l'acceptation automatique est active, une quête qui demande de l'or ou une monnaie n'est pas acceptée.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Ignorer les quêtes de bas niveau",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "Quand l'acceptation automatique est active, les quêtes de bas niveau ne sont pas acceptées.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Suivre seulement les quêtes de la zone actuelle",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Retire du suivi les quêtes qui ne sont pas dans la zone actuelle, et les suit de nouveau quand vous entrez dans cette zone. Clic droit sur une quête suivie pour l'épingler afin qu'elle reste suivie. Les quêtes épinglées sont enregistrées.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Garder cette quête suivie dans chaque zone.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Suivre cette quête seulement tant que vous êtes dans sa zone.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Rendre les quêtes automatiquement",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Termine et rend automatiquement les quêtes lorsque vous avez rempli toutes les conditions. Si plusieurs récompenses sont disponibles, il attend votre choix.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Mettre en évidence la meilleure récompense",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Affiche une icône de pièce d'or sur l'objet de récompense de quête ayant la plus haute valeur de vente chez le marchand.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto-dialogue (lignes libellées quête)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Sélectionne automatiquement les options de dialogue marquées comme libellées quête (QuestLabelPrepend), c.-à-d. les mêmes lignes que l'interface affiche avec le label de style quête. Si plusieurs conviennent, utilise le texte visible de la ligne pour décider. Automatisation des quêtes choisit le modificateur et s'il ignore l'auto-dialogue ou doit être maintenu d'abord. Nécessite la prise en charge de C_GossipInfo et QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) sur votre client.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Raccourcis de dialogue",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Tant qu'une fenêtre de dialogue ou de quête est ouverte, les touches 1-9 choisissent l'option ou la quête correspondante et la barre d'espace accepte, continue ou termine la quête. Chaque ligne affiche son numéro. Les touches se modifient dans Raccourcis, sous OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Automatisation des quêtes",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Exiger le modificateur pour automatiser",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Si activé, l'auto-acceptation, le rendu et le dialogue de quête ne s'exécutent que tant que le modificateur est maintenu. Sinon, ils s'exécutent sauf si vous maintenez le modificateur.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modificateur",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "La touche vérifiée par Automatisation des quêtes. Maj, Ctrl ou Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Conversation : nom API vs texte du bouton UI",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API ordre %s nom %s icône %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API : (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (boutons de defilement GossipFrame) :",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (aucun - GossipFrame est-il ouvert ?)",

})
