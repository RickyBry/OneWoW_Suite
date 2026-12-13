local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — itIT (no official IT client), pending native review.
OneWoW.Locale:Register(M._scope, "itIT", {

    ["WAYGUIDE_TITLE"] = "Guida del percorso",
    ["WAYGUIDE_DESC"] = "Mostra la distanza e un indicatore che lascia passare i clic per la missione seguita o il punto personale. Una freccia resta sul bordo dello schermo quando l'obiettivo e fuori schermo, e l'indicatore si nasconde all'arrivo.",
    ["WAYGUIDE_GUIDE"] = "Guida di direzione",
    ["WAYGUIDE_GUIDE_DESC"] = "Segue la missione seguita o il punto personale con la distanza e un indicatore che non blocca i clic.",
    ["WAYGUIDE_DISTANCE"] = "%d m",
})
