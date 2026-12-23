local ADDON_NAME, ns = ...

ns.ModuleRegistry:Define(ADDON_NAME, {
    id             = "map_mini_tools",
    games       = { "retail", "forever" },
    title          = "MMSKIN_TITLE",
    category       = "INTERFACE",
    description    = "MMSKIN_DESC",
    version        = "1.0",
    author         = "Ricky",
    contact        = "ricky@onewow.net",
    link           = "https://www.onewow.net",
    preview        = false,
    defaultEnabled = false,

    toggles = {
        { id = "squareShape", games = { "retail", "forever" }, label = "MMSKIN_SQUARE",       description = "MMSKIN_SQUARE_DESC",       default = false, group = "MMSKIN_GROUP_SHAPE" },
        { id = "showBorder", games = { "retail", "forever" }, label = "MMSKIN_BORDER",       description = "MMSKIN_BORDER_DESC",       default = true,  group = "MMSKIN_GROUP_SHAPE" },
        { id = "classBorder", games = { "retail", "forever" }, label = "MMSKIN_CLASS_BORDER", description = "MMSKIN_CLASS_BORDER_DESC", default = false, group = "MMSKIN_GROUP_SHAPE" },
        { id = "unlockMinimap", games = { "retail", "forever" }, label = "MMSKIN_UNLOCK",       description = "MMSKIN_UNLOCK_DESC",       default = false, group = "MMSKIN_GROUP_SHAPE" },
        { id = "lockPosition", games = { "retail", "forever" }, label = "MMSKIN_LOCK_POS",     description = "MMSKIN_LOCK_POS_DESC",     default = false, group = "MMSKIN_GROUP_SHAPE" },
        { id = "rotateMinimap", games = { "retail", "forever" }, label = "MMSKIN_ROTATE",      description = "MMSKIN_ROTATE_DESC",       default = false, group = "MMSKIN_GROUP_SHAPE" },

        { id = "showZoneText", games = { "retail", "forever" }, label = "MMSKIN_ZONE_TEXT",    description = "MMSKIN_ZONE_TEXT_DESC",    default = true,  group = "MMSKIN_GROUP_INFO",   detailOnly = true },
        { id = "showClock", games = { "retail", "forever" }, label = "MMSKIN_CLOCK",        description = "MMSKIN_CLOCK_DESC",        default = true,  group = "MMSKIN_GROUP_INFO",   detailOnly = true },
        { id = "classClockColor", games = { "retail", "forever" }, label = "MMSKIN_CLASS_CLOCK_COLOR", description = "MMSKIN_CLASS_CLOCK_COLOR_DESC", default = false, group = "MMSKIN_GROUP_INFO", detailOnly = true },
        { id = "zoneClockInside", games = { "retail", "forever" }, label = "MMSKIN_ZONE_CLOCK_INSIDE", description = "MMSKIN_ZONE_CLOCK_INSIDE_DESC", default = false, group = "MMSKIN_GROUP_INFO", detailOnly = true },
        { id = "zoneClockDraggable", games = { "retail", "forever" }, label = "MMSKIN_ZONE_CLOCK_DRAG", description = "MMSKIN_ZONE_CLOCK_DRAG_DESC", default = false, group = "MMSKIN_GROUP_INFO", detailOnly = true },
        { id = "zoneClockAnchorMinimap", games = { "retail", "forever" }, label = "MMSKIN_ZONE_CLOCK_ANCHOR_MM", description = "MMSKIN_ZONE_CLOCK_ANCHOR_MM_DESC", default = false, group = "MMSKIN_GROUP_INFO", detailOnly = true },
        { id = "showSubzone", games = { "retail", "forever" }, label = "MMSKIN_SUBZONE", description = "MMSKIN_SUBZONE_DESC", default = false, group = "MMSKIN_GROUP_INFO" },
        { id = "showPerf", games = { "retail", "forever" }, label = "MMSKIN_PERF", description = "MMSKIN_PERF_DESC", default = false, group = "MMSKIN_GROUP_INFO" },

        { id = "mouseWheelZoom", games = { "retail", "forever" }, label = "MMSKIN_WHEEL_ZOOM",   description = "MMSKIN_WHEEL_ZOOM_DESC",   default = true,  group = "MMSKIN_GROUP_ZOOM" },
        { id = "autoZoomOut", games = { "retail", "forever" }, label = "MMSKIN_AUTO_ZOOM",    description = "MMSKIN_AUTO_ZOOM_DESC",    default = true,  group = "MMSKIN_GROUP_ZOOM",   detailOnly = true },

        { id = "clickActions", games = { "retail", "forever" }, label = "MMSKIN_CLICK_ACTIONS", description = "MMSKIN_CLICK_ACTIONS_DESC", default = true, group = "MMSKIN_GROUP_CLICKS", detailOnly = true },
        { id = "clickMicroMenu", games = { "retail", "forever" }, label = "MMSKIN_CLICK_MICRO", description = "MMSKIN_CLICK_MICRO_DESC", default = false, group = "MMSKIN_GROUP_CLICKS" },

        { id = "showMail", games = { "retail", "forever" }, label = "MMSKIN_MAIL",       description = "MMSKIN_MAIL_DESC",         default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "showCraftingOrder", games = { "retail" }, label = "MMSKIN_CRAFTING",   description = "MMSKIN_CRAFTING_DESC",     default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "showDifficulty", games = { "retail", "forever" }, label = "MMSKIN_DIFFICULTY",  description = "MMSKIN_DIFFICULTY_DESC",   default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "showTracking", games = { "retail", "forever" }, label = "MMSKIN_TRACKING",    description = "MMSKIN_TRACKING_DESC",     default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "showMissions", games = { "retail" }, label = "MMSKIN_MISSIONS",    description = "MMSKIN_MISSIONS_DESC",     default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "showGameTime", games = { "retail", "forever" }, label = "MMSKIN_GAMETIME",    description = "MMSKIN_GAMETIME_DESC",     default = true,  group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "hoverBlizzard", games = { "retail", "forever" }, label = "MMSKIN_HOVER_BLIZZ", description = "MMSKIN_HOVER_BLIZZ_DESC", default = false, group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "difficultyText", games = { "retail", "forever" }, label = "MMSKIN_DIFF_TEXT", description = "MMSKIN_DIFF_TEXT_DESC", default = false, group = "MMSKIN_GROUP_ELEMENTS" },
        { id = "vaultButton", games = { "retail" }, label = "MMSKIN_VAULT", description = "MMSKIN_VAULT_DESC", default = false, group = "MMSKIN_GROUP_ELEMENTS" },

        { id = "hideBlizzardExpansionWhenPlumber", games = { "retail", "forever" }, label = "MMSKIN_PLUMBER_HIDE_BLIZZARD", description = "MMSKIN_PLUMBER_HIDE_BLIZZARD_DESC", default = true, group = "MMSKIN_GROUP_COMPAT", detailOnly = true },

        { id = "hideAddonIcons", games = { "retail", "forever" }, label = "MMSKIN_HIDE_ADDONS",  description = "MMSKIN_HIDE_ADDONS_DESC",  default = false, group = "MMSKIN_GROUP_EXTRAS" },
        { id = "hideWorldMapButton", games = { "retail", "forever" }, label = "MMSKIN_HIDE_WM_BTN", description = "MMSKIN_HIDE_WM_BTN_DESC", default = false, group = "MMSKIN_GROUP_ZOOM", detailOnly = true },
        { id = "combatFade", games = { "retail", "forever" }, label = "MMSKIN_COMBAT_FADE",  description = "MMSKIN_COMBAT_FADE_DESC",  default = false, group = "MMSKIN_GROUP_EXTRAS", detailOnly = true },
        { id = "petBattleHide", games = { "retail", "forever" }, label = "MMSKIN_PET_HIDE",     description = "MMSKIN_PET_HIDE_DESC",     default = true,  group = "MMSKIN_GROUP_EXTRAS" },
        { id = "hideMounted", games = { "retail", "forever" }, label = "MMSKIN_HIDE_MOUNTED", description = "MMSKIN_HIDE_MOUNTED_DESC", default = false, group = "MMSKIN_GROUP_EXTRAS" },
        { id = "hideHousing", games = { "retail" }, label = "MMSKIN_HIDE_HOUSING", description = "MMSKIN_HIDE_HOUSING_DESC", default = false, group = "MMSKIN_GROUP_EXTRAS" },
    },
})
