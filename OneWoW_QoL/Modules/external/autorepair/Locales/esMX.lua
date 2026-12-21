local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["AUTOREPAIR_TITLE"] = "Reparación automática",
    ["AUTOREPAIR_DESC"] = "Repara automáticamente todo tu equipo cuando visitas a un comerciante que admite reparaciones. Muestra el coste en el chat.",
    ["AUTOREPAIR_TOGGLE_GUILD"] = "Usar reparación del banco de hermandad",
    ["AUTOREPAIR_TOGGLE_GUILD_DESC"] = "Intenta usar el banco de hermandad para los costes de reparación antes de usar tu propio oro.",

    ["AUTOREPAIR_GUILD"] = "Reparado automáticamente con el banco de hermandad por %s",
    ["AUTOREPAIR_DONE"] = "Reparado automáticamente por %s",
    ["AUTOREPAIR_NO_FUNDS"] = "Fondos insuficientes para la reparación automática",

})
