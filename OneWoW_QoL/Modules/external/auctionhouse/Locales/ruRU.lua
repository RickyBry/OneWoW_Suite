local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["AUCTIONHOUSE_TITLE"] = "Аукцион - текущее дополнение",
    ["AUCTIONHOUSE_DESC"] = "Автоматически фильтрует аукцион, чтобы при открытии показывались только предметы текущего дополнения.",
})
