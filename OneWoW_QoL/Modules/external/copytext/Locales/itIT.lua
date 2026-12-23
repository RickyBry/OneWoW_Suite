local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["COPYTEXT_TITLE"] = "Copia testo",
    ["COPYTEXT_DESC"] = "Copia il testo visibile dalle descrizioni, dall'interfaccia o da una finestra di chat. Gli indirizzi di siti web e discord.gg in chat si possono cliccare per copiarli. I collegamenti agli oggetti in chat mostrano il livello oggetto. Usa /1wcopytext (o /1wct) per copiare ciò che si trova sotto il cursore.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Modalità descrizione",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "Durante la copia, cattura il testo da tutte le descrizioni visibili sotto il cursore.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Modalità tutto",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "Durante la copia, cattura il testo da qualsiasi elemento dell'interfaccia visibile sotto il cursore, non solo dalle descrizioni.",
    ["COPYTEXT_TOGGLE_FAST"] = "Copia veloce",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Seleziona automaticamente tutto il testo nella finestra di copia così puoi copiarlo all'istante senza dover cliccare.",
    ["COPYTEXT_NO_TEXT"] = "Nessun testo trovato sotto il cursore.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Contenuto della descrizione",
    ["COPYTEXT_UI_CONTENT"] = "Testo dell'interfaccia",
    ["COPYTEXT_TOGGLE_CHAT"] = "Pulsante copia chat",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Mentre il cursore è sopra una finestra di chat, mostra un pulsante che copia il testo visibile di quella finestra.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Copia collegamenti web",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Gli indirizzi di siti web e discord.gg in chat aprono la finestra di copia quando vengono cliccati, con l'indirizzo selezionato.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Livello oggetto in chat",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Mostra il livello oggetto accanto ai collegamenti agli oggetti in chat.",
    ["COPYTEXT_CHAT_TITLE"] = "Finestra di chat",
    ["COPYTEXT_LINK_TITLE"] = "Indirizzo web",
    ["COPYTEXT_CHAT_EMPTY"] = "Nessun testo visibile in quella finestra di chat.",
})
