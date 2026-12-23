local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["MMBTNS_TITLE"] = "Raccoglitore di pulsanti della minimappa",
    ["MMBTNS_DESC"] = "Raccoglie i pulsanti degli addon della minimappa in un unico contenitore a tema. Usa l'icona del marchio OneWoW e supporta la disposizione a griglia, la chiusura automatica e una riga di avvio rapido OneWoW migliorata.",

    ["MMBTNS_TOOLTIP_LINE1"] = "|cFFFFD100OneWoW|r Raccoglitore di pulsanti",
    ["MMBTNS_TOOLTIP_BUTTONS"] = "%d pulsante/i raccolto/i",
    ["MMBTNS_TOOLTIP_HINT"] = "Clic sinistro per attivare/disattivare",
    ["MMBTNS_TOOLTIP_HINT_FAN"] = "Passa sopra per aprire",
    ["MMBTNS_TOOLTIP_HINT_RIGHT"] = "Clic destro per il menu",
    ["MMBTNS_TOOLTIP_DRAG"] = "Trascina per spostare",

    ["MMBTNS_CLOSE_MODE"] = "Comportamento di chiusura",
    ["MMBTNS_STAY_OPEN"] = "Resta aperto",
    ["MMBTNS_AUTO_CLOSE"] = "Chiusura automatica",
    ["MMBTNS_AUTO_CLOSE_DELAY"] = "Ritardo di chiusura automatica (secondi)",

    ["MMBTNS_ENHANCED_MENU"] = "Menu OneWoW migliorato",
    ["MMBTNS_ENHANCED_MENU_DESC"] = "Aggiunge una riga superiore di icone di avvio rapido OneWoW. Scegli sotto quali mostrare.",
    ["MMBTNS_ENHANCED_EXTRAS_DESC"] = "Sono elencate tutte le icone OneWoW. Deseleziona quelle che non vuoi in quella riga. Un'icona appare solo quando il suo addon e caricato.",

    ["MMBTNS_MAX_COLUMNS"] = "Colonne max.",
    ["MMBTNS_MAX_ROWS"] = "Righe max.",
    ["MMBTNS_MAX_ROWS_DESC"] = "0 = illimitato. Non può essere 1x1 se esistono più pulsanti.",
    ["MMBTNS_BUTTON_SCALE"] = "Scala delle icone raccolte",
    ["MMBTNS_BUTTON_SPACING"] = "Spaziatura dei pulsanti",

    ["MMBTNS_LOCK_POSITION"] = "Blocca posizione",
    ["MMBTNS_GROW_LEFT"] = "Sinistra",
    ["MMBTNS_GROW_RIGHT"] = "Destra",

    ["MMBTNS_ALSO_SHOW_ON_MINIMAP"] = "Mostra anche sulla minimappa",
    ["MMBTNS_ALSO_SHOW_ON_MINIMAP_DESC"] = "Mantiene i pulsanti raccolti anche sulla minimappa, mostrati come copie cliccabili nel contenitore.",
    ["MMBTNS_SHOW_TOOLTIPS"] = "Mostra descrizioni",
    ["MMBTNS_SHOW_TOOLTIPS_DESC"] = "Mostra le descrizioni originali degli addon passando il cursore sui pulsanti nel contenitore.",

    ["MMBTNS_ICONS_HEADER"] = "Icone della minimappa",
    ["MMBTNS_ICONS_DESC"] = "Ogni icona della minimappa rilevata è elencata qui sotto. Scegli dove vive ciascuna: Raccoglitore = nel pannello OneWoW, Mappa = di nuovo sulla minimappa, Nascondi = rimossa completamente dalla vista. La X rimuove una voce obsoleta (attiva solo quando l'addon proprietario è disattivato). La tua scelta viene ricordata tra i ricaricamenti e i cicli di attivazione/disattivazione degli addon.",
    ["MMBTNS_ICONS_EMPTY"] = "Nessuna icona della minimappa rilevata finora. Apri il raccoglitore una volta affinché possa eseguire la scansione, poi riapri le impostazioni.",
    ["MMBTNS_ICONS_MINI"] = "Raccoglitore",
    ["MMBTNS_ICONS_MAP"] = "Mappa",
    ["MMBTNS_ICONS_ENABLED"] = "Attivato",
    ["MMBTNS_ICONS_DISABLED"] = "Disattivato",
    ["MMBTNS_ICONS_DISABLED_INSTALLED"] = "Disattivato (Installato)",
    ["MMBTNS_ICONS_REMOVE_TT"] = "Rimuovi questa voce dalla lista",
    ["MMBTNS_ICONS_REMOVE_LOCKED_TT"] = "Questo addon è attualmente caricato. Imposta la sua icona su Nascondi se non vuoi vederla; puoi rimuovere la voce solo quando l'addon è disattivato o disinstallato.",

    ["MMBTNS_SETTINGS_HEADER"] = "Impostazioni del raccoglitore",
    ["MMBTNS_LAYOUT_HEADER"] = "Disposizione",
    ["MMBTNS_LAYOUT_FAN"] = "Disposizione a ventaglio",
    ["MMBTNS_LAYOUT_FAN_DESC"] = "Le icone OneWoW e le icone degli addon si aprono dal raccoglitore mentre il puntatore è sopra, e si richiudono quando il puntatore esce.",
    ["MMBTNS_FAN_DIRECTION"] = "Direzione",
    ["MMBTNS_FAN_AUTO"] = "Auto",
    ["MMBTNS_FAN_DIR_DESC"] = "Auto apre verso il centro dello schermo.",
    ["MMBTNS_FAN_SHAPE"] = "Forma",
    ["MMBTNS_FAN_SHAPE_FAN"] = "Ventaglio",
    ["MMBTNS_FAN_SHAPE_RING"] = "Anello",
    ["MMBTNS_FAN_SHAPE_DESC"] = "Il ventaglio si apre in una direzione. L'anello mette le icone tutto intorno.",
    ["MMBTNS_FAN_ONEWOW"] = "Mostra icone OneWoW",
    ["MMBTNS_FAN_ONEWOW_DESC"] = "Includi le icone di avvio rapido OneWoW nel ventaglio. Spento tiene comunque l'icona OneWoW.",
    ["MMBTNS_FAN_CLOSE_DELAY"] = "Ritardo di chiusura (secondi)",
    ["MMBTNS_BEHAVIOR_HEADER"] = "Comportamento",

    ["MMBTNS_CONTEXT_LOCK"] = "Blocca posizione",
    ["MMBTNS_CONTEXT_REFRESH"] = "Aggiorna pulsanti",

    ["MMBTNS_1X1_WARNING"] = "Impossibile impostare la disposizione 1x1 con più pulsanti. Righe max. reimpostate su illimitato.",

    ["MMBTNS_COLLECT"] = "Raccogli i pulsanti della minimappa",
    ["MMBTNS_COLLECT_DESC"] = "Le icone impostate su Raccoglitore vanno nel pulsante di OneWoW. Disattiva per rimetterle sulla minimappa. L'impostazione di ogni icona resta salvata.",
    ["MMBTNS_SHOW_DISABLED"] = "Mostra addon disattivati",
    ["MMBTNS_SHOW_DISABLED_DESC"] = "Elenca anche gli addon spenti. Restano sbiaditi finche non ne attivi uno.",
    ["MMBTNS_SHOW_PANEL"] = "Mostra sfondo",
    ["MMBTNS_SHOW_PANEL_DESC"] = "Disattiva per lasciare solo le icone e la ricerca.",
    ["MMBTNS_ADDON_OFF"] = "Spento",
    ["MMBTNS_ADDON_RUNNING"] = "In esecuzione",
    ["MMBTNS_ADDON_NOT_RUNNING"] = "Non in esecuzione",
    ["MMBTNS_ADDON_CLICK"] = "Clic per aprire",
    ["MMBTNS_ADDON_RIGHT"] = "Clic destro per attivarlo o disattivarlo",
    ["MMBTNS_ADDON_AFTER_RELOAD"] = "Vale dopo aver ricaricato l'interfaccia.",
    ["MMBTNS_PROMPT_TITLE"] = "Pulsanti della minimappa",
    ["MMBTNS_PROMPT_ASK_ONE"] = "%d pulsante di un addon è ancora sulla minimappa. Spostarlo in OneWoW?",
    ["MMBTNS_PROMPT_ASK_MANY"] = "%d pulsanti di addon sono ancora sulla minimappa. Spostarli in OneWoW?",
    ["MMBTNS_PROMPT_COLLECT"] = "Raccogli",
    ["MMBTNS_PROMPT_LATER"] = "Non ora",
    ["MMBTNS_PROMPT_NEVER"] = "Non chiedere più",
    ["MMBTNS_PROMPT_SETTINGS_HINT"] = "Puoi ancora raccoglierli nelle impostazioni del Raccoglitore di pulsanti della minimappa.",

    ["MMBTNS_DISABLE_RELOAD_TEXT"] = "Disattivare il Raccoglitore di pulsanti della minimappa lascia LibDBIcon e altri hook della minimappa in uno stato errato fino al ricaricamento dell'interfaccia (le icone potrebbero non trascinarsi su una mappa quadrata e la riattivazione potrebbe non mostrare il contenitore).\n\nRicaricare ora l'interfaccia per ripristinare i normali pulsanti della minimappa?",
    ["MMBTNS_DISABLE_RELOAD_BTN"] = "Ricarica IU",
    ["MMBTNS_DISABLE_RELOAD_CHAT"] = "Ricarica più tardi con |cFFFFD100/reload|r per ripristinare completamente i pulsanti della minimappa.",
})
