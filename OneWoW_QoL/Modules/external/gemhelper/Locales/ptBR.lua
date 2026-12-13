local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["GEMHELPER_TITLE"] = "Ajudante de gemas",
    ["GEMHELPER_DESC"] = "Lista as gemas nas suas bolsas que cabem no engaste aberto. Clique em uma gema para pegá-la.",
    ["GEMHELPER_TOGGLE_LIST"] = "Mostrar lista de gemas",
    ["GEMHELPER_TOGGLE_LIST_DESC"] = "Mostra as gemas compatíveis ao lado da janela de engaste.",
    ["GEMHELPER_EMPTY"] = "Não há gemas compatíveis nas suas bolsas.",
})
