local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

ns.Constants = {
    GUI = OneWoW_GUI:RegisterGUIConstants({
        WINDOW_WIDTH = 600,
        WINDOW_HEIGHT = 500,
        MIN_WIDTH = 500,
        MIN_HEIGHT = 360,
        FIELD_WIDTH = 100,
        EXCLUDE_LIST_HEIGHT = 130,
        DEPOSIT_LIST_HEIGHT = 290,
    }),
}
