local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esES, pending native review.
OneWoW.Locale:Register(M._scope, "esES", {

    ["AUCTIONHOUSE_TITLE"] = "Casa de subastas - Expansión actual",
    ["AUCTIONHOUSE_DESC"] = "Filtra automáticamente la casa de subastas para mostrar solo objetos de la expansión actual cuando la abres.",
})
