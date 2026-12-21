local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["ACHIEVEUNTRACK_TITLE"] = "Dejar de seguir logros completados",
    ["ACHIEVEUNTRACK_DESC"] = "Busca y deja de seguir automáticamente los logros ya completados al iniciar sesión. Libera ranuras de seguimiento ocultas que pueden quedar bloqueadas tras un fallo o una finalización entre personajes.",

    ["ACHIEVEUNTRACK_UNTRACKED"] = "Logro completado dejado de seguir: %s",

})
