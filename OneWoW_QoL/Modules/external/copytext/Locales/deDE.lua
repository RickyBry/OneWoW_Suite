local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["COPYTEXT_TITLE"] = "Text kopieren",
    ["COPYTEXT_DESC"] = "Kopiert sichtbaren Text aus Tooltips, der UI oder einem Chatfenster. Website- und discord.gg-Adressen im Chat lassen sich anklicken, um sie zu kopieren. Gegenstandslinks im Chat zeigen ihre Gegenstandsstufe. Verwende /1wcopytext (oder /1wct), um zu kopieren, was sich unter deinem Cursor befindet.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Tooltip-Modus",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "Erfasst beim Kopieren Text aus allen sichtbaren Tooltips unter deinem Cursor.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Alles-Modus",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "Erfasst beim Kopieren Text aus jedem sichtbaren UI-Element unter deinem Cursor, nicht nur aus Tooltips.",
    ["COPYTEXT_TOGGLE_FAST"] = "Schnellkopie",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Wählt automatisch den gesamten Text im Kopierdialog aus, sodass du ihn sofort kopieren kannst, ohne klicken zu müssen.",
    ["COPYTEXT_NO_TEXT"] = "Kein Text unter dem Cursor gefunden.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Tooltip-Inhalt",
    ["COPYTEXT_UI_CONTENT"] = "UI-Text",
    ["COPYTEXT_TOGGLE_CHAT"] = "Chat-Kopierbutton",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Zeigt eine Schaltfläche, solange der Cursor über einem Chatfenster liegt. Ein Klick kopiert den sichtbaren Text dieses Fensters.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Web-Links kopieren",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Website- und discord.gg-Adressen im Chat öffnen beim Anklicken den Kopierdialog, und die Adresse ist ausgewählt.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Gegenstandsstufe im Chat",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Zeigt die Gegenstandsstufe neben Gegenstandslinks im Chat.",
    ["COPYTEXT_CHAT_TITLE"] = "Chatfenster",
    ["COPYTEXT_LINK_TITLE"] = "Webadresse",
    ["COPYTEXT_CHAT_EMPTY"] = "Kein sichtbarer Text in diesem Chatfenster.",
})
