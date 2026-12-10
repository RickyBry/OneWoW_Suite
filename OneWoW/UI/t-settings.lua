local _, ns = ...

local UI = ns.UI

local OneWoW_GUI = OneWoW_GUI

function UI:CreateSettingsMainTab(parent)
    local L = ns.L or {}

    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_SettingsScroll")
    content:SetHeight(800)

    local yOffset = -10
    UI:BuildSharedSettingsPanel(content, yOffset)

    local resetContainer = OneWoW_GUI:CreateFrame(content, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        shadow = true,
    })

    local resetTitle = OneWoW_GUI:CreateFS(resetContainer, 16)
    resetTitle:SetText(L["RESET_UI_SECTION"])
    OneWoW_GUI:BindThemeColor(resetTitle, "text", "ACCENT_PRIMARY")

    local resetDesc = OneWoW_GUI:CreateFS(resetContainer, 12)
    resetDesc:SetJustifyH("LEFT")
    resetDesc:SetWordWrap(true)
    resetDesc:SetText(L["RESET_UI_DESC"])
    OneWoW_GUI:BindThemeColor(resetDesc, "text", "TEXT_SECONDARY")

    local resetBtn = OneWoW_GUI:CreateFitTextButton(resetContainer, { text = L["RESET_UI_BTN"], height = 28 })
    resetBtn:SetScript("OnClick", function()
        UI:ResetUIToDefaults()
    end)

    function resetContainer:Measure()
        local y = -14
        local function line(fs, wrap)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", resetContainer, "TOPLEFT", 15, y)
            if wrap then
                local width = (resetContainer:GetWidth() or 0) - 30
                if width < 40 then width = 180 end
                fs:SetWidth(width)
                local text = fs:GetText()
                if text then fs:SetText(text) end
            end
            local h = fs:GetStringHeight() or 0
            if h < 1 then
                local _, size = fs:GetFont()
                h = (size or 12) + 2
            end
            y = y - h - 8
        end
        line(resetTitle, true)
        line(resetDesc, true)
        resetBtn:ClearAllPoints()
        resetBtn:SetPoint("TOPLEFT", resetContainer, "TOPLEFT", 15, y)
        y = y - (resetBtn:GetHeight() or 28) - 14
        return math.abs(y)
    end

    resetContainer._span = "half"
    local cards = content._displayCards
    if cards then
        cards[#cards + 1] = resetContainer
    end
    if content._displayRelayout then
        content._displayRelayout()
    end
end

local coreSettingsTabs = {
    { name = "settings",       displayName = function() return DISPLAY end, create = function(parent) UI:CreateSettingsMainTab(parent) end },
    { name = "rolesandalts",   displayName = function() return ns.L["ROLES_ALTS_SUBTAB"] end, create = function(parent) UI:CreateRolesAndAltsTab(parent) end },
    { name = "searchshortcuts", displayName = function() return ns.L["SEARCH_SHORTCUTS_SUBTAB"] end, create = function(parent) UI:CreateSearchShortcutsTab(parent) end },
    { name = "profiles",       displayName = function() return ns.L["PROFILES_SUBTAB"] end, create = function(parent) UI:CreateProfilesTab(parent) end },
    { name = "managefeatures", displayName = function() return ns.L["MANAGE_FEATURES_SUBTAB"] end, create = function(parent) UI:CreateManageFeaturesTab(parent) end },
}

function UI:BuildSettingsTabs()
    local tabs = {}
    for _, tab in ipairs(coreSettingsTabs) do
        tinsert(tabs, tab)
    end
    local addonPanels = ns.ModuleRegistry:GetSettingsPanels()
    for _, panel in ipairs(addonPanels) do
        local capturedCreate = panel.create
        tinsert(tabs, {
            name        = panel.name,
            displayName = panel.displayName,
            create      = capturedCreate,
        })
    end
    UI.settingsTabs = tabs
end
