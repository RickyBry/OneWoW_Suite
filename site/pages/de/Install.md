Installiert **OneWoW** (erforderlich) plus nur die optionalen `OneWoW_*`-Ordner, die Ihr braucht. Ihr müsst nicht jedes Addon aus dem Paket kopieren.

## Das Paket holen

| Quelle | Hinweise |
|--------|----------|
| **CurseForge** | Installieren und aktualisieren wie jedes andere Addon |
| **Discord** | Community-Bot-Befehl, der ein Zip im gleichen Layout wie CurseForge liefert |
| **GitHub** | In Ordnung, wenn Ihr Repos schon klont — diese Seite erklärt kein Git |

Website und Community: [https://onewow.net/](https://onewow.net/)

## Ordner nach AddOns legen

1. Zip so entpacken, dass Ihr Ordner wie `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL` seht — nicht noch einen Extra-Hüllordner um alles.
2. Diese Ordner hierhin kopieren:

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. Auf dem Charakterauswahlbildschirm **Addons** öffnen und `OneWoW` plus die optionalen Module aktivieren, die Ihr installiert habt.
4. Einloggen (oder `/reload`, wenn Ihr schon in der Welt seid).
5. `/1w` tippen, um den Hub zu öffnen.
6. Unter **Funktionen verwalten** optionale Module ein- oder ausschalten. Ausschalten **entlädt** das Modul — es wird nicht nur versteckt.

## Was die Ordner bedeuten

| Art | Beispiele | Hinweise |
|-----|-----------|----------|
| **Erforderlich** | `OneWoW` | Kern-Hub und gemeinsame UI |
| **Funktionsmodule** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | Unter Funktionen verwalten aktivieren |
| **Catalog-Daten** | `OneWoW_CatDB_*` | CatDB-Pakete (ein Addon pro Erweiterung, Sonstiges und Berufe) — zusammen mit Catalog aktivieren |
| **AltTracker-Daten** | `OneWoW_AltTracker_*` | Begleitdaten für AltTracker — zusammen mit AltTracker aktivieren |
| **Werkzeuge** | `OneWoW_Utility_DevTool` | Optionaler Entwickler-Inspektor im Spiel |

Wenn eine Funktion nach dem Aktivieren leer wirkt, prüft, ob die zugehörigen Datenordner unter `AddOns` liegen und aktiviert sind.

## Siehe auch

* [Erste Schritte](Getting-Started)
* [FAQ](FAQ)
