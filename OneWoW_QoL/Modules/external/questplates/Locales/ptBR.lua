local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["QUESTPLATES_TITLE"] = "Placas de missão",
    ["QUESTPLATES_DESC"] = "Mostra um ícone de missão e o progresso do objetivo na placa de identificação de uma criatura que ainda conta para uma missão aceita.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Mostrar progresso",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Mostra na placa de identificação o quanto o objetivo já avançou.",
})
