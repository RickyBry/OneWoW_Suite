local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — frFR, pending native review.
OneWoW.Locale:Register(M._scope, "frFR", {

    ["COPYTEXT_TITLE"] = "Copier le texte",
    ["COPYTEXT_DESC"] = "Copie le texte visible des infobulles, de l'interface ou d'une fenêtre de discussion. Les adresses de site web et discord.gg dans la discussion peuvent être cliquées pour les copier. Les liens d'objet dans la discussion affichent leur niveau d'objet. Utilisez /1wcopytext (ou /1wct) pour copier ce qui se trouve sous votre curseur.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Mode infobulle",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "Lors de la copie, capture le texte de toutes les infobulles visibles sous votre curseur.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Mode tout",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "Lors de la copie, capture le texte de tout élément d'interface visible sous votre curseur, pas seulement les infobulles.",
    ["COPYTEXT_TOGGLE_FAST"] = "Copie rapide",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Sélectionne automatiquement tout le texte dans la boîte de dialogue de copie pour que vous puissiez le copier instantanément sans avoir à cliquer.",
    ["COPYTEXT_NO_TEXT"] = "Aucun texte trouvé sous le curseur.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Contenu de l'infobulle",
    ["COPYTEXT_UI_CONTENT"] = "Texte de l'interface",
    ["COPYTEXT_TOGGLE_CHAT"] = "Bouton de copie de la discussion",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Tant que le curseur est sur une fenêtre de discussion, affiche un bouton qui copie le texte visible de cette fenêtre.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Copier les liens web",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Les adresses de site web et discord.gg dans la discussion ouvrent la fenêtre de copie au clic, avec l'adresse sélectionnée.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Niveau d'objet dans la discussion",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Affiche le niveau d'objet à côté des liens d'objet dans la discussion.",
    ["COPYTEXT_CHAT_TITLE"] = "Fenêtre de discussion",
    ["COPYTEXT_LINK_TITLE"] = "Adresse web",
    ["COPYTEXT_CHAT_EMPTY"] = "Aucun texte visible dans cette fenêtre de discussion.",
})
