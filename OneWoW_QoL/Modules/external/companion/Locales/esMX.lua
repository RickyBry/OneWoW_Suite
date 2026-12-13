local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["COMPANION_TITLE"] = "Mascota de compañía",
    ["COMPANION_DESC"] = "Invoca una mascota favorita aleatoria unos segundos después de que el juego retire la tuya. Cuentan la muerte, las pantallas de carga, las rutas de vuelo y los vehículos. Si despides a la mascota tú mismo, no vuelve hasta que invoques una de nuevo. No hace nada en combate, mazmorras, bandas, JcJ, sigilo o sobre una montura.",
    ["COMPANION_TOGGLE_RESUMMON"] = "Volver a invocar favorita",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "Trae de vuelta una mascota favorita aleatoria después de que el juego retire tu compañero.",
})
