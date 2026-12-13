local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["QUESTPLATES_TITLE"] = "Placas de misión",
    ["QUESTPLATES_DESC"] = "Muestra un icono de misión y el progreso del objetivo en la placa de nombre de una criatura que todavía cuenta para una misión que tienes aceptada.",
    ["QUESTPLATES_TOGGLE_PROGRESS"] = "Mostrar progreso",
    ["QUESTPLATES_TOGGLE_PROGRESS_DESC"] = "Muestra en la placa de nombre lo avanzado que está el objetivo.",
})
