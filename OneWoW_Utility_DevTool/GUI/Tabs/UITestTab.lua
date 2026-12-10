local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local UI = ns.UI

function UI:CreateUITestTab(parent)
    local L = OneWoW.Locale:GetTable("OneWoW")
    local tab = OneWoW_GUI:CreateLayoutFrame(parent)
    tab:SetAllPoints(parent)
    local btn = OneWoW_GUI:CreateFitTextButton(tab, {
        text = L["UITEST_TITLE"],
        height = 28,
        onClick = function()
            OneWoW_GUI:ShowUITestPanel()
        end,
    })
    local pad = OneWoW_GUI:GetSpacing("LG")
    btn:SetPoint("TOPLEFT", tab, "TOPLEFT", pad, -pad)
    return tab
end
