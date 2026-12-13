local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["FISHING_TITLE"] = "Strumenti da pesca",
    ["FISHING_DESC"] = "Un pulsante sicuro equipaggia una canna dalle borse, applica un'esca dalle borse e lancia. Musica, ambiente e dialoghi si abbassano mentre peschi e tornano quando ti fermi. In combattimento non fa nulla, e se ti fermi vieni lasciato in pace.",
    ["FISHING_CAST"] = "Lancia pesca",
    ["FISHING_CAST_DESC"] = "Ogni clic fa il passo successivo: equipaggia una canna da pesca dalle borse, applica un'esca se quell'opzione e attiva, poi lancia. Un solo clic non puo finire un'esca e iniziare a pescare.",
    ["FISHING_LURE"] = "Applica esca",
    ["FISHING_LURE_DESC"] = "Se la canna non ha un incantamento, il pulsante di lancio applica un'esca da pesca dalle borse prima di lanciare.",
    ["FISHING_REEL"] = "Recupera il galleggiante",
    ["FISHING_REEL_DESC"] = "Il codice di un addon non puo fare clic sul galleggiante in modo sicuro, quindi questo non lo preme per te.",
    ["FISHING_SOUNDS"] = "Abbassa l'altro audio",
    ["FISHING_SOUNDS_DESC"] = "Mentre peschi, abbassa musica, ambiente e dialoghi, poi li ripristina quando ti fermi. Gli effetti restano alti per sentire il galleggiante.",
})
