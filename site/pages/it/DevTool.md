**OneWoW DevTools** è un **ispettore sviluppatore** opzionale. Serve per lavoro sugli addon, esplorare l'interfaccia e risolvere problemi — non è necessario per giocare.

**Richiede:** nucleo [OneWoW](Home). Attiva **DevTools** in [Gestisci funzioni](Getting-Started) (sta nel gruppo utility, non nell'elenco funzioni abituale).

**Apri:** `/1wdt` (vedi [Comandi](Slash-Commands))

La finestra è ridimensionabile. Dimensione e posizione vengono ricordate. **Si chiude quando entri in combattimento**.

---

## Per chi è

* Autori di addon che devono ispezionare frame, eventi o errori Lua
* Chi esplora texture, font e colori
* Chi insegue un conflitto o un errore Lua

Se vuoi solo Bags, QoL e il resto della suite giocatore, lascia DevTools spento.

---

## Cosa puoi fare

Schede, in quest'ordine: **Frame**, **Events**, **Errors**, **Monitor**, **Globals**, **Textures**, **Fonts**, **Sounds**, **Colors**, **Layout**, **Editor**, **Settings**.

### Frame

Scegli un frame sotto il cursore, percorri l'albero padre/figlio, cerca per nome e copia i dettagli. I segreti di combattimento (12.0+) restano mascherati quando non si possono leggere.

### Events

Avvia, metti in pausa e filtra un registro eventi dal vivo. Firehose opzionale (tutti gli eventi — rumoroso).

### Errors

Errori Lua della sessione con stack e copia. Elenco fluttuante DEVMODE opzionale (`/1wdt devmode`). Se è installato **!BugGrabber**, le stesse catture compaiono qui.

### Monitor

Memoria per addon e colonne opzionali CPU / profiler del motore.

### Globals

Sfoglia globali, tabelle `Enum` e dati addon. Preferiti e aiuti di copia. I segreti restano mascherati.

### Textures, Fonts, Sounds, Colors, Layout

Sfoglia atlas, oggetti font, suoni, selettori colore e una griglia a schermo.

### Editor

Frammenti Lua in gioco. **Run** esegue Lua a livello addon — esegui solo codice che capisci.

### Settings

Tema, lingua (tutte e 11 le lingue della suite) e pulsante minimappa.

---

## Consigli

* Attivalo solo quando ti serve. È un'utility, non parte del set giocatore predefinito.
* La finestra non resta aperta in combattimento.
* Errori e dettagli dei frame si copiano meglio da qui che dallo spam in chat.

## Correlati

* [Per iniziare](Getting-Started)
* [Comandi](Slash-Commands)
* [Developers](Developers)
