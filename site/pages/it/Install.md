Installa **OneWoW** (obbligatorio) e solo le cartelle `OneWoW_*` opzionali che ti servono. Non devi copiare tutti gli addon del pacchetto.

## Ottenere il pacchetto

| Origine | Note |
|--------|--------|
| **CurseForge** | Installa e aggiorna come qualsiasi altro addon |
| **Discord** | Il bot della community consegna uno zip nello stesso formato di CurseForge |
| **GitHub** | Va bene se cloni già i repository — questa pagina non insegna git |

Sito e community: [https://onewow.net/](https://onewow.net/)

## Metti le cartelle in AddOns

1. Estrai lo zip finché non vedi cartelle chiamate `OneWoW`, `OneWoW_Bags`, `OneWoW_QoL` — non una cartella extra che avvolge tutto.
2. Copia quelle cartelle in:

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. Nella schermata di selezione del personaggio, apri **AddOns** e attiva `OneWoW` più i moduli opzionali che hai installato.
4. Entra (o `/reload` se eri già nel mondo).
5. Digita `/1w` per aprire l'hub.
6. Usa **Gestisci funzioni** per attivare o disattivare i moduli opzionali. Disattivare una funzione la **scarica** — non la nasconde soltanto.

## Cosa significa ogni cartella

| Tipo | Esempi | Note |
|------|----------|--------|
| **Obbligatorio** | `OneWoW` | Hub centrale e interfaccia condivisa |
| **Moduli di funzione** | `OneWoW_Bags`, `OneWoW_QoL`, `OneWoW_AltTracker`, `OneWoW_Catalog`, `OneWoW_Trackers`, `OneWoW_Notes`, `OneWoW_ShoppingList`, `OneWoW_Mail`, `OneWoW_DirectDeposit` | Attivali in Gestisci funzioni |
| **Dati di Catalog** | `OneWoW_CatDB_*` | Pacchetti CatDB (un addon per espansione, Altro e professioni) — attivali insieme a Catalog|
| **Dati di AltTracker** | `OneWoW_AltTracker_*` | Dati compagni di AltTracker — attivali insieme ad AltTracker |
| **Strumenti** | `OneWoW_Utility_DevTool` | Ispettore sviluppatore opzionale, in gioco |

Se una funzione sembra vuota dopo l'attivazione, controlla che le cartelle dati compagne siano anche in `AddOns` e attivate.

## Correlati

* [Per iniziare](Getting-Started)
* [FAQ](FAQ)
