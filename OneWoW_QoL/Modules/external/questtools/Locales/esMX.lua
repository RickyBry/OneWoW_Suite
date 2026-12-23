local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — esMX (LatAm terms applied: presionar, mouse), pending native review.
OneWoW.Locale:Register(M._scope, "esMX", {

    ["QUESTTOOLS_TITLE"] = "Herramientas de misión",
    ["QUESTTOOLS_DESC"] = "Automatiza la aceptación de misiones, la entrega, el resaltado de recompensas y el diálogo. Con el mismo modificador, la ventana de diálogo elige primero una entrega completada, luego una misión disponible y después una única opción de diálogo que el cliente marca como la única elección. Las opciones de omitir dejan las misiones diarias, semanales, de nivel bajo y las que piden oro o una moneda. El seguimiento de zona limita la lista de seguimiento a la zona actual.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Aceptar misiones automáticamente",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Acepta automáticamente las misiones cuando aparece el diálogo de misión. Las opciones de omitir pueden dejar las misiones diarias, semanales, de nivel bajo o las que piden oro o una moneda. Automatización de misiones elige el modificador y si mantenerlo omite la auto-aceptación o es necesario primero.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Omitir misiones diarias",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "Cuando la aceptación automática está activa, no se aceptan misiones diarias.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Omitir misiones semanales",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "Cuando la aceptación automática está activa, no se aceptan misiones semanales.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Omitir misiones que cuestan oro o una moneda",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "Cuando la aceptación automática está activa, no se acepta una misión que pide oro o una moneda.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Omitir misiones de nivel bajo",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "Cuando la aceptación automática está activa, no se aceptan misiones de nivel bajo.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Seguir solo misiones de la zona actual",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Deja de seguir las misiones que no están en la zona actual y las sigue de nuevo cuando entras en esa zona. Clic derecho en una misión seguida para fijarla y que siga en seguimiento. Las misiones fijadas se guardan.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Mantener esta misión en seguimiento en todas las zonas.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Seguir esta misión solo mientras estás en su zona.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Entregar misiones automáticamente",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Completa y entrega misiones automáticamente cuando has cumplido todos los requisitos. Si hay varias recompensas disponibles, espera a que elijas.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Resaltar la mejor recompensa",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Muestra un icono de moneda de oro en el objeto de recompensa de misión con el mayor valor de venta al vendedor.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto-diálogo (líneas etiquetadas como misión)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Selecciona automáticamente las opciones de diálogo marcadas como etiquetadas de misión (QuestLabelPrepend), es decir, las mismas líneas que la interfaz muestra con la etiqueta de estilo misión. Si hay más de una válida, usa el texto visible de la línea para decidir. Automatización de misiones elige el modificador y si mantenerlo omite el auto-diálogo o es necesario primero. Requiere compatibilidad con C_GossipInfo y QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) en tu cliente.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Atajos de diálogo",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Mientras haya una ventana de diálogo o de misión abierta, las teclas 1-9 eligen la opción o misión correspondiente y la barra espaciadora acepta, continúa o completa la misión. Cada línea muestra su número. Las teclas se pueden cambiar en Asignación de teclas, en OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Automatización de misiones",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Exigir modificador para automatizar",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Si está activo, la auto-aceptación, la entrega y el diálogo de misión solo se ejecutan mientras mantienes el modificador. Si está inactivo, se ejecutan salvo que mantengas el modificador.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modificador",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "La tecla que comprueba Automatización de misiones. Mayús, Ctrl o Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Diálogo: nombre de API vs texto del botón de UI",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API orden %s nombre %s icono %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (botones de desplazamiento de GossipFrame):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (ninguno - ¿está abierto GossipFrame?)",

})
