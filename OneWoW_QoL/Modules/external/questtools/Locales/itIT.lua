local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["QUESTTOOLS_TITLE"] = "Strumenti missione",
    ["QUESTTOOLS_DESC"] = "Automatizza l'accettazione delle missioni, la consegna, l'evidenziazione della ricompensa e il dialogo. Con lo stesso modificatore, la finestra di dialogo sceglie prima una consegna completata, poi una missione disponibile e poi una singola opzione di dialogo che il client segna come unica scelta. Le opzioni di salto lasciano le missioni giornaliere, settimanali, di livello basso e quelle che richiedono oro o una valuta. Il tracciamento di zona limita l'elenco al tracciamento della zona attuale.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Accetta missioni automaticamente",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Accetta automaticamente le missioni quando appare la finestra della missione. Le opzioni di salto possono lasciare le missioni giornaliere, settimanali, di livello basso o quelle che richiedono oro o una valuta. Automazione missioni sceglie il modificatore e se tenerlo premuto salta l'auto-accettazione o è richiesto prima.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Ignora le missioni giornaliere",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "Quando l'accettazione automatica è attiva, le missioni giornaliere non vengono accettate.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Ignora le missioni settimanali",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "Quando l'accettazione automatica è attiva, le missioni settimanali non vengono accettate.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Ignora le missioni che costano oro o una valuta",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "Quando l'accettazione automatica è attiva, una missione che richiede oro o una valuta non viene accettata.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Ignora le missioni di livello basso",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "Quando l'accettazione automatica è attiva, le missioni di livello basso non vengono accettate.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Traccia solo le missioni della zona attuale",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Smette di tracciare le missioni che non sono nella zona attuale e le traccia di nuovo quando entri in quella zona. Fai clic destro su una missione tracciata per fissarla. Le missioni fissate vengono salvate.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Tieni questa missione tracciata in ogni zona.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Traccia questa missione solo mentre sei nella sua zona.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Consegna missioni automaticamente",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Completa e consegna automaticamente le missioni quando hai soddisfatto tutti i requisiti. Se sono disponibili più ricompense, attende la tua scelta.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Evidenzia la ricompensa migliore",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Mostra un'icona a forma di moneta d'oro sull'oggetto ricompensa della missione con il valore di vendita più alto dal venditore.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto-dialogo (righe etichettate come missione)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Seleziona automaticamente le opzioni di dialogo contrassegnate come etichettate di missione (QuestLabelPrepend), cioè le stesse righe che l'interfaccia mostra con l'etichetta in stile missione. Se più di una è idonea, usa il testo visibile della riga per decidere. Automazione missioni sceglie il modificatore e se tenerlo premuto salta l'auto-dialogo o è richiesto prima. Richiede il supporto di C_GossipInfo e QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) sul tuo client.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Tasti rapidi dialogo",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Quando una finestra di dialogo o di missione è aperta, i tasti 1-9 scelgono l'opzione o la missione corrispondente e la barra spaziatrice accetta, continua o completa la missione. Ogni riga mostra il suo numero. I tasti si possono cambiare in Assegnazione tasti, sotto OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Automazione missioni",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Richiedi il modificatore per automatizzare",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Se attivo, auto-accettazione, consegna e dialogo missione vengono eseguiti solo mentre tieni premuto il modificatore. Se disattivo, vengono eseguiti a meno che tu non tenga premuto il modificatore.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modificatore",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "Il tasto controllato da Automazione missioni. Maiusc, Ctrl o Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Dialogo: nome API vs testo pulsante UI",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API ordine %s nome %s icona %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (pulsanti di scorrimento GossipFrame):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (nessuno - GossipFrame è aperto?)",

})
