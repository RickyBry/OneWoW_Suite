**OneWoW Direct Deposit** hält Gold und ausgewählte Gegenstände automatisch zwischen Taschen und Banken in Bewegung — besonders die **Kriegsmeutenbank**.

**Voraussetzung:** [OneWoW](Home)-Kern. **Direct Deposit** unter [Funktionen verwalten](Getting-Started) aktivieren.

**Öffnen:** `/1wdd` (siehe [Slash-Befehle](Slash-Commands)). Manuelle Einzahlung: `/1wdd deposit`; Pause/Stopp: `/1wdd pause` oder `stop`.

---

## Goldziele

* Festlegen, wie viel Gold jeder Charakter behalten soll
* Leer lassen, um Goldziele zu ignorieren, bis Ihr einen Wert eintragt; **0** zahlt bei aktivierter Einzahlung alles Gold in die Kriegsmeute ein
* Beim Öffnen der Bank: Überschuss in die Kriegsmeute einzahlen oder abheben, wenn Ihr unter dem Ziel seid
* Accountweite Vorgaben mit Überschreibungen pro Charakter (praktisch für Bank-Twinks vs. Mains)

---

## Automatische Gegenstandseinzahlung

* Liste per Gegenstands-ID, Drag-and-drop oder **Schnellhinzufügen-Tastaturbelegung** bauen, während Ihr über einem Taschengegenstand steht
* Ziel pro Gegenstand: Kriegsmeutenbank, Persönliche Bank oder Gildenbank
* Einzahlungen laufen, wenn Ihr eine passende Bank öffnet
* **Jetzt einzahlen** oder `/1wdd deposit` für einen Sweep auf Abruf; `/1wdd pause` oder `stop`, um mitten im Lauf zu halten
* Tooltips können das vorgesehene Ziel gelisteter Gegenstände zeigen

### Kriegsmeutengebundener Sweep

Optional: Beim Öffnen einer Bank jeden kriegsmeutengebundenen Gegenstand aus den Taschen in die Kriegsmeutenbank einzahlen. Gegenstände, die schon auf Eurer Pro-Gegenstand-Liste stehen, behalten ihre eigene Route.

Ausnahmen behalten:

* **Nach Schlüsselwort behalten** — Ausdruck wie `#potion | #flask` (dieselbe Sprache wie [Bags-Suche](Bags-Search-Syntax))
* **Bestimmte Gegenstände behalten** — diese Gegenstands-IDs immer in den Taschen lassen

---

## Tastaturbelegung

Unter **Spielmenü → Tastaturbelegung → OneWoW Direct Deposit** (auch im Addon zusammengefasst):

* Fenster umschalten
* Gegenstände jetzt einzahlen
* Schnell hinzufügen zu Persönlicher Bank / Kriegsmeutenbank / Gildenbank, während Ihr über einem Gegenstand steht

---

## Tipps

* Auf dem Main ein bequemes Goldziel setzen und `0` (oder einen kleinen Puffer) auf Farm-Twinks.
* Nach Schlüsselwort behalten nutzen, damit Verbrauchsgüter, die in den Taschen bleiben sollen, einen kriegsmeutengebundenen Sweep überstehen.

## Siehe auch

* [Bags-Suchsyntax](Bags-Search-Syntax)
* [Slash-Befehle](Slash-Commands)
* [Erste Schritte](Getting-Started)
