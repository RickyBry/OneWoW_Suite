local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["FASTFORWARD_TITLE"] = "Avanzamento rapido",
    ["FASTFORWARD_DESC"] = "Salta automaticamente i filmati e le scene cinematiche di gioco e può nascondere o silenziare il ritratto della testa parlante. Tieni premuto un tasto modificatore qualsiasi mentre un filmato o una scena inizia per guardarla invece.",
    ["FASTFORWARD_TOGGLE_MOVIES"] = "Salta filmati",
    ["FASTFORWARD_TOGGLE_MOVIES_DESC"] = "Ferma automaticamente i filmati di gioco quando iniziano la riproduzione.",
    ["FASTFORWARD_TOGGLE_CINEMATICS"] = "Salta scene cinematiche",
    ["FASTFORWARD_TOGGLE_CINEMATICS_DESC"] = "Annulla automaticamente le sequenze cinematiche di gioco quando iniziano.",
    ["FASTFORWARD_TOGGLE_INSTANCE"] = "Solo nelle istanze",
    ["FASTFORWARD_TOGGLE_INSTANCE_DESC"] = "Salta filmati e scene cinematiche solo mentre sei in una spedizione, incursione o altra istanza.",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE"] = "Rispetta le non annullabili",
    ["FASTFORWARD_TOGGLE_UNCANCELLABLE_DESC"] = "Non tenta di saltare le scene cinematiche che il gioco contrassegna come non annullabili.",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD"] = "Nascondi la testa parlante",
    ["FASTFORWARD_TOGGLE_HIDE_TALKING_HEAD_DESC"] = "Nasconde il ritratto della testa parlante quando sta per apparire e ne silenzia la voce. La cornice resta al suo posto, così il resto dell'interfaccia non si sposta.",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD"] = "Silenzia la testa parlante",
    ["FASTFORWARD_TOGGLE_MUTE_TALKING_HEAD_DESC"] = "Silenzia la voce della testa parlante e lascia il ritratto visibile.",
})
