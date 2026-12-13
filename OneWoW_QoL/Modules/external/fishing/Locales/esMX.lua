local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["FISHING_TITLE"] = "Herramientas de pesca",
    ["FISHING_DESC"] = "Un boton seguro equipa una cana de tus bolsas, aplica un cebo de tus bolsas y lanza. Musica, ambiente y dialogos bajan mientras pescas y se restauran al parar. En combate no hace nada, y si paras se te deja en paz.",
    ["FISHING_CAST"] = "Lanzar pesca",
    ["FISHING_CAST_DESC"] = "Cada clic hace el paso siguiente: equipar una cana de pescar de tus bolsas, aplicar un cebo si esa opcion esta activa y luego lanzar. Un solo clic no puede terminar un cebo y empezar a pescar.",
    ["FISHING_LURE"] = "Aplicar cebo",
    ["FISHING_LURE_DESC"] = "Si la cana no tiene encantamiento, el boton de lanzar aplica un cebo de pesca de tus bolsas antes de lanzar.",
    ["FISHING_REEL"] = "Recoger el corcho",
    ["FISHING_REEL_DESC"] = "El codigo de un addon no puede hacer clic en el corcho de forma segura, asi que esto no lo presiona por ti.",
    ["FISHING_SOUNDS"] = "Bajar el otro audio",
    ["FISHING_SOUNDS_DESC"] = "Mientras pescas, baja musica, ambiente y dialogos, y los restaura al parar. Los efectos de sonido siguen altos para oir el corcho.",
})
