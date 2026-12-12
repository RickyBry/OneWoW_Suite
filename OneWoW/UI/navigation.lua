local _, ns = ...

local UI = ns.UI

local OneWoW_GUI = OneWoW_GUI

function UI:OpenManageFeatures()
    UI:Show("settings")
    UI:SelectSubTab("settings", "managefeatures")
end

function UI:OpenSearchShortcuts()
    UI:Show("settings")
    UI:SelectSubTab("settings", "searchshortcuts")
end

--- Pointer text + accent link that opens Settings > Manage Features.
---@param parent Frame row container (sized/positioned by caller)
---@param opts table? { pointerKey?: string, center?: boolean }
function UI:CreateManageFeaturesLinkRow(parent, opts)
    opts = opts or {}
    local L = ns.L
    local pointerKey = opts.pointerKey or "HOME_MANAGE_POINTER"

    local manageText = OneWoW_GUI:CreateFS(parent, 12)
    manageText:SetText(L[pointerKey])
    OneWoW_GUI:BindThemeColor(manageText, "text", "TEXT_SECONDARY")

    local manageLink = OneWoW_GUI:CreateTextLink(parent, {
        text = L["HOME_MANAGE_LINK"],
        fontSize = 12,
        onClick = function()
            UI:OpenManageFeatures()
        end,
    })

    local gap = 6
    local textW = manageText:GetStringWidth() or 0
    local linkW = manageLink:GetWidth() or 0
    local totalW = textW + gap + linkW

    if opts.center then
        manageText:SetPoint("LEFT", parent, "CENTER", -totalW / 2, 0)
    else
        manageText:SetPoint("LEFT", parent, "LEFT", 0, 0)
    end
    manageLink:SetPoint("LEFT", manageText, "RIGHT", gap, 0)

    return manageText, manageLink
end
