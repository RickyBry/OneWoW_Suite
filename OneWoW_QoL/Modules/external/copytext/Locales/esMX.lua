local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["COPYTEXT_TITLE"] = "Copiar texto",
    ["COPYTEXT_DESC"] = "Copia el texto visible de la información, la interfaz o una ventana de chat. Las direcciones de sitios web y discord.gg del chat se pueden presionar para copiarlas. Los enlaces de objetos del chat muestran su nivel de objeto. Usa /1wcopytext (o /1wct) para copiar lo que está bajo tu cursor.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Modo información",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "Al copiar, captura el texto de cualquier información visible bajo tu cursor.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Modo todo",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "Al copiar, captura el texto de cualquier elemento de interfaz visible bajo tu cursor, no solo de la información.",
    ["COPYTEXT_TOGGLE_FAST"] = "Copia rápida",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Selecciona automáticamente todo el texto en el diálogo de copia para que puedas copiarlo al instante sin tener que hacer clic.",
    ["COPYTEXT_NO_TEXT"] = "No se encontró texto bajo el cursor.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Contenido de la información",
    ["COPYTEXT_UI_CONTENT"] = "Texto de interfaz",
    ["COPYTEXT_TOGGLE_CHAT"] = "Botón de copiar el chat",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Mientras el cursor está sobre una ventana de chat, muestra un botón que copia el texto visible de esa ventana.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Copiar enlaces web",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Las direcciones de sitios web y discord.gg del chat abren el diálogo de copia al presionar, con la dirección seleccionada.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Nivel de objeto en el chat",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Muestra el nivel de objeto junto a los enlaces de objetos del chat.",
    ["COPYTEXT_CHAT_TITLE"] = "Ventana de chat",
    ["COPYTEXT_LINK_TITLE"] = "Dirección web",
    ["COPYTEXT_CHAT_EMPTY"] = "No hay texto visible en esa ventana de chat.",
})
