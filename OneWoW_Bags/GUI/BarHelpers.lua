local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local pairs = pairs
local string_format = string.format

ns.BarHelpers = {}
local BH = ns.BarHelpers

---@return Frame
function BH:CreateBarFrame(parent, frameName, barHeight)
    local frame = CreateFrame("Frame", frameName, parent, "BackdropTemplate")
    frame:SetHeight(barHeight)
    frame:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    frame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    frame:SetBackdrop(OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(frame, "bg", "BG_TERTIARY")
    OneWoW_GUI:BindThemeColor(frame, "border", "BORDER_SUBTLE")
    return frame
end

function BH:CreateGoldDisplay(bar, anchorTo)
    local goldText = OneWoW_GUI:CreateFS(bar, 11)
    goldText:SetPoint("RIGHT", anchorTo, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    OneWoW_GUI:BindThemeColor(goldText, "text", "TEXT_PRIMARY")
    bar.goldText = goldText

    local freeSlots = OneWoW_GUI:CreateFS(bar, 11)
    freeSlots:SetPoint("RIGHT", goldText, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    OneWoW_GUI:BindThemeColor(freeSlots, "text", "TEXT_SECONDARY")
    bar.freeSlots = freeSlots
end

--- Width of the All Items slot plus the gap before the next bag or tab.
function BH:AllItemsStride()
    return 30
end

--- Brand-icon button for the combined view of one container.
--- The label is the tooltip (ns.L.ALL_ITEMS). Scopes stay on the caller.
function BH:CreateAllItemsButton(parent, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(26, 26)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    btn.icon = icon
    btn.Icon = icon
    btn._skinnedIcon = icon
    OneWoW_GUI:SkinIconFrame(btn, { preset = "clean" })
    BH:ApplyAllItemsIcon(btn)

    btn:SetScript("OnClick", onClick)
    btn:SetScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, "ANCHOR_TOP")
        GameTooltip:SetText(ns.L["ALL_ITEMS"], 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return btn
end

function BH:ApplyAllItemsIcon(btn)
    if not btn or not btn.icon then return end
    local theme = OneWoW_GUI:GetSetting("minimap.theme") or "horde"
    btn.icon:SetTexture(OneWoW_GUI:GetBrandIcon(theme))
end

function BH:UpdateAllItemsHighlight(btn, selected)
    if not btn or not btn._skinBorder then return end
    if selected then
        btn._skinBorder:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
    else
        btn._skinBorder:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    end
end

function BH:RecycleTabButtons(buttons)
    for _, btn in pairs(buttons) do
        btn:Hide()
        btn:ClearAllPoints()
        btn:SetParent(UIParent)
    end
end

function BH:UpdateTabHighlights(buttons, selectedTab)
    local masque = ns.Masque
    local masqueActive = masque and masque:IsActive()
    for id, btn in pairs(buttons) do
        local isSelected = selectedTab ~= nil and selectedTab == id
        if masqueActive then
            masque:UpdateBagBarSelection(btn, isSelected)
        elseif btn._skinBorder then
            if isSelected then
                btn._skinBorder:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            else
                btn._skinBorder:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
            end
        end
    end
end

function BH:UpdateFreeSlots(bar, free, total)
    if not bar or not bar.freeSlots then return end
    bar.freeSlots:SetText(string_format("%d/%d", free, total))
end

function BH:ResetBar(bar)
    if bar then
        bar:Hide()
        bar:SetParent(UIParent)
    end
end
