**OneWoW Shopping List** merkt, was Ihr kaufen, herstellen oder farmen müsst — und zeigt, was Ihr auf diesem Charakter oder im ganzen Account schon besitzt.

**Voraussetzung:** [OneWoW](Home)-Kern. **Shopping List** unter [Funktionen verwalten](Getting-Started) aktivieren.

**Öffnen:** `/1wsl` (siehe [Slash-Befehle](Slash-Commands))

---

## Listen und Statusfarben

* Mehrere Listen (angepinnte **Hauptliste** plus eigene); Favoriten, Umbenennen, Import/Export
* Gegenstände per ID hinzufügen, aus Taschen ziehen oder eine Liste einfügen (ungelöste Namen lassen sich mit **Alle scannen** nachziehen)
* Mengen pro Gegenstand plus ein Listenmultiplikator, der alles skaliert
* Statusfarben: **grün** (dieser Charakter deckt es), **blau** (Kriegsmeute / Twinks decken es), **gelb** (teilweise), **rot** (nichts)
* Status beim Darüberfahren für genaue Orte; Rechtsklick, um Gegenstände zu verschieben oder einen Handwerksauftrag zu starten

Slash-Zusätze: `show` / `hide` / `help` / `add <itemID>` auf jedem Shopping-List-Alias.

---

## Herstellung

Auf der Berufs-Herstellungsseite:

* **Liste erstellen** / **Zur *-Liste hinzufügen** / **Zur Liste hinzufügen** — Reagenzien eines Rezepts in eine Liste schieben (**Umschalt-Klick** für die Herstellungsanzahl)
* Grünes **HERSTELLEN** auf einer Zeile erzeugt eine `Craft: …`-Unterliste der Reagenzien (wirdende zusammengeführt, wenn Ihr den Auftrag erneut aufgebt)

Mit installiertem **OneWoW_CatDB_TradeSkillDB** kann HERSTELLEN Rezepte wählen und zeigen, welche Charaktere sie kennen; Qualitätsstufen-Reagenzien gelten beim Scannen als austauschbar. **Aufträge** bekommen ähnliche Schaltflächen „Reagenzien auf die Liste“.

---

## Taschen, Tooltips und Twinks

* Warenkorb-Symbol auf Taschenplätzen, die auf einer Liste stehen; optionale AH-Suche und „Shopping List öffnen“-Taschenknöpfe (alles abschaltbar)
* Tooltips zeigen Bedarf vs. Besitz, wenn der Gegenstand gelistet ist
* **Twinks suchen** (pro Liste) zählt Taschen/Banken der Twinks und bekannte Gildenbanken; die Kriegsmeutenbank zählt immer
* Ohne AltTracker-**Storage** bleibt der Scan auf Taschen dieses Charakters plus Kriegsmeutenbank beschränkt
* Chat-Beutehinweis, wenn ein gelisteter Gegenstand droppt (kurze Abklingzeit pro Gegenstand)

---

## Tipps

* Shopping List unter Funktionen verwalten aktivieren, auch wenn der AltTracker-Hub aus bleibt — Storage kann trotzdem für den Twink-Scan laden.
* Catalog-**Tradeskills**-Daten behalten, wenn Ihr Euch auf HERSTELLEN / Rezeptwähler verlasst.

## Siehe auch

* [Bags](Bags)
* [Catalog](Catalog)
* [AltTracker](AltTracker)
* [Slash-Befehle](Slash-Commands)
