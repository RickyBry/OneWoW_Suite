**OneWoW Direct Deposit** tiene in movimento oro e oggetti scelti tra le tue borse e le banche in automatico — soprattutto la **Banca della Brigata**.

**Richiede:** nucleo [OneWoW](Home). Attiva **Direct Deposit** in [Gestisci funzioni](Getting-Started).

**Apri:** `/1wdd` (vedi [Comandi](Slash-Commands)). Deposito manuale: `/1wdd deposit`; pausa/stop: `/1wdd pause` o `stop`.

---

## Obiettivi di oro

* Imposta quanto oro ogni personaggio deve tenere
* Lascia vuoto per ignorare l'obiettivo oro finché non inserisci un valore; usa **0** per depositare tutto l'oro nella Brigata quando il deposito è attivo
* All'apertura della banca: deposita l'eccesso nella Brigata, o preleva se sei sotto l'obiettivo
* Predefiniti a livello di account con override per personaggio (comodo per alt banca rispetto ai main)

---

## Deposito automatico oggetti

* Costruisci un elenco per ID oggetto, trascinando, o con **assegnazioni tasti di aggiunta rapida** passando il mouse su un oggetto in borsa
* Destinazione per oggetto: Banca della Brigata, Banca personale o Banca di gilda
* I depositi partono quando apri una banca corrispondente
* **Deposit Now** o `/1wdd deposit` per una passata a richiesta; `/1wdd pause` o `stop` per fermarti a metà
* Le descrizioni possono mostrare la destinazione in coda degli oggetti in elenco

### Passata dei vincolati alla Brigata

Opzionale: all'apertura di una banca, deposita nella Banca della Brigata ogni oggetto vincolato alla Brigata dalle borse. Gli oggetti già nel tuo elenco per oggetto tengono il proprio instradamento.

Eccezioni da tenere:

* **Keep by Keyword** — espressione tipo `#potion | #flask` (la stessa lingua della [ricerca Bags](Bags-Search-Syntax))
* **Keep Specific Items** — lascia sempre quegli ID oggetto nelle borse

---

## Assegnazione tasti

In **Menu di gioco → Assegnazione tasti → OneWoW Direct Deposit** (anche riassunto nell'addon):

* Apri o chiudi la finestra
* Deposita oggetti ora
* Aggiunta rapida a Banca personale / della Brigata / di gilda passando il mouse su un oggetto

---

## Consigli

* Imposta un obiettivo oro comodo sul main e `0` (o un piccolo cuscinetto) sugli alt di farm.
* Usa Keep-by-Keyword così i consumabili che vuoi nelle borse sopravvivono a una passata di vincolati alla Brigata.

## Correlati

* [Sintassi di ricerca Bags](Bags-Search-Syntax)
* [Comandi](Slash-Commands)
* [Per iniziare](Getting-Started)
