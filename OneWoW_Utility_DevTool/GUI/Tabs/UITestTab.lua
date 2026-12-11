local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local UI = ns.UI

function UI:CreateUITestTab(parent)
    return OneWoW_GUI:CreateUITestBrowser(parent)
end
