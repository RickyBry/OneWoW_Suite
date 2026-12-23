Spielerseitige Chat-Befehle der OneWoW-Suite. Befehle wirken nur, wenn das Addon **installiert und aktiviert** ist (siehe [Funktionen verwalten](Getting-Started)).

Die **Addon-Karten** auf Start zeigen den primären `/1w…`-Befehl jeder Funktion. **Befehlsoptionen** auf Start listet Unterbefehle von Direct Deposit und Shopping List.

Debug- und Entwickler-only-Befehle fehlen hier.

## Hub (OneWoW)

| Befehl | Wirkung |
|--------|---------|
| `/1w` | OneWoW-Hub umschalten |

Die Funktionsauswahl jederzeit über **Einstellungen → Funktionen verwalten** erneut öffnen (Link auf dem Tab Start).

## Funktionsmodule

| Funktion | Befehl | Wirkung |
|----------|--------|---------|
| [Bags](Bags) | `/1wbags` | Bags-UI umschalten |
| [Notes](Notes) | `/1wn` | Notes im Hub öffnen |
| [AltTracker](AltTracker) | `/1wat` | AltTracker im Hub öffnen |
| [AltTracker](AltTracker) | `/1wat status` | Aktuelle Saison und die Listen anzeigen, die Progress verfolgt |
| [Catalog](Catalog) | `/1wcat` | Catalog im Hub öffnen |
| [Trackers](Trackers) | `/1wt` | Trackers im Hub öffnen |
| [QoL](QoL) | `/1wqol` | QoL im Hub öffnen |
| [Shopping List](Shopping-List) | `/1wsl` | Shopping-List-Fenster umschalten |
| [Mail](Mail) | `/1wmail` | Mail-UI umschalten |
| [Direct Deposit](Direct-Deposit) | `/1wdd` | Direct-Deposit-Fenster umschalten |
| Direct Deposit | `/1wdd deposit` | Manuelle Einzahlung starten |
| Direct Deposit | `/1wdd pause` oder `stop` | Laufende Einzahlung anhalten |

## Dienstprogramme

| Funktion | Befehl | Wirkung |
|----------|--------|---------|
| [DevTools](DevTool) | `/1wdt` | DevTools-Fenster umschalten |
| [DevTools](DevTool) | `/1wdt devmode` | Schwebende Fehlerliste umschalten |

### Zusätze für Shopping List

| Argumente | Wirkung |
|-----------|---------|
| *(keine)* | Fenster umschalten |
| `show` / `hide` | Ein- oder ausblenden |
| `help` | Hilfe ausgeben |
| `add <itemID>` | Diesen Gegenstand zur aktiven Liste hinzufügen (Menge 1) |

## QoL-Modul-Kürzel

Diese brauchen geladenes **QoL**. Manche existieren nur, solange das Modul aktiv ist.

| Befehl | Modul | Wirkung |
|--------|-------|---------|
| `/bagbar` `/owbb` | Bag Bar | Bag-Bar-Modul ein- oder ausschalten |
| `/copytext` `/ct` | Copy Text | UI-Text unter dem Cursor in den Kopierdialog übernehmen (nur solange Copy Text aktiv ist) |

## Siehe auch

* [Erste Schritte](Getting-Started)
* [Installation](Install)
* [Versionshinweise](Release-Notes)
* [Bags-Suchsyntax](Bags-Search-Syntax) — Ausdrücke in der Bags-Suche (und verwandten Suite-Suchen), keine Slash-Befehle
