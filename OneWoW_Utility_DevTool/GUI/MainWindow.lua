local ADDON_NAME, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local floor = math.floor
local max = math.max
local ipairs = ipairs
local pairs = pairs
local sort = sort
local tinsert = tinsert

local UI = {
    tabs = {},
    currentTabKey = nil,
    settingsUnloadCheckboxes = {},
}
ns.UI = UI

-- Texture, Sound, Font, and the other tabs still call this. Each of those
-- screens drops the call when it moves onto CreateFrame's own fill.
function UI:StyleContentPanel(panel)
    panel:SetBackdrop(BACKDROP_INNER_NO_INSETS)
    panel:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
    panel:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
end

function UI:PaintToolbarBarButton(btn, activeKey)
    if not btn or not btn.text or not activeKey then return end
    local active = btn[activeKey]
    local over = btn:IsMouseOver()
    if active then
        if over then
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_HOVER"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_FOCUS"))
            btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
        else
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_ACCENT"))
            btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
        end
    else
        if over then
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_HOVER"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER_HOVER"))
            btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
        else
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_NORMAL"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER"))
            btn.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        end
    end
end

function UI:BindToolbarBarButtonMouse(btn, activeKey)
    if not btn or not activeKey then return end
    btn:SetScript("OnEnter", function(myself)
        UI:PaintToolbarBarButton(myself, activeKey)
    end)
    btn:SetScript("OnLeave", function(myself)
        UI:PaintToolbarBarButton(myself, activeKey)
    end)
    btn:SetScript("OnMouseDown", function(myself)
        myself:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_PRESSED"))
    end)
    btn:SetScript("OnMouseUp", function(myself)
        UI:PaintToolbarBarButton(myself, activeKey)
    end)
end

-- Retired frames stay on a hidden sink. SetParent(nil) lets them keep painting.
local retireSink
local function RetireFrame(frame)
    if not frame then return end
    frame:Hide()
    frame:EnableMouse(false)
    frame:ClearAllPoints()
    OneWoW_GUI:UnbindThemeSubtree(frame)
    if not retireSink then
        retireSink = OneWoW_GUI:CreateLayoutFrame(UIParent)
        retireSink:Hide()
    end
    frame:SetParent(retireSink)
end

function UI:GetTabDefinitions()
    if self.tabDefinitions and self.orderedTabKeys then
        return self.tabDefinitions, self.orderedTabKeys
    end

    self.tabDefinitions = {
        frame = {
            key = "frame",
            order = 1,
            labelKey = "TAB_FRAME",
            create = function(parent) return self:CreateFrameInspectorTab(parent) end,
            teardown = function(tab)
                if ns.FrameInspectorTab == tab then
                    ns.FrameInspectorTab = nil
                end
            end,
        },
        events = {
            key = "events",
            order = 2,
            labelKey = "TAB_EVENTS",
            create = function(parent) return self:CreateEventMonitorTab(parent) end,
            teardown = function(tab)
                if tab and tab.Teardown then
                    tab:Teardown()
                elseif ns.EventMonitorTab == tab then
                    ns.EventMonitorTab = nil
                end
            end,
        },
        errors = {
            key = "errors",
            order = 3,
            labelKey = "TAB_ERRORS",
            create = function(parent) return self:CreateErrorsTab(parent) end,
            teardown = function(tab)
                if ns.LuaConsoleTab == tab then
                    ns.LuaConsoleTab = nil
                end
            end,
        },
        monitor = {
            key = "monitor",
            order = 4,
            labelKey = "TAB_MONITOR",
            create = function(parent) return self:CreateMonitorTab(parent) end,
            teardown = function(tab)
                if tab and tab.Teardown then
                    tab:Teardown()
                elseif ns.MonitorTabUI == tab then
                    ns.MonitorTabUI = nil
                end
            end,
        },
        globals = {
            key = "globals",
            order = 5,
            labelKey = "TAB_GLOBALS",
            create = function(parent) return self:CreateGlobalsBrowserTab(parent) end,
            teardown = function(tab)
                if tab and tab._filterTicker then
                    tab._filterTicker:Cancel()
                    tab._filterTicker = nil
                end
                if tab and tab.Teardown then
                    tab:Teardown()
                elseif ns.GlobalsBrowserTab == tab then
                    ns.GlobalsBrowserTab = nil
                end
            end,
        },
        textures = {
            key = "textures",
            order = 6,
            labelKey = "TAB_TEXTURES",
            create = function(parent) return self:CreateTextureTab(parent) end,
            teardown = function(tab)
                if tab and tab._filterTicker then
                    tab._filterTicker:Cancel()
                    tab._filterTicker = nil
                end
                if tab and tab.Teardown then
                    tab:Teardown()
                elseif ns.TextureBrowserTab == tab then
                    ns.TextureBrowserTab = nil
                end
            end,
        },
        fonts = {
            key = "fonts",
            order = 7,
            labelKey = "TAB_FONTS",
            create = function(parent) return self:CreateFontBrowserTab(parent) end,
            teardown = function(tab)
                if tab and tab._filterTicker then
                    tab._filterTicker:Cancel()
                    tab._filterTicker = nil
                end
            end,
        },
        sounds = {
            key = "sounds",
            order = 8,
            labelKey = "TAB_SOUNDS",
            create = function(parent) return self:CreateSoundBrowserTab(parent) end,
            teardown = function(tab)
                if tab and tab._filterTicker then
                    tab._filterTicker:Cancel()
                    tab._filterTicker = nil
                end
                if tab and tab.Teardown then
                    tab:Teardown()
                elseif ns.SoundBrowserTab == tab then
                    ns.SoundBrowserTab = nil
                end
            end,
        },
        colors = {
            key = "colors",
            order = 9,
            labelKey = "TAB_COLORS",
            create = function(parent) return self:CreateColorToolsTab(parent) end,
        },
        layout = {
            key = "layout",
            order = 10,
            labelKey = "TAB_LAYOUT",
            create = function(parent) return self:CreateLayoutTab(parent) end,
            teardown = function(tab)
                if ns.LayoutToolsTab == tab then
                    ns.LayoutToolsTab = nil
                end
            end,
        },
        editor = {
            key = "editor",
            order = 11,
            labelKey = "TAB_EDITOR",
            create = function(parent) return self:CreateEditorTab(parent) end,
            teardown = function(tab)
                if tab and tab.Teardown then
                    tab:Teardown()
                end
            end,
        },
        settings = {
            key = "settings",
            order = 12,
            labelKey = "TAB_SETTINGS",
            create = function(parent) return self:CreateSettingsTab(parent) end,
            alwaysEnabled = true,
        },
        uitest = {
            key = "uitest",
            order = 13,
            labelKey = "TAB_UITEST",
            create = function(parent) return self:CreateUITestTab(parent) end,
            alwaysEnabled = true,
        },
    }

    self.orderedTabKeys = {}
    for key in pairs(self.tabDefinitions) do
        tinsert(self.orderedTabKeys, key)
    end
    sort(self.orderedTabKeys, function(a, b)
        return self.tabDefinitions[a].order < self.tabDefinitions[b].order
    end)

    return self.tabDefinitions, self.orderedTabKeys
end

function UI:GetOrderedTabKeys()
    local _, orderedKeys = self:GetTabDefinitions()
    return orderedKeys
end

function UI:GetTabDefinition(tabKey)
    local definitions = self:GetTabDefinitions()
    return definitions[tabKey]
end

function UI:GetTabSettingsDefaults()
    local defaults = {}
    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        defaults[tabKey] = { enabled = true }
    end
    defaults.settings.enabled = true
    return defaults
end

function UI:GetUnloadOnDisable(tabKey)
    local g = ns.db.global
    if tabKey == "textures" then return g.deferTextureBrowserData == true end
    if tabKey == "sounds" then return g.deferSoundBrowserData == true end
    return false
end

function UI:UpdateUnloadCheckboxEnableState(tabKey)
    if tabKey ~= "textures" and tabKey ~= "sounds" then
        return
    end
    local cb = self.settingsUnloadCheckboxes and self.settingsUnloadCheckboxes[tabKey]
    if not cb then
        return
    end
    local parentOn = self:IsTabEnabled(tabKey)
    if parentOn then
        cb:Disable()
        if cb.label then
            cb.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    else
        cb:Enable()
        if cb.label then
            cb.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        end
    end
end

function UI:ApplyUnloadAssetSetting(tabKey, wantUnload)
    if tabKey ~= "textures" and tabKey ~= "sounds" then return end
    local g = ns.db.global
    local old = self:GetUnloadOnDisable(tabKey)
    wantUnload = wantUnload and true or false
    if tabKey == "textures" then
        g.deferTextureBrowserData = wantUnload
    elseif tabKey == "sounds" then
        g.deferSoundBrowserData = wantUnload
    end
    local cb = self.settingsUnloadCheckboxes and self.settingsUnloadCheckboxes[tabKey]
    if cb then
        cb:SetChecked(wantUnload)
        self:UpdateUnloadCheckboxEnableState(tabKey)
    end
    if wantUnload and not old then
        if tabKey == "textures" and ns.DevTool_WipeTextureAssetData then
            ns.DevTool_WipeTextureAssetData()
        elseif tabKey == "sounds" and ns.DevTool_WipeSoundAssetData then
            ns.DevTool_WipeSoundAssetData()
        end
    end
end

function UI:GetTabLabel(tabKey)
    local definition = self:GetTabDefinition(tabKey)
    if not definition then
        return tabKey
    end
    return OneWoW.Locale:GetOptional(ADDON_NAME, definition.labelKey) or tabKey
end

function UI:IsTabEnabled(tabKey)
    local definition = self:GetTabDefinition(tabKey)
    if not definition then
        return false
    end
    if definition.alwaysEnabled then
        return true
    end
    local dbTabs = ns.db.global.tabs
    local tabSettings = dbTabs[tabKey]
    if type(tabSettings) == "table" and tabSettings.enabled ~= nil then
        return tabSettings.enabled and true or false
    end
    return true
end

function UI:SetTabEnabled(tabKey, enabled)
    local definition = self:GetTabDefinition(tabKey)

    if not definition then
        return
    end

    local g = ns.db.global
    g.tabs[tabKey] = g.tabs[tabKey] or {}
    if definition.alwaysEnabled then
        g.tabs[tabKey].enabled = true
    else
        g.tabs[tabKey].enabled = enabled and true or false
    end
end

function UI:GetDefaultTabKey()
    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        if tabKey ~= "settings" and self:IsTabEnabled(tabKey) then
            return tabKey
        end
    end

    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        if self:IsTabEnabled(tabKey) then
            return tabKey
        end
    end

    return nil
end

function UI:CreateTabButton(tabKey)
    local button = OneWoW_GUI:CreateFitTextButton(self.tabRow, {
        text = self:GetTabLabel(tabKey),
        height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
        toggleable = true,
        onClick = function()
            UI:SelectTab(tabKey)
        end,
    })
    button.text:SetWordWrap(false)
    button.tabKey = tabKey
    button:SetActive(false)
    return button
end

function UI:EnsureTabBuilt(tabKey)
    local definition = self:GetTabDefinition(tabKey)
    if not definition or not self.mainFrame or not self.contentFrame then
        return nil
    end

    local tab = self.tabs[tabKey]
    if tab then
        if tab.button and tab.button.text then
            tab.button.text:SetText(self:GetTabLabel(tabKey))
        end
        return tab
    end

    local button = self:CreateTabButton(tabKey)
    local content = definition.create(self.contentFrame)
    -- A tab must not hand back the shared page. Hiding that frame hides every tab.
    if content and content ~= self.contentFrame then
        content:Hide()
    end

    tab = {
        key = tabKey,
        button = button,
        content = content,
    }
    self.tabs[tabKey] = tab
    return tab
end

function UI:DestroyTab(tabKey)
    local tab = self.tabs[tabKey]
    if not tab then
        return
    end

    local definition = self:GetTabDefinition(tabKey)
    if definition and definition.teardown and tab.content then
        definition.teardown(tab.content)
    end

    if tab.button then
        RetireFrame(tab.button)
    end

    if tab.content then
        RetireFrame(tab.content)
    end

    self.tabs[tabKey] = nil
    if self.currentTabKey == tabKey then
        self.currentTabKey = nil
    end
end

function UI:LayoutTabButtons()
    if not self.mainFrame then
        return
    end

    local visibleTabKeys = {}
    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        if self:IsTabEnabled(tabKey) then
            tinsert(visibleTabKeys, tabKey)
        end
    end

    self.visibleTabKeys = visibleTabKeys
    local count = #visibleTabKeys
    if count == 0 then
        return
    end

    -- Same pack as the hub favorite row. The row width is the window, because
    -- the tab row reports 0 until it has been shown.
    local inset = OneWoW_GUI:GetSpacing("SM")
    local rowWidth = self.mainFrame:GetWidth() - 2 - inset * 2
    local buttons = {}
    for _, tabKey in ipairs(visibleTabKeys) do
        local tab = self.tabs[tabKey]
        if tab and tab.button then
            tab.button.text:SetText(self:GetTabLabel(tabKey))
            buttons[#buttons + 1] = tab.button
        end
    end
    OneWoW_GUI:LayoutPackedButtons(self.tabRow, buttons, {
        width = rowWidth,
        mustFit = true,
    })
end

function UI:RefreshTabs(preferredTabKey)
    if not self.mainFrame or not self.contentFrame then
        return
    end

    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        if self:IsTabEnabled(tabKey) then
            self:EnsureTabBuilt(tabKey)
        else
            self:DestroyTab(tabKey)
        end
    end

    self:LayoutTabButtons()

    local targetTabKey = preferredTabKey
    if not targetTabKey or not self.tabs[targetTabKey] or not self:IsTabEnabled(targetTabKey) then
        if self.currentTabKey and self.tabs[self.currentTabKey] and self:IsTabEnabled(self.currentTabKey) then
            targetTabKey = self.currentTabKey
        else
            targetTabKey = self:GetDefaultTabKey()
        end
    end

    if targetTabKey then
        self:SelectTab(targetTabKey)
    end
end

function UI:Initialize()
    if self.mainFrame then return end

    local DU = ns.Constants.DEVTOOL_UI
    local defaultW = DU.MAIN_FRAME_DEFAULT_WIDTH
    local defaultH = DU.MAIN_FRAME_DEFAULT_HEIGHT
    local resizeCap = DU.MAIN_FRAME_RESIZE_CAP
    self.tabHeight = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT

    -- Same window as the hub: round surface, title bar with no fill, pages under the bar.
    local frame = OneWoW_GUI:CreateLayoutFrame(UIParent, {
        name = "OneWoW_Utility_DevToolFrame",
        width = defaultW,
        height = defaultH,
    })
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("MEDIUM")
    -- Explicit level so OneWoW_GUI AttachFilterMenu can place overlay below and menu above this frame (same strata).
    frame:SetFrameLevel(10)
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:SetClampedToScreen(true)
    frame:SetResizable(true)
    local maxW = math.floor(GetScreenWidth() * resizeCap)
    local maxH = math.floor(GetScreenHeight() * resizeCap)
    frame:SetResizeBounds(defaultW, defaultH, maxW, maxH)
    OneWoW_GUI:PaintRoundShadow(frame, 26, 12, 0.55)
    OneWoW_GUI:PaintRoundSurface(frame, 16, "BG_PRIMARY", 0.97)
    frame:Hide()

    local titleBar = OneWoW_GUI:CreateTitleBar(frame, {
        title = L["ADDON_TITLE"],
        showBrand = true,
        noFill = true,
        onClose = function() UI:Hide() end,
    })
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    titleBar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        frame:SetClampedToScreen(true)
    end)
    titleBar:Relayout()
    self.titleBar = titleBar

    local gap = OneWoW_GUI:GetSpacing("XS")
    local side = OneWoW_GUI:GetSpacing("SM")
    local pageLevel = frame:GetFrameLevel() + 5
    local tabRow = OneWoW_GUI:CreateLayoutFrame(frame)
    tabRow:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", side, -gap)
    tabRow:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", -side, -gap)
    tabRow:SetHeight(self.tabHeight)
    tabRow:SetFrameLevel(pageLevel)
    tabRow:HookScript("OnSizeChanged", function()
        UI:LayoutTabButtons()
    end)
    self.tabRow = tabRow

    local contentFrame = OneWoW_GUI:CreateLayoutFrame(frame)
    contentFrame:SetPoint("TOPLEFT", tabRow, "BOTTOMLEFT", 0, -gap)
    contentFrame:SetPoint("TOPRIGHT", tabRow, "BOTTOMRIGHT", 0, -gap)
    contentFrame:SetPoint("BOTTOM", frame, "BOTTOM", 0, OneWoW_GUI:GetSpacing("SM"))
    contentFrame:SetFrameLevel(pageLevel)

    OneWoW_GUI:CreateResizeGrip(frame, {
        onMouseDown = function()
            frame:SetClampedToScreen(false)
            frame:StartSizing("BOTTOMRIGHT")
        end,
        onMouseUp = function()
            frame:StopMovingOrSizing()
            frame:SetClampedToScreen(true)
        end,
    })

    tinsert(UISpecialFrames, "OneWoW_Utility_DevToolFrame")

    frame:HookScript("OnSizeChanged", function()
        UI:LayoutTabButtons()
    end)

    self.mainFrame = frame
    self.contentFrame = contentFrame
    self.tabs = {}

    local combatHide = OneWoW_GUI:CreateLayoutFrame(frame)
    combatHide:SetScript("OnEvent", function()
        if frame:IsShown() then
            UI:Hide()
        end
    end)
    combatHide:RegisterEvent("PLAYER_REGEN_DISABLED")
    self.combatHideFrame = combatHide

    if not OneWoW_GUI:RestoreWindowPosition(frame, ns.db.global.position) then
        frame:SetPoint("CENTER")
    end

    frame:SetScript("OnHide", function()
        OneWoW_GUI:SaveWindowPosition(frame, ns.db.global.position)
        if ns.FrameInspector then
            ns.FrameInspector:ClearHighlight()
        end
    end)

    self:RefreshTabs(self:GetDefaultTabKey())

    local function Relayout()
        if not UI.mainFrame then return end
        UI:LayoutTabButtons()
        local current = UI.currentTabKey and UI.tabs[UI.currentTabKey]
        if current and current.content and current.content.Reflow then
            current.content:Reflow()
        end
    end
    OneWoW_GUI:ApplyFontToFrame(frame)
    OneWoW_GUI:RegisterFontRoot(frame, Relayout)
    Relayout()
end

function UI:SelectTab(tabKey)
    if not tabKey or not self:IsTabEnabled(tabKey) or not self.tabs[tabKey] then
        tabKey = self:GetDefaultTabKey()
    end
    if not tabKey then
        return
    end

    self.currentTabKey = tabKey

    for key, tab in pairs(self.tabs) do
        if key == tabKey then
            tab.content:Show()
            if key == "events" and ns.EventMonitor then
                ns.EventMonitor:UpdateUI()
            elseif key == "sounds" and ns.UI.SoundTab_RefreshSoundCvarCheckboxes then
                ns.UI.SoundTab_RefreshSoundCvarCheckboxes()
            end
            tab.button:SetActive(true)
        else
            tab.content:Hide()
            tab.button:SetActive(false)
        end
    end
end

function UI:Show()
    self:Initialize()
    self.mainFrame:Show()
    self:LayoutTabButtons()
    if self.titleBar then
        self.titleBar:Relayout()
    end
    if self.currentTabKey and self:IsTabEnabled(self.currentTabKey) then
        self:SelectTab(self.currentTabKey)
    else
        self:SelectTab(self:GetDefaultTabKey())
    end
end

function UI:Hide()
    if ns.UI.SoundTab_GlobalStopPlayback then
        ns.UI.SoundTab_GlobalStopPlayback()
    end
    if self.mainFrame then
        self.mainFrame:Hide()
    end
end

function UI:FullReset()
    if self.mainFrame then
        local selectedTabKey = self.currentTabKey
        for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
            self:DestroyTab(tabKey)
        end
        if self.combatHideFrame then
            self.combatHideFrame:UnregisterAllEvents()
            self.combatHideFrame:SetScript("OnEvent", nil)
            RetireFrame(self.combatHideFrame)
            self.combatHideFrame = nil
        end
        OneWoW_GUI:UnregisterFontRoot(self.mainFrame)
        self.mainFrame:Hide()
        RetireFrame(self.mainFrame)
        self.mainFrame = nil
        self.contentFrame = nil
        self.tabs = {}
        self.settingsUnloadCheckboxes = {}
        self.currentTabKey = selectedTabKey
    end
end
