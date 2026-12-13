local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["KEYSTONE_TITLE"] = "Piedra angular mítica",
    ["KEYSTONE_DESC"] = "Cuando se abre la ventana de la piedra angular mítica, introduce tu piedra angular si la ranura está vacía y está en tus bolsas.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Insertar automáticamente",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Introduce tu piedra angular mítica cuando se abre la ventana y la ranura está vacía.",
})
