local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["AUCTIONHOUSE_TITLE"] = "Casa de subastas - Expansión actual",
    ["AUCTIONHOUSE_DESC"] = "Filtra automáticamente la casa de subastas para mostrar solo objetos de la expansión actual cuando la abres.",
})
