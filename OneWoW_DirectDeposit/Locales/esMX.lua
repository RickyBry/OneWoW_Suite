local ADDON_NAME = ...

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(ADDON_NAME, "esMX", {

    ["CTX_OPEN_DD"] = "Abrir Direct Deposit",
    ["ADDON_TITLE"] = "Depósito Directo",
    ["ADDON_SUBTITLE"] = "Gestión Automática de Oro del Banco de la banda guerrera",


    ["TAB_GOLD"] = "Oro",

    ["DIRECT_DEPOSIT_TITLE"] = "Depósito Directo",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "Gestiona automáticamente el oro entre tu personaje y el Banco de la banda guerrera. Establece una cantidad objetivo para mantener en tu personaje, y el sistema depositará el exceso de oro o retirará cuando te falte. Perfecto para gestionar oro entre múltiples personajes.",
    ["DIRECT_DEPOSIT_ENABLE"] = "Activar el depósito directo para todos los personajes",
    ["GOLD_MANAGEMENT"] = "Gestión del oro",
    ["GOLD_TRANSFERS"] = "Transferencias automáticas",
    ["GOLD_ON_OPEN"] = "Al abrir el banco",
    ["GOLD_OFF"] = "El depósito directo está desactivado. El oro y los objetos de la lista no se transferirán automáticamente.",
    ["GOLD_NO_DIRECTION"] = "No se moverá oro. Elige depósito, retirada o ambas opciones.",
    ["GOLD_ZERO_WITHDRAW"] = "Un objetivo de 0 nunca activa una retirada. Introduce una cantidad mayor para retirar oro.",
    ["GOLD_DEPOSIT_ONLY"] = "Depositar el oro que supere %s. Nunca retirar.",
    ["GOLD_WITHDRAW_ONLY"] = "Retirar el oro disponible hasta alcanzar %s. Nunca depositar.",
    ["GOLD_BOTH"] = "Mantener %s en este personaje. Depositar el exceso o retirar lo que falte si hay fondos disponibles.",
    ["ITEM_RULES_HELP"] = "Para automatizar esta lista, activa también el depósito directo en la pestaña Oro. Depositar objetos ahora solo mueve los objetos de la lista.",
    ["SWEEP_HELP"] = "Estas dos reglas funcionan incluso con el depósito directo desactivado. Omiten los objetos de las listas de conservación y depósito.",
    ["KEEP_IN_BAGS"] = "Conservar en las bolsas",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "Depositar o retirar oro automáticamente del Banco de la banda guerrera para mantener una cantidad objetivo en tu personaje cuando abras el banco.",

    ["ACCOUNT_SETTINGS"] = "Configuración de Cuenta",
    ["ACCOUNT_SETTINGS_DESC"] = "Esta configuración se aplica a todos los personajes de tu cuenta.",

    ["CHARACTER_SETTINGS"] = "Anulación Específica del Personaje",
    ["CHARACTER_SETTINGS_DESC"] = "Anula la configuración de la cuenta con configuración personalizada para este personaje específico. Útil para alts bancarios o personajes con necesidades especiales de gestión de oro.",

    ["USE_CHAR_SETTINGS"] = "Usar Configuración Específica del Personaje",
    ["USE_CHAR_SETTINGS_DESC"] = "Habilita esto para usar diferentes configuraciones para este personaje en lugar de la configuración de la cuenta.",

    ["TARGET_GOLD"] = "Cantidad a Mantener en el Personaje",
    ["TARGET_GOLD_DESC"] = "Ingresa la cantidad de oro (en piezas de oro) que deseas mantener en tu personaje. Déjalo en blanco para desactivar los movimientos automáticos hasta que indiques un valor. 0 = no mantener oro en el personaje.",
    ["GOLD"] = "oro",

    ["DEPOSIT_ENABLE"] = "Depositar Oro al Banco de la banda guerrera",
    ["DEPOSIT_ENABLE_DESC"] = "Cuando tengas más de la cantidad objetivo, deposita automáticamente el exceso a tu Banco de la banda guerrera.",

    ["WITHDRAW_ENABLE"] = "Retirar Oro del Banco de la banda guerrera",
    ["WITHDRAW_ENABLE_DESC"] = "Cuando tengas menos de la cantidad objetivo, retira automáticamente del Banco de la banda guerrera para alcanzar el objetivo.",

    ["ITEM_DEPOSIT"] = "Auto-Depósito de Objetos",
    ["ITEM_DEPOSIT_ENABLE"] = "Habilitar Auto-Depósito de Objetos",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "Deposita automáticamente objetos específicos a tu banco elegido al abrir el banco.",
    ["ITEM_DEPOSIT_LIST"] = "Lista de Objetos para Auto-Depósito",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "Ingresa el ID del objeto o shift-clic en un objeto para añadir:",
    ["ITEM_DEPOSIT_WARBAND"] = "Banda guerrera",
    ["ITEM_DEPOSIT_PERSONAL"] = "Personal",

    ["CLEAR"] = "Limpiar",


    ["MINIMAP_TOOLTIP_HINT"] = "Clic para alternar la configuración",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "Depositar Ahora",

    ["TAB_KEYBINDS"] = "Atajos de Teclado",

    ["KEYBIND_SECTION"] = "Atajos de Añadido Rápido",
    ["KEYBIND_DESC"] = "Pasa el cursor sobre cualquier objeto y presiona un atajo para añadirlo al instante a la lista de depósito. Asigna teclas en Menú del Juego > Asignación de Teclas > OneWoW Direct Deposit.",
    ["KEYBIND_ADD_PERSONAL"] = "Añadir Objeto Señalado - Banco Personal",
    ["KEYBIND_ADD_WARBAND"] = "Añadir Objeto Señalado - Banco de la banda guerrera",
    ["KEYBIND_ADD_GUILD"] = "Añadir Objeto Señalado - Banco de Hermandad",
    ["KEYBIND_NO_ITEM"] = "No se encontró ningún objeto - pasa primero el cursor sobre uno.",

    ["WARBOUND_SECTION"] = "Depósito Automático de la banda guerrera",
    ["WARBOUND_ENABLE"] = "Depositar Automáticamente Todos los Objetos de la banda guerrera",
    ["WARBOUND_ENABLE_DESC"] = "Al abrir cualquier banco, deposita automáticamente todos los objetos vinculados a la banda guerrera (vinculados a la cuenta) de tus bolsas en el Banco de la banda guerrera. Los objetos que ya estén en tu lista de depósito de arriba quedan excluidos.",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00Depositado automáticamente|r |cFFFFFFFF%d objeto(s) de la banda guerrera|r en el |cFF4A90E2Banco de la banda guerrera|r",

    ["REAGENT_ENABLE"] = "Depositar automáticamente todos los componentes",
    ["REAGENT_ENABLE_DESC"] = "Al abrir el Banco de la banda guerrera, deposita automáticamente los componentes de fabricación de tus bolsas en el Banco de la banda guerrera. Los objetos de tu lista de conservación, los que coinciden con tus palabras clave o los que ya están en tu lista de depósito permanecen en tus bolsas.",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00Depositado automáticamente|r |cFFFFFFFF%d componente(s)|r en el |cFF4A90E2Banco de la banda guerrera|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "Conservar por Palabra Clave",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "Los objetos que coincidan con esta expresión de palabra clave se conservan en tus bolsas y nunca se depositan automáticamente. Usa palabras clave como #potion, #flask, #elixir, #consumable, separadas por | para \"o\". Ejemplo: #potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "p. ej. #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "Conservar Objetos Específicos",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "Estos objetos siempre se conservan en tus bolsas, incluidos los objetos vinculados a la banda guerrera y los componentes. Arrastra un objeto aquí o introduce su ID de objeto.",

    ["TOOLTIP_SECTION"] = "Superposición de Información",
    ["TOOLTIP_ENABLE"] = "Mostrar Estado de Depósito en la Información",
    ["TOOLTIP_ENABLE_DESC"] = "Los objetos en cola para depósito mostrarán su banco de destino al final de su información.",
    ["TOOLTIP_LABEL"] = "Depositando:",
    ["TOOLTIP_PERSONAL"] = "Personal",
    ["TOOLTIP_WARBAND"] = "Banda guerrera",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "Alternar Ventana de Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "Depositar Objetos Ahora",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "Añadido Rápido: Banco Personal",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "Añadido Rápido: Banco de la banda guerrera",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "Añadido Rápido: Banco de Hermandad",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "Regla de exclusion de banda guerrera",
    ["MSG_FAILED_ADD_ITEM"] = "No se pudo anadir el objeto",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "El objeto ya esta excluido",
    ["MSG_ITEM_EXCLUDED"] = "Objeto excluido",
    ["MSG_INVALID_ITEM_OR_BANK"] = "ID de objeto o tipo de banco no valido",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "El objeto ya esta en la lista",
    ["MSG_ITEM_ADDED"] = "Objeto anadido",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22Depositado|r %s en |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2Retirado|r %s de |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800El deposito ya esta en curso. Usa /dddeposit pause para detener.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000No hay objetos en la lista de deposito.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000No hay ningun banco abierto.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00Iniciando deposito manual de %d pila(s)...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00Iniciando deposito de hermandad manual...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000No se pudo iniciar el deposito de hermandad (cola ocupada o banco cerrado).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00%d movimiento(s) de hermandad en cola...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22Depositado|r |cFFFFFFFF%dx %s|r en %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000No se puede depositar|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000Error al borrar - sin itemID|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000Objeto no encontrado en la lista: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00Deposito completado.|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFFSe depositaron %d tipo(s) de objeto|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000No se pudieron depositar %d tipo(s) de objeto|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800Deposito en pausa.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000Deposito detenido.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800Eliminado|r %s |cFFFFFFFFde|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00Movido|r %s |cFFFFFFFFde|r %s |cFFFFFFa|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00Anadido|r %s |cFFFFFFa|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800No hay deposito en curso.|r",
    ["CHAT_USAGE"] = "|cFFFF8800Uso: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})
