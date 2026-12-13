local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["SPELLRANKS_TITLE"] = "Rangos de hechizos",
    ["SPELLRANKS_DESC"] = "Cuando aprendes un rango mas alto de un hechizo que esta en una barra de accion, el rango inferior se sustituye al salir de combate. Las macros no se modifican.",
    ["SPELLRANKS_UPGRADE"] = "Actualizar rangos de la barra",
    ["SPELLRANKS_UPGRADE_DESC"] = "Al salir de combate, coloca el rango mas alto que conoces en los huecos que aun tienen un rango inferior de ese hechizo.",
})
