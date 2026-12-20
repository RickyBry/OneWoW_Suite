-- ============================================================================
-- Icon Designer launcher for Blizzard's icon selector popups
-- ============================================================================
-- The shared dialog edits only the preview. Blizzard owns the stock selector,
-- name validation and the final save, including on the Bags bank menu clone.
-- ============================================================================

local ADDON_NAME, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI
local launchers = {}
local hooked, pending

local function IsFileID(value)
    return type(value) == "number" and value > 0 and value % 1 == 0
end

local function PopupTarget(popup)
    if popup == GuildBankPopupFrame then
        return GetCurrentGuildBankTab()
    elseif popup == MacroPopupFrame then
        local macros = popup:GetMacroFrame()
        return macros:GetSelectedIndex(), macros.macroBase
    elseif popup.selectedTabData then
        return popup.selectedTabData, popup.selectedTabData.ID
    elseif popup.outfitData then
        return popup.outfitData, popup.outfitData.outfitID
    end
    return popup.setID
end

local function CanPick(popup)
    return M.active and launchers[popup]:IsVisible() and not OneWoW.Restriction.IsProtectedActionBlocked()
end

local function OpenDesigner(popup)
    if not CanPick(popup) then return end
    local preview = popup.BorderBox.SelectedIconArea.SelectedIconButton
    local current = preview:GetIconTexture()
    local target, id = PopupTarget(popup)
    local mode = popup.mode
    local request = { popup = popup }
    pending = request

    OneWoW_GUI:ShowIconPickerDialog({
        fileIDOnly = true,
        currentFileID = IsFileID(current) and current or nil,
        onAccept = function(fileID)
            if pending ~= request then return end
            pending = nil
            if not IsFileID(fileID) or not CanPick(popup) then return end
            -- Tabs can switch and stock selections can change without closing.
            local nextTarget, nextID = PopupTarget(popup)
            if mode ~= popup.mode or target ~= nextTarget or id ~= nextID then return end
            if preview:GetIconTexture() ~= current then return end
            preview:SetIconTexture(fileID)
            popup:ReevaluateSelectedIcon()
        end,
    })
end

local function ShowLauncher(popup)
    if not M.active or not popup or not popup:IsVisible() then return end
    local button = launchers[popup]
    if not button then
        local box = popup.BorderBox
        button = OneWoW_GUI:CreateFitTextButton(box, {
            text = L["ICON_DESIGNER"],
            height = box.OkayButton:GetHeight(),
            onClick = function() OpenDesigner(popup) end,
        })
        button:SetPoint("TOPRIGHT", box.OkayButton, "TOPLEFT", -8, 0)
        button:HookScript("OnHide", function()
            if pending and pending.popup == popup then pending = nil end
        end)
        OneWoW_GUI:RegisterFontRoot(button)
        launchers[popup] = button
    end
    button:Show()
end

function M:OnDisable()
    M.active, pending = false, nil
    for _, button in pairs(launchers) do button:Hide() end
end

function M:OnEnable()
    if LRPMediaIconBrowserAPI or C_AddOns.IsAddOnLoaded("IconBrowser") then return end
    M.active = true
    if not hooked then
        hooked = true
        -- All five popup types call this mixin, including lazily created bank menus.
        hooksecurefunc(IconSelectorPopupFrameTemplateMixin, "OnShow", ShowLauncher)
        OneWoW:RegisterAddonLoadedWatcher("IconBrowser", function() M:OnDisable() end)
        OneWoW.Locale:OnApply(function()
            for _, button in pairs(launchers) do button:SetFitText(L["ICON_DESIGNER"]) end
        end)
    end

    -- A module can be enabled with a popup already open.
    ShowLauncher(MacroPopupFrame)
    ShowLauncher(GuildBankPopupFrame)
    ShowLauncher(GearManagerPopupFrame)
    ShowLauncher(BankFrame and BankFrame.BankPanel.TabSettingsMenu)
    ShowLauncher(OneWoW_BankTabSettingsMenu)
    ShowLauncher(TransmogFrame and TransmogFrame.OutfitPopup)
end
