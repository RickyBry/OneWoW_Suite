local _, ns = ...

local UI = ns.UI

local OneWoW_GUI = OneWoW_GUI

function UI:CreateSettingsMainTab(parent)
    local L = ns.L

    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_SettingsScroll")

    local resetContainer = OneWoW_GUI:CreateFrame(content, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        shadow = true,
    })

    local resetTitle = OneWoW_GUI:CreateFS(resetContainer, 16)
    resetTitle:SetJustifyH("LEFT")
    resetTitle:SetWordWrap(true)
    resetTitle:SetText(L["RESET_UI_SECTION"])
    OneWoW_GUI:BindThemeColor(resetTitle, "text", "ACCENT_PRIMARY")

    local resetDesc = OneWoW_GUI:CreateFS(resetContainer, 12)
    resetDesc:SetJustifyH("LEFT")
    resetDesc:SetWordWrap(true)
    resetDesc:SetText(L["RESET_UI_DESC"])
    OneWoW_GUI:BindThemeColor(resetDesc, "text", "TEXT_SECONDARY")

    local resetBtn = OneWoW_GUI:CreateFitTextButton(resetContainer, {
        text = L["RESET_UI_BTN"],
        height = 28,
        onClick = function()
            UI:ResetUIToDefaults()
        end,
    })

    function resetContainer:Measure()
        local width = self:GetWidth() - 30
        if width < 80 then return 48 end
        resetBtn.text:SetWidth(0)
        resetBtn:SetFitText(L["RESET_UI_BTN"])
        if resetBtn:GetWidth() > width then
            resetBtn:SetWidth(width)
            resetBtn.text:SetWidth(width - resetBtn._paddingX)
            resetBtn.text:SetWordWrap(true)
            resetBtn.text:SetText(L["RESET_UI_BTN"])
            resetBtn:SetHeight(resetBtn.text:GetStringHeight() + 14)
        end
        local beside = width - resetBtn:GetWidth() - 16
        local inline = beside >= width / 2
        local textWidth = inline and beside or width
        resetTitle:SetWidth(textWidth)
        resetTitle:SetText(L["RESET_UI_SECTION"])
        resetTitle:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
        resetDesc:SetWidth(textWidth)
        resetDesc:SetText(L["RESET_UI_DESC"])
        resetDesc:SetPoint("TOPLEFT", resetTitle, "BOTTOMLEFT", 0, -6)
        local textHeight = resetTitle:GetStringHeight() + 6 + resetDesc:GetStringHeight()
        resetBtn:ClearAllPoints()
        if inline then
            resetBtn:SetPoint("RIGHT", self, "RIGHT", -15, 0)
            return math.max(textHeight, resetBtn:GetHeight()) + 28
        end
        resetBtn:SetPoint("TOPLEFT", resetDesc, "BOTTOMLEFT", 0, -10)
        return textHeight + 10 + resetBtn:GetHeight() + 28
    end

    UI:BuildSharedSettingsPanel(content, resetContainer)
end

local coreSettingsTabs = {
    { name = "settings",       displayName = function() return DISPLAY end, create = function(parent) UI:CreateSettingsMainTab(parent) end },
    { name = "rolesandalts",   displayName = function() return ns.L["ROLES_ALTS_SUBTAB"] end, create = function(parent) UI:CreateRolesAndAltsTab(parent) end },
    { name = "searchshortcuts", displayName = function() return ns.L["SEARCH_SHORTCUTS_SUBTAB"] end, create = function(parent) UI:CreateSearchShortcutsTab(parent) end },
    { name = "profiles",       displayName = function() return ns.L["PROFILES_SUBTAB"] end, create = function(parent) UI:CreateProfilesTab(parent) end },
    { name = "managefeatures", displayName = function() return ns.L["MANAGE_FEATURES_SUBTAB"] end, create = function(parent) UI:CreateManageFeaturesTab(parent) end },
}

local bugReportTab = {
    name = "bugreport",
    displayName = function() return ns.L["BUG_REPORT_SUBTAB"] end,
    create = function(parent) UI:CreateBugReportTab(parent) end,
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
    tinsert(tabs, bugReportTab)
    UI.settingsTabs = tabs
end

local CORE_NAV = {
    settings = true,
    rolesandalts = true,
    searchshortcuts = true,
    profiles = true,
    managefeatures = true,
    bugreport = true,
}

--- Settings page: catalog-style split. Left lists the pages. Right hosts the
--- selected page. Addon pages appear only when that addon registered one.
---@param parent Frame
function UI:BuildSettingsShell(parent)
    local OneWoW_GUI = OneWoW_GUI
    local panels = OneWoW_GUI:CreateSplitPanel(parent, { hideTitles = true })
    panels.leftStatusBar:Hide()
    panels.rightStatusBar:Hide()
    panels.listPanel:ClearAllPoints()
    panels.listPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    panels.listPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    panels.listPanel:SetWidth(math.floor(OneWoW_GUI.Constants.GUI.LEFT_PANEL_WIDTH * 0.75))
    panels.detailPanel:ClearAllPoints()
    panels.detailPanel:SetPoint("TOPLEFT", panels.listPanel, "TOPRIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
    panels.detailPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    panels.detailScrollFrame:Hide()

    local host = OneWoW_GUI:CreatePageHost(panels.detailPanel)

    local listChild = panels.listScrollChild
    local rows = {}
    local headers = {}
    local selectedName = nil
    local builtSig = ""

    local function Signature()
        local parts = {}
        for _, tab in ipairs(UI.settingsTabs or {}) do
            if not tab.disabled then
                parts[#parts + 1] = tab.name
            end
        end
        return table.concat(parts, "\0")
    end

    local function PaintRow(row, on)
        row:SetActive(on)
    end

    local layingNav = false

    local function LayoutNav()
        if layingNav then return end
        layingNav = true
        local y = -4
        local headerI = 0
        local function Header(text)
            headerI = headerI + 1
            local fs = headers[headerI]
            if not fs then
                fs = OneWoW_GUI:CreateFS(listChild, 12)
                fs:SetJustifyH("LEFT")
                OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
                headers[headerI] = fs
            end
            fs:Show()
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", listChild, "TOPLEFT", 8, y)
            fs:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", -8, y)
            fs:SetText(text)
            local headerH = fs:GetStringHeight() or 0
            if headerH < 14 then headerH = 16 end
            y = y - headerH - 6
        end
        local sawAddon = false
        local sawHelp = false
        local rowI = 0
        if UI.settingsTabs and #UI.settingsTabs > 0 then
            Header(ns.L["ADDON_TITLE"])
        end
        for _, tab in ipairs(UI.settingsTabs or {}) do
            if not tab.disabled then
                if tab.name == "bugreport" and not sawHelp then
                    sawHelp = true
                    Header(ns.L["BUG_REPORT_HELP_HEADER"])
                end
                if not CORE_NAV[tab.name] and not sawAddon then
                    sawAddon = true
                    Header(ADDONS)
                end
                rowI = rowI + 1
                local row = rows[rowI]
                if not row then
                    row = OneWoW_GUI:CreateListingRow(listChild, {
                        linesSize = 2,
                        linesText = 1,
                    })
                    row:SetScript("OnMouseDown", function(myself)
                        if parent.OnSelect then
                            parent:OnSelect(myself.tabName)
                        end
                    end)
                    rows[rowI] = row
                end
                local displayName = type(tab.displayName) == "function" and tab.displayName() or tab.displayName
                row.tabName = tab.name
                row.label:SetText(displayName or tab.name)
                row:Layout()
                local rowH = row:GetHeight()
                row:Show()
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", listChild, "TOPLEFT", 4, y)
                row:SetPoint("TOPRIGHT", listChild, "TOPRIGHT", -4, y)
                if tab.name == "bugreport" then
                    local r, g, b = OneWoW_GUI:GetThemeColor("BTN_DANGER_NORMAL")
                    row:SetFrameStyle({
                        background = { r, g, b },
                        hover = { r, g, b },
                        highlight = { r, g, b },
                    })
                    local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_FEATURES_DISABLED")
                    row:SetTitleColor(tr, tg, tb)
                else
                    row._titleRGB = nil
                    row:SetFrameStyle(nil)
                end
                PaintRow(row, row.tabName == selectedName)
                y = y - rowH - 4
            end
        end
        for i = rowI + 1, #rows do
            rows[i]:Hide()
        end
        for i = headerI + 1, #headers do
            headers[i]:Hide()
        end
        local h = math.abs(y) + 8
        if math.abs((listChild:GetHeight() or 0) - h) > 0.5 then
            listChild:SetHeight(h)
        end
        layingNav = false
    end

    function parent:Host()
        return host
    end

    function parent:RefreshNav()
        local sig = Signature()
        if sig ~= builtSig then
            builtSig = sig
            LayoutNav()
        else
            for _, row in ipairs(rows) do
                if row:IsShown() then
                    PaintRow(row, row.tabName == selectedName)
                end
            end
        end
    end

    function parent:SetSelected(name)
        selectedName = name
        self:RefreshNav()
    end

    listChild:HookScript("OnSizeChanged", function()
        if builtSig ~= "" then
            LayoutNav()
        end
    end)
    OneWoW_GUI:AddFontReflow(listChild, function()
        if builtSig ~= "" then
            LayoutNav()
        end
    end)
end
