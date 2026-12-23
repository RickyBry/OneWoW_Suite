local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["MMBTNS_TITLE"] = "Colector de botones del minimapa",
    ["MMBTNS_DESC"] = "Reúne los botones de addons del minimapa en un único contenedor con tema. Usa el icono de marca OneWoW y admite disposición en cuadrícula, cierre automático y una fila de inicio rápido de OneWoW mejorada.",

    ["MMBTNS_TOOLTIP_LINE1"] = "|cFFFFD100OneWoW|r Colector de botones",
    ["MMBTNS_TOOLTIP_BUTTONS"] = "%d botón(es) reunido(s)",
    ["MMBTNS_TOOLTIP_HINT"] = "Clic izquierdo para alternar",
    ["MMBTNS_TOOLTIP_HINT_FAN"] = "Pasa el cursor para abrir",
    ["MMBTNS_TOOLTIP_HINT_RIGHT"] = "Clic derecho para el menú",
    ["MMBTNS_TOOLTIP_DRAG"] = "Arrastra para mover",

    ["MMBTNS_CLOSE_MODE"] = "Comportamiento de cierre",
    ["MMBTNS_STAY_OPEN"] = "Permanecer abierto",
    ["MMBTNS_AUTO_CLOSE"] = "Cierre automático",
    ["MMBTNS_AUTO_CLOSE_DELAY"] = "Retardo de cierre automático (segundos)",

    ["MMBTNS_ENHANCED_MENU"] = "Menú OneWoW mejorado",
    ["MMBTNS_ENHANCED_MENU_DESC"] = "Añade una fila superior de iconos de inicio rápido de OneWoW. Elige abajo cuáles mostrar.",
    ["MMBTNS_ENHANCED_EXTRAS_DESC"] = "Están todos los iconos de OneWoW. Desmarca los que no quieras en esa fila. Un icono solo aparece cuando su addon está cargado.",

    ["MMBTNS_MAX_COLUMNS"] = "Columnas máx.",
    ["MMBTNS_MAX_ROWS"] = "Filas máx.",
    ["MMBTNS_MAX_ROWS_DESC"] = "0 = ilimitado. No puede ser 1x1 si existen varios botones.",
    ["MMBTNS_BUTTON_SCALE"] = "Escala de iconos reunidos",
    ["MMBTNS_BUTTON_SPACING"] = "Espaciado de botones",

    ["MMBTNS_LOCK_POSITION"] = "Bloquear posición",
    ["MMBTNS_GROW_LEFT"] = "Izquierda",
    ["MMBTNS_GROW_RIGHT"] = "Derecha",

    ["MMBTNS_ALSO_SHOW_ON_MINIMAP"] = "Mostrar también en el minimapa",
    ["MMBTNS_ALSO_SHOW_ON_MINIMAP_DESC"] = "Mantiene los botones reunidos también en el minimapa, mostrados como copias en las que se puede hacer clic dentro del colector.",
    ["MMBTNS_SHOW_TOOLTIPS"] = "Mostrar información",
    ["MMBTNS_SHOW_TOOLTIPS_DESC"] = "Muestra la información original de los addons al pasar el cursor por los botones del contenedor.",

    ["MMBTNS_ICONS_HEADER"] = "Iconos del minimapa",
    ["MMBTNS_ICONS_DESC"] = "Cada icono del minimapa detectado aparece a continuación. Elige dónde vive cada uno: Colector = dentro del panel OneWoW, Mapa = de vuelta en el minimapa, Ocultar = retirado por completo de la vista. La X quita una entrada obsoleta (solo se activa cuando el addon propietario está desactivado). Tu elección se recuerda entre recargas y ciclos de activación/desactivación de addons.",
    ["MMBTNS_ICONS_EMPTY"] = "Aún no se han detectado iconos del minimapa. Abre el colector una vez para que pueda escanear y luego vuelve a abrir los ajustes.",
    ["MMBTNS_ICONS_MINI"] = "Colector",
    ["MMBTNS_ICONS_MAP"] = "Mapa",
    ["MMBTNS_ICONS_ENABLED"] = "Activado",
    ["MMBTNS_ICONS_DISABLED"] = "Desactivado",
    ["MMBTNS_ICONS_DISABLED_INSTALLED"] = "Desactivado (Instalado)",
    ["MMBTNS_ICONS_REMOVE_TT"] = "Quitar esta entrada de la lista",
    ["MMBTNS_ICONS_REMOVE_LOCKED_TT"] = "Este addon está cargado actualmente. Cambia su icono a Ocultar si no quieres verlo; solo puedes quitar la entrada una vez que el addon esté desactivado o desinstalado.",

    ["MMBTNS_SETTINGS_HEADER"] = "Ajustes del colector",
    ["MMBTNS_LAYOUT_HEADER"] = "Disposición",
    ["MMBTNS_LAYOUT_FAN"] = "Disposición en abanico",
    ["MMBTNS_LAYOUT_FAN_DESC"] = "Los iconos de OneWoW y de los addons salen del recolector mientras el puntero está encima, y se pliegan cuando el puntero se va.",
    ["MMBTNS_FAN_DIRECTION"] = "Dirección",
    ["MMBTNS_FAN_AUTO"] = "Auto",
    ["MMBTNS_FAN_DIR_DESC"] = "Auto abre hacia el centro de la pantalla.",
    ["MMBTNS_FAN_SHAPE"] = "Forma",
    ["MMBTNS_FAN_SHAPE_FAN"] = "Abanico",
    ["MMBTNS_FAN_SHAPE_RING"] = "Anillo",
    ["MMBTNS_FAN_SHAPE_DESC"] = "El abanico se abre en una dirección. El anillo coloca los iconos alrededor.",
    ["MMBTNS_FAN_ONEWOW"] = "Mostrar iconos de OneWoW",
    ["MMBTNS_FAN_ONEWOW_DESC"] = "Incluye los iconos de acceso rápido de OneWoW en el abanico. Apagado sigue dejando el icono de OneWoW.",
    ["MMBTNS_FAN_CLOSE_DELAY"] = "Retraso de cierre (segundos)",
    ["MMBTNS_BEHAVIOR_HEADER"] = "Comportamiento",

    ["MMBTNS_CONTEXT_LOCK"] = "Bloquear posición",
    ["MMBTNS_CONTEXT_REFRESH"] = "Actualizar botones",

    ["MMBTNS_1X1_WARNING"] = "No se puede establecer una disposición 1x1 con varios botones. Filas máx. restablecidas a ilimitado.",

    ["MMBTNS_COLLECT"] = "Recoger botones del minimapa",
    ["MMBTNS_COLLECT_DESC"] = "Los iconos en Colector pasan al botón de OneWoW. Desactívalo para devolverlos al minimapa. Se conserva el ajuste de cada icono.",
    ["MMBTNS_SHOW_DISABLED"] = "Mostrar addons desactivados",
    ["MMBTNS_SHOW_DISABLED_DESC"] = "Lista tambien los addons apagados. Se quedan tenues hasta que actives uno.",
    ["MMBTNS_SHOW_PANEL"] = "Mostrar fondo",
    ["MMBTNS_SHOW_PANEL_DESC"] = "Desactivalo para dejar solo los iconos y la busqueda.",
    ["MMBTNS_ADDON_OFF"] = "Apagado",
    ["MMBTNS_ADDON_RUNNING"] = "En marcha",
    ["MMBTNS_ADDON_NOT_RUNNING"] = "No esta en marcha",
    ["MMBTNS_ADDON_CLICK"] = "Clic para abrir",
    ["MMBTNS_ADDON_RIGHT"] = "Clic derecho para activarlo o desactivarlo",
    ["MMBTNS_ADDON_AFTER_RELOAD"] = "Esto se aplica despues de recargar la interfaz.",
    ["MMBTNS_PROMPT_TITLE"] = "Botones del minimapa",
    ["MMBTNS_PROMPT_ASK_ONE"] = "%d botón de addon sigue en tu minimapa. ¿Moverlo a OneWoW?",
    ["MMBTNS_PROMPT_ASK_MANY"] = "%d botones de addon siguen en tu minimapa. ¿Moverlos a OneWoW?",
    ["MMBTNS_PROMPT_COLLECT"] = "Recoger",
    ["MMBTNS_PROMPT_LATER"] = "Ahora no",
    ["MMBTNS_PROMPT_NEVER"] = "No volver a preguntar",
    ["MMBTNS_PROMPT_SETTINGS_HINT"] = "Aún puedes recogerlos en los ajustes del Colector de botones del minimapa.",

    ["MMBTNS_DISABLE_RELOAD_TEXT"] = "Desactivar el Colector de botones del minimapa deja LibDBIcon y otros enganches del minimapa en mal estado hasta que se recargue la interfaz (los iconos pueden no arrastrarse en un mapa cuadrado, y reactivarlo puede no mostrar el contenedor).\n\n¿Recargar la interfaz ahora para restaurar los botones normales del minimapa?",
    ["MMBTNS_DISABLE_RELOAD_BTN"] = "Recargar IU",
    ["MMBTNS_DISABLE_RELOAD_CHAT"] = "Recarga más tarde con |cFFFFD100/reload|r para restaurar por completo los botones del minimapa.",
})
