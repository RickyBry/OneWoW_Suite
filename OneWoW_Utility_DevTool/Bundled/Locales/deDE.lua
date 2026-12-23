-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "deDE", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "OneWoW Overlays",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "Symbolauswahl",
    ["PICKER_BACKGROUNDS"] = "Hintergründe",
    ["PICKER_FRAMES"] = "Rahmen",
    ["PICKER_ICONS"] = "Symbole",
    ["PICKER_ADVANCED"] = "Erweiterte Optionen",
    ["PICKER_SPECIAL"] = "Spezielle Optionen",
    ["PICKER_PRESETS"] = "Designvorlagen",
    ["PICKER_LINK"] = "Mit Vorlage verknüpfen",
    ["PICKER_COPY"] = "Kopie verwenden",
    ["PICKER_LINK_HINT"] = "Verknüpfte Symbole übernehmen Änderungen an dieser Vorlage. Wenn du das Symbol bearbeitest, wird eine Kopie erstellt.",
    ["PICKER_SAVE_AS"] = "Speichern unter",
    ["PICKER_DELETE_PROMPT"] = "Dieses gespeicherte Design löschen?",
    ["PICKER_DELETED_HINT"] = "Verknüpfte Symbole behalten ihr letztes Aussehen.",
    ["PICKER_NAME"] = "Designname",
    ["PICKER_FAVORITE_NAME"] = "Gib dem Favoriten einen Namen und drücke die Eingabetaste oder klicke auf Speichern unter.",
    ["PICKER_BAD_NAME"] = "Gib einen neuen, noch freien Namen ein.",
    ["PICKER_BAD_IMPORT"] = "Ungültiger Designcode.",
    ["PICKER_CODE"] = "Designcode hier einfügen.",
    ["PICKER_RESET_LAYER"] = "Ebene zurücksetzen",
    ["PICKER_RESET_ALL"] = "Alle zurücksetzen",
    ["PICKER_RESTORE"] = "Standard verwenden",
    ["PICKER_NO_ICON"] = "Kein Symbol",
    ["PICKER_NO_CUSTOM_ICON"] = "Kein eigenes Symbol",
    ["PICKER_ORIGINAL"] = "Original",
    ["PICKER_TRANSPARENT"] = "Transparent",
    ["PICKER_CONTEXT"] = "Vorschau auf",
    ["PICKER_NOTES"] = "Notizliste",
    ["PICKER_ITEM"] = "Taschengegenstand",
    ["PICKER_VISIBLE"] = "Sichtbar",
    ["PICKER_THEME"] = "Thema",
    ["PICKER_QUALITY"] = "Gegenstandsqualität",
    ["PICKER_NOTE_COLOR"] = "Notizfarbe",
    ["PICKER_TIP_ORIGINAL"] = "Behält die ursprünglichen Farben dieser Ebene bei.",
    ["PICKER_TIP_CUSTOM"] = "Wähle eine Farbe für diese Ebene. Klicke auf das Farbfeld, um sie später zu ändern.",
    ["PICKER_TIP_THEME"] = "Verwendet die erste Akzentfarbe des Designs. Sie wechselt mit dem Design.",
    ["PICKER_TIP_THEME2"] = "Verwendet die zweite Akzentfarbe des Designs. Sie wechselt mit dem Design.",
    ["PICKER_TIP_CLASS"] = "Verwendet die Klassenfarbe des Charakters.",
    ["PICKER_TIP_QUALITY"] = "Verwendet die Farbe der Gegenstandsqualität.",
    ["PICKER_TIP_NOTE"] = "Übernimmt die Farbe der Notiz.",
    ["PICKER_TIP_RARITY"] = "Verwendet die Farbe der aktuellen Seltenheitsstufe.",
    ["PICKER_TIP_FACTION"] = "Verwendet die Fraktionsfarbe.",
    ["PICKER_ANGLE"] = "Drehung",
    ["PICKER_THICKNESS"] = "Stärke",
    ["PICKER_FLIP_X"] = "Horizontal spiegeln",
    ["PICKER_FLIP_Y"] = "Vertikal spiegeln",
    ["PICKER_SHAPE"] = "Form",
    ["PICKER_ADDITIVE"] = "Additiv mischen",
    ["PICKER_PULSE"] = "Pulsieren",
    ["PICKER_FADE"] = "Ein-/Ausblenden",
    ["PICKER_BOUNCE"] = "Hüpfen",
    ["PICKER_SHAKE"] = "Schütteln",
    ["PICKER_FLOAT"] = "Schweben",
    ["PICKER_BREATHE"] = "Sanftes Pulsieren",
    ["PICKER_ORBIT"] = "Umkreisen",
    ["PICKER_SPARKLE"] = "Funkeln",
    ["PICKER_SHIMMER"] = "Schimmern",
    ["PICKER_INTENSITY"] = "Intensität",
    ["PICKER_REVERSE"] = "Richtung umkehren",
    ["PICKER_DELAY"] = "Wiederholpause (s)",
    ["PICKER_RECENT"] = "Kürzlich verwendet",
    ["PICKER_ATLASES"] = "Blizzard-Atlanten",
    ["PICKER_GAME"] = "Spielsymbole",
    ["PICKER_GAME_ONLY"] = "Nur Blizzard-Symbole. Wähle ein Spielsymbol aus oder gib seine Datei-ID ein.",
    ["PICKER_CREST_ONLY"] = "Wähle ein OneWoW-Wappen aus.",
    ["PICKER_INPUT"] = "Atlas, Datei-ID, Pfad oder Dateiname",
    ["PICKER_CUSTOM_HELP"] = "Eigene Bilder",
    ["PICKER_CUSTOM_STEPS"] = "Lege ein statisches Bild im Format PNG, TGA oder BLP direkt in diesen Ordner:\n%s\n\nGib unten den Dateinamen mit Endung ein (z. B. MyIcon.png) und klicke auf %s.",
    ["PICKER_CUSTOM_SIZE"] = "Vermeide animierte Bilder. Halte die Datei klein und probiere 128x128 Pixel aus. Größere Bilder belegen nach dem Laden mehr Speicher.",
    ["PICKER_INVALID"] = "Grafik nicht verfügbar.",
    ["PICKER_EMPTY"] = "Keine passende Grafik gefunden.",
    ["PICKER_PRESET_GOLD"] = "Legendäres Gold",
    ["PICKER_PRESET_RARE"] = "Seltener Gegner",
    ["PICKER_PRESET_DANGER"] = "Gefährlicher NSC",
    ["PICKER_PRESET_QUEST"] = "Questmarkierung",
    ["PICKER_PRESET_TREASURE"] = "Schatztruhe",
    ["PICKER_PRESET_NOTE"] = "Wichtige Notiz",
    ["PICKER_PRESET_COLLECT"] = "Fehlendes Sammlerstück",
    ["PICKER_PRESET_UPGRADE"] = "Ausrüstungsverbesserung",
    ["PICKER_ARTWORK"] = "Grafik",
    ["PICKER_LAYERS"] = "Ebenen",
    ["PICKER_LAYER"] = "Ebene",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "UI-Test",
    ["DEBUG_PANEL_TITLE"] = "Debug",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "Symbol unter dem Zeiger",
    ["DEBUG_ICON_WATCH_TIP"] = "Auf ein OneWoW-Symbol zeigen. Ein Klick kopiert den Medienpfad. Rechtsklick oder Escape beendet.",
    ["DEBUG_ICON_NONE"] = "Kein OneWoW-Symbol",
    ["DEBUG_ICON_MISSING"] = "Fehlt: %s",
    ["DEBUG_MISSING_PINK"] = "Fehlende OneWoW-Medien pink",
    ["DEBUG_MISSING_PINK_TIP"] = "Eine fehlende OneWoW-Mediendatei pink einfaerben. Andere Addons bleiben unberuehrt. Aus, bis du das einschaltest.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Symbol-Designer pruefen",
    ["DEBUG_IDR_HINT"] = "Klicke eine Zeile an, um diesen Bildschirm zu öffnen.",
    ["DEBUG_IDR_UNMARKED"] = "Unmarkiert",
    ["DEBUG_IDR_COUNTS"] = "%d behalten, %d loeschen, %d unmarkiert",
    ["DEBUG_IDR_FILTER_ALL"] = "Alle Orte",
    ["DEBUG_IDR_LOC_TODO"] = "Checklisten-Zeile",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Notiz-Eigenschaften",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Abschnittskopf-Menue",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Schrittzeilen-Menue",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Benutzer-Overlay",
    ["DEBUG_IDR_LOC_SECTION"] = "Abschnitt",
    ["DEBUG_IDR_LOC_GROUP"] = "Gruppensymbol",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Setzt das Symbol fuer die gewaehlte Suchverknuepfung",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Oeffnet einen eigenen Symbol-Designer ohne Ziel",
    ["DEBUG_IDR_DOES_NOTE"] = "Setzt das Symbol fuer diese Notiz",
    ["DEBUG_IDR_DOES_TODO"] = "Setzt das Symbol fuer einen Checklisteneintrag",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Setzt das Symbol fuer eine Kategorie",
    ["DEBUG_IDR_DOES_PIN"] = "Setzt das Aussehen dieses Pins",
    ["DEBUG_IDR_DOES_PACK"] = "Setzt das gemeinsame Aussehen eines Pin-Pakets",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Setzt das Symbol dieser Liste",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Setzt das Symbol dieses Abschnitts",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Setzt das Symbol dieses Schritts",
    ["DEBUG_IDR_DOES_CURSOR"] = "Setzt dieses Cursor-Aussehen",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Setzt dieses Overlay-Symbol",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Oeffnet die Einzel-Symbolauswahl in Blizzard-Symbolfenstern",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Setzt dieses Abschnittssymbol",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Setzt dieses Kategoriesymbol",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Setzt dieses Gruppensymbol",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Waehlt das Bankfach-Symbol",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Setzt dieses Sendungssymbol",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Setzt dieses Listensymbol",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Setzt das Symbol dieser Farmgruppe",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Eine Verknuepfung waehlen, dann den Symbol-Designer-Link nutzen.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Notiz hinzufuegen klicken, um den Symbol-Designer-Knopf zu sehen.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Notiz-Eigenschaften oeffnen, um den Symbol-Designer-Knopf zu sehen.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Kategorien verwalten klicken, um die Kategoriesymbole zu sehen.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins sind aus. Einschalten, um diesen Ort zu pruefen.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Ein Pin-Paket oeffnen, dann Paket-Aussehen.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Die Zeile oder Zelle in diesem Eintrag rechtsklicken.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Bearbeiten an der gewaehlten Liste klicken.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Bearbeiten an einem Abschnitt klicken.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Bearbeiten an einem Schritt klicken.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Ausruestungs-Upgrade-Overlay waehlen.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Ein Benutzer-Overlay waehlen.",
    ["DEBUG_IDR_HINT_MACROS"] = "Einen Makro-Symbolwaehler oeffnen, um den Symbol-Designer-Knopf zu sehen.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Eine Kategorie waehlen und Gruppieren auf etwas anderes als keine setzen.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Ein Bankfach rechtsklicken, dann das Fachsymbol klicken.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Eine Sendung waehlen.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Rechtsklicke eine Liste, dann Listensymbol.",
    ["DEBUG_IDR_HINT_FARM"] = "Einen Farmgruppen-Kopf rechtsklicken.",
    ["UITEST_CORE"] = "Kern",
    ["UITEST_SCREENS"] = "Seiten",
    ["UITEST_POPUPS"] = "Fenster",
    ["UITEST_CONFIRMS"] = "Bestätigungen",
    ["UITEST_CAT_MAIN"] = "Hauptbereich",
    ["UITEST_CAT_DIALOGS"] = "Dialoge",
    ["UITEST_CAT_CONFIRMATIONS"] = "Bestätigungen",
    ["UITEST_CAT_BUTTONS"] = "Schaltflächen",
    ["UITEST_CAT_CONTROLS"] = "Steuerelemente",
    ["UITEST_BUTTON_VIEW"] = "Schaltflächenansicht",
    ["UITEST_CONTROL_VIEW"] = "Steuerelementansicht",
    ["UITEST_PREVIEW_LANG"] = "Testsprache",
    ["UITEST_HINT"] = "Dialoge und Bestätigungen öffnen das echte Fenster. Ihre Schaltflächen schließen nur. Schaltflächen- und Steuerelementzeilen zeigen das Steuerelement des Addons. Sie nehmen keinen Klick an.",
    ["UITEST_COPY_LINK"] = "Link kopieren",
    ["UITEST_COPY_TEXT"] = "Text kopieren",
    ["UITEST_PASTE"] = "Einfügen",
    ["UITEST_AUCTIONATOR"] = "Auctionator-Hinweis",
    ["UITEST_TSM"] = "TSM-Hinweis",
    ["UITEST_CATALOG_REPORT"] = "Katalogbericht",
    ["UITEST_DELETE_ROLE"] = "Rolle löschen",
    ["UITEST_DELETE_SHORTCUT"] = "Kürzel löschen",
    ["UITEST_SAMPLE"] = "Beispiel",
    ["UITEST_TOAST"] = "Hinweis",
    ["UITEST_TOAST_INSTANCE"] = "Instanz-Hinweis",
    ["POPUP_TRIM"] = "Akzentrand an Popups",
    ["DROP_SHADOW"] = "Schlagschatten",
    ["TITLE_BAR_FILL"] = "Titelleiste füllen",
    ["TITLE_BAR"] = "Titelleiste",
    ["TITLE_BAR_NORMAL"] = "Normal",
    ["TITLE_BAR_THIN"] = "Schmal",
    ["HUB_NAV"] = "Navigation",
    ["HUB_NAV_DESC"] = "Dropdowns oder Reiter oben im Fenster.",
    ["HUB_NAV_DROPDOWNS"] = "Dropdowns",
    ["HUB_NAV_TABS"] = "Reiter",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "Dieses Addon kann im Kampf nicht geladen werden - versucht es nach dem Kampf erneut.",
    ["LOAD_FAIL_OPTED_OUT"] = "Dieses Addon ist für diesen Charakter weich deaktiviert - aktiviert es zuerst unter Funktionen verwalten.",
    ["LOAD_FAIL_UNKNOWN"] = "Dieses Addon konnte nicht geladen werden.",

    ["HOME_TAB"] = "Start",
    ["SEARCH_NO_RESULTS"] = "Keine passenden Einstellungen oder Funktionen.",
    ["PROFILES_SUBTAB"] = "Profile",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "UI- und Addon-Einstellungen",
    ["PROFILES_SETTINGS_DESC"] = "Speichert Design, Sprache, Overlays, Portal-Einstellungen und alle QoL-Schalter von OneWoW. Exportieren, um dein Setup zu teilen, oder von einem anderen Spieler importieren.",
    ["PROFILES_NAME"] = "Profilname",
    ["PROFILES_SAVE"] = "Profil speichern",
    ["PROFILES_IMPORT_PROFILE"] = "Profil importieren",
    ["PROFILES_IMPORT"] = "Importieren",
    ["PROFILES_EMPTY"] = "Noch keine Profile. Speichere oben eines.",
    ["PROFILES_DEFAULT_BADGE"] = "Account-Standard - aktualisiert sich selbst",
    ["PROFILES_ACTIVE"] = "Aktiv",
    ["PROFILES_UPDATED"] = "Aktualisiert: %s",
    ["PROFILES_SAVED_AT"] = "Gespeichert: %s",
    ["PROFILES_CORE"] = "Kern",
    ["PROFILES_CORE_DETAIL"] = "Kern (%s)",
    ["PROFILES_QOL"] = "QoL (%d Module)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Exportieren",
    ["PROFILES_LOAD"] = "Laden",
    ["PROFILES_RESTORE_NOW"] = "Jetzt wiederherstellen",
    ["PROFILES_SELECT_ALL"] = "Alles auswaehlen",
    ["PROFILES_DELETE_TITLE"] = "Profil loeschen",
    ["PROFILES_DELETE_MSG"] = "Einstellungsprofil %s loeschen? Das laesst sich nicht rueckgaengig machen.",
    ["PROFILES_NAME_EMPTY"] = "Der Profilname darf nicht leer sein.",
    ["PROFILES_NAME_RESERVED"] = "Der Name %s ist reserviert.",
    ["PROFILES_SAVED_OK"] = "Einstellungsprofil gespeichert: %s",
    ["PROFILES_IMPORTED_OK"] = "Einstellungsprofil importiert: %s",
    ["PROFILES_IMPORT_FAIL"] = "Import fehlgeschlagen: %s",
    ["PROFILES_EXPORT_TITLE"] = "Profil exportieren: %s",
    ["PROFILES_EXPORT_HINT"] = "Alles auswaehlen und kopieren (Strg+A, Strg+C), um dieses Profil zu teilen:",
    ["PROFILES_EXPORT_FILE"] = "-- OneWoW-Einstellungsprofil\n-- Version: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "UI- und Addon-Einstellungsprofil importieren",
    ["PROFILES_IMPORT_HINT"] = "Exportierte Profildaten unten einfuegen und dann Importieren:",
    ["PROFILES_ERR_EMPTY"] = "Leere Eingabe",
    ["PROFILES_ERR_PARSE"] = "Lesefehler",
    ["PROFILES_ERR_EXEC"] = "Ausfuehrungsfehler",
    ["PROFILES_ERR_FORMAT"] = "Ungueltiges Format",
    ["PROFILES_ERR_UNKNOWN"] = "Unbekannter Fehler",
    ["PROFILES_IMPORTED_NAME"] = "Importiert",
    ["PROFILES_IMPORTED_DEFAULT"] = "Importierter Standard",
    ["PROFILES_CHAR_TITLE"] = "Charakter-Sicherung",
    ["PROFILES_CHAR_DESC"] = "Sichert das komplette Setup deines Charakters: Tastenbelegungen, Makros, Spieleinstellungen, aktive Addons und alle OneWoW-Daten. Exportieren, um es auf Twinks wiederherzustellen oder zu teilen.",
    ["PROFILES_CHAR_KEYBINDS"] = "Tastenbelegung",
    ["PROFILES_CHAR_ACC_MACROS"] = "Account-Makros",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Charakter-Makros",
    ["PROFILES_CHAR_GAME"] = "Spieleinstellungen",
    ["PROFILES_CHAR_ADDON_SET"] = "Addon-Satz",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Addon-Einstellungen",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Noch keine Charakterprofile.",
    ["PROFILES_CHAR_SAVED_BY"] = "Gespeichert von %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Tastenbelegung (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Account-Makros (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Charakter-Makros (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Addons (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Addon-Einstellungen (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Wiederherstellen",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Charakterprofil loeschen",
    ["PROFILES_CHAR_DELETE_MSG"] = "Charakterprofil %s loeschen? Das laesst sich nicht rueckgaengig machen.",
    ["PROFILES_CHAR_SAVED_OK"] = "Charakterprofil gespeichert: %s",
    ["PROFILES_CHAR_DELETED"] = "Charakterprofil geloescht: %s",
    ["PROFILES_CHAR_RESTORED"] = "Charakterprofil wiederhergestellt: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "Ein UI-Neuladen ist noetig, damit die Aenderungen gelten.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Neuladen noetig",
    ["PROFILES_CHAR_RELOAD_MSG"] = "Ein UI-Neuladen ist noetig, damit die wiederhergestellten Einstellungen gelten. Jetzt neu laden?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Jetzt neu laden",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Profil wiederherstellen: %s",
    ["PROFILES_CHAR_SELECT"] = "Was soll wiederhergestellt werden:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Alles auswaehlen und kopieren (Strg+A, Strg+C), um dieses Profil zu teilen:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- OneWoW-Charakterprofil\n-- Version: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Charakterprofil importieren",
    ["PROFILES_CHAR_IMPORTED"] = "Charakterprofil importiert: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Makro-Limit erreicht, uebersprungen: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Profilname fehlt",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d Tastenbelegungen",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d Account-Makros",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d Charakter-Makros",
    ["PROFILES_CHAR_N_GAME"] = "%d Spieleinstellungen",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d Aenderungen am Addon-Satz",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d Addon-Einstellungen",
    ["MANAGE_FEATURES_SUBTAB"] = "Funktionen verwalten",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Rollen & Twinks",
    ["ROLES_ALTS_TITLE"] = "Rollen & Twinks",
    ["ROLES_ALTS_DESC"] = "Erstelle Rollen (z. B. Handwerker oder Mains), weise ihnen Charaktere zu und verwalte, welche Charaktere OneWoW verfolgt. Rollen ermöglichen Tooltips, Alt-Informationen nur für die Charaktere anzuzeigen, die dich interessieren.",
    ["ROLES_ALTS_NEED_AT"] = "Rollen und Alts setzen OneWoW AltTracker voraus.",
    ["ROLES_ALTS_INSTALL"] = "Installieren",
    ["ROLES_SECTION"] = "Rollen",
    ["ROLES_SECTION_DESC"] = "Gruppiere deine Charaktere in benannte Rollen. Ein Charakter kann beliebig vielen Rollen angehören. Tooltips mit Alt-Einschränkung können diese Rollen nutzen.",
    ["ROLE_PRIORITY_DESC"] = "Unter \"Funktionen verwalten\" gilt für jede Funktion die erste Rolle, die sie festlegt. Charaktereinstellungen haben Vorrang vor Rollen.",
    ["ROLE_MOVE_UP"] = "Rolle nach oben verschieben",
    ["ROLE_MOVE_DOWN"] = "Rolle nach unten verschieben",
    ["ROLES_NEW_BTN"] = "+ Neue Rolle",
    ["ROLES_NONE"] = "Noch keine Rollen. Erstelle eine, um loszulegen.",
    ["ROLES_MEMBER_COUNT"] = "%d Charakter(e)",
    ["ROLES_ASSIGN_BTN"] = "Zuweisen",
    ["ROLES_NEW_TITLE"] = "Neue Rolle",
    ["ROLES_RENAME_TITLE"] = "Rolle umbenennen",
    ["ROLES_NAME_LABEL"] = "Rollenname",
    ["ROLES_DELETE_CONFIRM"] = "Rolle \"%s\" löschen? Charakterdaten bleiben erhalten; nur die Rollenzuordnung wird entfernt.",
    ["ROLES_ASSIGN_NONE"] = "Keine Charaktere gefunden.",
    ["CHAR_LIST_TITLE"] = "Charakterlisten",
    ["CHAR_LIST_DESC"] = "Wähle, was OneWoW bei der Charakterauswahl anzeigt. Namen sind immer sichtbar, bei gleichen Namen auch der Realm. Gildenmitglieder erscheinen nur dort, wo du andere Spieler auswählen kannst.",
    ["CHAR_LIST_GUILD"] = "Gildenmitglieder einbeziehen",
    ["CHAR_LIST_COLOR"] = "Klassenfarben in Listen verwenden",
    ["CHAR_LIST_REALM"] = "Realm anzeigen",
    ["CHAR_LIST_LEVEL"] = "Stufe anzeigen",
    ["CHAR_LIST_RANK"] = "Gildenrang anzeigen",
    ["CHARS_SECTION"] = "Charaktere",
    ["CHARS_SECTION_DESC"] = "Jeder Charakter, für den OneWoW Daten hat. Wähle Charaktere, die du im Spiel gelöscht oder umbenannt hast, und entferne sie aus allen OneWoW-Datenbanken. Danach folgt ein UI-Reload.",
    ["CHARS_NEED_ALTTRACKER"] = "Lade AltTracker, um Charaktere anzuzeigen und zu verwalten.",
    ["CHARS_REMOVE_BTN"] = "Ausgewählte entfernen",
    ["CHARS_COUNT"] = "%d Charaktere in allen Datenbanken gefunden",
    ["CHARS_NONE"] = "In keiner Datenbank wurden Charaktere gefunden.",
    ["CHARS_ROLES_LABEL"] = "Rollen:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Entfernen bestätigen",
    ["CHARS_REMOVE_CONFIRM"] = "%d Charakter(e) dauerhaft aus ALLEN OneWoW-Datenbanken löschen?\n\n|cFFFF6666%s|r\n\nDas kann nicht rückgängig gemacht werden. Danach folgt ein UI-Reload.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Keine Charaktere ausgewählt.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Charakterrollen, Tooltip-Alt-Filter und das Entfernen gelöschter Charaktere aus OneWoW-Datenbanken werden unter Einstellungen / %s verwaltet.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Rollen & Twinks öffnen",
    ["HOME_STANDALONE_ADDONS"] = "Eigenständige Addons",
    ["HOME_STATUS_NOT_FOUND"] = "Nicht gefunden",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Aktivieren über",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Diese Ansicht kombiniert Daten aus mehreren Addons. Aktiviert unter \"Funktionen verwalten\" eine der folgenden Quellen, um Gegenstände zu sehen.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "Bald verfügbar",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Klicken, um OneWoW umzuschalten",
    ["MINIMAP_MODULES_LOADED"] = "%d Module geladen",
    ["MINIMAP_RIGHT_CLICK"] = "Rechtsklick für Optionen",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Strg+C drücken zum Kopieren",
    ["COPYPASTE_HINT_COPY_MAC"] = "Cmd+C drücken zum Kopieren",

    ["WIZARD_TITLE"] = "Willkommen bei OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Anwenden auf:",
    ["MANAGE_SCOPE_ALL"] = "Alle Charaktere",
    ["MANAGE_INHERIT"] = "Abweichungen zurücksetzen",
    ["MANAGE_CUSTOMIZED"] = "Angepasst",
    ["MANAGE_ROLE_PREFIX"] = "Rolle: %s",
    ["MANAGE_OFFLINE_HINT"] = "Gespeicherte Einstellungen gelten ab der nächsten Anmeldung. In WoW deaktivierte Addons musst du in der Addonliste aktivieren.",
    ["MANAGE_SCOPE_HELP"] = "Charaktere übernehmen Einstellungen zuerst von Rollen, dann von \"Alle Charaktere\". Mit \"Abweichungen zurücksetzen\" stellst du beim Anwenden die geerbten Einstellungen wieder her.",
    ["MANAGE_RESET_PENDING"] = "Beim Anwenden werden die Abweichungen zurückgesetzt.",
    ["MANAGE_ROLE_MISSING"] = "Diese Rolle wurde gelöscht. Wähle ein anderes Ziel.",
    ["MANAGE_CURRENT"] = "%s (aktuell)",
    ["MANAGE_KEEP_EDITS"] = "Nur deine ungespeicherten Änderungen auf die neue Auswahl übertragen oder sie verwerfen?",
    ["MANAGE_ROLE_HINT"] = "Diese Rolle hat Vorrang vor \"Alle Charaktere\". Höher eingestufte Rollen und individuelle Einstellungen haben weiterhin Vorrang. Änderungen gelten ab der nächsten Anmeldung.",
    ["MANAGE_ACCOUNT_HINT"] = "Dies sind die Standardeinstellungen für alle Charaktere. Abweichende Rollen- und Charaktereinstellungen bleiben erhalten.",
    ["WIZARD_HERO_TITLE"] = "Stellt euer OneWoW-Setup zusammen",
    ["WIZARD_HERO_SUBTITLE"] = "Wählt die Addons, die ihr wirklich nutzt. OneWoW verwaltet die unterstützenden Datenmodule.",
    ["WIZARD_HERO_DESC"] = "Beginnt mit einer Voreinstellung und passt dann jede Funktionskarte an. Nicht angehakte Addons sind nach dem Neuladen vollständig deaktiviert und nutzen weder Speicher, CPU noch SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Intelligenter Einrichtungsassistent",
    ["WIZARD_PRESET_MINIMAL"] = "Minimal",
    ["WIZARD_PRESET_MANUAL"] = "Manuell",
    ["WIZARD_APPLY_TOOLTIP"] = "Ohne Neuladen anwenden. Das erneute Aktivieren einer weich deaktivierten Funktion lädt sie jetzt. Nicht angehakte Funktionen werden beim nächsten Neuladen oder Login nicht mehr geladen.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Nutzt Anwenden & Neuladen: Das erneute Aktivieren eines in WoWs Addon-Liste deaktivierten Addons erfordert ein Neuladen.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "Keine ausstehenden Änderungen zum Anwenden.",
    ["WIZARD_APPLY_RELOAD"] = "Anwenden & Neuladen",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Schreibt die Änderungen in WoWs Addon-Liste und lädt jetzt neu. Nutzt dies, um eine Funktion in WoWs Liste vollständig zu deaktivieren oder eine dort deaktivierte wieder zu aktivieren.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "Kein Neuladen nötig. Nutzt Anwenden oder die Schaltfläche Addon laden je Zeile für weiches Aktivieren/Deaktivieren.",
    ["WIZARD_LOAD_ADDON"] = "Addon laden",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Diese Funktion jetzt laden, ohne Neuladen.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Daten-Addons laden",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Diese Funktion und ihre ausgewählten Daten-Addons jetzt laden, ohne Neuladen.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "Nicht erneut anzeigen",
    ["WIZARD_GROUP_FEATURES"] = "Kernfunktionen",
    ["WIZARD_SUMMARY_SELECTED"] = "Ausgewählte Addons",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Datenmodule",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "Questdatenbank und Abschlussverfolgung für diese Erweiterung und die vorherige.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Questdaten von Classic bis Dragonflight. Wird geladen, wenn ihr ältere Erweiterungen durchsucht, alle Quests sucht oder Questbelohnungen nachschlagt.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "NSCs, Laeden, Begegnungen und Item-Search-Verkaufsdetails.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Gegenstandnamen und -identitaet fuer Gegenstandsuche, Journalbeute, Haendler und Rezepte.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Orte, NSCs, Quests, Gegenstaende und Kartenpins fuer diese Erweiterung. Ein Catalog-Tab laedt diese Daten. Ein Thema abwaehlen, um es zu ueberspringen.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Nicht zugeordnete Catalog-Zeilen. Sie wandern in eine Erweiterung, sobald wir eine kennen.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Questarchiv deaktivieren",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "Im Catalog:\n• Quests von Classic bis Dragonflight fehlen im Quest-Tab, in der Suche und bei Item-Search-Belohnungen\n\nDiese Erweiterung und die vorherige funktionieren weiter über das Quest-Paket.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Catalog deaktivieren",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog selbst:\n• Alle Catalog-Reiter leer\n• Keine Erweiterungs-, Sonstiges- oder Berufsdaten werden geladen\n\nAnderswo:\n• ESC- und AFK-Zonenkarten haben keine Gebiets- oder Instanzdaten\n• Gegenstandstooltips zeigen keine Drop-, Haendler-, Quest- oder Rezeptquellen\n• Das QoL-Berufe-Fenster hat keine Catalog-Rezeptdaten\n• ShoppingList-Herstellung, Auftraege und Rezeptauswahl sind leer\n• AltTracker-Berufsortungen und Rezeptwissen sind eingeschraenkt\n\nVerwende Uebernehmen & Neu laden, um Catalog aus dem Speicher zu nehmen, wenn es in dieser Sitzung schon geladen wurde.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Gegenstanddatenbank deaktivieren",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "In Catalog:\n• Gegenstandsuche-Namen und -Zeilen duennen sich aus\n• Journalbeute, Haendlerbestand und Rezeptzeilen verlieren mitgelieferte Gegenstandnamen bis zur Live-Fuellung\n\nAnderswo:\n• QoL Gegenstand-Tracker und andere Flaechen, die Gegenstandidentitaet verknuepfen, warten auf Live-Namen",
    ["WIZARD_SUMMARY_RELOAD"] = "Neuladestatus",
    ["WIZARD_SUMMARY_PENDING"] = "Ausstehende Änderungen",
    ["WIZARD_RELOAD_TEXT"] = "Funktionsauswahl gespeichert. UI neu laden, um anzuwenden?",
    ["WIZARD_RELOAD_NOW"] = "Jetzt neu laden",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Charakterübergreifendes Dashboard für Fortschritt, Gold, Berufe, Bank, Auktionen und Sperren.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Enzyklopaedie der Suite: Journale, NSCs, Berufe, Quests, Gegenstandsquellen, Sammelobjekte und Behausung. Andere OneWoW-Fenster nutzen diese Daten ebenfalls.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Macht Notizen für Charaktere, Spieler, NSCs, Gebiete, Gegenstände und OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Eigene Markierungen auf Weltkarte und Minikarte. Blendet Tab, Symbole und Hinzufuegen-Menues aus. Gespeicherte Pins bleiben.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Erstellt eigene Verfolgungslisten, Anleitungen, Tägliche, Wöchentliche und Aufgaben.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Funktionspaket für Autoplündern, Autoreparatur, Koordinaten, Reittiere, Panels und Interface-Schalter.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Einheitliche Oberfläche für Taschen, Bank und Gildenbank mit Kategorien, Sortierung und Imports.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Einkaufs- und Handwerksmateriallisten mit Berücksichtigung von Berufen und Twink-Inventar.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Automatisiert Gold- und Gegenstandstransfers zwischen eurem Charakter und der Kriegsmeutenbank.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Ersetzt den Briefkasten mit selektivem Abholen, Adressbuch und Sendungen an Twinks.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Entwicklerwerkzeuge zur Fensterinspektion, für Ereignisse, Fehler, globale Variablen und Atlas-Durchsuchung.",

    ["HOME_COMMAND_OPTIONS"] = "Befehlsoptionen",
    ["HOME_SUMMARY_FORMAT"] = "%d Addons geladen | %d brauchen Aufmerksamkeit",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d Addons geladen | %d braucht Aufmerksamkeit",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s ist aktiviert, aber nicht geladen. Lade es unter Funktionen verwalten.",
    ["HOME_ATTENTION_RELOAD"] = "%s ist aktiviert. Du hast Änderungen und musst die UI neu laden, um sie anzuwenden.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s läuft ohne %s. Einige Funktionen sind eingeschränkt - siehe Funktionen verwalten.",
    ["HOME_ATTENTION_BROKEN"] = "%s kann nicht geladen werden: %s",
    ["HOME_ATTENTION_DISMISS"] = "Verwerfen",
    ["HOME_NOT_INSTALLED"] = "Nicht installiert",
    ["FEATURE_GET_MISSING"] = "%s ist nicht installiert. Kopiere den CurseForge-Link, installiere es und lade die UI neu.",
    ["FEATURE_GET_PACK_MISSING"] = "%s ist nicht installiert. Es gehört zu %s. Kopiere den CurseForge-Link, installiere es und lade die UI neu.",
    ["FEATURE_GET_DISABLED"] = "%s ist installiert, aber ausgeschaltet. Aktiviere es, um es zu nutzen.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s ist in der Addon-Liste deaktiviert. Aktiviere es und lade die UI neu. Du kannst auch den CurseForge-Link kopieren, um es neu zu installieren.",
    ["FEATURE_GET_NOT_LOADED"] = "%s ist aktiviert, aber nicht geladen. Lade es jetzt.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s konnte nicht geladen werden: %s",
    ["FEATURE_GET_LINKS"] = "Links",
    ["FEATURE_GET_COPY"] = "Kopieren",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Noch kein Link",
    ["FEATURE_GET_RELOAD_HINT"] = "Kopiere unten einen Link, installiere das Addon und lade die UI neu.",
    ["HOME_WHATS_NEW"] = "Neuigkeiten",
    ["WHATS_NEW_TITLE"] = "Neuigkeiten - %s",
    ["WHATS_NEW_DONT_SHOW"] = "Erst wieder anzeigen, wenn ein Addon aktualisiert wird",
    ["WHATS_NEW_NO_NOTES"] = "Keine Hinweise für diese Version.",
    ["WHATS_NEW_UPDATED"] = "Aktualisiert",
    ["WHATS_NEW_FOOTER"] = "Die Liste oben enthält jede Änderung für dieses Addon. Die Schaltfläche Versionshinweise öffnet die Wiki-Kopie.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Versionshinweise",
    ["WHATS_NEW_H_HOME_BODY"] = "\"Benötigt Aufmerksamkeit\" auf Start listet nur echte Probleme (Versionskonflikt, Ladefehler, fehlende Datenpakete) - nicht Funktionen, die ihr absichtlich ausgeschaltet habt. Nicht kritische Einträge könnt ihr verwerfen.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Slash-Befehle",
    ["WHATS_NEW_H_SLASH_BODY"] = "Einige Chatbefehle haben sich geändert. Wenn du die alten Namen in Makros genutzt hast, passe sie an. Taschenleiste ist /1wbb. Text kopieren ist /1wcopytext oder /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Hub-Suche",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Tippe in das Suchfeld in der OneWoW-Titelleiste, um eine Einstellung, Funktion oder ein Fenster zu öffnen. Kurze Fragen funktionieren: versuche popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Optionen",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "Ein/Aus-Steuerungen sind ein einzelner Knopf, der den aktuellen Status zeigt (sanftes Grün Ein, gedämpftes Aus mit rotem Text). Umschaltzeilen setzen Titel und Beschreibung links und Ein/Aus rechts - in Bags, QoL-Features, Tooltips und mehr.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Portale",
    ["WHATS_NEW_H_PORTALS_BODY"] = "ESC-Portale behalten das Saison-1-Flyout und fügen eine Saison-2-Reihe hinzu, die ihr ein- oder ausblenden könnt. Dungeon-Teleports von Saison 2 von Midnight sind enthalten. Unbekannte Portale können abgedunkelt erscheinen, und ihr könnt ESC-Symbole in den Optionen oder bei geöffnetem Menü skalieren.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Tooltips",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "Item Tracker listet unter Wo ihr es herbekommt keine versteckten oder internen Quests mehr und zeigt auf diesen Zeilen keine Quest- oder Erfolgs-IDs mehr. Wenn Catalog an ist, die Daten aber nicht im Speicher sind, steht dort Katalogdaten nicht geladen.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "Berufsrezepte sind aktuell von Classic bis Midnight (Patch 12.1), mit Materialien, Fertigkeitsrängen und wo ihr ein Rezept lernt, wenn wir es wissen. Namen folgen eurer Spielsprache. Hab/Brauche-Anzahlen, Zur Hand und Habe Materialien gelten weiterhin, wenn Storage verfügbar ist.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "Quests laden mit jeder Erweiterung, die ihr einschaltet. Classic bis Midnight (Patch 12.1) haben die Pins und den Text, die wir haben. Eine Quest zu oeffnen, Erweiterung oder Abschlussfilter zu wechseln, mit Questgebern zu sprechen und Belohnungen abzugeben haengt nicht mehr. Klickt den Geber- oder Abgabenamen, um diese Person in Catalog-NSCs zu oeffnen. Eine Quest, die ihr annehmt und die wir nicht mitgeliefert haben, wird gespeichert.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "Der Vendors-Tab listet Händler von Classic bis Midnight, bevor ihr sie besucht. Namen, Zonen und Gegenstandsnamen füllen sich, während ihr hinsieht, und Goldpreise erscheinen bei normalen Ladenwaren. Dekor-, Quartiermeister-, PvP-, Gilden- und Tiefen-Händler werden mit einem Typ ausgeliefert. Einen Händler zu öffnen füllt weiterhin den Rest. Filtert nach Erweiterung, Zone, Währung oder Typ.",
    ["WHATS_NEW_H_MAIL_BODY"] = "Am Briefkasten wechselt WoW UI / One UI zum Standard-WoW-Briefkasten und zurück, ohne Post auszuschalten. WoW UI überspringt Auto-Einsammeln und den automatischen Versand. /1wmail oder die Minikarte bringt euch zurück zu One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Auto-Reittier",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Auto-Reittier pausiert im Kampf und in anderen aura-beschränkten Situationen, erkennt Verstohlenheit ohne geheime Stärkungszauber zu scannen und löst keinen Fehler mehr aus, wenn Auradaten eingeschränkt sind. Spieler-Reittiere-Tooltips nutzen denselben Schutz.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Journal-Beute entspricht dem Abenteuerführer. Weltkarten listen Weltbosse und Weltrare mit eigener Beute, plus Erkunden- und Abenteurer-Erfolge dieser Erweiterung. Instanztyp listet auch Zonen und Städte. Der Welthub bleibt die volle Liste; eine Nadel auf Rare, Boss oder Erfolg öffnet die Karte dieses Orts, wenn die Zone bekannt ist. Städte und Außengebiete jeder Erweiterung kommen mit Journal. Karten zeigen Bosse, Rare, Gegenstände und Erfolge. Ein Drop von mehreren Rares steht auf jedem Rare. Extra-Drops mit bekanntem Boss oder Rare sitzen auf dieser Begegnung; der Rest bleibt unter Allgemeine Beute. Quellen-Symbole kennzeichnen Abenteuerführer oder mitgelieferte OneWoW-Daten. Wenn AllTheThings geladen ist, zeigt Journal ATT erkannt und kann hinzufügen, was es live hat. Tiefen bleiben bei The War Within und Midnight, mit dem Filter für großzügige Tiefen. Journal und Karten öffnen ohne Hänger.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "Unter Taschen-Einstellungen >> Allgemein könnt ihr Taschen, Bank (persönlich und Kriegsmeute gemeinsam) und Gildenbank unabhängig ersetzen. Mit #disenchantable (#de) findet ihr Gegenstände, die entzaubert werden können, und mit #midnights1 / #midnights2 Ausrüstung von Saison 1 und Saison 2 von Midnight.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Handwerksauftrage",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Ihr liefert zeigt Reagenzien, die Ihr schon habt. Aktiviert Nur noch benotigte Materialien anzeigen, um sie auszublenden. Die Spalte Gold kann nur Gold zeigen. Zeigt auf eine Zeile für Silber und Kupfer. Die Option liegt unter Spalten.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Symbolbrowser",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "Unter QoL-Funktionen gibt es den Symbolbrowser. Damit lassen sich Symbole für Makros, Banktabs, Gildenbanktabs, Ausrüstungssets und Transmog-Outfits suchen und filtern.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Progress-Schlachtzuge zahlen Bosse aus Schlachtzugszuweisungen und dem Abenteuerfuhrer. Die Gezeitengebundene Grotte zahlt den wochentlichen Welt-Abschluss. Mythisch+-Spalten nutzen die Karten dieser Saison, damit Bestzeiten ohne englische Namen erscheinen.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Der Start eines Bosskampfes in einem älteren Dungeon oder Schlachtzug verursacht keinen Fehler mehr.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "Der Wegpunktpfeil unter QoL wählt, wohin ein Klick eine Koordinate schickt: den Blizzard-Kartenpin oder TomTom, wenn das Addon aktiv ist. TomTom zeigt Nicht erkannt, bis es geladen ist. Dieselbe Wahl gilt für Tracker-Schritte, OneWay Pins, Händler, NSCs und den Ruhestein.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Neue Funktion - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Speichert Banken, Handwerkstische, Handler und andere Orte. Die Pins bleiben mit Euren eigenen Symbolen auf Weltkarte und Minikarte. Offnet Notes >> OneWay Pins oder den OneWoW-Pin-Knopf auf der Weltkarte. Rechtsklick auf Euren eigenen Einheitenrahmen setzt einen Pin zu Euren Fuessen, Rechtsklick auf den Rahmen eines NSCs heftet diesen NSC an. Ort finden sucht NSCs in einem Gebiet. Pinliste in der Zone (standardmaessig an) oeffnet eine Liste der Pins mit Im angehefteten Fenster zeigen. Keine markierten Pins, keine Liste. Die Liste funktioniert auch ohne Notiz. Ziehe sie an eine eigene Position oder bewege den Mauszeiger über die Liste und wähle An Gebietsnotizen andocken, damit sie einer angehefteten Gebietsnotiz folgt. Minikarten-Pin-Animationen sind standardmaessig aus. OneWay Pins schaltet ihr in Funktionen verwalten unter Notes ein oder aus. Karten-, Klick- und Groessenoptionen liegen im OneWay-Pins-Einstellungsfenster. Kartenklick-Menue koennt ihr dort ausschalten. Ist es an, ist das Hinzufuegen auf der Weltkarte standardmaessig STRG-Rechts.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Pin-Pakete",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Fasst OneWay Pins in einem Paket zusammen. Eine Zeile im Pins-Tab steht für die ganze Gruppe. Importierte Pakete lassen sich wie selbst erstellte bearbeiten: Pins hinzufügen, löschen, umbenennen und umsortieren. Rechtsklick auf Pin oder Paket für mehr. Schaltet ein Paket aus, um alle Pins darin auf der Karte auszublenden. Setzt ein Paket-Aussehen oder gebt einem Pin ein eigenes Symbol, einen Hintergrund und einen Effekt. Importiert oder exportiert eine Paketzeichenfolge oder sendet einen Pin in ein Paket.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Aktualisierte Datenbank",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Home und Funktionen verwalten listen Catalog-Daten nach Erweiterung, plus Sonstiges und Berufe. Eine Erweiterung gilt fuer jeden Catalog-Tab. Zonen, NSCs, Quests oder Gegenstandssuche laden diese Daten beim Oeffnen. Ein Thema unter einer Erweiterung abwaehlen, wenn dieser Tab sie ueberspringen soll.",
    ["WHATS_NEW_H_ESC_TITLE"] = "ESC-Menue",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC zeigt jetzt Charakterkarte, Zonenkarte und Portale. Post, Haltbarkeit und Auktionshinweise liegen auf der Charakterkarte: zeigen fuer Details, klicken zum Oeffnen. Die Zonenkarte behalt die Gegenstandsalarm-Symbole; zeige auf Notizen fuer die Zonennotiz. Ist der Zonenkatalog nicht geladen, sagt die Karte das: Linksklick oeffnet die Zone trotzdem, Rechtsklick laedt das Paket und aktualisiert die Karte. AFK und Instanzhinweise nutzen denselben Hinweis. Warnungen und der extra Zonennotizblock sind weg.",
    ["WHATS_NEW_H_AFK_TITLE"] = "AFK-Panel",
    ["WHATS_NEW_H_AFK_BODY"] = "Euer Charakter auf dem AFK-Bildschirm bleibt in der mittleren Lücke und verdeckt die Charakter-, Zonen- und Info-Karten nicht mehr. Die Wochenaufgaben für Verzauberkunst, Bergbau, Kräuterkunde und Kürschnerei gelten nach der Abgabe als abgeschlossen.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Sammelobjekte und Behausung",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog hat neben der Gegenstandssuche die Reiter Sammelobjekte und Behausung. Sammelobjekte listen Transmog, Reittiere, Haustiere und Spielzeuge mit aktuellem Sammelstatus. Behausung listet Dekoration und Besitzzahlen. Ein Klick auf Handler, Drop oder Quest oeffnet den passenden Catalog-Reiter.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Katalog - NSCs",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "Der Katalog-Reiter NSCs listet Laeden, Lehrer, Questgeber, Seltene und Bosse. Begegnungskarten zeigen Typ, Kill-Quest, zugehoerige Quests, Beute und Ort. Klickt eine Quest, Beute anzeigen oder einen Ort, um zu Quests, Zonen oder der Karte zu springen.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Einkaufsliste - Farmen",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "Die Einkaufsliste hat jetzt einen Farmen-Tab: eine accountweite Liste, gruppiert nach Herkunftsort. Ein Haendlerhinweis und die Auktionshaus-Suche zeigen, wann ihr statt Farmen kaufen koennt. Die Farmen-Absicht bei Notes-Sammelstucken setzt den Gegenstand auf die Farmliste, wenn wir die ID kennen.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "Post und Einkaufsliste zeigen dieselbe Liste mit Schnellsendungen und erweiterten Sendungen. Du kannst beide Arten an beiden Orten erstellen und bearbeiten. Neue Schnellsendungen prüfst du standardmäßig am OneWoW-Briefkasten. Wähle zum Senden Aktivität >> Verarbeiten.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Minimap-Button-Sammler",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "Die OneWoW-Minimap-Reihe kann Mail-, Settings- und Portals-Schalter hinzufugen. Jeden in den Sammler-Einstellungen ein- oder ausschalten. Rechtsklick auf das OneWoW-Symbol bietet auch Mail offnen, wenn Mail geladen ist.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Update-Hinweis",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Wenn jemand in deiner Nähe eine neuere OneWoW-Version hat, sagen dir eine Chatzeile, ein Popup und Start > Benötigt Aufmerksamkeit Bescheid. Download über CurseForge oder onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Zurück und Vor",
    ["WHATS_NEW_H_NAV_BODY"] = "Die OneWoW-Titelleiste hat jetzt Zurück und Vor. Sie merken sich die letzten Bereiche und Tabs dieser Sitzung sowie die Quest, den NSC oder Händler, den du angesehen hast. Das Schließen des Fensters löscht die Spur.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Auktionen",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Hinweise auf abgelaufene Auktionen zählen nur Angebote, die noch im Auktionshaus oder in der Post warten, nicht jeden abgelaufenen Eintrag in der Historie. Volle Scans starten, sobald Preisdaten bereit sind, statt bei Waiting for auction data zu bleiben.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - AH-Preise",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "Gespeicherte Auktionspreise aus einem Scan, der zu früh endete, wurden gelöscht, auch die Zeilen mit dem gleichen Goldpreis. Öffne das Auktionshaus und scanne erneut. Der Scan wartet auf die vollständige Liste. Nach 5 Minuten kannst du erneut starten. Innerhalb von 15 Minuten kommt zuerst eine Warnung, weil das Auktionshaus den Scan ignorieren kann.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Gegenstande",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Klicke in Gegenstande auf einen Taschen-, Bank-, Kriegsmeuten- oder Gildenort, um dieses Inventar im Bags-Explorer zu offnen. Der Bank-Tab ist weg.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Explorer",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Taschen, Bank und Explorer nutzen dieselben abgerundeten OneWoW-Flaechen. Die Fensterleisten-Einstellungen haben Explorer-Schalter fuer Suche, Kopfzeile und die Charakterliste. Der Explorer oeffnet ein gespeichertes Inventar weiter nur zum Lesen.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Questbelohnungen, die Ihr in einem Dialog erlernt, erscheinen danach als Gegenstandsquellen. Leere Quellzeilen sagen Katalogdaten nicht geladen, wenn Catalog an ist, die Daten aber nicht im Speicher sind. Das Berufsfenster öffnen verursacht keinen Fehler mehr, wenn die Tradeskills-Daten noch nicht geladen sind.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Fenstertext",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "Schaltflächen- und Beschriftungstext erscheint beim ersten Öffnen eines Fensters, auch bei Neuigkeiten und Kundenaufträgen, statt leer zu bleiben, bis diese Schriftart schon einmal benutzt wurde.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Charakterkarte",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "Die Charakterkarte kann nur Gold zeigen, ohne Silber oder Kupfer. Die Option liegt unter Charakterkarte in den Einstellungen von ESC-Menüpanel.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Quest-Automatisierung",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "Quest-Automatisierung kann UMSCHALT, STRG oder ALT verlangen, bevor Auto-Annahme, Abgabe oder Quest-Gespräch laufen. Bleibt sie aus, überspringt das Halten dieser Taste diese Aktionen, auch die Abgabe.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "Jede Sendung hat unter dem Ziel die Wahl Andere Realms. Senden bleibt unverändert. Sendung abbrechen sendet nichts, wenn jemand außerhalb dieser Realm-Gruppe den ganzen Brief nicht annehmen kann, und Aktivität nennt wen. Nur Kriegsmeute-Gegenstaende schickt dieser Realm-Gruppe weiterhin den ganzen Brief und Kriegsmeute-Gegenstände an Eure Charaktere auf anderen Realms.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "Die Questliste enthält die Quests aus dem neuesten Retail-Update.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Queststatus",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "Das Symbol in der Questliste ist der stärkste Status: für deine Kriegsmeute abgeschlossen, hier abgeschlossen, aktiv auf diesem Charakter, von einem verfolgten Twink abgeschlossen, auf einem verfolgten Twink aktiv oder noch nicht begonnen. Eine rote Markierung bedeutet, dass noch ein weiterer Status gilt. Zeige auf das Symbol, um zu sehen, welche gelten. Der Favoritenstern sitzt in der Mitte rechts.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Questdialoge",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Questdialoge melden keinen Fehler mehr, wenn Catalog ausgeschaltet ist.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Der Forever-Katalog listet jetzt Zonen, Quests, Gegenstände, NSCs und Rezepte dieses Spiels. Alt Tracker zeichnet deine Charaktere auf Forever auf. Mythisch+, Große Schatzkammer und andere Retail-Spalten bleiben bei Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Aktuelle Erweiterung",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog lädt nur die Erweiterung, in der du dich befindest. Die Tabs öffnen schneller und brauchen weniger Speicher. Wähle in einem Filter eine Erweiterung oder Alle, oder gib in der Gegenstandssuche mindestens zwei Buchstaben ein, um den Rest zu laden. In dieser Zone listet weiterhin jeden Dungeon, Schlachtzug und jede Tiefe auf deiner Karte.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Kartenmarkierungen",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins listet die Schätze, Rares, Händler, Glyphen, Feiertage, Portale und die anderen Pin-Arten jeder Erweiterung als eigenes Paket. Schalte ein Paket im Pins-Tab an oder aus. Pakete für Erweiterungen, die du noch nicht benutzt hast, starten aus. Eigene Pins bleiben unverändert. Ziehe die Pinliste, um sie zu lösen und ihre Position zu speichern. Bewege den Mauszeiger über die Liste, um An Gebietsnotizen andocken wieder einzuschalten.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Midnight-Pinpakete",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins listet nur noch Midnight-Pakete. Listen älterer Erweiterungen sind nicht enthalten. Importiere eine Paketzeichenfolge, wenn du diese Pins noch willst. Eigene Pins bleiben unverändert.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Richte andere Charaktere ein, ohne dich umzuloggen. Wähle in den Einstellungen unter Anwenden auf eine Rolle oder einen Charakter. Unter Rollen & Twinks kannst du die Reihenfolge der Rollen ändern und die Charakterlisten ansehen.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Gestalte Symbole für Notizen, Kartenpins, Overlays und mehr. Du kannst Hintergrund, Rahmen und Symbol einzeln abrunden, animieren und einfärben. Verknüpfe Symbole mit einer Vorlage, um sie gemeinsam zu ändern, oder bearbeite eine unabhängige Kopie. Die Bildliste enthält jetzt die sortierten Symbolordner.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Suchen",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Belege Suche in den OneWoW-Tastenbelegungen, um die Suche von überall zu öffnen. Treffer zeigen zuerst den Namen, dann was es ist und wo es liegt, in Gruppen. Gegenstandstreffer zeigen den Sammlungsstatus und wo eine Kopie liegt, auch bei Twinks, Banken und Post. Ein hergestellter Gegenstand kann nennen, wer ihn fertigen kann. Die Suche findet auch Haustiere, Spielzeuge und Transmog, auch solche, die ihr nicht habt. Klicke einen Treffer, um die Beschreibung zu lesen. Klicke den Schalter, Schieberegler oder Wert, um ihn zu aendern. Alt-Klick oeffnet weiterhin die Seite. Tippe einen Einstellungsnamen, etwa Deaktivierte Addons zeigen, um die Option zu finden und zu ändern. Tippe mount für deine Reittiere, oder tippe einen Namen für Gegenstände, NSCs, Quests und Einstellungen. Der Streifen unter der Liste zeigt den gewählten Treffer.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Saisonales Wappen",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Thema - Symbol kann Saisonal nutzen. Wählt einen US-, EU- oder Asien-Feiertagssatz, schaltet den Spielkalender ein oder aus und wählt ein Ersatzwappen für ruhige Tage. Winterhauch kann im Dezember bleiben, und Weihnachten nimmt den 25. Dezember.",
    ["CMD_TOGGLE_ONEWOW"] = "OneWoW umschalten",
    ["CMD_KEYWORD_HELP"] = "Hilfe zu Suchbegriffen öffnen",
    ["CMD_OPEN_ALTTRACKER"] = "AltTracker öffnen",
    ["CMD_OPEN_NOTES"] = "Notes öffnen",
    ["CMD_OPEN_CATALOG"] = "Catalog öffnen",
    ["CMD_OPEN_TRACKERS"] = "Trackers öffnen",
    ["CMD_OPEN_BAGS"] = "Bags öffnen",
    ["CMD_BAGS_EXPORT"] = "Bags-Einstellungen exportieren",
    ["CMD_OPEN_MAIL"] = "Mail öffnen",
    ["CMD_OPEN_DD"] = "Direct Deposit öffnen",
    ["CMD_MANUAL_DEPOSIT"] = "Manuelle Einzahlung",
    ["CMD_DEPOSIT_PAUSE"] = "Einzahlung pausieren",
    ["CMD_OPEN_QOL"] = "QoL öffnen",
    ["CMD_OPEN_SL"] = "Shopping List öffnen",
    ["CMD_SL_ADD"] = "Gegenstand zur aktiven Liste hinzufügen",
    ["CMD_OPEN_DEVTOOLS"] = "DevTools öffnen",
    ["CMD_BAG_BAR"] = "Taschenleiste umschalten",
    ["CMD_COPY_TEXT"] = "Text unter dem Zeiger kopieren",

    ["RESET_UI_SECTION"] = "Fenster - Layout zurücksetzen",
    ["RESET_UI_DESC"] = "Setzt das OneWoW-Fenster auf seine Standardgröße und -position zurück.",
    ["RESET_UI_BTN"] = "Fenster zurücksetzen",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator ist nun die Quelle für Auktionshauspreise in OneWoW-Tooltips. OneWoW hat überlappende Auctionator-Tooltipzeilen deaktiviert. Scannt das AH mit Auctionator, um die Preise zu aktualisieren. Die Schaltflächen des vollständigen OneWoW-AH-Scanners sind ausgeblendet, solange diese Option an ist.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW zeigt eine TSM-Preiszeile in Tooltips an. Um doppelte Informationen zu vermeiden, öffnet TSM > Settings > Tooltip Settings und schaltet \"Enable TSM tooltips\" aus, oder löscht die einzelnen nicht benötigten TSM-Tooltipzeilen.",

    ["HOME_STATUS_ALL"] = "Für alle Charaktere aktiviert",
    ["HOME_STATUS_SOME"] = "Für einige Charaktere aktiviert",
    ["HOME_STATUS_NOTLOADED"] = "Aktiviert, aber nicht geladen. Ladet es unter Funktionen verwalten.",
    ["HOME_STATUS_PENDING_DISABLE"] = "Aktiviert und geladen, lädt aber beim nächsten Neuladen nicht.",
    ["HOME_STATUS_NONE"] = "Für diesen Charakter deaktiviert",
    ["HOME_MANAGE_POINTER"] = "Aktiviert oder deaktiviert Funktionen unter",
    ["HOME_MANAGE_LINK"] = "Funktionen verwalten",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Einige OneWoW-Addons sind veraltet und stimmen nicht mit der Kernversion %s überein. Bitte lade die komplette OneWoW-Suite erneut herunter, damit alle Addons dieselbe Version haben.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Veraltet: %s. Installiere die Suite erneut, damit alle Addons auf %s sind.",
    ["HOME_REMOTE_UPDATE"] = "Eine neuere OneWoW-Version ist verfügbar (%s). Du hast %s. Download unter onewow.net.",
    ["VERSION_CHECK_CHAT"] = "Eine neuere Version von OneWoW ist verfügbar (%s). Download unter onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "OneWoW-Update verfügbar",
    ["VERSION_CHECK_POPUP_BODY"] = "Eine neuere Version von OneWoW ist verfügbar.\n\nDu hast: %s\nNeuer: %s\n\nLade die Suite von onewow.net herunter (CurseForge oder die Zip-Datei auf der Seite).",
    ["VERSION_CHECK_DONT_SHOW"] = "Für diese Version nicht mehr anzeigen",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Herunterladen",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "Zonendatenbank",
    ["CAT_MOD_NPCDB"] = "NSC-Datenbank",
    ["CAT_MOD_ITEMDB"] = "Gegenstanddatenbank",
    ["CAT_MOD_QUESTDB_CURRENT"] = "Questdatenbank",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Questarchiv-Datenbank",
    ["CAT_MOD_TRADESKILLDB"] = "Berufsdatenbank",
    ["CAT_MOD_CATDB"] = "Katalogdaten",
    ["CAT_MOD_ERA_CLASSIC"] = "Classic",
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
    ["CAT_MOD_ERA_OTHER"] = "Sonstiges",
    ["CAT_MOD_TOPIC_HUBS"] = "Staedte und Hauptorte",
    ["CAT_MOD_TOPIC_ZONE"] = "Zonen und Dungeons",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Uebrige Begegnungen",
    ["CAT_MOD_TOPIC_NPC"] = "NSCs",
    ["CAT_MOD_TOPIC_QUEST"] = "Quests",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Kartenpins",

    ["HOME_UTILITIES"] = "Werkzeuge",
    ["HOME_SPECIAL_THANKS"] = "Besonderer Dank",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla und alle Betatester",
    ["HUB_NAV_FAVS"] = "Favs",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Favorit auswählen",
    ["SUBNAV_FAVORITE_TIP"] = "Klicke, um diese Seite zu den Favoriten hinzuzufügen oder daraus zu entfernen. Ziehe die Seiten im Reiter Favs, um ihre Reihenfolge zu ändern.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Notiz hinzufügen",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Reittierinfo hinzufügen",
    ["UNIT_CTX_MATCH_MOUNT"] = "Reittier abgleichen",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Notiz hinzufügen",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Notiz bearbeiten",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Ort aktualisieren",
    ["UNIT_CTX_ADD_WAYPIN"] = "OneWay Pin hinzufügen",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "OneWay Pin hier hinzufügen",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "NSC im Katalog öffnen",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes ist nicht geladen.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts ist nicht geladen.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "Das Ziel ist kein Spieler.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Spielernotiz existiert bereits: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Ort aktualisiert für %s (%.1f, %.1f) in %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "Der aktuelle Ort konnte nicht bestimmt werden.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s sitzt nicht auf einem Reittier.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "Ihr habt %s nicht in eurer Sammlung.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "%s kann nicht abgeglichen werden (Bewegungsgestalt).",
    ["UNIT_CTX_CANNOT_FLYING"] = "Reittierwechsel im Flug nicht möglich.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Abgeglichenes Reittier: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Reittierinfo zur Notiz für %s hinzugefügt.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Reittierinfo für %s bereits notiert.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Notiz mit Reittierinfo für %s erstellt.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Bewegungsgestalt: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Reittier: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Quelle: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Status: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "Reittier von %s konnte nicht identifiziert werden.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "OneWoW-Fenster umschalten",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "UI neu laden",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Gegenstand als Schrott markieren",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Gegenstand als geschützt markieren",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Suchen",
    ["SEARCH_HINT_CHECK"] = "Klicke den Schalter, um sie zu aendern. Alt-Klick: diese Option zeigen.",
    ["SEARCH_HINT_OPEN"] = "Klick: öffnen.",
    ["SEARCH_HINT_MOUNT"] = "Klick: beschwören.",
    ["SEARCH_HINT_CATALOG"] = "Klick: Catalog.",
    ["SEARCH_HINT_QUEST"] = "Klick: Quest.",
    ["SEARCH_HINT_NPC"] = "Klick: NSC.",
    ["SEARCH_HINT_ZONE"] = "Klick: Zone.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Klick: Erfolg.",
    ["SEARCH_HINT_USE"] = "Klick: benutzen.",
    ["SEARCH_HINT_TOYBOX"] = "Klick: Spielzeugkiste.",
    ["SEARCH_HINT_SPELL"] = "Klick: Zauberbuch.",
    ["SEARCH_HINT_TITLE"] = "Klick: Titel.",
    ["SEARCH_HINT_BAGS"] = "Klick: Taschen.",
    ["SEARCH_HINT_MAIL"] = "Klick: Post.",
    ["SEARCH_HINT_NOTE"] = "Klick: Notiz.",
    ["SEARCH_HINT_PIN"] = "Klick: Kartenpin.",
    ["SEARCH_HINT_TRACKER"] = "Klick: Fortschritt.",
    ["SEARCH_HINT_LIST"] = "Klick: Einkaufsliste.",
    ["SEARCH_HINT_CHARACTER"] = "Klick: Charakter.",
    ["SEARCH_HINT_HOUSING"] = "Klick: Behausung.",
    ["SEARCH_HINT_MOUNTS"] = "Klick: Reittiere.",
    ["SEARCH_HINT_PETS"] = "Klick: Haustier.",
    ["SEARCH_HINT_TRANSMOG"] = "Klick: Vorlagen.",
    ["SEARCH_HINT_STORAGE"] = "Klick: Gegenstände.",
    ["SEARCH_HINT_SLIDER"] = "Mit - und + ändern. Alt-Klick: diese Option zeigen.",
    ["SEARCH_HINT_DROPDOWN"] = "Wert anklicken zum Ändern. Alt-Klick: diese Option zeigen.",
    ["SEARCH_KNOWN"] = "Bekannt",
    ["SEARCH_NOT_KNOWN"] = "Nicht bekannt",
    ["SEARCH_ALT_COLLECTED"] = "Auf einem Twink gesammelt",
    ["SEARCH_DRAG"] = "Ziehen zum Verschieben.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Rechtsklick, um zu wählen, wann die Leiste bleibt.",
    ["SEARCH_IDLE_SHOW"] = "Immer anzeigen",
    ["SEARCH_IDLE_DIM"] = "Inaktiv - Abblenden",
    ["SEARCH_IDLE_HIDE"] = "Inaktiv - Ausblenden",
    ["SEARCH_IDLE_PRESS"] = "%s drücken zum Anzeigen",
    ["SEARCH_IDLE_PRESS_TWO"] = "%s oder %s drücken zum Anzeigen",
    ["SEARCH_IDLE_UNBOUND"] = "Unter %s eine Taste zum Anzeigen festlegen",
    ["SEARCH_LINE_PLACE"] = "Ort",
    ["SEARCH_LINE_BOSS"] = "Boss",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Erfolg",
    ["SEARCH_LINE_TOY"] = "Spielzeug",
    ["SEARCH_LINE_PET"] = "Haustier",
    ["SEARCH_LINE_SPELL"] = "Zauber",
    ["SEARCH_LINE_TITLE"] = "Titel",
    ["SEARCH_LINE_BAG"] = "Taschen: %d",
    ["SEARCH_LINE_BANK"] = "Bank: %d",
    ["SEARCH_LINE_WARBAND"] = "Kriegsmeutenbank: %d",
    ["SEARCH_LINE_NOTE"] = "Notiz",
    ["SEARCH_LINE_PIN"] = "Kartenpin",
    ["SEARCH_LINE_TRACKER"] = "Fortschritt",
    ["SEARCH_LINE_LIST"] = "Einkaufsliste",
    ["SEARCH_LINE_CHARACTER"] = "Charakter",
    ["SEARCH_LINE_RECIPE"] = "Rezept",
    ["SEARCH_LINE_HOUSING"] = "Behausung",
    ["SEARCH_LINE_MAIL"] = "Post",
    ["SEARCH_LINE_GOLD"] = "Gold",
    ["SEARCH_LINE_VENDOR"] = "Händler: %s",
    ["SEARCH_LINE_ZONE"] = "Zone: %s",
    ["SEARCH_LINE_COST"] = "Kosten: %s",
    ["SEARCH_LINE_ILVL"] = "Gegenstandsstufe %d",
    ["SEARCH_LINE_COUNT"] = "Ihr habt %d",
    ["SEARCH_LINE_NPC"] = "NSC",
    ["SEARCH_LINE_QUEST"] = "Quest",
    ["SEARCH_LINE_TRANSMOG"] = "Vorlagen",
    ["SEARCH_LINE_STORAGE"] = "Lager",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Kann hergestellt werden von %s",
    ["SEARCH_STATE_ON"] = "An",
    ["SEARCH_STATE_OFF"] = "Aus",
    ["SEARCH_FILTER"] = "Filter",
    ["SEARCH_FILTER_SHOW"] = "Ergebnisse zeigen fuer",
    ["SEARCH_FILTER_OPTIONS"] = "OneWoW-Optionen",
    ["SEARCH_FILTER_NPC"] = "NSCs",
    ["SEARCH_FILTER_LOCATION"] = "Orte",
    ["SEARCH_FILTER_ITEM"] = "Gegenstaende",
    ["SEARCH_FILTER_QUEST"] = "Quests",
    ["SEARCH_FILTER_MOUNT"] = "Reittiere",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Sammlungen",
    ["SEARCH_FILTER_SPELL"] = "Zauber",
    ["SEARCH_FILTER_SAVED"] = "Notizen und Listen",
    ["SEARCH_FILTER_ONLY"] = "Nur zeigen",
    ["SEARCH_FILTER_ALL"] = "Alles",
    ["SEARCH_FILTER_OWNED"] = "Was ich habe",
    ["SEARCH_FILTER_MISSING"] = "Was ich nicht habe",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Ein Kürzel ist ein kurzer Name für eine Suche. Tippe #name für ein eigenes Stichwort oder SAVED(Name) für einen gespeicherten Ausdruck in jedes OneWoW-Suchfeld. Taschen-Kategorien stehen hier, damit du ihre Namen siehst. Bearbeite sie unter Taschen.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "Benutzerdefiniertes Schlüsselwort #%s löschen?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "Gespeicherten Ausdruck %s löschen?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Alle Typen",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Nach Name oder Ausdruck filtern",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Benutzerdefiniertes Schlüsselwort",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Gespeicherter Ausdruck",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Defekte Referenzen prüfen",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Benutzerdefiniertes Schlüsselwort",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Gespeicherter Ausdruck",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Taschenkategorie",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Wählt eine Verknüpfung zum Bearbeiten",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Ausdruck",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Schlüsselwort einfügen...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Wählt ein eingebautes Schlüsselwort, das an der Cursorposition im Ausdruck eingefügt wird. Aliase dienen der Suche; eingefügt wird immer der Primärname.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Buchstaben, Zahlen, Unterstrich",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Verwendet von",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Noch keine Referenzen.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d weitere",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d Referenz(en):",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "In Taschen öffnen",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Taschen sind nicht verfügbar. Aktiviert sie unter Funktionen verwalten.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Keine Verknüpfungen passen zu diesem Filter.",
    ["CATALOG_WRITE_PROCEED"] = "Trotzdem speichern",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Trotzdem löschen",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Trotzdem umbenennen",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Diesen Namen verwenden",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Das Löschen von \"%1$s\" macht %2$d Verweis(e) unbrauchbar:",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "Der Name \"%1$s\" wird noch als früherer Name verwendet. Ihn zurückzunehmen ändert stillschweigend die Bedeutung von %2$d Verweis(en):",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Beim Umbenennen entfällt der älteste frühere Name \"%1$s\", und %2$d Verweis(e) nutzen ihn noch:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Das Löschen von \"%s\" bricht derzeit nichts.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Den Namen \"%s\" zurückzunehmen ändert derzeit nichts.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Den früheren Namen \"%s\" zu verwerfen bricht derzeit nichts.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Wird der neue Eintrag später gelöscht, führt dieser Name ins Leere - die alte Weiterleitung kehrt nicht zurück.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "Jetzt nicht betroffen, aber in Zuständen gespeichert, zu denen Sie zurückkehren können:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Es ändert sich nichts, bis einer davon geladen wird - dann kommt der obige Text ohne Inhalt dahinter zurück.",
    ["CATALOG_WRITE_MORE"] = "... und %d weitere",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d weitere(s) Addon(s) nicht geladen, daher ist diese Liste möglicherweise unvollständig: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Schlüsselwörter",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Ausdrücke",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Taschenkategorien",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "Antwortet auch auf %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Verweise prüfen",
    ["CATALOG_LINT_TITLE"] = "Verweisprüfung",
    ["CATALOG_LINT_CLEAN"] = "Alle Verweise lassen sich auflösen, und sonst sieht nichts falsch aus.",
    ["CATALOG_LINT_HEADER"] = "%d Verweis(e) sollten Sie sich ansehen:",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Weitere gefundene Probleme:",
    ["CATALOG_LINT_INCOMPLETE"] = "%1$d Addon(s) nicht geladen, daher ist dies unvollständig: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "kein solcher Eintrag - Tippfehler oder gelöscht",
    ["CATALOG_LINT_STATUS_FORMER"] = "wird über einen früheren Namen aufgelöst",
    ["CATALOG_LINT_STATUS_EMPTY"] = "der Eintrag existiert, enthält aber keine Regel",
    ["CATALOG_PRUNE_BUTTON"] = "Frühere Namen bereinigen",
    ["CATALOG_PRUNE_TITLE"] = "Frühere Namen bereinigen",
    ["CATALOG_PRUNE_NONE"] = "Jeder frühere Name wird noch von etwas verwendet. Nichts zu bereinigen.",
    ["CATALOG_PRUNE_BLOCKED"] = "Sichere Prüfung nicht möglich: Diese besitzen Ausdrücke, sind aber nicht geladen - %s. Laden Sie sie oder verwenden Sie /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "%d frühere(r) Name(n) werden von nichts referenziert und können entfallen:",
    ["CATALOG_PRUNE_TAIL"] = "Ein früherer Name existiert nur, damit älterer Text weiterhin aufgelöst wird. Ihn zu verwerfen gibt einen Platz im Eintrag frei; alles, was danach mit diesem Namen geschrieben wird, trifft nicht mehr zu.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - früherer Name von %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Bereinigen",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Gegenstandsalarm",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Alle!",
    ["STATUSCARD_NOTES_HERE"] = "Notizen hier",
    ["STATUSCARD_SOURCE_EMPTY"] = "Nichts hier",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Klicken, um %s zu öffnen",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d weitere Gegenstände",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Truhe verfügbar",
    ["STATUSCARD_NO_GUILD"] = "Keine Gilde",
    ["STATUSCARD_NO_COLLECTIONS"] = "Keine Sammelobjekte für diesen Ort",
    ["STATUSCARD_RARES_FORMAT"] = "%d Rares",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d gesammelt",
    ["STATUSCARD_MISSING_FORMAT"] = "%d fehlen",
    ["STATUSCARD_TMOGS_FORMAT"] = "Transmogrifikation: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Reittiere: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Begleiter: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Spielzeuge: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Rezepte: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Wohnung: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Quests: %d/%d",
    ["STATUSCARD_CITY"] = "Stadt",
    ["STATUSCARD_INSTANCE"] = "INSTANZ",
    ["STATUSCARD_CLICK_CHARACTER"] = "Klicken, um den Charakterbildschirm zu öffnen",
    ["STATUSCARD_CLICK_CATALOG"] = "Klicken, um diese Zone im Katalog zu öffnen",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Zonenkatalog nicht geladen",
    ["CATALOG_NOT_ENABLED"] = "Katalog nicht aktiviert",
    ["CATALOG_NOT_LOADED"] = "Katalogdaten nicht geladen",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Rechtsklick, um jetzt zu laden",
    ["STATUSCARD_ZONE_NOTES"] = "GEBIETSNOTIZEN",
    ["STATUSCARD_ZONE_TODOS"] = "Aufgaben:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Notiz hinzufügen",
    ["STATUSCARD_NO_ZONE_NOTES"] = "Keine Gebietsnotizen für diese Region",
    ["STATUSCARD_NO_NOTES"] = "Keine Notizen",
    ["STATUSCARD_AFK_TIME"] = "AFK: %s",
    ["STATUSCARD_ALERTS"] = "HINWEISE",
    ["STATUSCARD_NO_ALERTS"] = "Derzeit keine Hinweise",
    ["STATUSCARD_MAIL_WAITING"] = "Post wartet",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d Auktionen laufen bald ab",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d abgelaufene Auktionen",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Auktionsgold wartet: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Post wartet auf %d Twinks",
    ["STATUSCARD_NO_MAIL"] = "Keine ungelesene Post",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Haltbarkeit der Ausruestung: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "Haltbarkeit ist niedrig (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Woechentlicher Reset",
    ["STATUSCARD_DAILY_RESET"] = "Taeglicher Reset",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Noch nicht angenommen",
    ["STATUSCARD_RESTED"] = "Erholt-EP",
    ["STATUSCARD_FULLY_RESTED"] = "Vollstaendig erholt",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "Haendler reparieren, sie verkaufen nicht nur.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Bindet Euren Ruhestein an ein Gasthaus, das Ihr oft nutzt.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "Post bleibt 30 Tage im Briefkasten.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "Taschen werden voll - lagert ungenutzte Ausruestung in der Bank.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "WoW-Standard",
    ["GUI_EDIT_BOX"] = "Eingabefeld",
    ["GUI_TOGGLE_ON"] = "An",
    ["GUI_TOGGLE_OFF"] = "Aus",
    ["KW_CAT_GRAMMAR"] = "Syntax & Operatoren",
    ["KW_CAT_BIND"] = "Bindung",
    ["KW_CAT_GEAR"] = "Ausrüstung",
    ["KW_CAT_WEAPON"] = "Waffen",
    ["KW_CAT_SLOT"] = "Ausrüstungsplatz",
    ["KW_CAT_CLASS"] = "Klasse / Spezialisierung",
    ["KW_CAT_STAT"] = "Werte",
    ["KW_CAT_SOCKET"] = "Sockel / Edelsteine",
    ["KW_CAT_CONSUM"] = "Verbrauchbares",
    ["KW_CAT_PROF"] = "Berufe / Rezepte",
    ["KW_CAT_COLLECT"] = "Sammlungen (Spielzeuge / Reittiere / Haustiere)",
    ["KW_CAT_TRANSMOG"] = "Transmog / Katalysator",
    ["KW_CAT_UPGRADE"] = "Aufwertungen",
    ["KW_CAT_STATE"] = "Gegenstandszustand",
    ["KW_CAT_CONTEXT"] = "Gegenstandskontext",
    ["KW_HELP_WINDOW_TITLE"] = "Suchbegriffe & Syntax",
    ["KW_HELP_FOOTER"] = "Klickt auf ein Stichwort, um es ins Suchfeld einzufügen. Kombiniert mit & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Stichworte filtern (z. B. mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Suchhilfe",
    ["KW_HELP_BUTTON_DESC"] = "Sucht nach Gegenstandsname oder #keywords. Kombiniert mit & | ! (or and / or / not). id= ist die Gegenstands-ID; reine Zahlen treffen die Gegenstandsstufe. Klick zeigt die Stichwort-Chips.",
    ["KW_HELP_SEARCH_DESC"] = "Sucht nach Gegenstandsname oder #keywords. Kombiniert mit & | ! (or and / or / not). id= ist die Gegenstands-ID; reine Zahlen treffen die Gegenstandsstufe. Die Schaltfläche ? zeigt die Stichwort-Chips.",
    ["KW_GRAMMAR_AND"] = "Beide Bedingungen müssen zutreffen (Standard).",
    ["KW_GRAMMAR_OR"] = "Eine der Bedingungen darf zutreffen.",
    ["KW_GRAMMAR_NOT"] = "Eine Bedingung verneinen.",
    ["KW_GRAMMAR_GROUP"] = "Klammern fassen Begriffe zusammen.",
    ["KW_GRAMMAR_RARE"] = "Trifft auf alle Gegenstände von seltener Qualität zu.",
    ["KW_GRAMMAR_BOUND"] = "Trifft auf Gegenstände zu, die seelengebunden ODER kriegsmeutengebunden sind.",
    ["KW_GRAMMAR_MIX"] = "Beispiel, das OR und AND mischt.",
    ["KW_GRAMMAR_ILVL"] = "Vergleiche und Bereiche für Zahlenwerte.",
    ["KW_GRAMMAR_PRICE"] = "Gold-, Silber- und Kupferwerte: 50g, 10s 5c oder reines Kupfer.",
    ["KW_GRAMMAR_NAME"] = "Teiltreffer im Gegenstandsnamen (reiner Text macht dasselbe).",
    ["KW_GRAMMAR_COMPLEX"] = "Komplexes Beispiel: epische Gegenstände ab Gegenstandsstufe 600, die nicht seelengebunden sind.",
    ["VERSION_NEARBY_LINE"] = "In der Nähe: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "Gruppe",
    ["VERSION_NEARBY_RAID"] = "Schlachtzug",
    ["VERSION_NEARBY_INSTANCE"] = "Instanz",
    ["VERSION_NEARBY_GUILD"] = "Gilde",
    ["VERSION_NEARBY_YELL"] = "Rufweite",
    ["VERSION_NEARBY_WHISPER"] = "Flüstern",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn erkannt - Aufwertungserkennung nutzt den Modus %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn nicht gefunden - Aufwertungserkennung nutzt jetzt die Gegenstandsstufe.",
    ["LOCALE_REPORT_TITLE"] = "OneWoW-Sprache",
    ["LOCALE_REPORT_NONE"] = "(keine)",
    ["LOCALE_REPORT_ACTIVE"] = "aktive Sprache: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "unterstützt: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d Schlüssel [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "Keine Kollisionen zwischen shared und Scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d Kollisionen shared/scope:",
    ["LOCALE_REPORT_DEFINES"] = "%s definiert den shared-Schlüssel %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Unbekannte Sprachen (nicht in SUPPORTED): ",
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
    ["KW_HELP_ALIASES"] = "Aliase: %s",
    ["KW_HELP_CLICK_INSERT"] = "Klicken, um ins Suchfeld einzufügen.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00geladen|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " Dump - Aufzeichnung %s, %d Ereignis(se)",
    ["TRACE_DUMP_EMPTY"] = "  (keine Ereignisse - /1wtrace on, dann /reload um den Start aufzuzeichnen)",
    ["TRACE_ENABLED"] = ": |cFF00FF00aktiviert|r. /reload um den Start aufzuzeichnen, dann /1wtrace dump",
    ["TRACE_DISABLED"] = ": deaktiviert. /1wtrace dump funktioniert weiter.",
    ["TRACE_CLEARED"] = ": Ring geleert.",
    ["TRACE_USAGE"] = ": Verwendung: /1wtrace on | off | clear | dump  (Aufzeichnung %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (keine Tooltip-Daten)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d Zeilen",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Tooltip-Debug ===",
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
    ["PE_DEBUG_NEED_TARGET"] = ": Taschenplatz / Tooltip-Gegenstand anvisieren, Gegenstand aufnehmen oder itemID / Gegenstandslink angeben",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (frisch)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (Cache)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (frisch)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (Cache)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d Quelle(n), %d Ausdruck/Ausdrücke sichtbar:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00nicht geladen, daher fehlen ihre Quellen:|r %s",
    ["SC_PRUNE_DONE"] = "%d frühere(r) Name(n) bereinigt:",
    ["SC_PRUNE_DRY"] = "%d frühere(r) Name(n) würden bereinigt:",
    ["SC_PRUNE_APPLY_HINT"] = "|cFFFFFFFF/1wsc prune apply|r ausfuehren, um sie zu entfernen.",
    ["SC_USAGE"] = "Verwendung:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - kaputte, veraltete und regellose Verweise auflisten",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - registrierte Speicher und sichtbare Ausdrücke auflisten",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - zeigen, welche früheren Namen nicht mehr verwendet werden",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - sie wirklich entfernen",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - die Sperre fuer nicht geladene Addons ignorieren",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333OneWoW-Debugfenster:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "Cache-/Truhen-Tooltip anvisieren oder itemID angeben (z. B. /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Punchlisten-Debug ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "keine CACHE_ENTRIES fuer diese itemID",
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
    ["PUNCH_DEBUG_EMPTY"] = "(nichts fehlt >> Tooltip zeigt Alles gesammelt)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Alle Änderungen",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "Das ist ein großes Update. Jedes Fenster wurde neu geschrieben, der Code wurde optimiert, jedes Addon läuft nur mit Core, und jedes Addon lädt auf Retail und WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "Suchen findet Gegenstände, NSCs, Quests, Reittiere, Haustiere, Vorlagen und Einstellungen. Gegenstandstreffer zeigen, ob du ihn hast und wo eine Kopie liegt. Klicke einen Einstellungstreffer, um sie zu ändern.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Gestalte Symbole für Notizen, Pins, Bags, Mail und den Rest der Suite. Speichere ein Design und verwende es erneut.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "Vom Charakter, den du spielst, wendest du Funktionswahlen auf jeden Charakter, eine Rolle oder einen Twink an.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Neufassung",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates und Minikarte",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates ist zurück. Klicke ein gesammeltes Minikartensymbol, um dieses Addon zu öffnen, und klicke erneut, um es zu schließen.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools wurde neu geschrieben und optimiert. Es lädt auf Retail und Forever und kann laufen, wenn OneWoW aus ist.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Gegenstände, Post und Auktionen",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Gespeicherte Taschen und Banken öffnen sich in Bags Explorer. Mail an einen Twink zeigt Unterwegs. Auktionsscans warten auf die volle Liste.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer öffnet die Taschen oder die Bank eines gespeicherten Twinks. Persönliche Bank, Kriegsmeutenbank und Gildenbank teilen sich ein Bankfenster.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Sendungen",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail und Shopping List teilen sich dieselben Schnell- und erweiterten Sendungen.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Herstellen und Banken",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Herstellen zeigt, wie viel du besitzt, brauchst und noch fehlst. Deine persönliche Bank zählt zu dem, was du besitzt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Gold und Gegenstände",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "Goldregeln können einzahlen, abheben oder beides, mit einer Vorschau. Gegenstandslisten sind in kriegsmeutengebunden, behalten und einzahlen aufgeteilt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Filter und Pins",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Ein Tracker kann Abschnitte nach Fraktion, Beruf oder Kalender ausblenden. Anheften, bearbeiten oder als Favorit markieren geht von der Zeile aus.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Pins und Notizen",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Durchsuche OneWay Pins, docke die Pinliste an eine Zonennotiz an und bearbeite eine angeheftete Notiz vom Pin aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "Das ist ein großes Update.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Jedes OneWoW-Fenster wurde neu geschrieben.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Jedes Addon läuft nur mit Core. Du brauchst die volle Suite nicht mehr.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "Der Code in jedem Addon wurde optimiert.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Jedes Addon lädt auf Retail und auf WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "In dieser Version sind viele neue Funktionen dazugekommen. Die Hinweise unten listen jede Änderung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Addon-Fenster, Listenzeilen und Leisten nutzen die gemeinsamen abgerundeten OneWoW-Flächen. Eckige Kästen aus eigener Fensteroptik sind weg.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "Hub-Seiten teilen sich einen Abstand vom Fensterrand. Übersicht, Einstellungen und die geteilten Seiten beginnen an derselben Stelle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "Das große Wappen auf Start ist das unter Thema - Symbol gewählte. Eine Änderung dieser Wahl aktualisiert Start.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Addon-Karten auf Start nutzen die Funktionsbilder. Die Schaltfläche zum Leeren der Suche nutzt das Fensterbild zum Leeren.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Neuigkeiten listet jedes installierte Addon links. Dieses Addon zeigt seine R7-Hinweise und jede Änderung dieser Version. Das Aktualisieren eines Addons öffnet Neuigkeiten erneut, bei diesem Addon. Jedes Addon zeigt seine eigene Version.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "Start zeigt die eigene Version jedes Addons. Addons müssen nicht mehr zueinander passen, und eine andere Version steht nicht unter Benötigt Aufmerksamkeit.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Jede Addon-Karte auf Start listet die Befehle dieses Addons. Beschreibung, Befehle und Version liegen nicht mehr übereinander.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Schließen, Einstellungen, Favorit und die anderen Fensterbilder erscheinen wieder, nachdem die Symbolordner neu geordnet wurden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Overlay-, Start-Sammlungs- und Gegenstandsalarm-Symbole, die noch die alten goldrunden Bilder nutzten, verwenden jetzt den Ersatzsatz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "Suchen findet mehr Einstellungen, darunter Deaktivierte Addons zeigen beim Minimap-Button-Sammler. Tippe den Optionsnamen und ändere sie aus dem Treffer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "Die Hub-Suche findet Catalog-NSCs, Gegenstände, Quests, Rezepte, Haustiere, Spielzeuge, Reittiere und Vorlagen, auch solche, die du nicht hast. Gegenstandstreffer zeigen den Sammelstatus und wo eine Kopie auf diesem Charakter, einem Twink, einer Bank, in der Post oder in der Kriegsmeutenbank liegt. Ein hergestellter Gegenstand oder ein Rezept kann nennen, wer ihn fertigen kann, etwa Valmark - Schneider.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "Hub-Suche und die schwebende Suchleiste zeigen zuerst den Treffernamen, dann was es ist und wo es liegt. Treffer sind gruppiert, mit einem Detailstreifen unter der Liste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Klicke einen Suchtreffer, um seine Beschreibung zu lesen. Klicke den Schalter, Schieberegler oder Wert in dieser Zeile, um ihn zu ändern. Alt-Klick öffnet weiterhin diese Seite.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "Suchen findet Anzeige-Optionen, Tooltip- und Overlay-Funktionen, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List und weitere QoL-Einstellungen, und viele davon lassen sich aus dem Treffer ändern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "Die schwebende Suchleiste startet sichtbar oben in der Mitte des Bildschirms. Ziehe sie zum Verschieben, oder klicke das Wappen mit Rechtsklick, um sie abzublenden oder auszublenden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "Einstellungstreffer nutzen das Ersatzbild der goldrunden Zahnräder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "Favoriten nehmen keine eigene Zeile mehr ein. Wähle Favoriten im ersten Dropdown, dann eine Seite im zweiten. Im Reiter-Modus öffnest du Favs nach Einstellungen. Ziehe Seiten dorthin, um sie umzuordnen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "Das Rechtsklick-Menü der OneWoW-Minikartenschaltfläche bleibt auf dem Bildschirm, auch nahe einer Ecke. Tabellenkopf-Menüs und Untermenüs ebenfalls.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "Navigation unter Anzeige schaltet den oberen Fensterrand zwischen Dropdowns und Reitern um. Reiter teilen sich die Breite jeder Zeile. Die Wahl wird gemerkt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "Das Abschnittsmenü listet nur geladene Addons. Favoriten eines nicht geladenen Addons bleiben gespeichert und erscheinen wieder, wenn es lädt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "Rechtsklick-Menüs nutzen dasselbe thematisierte Popup wie der Rest von OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "Einstellungen, die etwas ein- oder ausschalten, nutzen jetzt denselben An / Aus-Schalter. Filter und Listenauswahlen bleiben Kontrollkästchen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "Unter Funktionen verwalten nutzt du Anwenden auf von jedem Charakter, um Standards für alle Charaktere, eine Rolle oder einen Twink zu setzen. Offline-Änderungen gelten beim Anmelden. Abweichungen zurücksetzen setzt einen Charakter oder eine Rolle auf die geerbten Wahlen zurück.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "Unter Rollen & Twinks bringst du Rollen in Prioritätsreihenfolge und siehst eine Vorschau der Charakterlisten. Wähle Klassenfarben, Realm, Stufe und Gildenrang. Gildenmitglieder können in Mail erscheinen, ohne Ziele für deine Einstellungen zu werden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "Schieberegler folgen jetzt dem Ziehen nach links und rechts und rasten auf ihren eigenen Schritten ein. Die Maus nach oben oder unten zu bewegen lässt den Wert nicht mehr springen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Einstellungen listet seine Seiten links. Die gewählte Seite öffnet sich rechts. Notes, AltTracker, Catalog und Trackers erscheinen dort, wenn sie installiert sind.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "Die Einstellungsliste links ist ein Viertel schmaler, damit die Seite daneben mehr Platz hat.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "Die Schriftgröße geht jetzt in beide Richtungen. Schaltflächen, Dropdowns, Schalter, Suchfelder, Goldbeträge, Überschriften und Listenzeilen wachsen und schrumpfen mit, und die Beschriftung Suchen bleibt im Feld.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Catalog-, Notes-, Einstellungs- und QoL-Listen teilen sich eine Zeile. Das Symbol sitzt an derselben Stelle. Gegenstandssuche, Notes und die meisten dieser Listen sind zwei Zeilen hoch. Quests sind drei. Wegpunkt-Optionen liegen unter Einstellungen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "Fortschrittszeilen für Schlachtzüge und die Große Schatzkammer öffnen sich wieder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "Flächen, Karten, Hinweise und die Suche haben keinen Farbbalken mehr links.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "Die Schriftgröße lässt sich ziehen, ohne die Seite neu aufzubauen. Die neue Größe gilt, wenn du den Schieberegler loslässt, und reicht von -10 bis +32. Null bleibt auf der Spur markiert.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "Unter Anzeige stehen Sprache, Navigation und Minikarten-Schaltfläche neben Thema. Schrift und Währung sitzen nebeneinander, mit Fenster zurücksetzen über die ganze Unterkante. Überschriften und Beschreibungen richten sich links aus, und Dropdowns zeigen deine Auswahl ohne zweite Beschriftung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Schalter der Wertanzeige bewegen sich, wenn du sie anklickst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Koreanisch, Chinesisch und Russisch zeigen ihre eigenen Namen in der Sprachliste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Ein Sprachwechsel zeigt die Buchstaben dieser Sprache in Flächen, Menüs, Schaltflächen und der Suche. Eine Schrift ohne diese Buchstaben weicht auf eine aus, die sie hat.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "Weiche Schatten folgen den abgerundeten Ecken von Fenstern, Menüs und Flächen, wenn sie die Größe ändern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "Anzeige hat einen Schalter Schlagschatten unter Thema - Farbe. Ausschalten entfernt den Schatten von Fenstern, Menüs, Flächen und Schiebereglern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "Dropdowns nutzen denselben Pfeil wie Zurück und Vor, kleiner und nach unten zeigend.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "Der Hub-Suchfilter nutzt denselben Pfeil, und seine Filterliste öffnet sich im gemeinsamen Menü.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "Flächen unter Rollen & Twinks wachsen mit dem Text, und dieser Text nutzt die volle Breite jeder Fläche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Rollen & Twinks bittet dich, AltTracker zu installieren oder zu aktivieren. Aktivieren schaltet auch die Daten-Addons von AltTracker ein. Rollen und Charaktere bleiben aus, bis es läuft.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Charaktere und Rollen stehen jeweils in zwei Spalten. Eine Rolle zeigt die ihr zugewiesenen Charaktere.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "Der Griff zum Ändern der Fenstergröße folgt der runden Ecke.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "Favoriten-Reiter nutzen dieselben Schaltflächen wie der Rest des Hubs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts erklärt, was du tippen sollst, und Liste und Editor nutzen die gemeinsamen Flächen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "Einstellungsseiten beginnen an derselben Stelle. Profile nutzt dieselben Flächen für Einstellungsprofile und die Charakter-Sicherung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Funktionen verwalten nutzt dieselben Flächen. Jede Funktion behält Symbol, Namen, Beschreibung und Schalter. Ihre Unter-Addons sitzen in kleinen Blasen, drei nebeneinander, in gleichen Spalten. Eigenständige Addons sitzen zwei nebeneinander. Solange eine Erweiterung an ist, hat ihre Karte einen Pfeil, der die Themenschalter öffnet. Zeigen auf eine Funktion oder ein Unter-Addon zeigt, was sie tut.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Das Öffnen von Funktionen verwalten friert das Spiel nicht mehr ein.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Anwenden & Neuladen nutzt das aktuelle Neuladen. Jetzt neu laden und die Taste UI neu laden laden die UI neu.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "Das Hub-Suchfeld, das Minikartenmenü, Statuskarten und Hinweise nutzen die gemeinsamen Flächen. Das UI-Test-Panel kann einen Hinweis und einen Instanz-Hinweis zeigen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "Popups zeigen 1W statt OneWoW, wenn die Schriftgröße +4 oder höher ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Bestätigungsdialoge setzen den Titel in die Titelleiste, und Löschen nutzt die Gefahr-Schaltfläche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "Popups lassen sich an der Titelleiste ziehen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "Die Bildlaufleiste sitzt neben den Flächen statt am Fensterrand.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "Fenstertitelleisten zeigen das OneWoW-Symbol und den Namen links, den Seitennamen in der Mitte und Schließen rechts. Schmale Fenster kürzen den Namen auf 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "Das Wappen der Titelleiste ist etwas größer. Eine schmale Titelleiste behält das kleinere Wappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Schließen auf diesen Titelleisten nutzt ein X. Das schwarze OneWoW-Symbol nutzt das Wappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Thema - Symbol ist ein Dropdown: Neutral, Horde 1 und 2, Allianz 1 und 2, Silber 1 und 2, Schwarz 1 und 2 und Saisonal.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "Saisonal lässt dich US-, EU- oder Asien-Feiertage wählen, den Spielkalender ein- oder ausschalten und ein Ersatzwappen aus derselben Dropdown-Liste wählen. Winterhauch kann den ganzen Dezember bleiben, und Weihnachten nimmt den 25. Dezember.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "Die Suchfilter-Schaltfläche nutzt das Filterbild.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Ein Favorit, den du einschaltest, nutzt den gefüllten Stern in der Themenakzentfarbe. Einer, der aus ist, nutzt den leeren Stern und bleibt gedämpft.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "Titelleisten sitzen oben am Fenster, am Hauptfenster und an Dialogen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "Seiten behalten dieselbe Breite, wenn eine Bildlaufleiste sichtbar ist. Die Leiste sitzt am rechten Rand, und die Seite reicht näher an den unteren Fensterrand. Lange Listen tun dasselbe.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "Einstellungsflächen lassen jetzt gleichen Platz auf beiden Seiten, auch auf allen drei Direct Deposit-Reitern. Catalog- und Trackers-Einstellungen passen sich dem Fenster an, wenn du die Größe änderst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Ein kleiner Pfeil nach unten hüpft unten an der Bildlaufleiste, wenn es mehr zu sehen gibt. Er bleibt an derselben Stelle, wenn du die Leiste ausblendest, und verschwindet, wenn du unten ankommst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "Die Hub-Suche sitzt in der Titelleiste des Hauptfensters, links von Zurück und Vor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Zurück und Vor nutzen die neuen Pfeile. Sie folgen dem Thema auf dieselbe Weise wie Schließen, und eine Schaltfläche, die du nicht nutzen kannst, bleibt gedämpft.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Eine schmale Titelleiste verkleinert Zurück, Vor und die Einklapp-Schaltfläche einer angehefteten Notiz zusammen mit Schließen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "Im Modus Schmal folgt der Hintergrund der Titelleiste jetzt den abgerundeten Ecken des Fensters.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Stelle die Titelleiste auf Keine und nutze das Menü neben dem Wappen für die ausgeblendeten Schaltflächen. Rechtsklick auf das Wappen ändert die Titelleiste oder schließt das Fenster.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "Suchtreffer öffnen sich an der Leiste, in die du getippt hast. Die schwebende Leiste behält ihre Liste bei sich, und die Hub-Leiste behält ihre eigene.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Ein Klick neben eine Suchleiste leert sie. Das Schließen des Hubs leert auch die Hub-Suche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "Suchtreffer für Sammelobjekte zeigen Gesammelt oder Nicht gesammelt rechts. Ein Rezept, das ein Twink kennt, zeigt Auf einem Twink gesammelt. Titel zeigen Bekannt oder Nicht bekannt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "Die Zeile unter einem Suchtreffer sagt, was es ist, dann woher es kommt. Ein Reittier vom Handelsposten liest sich Reittier - Handelsposten. Behausungsdekoration tut dasselbe. Extra-Quellzeilen bleiben im Hinweis beim Darüberfahren.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "Die Suchhilfe nutzt das Fragezeichen-Symbol.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Zu Favoriten hinzufügen speichert das ganze Design, einschließlich Ebenen, Farben und Effekten. Gib ihm einen Namen und drücke die Eingabetaste. Du findest es wieder unter Designvorlagen in der Favoritenliste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Wähle Benutzerdefiniert für Bildanweisungen. Das Fragezeichen öffnet die Anleitung auch, nachdem du Bilder hinzugefügt hast. Fahre über eine Farbwahl, um zu sehen, was sie tut.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer öffnet sich beim aktuellen Design. Wenn du keines gewählt hast, fügt das Öffnen der Auswahl und ein Klick auf OK kein Symbol mehr hinzu. Standard verwenden stellt die Originalgrafik wieder her, oder wähle Kein Symbol für eine Liste, die ohne eines startet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Passe Symbole fuer Notizen, Kartenpins, Overlays und Suchkuerzel an. Der Icon-Designer bleibt bei diesen eigenen Listen sowie bei Taschenbeschriftungen, Trackern, Einkaufslisten, Postsendungen und Bankfaechern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Navigation, Favoriten, Addon-Karten auf Start und Benachrichtigungen nutzen ihre Standardsymbole. Navigation unter Anzeige schaltet jetzt nur noch zwischen Reitern und Dropdowns um.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Runde, animiere und färbe Hintergrund, Rahmen und Symbol getrennt. Wähle eine eigene Farbe für jede Ebene oder nutze Thema 1 oder Thema 2, um deinem Thema zu folgen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Wähle Mit Vorlage verknüpfen, um jedes verknüpfte Symbol zu aktualisieren, wenn du die Vorlage änderst. Wähle Kopie verwenden, damit dieses Symbol unabhängig bleibt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Öffne Spezielle Optionen, um Pin-Größen zu ändern oder ein Overlay auf einem Gegenstand zu verschieben.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Bearbeite Overlay-Symbole, Anzeigen für Ausrüstungsverbesserung und Cursormarker in Icon Designer. Deine vorhandene Grafik bleibt, bis du sie änderst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "Unter Einstellungen wählst du ein OneWoW-Wappen. In unterstützten Blizzard-Fenstern, einschließlich Makros, nutzt du Icon Designer, um Spielsymbole zu suchen und zu filtern. Blizzard speichert ein einzelnes Symbol, kein geschichtetes Design.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "Die Grafikliste enthält die geordneten Symbolordner, etwa Buchstaben, Zahlen und Wappen. Wappen zeigt jedes Wappen, einschließlich der US-, EU-, Asien-, WoW-Feiertags- und anderen Wappenbilder. Bags & Gegenstände, Kartenmarkierungen, Questsymbole und die anderen passenden Listen zeigen sowohl die Originalbilder als auch die neuen Ordnerbilder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Alle zeigt jedes Bild, einschließlich der Spielsymbole. Das Kategoriemenü beginnt mit Alle, Kürzlich verwendet, Benutzerdefiniert und OneWoW, dann die anderen Listen in Namensreihenfolge.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "Gespeicherte Designs, die die alten Symbolordner nutzten, behalten ihre Bilder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "Gespeicherte Designs, die noch die alten goldrunden Bilder im Media-Stamm nannten, laden jetzt den Ersatzsatz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "Das Fragezeichen neben Suchen öffnet Hilfe zu Suchbegriffen mit der üblichen Titelleiste und der Schaltfläche Schließen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Sieh Farben in der Vorschau mit der OneWoW-Farbwahl. Nutze das Rad, gib RGB- oder Hex-Werte ein oder wähle eine Themenfarbe. Markiere Farben mit einem Stern, um sie neben deinen letzten Wahlen wiederzuverwenden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "Popups nutzen einen Rand in der Akzentfarbe. Schalte ihn unter Einstellungen, Thema - Farbe aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Ziehe schwebende Fenster, einschließlich Neuigkeiten, an ihren Titelleisten über OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Die Pawn-Abfrage und die Hinweise von Auctionator und TSM nutzen denselben Bestätigungsdialog wie der Rest von OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Neuigkeiten und der Versionshinweis schließen mit der normalen Schaltfläche Schließen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Kopierdialoge sagen dir in deiner Sprache, wie du kopierst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "Suchtreffer öffnen sich in der gemeinsamen Fläche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Hinweisalarme nutzen die gemeinsame Fläche. Der Hinweisanker ist übersetzt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Ein Klick auf den Größengriff lässt das Fenster nicht mehr springen. Beim Ziehen bleibt die obere linke Ecke an Ort und Stelle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Ziehe die untere rechte Ecke von Mail, Direct Deposit oder Shopping List, um die Größe zu ändern. Jedes Fenster merkt sich seine eigene Größe.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "Hub, Shopping List, Direct Deposit, Bags und Bankfenster verkleinern sich nur, wenn sie sonst vom Bildschirm laufen würden. Sie kehren zu deiner bevorzugten Größe zurück, wenn wieder Platz ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Die Symbole in der Addonliste zeigen das goldene OneWoW-Wappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "Der Platzhalter einer ausgeschalteten Funktion im Hub verwendet das große neutrale Wappen.",
    ["WHATS_NEW_C_CORE_111"] = "Klicke auf Start und unter Funktionen verwalten ein Addon, das nicht installiert ist, um den CurseForge-Link zu kopieren. Klicke eines, das installiert aber aus ist, um es zu aktivieren.",
    ["WHATS_NEW_C_CORE_112"] = "Das Addon-holen-Fenster zeigt Symbol, Beschreibung, Status und Kopierlinks.",
    ["WHATS_NEW_C_CORE_113"] = "Wenn du eine Funktion aktivierst, die WoW erst nach einem Neuladen laden kann, wirst du jetzt aufgefordert, die UI neu zu laden, und erhältst eine Schaltfläche Neu laden.",
    ["WHATS_NEW_C_CORE_114"] = "Symbole anderer Addons werden nicht mehr pink. Fehlende OneWoW-Medien bleiben unmarkiert, bis du den Pink-Marker im Debug-Fenster einschaltest.",
    ["WHATS_NEW_C_CORE_115"] = "Der Icon-Designer bleibt bei Notizen, Pins, Trackern, Taschenbeschriftungen, Einkaufslisten, Overlays, der Cursormarke, Suchkuerzeln, Postsendungen und Bankfaechern. Extra-Schaltflaechen in Katalog, AltTracker, Direct Deposit und den meisten QoL-Kacheln sind weg.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Addons von Start holen",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Wenn du nur OneWoW installiert hast, listet Start trotzdem die anderen Addons. Klicke eines, das nicht installiert ist, um den CurseForge-Link zu kopieren. Klicke eines, das installiert aber aus ist, um es zu aktivieren. Funktionen verwalten macht dasselbe.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Weniger Icon-Designer-Schaltflaechen",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "Der Icon-Designer bleibt dort, wo du eigene Notizen, Listen, Pins, Overlays und Kuerzel anlegst. Katalog, AltTracker, Direct Deposit und die meisten QoL-Kacheln behalten ihre Originalsymbole.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "QoL-Funktionen listet seine Module links enger beieinander. Jede Blase behält Namen und Beschreibung, mit demselben Abstand wie die anderen QoL-Listen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "Edelsteinhelfer, die Sammelabfrage der Minikartenschaltfläche und Instanzstatistiken nutzen die Standard-Titelleiste und die Schaltfläche Schließen. Der AFK-Bildschirm nutzt dieselbe Kopfzeile und behält seine üblichen Beenden-Steuerungen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "QoL im Minikartenmenü öffnen und das QoL-Symbol des Sammlers führen beide zu QoL-Funktionen. Das Portale-Symbol geht direkt zu Portale.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Klicke ein erweitertes Symbol im Minimap-Button-Sammler, um seine Seite oder sein Fenster zu öffnen. Klicke erneut, um es zu schließen. Das OneWoW-Symbol geht zu Start, und ein rotes Dev Tools-Symbol geht zu Fehler.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates ist zurück unter Funktionen, Kampf. Eine Kreatur, die noch für eine Quest zählt, die du hast, zeigt ein Questsymbol auf ihrer Namensplakette, mit dem Prozentwert oder der Killzahl.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Begleithaustier, Edelsteinhelfer und Mythisch+-Schlüsselstein laden auf Retail. Begleithaustier, Stufen-Verbrauchsgut, Angelwerkzeug, Zauberränge und Wegweiser laden auf Forever. Sie waren vorhanden, standen aber nicht in der Ladeliste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Gegenstandstypen auszuschalten blendet den Gegenstandstyp in Tooltips jetzt auch dann aus, wenn Sammlungen an ist. Der Sammelstatus erscheint weiterhin.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "Die Wiederherstellen-Schaltfläche von Dungeons & Schlachtzüge zeigt das Symbol Dungeons & Schlachtzüge.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "Die Funktionsdetails suchen nicht mehr nach einem Vorschaubild, das nie enthalten war.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "Der Reiter Portale verursacht keinen Fehler mehr, wenn er Portalsymbole zeichnet.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Quest-Werkzeuge",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Quest-Werkzeuge koennen taegliche, woechentliche, niedrigstufige und bezahlte Quests ueberspringen, eine Quest aus dem Gespraech nehmen und nur die aktuelle Zone verfolgen. Rechtsklick auf eine verfolgte Quest heftet sie an.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Minikartenwerkzeuge",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "Kartenwerkzeuge (Mini) koennen mit der Blickrichtung drehen, die Unterzone zeigen und Tracking, Post und Kalender bis zum Ueberfahren ausblenden. Der Sammler hat ein optionales Faecherlayout.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Haendlerkauf und Text kopieren",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Umschalt-Klick auf einen Haendlergegenstand kauft einen Stapel oder das Maximum, das du tragen kannst. Text kopieren kann ein Chatfenster kopieren, Website- und Discord-Adressen kopieren und die Gegenstandsstufe an Chat-Gegenstandslinks zeigen.",
    ["WHATS_NEW_C_QOL_012"] = "Quest-Werkzeuge koennen taegliche, woechentliche, niedrigstufige und Gold- oder Waehrungsquests ueberspringen, eine Quest aus dem Gespraechsfenster nehmen, eine bereits gegebene Quest schliessen und nur Quests der aktuellen Zone verfolgen. Rechtsklick auf eine verfolgte Quest heftet sie an.",
    ["WHATS_NEW_C_QOL_013"] = "Schnelles Pluendern beendet eine Leiche, indem die Fachklicks zeitlich getrennt werden, und kann gebundenes Pluendergut allein bestaetigen.",
    ["WHATS_NEW_C_QOL_014"] = "Automatische Reparatur kann dein Gold oder die Gildenbank versuchen, wenn die erste Boerse nicht zahlen kann.",
    ["WHATS_NEW_C_QOL_015"] = "Text kopieren kann ein Chatfenster kopieren, Website- und Discord-Adressen in Kopierlinks verwandeln und die Gegenstandsstufe an Chat-Gegenstandslinks zeigen.",
    ["WHATS_NEW_C_QOL_016"] = "Vorspulen kann den Sprechkopf auf Retail ausblenden oder stummschalten.",
    ["WHATS_NEW_C_QOL_017"] = "Kartenwerkzeuge (Mini) koennen mit der Blickrichtung drehen, die Unterzone zeigen, Tracking, Post und Kalender bis zum Ueberfahren ausblenden, Schwierigkeit als Text zeigen, Bildrate und Latenz zeigen, einen Grossen-Tresor-Knopf hinzufuegen, das Mikromenue per Klick oeffnen und die Minikarte beim Reiten oder im Wohnen ausblenden.",
    ["WHATS_NEW_C_QOL_018"] = "Der Minikarten-Knopfsammler hat ein optionales Faecherlayout.",
    ["WHATS_NEW_C_QOL_019"] = "Das Haendlerfenster kann per Umschalt-Klick einen Stapel oder das Maximum kaufen, das du tragen kannst. Forever kann angelegte Munition auffuellen.",
    ["WHATS_NEW_C_QOL_020"] = "Technische IDs koennen auf einer umbrechenden Zeile stehen.",
    ["WHATS_NEW_C_QOL_021"] = "Forever-Kartenwerkzeuge (Welt) koennen Reisemarkierungen und Zonenstufen zeigen.",
    ["WHATS_NEW_C_QOL_022"] = "Automatisches Aufsitzen auf Forever kann die Flugrouten-ETA zeigen.",
    ["WHATS_NEW_C_QOL_023"] = "Technische ID-Tooltips geben keinen Fehler mehr aus, wenn du einen Zauber, Gegenstand oder eine andere ID-Quelle anvisierst.",
    ["WHATS_NEW_C_QOL_024"] = "Kartenwerkzeuge (Mini): Drehen mit Blickrichtung weist darauf hin, dass es mit einer runden Karte besser aussieht. Debug-Symbole behalten ihre Plaetze nach dem Ausblenden, koennen etwas ausserhalb der Karte sitzen, blenden Zonenname und Uhr beim Platzieren aus, und Positionen zuruecksetzen stellt sie wieder her.",
    ["WHATS_NEW_C_QOL_025"] = "Der Icon-Designer bleibt bei der Cursor-Mittelmarke, Overlays und der Makro-Symbolauswahl. Sammler-Kacheln, Kartenwerkzeuge, Taschenleiste, Questleisten, Portale und die anderen Cursorteile behalten ihre Originalgrafik.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools wurde neu geschrieben und optimiert. Es lädt auf Retail und Forever und kann laufen, wenn OneWoW aus ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "UI-Test listet Core-Seiten, Popups und Bestätigungsfenster. Öffne es mit /1wdt test oder dem Reiter UI-Test. Bestätigungsvorschauen schließen nur. Willkommen ist das echte Fenster.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "Das Fenster nutzt dieselbe Titelleiste wie das OneWoW-Hauptfenster. Reiter sitzen unter dieser Leiste, und der Größengriff folgt der runden Ecke.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "DevTool-Reiter nutzen dieselben Schaltflächen in Textbreite wie die Favoritenseiten des Hubs.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "Der Reiter Ereignisse, die Ereignisauswahl und das Importfenster nutzen die gemeinsamen Flächen, Schaltflächen und die Bildlaufleiste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Fehler, Monitor, Globals, Texturen und Schriften nutzen die gemeinsamen Flächen, Schaltflächen und die Bildlaufleiste. Ihre Listen und Beschriftungen folgen der Schriftgröße.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "Der Reiter Fehler hält einen gleichen Abstand zwischen den Optionen, der Fehlerliste, den Details und der Analyse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Monitor Abspielen bleibt beleuchtet, solange es läuft, und Stopp beendet es. Die Liste zeigt Addon-Symbole, schließt ausgeschaltete Addons ein, und der Tooltip listet, was das Addon tut.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "Addon-Namen enden vor den Zahlen. Die Speichergraphen skalieren vom niedrigen zum hohen Wert. Nur aktivierte zeigen, standardmäßig an, blendet ausgeschaltete Addons aus. CPU-Profiling fragt mit der gemeinsamen Bestätigung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Dieses Addon überwachen öffnet sich in einem gemeinsamen Fenster mit einem Live-Speichergraphen. Der Reiter Monitor zeigt dieselbe Art Graph für die ganze Sitzung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Dieses Fenster legt Speicher, seinen Anteil und die Änderung seit dem Öffnen in eine Blase. Live und der Speichergraph sitzen in der nächsten. CPU jetzt, Durchschnitt und Spitze haben ihre eigene Blase und ihren Graphen. Die Spitzenwertung hat einen Graphen unter den anderen Zahlen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "Frame-Inspektor nutzt die gemeinsamen Flächen und Schaltflächen. Die Hierarchie und die Frame-Details folgen der Schriftgröße und der Sprache.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "UI-Test fügt einen DevTool-Reiter neben Core hinzu. Jede Schaltfläche öffnet diese DevTool-Seite oder das Fenster, das diese Seite nutzt, damit du das echte Layout prüfen kannst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "Der Reiter UI-Test listet diese Abschnitte auf dem Reiter selbst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool läuft, wenn OneWoW aus ist. Es behält eine Kopie der gemeinsamen Fenster, und refresh_bundled_gui.py aktualisiert diese Kopie vor einer Veröffentlichung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "Wenn OneWoW aus ist, lädt DevTool, sobald es aktiviert ist, und setzt seine eigene Schaltfläche auf die Minikarte. Öffne es mit /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "Wenn OneWoW aus ist, verwendet die Minikarten-Schaltfläche das neutrale Wappen.",
    ["WHATS_NEW_C_DEV_018"] = "In den Einstellungen kannst du das OneWoW-Debugfenster oeffnen und es beim Login oeffnen lassen, ohne die Core-Flag zu bearbeiten.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "Unter Finanzen nutzen Einnahmen, Ausgaben, Gewinn und Geldbeutel dieselben abgerundeten Flächen und Schlagschatten wie die Karten darunter. Schlagschatten unter Anzeige schaltet diese Schatten weiterhin aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Klicke einen Finanzen-Eintrag irgendwo auf der Zeile, um seine Details auf- oder zuzuklappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "Der Bank-Reiter ist weg. Öffne ein gespeichertes Taschen-, Bank-, Kriegsmeuten- oder Gildeninventar aus Bags Explorer, oder klicke einen Ort unter Gegenstände.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Gegenstände öffnet sich mit der Suchleiste, Filtern und der vollen Gegenstandsliste. Du musst das Fenster nicht zuerst in der Größe ändern. Der Reiter hat keine zweite Bildlaufleiste mehr um die Gegenstandsliste. Suchen und Sortieren nutzen die Liste weiter, während Auktionspreise laden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Auktionen öffnet sich mit der Suchleiste, Filtern und der Auktionsliste. Du musst das Fenster nicht zuerst in der Größe ändern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Wenn du einem erfassten Twink Post schickst, siehst du Absender und Inhalt als Unterwegs, sobald das Senden gelingt, auch bevor du dich bei diesem Twink anmeldest.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Das Aufklappen eines Charakters unter Berufe listet Fertigkeiten, Ausrüstung und Rezepte in einem kurzen Block. Jede Zeile ist nur so hoch wie ihr Text, und die Beschriftungen bleiben in deiner Sprache. Wenn die Rezeptliste nicht geladen ist, zeigt dieser Beruf, wie viele Rezepte gespeichert sind, und die Rezeptsumme oben tut dasselbe, statt mit /0 zu enden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Aufgeklappte Zeilen unter Fortschritt und Sperren färben diese Zeilen, statt den Farbnamen hinter den Wörtern zu drucken.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "Charakterlisten geben jeder Spalte Platz für ihren vollen Text, bevor sie Extra-Breite teilen. Unter Ausrüstung werden Stärke und die anderen Werte mit dem Fenster breiter, bis die Zahl passt. Sobald das Fenster breit genug ist, bleibt jede Spalte in der Zeile.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "Unter Ausrüstung nennt das Aufklappen eines Charakters jeden Platz über seiner Ausrüstung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Das Bearbeiten eines Goldbetrags nutzt dieselben Münzsymbole oder Buchstaben, dieselbe Gruppierung und dieselben Ziffernfarben wie Anzeige - Währung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "Die Auktionshaus-Preisfläche nutzt dasselbe Fenster, dieselbe Schrift und dieselben Farben wie der Rest von OneWoW, und ihr Text folgt deiner Sprache.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "Der Preis-Reiter erscheint wieder am Auktionshaus, wenn du es öffnest.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Auktionshaus scannen startet den Scan und sagt dir, wenn er noch in der Abklingzeit ist. Die Fläche ist in Scan, Auto-Scan und Preisquelle geteilt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "Auktionshauspreise aus einem Scan, der zu früh endete, werden gelöscht, auch Gegenstände, die alle denselben Goldpreis zeigten. Scanne erneut am Auktionshaus. Das Lesen beginnt, sobald das Haus die Liste sendet. Die Preisfläche zeigt diesen Realm, wann der letzte Scan endete, wie viele Auktionen er las, wie viele Preise er speicherte und wann du erneut scannen kannst. Klicke Nächster Scan, um einen zu starten. Nach 5 Minuten kannst du erneut scannen. Innerhalb von 15 Minuten warnt sie dich zuerst, weil das Auktionshaus vielleicht keine neue Liste sendet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "AH-Preisdaten sind ein Dropdown auf der Auktionshausfläche und in den Tooltip-Werteinstellungen. Es listet OneWoW, Auctionator und TradeSkillMaster, und jede Zeile zeigt, ob diese Quelle installiert ist. Eine, die nicht installiert ist, bleibt in der Liste und lässt sich nicht wählen. Fahre darüber, um zu sehen warum.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "Die Auktionshaus-Preisfläche scrollt, wenn die Schrift größer ist. Auktionshaus scannen ist so breit wie seine Beschriftung. Letzter Scan, nächster Scan, Auktionen und Preise nutzen die normale Textfarbe, und Nächster Scan zeigt eine Mausmarkierung, weil ein Klick darauf einen Scan startet.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "Goldeinträge für Reparaturen, Post, Händler und die anderen erfassten Quellen folgen deiner Sprache, auch bereits gespeicherte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker und die AFK- und Esc-Karten zählen jetzt gelesene Post, die noch im Posteingang liegt, überspringen abgelaufene Post und zeigen, wenn du alles eingesammelt hast. Postdetails umbrechen und listen jede geladene Nachricht, nicht nur die ersten 20.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "Meldungen zum Speichern und Wiederherstellen der Aktionsleiste folgen deiner Sprache.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "AltTracker-Einstellungen können den Charakter, den du spielst, oben in Charakterlisten halten. Aktuellen Charakter oben anheften ist standardmäßig an, nach den Favoriten. Schalte es aus, um nur nach der gewählten Spalte zu sortieren.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Diese Einstellungen listen jede gespeicherte Datenbank in zwei Spalten.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Auktionszeit-Warnungen, die Markierung für deaktivierte EP und Ersatzsymbole für Dungeons erscheinen wieder.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker oeffnet den Icon-Designer nicht mehr ueber Charakternamen, Klassenzeilen, Waehrungen, Berufe, Konzentration oder die Auktions-Scan-Abklingzeit. Diese Zeilen behalten die Spielsymbole.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Catalog-Fenster, Listen und Einstellungen nutzen das gemeinsame OneWoW-Layout.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "Die Catalog-Suche findet Einträge im Catalog-Fenster. Die Hub-Suche findet auch Catalog-Gegenstände, NSCs, Quests, Rezepte und Sammelobjekte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Catalog-Listen nutzen die gemeinsamen Zeilen. Gegenstandssuche und die meisten Listen sind zwei Zeilen hoch. Quests sind drei.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Catalog-Karten, Listen und Journaleinträge können Icon Designer-Grafik nutzen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "Questzeilen nutzen den stärksten Status als Symbol: für deine Kriegsmeute abgeschlossen, auf diesem Charakter abgeschlossen, auf diesem Charakter aktiv, auf einem erfassten Twink abgeschlossen, auf einem erfassten Twink aktiv oder noch nicht begonnen. Eine rote Markierung bedeutet, dass noch ein weiterer Status gilt. Fahre über das Symbol, um zu sehen welcher. Der Favoritenstern sitzt in der Mitte der rechten Seite.",
    ["WHATS_NEW_C_CAT_007"] = "Die Katalog-Einstellungen bieten keinen Icon-Designer mehr fuer Favoriten, Sammlungs-Tags oder Queststatus-Symbole. Diese Markierungen behalten ihre Originalgrafik.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "Der Kriegsmeutenbank-Speicher liest jetzt jedes Kriegsmeutenfach. Öffne die Kriegsmeutenbank einmal, damit Explorer die Gegenstände auf jedem Fach zeigen kann.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Explorer-Ansichten Tasche und Fach halten jeden Platz in seinem Taschen- oder Fachabschnitt und zeigen jedes gespeicherte Kriegsmeutenfach plus die Reagenzientasche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer und Bank Explorer nutzen dieselbe Liste. Kriegsmeutenbank und Gildenbank bleiben oben, dann der aktuelle Charakter, dann Twinks. Öffne einen Charakter, um Bags, Bank oder die Gildenbank dieses Charakters zu wählen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Qualitätsrahmen unter Explorer auszuschalten entfernt die Rahmen sofort.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Leere Explorer-Plätze nutzen dieselbe dunkle Füllung wie Bankplätze.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Die Explorer-Schaltfläche sagt Zum Explorer wechseln, oder Zu Bags wechseln / Zur Bank wechseln, solange Explorer offen ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Vertikaler Kategorieabstand ändert auch den Abstand in der kompakten Kategorieansicht.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "Gegenstands-Overlays, Qualitätsrahmen und Leere Plätze anzeigen haben einen Explorer-Schalter. Nicht nutzbar, Ramsch abdunkeln, Ramsch-Overlay und die anderen Alle-Optionen aktualisieren Explorer ebenfalls.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Einstellungen, die für jedes Fenster gelten, zeigen Alle über dem Schalter.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "Suchverlauf kann bis zu 50 Suchen behalten. Der Standard bleibt 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, Bank und Explorer nutzen dieselben abgerundeten OneWoW-Flächen wie der Rest der Suite. Kategoriegruppen, Suche und die Taschen- und Bankleisten zeichnen keine eckigen Kästen mehr.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "Fensterleisten-Einstellungen haben einen Explorer-Schalter neben Bags und Bank für die Suchleiste, die Kopfleiste und den Erweiterungsfilter. Explorer-Liste anzeigen blendet die Charakterliste links aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Fensterleisten-Schalter für Taschen, Bank und Explorer aktualisieren das offene Fenster auf dieselbe Weise.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Taschen- und Bankplätze nutzen eine dunklere Füllung und einen dickeren Rand. Explorer beleuchtet nicht mehr jeden Platz mit dem Leuchten für neue Gegenstände.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Explorer-Plätze nutzen nicht mehr Blizzards blauen Taschenplatzrahmen. Leere Plätze sind derselbe dunkle OneWoW-Platz wie im Rest von Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer zeigt dieselben Overlays, Qualitätsrahmen, abgedunkelten Ramsch und die Waschung für nicht nutzbare Gegenstände wie die aktuellen Taschen und Banken.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Bags-Einstellungen geben den Schaltern für Bags und Bank eigenen Zeilenplatz, damit Beschriftungen und Schalter nicht mehr überlappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Gegenstände in der Bank zu verschieben aktualisiert das Bankfenster auf dieselbe Weise wie Taschen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Ein Bankfach anzuklicken und dann zu Kategorie oder Liste zu wechseln lässt die anderen Fachabschnitte nicht mehr auf dem Bildschirm.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Explorer-Gegenstände bleiben im Bags- oder Bankfenster.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "Anzeigeeinstellungen sind in Gegenstandsanzeige und Kategorieplatzierung geteilt. Beschriftungen richten sich links aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "Die Gildenbank zeigt wieder das Ansichtsmenü, die Suche, die Kategorieschaltfläche, Fachsymbole, Gold und Einzahlungssteuerungen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Bags-Einstellungen gruppieren gemeinsame Optionen. Overlays und Qualitätsrahmen haben jeweils einen Bags-Schalter und einen Bank-Schalter. Overlays auszuschalten lässt Qualitätsrahmen an Ort und Stelle.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Bank, Kriegsmeutenbank und Gildenbank öffnen sich in der Tab-Ansicht, damit Gegenstände in ihren Plätzen bleiben und du Lücken lassen kannst. Die Listenansicht sortiert weiterhin. Abstand kompakter Kategorien gilt für Taschen und Banken.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Automatisch schließen schließt Taschen und die Bank, wenn du einen Händler, die Bank oder die Gildenbank verlässt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "Dropdown-Listen öffnen sich breit genug für die vollen Gegenstandsnamen, einschließlich Erweiterung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags und Bank teilen sich eine Inventaranzeige. Persönliche Bank, Kriegsmeutenbank und Gildenbank öffnen sich im selben Bankfenster.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer öffnet die Taschen eines gespeicherten Charakters oder eine gespeicherte persönliche Bank, Kriegsmeutenbank oder Gildenbank als Nur-Lesen-Ansicht dieser Fenster. Wähle einen Charakter oder eine Gilde in der Seitenliste. /1wbags explore öffnet es ebenfalls.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Bags-Einstellungen beginnen mit Nutzung. Voller Ersatz behält OneWoW-Taschen und -Banken. Nur Explorer überlässt die aktuellen Taschen Blizzard oder einem anderen Addon, und Taschentasten, die Minikartenschaltfläche und /1wbags öffnen Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Anzeige, Fensterleisten, Kategorien und Overlays sind gruppiert. Die Bank-Fachansicht heißt Fach. Die Gildenbank hat die Kategorieansicht.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Bei ausgeblendeter Titelleiste öffnest du Einstellungen, Shopping List und Direct Deposit aus dem Menü neben dem Wappen in Bags, Bank und Gildenbank.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Tasche, Bank, Gildenbank und das Gildenbankprotokoll folgen der Titelleiste. Schmal, Normal und Keine geben diesen Platz den Gegenständen zurück. Ziehe die Titelleiste, um das Fenster zu verschieben.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Kategorien, Einstellungen, Bereinigung, die Einkaufsliste, Direct Deposit, Suche speichern und passende Gegenstände einzahlen nutzen die neuen Symbole.",
    ["WHATS_NEW_C_BAGS_035"] = "Herkunftsmarken im eigenen Kategorie-Manager behalten ihre Originalpunkte. Gruppensymbole aenderst du weiter im Kategorie-Manager. Rechtsklick auf eine Gruppenkopfzeile in der Taschenansicht oeffnet den Icon-Designer nicht mehr. Bankfach-Symbole nutzen weiter die Einzel-Symbolauswahl.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail und Shopping List zeigen dieselben Sendungen. Erstelle oder bearbeite jede Sendung in einem der beiden Fenster. Löschen warnt dich, dass es die Sendung aus beiden entfernt, ohne Farmen-Gegenstände zu entfernen oder Post zurückzurufen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Wähle Schnellsendung (Kiste), um mehrere Gegenstände an einen erfassten Twink zu senden. Lege Gegenstände hinein oder gib ihre IDs ein und setze jede Menge. Bis zur Erfüllung setzt teilweise Sendungen fort. Bis zum Stopp wiederholt sich bei jedem Briefkastenbesuch.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Neue Schnellsendungen warten auf Aktivität >> Verarbeiten am Briefkasten des Absenders. Schalte Vor dem Senden prüfen aus, um automatisch zu senden. Bestehende Farmen-Aufträge senden weiterhin automatisch.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Wähle Erweiterte Sendung (Umschlag) für Rollen, Gold, Zeitpläne und entweder Suchregeln oder eine Liste bestimmter Gegenstände. Erweiterte Einstellungen wandelt eine Schnellsendung um, ohne Absender oder Fortschritt zu verlieren.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "Der Briefkasten verkleinert sich, damit jeder Reiter und jede Schaltfläche auf dem Bildschirm bleibt, auch auf Handhelds und bei größerer UI-Skalierung. Du kannst ihn weiterhin ziehen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "Posteingang-Schaltflächen umbrechen, wenn das Fenster schmal wird. Nutze Einsammeln nach für Auktionspost und andere Kategorien. Kreuze einen Brief an, um Auswahl einsammeln, Zurück und Löschen zu sehen. Abbrechen erscheint während des Einsammelns.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Öffne Mail-Einstellungen über das Zahnrad neben Schließen, oder neben den Reitern, wenn du die Titelleiste ausblendest. Stelle dort automatisches Einsammeln von Gold und Gegenständen ein oder wechsle zum WoW-Briefkasten.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Schalte Sicherer Modus neben An ein, um unbekannte Empfänger vor dem Senden zu bestätigen. Abbrechen behält deinen Entwurf. Sicherer Modus startet aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail hindert dich daran, an dich selbst zu senden. Aktivität zeigt den Grund, wenn WoW ein Senden ablehnt, statt eine Zeitüberschreitung zu melden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "Die Einsammeln-Leiste im Posteingang gruppiert Alles, Gold, Gegenstände und Einsammeln nach, mit Ablaufsortierung rechts. Ein leerer Posteingang zeigt eine Nachricht und verblasste Zeilen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Schreiben gibt dir mehr Platz zum Schreiben. Anhänge nutzen dieselben Plätze wie Bags, und die Schaltfläche Senden zeigt das Porto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Über eine Sendung zu fahren verursacht keinen Fehler mehr.",
    ["WHATS_NEW_C_MAIL_014"] = "Die Post-Einstellungen oeffnen den Icon-Designer nicht mehr fuer Adressquellen oder Aktivitaetsmarken. Sendungssymbole bleiben. Rollensymbole zeigen nur den Rollennamen.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Öffne Einstellungen über das Zahnrad neben Schließen. Wenn du die Titelleiste ausblendest, wandert das Zahnrad neben die Reiter.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Zurück aus Einstellungen bringt deine Gegenstände wieder ins Bild.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Favoriten, Anzahlen und Listensteuerungen richten sich rechts aus. Einkauf und Farmen nutzen dieselbe Auswahlhervorhebung wie andere OneWoW-Listen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "Herstellaufträge in der Seitenleiste zeigen das Herstellen-Symbol, gefolgt vom Gegenstand, den du fertigst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Herstellen zeigt Rezepte neben ihren Materialien, einschließlich wie viel du besitzt, brauchst und noch fehlst. Bekannte Rezepte erscheinen zuerst. Die Spalten stapeln sich in schmalen Fenstern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "Deine persönliche Bank zählt jetzt zusammen mit deinen Taschen und der Kriegsmeutenbank, auch wenn Twinks suchen aus ist. Schalte es ein, um Taschen und Banken anderer Charaktere und alle erfassten Gildenbanken einzubeziehen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Weichere gebogene Kanten zeigen, wie viel du für jede Liste, jeden Herstellauftrag oder jeden Gegenstand besitzt. Klicke einen Einkaufsgegenstand, um zu sehen, wo du Kopien hast.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "Namen von Einkaufsgegenständen richten sich links aus und bleiben auf einer Zeile. Anzahlen erscheinen, sobald du die Liste öffnest, unter längeren Namen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Farmen zeigt seine Beschreibung über beiden Spalten und gruppiert Gegenstände nach Quelle. Wähle einen Gegenstand für Orte und Quellen. Sendung erstellen füllt Gegenstand und Menge für eine Schnellsendung aus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Mengen und Aktionen bleiben in denselben Spalten. Das Herstellen-Symbol wird gedämpft, wenn es kein Rezept gibt. Stern und Papierkorb passen zu Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Fahre über einen Einkaufs- oder Farmen-Gegenstand für Kürzel unter seinem Tooltip. Farmen erklärt, wie Gegenstände aus ganz OneWoW nach Quelle gruppiert werden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Rechtsklicke eine Liste und waehle Listensymbol, um es zu aendern. Waehle Kein Symbol, um es zu entfernen.",
    ["WHATS_NEW_C_SL_014"] = "Einkaufslisten behalten ein Listensymbol. Erinnerungs- und Abschluss-Symbole sind weg. Farming-Gruppen haben weiter ein Gruppensymbol.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "Unter Gold wählst du die Kontoregel oder eine Charakterüberschreibung, setzt den Betrag zum Behalten und wählst Einzahlen, Abheben oder beides. Eine Vorschau zeigt, was an der Bank passiert, und warnt dich, wenn keines gewählt ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Gegenstände trennt kriegsmeutengebundene Gegenstände und Reagenzien, Gegenstände zum Behalten und die Einzahlungsliste. Gegenstände jetzt einzahlen verschiebt nur gelistete Gegenstände.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit bietet keinen Icon-Designer mehr bei Gold, Kriegsmeute, Behalten oder Gegenstandslisten. Einlagerungsnachrichten nutzen das Standard-Haekchen, und Gegenstandszeilen behalten das Gegenstandssymbol.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Bearbeite, hefte an, lösche oder markiere einen Tracker als Favorit von seiner Zeile aus. Du kannst ihn auch von der Detail-Werkzeugleiste anheften. Wähle Bearbeiten, um sein Symbol zu ändern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "Jeder Tracker hat eigene Zeilen für Titel, Kategoriedetails und Fortschritt. Das Löschen eines Trackers fragt nach Bestätigung.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "Unter Neu zeigen Vorlagen vollfarbige Symbole und wachsen, damit ihre Beschreibungen passen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Fahre über einen angehefteten Tracker, um seine Deckkraft anzupassen, Bewegung oder Größenänderung zu sperren oder seine Bildlaufleiste auszublenden. Jeder Tracker zeigt die Leiste bei Bedarf standardmäßig. Das Mausrad funktioniert weiterhin, wenn die Leiste ausgeblendet ist.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "Ein angehefteter Tracker hat dieselbe Minimieren-Schaltfläche und dasselbe X wie die anderen angehefteten Fenster. Doppelklick oder Umschalt-Klick auf die Titelleiste minimiert oder stellt ihn wieder her. Minimiert zeigt er nur die Titelleiste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Ein angehefteter Tracker kommt nach vorn, wenn du ihn öffnest. Klicke ein angeheftetes Fenster, um es vor den Hub zu bringen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Bearbeiten an einem Tracker enthält jetzt Fraktion, Beruf und Kalenderereignis. Diese blenden nicht passende Abschnitte auf dem angehefteten Tracker aus. Ein Abschnitt auf Allianz oder Horde zeigt das in seiner Kopfzeile.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Wenn nichts auf einem angehefteten Tracker für diesen Charakter gilt, sagt der Pin das, statt leer zu bleiben.",
    ["WHATS_NEW_C_TR_010"] = "Eigene Liste erstellen fragt nicht mehr nach einem Symbol. Das Listensymbol setzt du spaeter unter Liste bearbeiten.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes wurde neu geschrieben und optimiert. Es läuft nur mit Core, auf Retail und Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notizen, Spieler, NSCs, Zonen, OneWay Pins, Gegenstände und Sammelobjekte scrollen nicht mehr die ganze Seite. Die Liste scrollt weiterhin, wenn sie mehr Einträge hat, als passen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Alle sieben Notes-Reiter richten Steuerfläche, Suchfeld, Liste und Statusleisten aus. Wenn die Schaltflächen mehr Platz brauchen, öffne Hinzufügen, um sie zu finden.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "Editorflächen nutzen dein Thema. Pin-Farben erscheinen weiterhin auf Listeneinträgen und schwebenden Notizen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Suche über der OneWay Pins-Liste, um Pins und Pakete zu filtern. Wenn nur Pins in einem Paket passen, zeigt das Öffnen des Pakets diese Pins. Deaktivierte Pakete anzeigen liegt auf der Steuerfläche.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Einstellungen auf dem OneWay Pins-Reiter öffnen sich wieder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Angeheftetes Zonenfenster bleibt auf der Zonen-Steuerfläche. Fahre darüber, um zu sehen, dass es jedes schwebende Zonenfenster zeigt oder ausblendet. Derselbe Schalter liegt weiterhin in den Notes-Einstellungen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Das Lösen einer Unterzonennotiz lässt ihre übergeordnete Zonennotiz und die OneWay Pins-Liste auf dem Bildschirm.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Klicke Bearbeiten an einer angehefteten Notiz oder Zonennotiz, um sie zu bearbeiten, oder an der Pinliste, um OneWay Pins zu öffnen. Wenn die Titelleiste ausgeblendet ist, wähle Bearbeiten aus dem Menü neben dem Wappen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Fahre über eine angeheftete Notiz oder Zonennotiz für ihren eigenen Deckkraft-Schieberegler, Bewegung sperren, Größe sperren und Bildlaufleiste ausblenden. Der Notiztext und die Aufgabenliste blenden ihre Bildlaufleisten standardmäßig aus. Du kannst beide weiterhin mit dem Mausrad scrollen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "Die OneWay Pins-Liste hat dieselben Steuerungen beim Darüberfahren in der Farbe des Pins-Dialogs. Sie behält ihre eigenen Einstellungen und funktioniert ohne Zonennotiz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "Mit An Gebietsnotizen andocken standardmäßig an wechselt die Liste auf die Seite mit mehr Platz, während du die Notiz ziehst. Ziehe die Liste selbst, um sie zu lösen und eine eigene Position zu speichern.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Doppelklick oder Umschalt-Klick auf die OneWay Pins-Titelleiste minimiert oder stellt die Liste wieder her. Sie bleibt an derselben Zonennotiz angedockt, wenn du eines der beiden Fenster minimierst oder wiederherstellst.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Gebietsnotizen anzeigen auf der Liste nutzt jetzt denselben Schalter wie Angeheftetes Zonenfenster unter Einstellungen. Er zeigt oder blendet alle Zonenfenster aus, ohne zu ändern, welche Notizen du angeheftet hast.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Listensymbole leuchten in der Notiz- oder Klassenfarbe oder passen zur Gegenstandsqualität, wenn verfügbar. Das Leuchten passt jetzt zu kleineren Set-Mitgliedern unter Sammelobjekte. Flaggen-, Kompass-, Pin-, Alarm- und Sternsymbole erscheinen wieder für NSCs und Zonen.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Notiz-Flaggen- und Kompasssymbole nutzen die Ersatzbilder der goldrunden Bilder.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "Einklapp- und Ausklappen-Schaltflächen einer angehefteten Notiz passen zu Schließen: gleiche Größe, und sie folgen dem Thema, statt hell zu bleiben.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Angeheftete Notizen, Zonennotizen, die OneWay Pins-Liste und angeheftete Tracker teilen sich dieselbe Minimieren-Schaltfläche, dasselbe X und denselben Doppelklick. Minimiert zeigt jedes Fenster nur die Titelleiste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Löschen an einer Notiz nutzt das Papierkorb-Bild. Anheften nutzt das Pin-Bild, Notizeigenschaften nutzen das Einstellungsbild, und Alarm nutzt das Alarmbild. Wegpunkt erstellen an einem NSC nutzt das Pfadbild. Zurücksetzen, Hinzufügen und Löschen an einer Aufgabe nutzen diese Bilder. Kategorien verwalten nutzt das Verwalten-Bild, Hilfe nutzt das Hilfe-Bild, und Sortieren nutzt das Sortieren-Bild.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins listet nur noch Midnight-Pakete. Classic bis The War Within und Other sind nicht mehr enthalten. Importiere eine Paketzeichenfolge, wenn du diese Pins noch willst. Eigene Pins bleiben unverändert.",
    ["WHATS_NEW_C_NOTES_021"] = "Alarmsymbole bei Spielern, NPCs, Zonen und Gegenstaenden behalten das Standard-Alarmbild. Der Icon-Designer bleibt bei Notizen, Spielern, NPCs, Zonen, deren Kategorien, Checklisten und Pins.",
    ["WHATS_NEW_C_NOTES_022"] = "Checklisten-Zeilen und Kategorie-Zeilen nutzen das Designer-Bild fuer den Icon-Designer. Nach der Wahl zeigt die Zeile weiter das gewaehlte Symbol.",
    ["WHATS_NEW_C_NOTES_023"] = "Gegenstaende und Collectibles behalten das Gegenstands- oder Collectible-Symbol. Gegenstand hinzufuegen und Gegenstandseigenschaften zeigen dieses Symbol und oeffnen den Icon-Designer nicht.",

})
