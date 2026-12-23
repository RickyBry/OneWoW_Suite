-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "itIT", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "Sovrapposizioni di OneWoW",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "Selettore di icone",
    ["PICKER_BACKGROUNDS"] = "Sfondi",
    ["PICKER_FRAMES"] = "Cornici",
    ["PICKER_ICONS"] = "Icone",
    ["PICKER_ADVANCED"] = "Controlli avanzati",
    ["PICKER_SPECIAL"] = "Opzioni speciali",
    ["PICKER_PRESETS"] = "Modelli predefiniti",
    ["PICKER_LINK"] = "Collega al modello",
    ["PICKER_COPY"] = "Usa una copia",
    ["PICKER_LINK_HINT"] = "Le modifiche a questo modello si applicano alle icone collegate. Se modifichi l'icona, ne viene creata una copia.",
    ["PICKER_SAVE_AS"] = "Salva con nome",
    ["PICKER_DELETE_PROMPT"] = "Eliminare questo modello salvato?",
    ["PICKER_DELETED_HINT"] = "Le icone collegate manterranno il loro ultimo aspetto.",
    ["PICKER_NAME"] = "Nome del modello",
    ["PICKER_FAVORITE_NAME"] = "Dai un nome al preferito, poi premi Invio o clicca su Salva con nome.",
    ["PICKER_BAD_NAME"] = "Inserisci un nome non ancora in uso.",
    ["PICKER_BAD_IMPORT"] = "Codice modello non valido.",
    ["PICKER_CODE"] = "Incolla qui un codice modello.",
    ["PICKER_RESET_LAYER"] = "Reimposta livello",
    ["PICKER_RESET_ALL"] = "Reimposta tutto",
    ["PICKER_RESTORE"] = "Usa predefinita",
    ["PICKER_NO_ICON"] = "Nessuna icona",
    ["PICKER_NO_CUSTOM_ICON"] = "Nessuna icona personalizzata",
    ["PICKER_ORIGINAL"] = "Originale",
    ["PICKER_TRANSPARENT"] = "Trasparente",
    ["PICKER_CONTEXT"] = "Anteprima su",
    ["PICKER_NOTES"] = "Elenco note",
    ["PICKER_ITEM"] = "Oggetto in borsa",
    ["PICKER_VISIBLE"] = "Visibile",
    ["PICKER_THEME"] = "Tema",
    ["PICKER_QUALITY"] = "Qualità oggetti",
    ["PICKER_NOTE_COLOR"] = "Colore nota",
    ["PICKER_TIP_ORIGINAL"] = "Mantiene i colori originali di questo livello.",
    ["PICKER_TIP_CUSTOM"] = "Scegli una tinta per questo livello. Clicca sul campione per cambiarla in seguito.",
    ["PICKER_TIP_THEME"] = "Usa il colore principale di risalto del tema. Si aggiorna quando cambi tema.",
    ["PICKER_TIP_THEME2"] = "Usa il colore secondario di risalto del tema. Si aggiorna quando cambi tema.",
    ["PICKER_TIP_CLASS"] = "Usa il colore della classe del personaggio.",
    ["PICKER_TIP_QUALITY"] = "Usa il colore della qualità dell'oggetto.",
    ["PICKER_TIP_NOTE"] = "Usa il colore assegnato alla nota.",
    ["PICKER_TIP_RARITY"] = "Usa il colore della rarità attuale.",
    ["PICKER_TIP_FACTION"] = "Usa il colore della fazione.",
    ["PICKER_ANGLE"] = "Rotazione",
    ["PICKER_THICKNESS"] = "Spessore",
    ["PICKER_FLIP_X"] = "Ribalta in orizzontale",
    ["PICKER_FLIP_Y"] = "Ribalta in verticale",
    ["PICKER_SHAPE"] = "Forma",
    ["PICKER_ADDITIVE"] = "Fusione additiva",
    ["PICKER_PULSE"] = "Pulsazione",
    ["PICKER_FADE"] = "Dissolvenza",
    ["PICKER_BOUNCE"] = "Rimbalzo",
    ["PICKER_SHAKE"] = "Scossa",
    ["PICKER_FLOAT"] = "Fluttuazione",
    ["PICKER_BREATHE"] = "Bagliore pulsante",
    ["PICKER_ORBIT"] = "Orbita",
    ["PICKER_SPARKLE"] = "Scintille",
    ["PICKER_SHIMMER"] = "Luccichio",
    ["PICKER_INTENSITY"] = "Intensità",
    ["PICKER_REVERSE"] = "Inverti direzione",
    ["PICKER_DELAY"] = "Pausa tra cicli (s)",
    ["PICKER_RECENT"] = "Usati di recente",
    ["PICKER_ATLASES"] = "Atlanti Blizzard",
    ["PICKER_GAME"] = "Icone di gioco",
    ["PICKER_GAME_ONLY"] = "Sono consentite solo le icone Blizzard. Scegli un'icona di gioco o inserisci l'ID del file corrispondente.",
    ["PICKER_CREST_ONLY"] = "Scegli uno stemma di OneWoW.",
    ["PICKER_INPUT"] = "Atlante, ID file, percorso o nome file",
    ["PICKER_CUSTOM_HELP"] = "Immagini personalizzate",
    ["PICKER_CUSTOM_STEPS"] = "Inserisci un'immagine statica PNG, TGA o BLP direttamente in questa cartella:\n%s\n\nNel campo in basso, inserisci il nome del file con l'estensione (ad esempio MyIcon.png) e clicca su %s.",
    ["PICKER_CUSTOM_SIZE"] = "Evita le immagini animate. Usa file piccoli e prova con 128x128 pixel. Le immagini più grandi occupano più memoria una volta caricate.",
    ["PICKER_INVALID"] = "Immagine non disponibile.",
    ["PICKER_EMPTY"] = "Nessuna immagine corrispondente.",
    ["PICKER_PRESET_GOLD"] = "Oro leggendario",
    ["PICKER_PRESET_RARE"] = "Nemico raro",
    ["PICKER_PRESET_DANGER"] = "PNG pericoloso",
    ["PICKER_PRESET_QUEST"] = "Indicatore missione",
    ["PICKER_PRESET_TREASURE"] = "Forziere del tesoro",
    ["PICKER_PRESET_NOTE"] = "Nota importante",
    ["PICKER_PRESET_COLLECT"] = "Collezionabile mancante",
    ["PICKER_PRESET_UPGRADE"] = "Miglioria equipaggiamento",
    ["PICKER_ARTWORK"] = "Immagine",
    ["PICKER_LAYERS"] = "Livelli",
    ["PICKER_LAYER"] = "Livello",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "Prova interfaccia",
    ["DEBUG_PANEL_TITLE"] = "Debug",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "Icona sotto il cursore",
    ["DEBUG_ICON_WATCH_TIP"] = "Passa il cursore su un'icona di OneWoW. Un clic copia il percorso del media. Tasto destro o Esc interrompe.",
    ["DEBUG_ICON_NONE"] = "Nessuna icona di OneWoW",
    ["DEBUG_ICON_MISSING"] = "Mancante: %s",
    ["DEBUG_MISSING_PINK"] = "Media OneWoW mancanti in rosa",
    ["DEBUG_MISSING_PINK_TIP"] = "Colora di rosa un file media OneWoW mancante. Gli altri addon restano invariati. Spento finche non lo attivi.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Revisione creatore di icone",
    ["DEBUG_IDR_HINT"] = "Fai clic su una riga per aprire quella schermata.",
    ["DEBUG_IDR_UNMARKED"] = "Non segnato",
    ["DEBUG_IDR_COUNTS"] = "%d tieni, %d elimina, %d non segnati",
    ["DEBUG_IDR_FILTER_ALL"] = "Tutte le posizioni",
    ["DEBUG_IDR_LOC_TODO"] = "Riga elenco",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Proprieta nota",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Menu intestazione sezione",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Menu riga passo",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Sovrapposizione utente",
    ["DEBUG_IDR_LOC_SECTION"] = "Sezione",
    ["DEBUG_IDR_LOC_GROUP"] = "Icona gruppo",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Imposta l icona della scorciatoia di ricerca selezionata",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Apre un creatore di icone autonomo senza destinazione",
    ["DEBUG_IDR_DOES_NOTE"] = "Imposta l icona di quella nota",
    ["DEBUG_IDR_DOES_TODO"] = "Imposta l icona di una voce elenco",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Imposta l icona di una categoria",
    ["DEBUG_IDR_DOES_PIN"] = "Imposta l aspetto di quel pin",
    ["DEBUG_IDR_DOES_PACK"] = "Imposta l aspetto condiviso di un pacchetto pin",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Imposta l icona di quell elenco",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Imposta l icona di quella sezione",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Imposta l icona di quel passo",
    ["DEBUG_IDR_DOES_CURSOR"] = "Imposta quell aspetto del cursore",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Imposta quella icona di sovrapposizione",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Apre il selettore a icona singola sulle finestre icone Blizzard",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Imposta quella icona di sezione",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Imposta quella icona di categoria",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Imposta quella icona di gruppo",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Sceglie l icona della scheda banca",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Imposta quella icona di spedizione",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Imposta quella icona elenco",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Imposta l icona di quel gruppo di farm",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Seleziona una scorciatoia, poi usa il collegamento Creatore di icone.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Fai clic su Aggiungi nota per vedere il pulsante Creatore di icone.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Apri le proprieta della nota per vedere il pulsante Creatore di icone.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Fai clic su Gestisci categorie per vedere le icone di categoria.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins e spento. Accendilo per rivedere questa posizione.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Apri un pacchetto pin, poi Aspetto pacchetto.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Clic destro sulla riga o cella indicata in questa voce.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Fai clic su Modifica sull elenco selezionato.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Fai clic su Modifica su una sezione.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Fai clic su Modifica su un passo.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Seleziona Sovrapposizione miglioramento equipaggiamento.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Seleziona una sovrapposizione utente.",
    ["DEBUG_IDR_HINT_MACROS"] = "Apri un selettore icona macro per vedere il pulsante Creatore di icone.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Seleziona una categoria e imposta Raggruppa per su qualcosa di diverso da nessuno.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Clic destro su una scheda banca, poi fai clic sull icona della scheda.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Seleziona una spedizione.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Clic destro su un elenco, poi Icona elenco.",
    ["DEBUG_IDR_HINT_FARM"] = "Clic destro sull intestazione di un gruppo di farm.",
    ["UITEST_CORE"] = "Base",
    ["UITEST_SCREENS"] = "Schermate",
    ["UITEST_POPUPS"] = "Finestre",
    ["UITEST_CONFIRMS"] = "Conferme",
    ["UITEST_CAT_MAIN"] = "Principale",
    ["UITEST_CAT_DIALOGS"] = "Dialoghi",
    ["UITEST_CAT_CONFIRMATIONS"] = "Conferme",
    ["UITEST_CAT_BUTTONS"] = "Pulsanti",
    ["UITEST_CAT_CONTROLS"] = "Controlli",
    ["UITEST_BUTTON_VIEW"] = "Vista del pulsante",
    ["UITEST_CONTROL_VIEW"] = "Vista del controllo",
    ["UITEST_PREVIEW_LANG"] = "Lingua del test",
    ["UITEST_HINT"] = "I dialoghi e le conferme aprono la finestra vera. I loro pulsanti si limitano a chiudere. Le righe di pulsante e controllo mostrano il controllo dell'addon. Non accettano un clic.",
    ["UITEST_COPY_LINK"] = "Copia link",
    ["UITEST_COPY_TEXT"] = "Copia testo",
    ["UITEST_PASTE"] = "Incolla",
    ["UITEST_AUCTIONATOR"] = "Avviso di Auctionator",
    ["UITEST_TSM"] = "Avviso di TSM",
    ["UITEST_CATALOG_REPORT"] = "Rapporto del catalogo",
    ["UITEST_DELETE_ROLE"] = "Elimina ruolo",
    ["UITEST_DELETE_SHORTCUT"] = "Elimina scorciatoia",
    ["UITEST_SAMPLE"] = "Esempio",
    ["UITEST_TOAST"] = "Avviso",
    ["UITEST_TOAST_INSTANCE"] = "Avviso istanza",
    ["POPUP_TRIM"] = "Bordo in risalto sui popup",
    ["DROP_SHADOW"] = "Ombre",
    ["TITLE_BAR_FILL"] = "Riempimento della barra del titolo",
    ["TITLE_BAR"] = "Barra del titolo",
    ["TITLE_BAR_NORMAL"] = "Normale",
    ["TITLE_BAR_THIN"] = "Sottile",
    ["HUB_NAV"] = "Navigazione",
    ["HUB_NAV_DESC"] = "Menu o schede in cima alla finestra.",
    ["HUB_NAV_DROPDOWNS"] = "Menu",
    ["HUB_NAV_TABS"] = "Schede",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "Impossibile caricare quell'addon durante il combattimento - riprova al termine del combattimento.",
    ["LOAD_FAIL_OPTED_OUT"] = "Quell'addon è disattivato in modo leggero per questo personaggio - attivalo prima in Gestisci funzioni.",
    ["LOAD_FAIL_UNKNOWN"] = "Impossibile caricare quell'addon.",

    ["HOME_TAB"] = "Principale",
    ["SEARCH_NO_RESULTS"] = "Nessuna impostazione o funzione corrispondente.",
    ["PROFILES_SUBTAB"] = "Profili",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "Impostazioni di interfaccia e addon",
    ["PROFILES_SETTINGS_DESC"] = "Salva tema, lingua, overlay, portale e tutti gli interruttori QoL di OneWoW. Esporta per condividere la configurazione o importane una da un altro giocatore.",
    ["PROFILES_NAME"] = "Nome del profilo",
    ["PROFILES_SAVE"] = "Salva profilo",
    ["PROFILES_IMPORT_PROFILE"] = "Importa profilo",
    ["PROFILES_IMPORT"] = "Importa",
    ["PROFILES_EMPTY"] = "Nessun profilo ancora. Salvane uno sopra.",
    ["PROFILES_DEFAULT_BADGE"] = "Predefinito dell'account - si aggiorna da solo",
    ["PROFILES_ACTIVE"] = "Attivo",
    ["PROFILES_UPDATED"] = "Aggiornato: %s",
    ["PROFILES_SAVED_AT"] = "Salvato: %s",
    ["PROFILES_CORE"] = "Nucleo",
    ["PROFILES_CORE_DETAIL"] = "Nucleo (%s)",
    ["PROFILES_QOL"] = "QoL (%d moduli)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Esporta",
    ["PROFILES_LOAD"] = "Carica",
    ["PROFILES_RESTORE_NOW"] = "Ripristina ora",
    ["PROFILES_SELECT_ALL"] = "Seleziona tutto",
    ["PROFILES_DELETE_TITLE"] = "Elimina profilo",
    ["PROFILES_DELETE_MSG"] = "Eliminare il profilo impostazioni %s? Non si puo annullare.",
    ["PROFILES_NAME_EMPTY"] = "Il nome del profilo non puo essere vuoto.",
    ["PROFILES_NAME_RESERVED"] = "Il nome %s e riservato.",
    ["PROFILES_SAVED_OK"] = "Profilo impostazioni salvato: %s",
    ["PROFILES_IMPORTED_OK"] = "Profilo impostazioni importato: %s",
    ["PROFILES_IMPORT_FAIL"] = "Importazione non riuscita: %s",
    ["PROFILES_EXPORT_TITLE"] = "Esporta profilo: %s",
    ["PROFILES_EXPORT_HINT"] = "Seleziona tutto e copia (Ctrl+A, Ctrl+C) per condividere questo profilo:",
    ["PROFILES_EXPORT_FILE"] = "-- Profilo impostazioni OneWoW\n-- Versione: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "Importa profilo di impostazioni interfaccia e addon",
    ["PROFILES_IMPORT_HINT"] = "Incolla sotto i dati esportati, poi fai clic su Importa:",
    ["PROFILES_ERR_EMPTY"] = "Input vuoto",
    ["PROFILES_ERR_PARSE"] = "Errore di lettura",
    ["PROFILES_ERR_EXEC"] = "Errore di esecuzione",
    ["PROFILES_ERR_FORMAT"] = "Formato non valido",
    ["PROFILES_ERR_UNKNOWN"] = "Errore sconosciuto",
    ["PROFILES_IMPORTED_NAME"] = "Importato",
    ["PROFILES_IMPORTED_DEFAULT"] = "Predefinito importato",
    ["PROFILES_CHAR_TITLE"] = "Backup del personaggio",
    ["PROFILES_CHAR_DESC"] = "Salva la configurazione completa del personaggio: tasti, macro, impostazioni di gioco, addon attivi e dati OneWoW. Esporta per ripristinare su un alt o condividere.",
    ["PROFILES_CHAR_KEYBINDS"] = "Tasti",
    ["PROFILES_CHAR_ACC_MACROS"] = "Macro dell'account",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Macro del personaggio",
    ["PROFILES_CHAR_GAME"] = "Impostazioni di gioco",
    ["PROFILES_CHAR_ADDON_SET"] = "Set di addon",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Impostazioni addon",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Nessun profilo personaggio ancora.",
    ["PROFILES_CHAR_SAVED_BY"] = "Salvato da %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Tasti (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Macro dell'account (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Macro del personaggio (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Addon (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Impostazioni addon (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Ripristina",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Elimina profilo personaggio",
    ["PROFILES_CHAR_DELETE_MSG"] = "Eliminare il profilo personaggio %s? Non si puo annullare.",
    ["PROFILES_CHAR_SAVED_OK"] = "Profilo personaggio salvato: %s",
    ["PROFILES_CHAR_DELETED"] = "Profilo personaggio eliminato: %s",
    ["PROFILES_CHAR_RESTORED"] = "Profilo personaggio ripristinato: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "Serve un ricaricamento dell'interfaccia per applicare le modifiche.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Ricaricamento necessario",
    ["PROFILES_CHAR_RELOAD_MSG"] = "Serve un ricaricamento dell'interfaccia per applicare le impostazioni ripristinate. Ricaricare ora?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Ricarica ora",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Ripristina profilo: %s",
    ["PROFILES_CHAR_SELECT"] = "Scegli cosa ripristinare:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Seleziona tutto e copia (Ctrl+A, Ctrl+C) per condividere questo profilo:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- Profilo personaggio OneWoW\n-- Versione: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Importa profilo personaggio",
    ["PROFILES_CHAR_IMPORTED"] = "Profilo personaggio importato: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Limite macro raggiunto, saltato: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Manca il nome del profilo",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d tasti",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d macro dell'account",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d macro del personaggio",
    ["PROFILES_CHAR_N_GAME"] = "%d impostazioni di gioco",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d modifiche al set di addon",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d impostazioni addon",
    ["MANAGE_FEATURES_SUBTAB"] = "Gestisci funzioni",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Ruoli e alt",
    ["ROLES_ALTS_TITLE"] = "Ruoli e alt",
    ["ROLES_ALTS_DESC"] = "Crea ruoli (come Artigiani o Main), assegna personaggi e gestisci quali personaggi OneWoW tiene traccia. I ruoli permettono alle descrizioni di mostrare info sugli alt solo per i personaggi che ti interessano.",
    ["ROLES_ALTS_NEED_AT"] = "Ruoli e alt richiedono OneWoW AltTracker.",
    ["ROLES_ALTS_INSTALL"] = "Installa",
    ["ROLES_SECTION"] = "Ruoli",
    ["ROLES_SECTION_DESC"] = "Raggruppa i personaggi in ruoli con nome. Un personaggio può appartenere a più ruoli. Le descrizioni con ambito alt possono usare questi ruoli.",
    ["ROLE_PRIORITY_DESC"] = "In \"Gestisci funzioni\" prevale il primo ruolo che imposta ciascuna funzione. Le scelte del personaggio hanno la precedenza sui ruoli.",
    ["ROLE_MOVE_UP"] = "Sposta ruolo in alto",
    ["ROLE_MOVE_DOWN"] = "Sposta ruolo in basso",
    ["ROLES_NEW_BTN"] = "+ Nuovo ruolo",
    ["ROLES_NONE"] = "Nessun ruolo ancora. Creane uno per iniziare.",
    ["ROLES_MEMBER_COUNT"] = "%d personaggio/i",
    ["ROLES_ASSIGN_BTN"] = "Assegna",
    ["ROLES_NEW_TITLE"] = "Nuovo ruolo",
    ["ROLES_RENAME_TITLE"] = "Rinomina ruolo",
    ["ROLES_NAME_LABEL"] = "Nome ruolo",
    ["ROLES_DELETE_CONFIRM"] = "Eliminare il ruolo \"%s\"? I personaggi conservano i dati; viene rimosso solo il raggruppamento per ruolo.",
    ["ROLES_ASSIGN_NONE"] = "Nessun personaggio trovato.",
    ["CHAR_LIST_TITLE"] = "Elenchi dei personaggi",
    ["CHAR_LIST_DESC"] = "Scegli cosa mostrare negli elenchi di selezione dei personaggi di OneWoW. Il nome è sempre visibile. Per i nomi uguali viene mostrato anche il reame. I membri della gilda compaiono solo dove puoi selezionare altri giocatori.",
    ["CHAR_LIST_GUILD"] = "Includi membri della gilda",
    ["CHAR_LIST_COLOR"] = "Usa i colori di classe negli elenchi",
    ["CHAR_LIST_REALM"] = "Mostra reame",
    ["CHAR_LIST_LEVEL"] = "Mostra livello",
    ["CHAR_LIST_RANK"] = "Mostra grado di gilda",
    ["CHARS_SECTION"] = "Personaggi",
    ["CHARS_SECTION_DESC"] = "Ogni personaggio per cui OneWoW ha dati. Seleziona personaggi eliminati o rinominati in gioco e rimuovili da tutti i database OneWoW. Segue un ricaricamento dell'interfaccia.",
    ["CHARS_NEED_ALTTRACKER"] = "Carica AltTracker per visualizzare e gestire i personaggi.",
    ["CHARS_REMOVE_BTN"] = "Rimuovi selezionati",
    ["CHARS_COUNT"] = "%d personaggi trovati in tutti i database",
    ["CHARS_NONE"] = "Nessun personaggio trovato in alcun database.",
    ["CHARS_ROLES_LABEL"] = "Ruoli:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Conferma rimozione",
    ["CHARS_REMOVE_CONFIRM"] = "Eliminare definitivamente %d personaggio/i da TUTTI i database OneWoW?\n\n|cFFFF6666%s|r\n\nOperazione irreversibile. Seguirà un ricaricamento dell'interfaccia.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Nessun personaggio selezionato.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Ruoli personaggio, filtri alt nelle descrizioni e rimozione personaggi cancellati dai database OneWoW si gestiscono in Impostazioni / %s.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Apri Ruoli e alt",
    ["HOME_STANDALONE_ADDONS"] = "Addon autonomi",
    ["HOME_STATUS_NOT_FOUND"] = "Non trovato",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Attiva da",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Questa vista combina i dati di diversi addon. Attiva una delle fonti qui sotto in Gestisci funzioni per vedere gli oggetti.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "In arrivo",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Clicca per attivare/disattivare OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "%d moduli caricati",
    ["MINIMAP_RIGHT_CLICK"] = "Clic destro per le opzioni",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Premi Ctrl+C per copiare",
    ["COPYPASTE_HINT_COPY_MAC"] = "Premi Cmd+C per copiare",

    ["WIZARD_TITLE"] = "Benvenuto in OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Applica a:",
    ["MANAGE_SCOPE_ALL"] = "Tutti i personaggi",
    ["MANAGE_INHERIT"] = "Ripristina impostazioni ereditate",
    ["MANAGE_CUSTOMIZED"] = "Personalizzato",
    ["MANAGE_ROLE_PREFIX"] = "Ruolo: %s",
    ["MANAGE_OFFLINE_HINT"] = "Le scelte salvate avranno effetto al prossimo accesso. Gli add-on disattivati in WoW vanno riattivati nell'elenco degli add-on.",
    ["MANAGE_SCOPE_HELP"] = "I personaggi ereditano le impostazioni prima dai ruoli, poi da \"Tutti i personaggi\". Se scegli \"Ripristina impostazioni ereditate\", le recupererai quando applichi le modifiche.",
    ["MANAGE_RESET_PENDING"] = "Le impostazioni ereditate verranno ripristinate quando applichi le modifiche.",
    ["MANAGE_ROLE_MISSING"] = "Questo ruolo è stato eliminato. Seleziona un altro destinatario.",
    ["MANAGE_CURRENT"] = "%s (attuale)",
    ["MANAGE_KEEP_EDITS"] = "Vuoi trasferire solo le modifiche non salvate alla nuova selezione o scartarle?",
    ["MANAGE_ROLE_HINT"] = "Questo ruolo ha la precedenza su \"Tutti i personaggi\". I ruoli con priorità più alta e le scelte individuali hanno comunque la precedenza. Le modifiche avranno effetto al prossimo accesso.",
    ["MANAGE_ACCOUNT_HINT"] = "Queste sono le impostazioni predefinite per tutti i personaggi. Le impostazioni specifiche dei ruoli e dei personaggi vengono mantenute.",
    ["WIZARD_HERO_TITLE"] = "Crea la tua configurazione di OneWoW",
    ["WIZARD_HERO_SUBTITLE"] = "Scegli gli addon che usi davvero. OneWoW gestisce i moduli dati di supporto.",
    ["WIZARD_HERO_DESC"] = "Inizia con una preimpostazione, poi rifinisci ogni scheda funzione. Gli addon non selezionati sono completamente disattivati dopo il ricaricamento, quindi non usano memoria, CPU o SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Assistente di configurazione intelligente",
    ["WIZARD_PRESET_MINIMAL"] = "Minimo",
    ["WIZARD_PRESET_MANUAL"] = "Manuale",
    ["WIZARD_APPLY_TOOLTIP"] = "Applica senza ricaricare. Riattivare una funzione disattivata in modo leggero la carica ora. Le funzioni non selezionate smettono di caricarsi al prossimo ricaricamento o accesso.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Usa Applica e ricarica: riattivare un addon disattivato nell'elenco addon di WoW richiede un ricaricamento.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "Nessuna modifica in sospeso da applicare.",
    ["WIZARD_APPLY_RELOAD"] = "Applica e ricarica",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Scrive le modifiche nell'elenco addon di WoW e ricarica ora. Usalo per disattivare completamente una funzione nell'elenco di WoW, o per riattivarne una lì disattivata.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "Nessun ricaricamento necessario. Usa Applica o il pulsante Carica addon di ogni riga per l'attivazione/disattivazione leggera.",
    ["WIZARD_LOAD_ADDON"] = "Carica addon",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Carica questa funzione ora, senza ricaricare.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Carica addon dati",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Carica questa funzione e i suoi addon dati selezionati ora, senza ricaricare.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "Non mostrare più",
    ["WIZARD_GROUP_FEATURES"] = "Funzioni principali",
    ["WIZARD_SUMMARY_SELECTED"] = "Addon selezionati",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Moduli dati",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "Database missioni e tracciamento completamento per questa espansione e la precedente.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Dati missioni da Classic a Dragonflight. Si carica quando sfogli espansioni precedenti, cerchi tutte le missioni o le ricompense.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "PNG, negozi, scontri e dettagli venditore nella ricerca oggetti.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Nomi e identita degli oggetti per la ricerca oggetti, il bottino del diario, i venditori e le ricette.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Luoghi, PNG, missioni, oggetti e spilli mappa per questa espansione. Aprire una scheda Catalog carica quei dati. Togli un argomento per saltarlo.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Righe di Catalog senza espansione. Passano a un'espansione quando ne conosciamo una.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Disattiva l'archivio missioni",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "In Catalog:\n• Le missioni da Classic a Dragonflight mancano nella scheda Missioni, nella ricerca e nelle ricompense di Item Search\n\nQuesta espansione e la precedente restano nel pacchetto Missioni.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Disattivare Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog stesso:\n• Tutte le schede Catalog vuote\n• Nessun dato di espansione, Altro o professioni viene caricato\n\nAltrove:\n• Le carte zona ESC e AFK non hanno dati di zona o spedizione\n• I tooltip oggetto non mostrano drop, venditore, missione o ricetta\n• Il pannello professioni QoL non ha ricette Catalog\n• Rilevamento craft, ordini e scelta ricette di ShoppingList sono vuoti\n• Posizioni professione e ricette di AltTracker sono limitate\n\nUsa Applica e ricarica per togliere Catalog dalla memoria se e gia stato caricato in questa sessione.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Disattiva il database oggetti",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "In Catalog:\n• Nomi e righe della ricerca oggetti si assottigliano\n• Bottino del diario, scorte dei venditori e ricette perdono i nomi oggetto inclusi fino al riempimento in tempo reale\n\nAltrove:\n• Il tracciatore oggetti QoL e le altre superfici che uniscono l'identita dell'oggetto aspettano i nomi in tempo reale",
    ["WIZARD_SUMMARY_RELOAD"] = "Stato di ricaricamento",
    ["WIZARD_SUMMARY_PENDING"] = "Modifiche in sospeso",
    ["WIZARD_RELOAD_TEXT"] = "Selezione funzioni salvata. Ricaricare l'interfaccia per applicare?",
    ["WIZARD_RELOAD_NOW"] = "Ricarica ora",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Pannello multi-personaggio per progressi, oro, professioni, banca, aste e blocchi.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Enciclopedia della suite: diari, PNG, professioni, missioni, fonti degli oggetti, collezionabili e alloggio. Anche le altre finestre OneWoW usano questi dati.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Prendi note su personaggi, giocatori, PNG, zone, oggetti e OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Punti personalizzati su mappa e minimappa. Nasconde la scheda, le icone e i menu di aggiunta. I segnalini salvati restano.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Crea elenchi di tracciamento personalizzati, guide, giornaliere, settimanali e attività.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Pacchetto di funzioni per saccheggio auto, riparazione auto, coordinate, cavalcature, pannelli e interruttori dell'interfaccia.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Interfaccia unificata di borse, banca e banca di gilda con categorie, ordinamento e importazioni.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Liste della spesa e dei materiali di creazione che tengono conto di professioni e inventario degli alt.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Automatizza i trasferimenti di oro e oggetti tra il tuo personaggio e la banca della brigata.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Sostituisce la casella di posta con raccolta selettiva, rubrica e spedizioni logistiche agli alt.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Utilità per sviluppatori per ispezione dei riquadri, eventi, errori, variabili globali e navigazione dell'atlante.",

    ["HOME_COMMAND_OPTIONS"] = "Opzioni comandi",
    ["HOME_SUMMARY_FORMAT"] = "%d addon caricati | %d richiedono attenzione",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d addon caricati | %d richiede attenzione",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s è abilitato ma non caricato. Caricalo in Gestisci funzioni.",
    ["HOME_ATTENTION_RELOAD"] = "%s è abilitato. Hai delle modifiche e devi ricaricare l'interfaccia per applicarle.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s è in esecuzione senza %s. Alcune funzioni sono limitate - vedi Gestisci funzioni.",
    ["HOME_ATTENTION_BROKEN"] = "%s non può essere caricato: %s",
    ["HOME_ATTENTION_DISMISS"] = "Ignora",
    ["HOME_NOT_INSTALLED"] = "Non installato",
    ["FEATURE_GET_MISSING"] = "%s non è installato. Copia il link CurseForge, installalo e ricarica l'interfaccia.",
    ["FEATURE_GET_PACK_MISSING"] = "%s non è installato. È incluso in %s. Copia il link CurseForge, installalo e ricarica l'interfaccia.",
    ["FEATURE_GET_DISABLED"] = "%s è installato ma è spento. Attivalo per usarlo.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s è disattivato nell'elenco addon. Attivalo e ricarica l'interfaccia. Puoi anche copiare il link CurseForge per reinstallarlo.",
    ["FEATURE_GET_NOT_LOADED"] = "%s è attivato ma non caricato. Caricalo ora.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s non può essere caricato: %s",
    ["FEATURE_GET_LINKS"] = "Link",
    ["FEATURE_GET_COPY"] = "Copia",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Nessun link ancora",
    ["FEATURE_GET_RELOAD_HINT"] = "Copia un link qui sotto, installa l'addon e ricarica l'interfaccia.",
    ["HOME_WHATS_NEW"] = "Novità",
    ["WHATS_NEW_TITLE"] = "Novità - %s",
    ["WHATS_NEW_DONT_SHOW"] = "Non mostrare di nuovo finché un addon non viene aggiornato",
    ["WHATS_NEW_NO_NOTES"] = "Nessuna nota per questa versione.",
    ["WHATS_NEW_UPDATED"] = "Aggiornato",
    ["WHATS_NEW_FOOTER"] = "L'elenco sopra riporta ogni modifica di questo addon. Il pulsante Note di rilascio apre la copia sul wiki.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Note di rilascio",
    ["WHATS_NEW_H_HOME_BODY"] = "\"Richiede attenzione\" su Principale elenca solo problemi reali (versione diversa, errori di caricamento, pacchetti dati mancanti), non le funzioni disattivate di proposito. Potete ignorare quelle non critiche.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Comandi slash",
    ["WHATS_NEW_H_SLASH_BODY"] = "Alcuni comandi sono cambiati. Se usavi i vecchi nomi nelle macro, aggiornali. Barra borse: /1wbb. Copia testo: /1wcopytext o /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Ricerca dell'hub",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Scrivi nella casella di ricerca sulla barra del titolo di OneWoW per aprire un'impostazione, una funzione o una finestra. Le domande brevi funzionano: prova popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Impostazioni",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "I controlli Attiva/Disattiva sono un solo pulsante che mostra lo stato (verde soft Attiva, Disattiva attenuato con testo rosso). Le righe mettono titolo e descrizione a sinistra e Attiva/Disattiva a destra - in Bags, funzioni QoL, tooltip e altro.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Portali",
    ["WHATS_NEW_H_PORTALS_BODY"] = "I portali ESC mantengono il menu della stagione 1 e aggiungono una riga della stagione 2 che potete mostrare o nascondere. Sono inclusi i teletrasporti delle spedizioni di Midnight Stagione 2. I portali sconosciuti possono apparire attenuati e potete ridimensionare le icone ESC dalle Impostazioni o a menu aperto.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Tooltip",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "Il Tracciatore oggetti non elenca più missioni nascoste o interne sotto Dove ottenerlo e non mostra più gli ID di missione o impresa su quelle righe. Se Catalog è attivo ma quei dati non sono in memoria, indica Dati del catalogo non caricati.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "Le ricette delle professioni sono aggiornate da Classic a Midnight (patch 12.1), con materiali, gradi di competenza e dove imparare una ricetta quando lo sappiamo. I nomi seguono la lingua del gioco. Le quantità ho/serve, A portata di mano e Ho i materiali restano validi quando Storage è disponibile.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "Le missioni si caricano con ogni espansione che attivi. Le liste da Classic a Midnight (patch 12.1) hanno i pin e il testo che abbiamo. Aprire una missione, cambiare espansione o filtri di completamento, parlare con i datori di missioni e consegnare le ricompense non si blocca piu. Fai clic sul nome di chi inizia o consegna per aprire quella persona nei PNG di Catalog. Una missione che prendi e che non abbiamo inviato viene salvata.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "La scheda Vendors elenca i mercanti da Classic a Midnight prima che li visiti. Nomi, zone e nomi degli oggetti si riempiono mentre li guardi, e i prezzi in oro compaiono per gli articoli da negozio normali. I negozi di alloggio, quartiermastro, PvP, gilda e scorribande arrivano con un tipo. Aprire un mercante continua a riempire il resto. Filtra per espansione, zona, valuta o tipo.",
    ["WHATS_NEW_H_MAIL_BODY"] = "Alla Cassetta della Posta, WoW UI / One UI passa alla cassetta della posta WoW predefinita e torna indietro senza disattivare Posta. WoW UI salta la raccolta automatica e l'invio automatico delle spedizioni. /1wmail o la minimappa riporta a One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Cavalcatura automatica",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Cavalcatura automatica si mette in pausa in combattimento e in altre situazioni con auree riservate, rileva lo stealth senza scansionare i buff segreti e non genera più errori quando i dati delle auree sono riservati. I tooltip di Cavalcature dei giocatori usano la stessa protezione.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Il bottino del Journal coincide con la Guida alle avventure. Le schede Mondo elencano boss di mondo e rari, ciascuno con il proprio bottino, piu le imprese Esplora e Avventuriero di quell'espansione. Il tipo di istanza elenca anche Zone e Citta. L'hub Mondo resta l'elenco completo; un pin su un raro, un boss o un'impresa apre la scheda del luogo quando la zona e nota. Citta e zone esterne di ogni espansione arrivano con Journal. Le schede mostrano boss, rari, oggetti e imprese. Un oggetto che cade da piu rari compare su ciascuno. Gli extra con un boss o un raro noto vanno su quell'incontro; il resto resta in Bottino generale. Le icone Fonte indicano Guida o dati OneWoW. Se AllTheThings e caricato, Journal mostra ATT rilevato e puo aggiungere cio che ha in tempo reale. Le Scorribande restano su The War Within e Midnight, con Scorribande Fruttuose. Aprire Journal e schede non si blocca piu.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "In Impostazioni Borse >> Generale puoi sostituire in modo indipendente Borse, Banca (personale e Brigata insieme) e Banca di gilda. Cerca #disenchantable (#de) per gli oggetti disincantabili, e #midnights1 / #midnights2 per l'equipaggiamento di Midnight Stagione 1 e 2.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Ordini di creazione",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Fornisci tu mostra i reagenti che hai già. Seleziona Mostra solo i materiali che mi mancano per nasconderli. La colonna Oro può mostrare solo oro. Passa il mouse su una riga per argento e rame. L'opzione è sotto Colonne.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Browser delle icone",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "Le funzioni QoL includono il Browser delle icone. Cerca e filtra le icone di macro, schede della banca, schede della banca di gilda, set di equipaggiamento e outfit di trasmogrificazione.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Le incursioni di Avanzamento contano i boss dai salvataggi dell'incursione e dalla Guida alle avventure. La Grotta Vincolata alla Marea include l'uccisione Mondo settimanale. Le colonne Mitiche+ usano le mappe di questa stagione, cosi i migliori run compaiono senza allineare i nomi inglesi.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Iniziare un combattimento contro un boss in una spedizione o incursione più vecchia non dà più errore.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "La freccia di passaggio in QoL sceglie dove un clic invia una coordinata: il segnaposto della mappa Blizzard, o TomTom quando quell'addon è attivo. TomTom mostra Non rilevato finché non è caricato. La stessa scelta copre i passi dei tracker, OneWay Pins, i venditori, i PNG e la pietra del ritorno.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Nuova funzione - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Salva banche, banchi di lavoro, mercanti e qualsiasi altro punto. I segnalini restano su mappa e minimappa con le tue icone. Apri Notes >> OneWay Pins, o il pulsante segnalino OneWoW sulla mappa. Clic destro sul tuo riquadro unita per mettere un segnalino ai tuoi piedi, o sul riquadro di qualsiasi PNG per fissarlo. Trova posizione cerca i PNG in una zona. Mostra elenco spilli nella zona (attivo per impostazione predefinita) apre un elenco degli spilli con Mostra nella finestra fissata. Nessuno spillo, nessun elenco. L'elenco funziona anche senza note. Trascinalo per salvarne la posizione o passaci sopra con il mouse e scegli Aggancia alle note di zona per seguire una nota di zona fissata. Le animazioni dei segnalini sulla minimappa sono disattivate di default. Attiva o disattiva OneWay Pins in Gestisci funzioni sotto Notes. Mappa, clic e dimensione sono nel pannello impostazioni OneWay Pins. Disattiva il menu clic mappa in quel pannello se non vuoi un clic sulla mappa. Se e attivo, l'aggiunta usa Ctrl-Destro di default.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Pacchetti pin",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Raggruppa OneWay Pins in un pacchetto. Una riga nella scheda Pins rappresenta tutto il gruppo. I pacchetti importati si modificano come quelli creati da te: aggiungi, elimina, rinomina e riordina. Clic destro su un pin o un pacchetto per altre azioni. Disattiva un pacchetto per nascondere tutti i suoi pin sulla mappa. Imposta l'aspetto del pacchetto, oppure dai a un pin icona, sfondo ed effetto propri. Importa o esporta una stringa, oppure invia un pin in un pacchetto.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Database aggiornato",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Home e Gestisci funzionalita elencano i dati di Catalog per espansione, piu Altro e Professioni. Attiva un'espansione per usarla in ogni scheda Catalog. Aprire Zone, PNG, Missioni o Ricerca oggetti carica quei dati. Togli un argomento sotto un'espansione se quella scheda deve saltarlo.",
    ["WHATS_NEW_H_ESC_TITLE"] = "Menu ESC",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC ora mostra Scheda personaggio, Scheda zona e Portali. Posta, durabilita e avvisi d'asta sono sulla scheda personaggio: passa il mouse per i dettagli, clicca per aprire. La scheda zona tiene le icone Avviso oggetto; passa il mouse su Note per la nota della zona. Se il Catalogo zone non e caricato, la scheda lo dice: clic sinistro apre comunque quella zona, clic destro carica il pacchetto e aggiorna la scheda. AFK e gli avvisi di istanza usano la stessa nota. Gli avvisi e il blocco extra delle note di zona non ci sono piu.",
    ["WHATS_NEW_H_AFK_TITLE"] = "Pannello AFK",
    ["WHATS_NEW_H_AFK_BODY"] = "Il personaggio nella schermata AFK resta nello spazio centrale e non copre più le schede Personaggio, Zona o Info. Le missioni settimanali di Incantamento, Estrazione, Erbalismo e Scuoiatura risultano completate dopo la consegna.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Oggetti da collezione e alloggio",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog ha le schede Oggetti da collezione e Alloggio accanto a Ricerca oggetti. Gli oggetti da collezione elencano trasmog., cavalcature, mascotte e giocattoli con lo stato di collezione. Alloggio elenca decorazioni e quantita possedute. Un clic su venditore, bottino o missione apre quella scheda Catalog.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Catalogo - PNG",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "La scheda PNG del Catalogo elenca negozi, istruttori, datori di missioni, rari e boss. Le schede scontro mostrano tipo, missione di uccisione, missioni collegate, bottino e posizione. Clicca una missione, Vedi bottino o una posizione per aprire Missioni, Zone o la mappa.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Lista della spesa - Farm",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "La lista della spesa ha una scheda Farm: una lista dell'account raggruppata per dove ottenere l'oggetto. Un avviso venditore e la ricerca in Casa d'aste mostrano quando puoi comprare invece di farmare. L'intento Farm nei Collezionabili di Notes aggiunge l'oggetto quando riusciamo a risolverlo.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "Posta e Lista della spesa mostrano lo stesso elenco di spedizioni rapide e avanzate. Puoi creare e modificare entrambi i tipi in tutte e due le sezioni. Per impostazione predefinita, le nuove spedizioni rapide attendono il tuo controllo alla cassetta della posta di OneWoW. Seleziona Attività >> Elabora per inviarle.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Raccoglitore di pulsanti della minimappa",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "La riga minimappa OneWoW puo aggiungere i pulsanti Mail, Settings e Portals. Accendi o spegni ciascuno nelle impostazioni del raccoglitore. Clic destro sull'icona OneWoW offre anche Apri Mail quando Mail e caricato.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Avviso di aggiornamento",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Se qualcuno vicino a te ha una OneWoW piu recente, una riga in chat, una finestra e Home > Richiede attenzione te lo dicono. Scarica da CurseForge o onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Indietro e avanti",
    ["WHATS_NEW_H_NAV_BODY"] = "La barra del titolo di OneWoW ora ha Indietro e Avanti. Ricordano le ultime sezioni e schede di questa sessione, e la missione, il PNG o il venditore che stavi consultando. Chiudere la finestra cancella la cronologia.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Aste",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Gli avvisi di aste scadute contano solo le inserzioni ancora in attesa alla casa d'aste o nella posta, non ogni inserzione scaduta nella cronologia. Le scansioni complete partono quando i prezzi sono pronti, invece di restare su Waiting for auction data.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - Prezzi dell'asta",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "I prezzi d'asta salvati da una scansione finita troppo presto sono stati cancellati, comprese le righe che mostravano tutte lo stesso oro. Apri la casa d'aste e scansiona di nuovo. La scansione aspetta l'elenco completo. Puoi avviarne un'altra dopo 5 minuti. Entro 15 minuti compare prima un avviso, perché la casa d'aste può ignorarla.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Oggetti",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Fai clic su una posizione di borse, banca, brigata o gilda in Oggetti per aprire quell inventario in Esplora di Bags. La scheda Banca non c e piu.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Esplora",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Borse, banca ed Esplora usano gli stessi pannelli arrotondati di OneWoW. Le impostazioni del chrome hanno interruttori Esplora per ricerca, intestazione ed elenco personaggi. Esplora apre ancora un inventario salvato in sola lettura.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Le ricompense di missione che impari da un dialogo compaiono poi come fonti dell'oggetto. Le righe di fonte vuote indicano Dati del catalogo non caricati quando Catalog è attivo ma quei dati non sono in memoria. Aprire la finestra della professione non dà più errore se i dati Tradeskills non sono ancora caricati.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Testo delle finestre",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "Il testo di pulsanti ed etichette compare la prima volta che si apre una finestra, incluse Novità e gli ordini cliente, invece di restare vuoto finché quel carattere non è stato usato una volta.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Scheda personaggio",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "La scheda personaggio può mostrare solo oro, senza argento né rame. L'opzione è sotto Scheda personaggio nelle impostazioni di Pannello del menu ESC.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Automazione missioni",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "L'automazione missioni può richiedere MAIUSC, CTRL o ALT prima di accettazione automatica, consegna o dialogo missione. Se è disattivata, tenere premuto quel tasto salta queste azioni, inclusa la consegna.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "Ogni spedizione ha la scelta Altri reami sotto il bersaglio. Inviare non cambia. Annulla la spedizione non invia nulla se qualcuno fuori da questo gruppo di reami non può ricevere la lettera intera, e Attività indica chi. Solo oggetti della Brigata continua a inviare la lettera intera a questo gruppo di reami e oggetti della Brigata ai tuoi personaggi su altri reami.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "L'elenco delle missioni include le missioni aggiunte nell'ultimo aggiornamento.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Stato missione",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "L'icona dell'elenco missioni mostra lo stato più forte: completata per la Brigata, completata su questo personaggio, attiva su questo personaggio, completata da un alt tracciato, attiva su un alt tracciato, oppure non iniziata. Un segno rosso significa che vale anche un altro stato. Passa il mouse sull'icona per vedere quali. La stella dei preferiti sta al centro a destra.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Dialoghi missione",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "I dialoghi delle missioni non segnalano più un errore quando Catalog è disattivato.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Il Catalog su Forever ora elenca zone, missioni, oggetti, PNG e ricette di questo gioco. Alt Tracker registra i tuoi personaggi su Forever. Mitica+, Gran Banca e le altre colonne di Retail restano su Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Espansione attuale",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog carica solo l'espansione in cui ti trovi, così le schede si aprono più in fretta e usano meno memoria. Scegli un'espansione o Tutte in un filtro, oppure scrivi almeno due lettere in Ricerca oggetti, per caricare il resto. In questa zona elenca ancora ogni spedizione, incursione e Scorribanda della tua mappa.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Segnaposto sulla mappa",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins mette tesori, rari, venditori, glifi, festività, portali e gli altri tipi di pin di ogni espansione nel proprio pacchetto. Attiva o disattiva un pacchetto nella scheda Pins. I pacchetti delle espansioni che non usavi già partono spenti. I pin che hai salvato tu restano uguali. Trascina l'elenco degli spilli per sganciarlo e salvarne la posizione. Passa il mouse sull'elenco per riattivare Aggancia alle note di zona.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Pacchetti pin di Midnight",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins ora elenca solo i pacchetti di Midnight. Gli elenchi delle espansioni precedenti non sono inclusi. Importa una stringa pacchetto se vuoi ancora quei pin. I pin che hai salvato tu restano uguali.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Configura gli altri personaggi senza disconnetterti. Nelle impostazioni, scegli un ruolo o un personaggio in Applica a. Puoi anche impostare la priorità dei ruoli e vedere in anteprima gli elenchi dei personaggi.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Crea icone per note, segnaposto sulla mappa, sovrapposizioni e altro. Arrotonda, anima e colora separatamente lo sfondo, la cornice e l'icona. Collega più icone a un modello per aggiornarle insieme oppure usa una copia che puoi modificare separatamente. L'elenco delle immagini ora include le cartelle di icone organizzate.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Cerca",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Assegna Ricerca nei tasti di OneWoW per aprire la ricerca da qualsiasi schermata. I risultati mostrano prima il nome, poi cosa e e dove si trova, in gruppi. Un oggetto mostra se e collezionato e dove si trova una copia, inclusi alter, banche e posta. Un oggetto creato puo dire chi puo realizzarlo. La ricerca trova anche mascotte, giocattoli e trasmogrificazione, compresi quelli che non hai. Clicca un risultato per leggere la descrizione. Clicca l'interruttore, il cursore o il valore per cambiarlo. Alt-clic apre comunque la pagina. Digita il nome di un'impostazione, ad esempio Mostra addon disattivati, per trovare e cambiare quell'opzione. Digita mount per elencare le cavalcature, o un nome per trovare oggetti, PNG, missioni e impostazioni. La fascia sotto l'elenco mostra il risultato selezionato.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Stemma stagionale",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Tema - Icona può usare Stagionale. Scegli un set di feste US, EU o Asia, attiva o disattiva il calendario di gioco e scegli uno stemma di riserva per i giorni quieti. La Veglia d'Inverno può restare a dicembre, e Natale prende il 25 dicembre.",
    ["CMD_TOGGLE_ONEWOW"] = "Attiva/disattiva OneWoW",
    ["CMD_KEYWORD_HELP"] = "Apri l'aiuto sulle parole chiave di ricerca",
    ["CMD_OPEN_ALTTRACKER"] = "Apri AltTracker",
    ["CMD_OPEN_NOTES"] = "Apri Notes",
    ["CMD_OPEN_CATALOG"] = "Apri Catalog",
    ["CMD_OPEN_TRACKERS"] = "Apri Trackers",
    ["CMD_OPEN_BAGS"] = "Apri Bags",
    ["CMD_BAGS_EXPORT"] = "Esporta impostazioni Bags",
    ["CMD_OPEN_MAIL"] = "Apri Mail",
    ["CMD_OPEN_DD"] = "Apri Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "Deposito manuale",
    ["CMD_DEPOSIT_PAUSE"] = "Sospendi deposito",
    ["CMD_OPEN_QOL"] = "Apri QoL",
    ["CMD_OPEN_SL"] = "Apri Shopping List",
    ["CMD_SL_ADD"] = "Aggiungi oggetto all'elenco attivo",
    ["CMD_OPEN_DEVTOOLS"] = "Apri DevTools",
    ["CMD_BAG_BAR"] = "Mostra o nascondi la barra delle borse",
    ["CMD_COPY_TEXT"] = "Copia il testo sotto il cursore",

    ["RESET_UI_SECTION"] = "Finestra - Reimposta layout",
    ["RESET_UI_DESC"] = "Ripristina la finestra di OneWoW alla sua dimensione e posizione predefinite.",
    ["RESET_UI_BTN"] = "Ripristina finestra",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator è ora la fonte dei prezzi della casa d'aste nei tooltip di OneWoW. OneWoW ha disattivato le righe tooltip di Auctionator che si sovrapponevano. Scansiona la CA con Auctionator per aggiornare i prezzi. I pulsanti dello scanner CA completo di OneWoW sono nascosti mentre questa opzione è attiva.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW mostrerà una riga di prezzo TSM nei tooltip. Per evitare informazioni duplicate, apri TSM > Settings > Tooltip Settings e disattiva \"Enable TSM tooltips\", o cancella le singole righe tooltip TSM che non ti servono.",

    ["HOME_STATUS_ALL"] = "Attivato per tutti i personaggi",
    ["HOME_STATUS_SOME"] = "Attivato per alcuni personaggi",
    ["HOME_STATUS_NOTLOADED"] = "Attivato, ma non caricato. Caricalo in Gestisci funzioni.",
    ["HOME_STATUS_PENDING_DISABLE"] = "Attivato e caricato, ma non si caricherà al prossimo ricaricamento.",
    ["HOME_STATUS_NONE"] = "Disattivato per questo personaggio",
    ["HOME_MANAGE_POINTER"] = "Attiva o disattiva le funzioni in",
    ["HOME_MANAGE_LINK"] = "Gestisci funzioni",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Alcuni addon di OneWoW non sono aggiornati e non corrispondono alla versione %s del core. Scarica di nuovo la suite completa di OneWoW in modo che tutti gli addon siano alla stessa versione.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Non aggiornato: %s. Reinstalla la suite per portare tutti gli addon a %s.",
    ["HOME_REMOTE_UPDATE"] = "E disponibile una OneWoW piu recente (%s). Hai %s. Scaricala da onewow.net.",
    ["VERSION_CHECK_CHAT"] = "E disponibile una versione piu recente di OneWoW (%s). Scaricala da onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "Aggiornamento OneWoW disponibile",
    ["VERSION_CHECK_POPUP_BODY"] = "E disponibile una versione piu recente di OneWoW.\n\nHai: %s\nPiu recente: %s\n\nScarica la suite da onewow.net (CurseForge o lo zip del sito).",
    ["VERSION_CHECK_DONT_SHOW"] = "Non mostrare di nuovo per questa versione",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Scarica",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "Database zone",
    ["CAT_MOD_NPCDB"] = "Database PNG",
    ["CAT_MOD_ITEMDB"] = "Database oggetti",
    ["CAT_MOD_QUESTDB_CURRENT"] = "Database missioni",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Archivio missioni (CatDB)",
    ["CAT_MOD_TRADESKILLDB"] = "Database professioni",
    ["CAT_MOD_CATDB"] = "Dati del catalogo",
    ["CAT_MOD_ERA_CLASSIC"] = "World of Warcraft",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "The Burning Crusade",
    ["CAT_MOD_ERA_WOTLK"] = "Wrath of the Lich King",
    ["CAT_MOD_ERA_CATACLYSM"] = "Cataclysm",
    ["CAT_MOD_ERA_MOP"] = "Mists of Pandaria",
    ["CAT_MOD_ERA_WOD"] = "Warlords of Draenor",
    ["CAT_MOD_ERA_LEGION"] = "Legion",
    ["CAT_MOD_ERA_BFA"] = "Battle for Azeroth",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "Shadowlands",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "Dragonflight",
    ["CAT_MOD_ERA_TWW"] = "The War Within",
    ["CAT_MOD_ERA_MIDNIGHT"] = "Midnight",
    ["CAT_MOD_ERA_OTHER"] = "Altro",
    ["CAT_MOD_TOPIC_HUBS"] = "Citta e hub",
    ["CAT_MOD_TOPIC_ZONE"] = "Zone e spedizioni",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Scontri rimanenti",
    ["CAT_MOD_TOPIC_NPC"] = "PNG",
    ["CAT_MOD_TOPIC_QUEST"] = "Missioni",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Spilli mappa",

    ["HOME_UTILITIES"] = "Utilità",
    ["HOME_SPECIAL_THANKS"] = "Ringraziamenti speciali",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla, e tutti i beta tester",
    ["HUB_NAV_FAVS"] = "Pref.",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Scegli un preferito",
    ["SUBNAV_FAVORITE_TIP"] = "Clicca per aggiungere questa pagina ai Preferiti o rimuoverla. In modalità schede, trascina le pagine in Pref. per riordinarle.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Aggiungi nota",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Aggiungi info cavalcatura",
    ["UNIT_CTX_MATCH_MOUNT"] = "Abbina cavalcatura",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Aggiungi nota",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Modifica nota",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Aggiorna posizione",
    ["UNIT_CTX_ADD_WAYPIN"] = "Aggiungi OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "Aggiungi OneWay Pin qui",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "Apri PNG nel Catalogo",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes non è caricato.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts non è caricato.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "Il bersaglio non è un giocatore.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Una nota del giocatore esiste già: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Posizione aggiornata per %s (%.1f, %.1f) in %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "Impossibile determinare la posizione attuale.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s non è su una cavalcatura.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "Non hai %s nella tua collezione.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "Impossibile abbinare %s (forma di movimento).",
    ["UNIT_CTX_CANNOT_FLYING"] = "Impossibile cambiare cavalcatura in volo.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Cavalcatura abbinata: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Info cavalcatura aggiunta alla nota di %s.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Info cavalcatura già registrata per %s.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Nota creata con info cavalcatura per %s.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Forma di movimento: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Cavalcatura: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Fonte: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Stato: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "Impossibile identificare la cavalcatura di %s.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "Attiva/disattiva la finestra di OneWoW",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "Ricarica l'interfaccia",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Contrassegna oggetto come spazzatura",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Contrassegna oggetto come protetto",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Cerca",
    ["SEARCH_HINT_CHECK"] = "Clicca l'interruttore per cambiarlo. Alt-clic: mostra questa opzione.",
    ["SEARCH_HINT_OPEN"] = "Clic: apri.",
    ["SEARCH_HINT_MOUNT"] = "Clic: evoca.",
    ["SEARCH_HINT_CATALOG"] = "Clic: Catalog.",
    ["SEARCH_HINT_QUEST"] = "Clic: missione.",
    ["SEARCH_HINT_NPC"] = "Clic: PNG.",
    ["SEARCH_HINT_ZONE"] = "Clic: zona.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Clic: impresa.",
    ["SEARCH_HINT_USE"] = "Clic: usa.",
    ["SEARCH_HINT_TOYBOX"] = "Clic: giocattoli.",
    ["SEARCH_HINT_SPELL"] = "Clic: grimorio.",
    ["SEARCH_HINT_TITLE"] = "Clic: titolo.",
    ["SEARCH_HINT_BAGS"] = "Clic: sacche.",
    ["SEARCH_HINT_MAIL"] = "Clic: posta.",
    ["SEARCH_HINT_NOTE"] = "Clic: nota.",
    ["SEARCH_HINT_PIN"] = "Clic: segnaposto.",
    ["SEARCH_HINT_TRACKER"] = "Clic: tracciamento.",
    ["SEARCH_HINT_LIST"] = "Clic: lista della spesa.",
    ["SEARCH_HINT_CHARACTER"] = "Clic: personaggio.",
    ["SEARCH_HINT_HOUSING"] = "Clic: alloggio.",
    ["SEARCH_HINT_MOUNTS"] = "Clic: cavalcature.",
    ["SEARCH_HINT_PETS"] = "Clic: mascotte.",
    ["SEARCH_HINT_TRANSMOG"] = "Clic: aspetti.",
    ["SEARCH_HINT_STORAGE"] = "Clic: oggetti.",
    ["SEARCH_HINT_SLIDER"] = "Usa - e + per cambiarlo. Alt-clic: mostra questa opzione.",
    ["SEARCH_HINT_DROPDOWN"] = "Clicca il valore per cambiarlo. Alt-clic: mostra questa opzione.",
    ["SEARCH_KNOWN"] = "Conosciuto",
    ["SEARCH_NOT_KNOWN"] = "Non conosciuto",
    ["SEARCH_ALT_COLLECTED"] = "Collezionato su alt",
    ["SEARCH_DRAG"] = "Trascina per spostare.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Clic destro per scegliere quando la barra resta visibile.",
    ["SEARCH_IDLE_SHOW"] = "Mostra sempre",
    ["SEARCH_IDLE_DIM"] = "Inattivo - Attenua",
    ["SEARCH_IDLE_HIDE"] = "Inattivo - Nascondi",
    ["SEARCH_IDLE_PRESS"] = "Premi %s per mostrare",
    ["SEARCH_IDLE_PRESS_TWO"] = "Premi %s o %s per mostrare",
    ["SEARCH_IDLE_UNBOUND"] = "Imposta un tasto in %s per mostrare",
    ["SEARCH_LINE_PLACE"] = "Luogo",
    ["SEARCH_LINE_BOSS"] = "Boss",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Impresa",
    ["SEARCH_LINE_TOY"] = "Giocattolo",
    ["SEARCH_LINE_PET"] = "Mascotte",
    ["SEARCH_LINE_SPELL"] = "Incantesimo",
    ["SEARCH_LINE_TITLE"] = "Titolo",
    ["SEARCH_LINE_BAG"] = "Borse: %d",
    ["SEARCH_LINE_BANK"] = "Banca: %d",
    ["SEARCH_LINE_WARBAND"] = "Banca della banda di guerra: %d",
    ["SEARCH_LINE_NOTE"] = "Nota",
    ["SEARCH_LINE_PIN"] = "Segnaposto",
    ["SEARCH_LINE_TRACKER"] = "Tracciamento",
    ["SEARCH_LINE_LIST"] = "Lista della spesa",
    ["SEARCH_LINE_CHARACTER"] = "Personaggio",
    ["SEARCH_LINE_RECIPE"] = "Ricetta",
    ["SEARCH_LINE_HOUSING"] = "Alloggio",
    ["SEARCH_LINE_MAIL"] = "Posta",
    ["SEARCH_LINE_GOLD"] = "Oro",
    ["SEARCH_LINE_VENDOR"] = "Venditore: %s",
    ["SEARCH_LINE_ZONE"] = "Zona: %s",
    ["SEARCH_LINE_COST"] = "Costo: %s",
    ["SEARCH_LINE_ILVL"] = "Livello oggetto %d",
    ["SEARCH_LINE_COUNT"] = "Ne hai %d",
    ["SEARCH_LINE_NPC"] = "PNG",
    ["SEARCH_LINE_QUEST"] = "Missione",
    ["SEARCH_LINE_TRANSMOG"] = "Aspetti",
    ["SEARCH_LINE_STORAGE"] = "Deposito",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Puo essere creato da %s",
    ["SEARCH_STATE_ON"] = "Sì",
    ["SEARCH_STATE_OFF"] = "No",
    ["SEARCH_FILTER"] = "Filtro",
    ["SEARCH_FILTER_SHOW"] = "Mostra risultati per",
    ["SEARCH_FILTER_OPTIONS"] = "Opzioni di OneWoW",
    ["SEARCH_FILTER_NPC"] = "PNG",
    ["SEARCH_FILTER_LOCATION"] = "Luoghi",
    ["SEARCH_FILTER_ITEM"] = "Oggetti",
    ["SEARCH_FILTER_QUEST"] = "Missioni",
    ["SEARCH_FILTER_MOUNT"] = "Cavalcature",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Da collezione",
    ["SEARCH_FILTER_SPELL"] = "Incantesimi",
    ["SEARCH_FILTER_SAVED"] = "Note e liste",
    ["SEARCH_FILTER_ONLY"] = "Mostra solo",
    ["SEARCH_FILTER_ALL"] = "Tutto",
    ["SEARCH_FILTER_OWNED"] = "Cio che ho",
    ["SEARCH_FILTER_MISSING"] = "Cio che non ho",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Una scorciatoia è un nome breve per una ricerca. Digita #name per una parola chiave tua, o SAVED(Name) per un'espressione salvata, in qualsiasi ricerca di OneWoW. Le categorie delle borse sono elencate qui per vederne i nomi. Modificale in Borse.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "Eliminare la parola chiave personalizzata #%s?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "Eliminare l'espressione salvata %s?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Tutti i tipi",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Filtra per nome o espressione",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Parola chiave personalizzata",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Espressione salvata",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Controlla riferimenti non validi",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Parola chiave personalizzata",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Espressione salvata",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Categoria borse",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Seleziona una scorciatoia da modificare",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Espressione",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Inserisci parola chiave...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Scegli una parola chiave integrata da inserire nella posizione del cursore nell'espressione. Gli alias servono per la ricerca; viene sempre inserito il nome principale.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Lettere, numeri, underscore",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Usato da",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Nessun riferimento per ora.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d altri",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d riferimento/i:",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "Apri nelle Borse",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Borse non disponibile. Abilitalo in Gestisci funzioni.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Nessuna scorciatoia corrisponde a questo filtro.",
    ["CATALOG_WRITE_PROCEED"] = "Salva comunque",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Elimina comunque",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Rinomina comunque",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Usa questo nome",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Eliminare \"%1$s\" comprometterà %2$d riferimento/i:",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "Il nome \"%1$s\" è ancora in uso come nome precedente. Riprenderlo cambia silenziosamente il significato di %2$d riferimento/i:",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Rinominare elimina il nome precedente più vecchio \"%1$s\" per fare spazio, e %2$d riferimento/i lo usano ancora:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Eliminare \"%s\" non compromette nulla al momento.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Riprendere il nome \"%s\" non cambia nulla al momento.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Eliminare il nome precedente \"%s\" non compromette nulla al momento.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Se la nuova voce viene eliminata in seguito, questo nome non risolverà più nulla: il vecchio reindirizzamento non torna.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "Non compromesso ora, ma salvato in stati a cui puoi tornare:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Non cambia nulla finché uno di questi non viene caricato: allora il testo sopra torna senza nulla dietro.",
    ["CATALOG_WRITE_MORE"] = "... e altri %d",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d altro/i addon non caricato/i, quindi questo elenco potrebbe essere incompleto: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Parole chiave",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Espressioni",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Categorie borse",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "Risponde anche a %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Controlla riferimenti",
    ["CATALOG_LINT_TITLE"] = "Controllo riferimenti",
    ["CATALOG_LINT_CLEAN"] = "Tutti i riferimenti si risolvono e non sembra esserci altro di sbagliato.",
    ["CATALOG_LINT_HEADER"] = "%d riferimento/i da controllare:",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Altri problemi rilevati:",
    ["CATALOG_LINT_INCOMPLETE"] = "%1$d addon non caricato/i, quindi il risultato è incompleto: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "voce inesistente: errore di battitura, o è stata eliminata",
    ["CATALOG_LINT_STATUS_FORMER"] = "si risolve tramite un nome precedente",
    ["CATALOG_LINT_STATUS_EMPTY"] = "la voce esiste ma non contiene alcuna regola",
    ["CATALOG_PRUNE_BUTTON"] = "Rimuovi nomi precedenti",
    ["CATALOG_PRUNE_TITLE"] = "Rimuovi nomi precedenti",
    ["CATALOG_PRUNE_NONE"] = "Ogni nome precedente è ancora referenziato da qualcosa. Niente da rimuovere.",
    ["CATALOG_PRUNE_BLOCKED"] = "Impossibile controllare in sicurezza: questi possiedono espressioni ma non sono caricati - %s. Caricali, oppure usa /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "%d nome/i precedente/i non è referenziato da nulla e può essere rimosso:",
    ["CATALOG_PRUNE_TAIL"] = "Un nome precedente esiste solo perché il testo più vecchio continui a risolversi. Rimuoverne uno libera uno slot sulla voce; tutto ciò che verrà scritto dopo con quel nome smetterà di corrispondere.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - nome precedente di %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Rimuovi",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Avviso oggetto",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Tutti!",
    ["STATUSCARD_NOTES_HERE"] = "Note qui",
    ["STATUSCARD_SOURCE_EMPTY"] = "Niente qui",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Clicca per aprire %s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d altri oggetti",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Cassa disponibile",
    ["STATUSCARD_NO_GUILD"] = "Nessuna gilda",
    ["STATUSCARD_NO_COLLECTIONS"] = "Nessun oggetto da collezione per questo luogo",
    ["STATUSCARD_RARES_FORMAT"] = "%d rari",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d raccolti",
    ["STATUSCARD_MISSING_FORMAT"] = "%d mancanti",
    ["STATUSCARD_TMOGS_FORMAT"] = "Trasmogrificazione: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Cavalcature: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Mascotte: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Giocattoli: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Ricette: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Abitazione: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Missioni: %d/%d",
    ["STATUSCARD_CITY"] = "Città",
    ["STATUSCARD_INSTANCE"] = "ISTANZA",
    ["STATUSCARD_CLICK_CHARACTER"] = "Clicca per aprire la scheda personaggio",
    ["STATUSCARD_CLICK_CATALOG"] = "Clicca per aprire questa zona nel Catalogo",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Catalogo zone non caricato",
    ["CATALOG_NOT_ENABLED"] = "Catalogo non attivato",
    ["CATALOG_NOT_LOADED"] = "Dati del catalogo non caricati",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Clic destro per caricare ora",
    ["STATUSCARD_ZONE_NOTES"] = "NOTE DI ZONA",
    ["STATUSCARD_ZONE_TODOS"] = "Compiti:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Aggiungi nota",
    ["STATUSCARD_NO_ZONE_NOTES"] = "Nessuna nota di zona per quest'area",
    ["STATUSCARD_NO_NOTES"] = "Nessuna nota",
    ["STATUSCARD_AFK_TIME"] = "AFK: %s",
    ["STATUSCARD_ALERTS"] = "AVVISI",
    ["STATUSCARD_NO_ALERTS"] = "Nessun avviso al momento",
    ["STATUSCARD_MAIL_WAITING"] = "Posta in attesa",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d aste in scadenza",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d aste scadute",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Oro d'asta in attesa: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Posta in attesa su %d alt",
    ["STATUSCARD_NO_MAIL"] = "Nessuna posta non letta",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Durabilita equipaggiata: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "La durabilita e bassa (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Reset settimanale",
    ["STATUSCARD_DAILY_RESET"] = "Reset giornaliero",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Non ancora accettata",
    ["STATUSCARD_RESTED"] = "PE riposato",
    ["STATUSCARD_FULLY_RESTED"] = "Completamente riposato",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "I mercanti riparano, non solo vendono.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Associa la Pietra del ritrovo a una locanda che usi spesso.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "La posta resta nella cassetta per 30 giorni.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "Le borse si riempiono - metti l'equipaggiamento inutilizzato in banca.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "Predefinito di WoW",
    ["GUI_EDIT_BOX"] = "Casella di testo",
    ["GUI_TOGGLE_ON"] = "Attivo",
    ["GUI_TOGGLE_OFF"] = "Disattivo",
    ["KW_CAT_GRAMMAR"] = "Sintassi e operatori",
    ["KW_CAT_BIND"] = "Vincolo",
    ["KW_CAT_GEAR"] = "Equipaggiamento",
    ["KW_CAT_WEAPON"] = "Armi",
    ["KW_CAT_SLOT"] = "Scomparto equipaggiamento",
    ["KW_CAT_CLASS"] = "Classe / specializzazione",
    ["KW_CAT_STAT"] = "Statistiche",
    ["KW_CAT_SOCKET"] = "Incavi / gemme",
    ["KW_CAT_CONSUM"] = "Consumabili",
    ["KW_CAT_PROF"] = "Professioni / ricette",
    ["KW_CAT_COLLECT"] = "Collezionabili (giocattoli / cavalcature / mascotte)",
    ["KW_CAT_TRANSMOG"] = "Trasmogrificazione / Catalizzatore",
    ["KW_CAT_UPGRADE"] = "Potenziamenti",
    ["KW_CAT_STATE"] = "Stato dell'oggetto",
    ["KW_CAT_CONTEXT"] = "Contesto dell'oggetto",
    ["KW_HELP_WINDOW_TITLE"] = "Parole chiave e sintassi di ricerca",
    ["KW_HELP_FOOTER"] = "Fai clic su una parola chiave per inserirla nel campo di ricerca. Combinala con & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Filtra le parole chiave (es. mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Guida alla ricerca",
    ["KW_HELP_BUTTON_DESC"] = "Cerca per nome oggetto o #keywords. Combina con & | ! (or and / or / not). id= è l'ID oggetto; un numero da solo corrisponde all'ilvl. Fai clic per le tessere delle parole chiave.",
    ["KW_HELP_SEARCH_DESC"] = "Cerca per nome oggetto o #keywords. Combina con & | ! (or and / or / not). id= è l'ID oggetto; un numero da solo corrisponde all'ilvl. Il pulsante ? apre le tessere delle parole chiave.",
    ["KW_GRAMMAR_AND"] = "Entrambe le condizioni devono corrispondere (predefinito).",
    ["KW_GRAMMAR_OR"] = "Una delle due condizioni può corrispondere.",
    ["KW_GRAMMAR_NOT"] = "Nega una condizione.",
    ["KW_GRAMMAR_GROUP"] = "Usa le parentesi per raggruppare i termini.",
    ["KW_GRAMMAR_RARE"] = "Corrisponde a tutti gli oggetti di qualità rara.",
    ["KW_GRAMMAR_BOUND"] = "Corrisponde a oggetti vincolati O vincolati alla Brigata.",
    ["KW_GRAMMAR_MIX"] = "Esempio che mescola OR e AND.",
    ["KW_GRAMMAR_ILVL"] = "Confronti e intervalli di proprietà numeriche.",
    ["KW_GRAMMAR_PRICE"] = "Valori in oro, argento e rame: 50g, 10s 5c o rame grezzo.",
    ["KW_GRAMMAR_NAME"] = "Corrispondenza 'contiene' sul nome dell'oggetto (il testo semplice fa lo stesso).",
    ["KW_GRAMMAR_COMPLEX"] = "Esempio complesso: oggetti epici di ilvl 600 o più che non sono vincolati.",
    ["VERSION_NEARBY_LINE"] = "Vicino: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "gruppo",
    ["VERSION_NEARBY_RAID"] = "incursione",
    ["VERSION_NEARBY_INSTANCE"] = "istanza",
    ["VERSION_NEARBY_GUILD"] = "gilda",
    ["VERSION_NEARBY_YELL"] = "portata dell'urlo",
    ["VERSION_NEARBY_WHISPER"] = "sussurro",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn rilevato - il rilevamento miglioramenti usa la modalità %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn non trovato - il rilevamento miglioramenti è passato al livello oggetto.",
    ["LOCALE_REPORT_TITLE"] = "Lingua di OneWoW",
    ["LOCALE_REPORT_NONE"] = "(nessuna)",
    ["LOCALE_REPORT_ACTIVE"] = "lingua attiva: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "supportate: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d chiavi [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "Nessuna collisione shared/scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d collisioni shared/scope:",
    ["LOCALE_REPORT_DEFINES"] = "%s definisce la chiave shared %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Lingue sconosciute (non in SUPPORTED): ",
    ["FONT_FACE_ACTIONMAN"] = "Action Man",
    ["FONT_FACE_ADVENTURE"] = "Adventure",
    ["FONT_FACE_ATKINSON"] = "Atkinson Hyperlegible",
    ["FONT_FACE_BAZOOKA"] = "Bazooka",
    ["FONT_FACE_BLACKCHANCERY"] = "Black Chancery",
    ["FONT_FACE_CELESTIA"] = "Celestia Medium Redux",
    ["FONT_FACE_CONTINUUM"] = "Continuum Medium",
    ["FONT_FACE_DEJAVUSANS"] = "DejaVu Sans",
    ["FONT_FACE_DEJAVUSERIF"] = "DejaVu Serif",
    ["FONT_FACE_DIABLOHEAVY"] = "Diablo Heavy",
    ["FONT_FACE_DIEDIDIE"] = "DieDieDie",
    ["FONT_FACE_DORISPP"] = "DorisPP",
    ["FONT_FACE_EXPRESSWAY"] = "Expressway",
    ["FONT_FACE_FITZGERALD"] = "Fitzgerald",
    ["FONT_FACE_GENTIUMPLUS"] = "Gentium Plus",
    ["FONT_FACE_HACK"] = "Hack",
    ["FONT_FACE_HOMESPUN"] = "Homespun",
    ["FONT_FACE_HOOKEDUP"] = "All Hooked Up",
    ["FONT_FACE_LATO"] = "Lato",
    ["FONT_FACE_LIBERATIONMONO"] = "Liberation Mono",
    ["FONT_FACE_LIBERATIONSANS"] = "Liberation Sans",
    ["FONT_FACE_LIBERATIONSERIF"] = "Liberation Serif",
    ["FONT_FACE_POPPINSSEMIBOLD"] = "Poppins SemiBold",
    ["FONT_FACE_PTSANS"] = "PT Sans Narrow",
    ["FONT_FACE_ROBOTOCONDENSED"] = "Roboto Condensed Bold",
    ["FONT_FACE_SFATARIAN"] = "SF Atarian System",
    ["FONT_FACE_SFCOVINGTON"] = "SF Covington",
    ["FONT_FACE_SFMOVIEPOSTER"] = "SF Movie Poster",
    ["FONT_FACE_SFWONDERCOMIC"] = "SF Wonder Comic",
    ["FONT_FACE_SWFIT"] = "SWF!T",
    ["FONT_FACE_TEXGYRE"] = "TeX Gyre Adventor",
    ["FONT_FACE_TEXGYREBOLD"] = "TeX Gyre Adventor Bold",
    ["FONT_FACE_WENQUANYI"] = "WenQuanYi Zen Hei",
    ["FONT_FACE_YELLOWJACKET"] = "Yellowjacket",
    -- Locale-ui: keyword help, load banner, and debug slash chat.
    -- Machine-drafted.
    ["KW_HELP_ALIASES"] = "Alias: %s",
    ["KW_HELP_CLICK_INSERT"] = "Fai clic per inserirlo nel campo di ricerca.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00caricato|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " dump - registrazione %s, %d evento/i",
    ["TRACE_DUMP_EMPTY"] = "  (nessun evento - /1wtrace on, poi /reload per catturare l'avvio)",
    ["TRACE_ENABLED"] = ": |cFF00FF00attivato|r. /reload per catturare l'avvio, poi /1wtrace dump",
    ["TRACE_DISABLED"] = ": disattivato. /1wtrace dump funziona ancora.",
    ["TRACE_CLEARED"] = ": anello svuotato.",
    ["TRACE_USAGE"] = ": uso: /1wtrace on | off | clear | dump  (registrazione %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (nessun dato tooltip)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d righe",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Debug tooltip ===",
    ["PE_DEBUG_ITEM"] = ": itemID=%s bag=%s slot=%s",
    ["PE_DEBUG_HYPERLINK"] = ": hyperlink=%s",
    ["PE_DEBUG_SEASON_LABEL"] = ": currentSeasonLabel=%q",
    ["PE_DEBUG_MPLUS"] = ": M+ display=%s milestone=%s reward=%s uiDisplay=%s global=%s expansionOrdinal=%s",
    ["PE_DEBUG_SEASONINFO"] = ": SeasonInfo displayUID=%s displayExp=%s LE_CURRENT=%s itemExpansion=%s",
    ["PE_DEBUG_TT_TEXT"] = ": GetTooltipText len=%d text=%q",
    ["PE_DEBUG_TT_HYPERLINK"] = ": GetTooltipTextByHyperlink len=%d text=%q",
    ["PE_DEBUG_PROPS_EXP"] = ": props.expansionID=%s isEquipment=%s",
    ["PE_DEBUG_USABLE"] = ": IsUsableItem=%s props.isUsable=%s",
    ["PE_DEBUG_USABILITY"] = ": needsFallback=%s directUse=%s combine=%s combineReady=%s teachable=%s learnable=%s isRecipe=%s unmetReqs=%s canClassEquip=%s",
    ["PE_DEBUG_REAGENT"] = ":   reagent %d: %s=%s owned=%d required=%d",
    ["PE_DEBUG_SEASON_PROPS"] = ": props.isCurrentSeason=%s resolved=%s tooltipMissing=%s",
    ["PE_DEBUG_MIDNIGHT_PROPS"] = ": props.isMidnightS1=%s isMidnightS2=%s namedResolved=%s",
    ["PE_DEBUG_MIDNIGHT_LABELS"] = ": midnightS1Label=%q mention=%s midnightS2Label=%q mention=%s",
    ["PE_DEBUG_SEASON_MENTION"] = ": CheckSeasonTooltipMention=%s",
    ["PE_DEBUG_CLASSES"] = ": eligibleClasses={%s} isGearToken=%s playerClass=%s #myclass=%s",
    ["PE_DEBUG_NEED_TARGET"] = ": passa il mouse su uno slot borsa / oggetto del tooltip, raccogli un oggetto o passa itemID / link oggetto",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (fresco)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (cache)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (fresco)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (cache)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d fonte/i, %d espressione/i visibile/i:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00non caricati, quindi mancano le loro fonti:|r %s",
    ["SC_PRUNE_DONE"] = "%d nome/i precedente/i rimosso/i:",
    ["SC_PRUNE_DRY"] = "%d nome/i precedente/i verrebbero rimossi:",
    ["SC_PRUNE_APPLY_HINT"] = "esegui |cFFFFFFFF/1wsc prune apply|r per rimuoverli.",
    ["SC_USAGE"] = "uso:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - elenca riferimenti rotti, obsoleti e senza regola",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - elenca gli archivi registrati e quante espressioni vede ciascuno",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - mostra quali nomi precedenti non sono più referenziati",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - rimuovili davvero",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - ignora il blocco degli addon non caricati",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333Pannello debug OneWoW:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "passa il mouse sul tooltip di una cassa/forziere, o passa itemID (es. /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Debug lista punch ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "nessun CACHE_ENTRIES per questo itemID",
    ["PUNCH_DEBUG_GROUP"] = "group=%s mode=%s",
    ["PUNCH_DEBUG_MISSING_GROUP"] = "missing CONTENT_GROUPS.%s",
    ["PUNCH_DEBUG_RAW"] = "rawContents=%d - per-item:",
    ["PUNCH_DEBUG_STATUS_COLLECTED"] = "status collected=%s",
    ["PUNCH_DEBUG_STATUS_NA"] = "status=notApplicable",
    ["PUNCH_DEBUG_STATUS_NIL"] = "status=nil",
    ["PUNCH_DEBUG_ROW"] = "  [%d] %d %q flag=%s allowed=%s %s",
    ["PUNCH_DEBUG_FILTER"] = "filter: allowed=%d denied=%d filtered=%s",
    ["PUNCH_DEBUG_COLLECTION"] = "collection among raw: collected=%d missing=%d noStatus=%d",
    ["PUNCH_DEBUG_NO_SUMMARY"] = "GetPunchListSummary result=nil",
    ["PUNCH_DEBUG_SUMMARY"] = "summary cacheName=%q missingCount=%d",
    ["PUNCH_DEBUG_MISSING_ROW"] = "  missing[%d] %d %q quality=%s",
    ["PUNCH_DEBUG_EMPTY"] = "(niente mancante >> il tooltip mostra Tutto raccolto)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Tutte le modifiche",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "Questo è un aggiornamento importante. Ogni finestra è stata riscritta, il codice è stato ottimizzato, ogni addon funziona solo con Core e ogni addon si carica su Retail e WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "Cerca trova oggetti, PNG, missioni, cavalcature, mascotte, aspetti e impostazioni. I risultati oggetto mostrano se lo possiedi e dove è conservata una copia. Clicca un risultato impostazione per cambiarla.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Crea icone per note, pin, Bags, Mail e il resto della suite. Salva un disegno e riusalo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "Dal personaggio che stai giocando, applica le scelte delle funzioni a ogni personaggio, a un ruolo o a un solo alt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Riscrittura",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates e minimappa",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates è tornato. Clicca un'icona raccolta della minimappa per aprire quell'addon, e clicca di nuovo per chiuderlo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools è stato riscritto e ottimizzato. Si carica su Retail e Forever, e può funzionare con OneWoW disattivato.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Oggetti, posta e aste",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Borse e banche salvate si aprono in Bags Explorer. Mail a un alt mostra In transito. Le scansioni d'asta aspettano l'elenco completo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer apre le borse o la banca di un alt salvato. Banca personale, della Brigata e di gilda condividono una sola finestra Banca.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Spedizioni",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail e Shopping List condividono le stesse spedizioni rapide e avanzate.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Creazione e banche",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Creazione mostra quanto possiedi, quanto ti serve e quanto ti manca ancora. La banca personale conta in ciò che possiedi.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Oro e oggetti",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "Le regole sull'oro possono depositare, prelevare o entrambi, con un'anteprima. Gli elenchi oggetti sono divisi in vincolati alla Brigata, da tenere e da depositare.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Filtri e pin",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Un tracker può nascondere sezioni per fazione, professione o calendario. Fissa, modifica o aggiungi ai preferiti dalla riga.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Pin e note",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Cerca in OneWay Pins, aggancia l'elenco pin a una nota di zona e modifica una nota fissata dal pin.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "Questo è un aggiornamento importante.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Ogni finestra di OneWoW è stata riscritta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Ogni addon funziona solo con Core. Non serve più l'intera suite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "Il codice di ogni addon è stato ottimizzato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Ogni addon si carica su Retail e su WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "In questa versione sono arrivate molte nuove funzioni. Le note sotto elencano ogni modifica.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Finestre addon, righe elenco e barre usano i pannelli arrotondati condivisi di OneWoW. I riquadri quadrati delle cornici private non ci sono più.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "Le pagine dell'hub condividono un solo margine dal bordo della finestra. Riepilogo, Impostazioni e le pagine divise iniziano nello stesso punto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "Il grande stemma di Principale è quello scelto in Tema - Icona. Cambiare quella scelta aggiorna Principale.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Le schede addon di Principale usano le immagini delle funzioni. Il pulsante per cancellare la ricerca usa l'immagine di cancellazione della finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Novità elenca a sinistra ogni addon installato. Quell'addon mostra le note R7 e ogni modifica di questa versione. Aggiornare un addon lo riapre, su quell'addon. Ogni addon mostra la propria versione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "Principale mostra la versione propria di ogni addon. Gli addon non devono più corrispondere tra loro, e una versione diversa non compare più sotto Richiede attenzione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Ogni scheda addon su Principale elenca i comandi di quell'addon. Descrizione, comandi e versione non si sovrappongono più.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Chiudi, Impostazioni, Preferito e le altre immagini della finestra tornano visibili dopo il riordino delle cartelle icone.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Le icone di sovrapposizione, collezione di Principale e avviso oggetto che usavano ancora le vecchie immagini oro-tonde ora usano il set sostitutivo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "Cerca trova più impostazioni, inclusa Mostra addon disattivati sul Raccoglitore di pulsanti della minimappa. Digita il nome dell'opzione e cambiala dal risultato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "La ricerca dell'hub trova PNG, oggetti, missioni, ricette, mascotte, giocattoli, cavalcature e aspetti di Catalog, anche quelli che non hai. I risultati oggetto mostrano lo stato di collezione e dove è conservata una copia su questo personaggio, un alt, una banca, la posta o la Banca della Brigata. Un oggetto creato o una ricetta può indicare chi può realizzarlo, ad esempio Valmark - Sarto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "La ricerca dell'hub e la barra di ricerca fluttuante mostrano prima il nome del risultato, poi cosa è e dove si trova. I risultati sono raggruppati, con una fascia di dettaglio sotto l'elenco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Clicca un risultato di ricerca per leggere la descrizione. Clicca l'interruttore, il cursore o il valore su quella riga per cambiarlo. Alt-clic apre comunque quella pagina.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "Cerca trova opzioni di Visualizzazione, funzioni di descrizione e sovrapposizione, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List e altre impostazioni QoL, e molte di queste si possono cambiare dal risultato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "La barra di ricerca fluttuante parte visibile in alto al centro dello schermo. Trascinala per spostarla, o fai clic destro sullo stemma per attenuarla o nasconderla.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "I risultati delle impostazioni usano l'immagine sostitutiva degli ingranaggi oro-tondi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "I Preferiti non occupano più una riga a parte. Scegli Preferiti nel primo menu, poi scegli una pagina nel secondo. In modalità schede, apri Pref. dopo Impostazioni. Trascina lì le pagine per riordinarle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "Il menu clic destro del pulsante minimappa di OneWoW resta sullo schermo, anche vicino a un angolo. Lo stesso vale per i menu delle intestazioni di tabella e i sottomenu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "Navigazione in Visualizzazione cambia la parte alta della finestra tra menu e schede. Le schede condividono la larghezza di ogni riga. La scelta viene ricordata.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "Il menu delle sezioni elenca solo gli addon caricati. I Preferiti di un addon non caricato restano salvati e ricompaiono quando si carica.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "I menu clic destro usano lo stesso popup a tema del resto di OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "Le impostazioni che attivano o disattivano qualcosa usano ora lo stesso interruttore Attivo / Disattivo. Filtri e scelte di elenco restano caselle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "In Gestisci funzioni, usa Applica a da qualsiasi personaggio per impostare i predefiniti per tutti i personaggi, un ruolo o un solo alt. Le modifiche offline hanno effetto all'accesso. Ripristina impostazioni ereditate riporta un personaggio o un ruolo alle scelte ereditate.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "In Ruoli e alt, metti i ruoli in ordine di priorità e vedi in anteprima gli Elenchi dei personaggi. Scegli colori di classe, reame, livello e grado di gilda. I membri di gilda possono comparire in Mail senza diventare bersagli delle tue impostazioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "I cursori seguono ora i trascinamenti a sinistra e a destra e si agganciano ai propri incrementi. Muovere il mouse su o giù non fa più saltare il valore.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Impostazioni elenca le pagine a sinistra. La pagina che scegli si apre a destra. Notes, AltTracker, Catalog e Trackers compaiono lì quando sono installati.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "L'elenco impostazioni a sinistra è un quarto più stretto, così la pagina accanto ha più spazio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "La dimensione del carattere ora va in entrambe le direzioni. Pulsanti, menu, interruttori, campi di ricerca, importi in oro, intestazioni e righe elenco crescono e si riducono con essa, e l'etichetta Cerca resta dentro il campo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Gli elenchi di Catalog, Notes, Impostazioni e QoL condividono una sola riga. L'icona sta nello stesso punto. Ricerca oggetti, Notes e la maggior parte di quegli elenchi sono su due righe. Le missioni sono su tre. Le opzioni dei punti di passaggio sono in Impostazioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "Le righe di avanzamento per incursioni e Gran Banca si aprono di nuovo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "Pannelli, schede, avvisi e ricerca non hanno più una barra di colore a sinistra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "La dimensione del carattere si trascina senza ricostruire la pagina. La nuova dimensione si applica quando rilasci il cursore, e va da -10 a +32. Lo zero resta segnato sulla traccia.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "In Visualizzazione, Lingua, Navigazione e Pulsante minimappa si impilano accanto a Tema. Carattere e Valuta stanno affiancati, con Ripristina finestra lungo il fondo. Intestazioni e descrizioni si allineano a sinistra, e i menu mostrano la selezione senza una seconda etichetta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Gli interruttori di visualizzazione del valore si muovono quando li clicchi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Coreano, Cinese e Russo mostrano i propri nomi nell'elenco delle lingue.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Cambiare lingua mostra le lettere di quella lingua in pannelli, menu, pulsanti e ricerca. Un carattere che non include quelle lettere ripiega su uno che le include.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "Le ombre morbide seguono gli angoli arrotondati di finestre, menu e pannelli mentre si ridimensionano.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "Visualizzazione ha un interruttore Ombre sotto Tema - Colore. Disattivarlo toglie l'ombra da finestre, menu, pannelli e cursori.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "I menu usano la stessa freccia di Indietro e Avanti, più piccola e rivolta in basso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "Il filtro della ricerca dell'hub usa quella stessa freccia, e il suo elenco filtri si apre nel menu condiviso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "I pannelli Ruoli e alt crescono con il testo, e quel testo usa l'intera larghezza di ogni pannello.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Ruoli e alt ti chiede di installare o attivare AltTracker. Attiva accende anche gli addon dati di AltTracker. Ruoli e Personaggi restano spenti finché non è in esecuzione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Personaggi e ruoli sono elencati ciascuno su due colonne. Un ruolo mostra i personaggi assegnati.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "La maniglia di ridimensionamento della finestra segue l'angolo tondo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "Le schede Preferiti usano gli stessi pulsanti del resto dell'hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts spiega cosa digitare, e il suo elenco e l'editor usano i pannelli condivisi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "Le pagine Impostazioni iniziano nello stesso punto. Profili usa quegli stessi pannelli per i profili impostazioni e il backup del personaggio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Gestisci funzioni usa quegli stessi pannelli. Ogni funzione tiene icona, nome, descrizione e interruttore. I suoi sotto-addon stanno in piccole bolle, tre per riga, in colonne pari. Gli addon autonomi stanno due per riga. Mentre un'espansione è attiva, la sua scheda ha una freccia che apre gli interruttori degli argomenti. Passare il mouse su una funzione o un sotto-addon mostra cosa fa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Aprire Gestisci funzioni non blocca più il gioco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Applica e ricarica usa il ricaricamento attuale. Ricarica ora, e il tasto Riavvio IU, ricaricano l'interfaccia.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "La casella di ricerca dell'hub, il menu minimappa, le schede di stato e gli avvisi usano i pannelli condivisi. Il pannello Prova interfaccia può mostrare un avviso e un avviso di istanza.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "I popup mostrano 1W invece di OneWoW quando la dimensione del carattere è +4 o superiore.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Le finestre di conferma mettono il titolo nella barra del titolo, ed Elimina usa il pulsante di pericolo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "I popup si possono trascinare dalla barra del titolo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "La barra di scorrimento sta accanto ai pannelli invece che sul bordo della finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "Le barre del titolo delle finestre mostrano l'icona e il nome OneWoW a sinistra, il nome della pagina al centro e Chiudi a destra. Le finestre strette accorciano il nome in 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "Lo stemma della barra del titolo è un po' più grande. Una barra del titolo sottile tiene lo stemma più piccolo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Chiudi su quelle barre del titolo usa una X. L'icona nera di OneWoW usa lo stemma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Tema - Icona è un menu: Neutrale, Orda 1 e 2, Alleanza 1 e 2, Argento 1 e 2, Nero 1 e 2 e Stagionale.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "Stagionale ti lascia scegliere le feste US, EU o Asia, attivare o disattivare il calendario di gioco e scegliere uno stemma di riserva da quello stesso elenco. La Veglia d'Inverno può restare visibile per tutto dicembre, e Natale prende il 25 dicembre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "Il pulsante filtro della ricerca usa l'immagine del filtro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Un preferito che attivi usa la stella piena, colorata con il risalto del tema. Uno spento usa la stella vuota e resta attenuato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "Le barre del titolo stanno in cima alla finestra, sulla finestra principale e sui dialoghi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "Le pagine tengono la stessa larghezza quando è visibile una barra di scorrimento. La barra sta sul bordo destro, e la pagina arriva più vicino al fondo della finestra. Gli elenchi lunghi fanno lo stesso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "I pannelli Impostazioni lasciano ora spazio uguale su entrambi i lati, incluse tutte e tre le schede di Direct Deposit. Le impostazioni di Catalog e Trackers si adattano alla finestra mentre la ridimensioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Una piccola freccia in basso rimbalza in fondo alla barra di scorrimento quando c'è altro da vedere. Resta nello stesso punto se nascondi la barra e scompare quando arrivi in fondo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "La ricerca dell'hub sta nella barra del titolo della finestra principale, a sinistra di Indietro e Avanti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Indietro e Avanti usano le nuove frecce. Seguono il tema come fa Chiudi, e un pulsante che non puoi usare resta attenuato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Una barra del titolo sottile rimpicciolisce Indietro, Avanti e il pulsante di compressione di una nota fissata insieme a Chiudi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "In modalità Sottile, lo sfondo della barra del titolo segue ora gli angoli arrotondati della finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Imposta la barra del titolo su Nessuno e usa il menu accanto allo stemma per i pulsanti nascosti. Clic destro sullo stemma per cambiare la barra del titolo o chiudere la finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "I risultati di ricerca si aprono sulla barra in cui hai digitato. La barra fluttuante tiene con sé il proprio elenco, e la barra dell'hub tiene il suo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Cliccare fuori da una barra di ricerca la cancella. Chiudere l'hub cancella anche la ricerca dell'hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "I risultati di ricerca per i collezionabili mostrano Collezionato o Non collezionato a destra. Una ricetta che un alt conosce mostra Collezionato su alt. I titoli mostrano Conosciuto o Non conosciuto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "La riga sotto un risultato di ricerca è cosa è, poi da dove arriva. Una cavalcatura dall'Emporio legge Cavalcatura - Emporio. Le decorazioni dell'Alloggio fanno lo stesso. Le righe fonte extra restano sulla descrizione al passaggio del mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "L'aiuto della ricerca usa l'icona del punto interrogativo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Aggiungi ai preferiti salva l'intero disegno, inclusi livelli, colori ed effetti. Dagli un nome e premi Invio. Lo ritrovi sotto Modelli predefiniti nell'elenco Preferiti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Scegli Personalizzata per le istruzioni sulle immagini. Il punto interrogativo apre la guida anche dopo che hai aggiunto immagini. Passa il mouse su una scelta di colore per vedere cosa fa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer si apre sul disegno attuale. Se non ne hai scelto uno, aprire il selettore e cliccare OK non aggiunge più un'icona. Usa predefinita ripristina l'immagine originale, oppure scegli Nessuna icona per un elenco che parte senza.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Personalizza le icone di note, pin mappa, overlay e scorciatoie di ricerca. Icon Designer resta su quegli elenchi creati dal giocatore, oltre a etichette borse, tracker, liste della spesa, spedizioni di posta e schede della banca.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Navigazione, Preferiti, schede addon di Principale e notifiche usano le icone standard. Navigazione in Visualizzazione ora passa solo tra schede e menu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Arrotonda, anima e colora separatamente lo sfondo, la cornice e l'icona. Scegli un colore personalizzato per ogni livello oppure usa Tema 1 o Tema 2 per seguire il tema.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Scegli Collega al modello per aggiornare ogni icona collegata quando cambi il modello. Scegli Usa una copia per tenere questa icona indipendente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Apri Opzioni speciali per cambiare le dimensioni dei pin o spostare una sovrapposizione su un oggetto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Modifica icone di sovrapposizione, indicatori di miglioria equipaggiamento e marcatori del cursore in Icon Designer. L'immagine esistente resta al suo posto finché non la cambi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "In Impostazioni, scegli uno stemma OneWoW. Nelle finestre Blizzard supportate, incluse le macro, usa Icon Designer per cercare e filtrare le icone di gioco. Blizzard salva una sola icona, non un disegno a livelli.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "L'elenco immagini include le cartelle icone organizzate, come Lettere, Numeri e Stemmi. Stemmi mostra ogni stemma, incluse le immagini US, EU, Asia, feste di WoW e altri stemmi. Bags & Items, Segnalini mappa, Icone missione e gli altri elenchi corrispondenti mostrano sia le immagini originali sia le nuove immagini delle cartelle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Tutto mostra ogni immagine, incluse le icone di gioco. Il menu categoria inizia con Tutto, Usati di recente, Personalizzata e OneWoW, poi gli altri elenchi in ordine di nome.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "I disegni salvati che usavano le vecchie cartelle icone tengono le loro immagini.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "I disegni salvati che nominavano ancora le vecchie immagini oro-tonde della radice Media ora caricano il set sostitutivo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "Il punto interrogativo accanto a Cerca apre Aiuto parole chiave con la solita barra del titolo e il pulsante Chiudi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Visualizza in anteprima i colori con il selettore colori di OneWoW. Usa la ruota, inserisci valori RGB o hex, oppure scegli un colore del tema. Metti una stella sui colori per riusarli insieme alle scelte recenti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "I popup usano un bordo del colore di risalto. Disattivalo in Impostazioni, Tema colore.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Trascina le finestre fluttuanti, inclusa Novità, dalle barre del titolo in OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Il prompt di Pawn, e gli avvisi di Auctionator e TSM, usano la stessa finestra di conferma del resto di OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Novità e l'avviso di versione si chiudono con il normale pulsante Chiudi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Le finestre di copia ti dicono come copiare nella tua lingua.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "I risultati di ricerca si aprono nel pannello condiviso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Gli avvisi toast usano il pannello condiviso. L'ancora del toast è tradotta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Cliccare la maniglia di ridimensionamento non fa più saltare la finestra. Il trascinamento tiene fermo l'angolo in alto a sinistra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Trascina l'angolo in basso a destra di Mail, Direct Deposit o Shopping List per ridimensionarla. Ogni finestra ricorda la propria dimensione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "L'hub, Shopping List, Direct Deposit, Bags e le finestre banca si riducono solo se uscirebbero dallo schermo. Tornano alla dimensione preferita quando c'è di nuovo spazio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Le icone dell'elenco addon mostrano lo stemma dorato di OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "Il segnaposto di una funzione disattivata nell'hub usa il grande stemma neutrale.",
    ["WHATS_NEW_C_CORE_111"] = "In Home e Gestisci funzioni, fai clic su un addon non installato per copiare il link CurseForge. Fai clic su uno installato ma spento per attivarlo.",
    ["WHATS_NEW_C_CORE_112"] = "La finestra per ottenere l'addon mostra icona, descrizione, stato e link da copiare.",
    ["WHATS_NEW_C_CORE_113"] = "Attivare una funzione che WoW non può caricare fino al riavvio ora chiede di riavviare l'IU e offre un pulsante Riavvio IU.",
    ["WHATS_NEW_C_CORE_114"] = "Le icone degli altri addon non diventano piu rosa. Un media OneWoW mancante resta senza segno finche non attivi il marcatore rosa nel pannello debug.",
    ["WHATS_NEW_C_CORE_115"] = "Icon Designer resta su note, pin, tracker, etichette borse, liste della spesa, overlay, il marcatore del cursore, scorciatoie di ricerca, spedizioni di posta e schede della banca. I pulsanti extra su Catalogo, AltTracker, Direct Deposit e la maggior parte delle tessere QoL non ci sono piu.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Ottieni gli addon da Home",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Se hai installato solo OneWoW, Home elenca comunque gli altri addon. Fai clic su uno non installato per copiare il link CurseForge. Fai clic su uno installato ma spento per attivarlo. Gestisci funzioni fa lo stesso.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Meno pulsanti Icon Designer",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "Icon Designer resta dove crei note, elenchi, pin, overlay e scorciatoie. Catalogo, AltTracker, Direct Deposit e la maggior parte delle tessere QoL tengono le icone originali.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "Funzioni QoL elenca i moduli più vicini a sinistra. Ogni bolla tiene nome e descrizione, con lo stesso spazio degli altri elenchi QoL.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "Aiuto gemme, il prompt di raccolta pulsanti minimappa e le statistiche di istanza usano la barra del titolo standard e il pulsante Chiudi. La schermata AFK usa la stessa intestazione e tiene i soliti controlli di uscita.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "Apri QoL nel menu minimappa e l'icona QoL del Raccoglitore vanno entrambi a Funzioni QoL. L'icona Portali va dritta a Portali.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Clicca un'icona potenziata nel Raccoglitore di pulsanti della minimappa per aprire la sua pagina o finestra. Cliccala di nuovo per chiuderla. L'icona OneWoW va a Principale, e un'icona rossa Dev Tools va a Errori.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates è tornato sotto Funzioni, Combattimento. Un mob che conta ancora per una missione che hai mostra un'icona missione sulla barra dell'unità, con la percentuale o il conteggio uccisioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Mascotte da compagnia, Aiuto gemme e Chiave Mitica+ si caricano su Retail. Mascotte da compagnia, Consumabili di livello, Strumenti da pesca, Gradi degli incantesimi e Wayguide si caricano su Forever. Erano presenti ma non nell'elenco di caricamento.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Disattivare Tipi di oggetto ora nasconde il tipo oggetto nelle descrizioni anche quando Collezioni è attivo. Lo stato di collezione resta visibile.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "Il pulsante per ripristinare Spedizioni e incursioni mostra l'icona Spedizioni e incursioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "I dettagli della funzione non cercano più un'immagine di anteprima che non è mai stata inclusa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "La scheda Portali non genera più un errore quando disegna le icone dei portali.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Quest Tools",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Quest Tools can skip daily, weekly, low level, and paid quests, take a quest from gossip, and track only the current zone. Right-click a tracked quest to pin it.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Strumenti minimappa",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "Gli strumenti minimappa possono ruotare con lo sguardo, mostrare la sottozona e nascondere tracciamento, posta e calendario finche non passi il cursore. Il raccoglitore ha una disposizione a ventaglio opzionale.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Acquisto dal mercante e copia testo",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Maiusc-clic su un oggetto del mercante per comprare una pila o il massimo che puoi portare. Copia testo puo copiare una finestra di chat, copiare indirizzi web e Discord e mostrare il livello oggetto sui link della chat.",
    ["WHATS_NEW_C_QOL_012"] = "Quest Tools can skip daily, weekly, low level, and gold or currency quests, take a quest from the gossip window, close a quest the game already gave you, and track only quests for the current zone. Right-click a tracked quest to pin it.",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "Minimap Button Collector has an optional fan layout.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "Technical IDs can show on one wrapping line.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "I tooltip degli ID tecnici non danno piu errore quando passi il cursore su un incantesimo, un oggetto o un'altra fonte di ID.",
    ["WHATS_NEW_C_QOL_024"] = "Strumenti minimappa: ruotare con lo sguardo indica che sta meglio su una mappa rotonda. Le icone di debug tengono il posto dopo aver nascosto il debug, possono stare un po fuori dalla mappa, nascondono nome zona e orologio mentre le posizioni, e Reimposta le posizioni le rimette.",
    ["WHATS_NEW_C_QOL_025"] = "Icon Designer resta sul marcatore centrale del cursore, sugli overlay e sul selettore icone delle macro. Tessere del raccoglitore, strumenti mappa, barra borse, barre missione, portali e gli altri pezzi del cursore tengono la grafica originale.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools è stato riscritto e ottimizzato. Si carica su Retail e Forever, e può funzionare con OneWoW disattivato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "Prova interfaccia elenca schermate Core, popup e finestre di conferma. Aprila con /1wdt test, o dalla scheda Prova interfaccia. Le anteprime di conferma si limitano a chiudere. Benvenuto è la finestra vera.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "La finestra usa la stessa barra del titolo della finestra principale di OneWoW. Le schede stanno sotto quella barra, e la maniglia di ridimensionamento segue l'angolo tondo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "Le schede DevTool usano gli stessi pulsanti a larghezza testo delle pagine preferite dell'hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "La scheda Eventi, il selettore eventi e la finestra di importazione usano i pannelli, i pulsanti e la barra di scorrimento condivisi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Errori, Monitor, Globali, Texture e Caratteri usano i pannelli, i pulsanti e la barra di scorrimento condivisi. I loro elenchi ed etichette seguono la dimensione del carattere.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "La scheda Errori tiene uno spazio pari tra le opzioni, l'elenco errori, i dettagli e l'analisi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Riproduci di Monitor resta acceso mentre è in esecuzione, e Stop lo termina. L'elenco mostra le icone addon, include gli addon spenti, e la descrizione elenca cosa fa l'addon.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "I nomi addon si fermano prima dei numeri. I grafici di memoria scalano dal valore basso a quello alto. Mostra attivi, attivo per impostazione predefinita, nasconde gli addon spenti. La profilazione CPU chiede con la conferma condivisa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Monitora questo addon si apre in una finestra condivisa, con un grafico di memoria live. La scheda Monitor mostra lo stesso tipo di grafico per l'intera sessione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Quella finestra mette memoria, la sua quota e la variazione da quando l'hai aperta in una bolla. Live e il grafico di memoria stanno nella successiva. CPU attuale, media e picco hanno la propria bolla e il proprio grafico. Il punteggio picco ha un grafico sotto gli altri numeri.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "Ispettore frame usa i pannelli e i pulsanti condivisi. La gerarchia e i dettagli del frame seguono la dimensione del carattere e la lingua.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "Prova interfaccia aggiunge una scheda DevTool accanto a Core. Ogni pulsante apre quella schermata DevTool, o la finestra che quella schermata usa, così puoi controllare il layout reale.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "La scheda Prova interfaccia elenca quelle sezioni sulla scheda stessa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool funziona con OneWoW disattivato. Tiene una copia delle finestre condivise, e refresh_bundled_gui.py aggiorna quella copia prima di una versione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "Con OneWoW spento, DevTool si carica quando è attivato e mette il proprio pulsante sulla minimappa. Aprilo con /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "Con OneWoW spento, il pulsante della minimappa usa lo stemma neutrale.",
    ["WHATS_NEW_C_DEV_018"] = "Le impostazioni possono aprire il pannello di debug di OneWoW, e aprirlo all'accesso, senza modificare il flag del nucleo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "In Finanze, Entrate, Uscite, Profitto e Portafoglio usano gli stessi pannelli arrotondati e le stesse ombre delle schede sotto. Ombre in Visualizzazione spegne comunque quelle ombre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Clicca una voce di Finanze in qualsiasi punto della riga per espandere o comprimere i dettagli.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "La scheda Banca non c'è più. Apri un inventario salvato di borse, banca, Brigata o gilda da Bags Explorer, oppure clicca una posizione in Oggetti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Oggetti si apre con la barra di ricerca, i filtri e l'elenco oggetti completo. Non serve ridimensionare prima la finestra. La scheda non ha più una seconda barra di scorrimento intorno all'elenco oggetti. Ricerca e ordinamento riusano l'elenco mentre si caricano i prezzi d'asta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Aste si apre con la barra di ricerca, i filtri e l'elenco aste. Non serve ridimensionare prima la finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Quando invii posta a un alt tracciato, vedi mittente e contenuto segnati In transito appena l'invio riesce, anche prima di accedere a quell'alt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Espandere un personaggio in Professioni elenca competenze, equipaggiamento e ricette in un blocco breve. Ogni riga è alta quanto il suo testo, e le etichette restano nella tua lingua. Quando l'elenco ricette non è caricato, quella professione mostra quante ricette sono salvate, e il totale ricette in alto fa lo stesso invece di finire in /0.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Le righe espanse in Avanzamento e Salvataggi colorano quelle righe invece di stampare il nome del colore dopo le parole.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "Gli elenchi personaggi danno a ogni colonna spazio per il testo intero prima di condividere eventuale larghezza extra. In Equipaggiamento, Forza e le altre statistiche si allargano con la finestra finché il numero entra. Quando la finestra è abbastanza larga, ogni colonna resta sulla riga.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "In Equipaggiamento, espandere un personaggio nomina ogni scomparto sopra il suo equipaggiamento.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Modificare un importo in oro usa le stesse icone moneta o lettere, raggruppamento e colori delle cifre di Visualizzazione - Valuta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "Il pannello prezzi della Casa d'aste usa la stessa finestra, carattere e colori del resto di OneWoW, e il testo segue la tua lingua.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "La scheda prezzi torna visibile sulla Casa d'aste quando la apri.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Scansiona Casa d'aste avvia la scansione e ti dice quando è ancora in recupero. Il pannello è diviso in scansione, scansione automatica e fonte prezzi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "I prezzi della Casa d'aste da una scansione interrotta troppo presto vengono cancellati, inclusi gli oggetti che mostravano tutti lo stesso prezzo in oro. Scansiona di nuovo alla Casa d'aste. La lettura parte appena la Casa invia l'elenco. Il pannello prezzi mostra questo reame, quando è finita l'ultima scansione, quante aste ha letto, quanti prezzi ha salvato e quando puoi scansionare di nuovo. Clicca Prossima scansione per avviarne una. Puoi scansionare di nuovo dopo 5 minuti. Entro 15 minuti ti avvisa prima, perché la Casa d'aste potrebbe non inviare un nuovo elenco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "Dati prezzi CA è un menu sul pannello della Casa d'aste e nelle impostazioni valore delle descrizioni. Elenca OneWoW, Auctionator e TradeSkillMaster, e ogni riga mostra se quella fonte è installata. Una non installata resta nell'elenco e non si può selezionare. Passaci sopra per vedere perché.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "Il pannello prezzi della Casa d'aste scorre quando il carattere è più grande. Scansiona Casa d'aste è largo quanto la sua etichetta. Ultima scansione, prossima scansione, aste e prezzi usano il colore testo normale, e Prossima scansione mostra un segno mouse perché cliccarla avvia una scansione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "Le voci oro per riparazioni, posta, mercanti e le altre fonti tracciate seguono la tua lingua, incluse quelle già salvate.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker e le schede AFK ed Esc ora contano la posta letta ancora nella posta in arrivo, saltano la posta scaduta e mostrano quando hai raccolto tutto. I dettagli della posta vanno a capo ed elencano ogni messaggio caricato, non solo i primi 20.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "I messaggi di salvataggio e ripristino delle barre delle azioni seguono la tua lingua.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "Le impostazioni di AltTracker possono tenere il personaggio che stai giocando in cima agli elenchi personaggi. Fissa personaggio attuale è attivo per impostazione predefinita, dopo i preferiti. Disattivalo per ordinare solo per la colonna che scegli.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Quelle impostazioni elencano ogni database salvato su due colonne.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Gli avvisi sul tempo d'asta, il segno PE disattivata e le icone di riserva dei sotterranei si vedono di nuovo.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker non apre piu Icon Designer da nomi personaggio, righe classe, valute, professioni, concentrazione o recupero della scansione casa d'aste. Quelle righe tengono le icone di gioco.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Finestre, elenchi e impostazioni di Catalog usano il layout condiviso di OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "La ricerca di Catalog trova le voci nella finestra Catalog. La ricerca dell'hub trova anche oggetti, PNG, missioni, ricette e collezionabili di Catalog.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Gli elenchi di Catalog usano le righe condivise. Ricerca oggetti e la maggior parte degli elenchi sono su due righe. Le missioni sono su tre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Schede, elenchi e voci di diario di Catalog possono usare le immagini di Icon Designer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "Le righe missione usano lo stato più forte come icona: completata per la tua Brigata, completata su questo personaggio, attiva su questo personaggio, completata su un alt tracciato, attiva su un alt tracciato, oppure non iniziata. Un segno rosso significa che vale anche un altro stato. Passa il mouse sull'icona per vedere quali. La stella dei preferiti sta al centro a destra.",
    ["WHATS_NEW_C_CAT_007"] = "Le impostazioni del Catalogo non offrono piu Icon Designer per preferiti, etichette collezione o icone di stato missione. Quei segni tengono la grafica originale.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "Lo spazio della Banca della Brigata ora legge ogni scheda della Brigata. Apri una volta la Banca della Brigata così Explorer può mostrare gli oggetti su ogni scheda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Le viste Borsa e Scheda di Explorer tengono ogni scomparto dentro la sezione borsa o scheda, e mostrano ogni scheda della Brigata salvata più la borsa dei reagenti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer e Bank Explorer usano lo stesso elenco. Banca della Brigata e Banca di gilda restano in cima, poi il personaggio attuale, poi gli Alt. Apri un personaggio per scegliere Borse, Banca o la banca di gilda di quel personaggio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Disattivare Bordo qualità in Explorer toglie i bordi subito.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Gli scomparti vuoti di Explorer usano lo stesso riempimento scuro degli scomparti banca.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Il pulsante Explorer dice Passa a Explorer, oppure Passa a Bags / Passa a Banca mentre Explorer è aperto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Spaziatura verticale categorie cambia anche lo spazio nella vista Categoria compatta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "Sovrapposizioni oggetti, Bordo qualità e Mostra scomparti vuoti hanno un interruttore Explorer. Inutilizzabile, attenua cianfrusaglie, sovrapposizione cianfrusaglie e le altre opzioni Tutto aggiornano anche Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Le impostazioni che valgono per ogni finestra mostrano Tutto sopra l'interruttore.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "Cronologia ricerche può tenere fino a 50 ricerche. Il predefinito resta 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, Banca ed Explorer usano gli stessi pannelli arrotondati di OneWoW del resto della suite. Gruppi categoria, ricerca e le barre borse e banca non disegnano più riquadri quadrati.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "Le impostazioni della cornice hanno un interruttore Explorer accanto a Bags e Banca per la barra di ricerca, la barra intestazione e il filtro espansione. Mostra elenco Explorer nasconde l'elenco personaggi a sinistra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Gli interruttori della cornice di borse, banca ed Explorer aggiornano tutti la finestra aperta allo stesso modo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Gli scomparti di borse e banca usano un riempimento più scuro e un bordo più spesso. Explorer non illumina più ogni scomparto con il bagliore nuovo oggetto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Gli scomparti di Explorer non usano più la cornice blu degli scomparti borsa di Blizzard. Gli scomparti vuoti sono lo stesso scomparto scuro OneWoW del resto di Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer mostra le stesse sovrapposizioni, bordi qualità, attenuazione cianfrusaglie e velo inutilizzabile delle borse e banche live.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Le impostazioni di Bags danno agli interruttori Bags e Banca il proprio spazio di riga, così etichette e interruttori non si sovrappongono più.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Spostare oggetti in banca aggiorna la finestra banca allo stesso modo in cui si aggiornano le borse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Cliccare una scheda banca, poi passare a Categoria o Elenco, non lascia più sullo schermo le sezioni dell'altra scheda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Gli oggetti di Explorer restano dentro la finestra Bags o Banca.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "Le impostazioni di Visualizzazione sono divise in Visualizzazione oggetti e Posizione categorie. Le etichette si allineano a sinistra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "La Banca di gilda mostra di nuovo il menu vista, la ricerca, il pulsante categoria, le icone scheda, l'oro e i controlli di deposito.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Le impostazioni di Bags raggruppano le opzioni condivise. Sovrapposizioni e Bordo qualità hanno ciascuno un interruttore Bags e un interruttore Banca. Disattivare le sovrapposizioni lascia i bordi qualità al loro posto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Banca, Banca della Brigata e Banca di gilda si aprono in vista Scheda, così gli oggetti restano nei loro scomparti e puoi lasciare spazi. La vista Elenco ordina ancora. Spazio categoria compatta vale per borse e banche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Chiusura automatica chiude borse e banca quando lasci un mercante, una banca o una Banca di gilda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "Gli elenchi a discesa si aprono abbastanza larghi per i nomi oggetto interi, inclusa Espansione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags e Banca condividono una sola visualizzazione inventario. Banca personale, Banca della Brigata e Banca di gilda si aprono nella stessa finestra Banca.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer apre le borse di un personaggio salvato, o una banca personale, della Brigata o di gilda salvata, come vista in sola lettura di quelle finestre. Scegli un personaggio o una gilda nell'elenco laterale. /1wbags explore lo apre anche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Le impostazioni di Bags iniziano con Utilizzo. Sostituzione completa tiene borse e banche OneWoW. Solo Explorer lascia le borse live a Blizzard o a un altro addon, e i tasti borse, il pulsante minimappa e /1wbags aprono Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Visualizzazione, cornice, categorie e sovrapposizioni sono raggruppate. La vista scheda banca è etichettata Scheda. La Banca di gilda ha la vista Categoria.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Con la barra del titolo nascosta, apri Impostazioni, Shopping List e Direct Deposit dal menu accanto allo stemma in Bags, Banca e Banca di gilda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Borse, banca, Banca di gilda e il registro della Banca di gilda seguono la barra del titolo. Sottile, normale e nessuno restituiscono quello spazio agli oggetti. Trascina la barra del titolo per spostare la finestra.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Categorie, impostazioni, pulizia, Shopping List, Direct Deposit, salva ricerca e deposita oggetti corrispondenti usano le nuove icone.",
    ["WHATS_NEW_C_BAGS_035"] = "I segni di origine nel gestore categorie tengono i punti originali. Le icone di gruppo si cambiano ancora nel gestore. Il clic destro su un'intestazione di gruppo nella vista borse non apre piu Icon Designer. Le icone delle schede banca usano ancora il selettore a icona singola.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail e Shopping List mostrano le stesse Spedizioni. Crea o modifica qualsiasi spedizione in entrambe le finestre. Elimina ti avvisa che rimuove la spedizione da entrambe, senza togliere gli oggetti Farm e senza richiamare la posta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Scegli Spedizione rapida (cassa) per inviare più oggetti a un alt tracciato. Trascina gli oggetti o inserisci i loro ID e imposta ogni quantità. Fino a riempimento riprende gli invii parziali. Fino a interruzione ripete a ogni visita alla cassetta della posta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Le nuove spedizioni rapide aspettano Attività >> Elabora alla cassetta della posta del mittente. Disattiva Controlla prima dell'invio per inviare automaticamente. Gli ordini Farm esistenti continuano a inviare automaticamente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Scegli Spedizione avanzata (busta) per ruoli, oro, programmi e regole di ricerca oppure un elenco di oggetti specifici. Impostazioni avanzate converte una spedizione rapida senza perdere mittente o avanzamento.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "La cassetta della posta si riduce per tenere ogni scheda e pulsante sullo schermo, anche su dispositivi portatili e a scale UI più grandi. Puoi ancora trascinarla.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "I pulsanti della posta in arrivo vanno a capo quando la finestra si stringe. Usa Raccogli per, per la posta d'asta e le altre categorie. Spunta una lettera per vedere Raccogli selezionati, Restituisci ed Elimina. Annulla compare durante la raccolta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Apri Impostazioni Mail dall'ingranaggio accanto a Chiudi, o accanto alle schede se nascondi la barra del titolo. Imposta lì la raccolta automatica di oro e oggetti, oppure passa alla cassetta della posta di WoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Attiva Modalità sicura accanto ad A per confermare i destinatari sconosciuti prima dell'invio. Annulla tiene la bozza. Modalità sicura parte spenta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail ti impedisce di inviare a te stesso. Attività mostra il motivo quando WoW rifiuta un invio invece di segnalare un timeout.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "La barra Raccogli della posta in arrivo raggruppa Tutto, Oro, Oggetti e Raccogli per, con l'ordinamento Scadenza a destra. Una posta in arrivo vuota mostra un messaggio e righe sbiadite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Scrivi ti dà più spazio per scrivere. Gli allegati usano gli stessi scomparti di Bags, e il pulsante Invia mostra l'affrancatura.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Passare il mouse su una spedizione non causa più un errore.",
    ["WHATS_NEW_C_MAIL_014"] = "Le impostazioni posta non aprono piu Icon Designer per fonti indirizzo o segni attivita. Le icone spedizione restano. Le icone ruolo tengono solo il nome del ruolo.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Apri Impostazioni dall'ingranaggio accanto a Chiudi. Se nascondi la barra del titolo, l'ingranaggio si sposta accanto alle schede.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Indietro da Impostazioni riporta in vista i tuoi oggetti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Preferiti, conteggi e controlli elenco si allineano a destra. Shopping e Farm usano la stessa evidenziazione di selezione degli altri elenchi OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "Gli ordini di creazione nella barra laterale mostrano l'icona Creazione seguita dall'oggetto che stai creando.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Creazione mostra le ricette accanto ai materiali, incluso quanto possiedi, quanto ti serve e quanto ti manca ancora. Le ricette conosciute compaiono per prime. Le colonne si impilano nelle finestre strette.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "La banca personale ora conta insieme alle borse e alla Banca della Brigata anche con Cerca alt spento. Attivalo per includere borse e banche degli altri personaggi e tutte le banche di gilda tracciate.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Bordi curvi più morbidi mostrano quanto possiedi per ogni elenco, ordine di creazione o oggetto. Clicca un oggetto shopping per vedere dove hai delle copie.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "I nomi degli oggetti shopping si allineano a sinistra e restano su una riga. I conteggi compaiono appena apri l'elenco, sotto i nomi più lunghi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Farm mostra la descrizione sopra entrambe le colonne e raggruppa gli oggetti per fonte. Seleziona un oggetto per luoghi e fonti. Crea spedizione riempie oggetto e quantità per una spedizione rapida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Quantità e azioni restano nelle stesse colonne. L'icona Creazione si attenua quando non c'è ricetta. La stella e il cestino corrispondono a Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Passa il mouse su un oggetto Shopping o Farm per le scorciatoie sotto la descrizione. Farm spiega come gli oggetti da tutto OneWoW sono raggruppati per fonte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Fai clic destro su un elenco e scegli Icona elenco per cambiarla. Scegli Nessuna icona per rimuoverla.",
    ["WHATS_NEW_C_SL_014"] = "Le liste della spesa tengono un'icona elenco. Le icone di promemoria e completamento non ci sono piu. I gruppi di farming hanno ancora un'icona di gruppo.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "In Oro, scegli la regola account o una sostituzione personaggio, imposta l'importo da tenere e scegli deposito, prelievo o entrambi. Un'anteprima mostra cosa succederà in banca e ti avvisa se non è selezionato nessuno dei due.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Oggetti separa oggetti e reagenti vincolati alla Brigata, oggetti da tenere e l'elenco di deposito. Deposita oggetti ora sposta solo gli oggetti in elenco.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit non offre piu Icon Designer su oro, brigata, da tenere o righe elenco oggetti. I messaggi di deposito usano il segno di spunta standard, e le righe oggetto tengono l'icona dell'oggetto.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Modifica, fissa, elimina o aggiungi ai preferiti un tracker dalla sua riga. Puoi anche fissarlo dalla barra strumenti dettaglio. Scegli Modifica per cambiare la sua icona.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "Ogni tracker ha righe separate per titolo, dettagli categoria e avanzamento. Eliminare un tracker chiede conferma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "In Nuovo, i modelli mostrano icone a colori pieni e crescono per adattarsi alle descrizioni.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Passa il mouse su un tracker fissato per regolare l'opacità, bloccare spostamento o ridimensionamento, o nascondere la barra di scorrimento. Ogni tracker mostra la barra quando serve, per impostazione predefinita. La rotella del mouse funziona ancora con la barra nascosta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "Un tracker fissato ha lo stesso pulsante minimizza e la stessa X delle altre finestre fissate. Doppio clic o Maiusc-clic sulla barra del titolo per minimizzarlo o ripristinarlo. Minimizzato, mostra solo la barra del titolo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Un tracker fissato viene in primo piano quando lo apri. Clicca una finestra fissata per portarla davanti all'hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Modifica su un tracker ora include Fazione, professione ed evento di calendario. Quelli nascondono le sezioni non corrispondenti sul tracker fissato. Una sezione impostata su Alleanza o Orda lo mostra sull'intestazione.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Se nulla su un tracker fissato vale per questo personaggio, il pin lo dice invece di restare vuoto.",
    ["WHATS_NEW_C_TR_010"] = "Crea lista personalizzata non chiede piu un'icona. Imposta l'icona dopo da Modifica lista.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes è stato riscritto e ottimizzato. Funziona solo con Core, su Retail e Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes, Giocatori, PNG, Zone, OneWay Pins, Oggetti e Collezionabili non scorrono più l'intera pagina. L'elenco scorre ancora quando ha più voci di quante ne entrino.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Tutte e sette le schede di Notes allineano il pannello controlli, la casella di ricerca, l'elenco e le barre di stato. Quando i pulsanti hanno bisogno di più spazio, apri Aggiungi per trovarli.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "I pannelli dell'editor usano il tuo tema. I colori dei pin compaiono ancora sulle voci elenco e sulle note fluttuanti.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Cerca sopra l'elenco OneWay Pins per filtrare pin e pacchetti. Se corrispondono solo pin dentro un pacchetto, aprire il pacchetto mostra quei pin. Mostra pacchetti disattivati è sul pannello controlli.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Impostazioni sulla scheda OneWay Pins si apre di nuovo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Finestra zona fissata resta sul pannello controlli Zone. Passaci sopra per vedere che mostra o nasconde ogni finestra zona fluttuante. Lo stesso interruttore è ancora nelle impostazioni di Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Togliere il pin da una nota di sottozona lascia sullo schermo la nota della zona padre e l'elenco OneWay Pins.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Clicca Modifica su una nota fissata o una nota di zona per modificarla, o sull'elenco pin per aprire OneWay Pins. Se la barra del titolo è nascosta, scegli Modifica dal menu accanto allo stemma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Passa il mouse su una nota fissata o una nota di zona per il suo cursore opacità, Blocca spostamento, Blocca ridimensionamento e Nascondi barra di scorrimento. Il testo della nota e l'elenco cose da fare nascondono le barre di scorrimento per impostazione predefinita. Puoi ancora scorrere entrambi con la rotella del mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "L'elenco OneWay Pins ha gli stessi controlli al passaggio del mouse nel colore del dialogo Pins. Tiene le proprie impostazioni e funziona senza una nota di zona.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "Con Aggancia alle note di zona attivo per impostazione predefinita, l'elenco passa al lato con più spazio mentre trascini la nota. Trascina l'elenco stesso per staccarlo e salvare una posizione separata.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Doppio clic o Maiusc-clic sulla barra del titolo di OneWay Pins per minimizzare o ripristinare l'elenco. Resta agganciato alla stessa nota di zona quando minimizzi o ripristini una delle due finestre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Mostra note di zona sull'elenco ora usa lo stesso interruttore di Finestra zona fissata in Impostazioni. Mostra o nasconde tutte le finestre zona senza cambiare quali note hai fissato.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Le icone elenco brillano nel colore della nota o della classe, o seguono la qualità oggetto quando disponibile. Il bagliore ora si adatta ai membri di set più piccoli in Collezionabili. Le icone bandiera, bussola, pin, avviso e stella tornano visibili per PNG e Zone.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Le icone bandiera e bussola delle note usano le immagini sostitutive oro-tonde.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "I pulsanti di compressione e apertura di una nota fissata corrispondono a Chiudi: stessa dimensione, e seguono il tema invece di restare luminosi.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Note fissate, note di zona, l'elenco OneWay Pins e i tracker fissati condividono lo stesso pulsante minimizza, la stessa X e lo stesso doppio clic. Minimizzata, ogni finestra mostra solo la barra del titolo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Elimina su una nota usa l'immagine del cestino. Fissa usa l'immagine del pin, le proprietà nota usano l'immagine impostazioni, e l'avviso usa l'immagine avviso. Crea punto di passaggio su un PNG usa l'immagine del percorso. Reimposta, aggiungi ed elimina su una cosa da fare usano quelle immagini. Gestisci categorie usa l'immagine gestisci, l'aiuto usa l'immagine aiuto, e l'ordinamento usa l'immagine ordina.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins ora elenca solo i pacchetti di Midnight. Da Classic a The War Within, e Other, non sono più inclusi. Importa una stringa pacchetto se vuoi ancora quei pin. I pin che hai salvato tu restano uguali.",
    ["WHATS_NEW_C_NOTES_021"] = "Le icone di avviso su giocatori, PNG, zone e oggetti tengono l'immagine di avviso standard. Icon Designer resta su note, giocatori, PNG, zone, le loro categorie, elenchi e pin.",
    ["WHATS_NEW_C_NOTES_022"] = "Le righe della lista e le righe di categoria usano l'immagine del designer per Icon Designer. Dopo aver scelto un'icona, la riga mostra ancora l'icona scelta.",
    ["WHATS_NEW_C_NOTES_023"] = "Oggetti e collezionabili tengono l'icona dell'oggetto o del collezionabile. Aggiungi oggetto e Proprieta oggetto mostrano quell'icona e non aprono Icon Designer.",

})
