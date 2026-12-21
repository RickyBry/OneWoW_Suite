local ADDON_NAME = ...

OneWoW.Locale:Register(ADDON_NAME, "deDE", {

    ["CTX_OPEN_DD"] = "Direct Deposit öffnen",
    ["ADDON_TITLE"] = "Direkte Einzahlung",
    ["ADDON_SUBTITLE"] = "Automatische Kriegsmeutenbank Gold-Verwaltung",


    ["TAB_GOLD"] = "Gold",

    ["DIRECT_DEPOSIT_TITLE"] = "Direkte Einzahlung",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "Verwalten Sie automatisch Gold zwischen Ihrem Charakter und der Kriegsmeutenbank. Legen Sie einen Zielbetrag fest, den Sie auf Ihrem Charakter behalten möchten, und das System wird überschüssiges Gold einzahlen oder abheben, wenn Sie zu wenig haben. Perfekt für die Verwaltung von Gold über mehrere Charaktere hinweg.",
    ["DIRECT_DEPOSIT_ENABLE"] = "Direkte Einzahlung für alle Charaktere aktivieren",
    ["GOLD_MANAGEMENT"] = "Goldverwaltung",
    ["GOLD_TRANSFERS"] = "Automatische Überweisungen",
    ["GOLD_ON_OPEN"] = "Beim Öffnen der Bank",
    ["GOLD_OFF"] = "Direkte Einzahlung ist aus. Gold und Gegenstände auf der Liste werden nicht automatisch übertragen.",
    ["GOLD_NO_DIRECTION"] = "Es wird kein Gold übertragen. Wähle Einzahlen, Abheben oder beides.",
    ["GOLD_ZERO_WITHDRAW"] = "Bei einem Ziel von 0 wird nie Gold abgehoben. Gib einen höheren Betrag ein.",
    ["GOLD_DEPOSIT_ONLY"] = "Gold über %s einzahlen. Nie Gold abheben.",
    ["GOLD_WITHDRAW_ONLY"] = "Verfügbares Gold abheben, bis %s erreicht sind. Nie Gold einzahlen.",
    ["GOLD_BOTH"] = "Auf diesem Charakter %s behalten. Überschüsse einzahlen oder fehlendes Gold abheben, sofern verfügbar.",
    ["ITEM_RULES_HELP"] = "Für automatische Einzahlungen dieser Liste muss die direkte Einzahlung im Reiter Gold aktiviert sein. Gegenstände jetzt einzahlen überträgt nur Gegenstände auf der Liste.",
    ["SWEEP_HELP"] = "Diese beiden Regeln gelten auch bei ausgeschalteter direkter Einzahlung. Gegenstände auf der Behalte- oder Einzahlungsliste werden übersprungen.",
    ["KEEP_IN_BAGS"] = "In den Taschen behalten",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "Gold automatisch von Ihrer Kriegsmeutenbank einzahlen oder abheben, um einen Zielbetrag auf Ihrem Charakter zu halten, wenn Sie die Bank öffnen.",

    ["ACCOUNT_SETTINGS"] = "Kontoweite Einstellungen",
    ["ACCOUNT_SETTINGS_DESC"] = "Diese Einstellungen gelten für alle Charaktere in Ihrem Konto.",

    ["CHARACTER_SETTINGS"] = "Charakterspezifische Überschreibung",
    ["CHARACTER_SETTINGS_DESC"] = "Überschreiben Sie kontoweite Einstellungen mit benutzerdefinierten Einstellungen für diesen spezifischen Charakter. Nützlich für Bank-Twinks oder Charaktere mit besonderen Gold-Verwaltungsanforderungen.",

    ["USE_CHAR_SETTINGS"] = "Charakterspezifische Einstellungen Verwenden",
    ["USE_CHAR_SETTINGS_DESC"] = "Aktivieren Sie dies, um unterschiedliche Einstellungen für diesen Charakter anstelle der kontoweiten Einstellungen zu verwenden.",

    ["TARGET_GOLD"] = "Betrag auf dem Charakter Behalten",
    ["TARGET_GOLD_DESC"] = "Geben Sie den Betrag an Gold (in Goldstücken) ein, den Sie auf Ihrem Charakter behalten möchten. Leer lassen, um automatische Goldbewegungen zu deaktivieren, bis ein Wert gesetzt ist. 0 = kein Gold auf dem Charakter.",
    ["GOLD"] = "Gold",

    ["DEPOSIT_ENABLE"] = "Gold in Kriegsmeutenbank Einzahlen",
    ["DEPOSIT_ENABLE_DESC"] = "Wenn Sie mehr als den Zielbetrag haben, zahlen Sie den Überschuss automatisch in Ihre Kriegsmeutenbank ein.",

    ["WITHDRAW_ENABLE"] = "Gold aus Kriegsmeutenbank Abheben",
    ["WITHDRAW_ENABLE_DESC"] = "Wenn Sie weniger als den Zielbetrag haben, heben Sie automatisch aus Ihrer Kriegsmeutenbank ab, um das Ziel zu erreichen.",

    ["ITEM_DEPOSIT"] = "Automatische Gegenstands-Einzahlung",
    ["ITEM_DEPOSIT_ENABLE"] = "Automatische Gegenstands-Einzahlung Aktivieren",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "Zahlen Sie beim Öffnen der Bank automatisch bestimmte Gegenstände in Ihre ausgewählte Bank ein.",
    ["ITEM_DEPOSIT_LIST"] = "Liste der Auto-Einzahlungs-Gegenstände",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "Geben Sie die Gegenstands-ID ein oder Shift+Klick auf einen Gegenstand zum Hinzufügen:",
    ["ITEM_DEPOSIT_WARBAND"] = "Kriegsmeute",
    ["ITEM_DEPOSIT_PERSONAL"] = "Persönlich",

    ["CLEAR"] = "Löschen",


    ["MINIMAP_TOOLTIP_HINT"] = "Klicken, um Einstellungen umzuschalten",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "Jetzt einzahlen",

    ["TAB_KEYBINDS"] = "Tastenbelegung",

    ["KEYBIND_SECTION"] = "Schnellzuweisungs-Tasten",
    ["KEYBIND_DESC"] = "Fahren Sie über einen Gegenstand und drücken Sie eine Taste, um ihn sofort zur Einzahlungsliste hinzuzufügen. Tasten zuweisen unter Spielmenü > Tastaturbelegung > OneWoW Direct Deposit.",
    ["KEYBIND_ADD_PERSONAL"] = "Anvisierten Gegenstand hinzufügen – Persönliche Bank",
    ["KEYBIND_ADD_WARBAND"] = "Anvisierten Gegenstand hinzufügen – Kriegsmeutenbank",
    ["KEYBIND_ADD_GUILD"] = "Anvisierten Gegenstand hinzufügen – Gildenbank",
    ["KEYBIND_NO_ITEM"] = "Kein Gegenstand gefunden – fahren Sie zuerst über einen Gegenstand.",

    ["WARBOUND_SECTION"] = "Kriegsmeuten-Auto-Einzahlung",
    ["WARBOUND_ENABLE"] = "Alle kriegsmeutengebundenen Gegenstände automatisch einzahlen",
    ["WARBOUND_ENABLE_DESC"] = "Beim Öffnen einer Bank werden automatisch alle kriegsmeutengebundenen (accountgebundenen) Gegenstände aus Ihren Taschen in die Kriegsmeutenbank eingezahlt. Gegenstände, die bereits in Ihrer obigen Einzahlungsliste stehen, werden ausgeschlossen.",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00Automatisch eingezahlt|r |cFFFFFFFF%d kriegsmeutengebundene(r) Gegenstand/Gegenstände|r in die |cFF4A90E2Kriegsmeutenbank|r",

    ["REAGENT_ENABLE"] = "Alle Reagenzien automatisch einzahlen",
    ["REAGENT_ENABLE_DESC"] = "Beim Öffnen der Kriegsmeutenbank werden automatisch alle Handwerksreagenzien aus Ihren Taschen in die Kriegsmeutenbank eingezahlt. Gegenstände auf Ihrer Behalten-Liste, die Ihren Schlüsselwörtern entsprechen oder bereits auf Ihrer Einzahlungsliste stehen, bleiben in Ihren Taschen.",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00Automatisch eingezahlt|r |cFFFFFFFF%d Reagenzien|r in die |cFF4A90E2Kriegsmeutenbank|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "Nach Schlüsselwort behalten",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "Gegenstände, die diesem Schlüsselwort-Ausdruck entsprechen, werden in Ihren Taschen behalten und niemals automatisch eingezahlt. Verwenden Sie Schlüsselwörter wie #potion, #flask, #elixir, #consumable, getrennt durch | für \"oder\". Beispiel: #potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "z. B. #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "Bestimmte Gegenstände behalten",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "Diese Gegenstände werden immer in Ihren Taschen behalten, auch kriegsmeutengebundene Gegenstände und Reagenzien. Ziehen Sie einen Gegenstand hierher oder geben Sie seine Gegenstands-ID ein.",

    ["TOOLTIP_SECTION"] = "Tooltip-Overlay",
    ["TOOLTIP_ENABLE"] = "Einzahlungsstatus in Tooltips anzeigen",
    ["TOOLTIP_ENABLE_DESC"] = "Für die Einzahlung vorgemerkte Gegenstände zeigen ihre Zielbank am unteren Rand ihres Tooltips an.",
    ["TOOLTIP_LABEL"] = "Direkteinzahlung:",
    ["TOOLTIP_PERSONAL"] = "Persönlich",
    ["TOOLTIP_WARBAND"] = "Kriegsmeute",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "Direct-Deposit-Fenster umschalten",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "Gegenstände jetzt einzahlen",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "Schnell hinzufügen: Persönliche Bank",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "Schnell hinzufügen: Kriegsmeutenbank",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "Schnell hinzufügen: Gildenbank",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "Kriegsmeuten-Ausschlussregel",
    ["MSG_FAILED_ADD_ITEM"] = "Gegenstand konnte nicht hinzugefugt werden",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "Gegenstand bereits ausgeschlossen",
    ["MSG_ITEM_EXCLUDED"] = "Gegenstand ausgeschlossen",
    ["MSG_INVALID_ITEM_OR_BANK"] = "Ungultige Gegenstands-ID oder Banktyp",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "Gegenstand bereits in der Liste",
    ["MSG_ITEM_ADDED"] = "Gegenstand hinzugefugt",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22Eingezahlt|r %s auf |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2Abgehoben|r %s von |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800Einzahlung lauft bereits. /dddeposit pause zum Stoppen.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000Keine Gegenstande in der Einzahlungsliste.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000Keine Bank ist geoffnet.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00Starte manuelle Einzahlung von %d Stapel(n)...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00Starte manuelle Gildeneinzahlung...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000Gildeneinzahlung konnte nicht starten (Warteschlange belegt oder Gildenbank zu).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00%d Gildenbewegung(en) eingereiht...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22Eingezahlt|r |cFFFFFFFF%dx %s|r auf %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000Einzahlung nicht moglich|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000Loschen fehlgeschlagen - keine itemID|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000Gegenstand nicht in der Liste: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00Einzahlung abgeschlossen!|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFF%d Gegenstandstyp(en) eingezahlt|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000Einzahlung von %d Gegenstandstyp(en) fehlgeschlagen|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800Einzahlung pausiert.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000Einzahlung gestoppt.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800Entfernt|r %s |cFFFFFFFFvon|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00Verschoben|r %s |cFFFFFFFFvon|r %s |cFFFFFFFFnach|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00Hinzugefugt|r %s |cFFFFFFFFzu|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800Keine Einzahlung aktiv.|r",
    ["CHAT_USAGE"] = "|cFFFF8800Verwendung: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})
