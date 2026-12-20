local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

ns.Constants = {
    GUI = OneWoW_GUI:RegisterGUIConstants({
        WINDOW_WIDTH  = 820,
        WINDOW_HEIGHT = 580,
        MIN_WIDTH     = 760,
        MIN_HEIGHT    = 400,
        SIDEBAR_WIDTH   = 300,
        ROW_HEIGHT      = 38,
        ROW_GAP         = 2,
        TAB_STRIP_HEIGHT = 24,
    }),
}
