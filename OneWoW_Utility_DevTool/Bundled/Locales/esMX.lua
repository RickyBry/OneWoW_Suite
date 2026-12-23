-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "esMX", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "Superposiciones de OneWoW",
    -- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
    ["PICKER_TITLE"] = "Selector de iconos",
    ["PICKER_BACKGROUNDS"] = "Fondos",
    ["PICKER_FRAMES"] = "Marcos",
    ["PICKER_ICONS"] = "Iconos",
    ["PICKER_ADVANCED"] = "Controles avanzados",
    ["PICKER_SPECIAL"] = "Opciones especiales",
    ["PICKER_PRESETS"] = "Diseños predefinidos",
    ["PICKER_LINK"] = "Vincular al diseño",
    ["PICKER_COPY"] = "Usar una copia",
    ["PICKER_LINK_HINT"] = "Los iconos vinculados se actualizan al cambiar este diseño predefinido. Al editar el icono se crea una copia.",
    ["PICKER_SAVE_AS"] = "Guardar como",
    ["PICKER_DELETE_PROMPT"] = "¿Eliminar este diseño guardado?",
    ["PICKER_DELETED_HINT"] = "Los iconos vinculados conservarán su último aspecto.",
    ["PICKER_NAME"] = "Nombre del diseño",
    ["PICKER_FAVORITE_NAME"] = "Ponle nombre al favorito y presiona Intro o haz clic en Guardar como.",
    ["PICKER_BAD_NAME"] = "Introduce un nombre nuevo que no esté en uso.",
    ["PICKER_BAD_IMPORT"] = "Código de diseño no válido.",
    ["PICKER_CODE"] = "Pega aquí un código de diseño.",
    ["PICKER_RESET_LAYER"] = "Restablecer capa",
    ["PICKER_RESET_ALL"] = "Restablecer todo",
    ["PICKER_RESTORE"] = "Usar predeterminado",
    ["PICKER_NO_ICON"] = "Sin icono",
    ["PICKER_NO_CUSTOM_ICON"] = "Sin icono personalizado",
    ["PICKER_ORIGINAL"] = "Original",
    ["PICKER_TRANSPARENT"] = "Transparente",
    ["PICKER_CONTEXT"] = "Vista previa en",
    ["PICKER_NOTES"] = "Lista de notas",
    ["PICKER_ITEM"] = "Objeto en la bolsa",
    ["PICKER_VISIBLE"] = "Visible",
    ["PICKER_THEME"] = "Tema",
    ["PICKER_QUALITY"] = "Calidad de objetos",
    ["PICKER_NOTE_COLOR"] = "Color de la nota",
    ["PICKER_TIP_ORIGINAL"] = "Conserva los colores originales de esta capa.",
    ["PICKER_TIP_CUSTOM"] = "Elige un tinte para esta capa. Haz clic en la muestra para cambiarlo después.",
    ["PICKER_TIP_THEME"] = "Usa el color de acento principal del tema. Se actualiza al cambiar de tema.",
    ["PICKER_TIP_THEME2"] = "Usa el color de acento secundario del tema. Se actualiza al cambiar de tema.",
    ["PICKER_TIP_CLASS"] = "Usa el color de la clase del personaje.",
    ["PICKER_TIP_QUALITY"] = "Usa el color de la calidad del objeto.",
    ["PICKER_TIP_NOTE"] = "Usa el color asignado a la nota.",
    ["PICKER_TIP_RARITY"] = "Usa el color de la rareza actual.",
    ["PICKER_TIP_FACTION"] = "Usa el color de la facción.",
    ["PICKER_ANGLE"] = "Rotación",
    ["PICKER_THICKNESS"] = "Grosor",
    ["PICKER_FLIP_X"] = "Voltear horizontalmente",
    ["PICKER_FLIP_Y"] = "Voltear verticalmente",
    ["PICKER_SHAPE"] = "Forma",
    ["PICKER_ADDITIVE"] = "Fusión aditiva",
    ["PICKER_PULSE"] = "Pulsación",
    ["PICKER_FADE"] = "Fundido",
    ["PICKER_BOUNCE"] = "Rebote",
    ["PICKER_SHAKE"] = "Sacudida",
    ["PICKER_FLOAT"] = "Flotación",
    ["PICKER_BREATHE"] = "Brillo pulsante",
    ["PICKER_ORBIT"] = "Órbita",
    ["PICKER_SPARKLE"] = "Chispas",
    ["PICKER_SHIMMER"] = "Resplandor",
    ["PICKER_INTENSITY"] = "Intensidad",
    ["PICKER_REVERSE"] = "Invertir dirección",
    ["PICKER_DELAY"] = "Pausa entre ciclos (s)",
    ["PICKER_RECENT"] = "Usados recientemente",
    ["PICKER_ATLASES"] = "Atlas de Blizzard",
    ["PICKER_GAME"] = "Iconos del juego",
    ["PICKER_GAME_ONLY"] = "Solo se admiten iconos de Blizzard. Elige un icono del juego o introduce su ID de archivo.",
    ["PICKER_CREST_ONLY"] = "Elige un emblema de OneWoW.",
    ["PICKER_INPUT"] = "Atlas, ID de archivo, ruta o nombre de archivo",
    ["PICKER_CUSTOM_HELP"] = "Imágenes personalizadas",
    ["PICKER_CUSTOM_STEPS"] = "Coloca una imagen estática PNG, TGA o BLP directamente en esta carpeta:\n%s\n\nEn el campo inferior, escribe el nombre del archivo con su extensión (por ejemplo, MyIcon.png) y haz clic en %s.",
    ["PICKER_CUSTOM_SIZE"] = "Evita las imágenes animadas. Usa archivos pequeños y prueba con 128x128 píxeles. Las imágenes más grandes consumen más memoria al cargarse.",
    ["PICKER_INVALID"] = "Imagen no disponible.",
    ["PICKER_EMPTY"] = "No hay imágenes coincidentes.",
    ["PICKER_PRESET_GOLD"] = "Oro legendario",
    ["PICKER_PRESET_RARE"] = "Enemigo poco común",
    ["PICKER_PRESET_DANGER"] = "PNJ peligroso",
    ["PICKER_PRESET_QUEST"] = "Marcador de misión",
    ["PICKER_PRESET_TREASURE"] = "Cofre del tesoro",
    ["PICKER_PRESET_NOTE"] = "Nota importante",
    ["PICKER_PRESET_COLLECT"] = "Coleccionable pendiente",
    ["PICKER_PRESET_UPGRADE"] = "Mejora de equipo",
    ["PICKER_ARTWORK"] = "Imagen",
    ["PICKER_LAYERS"] = "Capas",
    ["PICKER_LAYER"] = "Capa",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "Prueba de interfaz",
    ["DEBUG_PANEL_TITLE"] = "Depuración",
    ["DEBUG_ICON_WATCH"] = "Icono bajo el cursor",
    ["DEBUG_ICON_WATCH_TIP"] = "Pasa el cursor sobre un icono de OneWoW. Un clic copia la ruta del medio. Clic derecho o Escape detiene.",
    ["DEBUG_ICON_NONE"] = "Ningún icono de OneWoW",
    ["DEBUG_ICON_MISSING"] = "Falta: %s",
    ["DEBUG_MISSING_PINK"] = "Medios de OneWoW faltantes en rosa",
    ["DEBUG_MISSING_PINK_TIP"] = "Pinta de rosa un archivo de medio de OneWoW que falta. Los demas addons no se tocan. Apagado hasta que lo actives.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Revision del disenador de iconos",
    ["DEBUG_IDR_HINT"] = "Haz clic en una fila para abrir esa pantalla.",
    ["DEBUG_IDR_UNMARKED"] = "Sin marcar",
    ["DEBUG_IDR_COUNTS"] = "%d conservar, %d eliminar, %d sin marcar",
    ["DEBUG_IDR_FILTER_ALL"] = "Todas las ubicaciones",
    ["DEBUG_IDR_LOC_TODO"] = "Fila de lista",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Propiedades de la nota",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Menu de cabecera de seccion",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Menu de fila de paso",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Superposicion de usuario",
    ["DEBUG_IDR_LOC_SECTION"] = "Seccion",
    ["DEBUG_IDR_LOC_GROUP"] = "Icono de grupo",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Establece el icono del atajo de busqueda seleccionado",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Abre un disenador de iconos independiente sin destino",
    ["DEBUG_IDR_DOES_NOTE"] = "Establece el icono de esa nota",
    ["DEBUG_IDR_DOES_TODO"] = "Establece el icono de un elemento de lista",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Establece el icono de una categoria",
    ["DEBUG_IDR_DOES_PIN"] = "Establece el aspecto de ese pin",
    ["DEBUG_IDR_DOES_PACK"] = "Establece el aspecto compartido de un pack de pines",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Establece el icono de esa lista",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Establece el icono de esa seccion",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Establece el icono de ese paso",
    ["DEBUG_IDR_DOES_CURSOR"] = "Establece ese aspecto del cursor",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Establece ese icono de superposicion",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Abre el selector de un solo icono en las ventanas de iconos de Blizzard",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Establece ese icono de seccion",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Establece ese icono de categoria",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Establece ese icono de grupo",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Elige el icono de la pestana del banco",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Establece ese icono de envio",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Establece ese icono de lista",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Establece el icono de ese grupo de farmeo",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Selecciona un atajo y usa el enlace Disenador de iconos.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Haz clic en Anadir nota para ver el boton Disenador de iconos.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Abre las propiedades de la nota para ver el boton Disenador de iconos.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Haz clic en Gestionar categorias para ver los iconos de categoria.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins esta desactivado. Activalo para revisar esta ubicacion.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Abre un pack de pines y luego Aspecto del pack.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Clic derecho en la fila o celda nombrada en esta entrada.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Haz clic en Editar en la lista seleccionada.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Haz clic en Editar en una seccion.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Haz clic en Editar en un paso.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Selecciona Superposicion de mejora de equipo.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Selecciona una superposicion de usuario.",
    ["DEBUG_IDR_HINT_MACROS"] = "Abre un selector de icono de macro para ver el boton Disenador de iconos.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Selecciona una categoria y pon Agrupar por en algo distinto de ninguno.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Clic derecho en una pestana del banco y luego clic en el icono de la pestana.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Selecciona un envio.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Clic derecho en una lista, luego Icono de lista.",
    ["DEBUG_IDR_HINT_FARM"] = "Clic derecho en la cabecera de un grupo de farmeo.",
    ["UITEST_CORE"] = "Núcleo",
    ["UITEST_SCREENS"] = "Pantallas",
    ["UITEST_POPUPS"] = "Ventanas",
    ["UITEST_CONFIRMS"] = "Confirmaciones",
    ["UITEST_CAT_MAIN"] = "Principal",
    ["UITEST_CAT_DIALOGS"] = "Diálogos",
    ["UITEST_CAT_CONFIRMATIONS"] = "Confirmaciones",
    ["UITEST_CAT_BUTTONS"] = "Botones",
    ["UITEST_CAT_CONTROLS"] = "Controles",
    ["UITEST_BUTTON_VIEW"] = "Vista del botón",
    ["UITEST_CONTROL_VIEW"] = "Vista del control",
    ["UITEST_PREVIEW_LANG"] = "Idioma de prueba",
    ["UITEST_HINT"] = "Los diálogos y las confirmaciones abren la ventana real. Sus botones solo cierran. Las filas de botón y control muestran el control del addon. No aceptan un clic.",
    ["UITEST_COPY_LINK"] = "Copiar enlace",
    ["UITEST_COPY_TEXT"] = "Copiar texto",
    ["UITEST_PASTE"] = "Pegar",
    ["UITEST_AUCTIONATOR"] = "Aviso de Auctionator",
    ["UITEST_TSM"] = "Aviso de TSM",
    ["UITEST_CATALOG_REPORT"] = "Informe del catálogo",
    ["UITEST_DELETE_ROLE"] = "Eliminar rol",
    ["UITEST_DELETE_SHORTCUT"] = "Eliminar atajo",
    ["UITEST_SAMPLE"] = "Ejemplo",
    ["UITEST_TOAST"] = "Aviso",
    ["UITEST_TOAST_INSTANCE"] = "Aviso de estancia",
    ["POPUP_TRIM"] = "Borde de acento en las ventanas emergentes",
    ["DROP_SHADOW"] = "Sombras",
    ["TITLE_BAR_FILL"] = "Relleno de la barra de título",
    ["TITLE_BAR"] = "Barra de título",
    ["TITLE_BAR_NORMAL"] = "Normal",
    ["TITLE_BAR_THIN"] = "Fina",
    ["HUB_NAV"] = "Navegación",
    ["HUB_NAV_DESC"] = "Menús o pestañas en la parte superior de la ventana.",
    ["HUB_NAV_DROPDOWNS"] = "Menús",
    ["HUB_NAV_TABS"] = "Pestañas",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "No se puede cargar ese addon durante el combate - inténtalo de nuevo cuando termine el combate.",
    ["LOAD_FAIL_OPTED_OUT"] = "Ese addon está desactivado de forma suave para este personaje - actívalo primero en Gestionar funciones.",
    ["LOAD_FAIL_UNKNOWN"] = "No se pudo cargar ese addon.",

    ["HOME_TAB"] = "Principal",
    ["SEARCH_NO_RESULTS"] = "No hay ajustes ni funciones coincidentes.",
    ["PROFILES_SUBTAB"] = "Perfiles",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "Ajustes de interfaz y addons",
    ["PROFILES_SETTINGS_DESC"] = "Guarda el tema, el idioma, las superposiciones, el portal y todos los interruptores de QoL de OneWoW. Exporta para compartir tu configuracion o importa la de otro jugador.",
    ["PROFILES_NAME"] = "Nombre del perfil",
    ["PROFILES_SAVE"] = "Guardar perfil",
    ["PROFILES_IMPORT_PROFILE"] = "Importar perfil",
    ["PROFILES_IMPORT"] = "Importar",
    ["PROFILES_EMPTY"] = "Aun no hay perfiles. Guarda uno arriba.",
    ["PROFILES_DEFAULT_BADGE"] = "Predeterminado de la cuenta - se actualiza solo",
    ["PROFILES_ACTIVE"] = "Activo",
    ["PROFILES_UPDATED"] = "Actualizado: %s",
    ["PROFILES_SAVED_AT"] = "Guardado: %s",
    ["PROFILES_CORE"] = "Nucleo",
    ["PROFILES_CORE_DETAIL"] = "Nucleo (%s)",
    ["PROFILES_QOL"] = "QoL (%d modulos)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Exportar",
    ["PROFILES_LOAD"] = "Cargar",
    ["PROFILES_RESTORE_NOW"] = "Restaurar ahora",
    ["PROFILES_SELECT_ALL"] = "Seleccionar todo",
    ["PROFILES_DELETE_TITLE"] = "Eliminar perfil",
    ["PROFILES_DELETE_MSG"] = "Eliminar el perfil de ajustes %s? No se puede deshacer.",
    ["PROFILES_NAME_EMPTY"] = "El nombre del perfil no puede estar vacio.",
    ["PROFILES_NAME_RESERVED"] = "El nombre %s esta reservado.",
    ["PROFILES_SAVED_OK"] = "Perfil de ajustes guardado: %s",
    ["PROFILES_IMPORTED_OK"] = "Perfil de ajustes importado: %s",
    ["PROFILES_IMPORT_FAIL"] = "Error al importar: %s",
    ["PROFILES_EXPORT_TITLE"] = "Exportar perfil: %s",
    ["PROFILES_EXPORT_HINT"] = "Selecciona todo y copia (Ctrl+A, Ctrl+C) para compartir este perfil:",
    ["PROFILES_EXPORT_FILE"] = "-- Perfil de ajustes de OneWoW\n-- Versión: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "Importar perfil de ajustes de interfaz y addons",
    ["PROFILES_IMPORT_HINT"] = "Pega abajo los datos exportados y luego presiona Importar:",
    ["PROFILES_ERR_EMPTY"] = "Entrada vacia",
    ["PROFILES_ERR_PARSE"] = "Error de lectura",
    ["PROFILES_ERR_EXEC"] = "Error de ejecucion",
    ["PROFILES_ERR_FORMAT"] = "Formato no valido",
    ["PROFILES_ERR_UNKNOWN"] = "Error desconocido",
    ["PROFILES_IMPORTED_NAME"] = "Importado",
    ["PROFILES_IMPORTED_DEFAULT"] = "Predeterminado importado",
    ["PROFILES_CHAR_TITLE"] = "Copia del personaje",
    ["PROFILES_CHAR_DESC"] = "Guarda la configuracion completa del personaje: teclas, macros, ajustes del juego, addons activos y datos de OneWoW. Exporta para restaurar en un alt o compartir.",
    ["PROFILES_CHAR_KEYBINDS"] = "Teclas",
    ["PROFILES_CHAR_ACC_MACROS"] = "Macros de la cuenta",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Macros del personaje",
    ["PROFILES_CHAR_GAME"] = "Ajustes del juego",
    ["PROFILES_CHAR_ADDON_SET"] = "Conjunto de addons",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Ajustes de addons",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Aun no hay perfiles de personaje.",
    ["PROFILES_CHAR_SAVED_BY"] = "Guardado por %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Teclas (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Macros de la cuenta (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Macros del personaje (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Addons (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Ajustes de addons (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Restaurar",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Eliminar perfil de personaje",
    ["PROFILES_CHAR_DELETE_MSG"] = "Eliminar el perfil de personaje %s? No se puede deshacer.",
    ["PROFILES_CHAR_SAVED_OK"] = "Perfil de personaje guardado: %s",
    ["PROFILES_CHAR_DELETED"] = "Perfil de personaje eliminado: %s",
    ["PROFILES_CHAR_RESTORED"] = "Perfil de personaje restaurado: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "Hace falta recargar la interfaz para aplicar los cambios.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Recarga necesaria",
    ["PROFILES_CHAR_RELOAD_MSG"] = "Hace falta recargar la interfaz para aplicar los ajustes restaurados. Recargar ahora?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Recargar ahora",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Restaurar perfil: %s",
    ["PROFILES_CHAR_SELECT"] = "Elige que restaurar:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Selecciona todo y copia (Ctrl+A, Ctrl+C) para compartir este perfil:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- Perfil de personaje de OneWoW\n-- Versión: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Importar perfil de personaje",
    ["PROFILES_CHAR_IMPORTED"] = "Perfil de personaje importado: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Limite de macros alcanzado, omitido: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Falta el nombre del perfil",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d teclas",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d macros de la cuenta",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d macros del personaje",
    ["PROFILES_CHAR_N_GAME"] = "%d ajustes del juego",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d cambios del conjunto de addons",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d ajustes de addons",
    ["MANAGE_FEATURES_SUBTAB"] = "Gestionar funciones",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Roles y alts",
    ["ROLES_ALTS_TITLE"] = "Roles y alts",
    ["ROLES_ALTS_DESC"] = "Crea roles (como Artesanos o Principales), asigna personajes y gestiona cuáles sigue OneWoW. Los roles permiten que las descripciones muestren información de alts solo de los personajes que te interesan.",
    ["ROLES_ALTS_NEED_AT"] = "Roles y alters requieren OneWoW AltTracker.",
    ["ROLES_ALTS_INSTALL"] = "Instalar",
    ["ROLES_SECTION"] = "Roles",
    ["ROLES_SECTION_DESC"] = "Agrupa tus personajes en roles con nombre. Un personaje puede pertenecer a varios roles. Las descripciones con alcance de alt pueden usar estos roles.",
    ["ROLE_PRIORITY_DESC"] = "En \"Gestionar funciones\" se usa el primer rol que configure cada función. Los ajustes del personaje tienen prioridad sobre los roles.",
    ["ROLE_MOVE_UP"] = "Subir rol",
    ["ROLE_MOVE_DOWN"] = "Bajar rol",
    ["ROLES_NEW_BTN"] = "+ Nuevo rol",
    ["ROLES_NONE"] = "Aún no hay roles. Crea uno para empezar.",
    ["ROLES_MEMBER_COUNT"] = "%d personaje(s)",
    ["ROLES_ASSIGN_BTN"] = "Asignar",
    ["ROLES_NEW_TITLE"] = "Nuevo rol",
    ["ROLES_RENAME_TITLE"] = "Renombrar rol",
    ["ROLES_NAME_LABEL"] = "Nombre del rol",
    ["ROLES_DELETE_CONFIRM"] = "¿Eliminar el rol \"%s\"? Los personajes conservan sus datos; solo se elimina la agrupación por rol.",
    ["ROLES_ASSIGN_NONE"] = "No se encontraron personajes.",
    ["CHAR_LIST_TITLE"] = "Listas de personajes",
    ["CHAR_LIST_DESC"] = "Elige qué se muestra al seleccionar personajes en OneWoW. El nombre siempre aparece. Si se repite, también se muestra el reino. Los miembros de la hermandad solo aparecen donde puedes seleccionar a otros jugadores.",
    ["CHAR_LIST_GUILD"] = "Incluir miembros de la hermandad",
    ["CHAR_LIST_COLOR"] = "Usar colores de clase en las listas",
    ["CHAR_LIST_REALM"] = "Mostrar reino",
    ["CHAR_LIST_LEVEL"] = "Mostrar nivel",
    ["CHAR_LIST_RANK"] = "Mostrar rango de hermandad",
    ["CHARS_SECTION"] = "Personajes",
    ["CHARS_SECTION_DESC"] = "Cada personaje del que OneWoW tiene datos. Selecciona personajes que hayas eliminado o renombrado en el juego y quítalos de todas las bases de datos de OneWoW. Tras la eliminación se recargará la interfaz.",
    ["CHARS_NEED_ALTTRACKER"] = "Carga AltTracker para ver y gestionar tus personajes.",
    ["CHARS_REMOVE_BTN"] = "Eliminar seleccionados",
    ["CHARS_COUNT"] = "%d personajes encontrados en todas las bases",
    ["CHARS_NONE"] = "No se encontraron personajes en ninguna base.",
    ["CHARS_ROLES_LABEL"] = "Roles:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Confirmar eliminación",
    ["CHARS_REMOVE_CONFIRM"] = "¿Eliminar permanentemente %d personaje(s) de TODAS las bases de OneWoW?\n\n|cFFFF6666%s|r\n\nEsta acción no se puede deshacer. Se recargará la interfaz.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Ningún personaje seleccionado.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Los roles de personajes, el filtrado de alts en descripciones y la eliminación de personajes borrados de las bases de OneWoW se gestionan en Ajustes / %s.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Abrir Roles y alts",
    ["HOME_STANDALONE_ADDONS"] = "Addons independientes",
    ["HOME_STATUS_NOT_FOUND"] = "No encontrado",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Activar desde",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Esta vista combina datos de varios complementos. Activa cualquiera de las fuentes siguientes en Gestionar funciones para ver objetos.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "Próximamente",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Haz clic para alternar OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "%d módulos cargados",
    ["MINIMAP_RIGHT_CLICK"] = "Clic derecho para opciones",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Presiona Ctrl+C para copiar",
    ["COPYPASTE_HINT_COPY_MAC"] = "Presiona Cmd+C para copiar",

    ["WIZARD_TITLE"] = "Bienvenido a OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Aplicar a:",
    ["MANAGE_SCOPE_ALL"] = "Todos los personajes",
    ["MANAGE_INHERIT"] = "Restablecer ajustes heredados",
    ["MANAGE_CUSTOMIZED"] = "Personalizado",
    ["MANAGE_ROLE_PREFIX"] = "Rol: %s",
    ["MANAGE_OFFLINE_HINT"] = "Los ajustes guardados se activarán la próxima vez que inicies sesión. Si desactivaste un addon en WoW, debes activarlo en la lista de addons.",
    ["MANAGE_SCOPE_HELP"] = "Los personajes heredan los ajustes primero de los roles y después de \"Todos los personajes\". Si eliges \"Restablecer ajustes heredados\", los recuperarás al aplicar los cambios.",
    ["MANAGE_RESET_PENDING"] = "Al aplicar los cambios se restablecerán los ajustes heredados.",
    ["MANAGE_ROLE_MISSING"] = "Se ha eliminado este rol. Elige otro destino.",
    ["MANAGE_CURRENT"] = "%s (actual)",
    ["MANAGE_KEEP_EDITS"] = "¿Quieres transferir solo los cambios sin guardar a la nueva selección o descartarlos?",
    ["MANAGE_ROLE_HINT"] = "Este rol tiene prioridad sobre \"Todos los personajes\". Los roles de mayor prioridad y los ajustes individuales siguen teniendo preferencia. Los cambios se activarán la próxima vez que inicies sesión.",
    ["MANAGE_ACCOUNT_HINT"] = "Estos son los ajustes predeterminados para todos los personajes. Se conservan los ajustes específicos de cada rol y personaje.",
    ["WIZARD_HERO_TITLE"] = "Crea tu configuración de OneWoW",
    ["WIZARD_HERO_SUBTITLE"] = "Elige los addons que realmente usas. OneWoW gestiona los módulos de datos de apoyo.",
    ["WIZARD_HERO_DESC"] = "Empieza con un preajuste y luego ajusta cada tarjeta de función. Los addons no marcados quedan completamente desactivados tras recargar, por lo que no usan memoria, CPU ni SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Asistente de configuración inteligente",
    ["WIZARD_PRESET_MINIMAL"] = "Mínimo",
    ["WIZARD_PRESET_MANUAL"] = "Manual",
    ["WIZARD_APPLY_TOOLTIP"] = "Aplicar sin recargar. Reactivar una función desactivada de forma suave la carga ahora. Las funciones no marcadas dejan de cargarse en tu próxima recarga o inicio de sesión.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Usa Aplicar y recargar: reactivar un addon desactivado en la lista de addons de WoW requiere una recarga.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "No hay cambios pendientes que aplicar.",
    ["WIZARD_APPLY_RELOAD"] = "Aplicar y recargar",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Escribe los cambios en la lista de addons de WoW y recarga ahora. Úsalo para desactivar por completo una función en la lista de WoW, o para reactivar una que esté desactivada allí.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "No hace falta recargar. Usa Aplicar o el botón Cargar addon de cada fila para activar/desactivar de forma suave.",
    ["WIZARD_LOAD_ADDON"] = "Cargar addon",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Cargar esta función ahora, sin recargar.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Cargar addons de datos",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Cargar esta función y sus addons de datos seleccionados ahora, sin recargar.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "No volver a mostrar",
    ["WIZARD_GROUP_FEATURES"] = "Funciones principales",
    ["WIZARD_SUMMARY_SELECTED"] = "Addons seleccionados",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Módulos de datos",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "Base de datos de misiones y seguimiento de completado para esta expansión y la anterior.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Datos de misiones de Classic a Dragonflight. Se carga al consultar expansiones antiguas, buscar todas las misiones o revisar recompensas.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "PNJ, tiendas, encuentros y detalles de venta en busqueda de objetos.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Nombres e identidad de objetos para busqueda de objetos, botin del diario, vendedores y recetas.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Lugares, PNJ, misiones, objetos y chinchetas de mapa de esta expansion. Abrir una pestana de Catalog carga esos datos. Desmarca un tema para omitirlo.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Filas de Catalog sin expansion. Se mueven a una expansion cuando la conocemos.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Desactivar el archivo de misiones",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "En Catalog:\n• Faltan las misiones de Classic a Dragonflight en la pestaña de misiones, la búsqueda y las recompensas de Item Search\n\nEsta expansión y la anterior siguen funcionando con el paquete de misiones.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Desactivar Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "El propio Catalog:\n• Todas las pestanas de Catalog vacias\n• No se carga ningun dato de expansion, Otros ni profesiones\n\nEn el resto:\n• Las tarjetas de zona de ESC y AFK no tienen datos de zona o mazmorra\n• Los tooltips de objeto no muestran botin, vendedor, mision ni receta\n• El panel de profesiones de QoL no tiene recetas de Catalog\n• Deteccion de fabricacion, pedidos y selector de recetas de ShoppingList quedan vacios\n• Ubicaciones de profesion y recetas de AltTracker quedan limitadas\n\nUsa Aplicar y recargar para sacar Catalog de memoria si ya se cargo en esta sesion.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Desactivar la base de objetos",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "En Catalog:\n• Los nombres y las filas de busqueda de objetos se adelgazan\n• El botin del diario, el stock de vendedores y las recetas pierden los nombres de objeto incluidos hasta el relleno en vivo\n\nEn otros sitios:\n• El rastreador de objetos de QoL y otras superficies que unen la identidad del objeto esperan los nombres en vivo",
    ["WIZARD_SUMMARY_RELOAD"] = "Estado de recarga",
    ["WIZARD_SUMMARY_PENDING"] = "Cambios pendientes",
    ["WIZARD_RELOAD_TEXT"] = "Selección de funciones guardada. ¿Recargar la interfaz para aplicar?",
    ["WIZARD_RELOAD_NOW"] = "Recargar ahora",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Panel multipersonaje para progreso, oro, profesiones, banco, subastas y bloqueos.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Enciclopedia de la suite: diarios, PNJ, profesiones, misiones, origenes de objetos, coleccionables y vivienda. Otras ventanas de OneWoW tambien usan estos datos.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Toma notas sobre personajes, jugadores, PNJ, zonas, objetos y OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Marcas propias en el mapa del mundo y el minimapa. Desactiva la pestana, los iconos y los menus de anadir. Las chinchetas guardadas se quedan.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Crea listas de seguimiento personalizadas, guías, diarias, semanales y tareas.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Paquete de funciones: saqueo automático, reparación automática, coordenadas, monturas, paneles y opciones de interfaz.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Interfaz unificada de bolsas, banco y banco de hermandad con categorías, ordenación e importaciones.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Listas de compras y materiales de creación que tienen en cuenta las profesiones y el inventario de los alts.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Automatiza el traslado de oro y objetos entre tu personaje y el banco de la banda guerrera.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Sustituye el buzón con recogida selectiva, libreta de direcciones y envíos logísticos a alts.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Utilidades de desarrollo para inspección de marcos, eventos, errores, variables globales y exploración del atlas.",

    ["HOME_COMMAND_OPTIONS"] = "Opciones de comandos",
    ["HOME_SUMMARY_FORMAT"] = "%d addons cargados | %d requieren atención",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d addons cargados | %d requiere atención",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s está activado pero no cargado. Cárgalo en Administrar funciones.",
    ["HOME_ATTENTION_RELOAD"] = "%s está activado. Tienes cambios y necesitas recargar la interfaz para aplicarlos.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s funciona sin %s. Algunas funciones están limitadas: consulta Administrar funciones.",
    ["HOME_ATTENTION_BROKEN"] = "%s no se puede cargar: %s",
    ["HOME_ATTENTION_DISMISS"] = "Descartar",
    ["HOME_NOT_INSTALLED"] = "No instalado",
    ["FEATURE_GET_MISSING"] = "%s no está instalado. Copia el enlace de CurseForge, instálalo y recarga la interfaz.",
    ["FEATURE_GET_PACK_MISSING"] = "%s no está instalado. Viene con %s. Copia el enlace de CurseForge, instálalo y recarga la interfaz.",
    ["FEATURE_GET_DISABLED"] = "%s está instalado pero apagado. Actívalo para usarlo.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s está desactivado en la lista de addons. Actívalo y recarga la interfaz. También puedes copiar el enlace de CurseForge para reinstalarlo.",
    ["FEATURE_GET_NOT_LOADED"] = "%s está activado pero no cargado. Cárgalo ahora.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s no se puede cargar: %s",
    ["FEATURE_GET_LINKS"] = "Enlaces",
    ["FEATURE_GET_COPY"] = "Copiar",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Aún no hay enlace",
    ["FEATURE_GET_RELOAD_HINT"] = "Copia un enlace de abajo, instala el addon y recarga la interfaz.",
    ["HOME_WHATS_NEW"] = "Novedades",
    ["WHATS_NEW_TITLE"] = "Novedades - %s",
    ["WHATS_NEW_DONT_SHOW"] = "No volver a mostrar hasta que un addon se actualice",
    ["WHATS_NEW_NO_NOTES"] = "No hay notas para esta versión.",
    ["WHATS_NEW_UPDATED"] = "Actualizado",
    ["WHATS_NEW_FOOTER"] = "La lista de arriba recoge todos los cambios de este addon. El botón Notas de la versión abre la copia de la wiki.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Notas de la versión",
    ["WHATS_NEW_H_HOME_BODY"] = "\"Necesita atención\" en Principal solo lista problemas reales (desajuste de versión, fallos de carga, paquetes de datos faltantes), no funciones que desactivasteis a propósito. Podéis descartar las no críticas.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Comandos de barra",
    ["WHATS_NEW_H_SLASH_BODY"] = "Algunos comandos han cambiado. Si usabas los nombres antiguos en macros, actualízalos. Barra de bolsas: /1wbb. Copiar texto: /1wcopytext o /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Búsqueda del hub",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Escribe en el cuadro de búsqueda de la barra de título de OneWoW para ir a un ajuste, función o ventana. Las preguntas cortas funcionan: prueba popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Configuración",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "Los controles Activado/Desactivado son un solo botón que muestra el estado (verde suave Activado, Desactivado atenuado con texto rojo). Las filas ponen título y descripción a la izquierda y Activado/Desactivado a la derecha - en Bags, funciones QoL, tooltips y más.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Portales",
    ["WHATS_NEW_H_PORTALS_BODY"] = "Los portales ESC mantienen el menú de la temporada 1 y añaden una fila de temporada 2 que podéis mostrar u ocultar. Se incluyen los teletransportes de mazmorra de Midnight temporada 2. Los portales desconocidos pueden aparecer atenuados, y podéis cambiar el tamaño de los iconos ESC desde Ajustes o con el menú abierto.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Tooltips",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "Item Tracker ya no lista misiones ocultas o internas en Dónde conseguirlo, y ya no muestra IDs de misión o de logro en esas líneas. Si Catalog está activo pero esos datos no están en memoria, dice Datos del catalogo no cargados.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "Las recetas de profesión están al día de Clásico hasta Midnight (parche 12.1), con materiales, rangos de habilidad y dónde aprender una receta cuando lo sabemos. Los nombres siguen el idioma del juego. Las cantidades tengo/necesito, En mano y Tengo materiales siguen aplicando cuando Storage está disponible.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "Las misiones se cargan con cada expansion que actives. Las listas de Clasico hasta Midnight (parche 12.1) tienen los pines y el texto que tenemos. Abrir una mision, cambiar de expansion o de filtros de progreso, hablar con los dadores de misiones y entregar recompensas ya no se atasca. Haz clic en el nombre de quien inicia o entrega para abrir a esa persona en los PNJ de Catalog. Una mision que aceptas y que no enviamos se guarda.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "La pestaña Vendors lista las tiendas de Clásico a Midnight antes de visitarlas. Los nombres, zonas y nombres de objetos se rellenan al mirarlos, y el precio en oro aparece en los objetos de tienda normales. Las tiendas de vivienda, intendente, JcJ, hermandad y profundidades se envían con un tipo. Abrir un mercader sigue rellenando el resto. Filtra por expansión, zona, moneda o tipo.",
    ["WHATS_NEW_H_MAIL_BODY"] = "En el buzón, WoW UI / One UI cambia al buzón de WoW predeterminado y vuelve sin desactivar Correo. WoW UI omite la recogida automática y el envío automático. /1wmail o el minimapa vuelve a One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Montura automática",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Montura automática se pausa en combate y en otras situaciones con auras restringidas, detecta el sigilo sin escanear beneficios secretos y ya no da error cuando los datos de aura están restringidos. Las descripciones emergentes de Monturas de jugadores usan la misma protección.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "El botin del Journal coincide con la Guia de aventuras. Las fichas de Mundo listan jefes de mundo y raros de mundo, cada uno con su botin, mas los logros de Explorar y Aventurero de esa expansion. El tipo de instancia tambien lista Zonas y Ciudades. El hub de Mundo sigue siendo la lista completa; un pin en un raro, jefe o logro abre la ficha de ese lugar cuando se conoce la zona. Las ciudades y las zonas de exterior de todas las expansiones van con Journal. Las fichas muestran jefes, raros, objetos y logros. Un objeto que cae de varios raros aparece en cada uno. Los extras con un jefe o raro conocido van a ese encuentro; el resto sigue en Botin general. Los iconos de origen marcan Guia de aventuras o datos de OneWoW. Si AllTheThings esta cargado, Journal muestra ATT detectado y puede anadir lo que tenga en vivo. Las Profundidades siguen en The War Within y Midnight, con profundidades prodigas. Abrir Journal y fichas ya no se detiene.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "En Ajustes de bolsas >> General podéis reemplazar por separado Bolsas, Banco (personal y banda guerrera juntos) y Banco de hermandad. Buscad #disenchantable (#de) para objetos que se pueden desencantar, y #midnights1 / #midnights2 para equipo de Midnight temporada 1 y 2.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Pedidos de fabricacion",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Tu aportas muestra los componentes que ya tienes. Marca Mostrar solo los materiales que me faltan para ocultarlos. La columna Oro puede mostrar solo oro. Pasa el cursor sobre una fila para ver la plata y el cobre. La opción está en Columnas.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Navegador de iconos",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "Funciones de QoL incluye el módulo Navegador de iconos. Busca y filtra iconos al elegir el de una macro, pestaña de banco, pestaña de banco de hermandad, conjunto de equipo o atuendo de transfiguración.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Las bandas de Progreso cuentan jefes con el fin de registro de banda y la Guia de aventuras. La Gruta Mareal incluye la muerte Mundo semanal. Las columnas miticas+ usan los mapas de esta temporada, asi que los mejores tiempos salen sin coincidir nombres en ingles.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Empezar un combate contra un jefe en una mazmorra o banda antigua ya no da error.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "La flecha de ruta en QoL elige adónde un clic envía una coordenada: la chincheta del mapa de Blizzard, o TomTom cuando ese addon está activo. TomTom muestra No detectado hasta que está cargado. La misma elección cubre pasos de rastreadores, OneWay Pins, vendedores, PNJ y la piedra de hogar.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Nueva funcion - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Guarda bancos, mesas de profesion, vendedores y cualquier otro punto. Las chinchetas permanecen en el mapa del mundo y el minimapa con tus iconos. Abre Notes >> OneWay Pins, o el boton de chincheta OneWoW en el mapa del mundo. Clic derecho en tu propio marco de unidad para dejar una chincheta a tus pies, o en el marco de cualquier PNJ para anclarlo. Buscar ubicacion busca PNJ en una zona. Mostrar lista de marcas en la zona (activa por defecto) abre una lista de las marcas con Mostrar en la ventana fijada. Sin marcas, no hay lista. La lista funciona sin una nota. Arrástrala para guardar su posición o pasa el mouse sobre ella y elige Acoplar a las notas de zona para que siga a una nota de zona fijada. Las animaciones de marcas en el minimapa estan desactivadas por defecto. Activa o desactiva OneWay Pins en Gestionar funciones bajo Notes. Mapa, clic y tamano estan en el panel de ajustes de OneWay Pins. Desactiva el menu de clic del mapa en ese panel si no quieres clic en el mapa. Si esta activo, anadir usa Ctrl-Derecho por defecto.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Packs de pines",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Agrupa OneWay Pins en un pack. Una fila en la pestaña Pins representa todo el grupo. Los packs importados se editan como los que creas: añade, elimina, cambia el nombre y reordena. Clic derecho en un pin o pack para más opciones. Desactiva un pack para ocultar todos sus pines en el mapa. Elige el aspecto del pack, o dale a un pin su propio icono, fondo y efecto. Importa o exporta una cadena, o envía un pin a un pack.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Base de datos actualizada",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Inicio y Administrar funciones listan los datos de Catalog por expansion, mas Otros y Profesiones. Activa una expansion para usarla en todas las pestanas de Catalog. Abrir Zonas, PNJ, Misiones o Busqueda de objetos carga esos datos. Desmarca un tema bajo una expansion si esa pestana debe omitirlo.",
    ["WHATS_NEW_H_ESC_TITLE"] = "Menu ESC",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC ahora muestra Carta de personaje, Carta de zona y Portales. Correo, durabilidad y avisos de subasta estan en la carta de personaje: pasa el raton para detalles, haz clic para abrir. La carta de zona mantiene los iconos de alerta de objeto; pasa el raton por Notas para la nota de zona. Si el Catalogo de zonas no esta cargado, la carta lo indica: clic izquierdo sigue abriendo esa zona, clic derecho carga el pack y actualiza la carta. AFK y las alertas de instancia usan la misma nota. Las alertas y el bloque extra de notas de zona ya no estan.",
    ["WHATS_NEW_H_AFK_TITLE"] = "Panel AFK",
    ["WHATS_NEW_H_AFK_BODY"] = "Tu personaje en la pantalla AFK se queda en el hueco central y ya no tapa las cartas de Personaje, Zona o Info. Las semanales de Encantamiento, Minería, Herboristería y Desuello se muestran completas después de entregarlas.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Coleccionables y vivienda",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog tiene pestanas de Coleccionables y Vivienda junto a Busqueda de objetos. Coleccionables lista transfiguracion, monturas, mascotas y juguetes con el estado de coleccion. Vivienda lista decoracion y cantidades en propiedad. Presiona un vendedor, botin o mision para abrir esa pestana de Catalog.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Catalogo - PNJ",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "La pestana PNJ del Catalogo lista tiendas, instructores, dadores de mision, raros y jefes. Las fichas de encuentro muestran tipo, mision de muerte, misiones relacionadas, botin y ubicacion. Haz clic en una mision, Ver botin o una ubicacion para ir a Misiones, Zonas o el mapa.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Lista de compras - Farmeo",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "La lista de compras tiene una pestana de Farmeo: una lista de cuenta agrupada por donde conseguir el objeto. Un aviso de vendedor y la busqueda en la casa de subastas muestran cuando puedes comprar en vez de farmear. La intencion Farmeo en Coleccionables de Notes anade el objeto cuando podemos resolverlo.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "Correo y Lista de compras muestran la misma lista de envíos rápidos y avanzados. Puedes crear y editar ambos tipos en cualquiera de los dos sitios. Por defecto, los nuevos envíos rápidos esperan tu revisión en el buzón de OneWoW. Presiona Actividad >> Procesar para enviarlos.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Colector de botones del minimapa",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "La fila del minimapa de OneWoW puede anadir botones de Mail, Settings y Portals. Activa o desactiva cada uno en los ajustes del colector. Clic derecho en el icono de OneWoW tambien ofrece Abrir Mail cuando Mail esta cargado.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Aviso de actualizacion",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Si alguien cerca de ti tiene una OneWoW mas reciente, una linea de chat, una ventana y Inicio > Necesita atencion te lo dicen. Descarga en CurseForge o onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Atras y adelante",
    ["WHATS_NEW_H_NAV_BODY"] = "La barra de titulo de OneWoW ahora tiene Atras y Adelante. Recuerdan las ultimas secciones y pestanas de esta sesion, y la mision, el PNJ o el vendedor que tenias abiertos. Cerrar la ventana borra el rastro.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Subastas",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Las alertas de subastas caducadas solo cuentan las que siguen esperando en la casa de subastas o en el correo, no cada subasta caducada del historial. Los escaneos completos empiezan cuando los precios están listos, en lugar de quedarse en Waiting for auction data.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - Precios de subasta",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "Se borraron los precios de subasta guardados de un escaneo que terminó demasiado pronto, incluidas las filas que mostraban el mismo oro. Abre la casa de subastas y escanea de nuevo. El escaneo espera la lista completa. Puedes iniciar otro después de 5 minutos. Antes de 15 minutos avisa primero, porque la casa de subastas puede ignorarlo.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Objetos",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Presiona una ubicacion de bolsas, banco, tropa o hermandad en Objetos para abrir ese inventario en el Explorador de Bags. La pestana Banco ya no esta.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Explorador",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Bolsas, banco y Explorador usan los mismos paneles redondeados de OneWoW. Los ajustes de cromo incluyen interruptores de Explorador para la busqueda, la cabecera y la lista de personajes. El Explorador sigue abriendo un inventario guardado en solo lectura.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Las recompensas de misión que aprendes en un diálogo aparecen después como fuentes del objeto. Las líneas de fuente vacías dicen Datos del catalogo no cargados cuando Catalog está activo pero esos datos no están en memoria. Abrir la ventana de profesión ya no da error cuando los datos de Tradeskills aún no se han cargado.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Texto de las ventanas",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "El texto de los botones y las etiquetas aparece la primera vez que se abre una ventana, incluidas Novedades y los pedidos de cliente, en lugar de quedarse en blanco hasta que esa fuente se haya usado una vez.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Carta de personaje",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "La carta de personaje puede mostrar solo oro, sin plata ni cobre. La opción está bajo Carta de personaje en los ajustes de Panel del menu ESC.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Automatización de misiones",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "La automatización de misiones puede exigir MAYÚS, CTRL o ALT antes de la autoaceptación, la entrega o el diálogo de misión. Si la dejas desactivada, mantener esa tecla omite esas acciones, incluida la entrega.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "Cada envío tiene la opción Otros reinos bajo el destino. Enviar no cambia. Cancelar el envio no envía nada si alguien fuera de este grupo de reinos no puede recibir la carta completa, y Actividad dice quién. Solo objetos de la banda guerrera sigue enviando la carta completa a este grupo de reinos y objetos de la banda guerrera a tus personajes de otros reinos.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "La lista de misiones incluye las misiones añadidas en la última actualización.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Estado de misión",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "El icono de la lista de misiones es el estado más fuerte: completada para tu Banda guerrera, completada en este personaje, activa en este personaje, completada en un personaje rastreado, activa en un personaje rastreado, o sin empezar. Una marca roja significa que también se aplica otro estado. Pasa el cursor sobre el icono para ver cuáles. La estrella de favorito está en el centro a la derecha.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Diálogos de misión",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Los diálogos de misión ya no muestran un error cuando Catalog está desactivado.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Catalog en Forever ahora lista zonas, misiones, objetos, PNJ y recetas de este juego. Alt Tracker registra tus personajes en Forever. Míticas+, Gran cámara y el resto de columnas de Retail se quedan en Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Expansión actual",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog solo carga la expansión en la que estás, así que sus pestañas se abren más rápido y usan menos memoria. Elige una expansión o Todas en un filtro, o escribe dos o más letras en Búsqueda de objetos, para cargar el resto. En esta zona sigue mostrando cada mazmorra, banda y Profundidad de tu mapa.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Marcadores del mapa",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins pone los tesoros, raros, vendedores, glifos, fiestas, portales y los demás tipos de pin de cada expansión en su propio paquete. Activa o desactiva un paquete en la pestaña Pines. Los paquetes de expansiones que aún no usabas empiezan apagados. Los pines que guardaste no cambian. Arrastra la lista de marcas para separarla y guardar su posición. Pasa el mouse sobre la lista para volver a activar Acoplar a las notas de zona.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Paquetes de pines de Midnight",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins ahora lista solo los paquetes de Midnight. Las listas de expansiones anteriores no están incluidas. Importa una cadena de paquete si aún quieres esos pines. Los pines que guardaste no cambian.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Configura otros personajes sin desconectarte. En los ajustes, elige un rol o un personaje en Aplicar a. También puedes ordenar los roles por prioridad y ver una vista previa de las listas de personajes.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Diseña iconos para notas, marcadores del mapa, superposiciones y mucho más. Redondea, anima y colorea el fondo, el marco y el icono por separado. Vincula varios iconos a un diseño predefinido para actualizarlos a la vez o usa una copia que puedas editar por separado. La lista de ilustraciones incluye ahora las carpetas de iconos organizadas.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Buscar",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Asigna Buscar en los atajos de OneWoW para abrir la busqueda desde cualquier sitio. Los resultados muestran primero el nombre, luego que es y donde esta, en grupos. Un objeto muestra si esta coleccionado y donde hay una copia, incluidos alters, bancos y correo. Un objeto fabricado puede decir quien puede hacerlo. La busqueda tambien encuentra mascotas, juguetes y transfiguracion, incluidos los que no tienes. Haz clic en un resultado para leer su descripcion. Haz clic en el interruptor, el deslizador o el valor para cambiarlo. Alt-clic sigue abriendo esa pagina. Escribe el nombre de un ajuste, como Mostrar addons desactivados, para encontrar y cambiar esa opcion. Escribe mount para listar tus monturas, o escribe un nombre para encontrar objetos, PNJ, misiones y ajustes. La franja bajo la lista muestra el resultado seleccionado.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Blasón de temporada",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Tema - Icono puede usar De temporada. Elige un conjunto de fiestas de US, EU o Asia, activa o desactiva el calendario del juego y elige un blasón de reserva para los días tranquilos. El Festival de Invierno puede verse en diciembre, y Navidad toma el 25 de diciembre.",
    ["CMD_TOGGLE_ONEWOW"] = "Alternar OneWoW",
    ["CMD_KEYWORD_HELP"] = "Abrir la ayuda de palabras clave de búsqueda",
    ["CMD_OPEN_ALTTRACKER"] = "Abrir AltTracker",
    ["CMD_OPEN_NOTES"] = "Abrir Notes",
    ["CMD_OPEN_CATALOG"] = "Abrir Catalog",
    ["CMD_OPEN_TRACKERS"] = "Abrir Trackers",
    ["CMD_OPEN_BAGS"] = "Abrir Bags",
    ["CMD_BAGS_EXPORT"] = "Exportar ajustes de Bags",
    ["CMD_OPEN_MAIL"] = "Abrir Mail",
    ["CMD_OPEN_DD"] = "Abrir Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "Depósito manual",
    ["CMD_DEPOSIT_PAUSE"] = "Pausar depósito",
    ["CMD_OPEN_QOL"] = "Abrir QoL",
    ["CMD_OPEN_SL"] = "Abrir Shopping List",
    ["CMD_SL_ADD"] = "Añadir objeto a la lista activa",
    ["CMD_OPEN_DEVTOOLS"] = "Abrir DevTools",
    ["CMD_BAG_BAR"] = "Mostrar u ocultar la barra de bolsas",
    ["CMD_COPY_TEXT"] = "Copiar el texto bajo el cursor",

    ["RESET_UI_SECTION"] = "Ventana - Restablecer diseño",
    ["RESET_UI_DESC"] = "Restablece la ventana de OneWoW a su tamaño y posición predeterminados.",
    ["RESET_UI_BTN"] = "Restablecer ventana",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator es ahora la fuente de los precios de la casa de subastas en los tooltips de OneWoW. OneWoW ha desactivado las líneas de tooltip de Auctionator que se solapaban. Escanea la CS con Auctionator para actualizar los precios. Los botones del escáner completo de CS de OneWoW están ocultos mientras esta opción está activada.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW mostrará una línea de precio de TSM en los tooltips. Para evitar información duplicada, abre TSM > Settings > Tooltip Settings y desactiva \"Enable TSM tooltips\", o borra las líneas de tooltip de TSM individuales que no necesites.",

    ["HOME_STATUS_ALL"] = "Activado para todos los personajes",
    ["HOME_STATUS_SOME"] = "Activado para algunos personajes",
    ["HOME_STATUS_NOTLOADED"] = "Activado, pero no cargado. Cárgalo en Gestionar funciones.",
    ["HOME_STATUS_PENDING_DISABLE"] = "Activado y cargado, pero no se cargará en la próxima recarga.",
    ["HOME_STATUS_NONE"] = "Desactivado para este personaje",
    ["HOME_MANAGE_POINTER"] = "Activa o desactiva funciones en",
    ["HOME_MANAGE_LINK"] = "Gestionar funciones",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Algunos complementos de OneWoW están desactualizados y no coinciden con la versión %s del núcleo. Vuelve a descargar la suite completa de OneWoW para que todos los addons tengan la misma versión.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Desactualizado: %s. Reinstala la suite para poner todos los addons en %s.",
    ["HOME_REMOTE_UPDATE"] = "Hay una OneWoW mas reciente (%s). Tienes %s. Descarga en onewow.net.",
    ["VERSION_CHECK_CHAT"] = "Hay una version mas reciente de OneWoW (%s). Descarga en onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "Actualizacion de OneWoW disponible",
    ["VERSION_CHECK_POPUP_BODY"] = "Hay una version mas reciente de OneWoW.\n\nTienes: %s\nMas reciente: %s\n\nDescarga la suite desde onewow.net (CurseForge o el zip del sitio).",
    ["VERSION_CHECK_DONT_SHOW"] = "No volver a mostrar para esta version",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Descargar",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "Base de zonas",
    ["CAT_MOD_NPCDB"] = "Base de PNJ",
    ["CAT_MOD_ITEMDB"] = "Base de objetos",
    ["CAT_MOD_QUESTDB_CURRENT"] = "Base de misiones",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Archivo de misiones (CatDB)",
    ["CAT_MOD_TRADESKILLDB"] = "Base de profesiones",
    ["CAT_MOD_CATDB"] = "Datos del catalogo",
    ["CAT_MOD_ERA_CLASSIC"] = "World of Warcraft: Clásico",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "The Burning Crusade",
    ["CAT_MOD_ERA_WOTLK"] = "Wrath of the Lich King",
    ["CAT_MOD_ERA_CATACLYSM"] = "Cataclysm",
    ["CAT_MOD_ERA_MOP"] = "Mists of Pandaria",
    ["CAT_MOD_ERA_WOD"] = "Warlords of Draenor",
    ["CAT_MOD_ERA_LEGION"] = "Legion",
    ["CAT_MOD_ERA_BFA"] = "Battle for Azeroth",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "Shadowlands",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "Dragonflight",
    ["CAT_MOD_ERA_TWW"] = "The War Within",
    ["CAT_MOD_ERA_MIDNIGHT"] = "Midnight",
    ["CAT_MOD_ERA_OTHER"] = "Otros",
    ["CAT_MOD_TOPIC_HUBS"] = "Ciudades y centros",
    ["CAT_MOD_TOPIC_ZONE"] = "Zonas y mazmorras",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Encuentros restantes",
    ["CAT_MOD_TOPIC_NPC"] = "PNJ",
    ["CAT_MOD_TOPIC_QUEST"] = "Misiones",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Chinchetas de mapa",

    ["HOME_UTILITIES"] = "Utilidades",
    ["HOME_SPECIAL_THANKS"] = "Agradecimientos especiales",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla, y todos los probadores Beta",
    ["HUB_NAV_FAVS"] = "Favs",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Elige un favorito",
    ["SUBNAV_FAVORITE_TIP"] = "Haz clic para añadir esta página a Favoritos o quitarla. En el modo de pestañas, arrastra las páginas en Favs para cambiar el orden.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Añadir nota",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Añadir info de montura",
    ["UNIT_CTX_MATCH_MOUNT"] = "Igualar montura",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Añadir nota",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Editar nota",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Actualizar ubicación",
    ["UNIT_CTX_ADD_WAYPIN"] = "Añadir OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "Añadir OneWay Pin aqui",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "Abrir PNJ en el Catalogo",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes no está cargado.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts no está cargado.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "El objetivo no es un jugador.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Ya existe una nota de jugador: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Ubicación actualizada para %s (%.1f, %.1f) en %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "No se pudo determinar la ubicación actual.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s no está sobre una montura.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "No tienes %s en tu colección.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "No se puede igualar %s (forma de desplazamiento).",
    ["UNIT_CTX_CANNOT_FLYING"] = "No se puede cambiar de montura mientras vuelas.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Igualando montura: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Info de montura añadida a la nota de %s.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Info de montura ya registrada para %s.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Nota creada con info de montura para %s.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Forma de desplazamiento: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Montura: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Fuente: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Estado: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "No se pudo identificar la montura de %s.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "Alternar la ventana de OneWoW",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "Recargar la interfaz",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Marcar objeto como basura",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Marcar objeto como protegido",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Buscar",
    ["SEARCH_HINT_CHECK"] = "Haz clic en el interruptor para cambiarlo. Alt-clic: mostrar esta opcion.",
    ["SEARCH_HINT_OPEN"] = "Clic: abrir.",
    ["SEARCH_HINT_MOUNT"] = "Clic: invocar.",
    ["SEARCH_HINT_CATALOG"] = "Clic: Catalog.",
    ["SEARCH_HINT_QUEST"] = "Clic: misión.",
    ["SEARCH_HINT_NPC"] = "Clic: PNJ.",
    ["SEARCH_HINT_ZONE"] = "Clic: zona.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Clic: logro.",
    ["SEARCH_HINT_USE"] = "Clic: usar.",
    ["SEARCH_HINT_TOYBOX"] = "Clic: caja de juguetes.",
    ["SEARCH_HINT_SPELL"] = "Clic: hechizos.",
    ["SEARCH_HINT_TITLE"] = "Clic: titulo.",
    ["SEARCH_HINT_BAGS"] = "Clic: bolsas.",
    ["SEARCH_HINT_MAIL"] = "Clic: correo.",
    ["SEARCH_HINT_NOTE"] = "Clic: nota.",
    ["SEARCH_HINT_PIN"] = "Clic: marcador.",
    ["SEARCH_HINT_TRACKER"] = "Clic: seguimiento.",
    ["SEARCH_HINT_LIST"] = "Clic: lista de compras.",
    ["SEARCH_HINT_CHARACTER"] = "Clic: personaje.",
    ["SEARCH_HINT_HOUSING"] = "Clic: vivienda.",
    ["SEARCH_HINT_MOUNTS"] = "Clic: monturas.",
    ["SEARCH_HINT_PETS"] = "Clic: mascota.",
    ["SEARCH_HINT_TRANSMOG"] = "Clic: apariencias.",
    ["SEARCH_HINT_STORAGE"] = "Clic: objetos.",
    ["SEARCH_HINT_SLIDER"] = "Usa - y + para cambiarlo. Alt-clic: mostrar esta opcion.",
    ["SEARCH_HINT_DROPDOWN"] = "Haz clic en el valor para cambiarlo. Alt-clic: mostrar esta opcion.",
    ["SEARCH_KNOWN"] = "Conocido",
    ["SEARCH_NOT_KNOWN"] = "No conocido",
    ["SEARCH_ALT_COLLECTED"] = "Obtenido en alt",
    ["SEARCH_DRAG"] = "Arrastra para mover.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Clic derecho para elegir cuando permanece esta barra.",
    ["SEARCH_IDLE_SHOW"] = "Mostrar siempre",
    ["SEARCH_IDLE_DIM"] = "Inactivo - Atenuar",
    ["SEARCH_IDLE_HIDE"] = "Inactivo - Ocultar",
    ["SEARCH_IDLE_PRESS"] = "Presiona %s para mostrar",
    ["SEARCH_IDLE_PRESS_TWO"] = "Presiona %s o %s para mostrar",
    ["SEARCH_IDLE_UNBOUND"] = "Asigna una tecla en %s para mostrar",
    ["SEARCH_LINE_PLACE"] = "Lugar",
    ["SEARCH_LINE_BOSS"] = "Jefe",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Logro",
    ["SEARCH_LINE_TOY"] = "Juguete",
    ["SEARCH_LINE_PET"] = "Mascota",
    ["SEARCH_LINE_SPELL"] = "Hechizo",
    ["SEARCH_LINE_TITLE"] = "Titulo",
    ["SEARCH_LINE_BAG"] = "Bolsas: %d",
    ["SEARCH_LINE_BANK"] = "Banco: %d",
    ["SEARCH_LINE_WARBAND"] = "Banco de la banda guerrera: %d",
    ["SEARCH_LINE_NOTE"] = "Nota",
    ["SEARCH_LINE_PIN"] = "Marcador",
    ["SEARCH_LINE_TRACKER"] = "Seguimiento",
    ["SEARCH_LINE_LIST"] = "Lista de compras",
    ["SEARCH_LINE_CHARACTER"] = "Personaje",
    ["SEARCH_LINE_RECIPE"] = "Receta",
    ["SEARCH_LINE_HOUSING"] = "Vivienda",
    ["SEARCH_LINE_MAIL"] = "Correo",
    ["SEARCH_LINE_GOLD"] = "Oro",
    ["SEARCH_LINE_VENDOR"] = "Vendedor: %s",
    ["SEARCH_LINE_ZONE"] = "Zona: %s",
    ["SEARCH_LINE_COST"] = "Coste: %s",
    ["SEARCH_LINE_ILVL"] = "Nivel de objeto %d",
    ["SEARCH_LINE_COUNT"] = "Tienes %d",
    ["SEARCH_LINE_NPC"] = "PNJ",
    ["SEARCH_LINE_QUEST"] = "Misión",
    ["SEARCH_LINE_TRANSMOG"] = "Apariencias",
    ["SEARCH_LINE_STORAGE"] = "Almacen",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Se puede fabricar por %s",
    ["SEARCH_STATE_ON"] = "Sí",
    ["SEARCH_STATE_OFF"] = "No",
    ["SEARCH_FILTER"] = "Filtro",
    ["SEARCH_FILTER_SHOW"] = "Mostrar resultados de",
    ["SEARCH_FILTER_OPTIONS"] = "Opciones de OneWoW",
    ["SEARCH_FILTER_NPC"] = "PNJ",
    ["SEARCH_FILTER_LOCATION"] = "Lugares",
    ["SEARCH_FILTER_ITEM"] = "Objetos",
    ["SEARCH_FILTER_QUEST"] = "Misiones",
    ["SEARCH_FILTER_MOUNT"] = "Monturas",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Coleccionables",
    ["SEARCH_FILTER_SPELL"] = "Hechizos",
    ["SEARCH_FILTER_SAVED"] = "Notas y listas",
    ["SEARCH_FILTER_ONLY"] = "Mostrar solo",
    ["SEARCH_FILTER_ALL"] = "Todo",
    ["SEARCH_FILTER_OWNED"] = "Lo que tengo",
    ["SEARCH_FILTER_MISSING"] = "Lo que no tengo",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Un atajo es un nombre corto para una búsqueda. Escribe #name para una palabra clave propia, o SAVED(Name) para una expresión guardada, en cualquier búsqueda de OneWoW. Las categorías de bolsas aparecen aquí para ver sus nombres. Edítalas en Bolsas.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "¿Eliminar la palabra clave personalizada #%s?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "¿Eliminar la expresión guardada %s?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Todos los tipos",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Filtrar por nombre o expresión",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Palabra clave personalizada",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Expresión guardada",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Buscar referencias rotas",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Palabra clave personalizada",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Expresión guardada",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Categoría de bolsas",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Selecciona un atajo para editar",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Expresión",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Insertar palabra clave...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Elige una palabra clave integrada para insertarla en la posición del cursor en la expresión. Los alias sirven para buscar; siempre se inserta el nombre principal.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Letras, números, guion bajo",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Usado por",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Nada hace referencia a esto todavía.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d más",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d referencia(s):",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "Abrir en Bolsas",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Bolsas no está disponible. Actívalo en Administrar funciones.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Ningún atajo coincide con este filtro.",
    ["CATALOG_WRITE_PROCEED"] = "Guardar de todos modos",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Eliminar de todos modos",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Renombrar de todos modos",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Usar este nombre",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Eliminar \"%1$s\" romperá %2$d referencia(s):",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "El nombre \"%1$s\" todavía se usa como nombre anterior. Recuperarlo cambia en silencio el significado de %2$d referencia(s):",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Renombrar descarta el nombre anterior más antiguo \"%1$s\" para hacer sitio, y %2$d referencia(s) aún lo usan:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Eliminar \"%s\" no rompe nada ahora mismo.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Recuperar el nombre \"%s\" no cambia nada ahora mismo.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Descartar el nombre anterior \"%s\" no rompe nada ahora mismo.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Si la nueva entrada se elimina más adelante, este nombre no resolverá a nada: la redirección anterior no vuelve.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "No está roto ahora, pero se guarda en estados a los que puedes volver:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Nada cambia hasta que se cargue uno de ellos: entonces el texto anterior vuelve sin nada detrás.",
    ["CATALOG_WRITE_MORE"] = "... y %d más",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d complemento(s) más sin cargar, por lo que esta lista puede estar incompleta: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Palabras clave",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Expresiones",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Categorías de bolsas",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "También responde a %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Comprobar referencias",
    ["CATALOG_LINT_TITLE"] = "Comprobación de referencias",
    ["CATALOG_LINT_CLEAN"] = "Todas las referencias se resuelven y no se ve nada más incorrecto.",
    ["CATALOG_LINT_HEADER"] = "%d referencia(s) que conviene revisar:",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Otros problemas encontrados:",
    ["CATALOG_LINT_INCOMPLETE"] = "%1$d complemento(s) sin cargar, por lo que esto está incompleto: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "no existe esa entrada: una errata, o fue eliminada",
    ["CATALOG_LINT_STATUS_FORMER"] = "se resuelve mediante un nombre anterior",
    ["CATALOG_LINT_STATUS_EMPTY"] = "la entrada existe pero no tiene ninguna regla",
    ["CATALOG_PRUNE_BUTTON"] = "Depurar nombres anteriores",
    ["CATALOG_PRUNE_TITLE"] = "Depurar nombres anteriores",
    ["CATALOG_PRUNE_NONE"] = "Todos los nombres anteriores siguen siendo referenciados. No hay nada que depurar.",
    ["CATALOG_PRUNE_BLOCKED"] = "No se puede comprobar con seguridad: estos tienen expresiones propias pero no están cargados: %s. Cárgalos o usa /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "%d nombre(s) anterior(es) no están referenciados por nada y pueden descartarse:",
    ["CATALOG_PRUNE_TAIL"] = "Un nombre anterior solo existe para que el texto antiguo siga resolviéndose. Descartar uno libera un espacio en su entrada; lo que se escriba después con ese nombre dejará de coincidir.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - nombre anterior de %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Depurar",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Alerta de objeto",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Todos",
    ["STATUSCARD_NOTES_HERE"] = "Notas aquí",
    ["STATUSCARD_SOURCE_EMPTY"] = "Nada aquí",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Haz clic para abrir %s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d objetos más",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Alijo disponible",
    ["STATUSCARD_NO_GUILD"] = "Sin hermandad",
    ["STATUSCARD_NO_COLLECTIONS"] = "No hay coleccionables en este lugar",
    ["STATUSCARD_RARES_FORMAT"] = "%d raros",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d conseguidos",
    ["STATUSCARD_MISSING_FORMAT"] = "%d pendientes",
    ["STATUSCARD_TMOGS_FORMAT"] = "Transfiguración: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Monturas: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Mascotas: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Juguetes: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Recetas: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Vivienda: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Misiones: %d/%d",
    ["STATUSCARD_CITY"] = "Ciudad",
    ["STATUSCARD_INSTANCE"] = "ESTANCIA",
    ["STATUSCARD_CLICK_CHARACTER"] = "Haz clic para abrir la ventana de personaje",
    ["STATUSCARD_CLICK_CATALOG"] = "Haz clic para abrir esta zona en el Catálogo",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Catalogo de zonas no cargado",
    ["CATALOG_NOT_ENABLED"] = "Catalogo no activado",
    ["CATALOG_NOT_LOADED"] = "Datos del catalogo no cargados",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Clic derecho para cargar ahora",
    ["STATUSCARD_ZONE_NOTES"] = "NOTAS DE ZONA",
    ["STATUSCARD_ZONE_TODOS"] = "Tareas:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Añadir nota",
    ["STATUSCARD_NO_ZONE_NOTES"] = "No hay notas de zona para esta área",
    ["STATUSCARD_NO_NOTES"] = "No hay notas",
    ["STATUSCARD_AFK_TIME"] = "AFK: %s",
    ["STATUSCARD_ALERTS"] = "ALERTAS",
    ["STATUSCARD_NO_ALERTS"] = "No hay alertas en este momento",
    ["STATUSCARD_MAIL_WAITING"] = "Correo pendiente",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d subastas caducan pronto",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d subastas caducadas",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Oro de subasta pendiente: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Correo pendiente en %d alts",
    ["STATUSCARD_NO_MAIL"] = "No hay correo sin leer",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Durabilidad equipada: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "La durabilidad es baja (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Reinicio semanal",
    ["STATUSCARD_DAILY_RESET"] = "Reinicio diario",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Aun no aceptada",
    ["STATUSCARD_RESTED"] = "PE descansado",
    ["STATUSCARD_FULLY_RESTED"] = "Completamente descansado",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "Los vendedores reparan, no solo venden.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Vincula tu piedra de hogar en una posada que uses a menudo.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "El correo permanece 30 dias en el buzon.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "Las bolsas se llenan - guarda el equipo sin usar en el banco.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "Predeterminado de WoW",
    ["GUI_EDIT_BOX"] = "Cuadro de texto",
    ["GUI_TOGGLE_ON"] = "Activado",
    ["GUI_TOGGLE_OFF"] = "Desactivado",
    ["KW_CAT_GRAMMAR"] = "Sintaxis y operadores",
    ["KW_CAT_BIND"] = "Vinculación",
    ["KW_CAT_GEAR"] = "Equipo",
    ["KW_CAT_WEAPON"] = "Armas",
    ["KW_CAT_SLOT"] = "Casilla de equipo",
    ["KW_CAT_CLASS"] = "Clase / especialización",
    ["KW_CAT_STAT"] = "Estadísticas",
    ["KW_CAT_SOCKET"] = "Ranuras / gemas",
    ["KW_CAT_CONSUM"] = "Consumibles",
    ["KW_CAT_PROF"] = "Profesiones / recetas",
    ["KW_CAT_COLLECT"] = "Coleccionables (juguetes / monturas / mascotas)",
    ["KW_CAT_TRANSMOG"] = "Transfiguración / Catalizador",
    ["KW_CAT_UPGRADE"] = "Mejoras",
    ["KW_CAT_STATE"] = "Estado del objeto",
    ["KW_CAT_CONTEXT"] = "Contexto del objeto",
    ["KW_HELP_WINDOW_TITLE"] = "Palabras clave y sintaxis de búsqueda",
    ["KW_HELP_FOOTER"] = "Haz clic en una palabra clave para insertarla en el cuadro de búsqueda. Combínala con & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Filtrar palabras clave (p. ej. mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Ayuda de búsqueda",
    ["KW_HELP_BUTTON_DESC"] = "Busca por nombre de objeto o #keywords. Combina con & | ! (or and / or / not). id= es el ID del objeto; un número suelto coincide con el ilvl. Haz clic para las fichas de palabras clave.",
    ["KW_HELP_SEARCH_DESC"] = "Busca por nombre de objeto o #keywords. Combina con & | ! (or and / or / not). id= es el ID del objeto; un número suelto coincide con el ilvl. El botón ? abre las fichas de palabras clave.",
    ["KW_GRAMMAR_AND"] = "Ambas condiciones deben coincidir (predeterminado).",
    ["KW_GRAMMAR_OR"] = "Cualquiera de las condiciones puede coincidir.",
    ["KW_GRAMMAR_NOT"] = "Niega una condición.",
    ["KW_GRAMMAR_GROUP"] = "Usa paréntesis para agrupar términos.",
    ["KW_GRAMMAR_RARE"] = "Coincide con todos los objetos de calidad rara.",
    ["KW_GRAMMAR_BOUND"] = "Coincide con objetos ligados O ligados a la banda guerrera.",
    ["KW_GRAMMAR_MIX"] = "Ejemplo que mezcla OR y AND.",
    ["KW_GRAMMAR_ILVL"] = "Comparaciones y rangos de propiedades numéricas.",
    ["KW_GRAMMAR_PRICE"] = "Valores de oro, plata y cobre: 50g, 10s 5c, o cobre en bruto.",
    ["KW_GRAMMAR_NAME"] = "Coincidencia de 'contiene' en el nombre del objeto (el texto suelto hace lo mismo).",
    ["KW_GRAMMAR_COMPLEX"] = "Ejemplo complejo: objetos épicos de ilvl 600 o más que no están ligados.",
    ["VERSION_NEARBY_LINE"] = "Cerca: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "grupo",
    ["VERSION_NEARBY_RAID"] = "banda",
    ["VERSION_NEARBY_INSTANCE"] = "estancia",
    ["VERSION_NEARBY_GUILD"] = "hermandad",
    ["VERSION_NEARBY_YELL"] = "alcance de grito",
    ["VERSION_NEARBY_WHISPER"] = "susurro",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn detectado - la detección de mejoras usa el modo %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn no encontrado - la detección de mejoras pasó al nivel de objeto.",
    ["LOCALE_REPORT_TITLE"] = "Idioma de OneWoW",
    ["LOCALE_REPORT_NONE"] = "(ninguno)",
    ["LOCALE_REPORT_ACTIVE"] = "idioma activo: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "compatibles: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d claves [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "No hay colisiones shared/scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d colisiones shared/scope:",
    ["LOCALE_REPORT_DEFINES"] = "%s define la clave shared %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Idiomas desconocidos (no están en SUPPORTED): ",
    ["FONT_FACE_ACTIONMAN"] = "Action Man",
    ["FONT_FACE_ADVENTURE"] = "Adventure",
    ["FONT_FACE_ATKINSON"] = "Atkinson Hyperlegible",
    ["FONT_FACE_BAZOOKA"] = "Bazooka",
    ["FONT_FACE_BLACKCHANCERY"] = "Black Chancery",
    ["FONT_FACE_CELESTIA"] = "Celestia Medium Redux",
    ["FONT_FACE_CONTINUUM"] = "Continuum Medium",
    ["FONT_FACE_DEJAVUSANS"] = "DejaVu Sans",
    ["FONT_FACE_DEJAVUSERIF"] = "DejaVu Serif",
    ["FONT_FACE_DIABLOHEAVY"] = "Diablo Heavy",
    ["FONT_FACE_DIEDIDIE"] = "DieDieDie",
    ["FONT_FACE_DORISPP"] = "DorisPP",
    ["FONT_FACE_EXPRESSWAY"] = "Expressway",
    ["FONT_FACE_FITZGERALD"] = "Fitzgerald",
    ["FONT_FACE_GENTIUMPLUS"] = "Gentium Plus",
    ["FONT_FACE_HACK"] = "Hack",
    ["FONT_FACE_HOMESPUN"] = "Homespun",
    ["FONT_FACE_HOOKEDUP"] = "All Hooked Up",
    ["FONT_FACE_LATO"] = "Lato",
    ["FONT_FACE_LIBERATIONMONO"] = "Liberation Mono",
    ["FONT_FACE_LIBERATIONSANS"] = "Liberation Sans",
    ["FONT_FACE_LIBERATIONSERIF"] = "Liberation Serif",
    ["FONT_FACE_POPPINSSEMIBOLD"] = "Poppins SemiBold",
    ["FONT_FACE_PTSANS"] = "PT Sans Narrow",
    ["FONT_FACE_ROBOTOCONDENSED"] = "Roboto Condensed Bold",
    ["FONT_FACE_SFATARIAN"] = "SF Atarian System",
    ["FONT_FACE_SFCOVINGTON"] = "SF Covington",
    ["FONT_FACE_SFMOVIEPOSTER"] = "SF Movie Poster",
    ["FONT_FACE_SFWONDERCOMIC"] = "SF Wonder Comic",
    ["FONT_FACE_SWFIT"] = "SWF!T",
    ["FONT_FACE_TEXGYRE"] = "TeX Gyre Adventor",
    ["FONT_FACE_TEXGYREBOLD"] = "TeX Gyre Adventor Bold",
    ["FONT_FACE_WENQUANYI"] = "WenQuanYi Zen Hei",
    ["FONT_FACE_YELLOWJACKET"] = "Yellowjacket",
    -- Locale-ui: keyword help, load banner, and debug slash chat.
    -- Machine-drafted.
    ["KW_HELP_ALIASES"] = "Alias: %s",
    ["KW_HELP_CLICK_INSERT"] = "Haz clic para insertarlo en el cuadro de búsqueda.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00cargado|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " volcado - grabación %s, %d evento(s)",
    ["TRACE_DUMP_EMPTY"] = "  (sin eventos - /1wtrace on, luego /reload para capturar el inicio)",
    ["TRACE_ENABLED"] = ": |cFF00FF00activado|r. /reload para capturar el inicio, luego /1wtrace dump",
    ["TRACE_DISABLED"] = ": desactivado. /1wtrace dump sigue funcionando.",
    ["TRACE_CLEARED"] = ": anillo vaciado.",
    ["TRACE_USAGE"] = ": uso: /1wtrace on | off | clear | dump  (grabación %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (sin datos de tooltip)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d líneas",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Depuración de tooltip ===",
    ["PE_DEBUG_ITEM"] = ": itemID=%s bag=%s slot=%s",
    ["PE_DEBUG_HYPERLINK"] = ": hyperlink=%s",
    ["PE_DEBUG_SEASON_LABEL"] = ": currentSeasonLabel=%q",
    ["PE_DEBUG_MPLUS"] = ": M+ display=%s milestone=%s reward=%s uiDisplay=%s global=%s expansionOrdinal=%s",
    ["PE_DEBUG_SEASONINFO"] = ": SeasonInfo displayUID=%s displayExp=%s LE_CURRENT=%s itemExpansion=%s",
    ["PE_DEBUG_TT_TEXT"] = ": GetTooltipText len=%d text=%q",
    ["PE_DEBUG_TT_HYPERLINK"] = ": GetTooltipTextByHyperlink len=%d text=%q",
    ["PE_DEBUG_PROPS_EXP"] = ": props.expansionID=%s isEquipment=%s",
    ["PE_DEBUG_USABLE"] = ": IsUsableItem=%s props.isUsable=%s",
    ["PE_DEBUG_USABILITY"] = ": needsFallback=%s directUse=%s combine=%s combineReady=%s teachable=%s learnable=%s isRecipe=%s unmetReqs=%s canClassEquip=%s",
    ["PE_DEBUG_REAGENT"] = ":   reagent %d: %s=%s owned=%d required=%d",
    ["PE_DEBUG_SEASON_PROPS"] = ": props.isCurrentSeason=%s resolved=%s tooltipMissing=%s",
    ["PE_DEBUG_MIDNIGHT_PROPS"] = ": props.isMidnightS1=%s isMidnightS2=%s namedResolved=%s",
    ["PE_DEBUG_MIDNIGHT_LABELS"] = ": midnightS1Label=%q mention=%s midnightS2Label=%q mention=%s",
    ["PE_DEBUG_SEASON_MENTION"] = ": CheckSeasonTooltipMention=%s",
    ["PE_DEBUG_CLASSES"] = ": eligibleClasses={%s} isGearToken=%s playerClass=%s #myclass=%s",
    ["PE_DEBUG_NEED_TARGET"] = ": pasa el cursor por un hueco de bolsa / objeto del tooltip, coge un objeto o indica itemID / enlace de objeto",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (nuevo)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (cache)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (nuevo)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (cache)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d fuente(s), %d expresión(es) visible(s):",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00no cargados, así que faltan sus fuentes:|r %s",
    ["SC_PRUNE_DONE"] = "%d nombre(s) anterior(es) depurado(s):",
    ["SC_PRUNE_DRY"] = "%d nombre(s) anterior(es) se depurarían:",
    ["SC_PRUNE_APPLY_HINT"] = "ejecuta |cFFFFFFFF/1wsc prune apply|r para quitarlos.",
    ["SC_USAGE"] = "uso:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - listar referencias rotas, obsoletas y sin regla",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - listar almacenes registrados y cuántas expresiones ve cada uno",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - mostrar qué nombres anteriores ya no se referencian",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - quitarlos de verdad",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - ignorar la protección de addons no cargados",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333Panel de depuración de OneWoW:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "pasa el cursor por el tooltip de un alijo/cofre, o indica itemID (p. ej. /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Depuración de lista punch ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "no hay CACHE_ENTRIES para este itemID",
    ["PUNCH_DEBUG_GROUP"] = "group=%s mode=%s",
    ["PUNCH_DEBUG_MISSING_GROUP"] = "missing CONTENT_GROUPS.%s",
    ["PUNCH_DEBUG_RAW"] = "rawContents=%d - per-item:",
    ["PUNCH_DEBUG_STATUS_COLLECTED"] = "status collected=%s",
    ["PUNCH_DEBUG_STATUS_NA"] = "status=notApplicable",
    ["PUNCH_DEBUG_STATUS_NIL"] = "status=nil",
    ["PUNCH_DEBUG_ROW"] = "  [%d] %d %q flag=%s allowed=%s %s",
    ["PUNCH_DEBUG_FILTER"] = "filter: allowed=%d denied=%d filtered=%s",
    ["PUNCH_DEBUG_COLLECTION"] = "collection among raw: collected=%d missing=%d noStatus=%d",
    ["PUNCH_DEBUG_NO_SUMMARY"] = "GetPunchListSummary result=nil",
    ["PUNCH_DEBUG_SUMMARY"] = "summary cacheName=%q missingCount=%d",
    ["PUNCH_DEBUG_MISSING_ROW"] = "  missing[%d] %d %q quality=%s",
    ["PUNCH_DEBUG_EMPTY"] = "(nada falta >> el tooltip muestra Todo reunido)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Todos los cambios",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "Esta es una actualización importante. Se reescribió cada ventana, se optimizó el código, cada addon funciona solo con Core y todos los addons se cargan en Retail y en WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "Buscar encuentra objetos, PNJ, misiones, monturas, mascotas, apariencias y ajustes. Los resultados de objetos muestran si lo tienes y dónde hay una copia. Haz clic en un resultado de ajuste para cambiarlo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Crea iconos para notas, pines, bolsas, correo y el resto de la suite. Guarda un diseño y reutilízalo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "Desde el personaje que estás jugando, aplica las opciones de funciones a todos los personajes, a un rol o a un alt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Reescritura",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates y minimapa",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates ha vuelto. Haz clic en un icono reunido del minimapa para abrir ese addon, y haz clic otra vez para cerrarlo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools se reescribió y se optimizó. Se carga en Retail y Forever, y puede funcionar con OneWoW desactivado.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Objetos, correo y subastas",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Las bolsas y los bancos guardados se abren en Bags Explorer. El correo a un alt muestra En tránsito. Los escaneos de subasta esperan la lista completa.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer abre las bolsas o el banco de un alt guardado. El banco personal, el de la banda guerrera y el de hermandad comparten una sola ventana de Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Envíos",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail y Shopping List comparten los mismos envíos rápidos y avanzados.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Fabricación y bancos",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Fabricar muestra cuánto tienes, cuánto necesitas y cuánto te falta. Tu banco personal cuenta para lo que tienes.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Oro y objetos",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "Las reglas de oro pueden depositar, retirar o ambas cosas, con una vista previa. Las listas de objetos se dividen en ligados a la banda guerrera, conservar y depositar.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Filtros y pines",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Un rastreador puede ocultar secciones por facción, profesión o calendario. Fija, edita o marca como favorito desde la fila.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Pines y notas",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Busca en OneWay Pins, acopla la lista de pines a una nota de zona y edita una nota fijada desde el pin.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "Esta es una actualización importante.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Se reescribió cada ventana de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Cada addon funciona solo con Core. Ya no hace falta la suite completa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "Se optimizó el código de cada addon.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Cada addon se carga en Retail y en WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "En esta versión llegaron muchas funciones nuevas. Las notas de abajo listan cada cambio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Las ventanas de addon, las filas de lista y las barras usan los paneles redondeados compartidos de OneWoW. Ya no hay recuadros cuadrados de barras privadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "Las páginas del hub comparten un mismo margen desde el borde de la ventana. Resumen, Ajustes y las páginas divididas empiezan en el mismo sitio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "El blasón grande de Principal es el elegido en Tema - Icono. Cambiar esa opción actualiza Principal.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Las tarjetas de addon de Principal usan las imágenes de función. El botón para borrar la búsqueda usa la imagen de borrar de la ventana.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Novedades lista a la izquierda cada addon instalado. Ese addon muestra sus notas de R7 y cada cambio de esta versión. Actualizar un addon la abre de nuevo, en ese addon. Cada addon muestra su propia versión.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "Principal muestra la versión propia de cada addon. Los addons ya no tienen que coincidir entre sí, y una versión distinta no aparece en Necesita atención.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Cada tarjeta de addon en Principal lista los comandos de ese addon. La descripción, los comandos y la versión ya no se pisan.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Cerrar, Ajustes, Favorito y las demás imágenes de ventana vuelven a verse después de reorganizar las carpetas de iconos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Los iconos de superposición, de colección de Principal y de alerta de objeto que aún usaban las imágenes redondas doradas antiguas ahora usan el conjunto de reemplazo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "Buscar encuentra más ajustes, incluido Mostrar addons desactivados en Colector de botones del minimapa. Escribe el nombre de la opción y cámbiala desde el resultado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "La búsqueda del hub encuentra PNJ, objetos, misiones, recetas, mascotas, juguetes, monturas y apariencias de Catalog, incluidos los que no tienes. Los resultados de objetos muestran el estado de colección y dónde hay una copia en este personaje, un alt, un banco, el correo o el banco de la banda guerrera. Un objeto o receta fabricados pueden indicar quién puede hacerlo, como Valmark - Sastre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "La búsqueda del hub y la barra de búsqueda flotante muestran primero el nombre del resultado, luego qué es y dónde está. Los resultados se agrupan, con una franja de detalle bajo la lista.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Haz clic en un resultado de búsqueda para leer su descripción. Haz clic en el interruptor, el deslizador o el valor de esa fila para cambiarlo. Alt-clic sigue abriendo esa página.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "Buscar encuentra opciones de Visualización, funciones de tooltip y superposición, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List y más ajustes de QoL, y muchos de ellos se pueden cambiar desde el resultado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "La barra de búsqueda flotante empieza visible en el centro superior de la pantalla. Arrástrala para moverla, o haz clic derecho en el blasón para atenuarla u ocultarla.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "Los resultados de ajustes usan la imagen de engranajes redondos dorados de reemplazo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "Favoritos ya no ocupan una fila aparte. Elige Favoritos en el primer menú y luego una página en el segundo. En modo pestañas, abre Favs después de Ajustes. Arrastra páginas allí para reordenarlas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "El menú de clic derecho del botón del minimapa de OneWoW se queda en pantalla, incluso cerca de una esquina. Los menús de encabezado de tabla y los submenús también.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "Navegación en Visualización cambia la parte superior de la ventana entre menús y pestañas. Las pestañas comparten el ancho de cada fila. La elección se recuerda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "El menú de secciones lista solo los addons cargados. Los favoritos de un addon no cargado se quedan guardados y reaparecen cuando se carga.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "Los menús de clic derecho usan la misma ventana emergente con tema que el resto de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "Los ajustes que activan o desactivan algo usan ahora el mismo interruptor Activado / Desactivado. Los filtros y las elecciones de lista siguen siendo casillas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "En Gestionar funciones, usa Aplicar a desde cualquier personaje para definir valores predeterminados para todos los personajes, un rol o un alt. Los cambios sin conexión se aplican al iniciar sesión. Restablecer ajustes heredados devuelve un personaje o un rol a las opciones heredadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "En Roles y alts, pon los roles en orden de prioridad y previsualiza las listas de personajes. Elige colores de clase, reino, nivel y rango de hermandad. Los miembros de la hermandad pueden aparecer en Mail sin convertirse en objetivos de tus ajustes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "Los deslizadores ahora siguen el arrastre a izquierda y derecha y se ajustan a sus propios incrementos. Mover el mouse arriba o abajo ya no hace saltar el valor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Ajustes lista sus páginas a la izquierda. La página que eliges se abre a la derecha. Notes, AltTracker, Catalog y Trackers aparecen allí cuando están instalados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "La lista de ajustes de la izquierda es un cuarto más estrecha, así que la página de al lado tiene más espacio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "El tamaño de fuente ahora va en ambos sentidos. Botones, menús, interruptores, campos de búsqueda, cantidades de oro, encabezados y filas de lista crecen y se reducen con él, y la etiqueta Buscar se queda dentro del campo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Las listas de Catalog, Notes, Ajustes y QoL comparten una misma fila. El icono queda en el mismo sitio. Búsqueda de objetos, Notes y la mayoría de esas listas tienen dos líneas. Las misiones tienen tres. Las opciones de punto de ruta están en Ajustes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "Las filas de progreso de bandas y de la gran cámara vuelven a abrirse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "Los paneles, las tarjetas, los avisos y la búsqueda ya no tienen una barra de color a la izquierda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "El tamaño de fuente se arrastra sin reconstruir la página. El nuevo tamaño se aplica al soltar el deslizador, y va de -10 a +32. El cero sigue marcado en la pista.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "En Visualización, Idioma, Navegación y Botón del minimapa se apilan junto a Tema. Fuente y Moneda van lado a lado, con Restablecer ventana a lo ancho de la parte inferior. Los encabezados y las descripciones se alinean a la izquierda, y los menús muestran tu selección sin una segunda etiqueta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Los interruptores de visualización de valores se mueven al hacer clic en ellos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Coreano, chino y ruso muestran sus propios nombres en la lista de idiomas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Al cambiar de idioma se muestran las letras de ese idioma en paneles, menús, botones y búsqueda. Una fuente que no incluye esas letras pasa a una que sí las tiene.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "Las sombras suaves siguen las esquinas redondeadas de ventanas, menús y paneles al cambiar de tamaño.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "Visualización tiene un interruptor Sombras bajo Tema - Color. Al desactivarlo se quita la sombra de ventanas, menús, paneles y deslizadores.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "Los menús usan la misma flecha que Atrás y Adelante, más pequeña y apuntando hacia abajo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "El filtro de búsqueda del hub usa esa misma flecha, y su lista de filtros se abre en el menú compartido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "Los paneles de Roles y alts crecen con el texto, y ese texto usa todo el ancho de cada panel.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Roles y alts te pide instalar o activar AltTracker. Activar también enciende los addons de datos de AltTracker. Roles y Personajes siguen apagados hasta que esté en marcha.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Los personajes y los roles se listan cada uno en dos columnas. Un rol muestra los personajes asignados a él.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "El asa de redimensionado de la ventana sigue la esquina redonda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "Las pestañas de favoritos usan los mismos botones que el resto del hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Atajos de búsqueda explica qué escribir, y su lista y su editor usan los paneles compartidos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "Las páginas de ajustes empiezan en el mismo sitio. Perfiles usa esos mismos paneles para perfiles de ajustes y copia de seguridad del personaje.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Gestionar funciones usa esos mismos paneles. Cada función conserva su icono, nombre, descripción e interruptor. Sus subaddons van en burbujas pequeñas, de tres en tres, en columnas iguales. Los addons independientes van de dos en dos. Mientras una expansión está activa, su tarjeta tiene una flecha que abre los interruptores de tema. Pasar el mouse por una función o un subaddon muestra qué hace.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Abrir Gestionar funciones ya no congela el juego.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Aplicar y recargar usa la recarga actual. Recargar ahora, y la tecla Recargar la interfaz, recargan la interfaz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "El cuadro de búsqueda del hub, el menú del minimapa, las tarjetas de estado y los avisos usan los paneles compartidos. El panel Prueba de interfaz puede mostrar un aviso y un aviso de estancia.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "Las ventanas emergentes muestran 1W en lugar de OneWoW cuando el tamaño de fuente es +4 o superior.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Los diálogos de confirmación ponen el título en la barra de título, y Eliminar usa el botón de peligro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "Las ventanas emergentes se pueden arrastrar por la barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "La barra de desplazamiento queda junto a los paneles, no en el borde de la ventana.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "Las barras de título muestran el icono y el nombre de OneWoW a la izquierda, el nombre de la página en el centro y Cerrar a la derecha. Las ventanas estrechas acortan el nombre a 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "El blasón de la barra de título es un poco más grande. Una barra de título fina conserva el blasón más pequeño.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Cerrar en esas barras de título usa una X. El icono negro de OneWoW usa el blasón.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Tema - Icono es un menú: Neutral, Horda 1 y 2, Alianza 1 y 2, Plata 1 y 2, Negro 1 y 2, y De temporada.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "De temporada te deja elegir fiestas de US, EU o Asia, activar o desactivar el calendario del juego y elegir un blasón de reserva de esa misma lista. El Festival de Invierno puede verse durante diciembre, y Navidad toma el 25 de diciembre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "El botón de filtro de búsqueda usa la imagen de filtro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Un favorito que activas usa la estrella rellena, coloreada con el acento del tema. Uno que está apagado usa la estrella vacía y se queda atenuado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "Las barras de título quedan en la parte superior de la ventana, en la ventana principal y en los diálogos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "Las páginas conservan el mismo ancho cuando se muestra una barra de desplazamiento. La barra queda en el borde derecho, y la página llega más cerca del fondo de la ventana. Las listas largas hacen lo mismo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "Los paneles de ajustes dejan ahora el mismo espacio a ambos lados, incluidas las tres pestañas de Direct Deposit. Los ajustes de Catalog y Trackers se adaptan a la ventana al cambiar su tamaño.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Una flecha pequeña hacia abajo rebota en el fondo de la barra de desplazamiento cuando queda más por ver. Se queda en el mismo sitio si ocultas la barra y desaparece al llegar al fondo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "La búsqueda del hub está en la barra de título de la ventana principal, a la izquierda de Atrás y Adelante.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Atrás y Adelante usan las flechas nuevas. Siguen el tema igual que Cerrar, y un botón que no puedes usar se queda atenuado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Una barra de título fina reduce Atrás, Adelante y el botón de contraer de una nota fijada junto con Cerrar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "En modo Fina, el fondo de la barra de título sigue ahora las esquinas redondeadas de la ventana.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Pon la barra de título en Ninguna y usa el menú junto al blasón para los botones ocultos. Haz clic derecho en el blasón para cambiar la barra de título o cerrar la ventana.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "Los resultados de búsqueda se abren en la barra en la que escribiste. La barra flotante conserva su lista, y la barra del hub conserva la suya.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Hacer clic fuera de una barra de búsqueda la borra. Cerrar el hub también borra la búsqueda del hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "Los resultados de búsqueda de coleccionables muestran Obtenido o No obtenido a la derecha. Una receta que conoce un alt muestra Obtenido en alt. Los títulos muestran Conocido o No conocido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "La línea bajo un resultado de búsqueda es qué es, y luego de dónde viene. Una montura del puesto comercial se lee Montura - Puesto comercial. Los adornos de vivienda hacen lo mismo. Las líneas de origen extra se quedan en la descripción al pasar el mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "La ayuda de búsqueda usa el icono de interrogación.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Añadir a favoritos guarda el diseño completo, incluidas sus capas, colores y efectos. Ponle nombre y presiona Intro. Vuelve a encontrarlo en Diseños predefinidos de la lista de Favoritos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Elige Personalizado para las instrucciones de imagen. El signo de interrogación abre la guía incluso después de añadir imágenes. Pasa el mouse por una elección de color para ver qué hace.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer se abre en el diseño actual. Si no has elegido uno, abrir el selector y hacer clic en Aceptar ya no añade un icono. Usar predeterminado restaura el arte original, o elige Sin icono para una lista que empieza sin uno.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Personaliza iconos de notas, marcas de mapa, overlays y atajos de busqueda. Icon Designer se queda en esas listas creadas por el jugador, ademas de etiquetas de bolsas, rastreadores, listas de compra, envios de correo y pestanas del banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Navegación, Favoritos, las tarjetas de addon de Principal y las notificaciones usan sus iconos estándar. Navegación en Visualización ahora solo cambia entre pestañas y menús.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Redondea, anima y colorea el fondo, el marco y el icono por separado. Elige un color personalizado para cada capa o usa Tema 1 o Tema 2 para seguir tu tema.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Elige Vincular al diseño para actualizar cada icono vinculado cuando cambies el diseño predefinido. Elige Usar una copia para que este icono sea independiente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Abre Opciones especiales para cambiar el tamaño de los pines o mover una superposición en un objeto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Edita iconos de superposición, indicadores de mejora de equipo y marcas del cursor en Icon Designer. Tu arte existente se queda en su sitio hasta que lo cambies.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "En Ajustes, elige un blasón de OneWoW. En las ventanas de Blizzard compatibles, incluidas las macros, usa Icon Designer para buscar y filtrar iconos del juego. Blizzard guarda un solo icono, no un diseño por capas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "La lista de arte incluye las carpetas de iconos organizadas, como Letras, Números y Blasones. Blasones muestra cada blasón, incluidas las imágenes de US, EU, Asia, fiestas de WoW y otros blasones. Bolsas y objetos, Marcadores del mapa, Iconos de misión y las demás listas coincidentes muestran tanto las imágenes originales como las de las carpetas nuevas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Todo muestra cada imagen, incluidos los iconos del juego. El menú de categorías empieza con Todo, Usados recientemente, Personalizado y OneWoW, y luego las demás listas en orden de nombre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "Los diseños guardados que usaban las carpetas de iconos antiguas conservan sus imágenes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "Los diseños guardados que aún nombraban las imágenes redondas doradas de la raíz de Media ahora cargan el conjunto de reemplazo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "El signo de interrogación junto a Buscar abre Ayuda de palabras clave con la barra de título habitual y el botón Cerrar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Previsualiza colores con el selector de color de OneWoW. Usa la rueda, introduce valores RGB o hex, o elige un color del tema. Marca colores con estrella para reutilizarlos junto a tus elecciones recientes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "Las ventanas emergentes usan un borde del color de acento. Desactívalo en Ajustes, Tema de color.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Arrastra las ventanas flotantes, incluida Novedades, por sus barras de título en OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "El aviso de Pawn, y los avisos de Auctionator y TSM, usan el mismo diálogo de confirmación que el resto de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Novedades y el aviso de versión se cierran con el botón Cerrar habitual.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Los diálogos de copia te dicen cómo copiar en tu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "Los resultados de búsqueda se abren en el panel compartido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Los avisos usan el panel compartido. El ancla del aviso está traducida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Hacer clic en el asa de redimensionado ya no hace saltar la ventana. Al arrastrar, la esquina superior izquierda se queda en su sitio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Arrastra la esquina inferior derecha de Mail, Direct Deposit o Shopping List para cambiar su tamaño. Cada ventana recuerda su propio tamaño.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "El hub, Shopping List, Direct Deposit, Bags y las ventanas de banco se reducen solo si se saldrían de la pantalla. Vuelven a tu tamaño preferido cuando hay sitio otra vez.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Los iconos de la lista de addons muestran el blasón dorado de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "El marcador de una función desactivada en el hub usa el blasón neutral grande.",
    ["WHATS_NEW_C_CORE_111"] = "En Inicio y Administrar funciones, presiona un addon que no está instalado para copiar su enlace de CurseForge. Presiona uno instalado pero apagado para activarlo.",
    ["WHATS_NEW_C_CORE_112"] = "La ventana para conseguir el addon muestra el icono, la descripción, el estado y los enlaces para copiar.",
    ["WHATS_NEW_C_CORE_113"] = "Activar una función que WoW no puede cargar hasta reiniciar ahora pide reiniciar la IU y ofrece un botón Reiniciar IU.",
    ["WHATS_NEW_C_CORE_114"] = "Los iconos de otros addons ya no se ponen rosas. Un medio de OneWoW que falta queda sin marcar hasta que actives el marcador rosa en el panel de depuracion.",
    ["WHATS_NEW_C_CORE_115"] = "Icon Designer se queda en notas, marcas, rastreadores, etiquetas de bolsas, listas de compra, overlays, la marca del cursor, atajos de busqueda, envios de correo y pestanas del banco. Los botones extra de Catalogo, AltTracker, Direct Deposit y la mayoria de casillas de QoL ya no estan.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Conseguir addons desde Inicio",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Si solo instalaste OneWoW, Inicio sigue listando los demás addons. Presiona uno que no está instalado para copiar su enlace de CurseForge. Presiona uno instalado pero apagado para activarlo. Administrar funciones hace lo mismo.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Menos botones de Icon Designer",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "Icon Designer se queda donde creas tus notas, listas, marcas, overlays y atajos. Catalogo, AltTracker, Direct Deposit y la mayoria de casillas de QoL conservan sus iconos originales.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "Funciones QoL lista sus módulos más juntos a la izquierda. Cada burbuja conserva el nombre y la descripción, con el mismo hueco que las demás listas de QoL.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "Ayuda de gemas, el aviso de colección del botón del minimapa y las estadísticas de estancia usan la barra de título estándar y el botón Cerrar. La pantalla AFK usa el mismo encabezado y conserva sus controles de salida habituales.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "Abrir QoL en el menú del minimapa y el icono de QoL del colector llevan ambos a Funciones QoL. El icono de Portales va directo a Portales.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Haz clic en un icono mejorado del Colector de botones del minimapa para abrir su página o ventana. Haz clic otra vez para cerrarlo. El icono de OneWoW va a Principal, y un icono rojo de Dev Tools va a Errores.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates ha vuelto en Funciones, Combate. Una criatura que aún cuenta para una misión que tienes muestra un icono de misión en su placa de nombre, con el porcentaje o el recuento de muertes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Mascota de compañía, Ayuda de gemas y Piedra angular mítica se cargan en Retail. Mascota de compañía, Consumibles de nivel, Herramientas de pesca, Rangos de hechizos y Guía de ruta se cargan en Forever. Estaban presentes, pero no en la lista de carga.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Desactivar Tipos de objeto ahora oculta el tipo de objeto en los tooltips aunque Colecciones esté activado. El estado de colección sigue mostrándose.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "El botón para restaurar Mazmorras y bandas muestra el icono de Mazmorras y bandas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "Los detalles de funciones ya no buscan una imagen de vista previa que nunca se incluyó.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "La pestaña Portales ya no da error al dibujar los iconos de portal.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Herramientas de mision",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Herramientas de mision puede omitir misiones diarias, semanales, de nivel bajo y de pago, tomar una mision del dialogo y seguir solo la zona actual. Clic derecho en una mision seguida para fijarla.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Herramientas del minimapa",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "Las herramientas del minimapa pueden girar con la orientacion, mostrar la subzona y ocultar el rastreo, el correo y el calendario hasta pasar el cursor. El recolector tiene una disposicion en abanico opcional.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Compra al mercader y copiar texto",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Mayus-clic en un objeto del mercader para comprar una pila o el maximo que puedas llevar. Copiar texto puede copiar una ventana de chat, copiar direcciones web y de Discord, y mostrar el nivel de objeto en los enlaces del chat.",
    ["WHATS_NEW_C_QOL_012"] = "Herramientas de mision puede omitir misiones diarias, semanales, de nivel bajo y las que cuestan oro o una moneda, tomar una mision de la ventana de dialogo, cerrar una mision que el juego ya te dio y seguir solo las misiones de la zona actual. Clic derecho en una mision seguida para fijarla.",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "El recolector de botones del minimapa tiene una disposicion en abanico opcional.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "Los ID tecnicos pueden mostrarse en una sola linea que se ajusta.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "Las descripciones de ID tecnicos ya no dan error al pasar el cursor sobre un hechizo, objeto u otra fuente de ID.",
    ["WHATS_NEW_C_QOL_024"] = "Herramientas del minimapa: girar con la orientacion indica que se ve mejor en un mapa redondo. Los iconos de depuracion conservan su sitio al ocultarla, pueden quedar un poco fuera del mapa, ocultan el nombre de zona y el reloj al colocarlos, y Restablecer posiciones los devuelve.",
    ["WHATS_NEW_C_QOL_025"] = "Icon Designer se queda en la marca central del cursor, los overlays y el selector de iconos de macros. Las casillas del recolector, herramientas de mapa, barra de bolsas, barras de mision, portales y las otras piezas del cursor conservan su arte original.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools se reescribió y se optimizó. Se carga en Retail y Forever, y puede funcionar con OneWoW desactivado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "Prueba de interfaz lista pantallas de Core, ventanas emergentes y cuadros de confirmación. Ábrela con /1wdt test, o con la pestaña Prueba de interfaz. Las vistas previas de confirmación solo se cierran. Bienvenida es la ventana real.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "La ventana usa la misma barra de título que la ventana principal de OneWoW. Las pestañas quedan bajo esa barra, y el asa de redimensionado sigue la esquina redonda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "Las pestañas de DevTool usan los mismos botones del ancho del texto que las páginas de favoritos del hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "La pestaña Eventos, el selector de eventos y la ventana de importación usan los paneles, botones y barra de desplazamiento compartidos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Errores, Monitor, Globals, Texturas y Fuentes usan los paneles, botones y barra de desplazamiento compartidos. Sus listas y etiquetas siguen el tamaño de fuente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "La pestaña Errores mantiene un hueco uniforme entre las opciones, la lista de errores, los detalles y el análisis.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Reproducir de Monitor se queda encendido mientras está en marcha, y Detener lo termina. La lista muestra iconos de addon, incluye addons apagados, y el tooltip lista lo que hace el addon.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "Los nombres de addon se detienen antes de los números. Los gráficos de memoria escalan del valor bajo al valor alto. Mostrar solo activados, activado por defecto, oculta los addons apagados. El perfilado de CPU pregunta con la confirmación compartida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Monitorizar este addon se abre en una ventana compartida, con un gráfico de memoria en vivo. La pestaña Monitor muestra el mismo tipo de gráfico para toda la sesión.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Esa ventana pone la memoria, su parte y el cambio desde que la abriste en una burbuja. En vivo y el gráfico de memoria van en la siguiente. CPU ahora, media y pico tienen su propia burbuja y gráfico. La puntuación de picos tiene un gráfico bajo los demás números.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "El inspector de marcos usa los paneles y botones compartidos. La jerarquía y los detalles del marco siguen el tamaño de fuente y el idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "Prueba de interfaz añade una pestaña DevTool junto a Core. Cada botón abre esa pantalla de DevTool, o la ventana que usa esa pantalla, para que puedas comprobar el diseño real.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "La pestaña Prueba de interfaz lista esas secciones en la propia pestaña.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool funciona con OneWoW desactivado. Conserva una copia de las ventanas compartidas, y refresh_bundled_gui.py actualiza esa copia antes de una versión.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "Con OneWoW apagado, DevTool se carga cuando está activado y pone su propio botón en el minimapa. Ábrelo con /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "Con OneWoW apagado, el botón del minimapa usa el blasón neutral.",
    ["WHATS_NEW_C_DEV_018"] = "Ajustes puede abrir el panel de depuracion de OneWoW, y abrirlo al iniciar sesion, sin editar la marca del nucleo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "En Finanzas, Ingresos, Gastos, Beneficio y Cartera usan los mismos paneles redondeados y sombras que las tarjetas de debajo. Sombras en Visualización sigue apagando esas sombras.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Haz clic en un listado de Finanzas en cualquier punto de la línea para expandir o contraer sus detalles.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "La pestaña Banco ya no está. Abre un inventario guardado de bolsas, banco, banda guerrera o hermandad desde Bags Explorer, o haz clic en una ubicación en Objetos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Objetos se abre con la barra de búsqueda, los filtros y la lista completa de objetos. No hace falta cambiar el tamaño de la ventana primero. La pestaña ya no tiene una segunda barra de desplazamiento alrededor de la lista de objetos. Buscar y ordenar reutilizan la lista mientras se cargan los precios de subasta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Subastas se abre con la barra de búsqueda, los filtros y la lista de subastas. No hace falta cambiar el tamaño de la ventana primero.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Cuando envías correo a un alt rastreado, ves el remitente y el contenido marcados En tránsito en cuanto el envío tiene éxito, incluso antes de iniciar sesión en ese alt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Al expandir un personaje en Profesiones se listan habilidades, equipo y recetas en un bloque corto. Cada línea tiene solo la altura de su texto, y las etiquetas se quedan en tu idioma. Cuando la lista de recetas no está cargada, esa profesión muestra cuántas recetas hay guardadas, y el total de recetas de arriba hace lo mismo en lugar de terminar en /0.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Las filas expandidas de Progreso y Bloqueos colorean esas líneas en lugar de imprimir el nombre del color después de las palabras.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "Las listas de personajes dan a cada columna espacio para su texto completo antes de repartir el ancho extra. En Equipo, Fuerza y las demás estadísticas se ensanchan con la ventana hasta que cabe el número. Cuando la ventana es lo bastante ancha, cada columna se queda en la fila.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "En Equipo, al expandir un personaje se nombra cada ranura encima de su equipo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Editar una cantidad de oro usa los mismos iconos de moneda o letras, agrupación y colores de dígitos que Visualización - Moneda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "El panel de precios de la casa de subastas usa la misma ventana, fuente y colores que el resto de OneWoW, y su texto sigue tu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "La pestaña de precios vuelve a mostrarse en la casa de subastas cuando la abres.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Escanear la casa de subastas inicia el escaneo, y te dice cuando aún está en tiempo de reutilización. El panel se divide en escaneo, escaneo automático y fuente de precio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "Se borran los precios de la casa de subastas de un escaneo que se detuvo demasiado pronto, incluidos los objetos que mostraban todos el mismo precio en oro. Escanea de nuevo en la casa de subastas. La lectura empieza en cuanto la casa envía la lista. El panel de precios muestra este reino, cuándo terminó el último escaneo, cuántas subastas leyó, cuántos precios guardó y cuándo puedes escanear de nuevo. Haz clic en Siguiente escaneo para iniciar uno. Puedes escanear de nuevo después de 5 minutos. Dentro de 15 minutos te avisa primero, porque la casa de subastas puede no enviar una lista nueva.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "Datos de precio de CS es un menú en el panel de la casa de subastas y en los ajustes de valor del tooltip. Lista OneWoW, Auctionator y TradeSkillMaster, y cada fila muestra si esa fuente está instalada. Una que no está instalada se queda en la lista y no se puede seleccionar. Pasa el mouse para ver por qué.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "El panel de precios de la casa de subastas se desplaza cuando la fuente es más grande. Escanear la casa de subastas es tan ancho como su etiqueta. Último escaneo, siguiente escaneo, subastas y precios usan el color de texto normal, y Siguiente escaneo muestra una marca de mouse porque al hacer clic inicia un escaneo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "Las entradas de oro de reparaciones, correo, vendedores y las demás fuentes rastreadas siguen tu idioma, incluidas las ya guardadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker y las tarjetas de AFK y Esc cuentan ahora el correo leído que sigue en tu bandeja de entrada, omiten el correo caducado y muestran cuando lo has recogido todo. Los detalles del correo se ajustan y listan cada mensaje cargado, no solo los primeros 20.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "Los mensajes de guardar y restaurar barras de acción siguen tu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "Los ajustes de AltTracker pueden mantener arriba de las listas de personajes el personaje que estás jugando. Fijar el personaje actual está activado por defecto, después de los favoritos. Desactívalo para ordenar solo por la columna que elijas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Esos ajustes listan cada base de datos guardada en dos columnas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Los avisos de tiempo de subasta, la marca de XP desactivada y los iconos de reserva de mazmorra vuelven a mostrarse.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker ya no abre Icon Designer desde nombres de personaje, filas de clase, monedas, profesiones, concentracion o el tiempo de reutilizacion del escaneo de subastas. Esas filas conservan los iconos del juego.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Las ventanas, listas y ajustes de Catalog usan el diseño compartido de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "La búsqueda de Catalog encuentra entradas en la ventana de Catalog. La búsqueda del hub también encuentra objetos, PNJ, misiones, recetas y coleccionables de Catalog.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Las listas de Catalog usan las filas compartidas. Búsqueda de objetos y la mayoría de las listas tienen dos líneas. Las misiones tienen tres.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Las tarjetas, listas y entradas de diario de Catalog pueden usar arte de Icon Designer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "Las filas de misión usan el estado más fuerte como icono: completada para tu banda guerrera, completada en este personaje, activa en este personaje, completada en un alt rastreado, activa en un alt rastreado, o sin empezar. Una marca roja significa que también aplica otro estado. Pasa el mouse por el icono para ver cuál. La estrella de favorito está en el centro del lado derecho.",
    ["WHATS_NEW_C_CAT_007"] = "Los ajustes del Catalogo ya no ofrecen Icon Designer para favoritos, etiquetas de coleccion o iconos de estado de mision. Esas marcas conservan su arte original.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "El almacenamiento del banco de la banda guerrera lee ahora cada pestaña de la banda guerrera. Abre el banco de la banda guerrera una vez para que Explorer pueda mostrar los objetos de cada pestaña.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Las vistas Bolsa y Pestaña de Explorer mantienen cada ranura dentro de su sección de bolsa o pestaña, y muestran cada pestaña guardada de la banda guerrera más la bolsa de componentes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer y Bank Explorer usan la misma lista. El banco de la banda guerrera y el banco de hermandad se quedan arriba, luego el personaje actual, luego los alts. Abre un personaje para elegir Bolsas, Banco o el banco de hermandad de ese personaje.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Desactivar Borde de calidad en Explorer quita los bordes al momento.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Las ranuras vacías de Explorer usan el mismo relleno oscuro que las ranuras del banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "El botón de Explorer dice Cambiar a Explorer, o Cambiar a Bolsas / Cambiar al banco mientras Explorer está abierto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Espaciado vertical de categorías también cambia el hueco en la vista de categorías compactas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "Superposiciones de objetos, Borde de calidad y Mostrar huecos vacíos tienen un interruptor de Explorer. Inutilizable, atenuar basura, superposición de basura y las demás opciones de Todo también actualizan Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Los ajustes que aplican a cada ventana muestran Todo encima del interruptor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "Historial de búsqueda puede guardar hasta 50 búsquedas. El valor predeterminado sigue siendo 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bolsas, Banco y Explorer usan los mismos paneles redondeados de OneWoW que el resto de la suite. Los grupos de categorías, la búsqueda y las barras de bolsas y banco ya no dibujan recuadros cuadrados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "Los ajustes de barras tienen un interruptor de Explorer junto a Bolsas y Banco para la barra de búsqueda, la barra de encabezado y el filtro de expansión. Mostrar lista de Explorer oculta la lista de personajes de la izquierda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Los interruptores de barras de bolsas, banco y Explorer actualizan la ventana abierta de la misma forma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Las ranuras de bolsas y banco usan un relleno más oscuro y un borde más grueso. Explorer ya no ilumina cada ranura con el brillo de objeto nuevo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Las ranuras de Explorer ya no usan el marco azul de ranura de bolsa de Blizzard. Las ranuras vacías son la misma ranura oscura de OneWoW que el resto de Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer muestra las mismas superposiciones, bordes de calidad, atenuado de basura y lavado de inutilizable que las bolsas y bancos en vivo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Los ajustes de Bags dan a los interruptores de Bolsas y Banco su propio espacio de fila, así que las etiquetas y los interruptores ya no se solapan.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Mover objetos en el banco actualiza la ventana del banco igual que se actualizan las bolsas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Hacer clic en una pestaña del banco y luego cambiar a Categoría o Lista ya no deja en pantalla las secciones de la otra pestaña.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Los objetos de Explorer se quedan dentro de la ventana de Bolsas o Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "Los ajustes de visualización se dividen en Visualización de objetos y Ubicación de categorías. Las etiquetas se alinean a la izquierda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "El banco de hermandad vuelve a mostrar el menú de vista, la búsqueda, el botón de categoría, los iconos de pestaña, el oro y los controles de depósito.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Los ajustes de Bags agrupan las opciones compartidas. Superposiciones y Borde de calidad tienen cada uno un interruptor de Bolsas y un interruptor de Banco. Desactivar las superposiciones deja los bordes de calidad en su sitio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Banco, banco de la banda guerrera y banco de hermandad se abren en vista de pestaña, así que los objetos se quedan en sus ranuras y puedes dejar huecos. La vista de lista sigue ordenando. Hueco entre categorías compactas aplica a bolsas y bancos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Cerrar automáticamente al salir cierra las bolsas y el banco cuando sales de un vendedor, el banco o el banco de hermandad.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "Las listas desplegables se abren lo bastante anchas para los nombres completos de los objetos, incluida Expansión.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bolsas y Banco comparten una misma visualización de inventario. El banco personal, el banco de la banda guerrera y el banco de hermandad se abren en la misma ventana de Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer abre las bolsas de un personaje guardado, o un banco personal, de la banda guerrera o de hermandad guardado, como vista de solo lectura de esas ventanas. Elige un personaje o hermandad en la lista lateral. /1wbags explore también lo abre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Los ajustes de Bags empiezan con Uso. Sustitución completa conserva las bolsas y bancos de OneWoW. Solo Explorer deja las bolsas en vivo a Blizzard u otro addon, y las teclas de bolsas, el botón del minimapa y /1wbags abren Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Visualización, barras, categorías y superposiciones van agrupadas. La vista de pestaña del banco se etiqueta Pestaña. El banco de hermandad tiene vista de categorías.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Con la barra de título oculta, abre Ajustes, Shopping List y Direct Deposit desde el menú junto al blasón en Bolsas, Banco y Banco de hermandad.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Bolsas, banco, banco de hermandad y el registro del banco de hermandad siguen la barra de título. Fina, normal y ninguna devuelven ese espacio a los objetos. Arrastra la barra de título para mover la ventana.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Categorías, ajustes, limpieza, Shopping List, Direct Deposit, guardar búsqueda y depositar objetos coincidentes usan los iconos nuevos.",
    ["WHATS_NEW_C_BAGS_035"] = "Las marcas de origen del gestor de categorias conservan sus puntos originales. Los iconos de grupo se siguen cambiando en el gestor. El clic derecho en una cabecera de grupo de la vista de bolsas ya no abre Icon Designer. Los iconos de pestana del banco siguen usando el selector de un solo icono.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail y Shopping List muestran los mismos Envíos. Crea o edita cualquier envío en cualquiera de las dos ventanas. Eliminar te avisa de que quita el envío de ambas, sin quitar objetos de Farmeo ni recuperar el correo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Elige Envío rápido (caja) para mandar varios objetos a un alt rastreado. Suelta objetos o introduce sus ID y define cada cantidad. Hasta completar reanuda envíos parciales. Hasta que lo detengas se repite en cada visita al buzón.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Los envíos rápidos nuevos esperan Actividad >> Procesar en el buzón del remitente. Desactiva Revisar antes de enviar para enviar automáticamente. Los pedidos de Farmeo existentes siguen enviándose automáticamente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Elige Envío avanzado (sobre) para roles, oro, horarios y reglas de búsqueda o una lista de objetos concretos. Ajustes avanzados convierte un envío rápido sin perder su remitente ni su progreso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "El buzón se reduce para mantener cada pestaña y botón en pantalla, también en dispositivos de mano y con escalas de interfaz mayores. Aún puedes arrastrarlo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "Los botones de la bandeja de entrada se ajustan cuando la ventana se estrecha. Usa Recoger por para el correo de subasta y otras categorías. Marca una carta para ver Recoger selección, Devolver y Eliminar. Cancelar aparece mientras se recoge.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Abre Ajustes de Mail desde el engranaje junto a Cerrar, o junto a las pestañas si ocultas la barra de título. Define allí la recogida automática de oro y objetos, o cambia al buzón de WoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Activa Modo seguro junto a Para para confirmar destinatarios desconocidos antes de enviar. Cancelar conserva tu borrador. Modo seguro empieza desactivado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail te impide enviarte correo a ti mismo. Actividad muestra el motivo cuando WoW rechaza un envío, en lugar de informar de un tiempo de espera.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "La barra Recoger de la bandeja de entrada agrupa Todo, Oro, Objetos y Recoger por, con el orden por caducidad a la derecha. Una bandeja de entrada vacía muestra un mensaje y filas atenuadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Redactar te da más espacio para escribir. Los adjuntos usan las mismas ranuras que Bags, y el botón Enviar muestra el franqueo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Pasar el mouse por un envío ya no provoca un error.",
    ["WHATS_NEW_C_MAIL_014"] = "Los ajustes de correo ya no abren Icon Designer para fuentes de direccion o marcas de actividad. Los iconos de envio se quedan. Los iconos de rol conservan solo el nombre del rol.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Abre Ajustes desde el engranaje junto a Cerrar. Si ocultas la barra de título, el engranaje se mueve junto a las pestañas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Atrás desde Ajustes vuelve a mostrar tus objetos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Favoritos, recuentos y controles de lista se alinean a la derecha. Compras y Farmeo usan el mismo resaltado de selección que las demás listas de OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "Las órdenes de fabricación de la barra lateral muestran el icono de Fabricar seguido del objeto que estás haciendo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Fabricar muestra las recetas junto a sus materiales, incluido cuánto tienes, cuánto necesitas y cuánto te falta. Las recetas conocidas aparecen primero. Las columnas se apilan en ventanas estrechas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "Tu banco personal cuenta ahora junto a tus bolsas y el banco de la banda guerrera aunque Buscar alts esté desactivado. Actívalo para incluir las bolsas y bancos de otros personajes y todos los bancos de hermandad rastreados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Bordes curvos más suaves muestran cuánto tienes de cada lista, orden de fabricación u objeto. Haz clic en un objeto de compras para ver dónde tienes copias.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "Los nombres de objetos de compras se alinean a la izquierda y se quedan en una línea. Los recuentos aparecen en cuanto abres la lista, debajo de los nombres más largos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Farmeo muestra su descripción encima de ambas columnas y agrupa los objetos por origen. Selecciona un objeto para ver ubicaciones y orígenes. Crear envío rellena el objeto y la cantidad para un envío rápido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Las cantidades y las acciones se quedan en las mismas columnas. El icono de Fabricar se atenúa cuando no hay receta. La estrella y la papelera coinciden con Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Pasa el mouse por un objeto de Compras o Farmeo para ver atajos bajo su tooltip. Farmeo explica cómo se agrupan por origen los objetos de todo OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Haz clic derecho en una lista y elige Icono de lista para cambiarlo. Elige Sin icono para quitarlo.",
    ["WHATS_NEW_C_SL_014"] = "Las listas de compra conservan un icono de lista. Los iconos de recordatorio y finalizacion ya no estan. Los grupos de farmeo siguen teniendo un icono de grupo.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "En Oro, elige la regla de cuenta o una anulación del personaje, define la cantidad a conservar y elige depósito, retirada o ambas. Una vista previa muestra lo que ocurrirá en el banco y te avisa si no hay ninguna seleccionada.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Objetos separa los objetos y componentes ligados a la banda guerrera, los objetos a conservar y la lista de depósito. Depositar objetos ahora solo mueve los objetos listados.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit ya no ofrece Icon Designer en oro, tropa, guardar o filas de la lista de objetos. Los mensajes de deposito usan la marca de verificacion estandar, y las filas de objeto conservan el icono del objeto.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Edita, fija, elimina o marca como favorito un rastreador desde su fila. También puedes fijarlo desde la barra de herramientas de detalle. Elige Editar para cambiar su icono.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "Cada rastreador tiene líneas separadas para su título, los detalles de categoría y el progreso. Eliminar un rastreador pide confirmación.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "En Nuevo, las plantillas muestran iconos a todo color y crecen para caber sus descripciones.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Pasa el mouse por un rastreador fijado para ajustar su opacidad, bloquear el movimiento o el cambio de tamaño, u ocultar su barra de desplazamiento. Cada rastreador muestra la barra cuando hace falta, por defecto. La rueda del mouse sigue funcionando con la barra oculta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "Un rastreador fijado tiene el mismo botón de minimizar y la misma X que las demás ventanas fijadas. Haz doble clic o Mayús-clic en la barra de título para minimizarlo o restaurarlo. Minimizado, muestra solo la barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Un rastreador fijado pasa al frente cuando lo abres. Haz clic en una ventana fijada para ponerla delante del hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Editar en un rastreador incluye ahora Facción, profesión y evento del calendario. Esos ocultan las secciones que no coinciden en el rastreador fijado. Una sección puesta en Alianza u Horda lo muestra en su encabezado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Si nada de un rastreador fijado aplica a este personaje, el pin lo dice en lugar de quedarse en blanco.",
    ["WHATS_NEW_C_TR_010"] = "Crear lista personalizada ya no pide un icono. Pon el icono de la lista despues desde Editar lista.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes se reescribió y se optimizó. Funciona solo con Core, en Retail y Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notas, Jugadores, PNJ, Zonas, OneWay Pins, Objetos y Coleccionables ya no desplazan toda la página. La lista sigue desplazándose cuando tiene más entradas de las que caben.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Las siete pestañas de Notes alinean el panel de control, el cuadro de búsqueda, la lista y las barras de estado. Cuando los botones necesitan más espacio, abre Añadir para encontrarlos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "Los paneles del editor usan tu tema. Los colores de pin siguen apareciendo en las entradas de lista y en las notas flotantes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Busca encima de la lista de OneWay Pins para filtrar pines y packs. Si solo coinciden pines dentro de un pack, al abrir el pack se muestran esos pines. Mostrar packs desactivados está en el panel de control.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Ajustes en la pestaña OneWay Pins vuelve a abrirse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Ventana de zona fijada se queda en el panel de control de Zonas. Pasa el mouse para ver que muestra u oculta cada ventana flotante de zona. El mismo interruptor sigue en los ajustes de Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Desfijar una nota de subzona deja en pantalla la nota de zona padre y la lista de OneWay Pins.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Haz clic en Editar en una nota fijada o una nota de zona para editarla, o en la lista de pines para abrir OneWay Pins. Si la barra de título está oculta, elige Editar en el menú junto al blasón.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Pasa el mouse por una nota fijada o una nota de zona para ver su propio deslizador de opacidad, Bloquear movimiento, Bloquear tamaño y Ocultar barra de desplazamiento. El texto de la nota y la lista de tareas ocultan sus barras de desplazamiento por defecto. Aún puedes desplazar ambas con la rueda del mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "La lista de OneWay Pins tiene los mismos controles al pasar el mouse, en el color del diálogo de pines. Conserva sus propios ajustes y funciona sin una nota de zona.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "Con Acoplar a las notas de zona activado por defecto, la lista pasa al lado con más espacio mientras arrastras la nota. Arrastra la propia lista para separarla y guardar una posición aparte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Haz doble clic o Mayús-clic en la barra de título de OneWay Pins para minimizar o restaurar la lista. Sigue acoplada a la misma nota de zona cuando minimizas o restauras cualquiera de las dos ventanas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Mostrar notas de zona en la lista usa ahora el mismo interruptor que Ventana de zona fijada en Ajustes. Muestra u oculta todas las ventanas de zona sin cambiar qué notas fijaste.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Los iconos de lista brillan en el color de la nota o de la clase, o coinciden con la calidad del objeto cuando está disponible. El brillo ahora cabe en miembros de conjunto más pequeños en Coleccionables. Los iconos de bandera, brújula, pin, alerta y estrella vuelven a verse para PNJ y Zonas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Los iconos de bandera y brújula de nota usan las imágenes redondas doradas de reemplazo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "Los botones de contraer y abrir de una nota fijada coinciden con Cerrar: mismo tamaño, y siguen el tema en lugar de quedarse brillantes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Las notas fijadas, las notas de zona, la lista de OneWay Pins y los rastreadores fijados comparten el mismo botón de minimizar, la misma X y el mismo doble clic. Minimizada, cada ventana muestra solo la barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Eliminar en una nota usa la imagen de papelera. Fijar usa la imagen de pin, las propiedades de nota usan la imagen de ajustes, y la alerta usa la imagen de alerta. Crear punto de ruta en un PNJ usa la imagen de ruta. Restablecer, añadir y eliminar en una tarea usan esas imágenes. Gestionar categorías usa la imagen de gestionar, la ayuda usa la imagen de ayuda, y ordenar usa la imagen de ordenar.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins ahora lista solo los paquetes de Midnight. Classic hasta The War Within, y Other, ya no están incluidos. Importa una cadena de paquete si aún quieres esos pines. Los pines que guardaste no cambian.",
    ["WHATS_NEW_C_NOTES_021"] = "Los iconos de alerta de jugadores, PNJ, zonas y objetos conservan la imagen de alerta estandar. Icon Designer se queda en notas, jugadores, PNJ, zonas, sus categorias, listas y marcas.",
    ["WHATS_NEW_C_NOTES_022"] = "Las filas de lista y las filas de categoria usan la imagen del disenador para Icon Designer. Tras elegir un icono, esa fila sigue mostrando el icono elegido.",
    ["WHATS_NEW_C_NOTES_023"] = "Los objetos y los coleccionables conservan el icono del objeto o del coleccionable. Anadir objeto y Propiedades del objeto muestran ese icono y no abren Icon Designer.",

})
