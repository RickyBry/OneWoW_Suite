local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["WAYGUIDE_TITLE"] = "Guia de ruta",
    ["WAYGUIDE_DESC"] = "Muestra la distancia y un marcador que deja pasar los clics para la mision seguida o el punto de ruta personal. Una flecha queda en el borde de la pantalla cuando el objetivo esta fuera, y el marcador se oculta al llegar.",
    ["WAYGUIDE_GUIDE"] = "Guia de direccion",
    ["WAYGUIDE_GUIDE_DESC"] = "Sigue la mision seguida o el punto de ruta personal con la distancia y un marcador que no bloquea los clics.",
    ["WAYGUIDE_DISTANCE"] = "%d m",
})
