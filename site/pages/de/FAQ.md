Häufige Fragen zu Installation und Nutzung von OneWoW. Weitere Einträge folgen, sobald sie im Community-Support auftauchen.

## Installation und Ordner

### Brauche ich jeden `OneWoW_*`-Ordner?

Nein. Installiert **OneWoW** (erforderlich) plus die optionalen Funktionen, die Ihr wollt. Siehe [Installation](Install).

### Catalog oder AltTracker wirkt leer

Diese Funktionen brauchen ihre Begleit-Datenordner (`OneWoW_CatDB_*` / `OneWoW_AltTracker_*`), vorhanden und aktiviert. Catalog-Daten sind die CatDB-Pakete (ein Addon pro Erweiterung, Sonstiges und Berufe). Die Elternfunktion unter **Funktionen verwalten** einschalten; die Begleiter laden mit. Siehe [Catalog](Catalog) und [AltTracker](AltTracker).

### Wo bekomme ich das Paket?

CurseForge oder das Zip des Discord-Community-Bots — gleiches Layout. Website: [https://onewow.net/](https://onewow.net/).

## Funktionen verwalten

### Ich habe ein Modul ausgeschaltet, aber es fühlt sich noch „da“ an

Ausschalten unter **Funktionen verwalten** **entlädt** das Addon — es wird nicht nur versteckt. Wenn etwas trotzdem erscheint, prüft, ob der Ordner nicht nur in der Addon-Liste der Charakterauswahl fest aktiviert ist, dann `/reload`.

### Kann ich Shopping List ohne AltTracker nutzen?

Ja. Shopping List unter Funktionen verwalten aktivieren; Storage kann für Twink-/Bank-Scans laden, auch wenn der AltTracker-Hub aus ist. Siehe [Shopping List](Shopping-List).

## Suche und Schlüsselwörter

### Warum funktionieren lokalisierte `#`-Schlüsselwörter aus einem anderen Addon nicht?

OneWoW-Schlüsselwörter sind **nur Englisch** (`#epic`, `#armor`, …). Fremde Kategorie-Dialekte über Bags **Importieren von...** einlesen, damit sie umgewandelt werden. Siehe [Suchsyntax](Bags-Search-Syntax).

### Slash-Befehle tun nichts

Die Funktion muss **installiert und aktiviert** sein. Die Liste steht unter [Slash-Befehle](Slash-Commands), dann Funktionen verwalten prüfen.

## Konflikte und Hilfe

### Bags gegen Standardtaschen / andere Taschen-Addons

Nur eine primäre Taschen-UI aktivieren, die Ihr wirklich nutzen wollt, sonst überlappende Tastenbelegungen und Fenster. OneWoW Bags öffnet mit `/1wbags` (siehe [Bags](Bags)).

### Wo bekomme ich Hilfe?

[https://onewow.net/support/](https://onewow.net/support/) listet alle Kanäle: Docs auf dieser Site, E-Mail, Discord, CurseForge-Kommentare und GitHub-Issues. Einen wählen. Das ist besser, als die GitHub-Wiki-Oberfläche zu bearbeiten.

## Siehe auch

* [Installation](Install)
* [Erste Schritte](Getting-Started)
* [Slash-Befehle](Slash-Commands)
