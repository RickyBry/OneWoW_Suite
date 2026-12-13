local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["KEYSTONE_TITLE"] = "Mythischer Schlüsselstein",
    ["KEYSTONE_DESC"] = "Setzt Euren Schlüsselstein ein, wenn das Schlüsselstein-Fenster sich öffnet, sofern der Platz leer ist und der Schlüsselstein in Euren Taschen liegt.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Automatisch einsetzen",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Setzt Euren Schlüsselstein ein, wenn das Fenster sich öffnet und der Platz leer ist.",
})
