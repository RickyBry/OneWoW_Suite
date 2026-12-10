local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local UI = ns.UI

function UI:CreateUITestTab(parent)
    local L = OneWoW.Locale:GetTable("OneWoW")
    local btn = OneWoW_GUI:CreateFitTextButton(parent, {
        text = L["UITEST_TITLE"],
        height = 28,
        onClick = function()
            OneWoW_GUI:ShowUITestPanel()
        end,
    })
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, -16)
    OneWoW_GUI:ShowUITestPanel()
    return parent
end
