local ADDON_NAME, ns = ...

local UI = ns.UI
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

local MainWindow = nil
local isInitialized = false
local currentModuleTab = "home"
local currentSubTab = nil
local navBackBtn = nil
local navForwardBtn = nil
local pendingLeaveSnapshot = nil
local pendingCoalesceLeave = nil
local pendingCoalesceArrive = nil
local coalesceQueued = false
local pinButtons = {}
local moduleContentFrames = {}
local row1Container = nil
local favoriteTabBar = nil
local contentArea = nil
local homePanel = nil
local settingsPanel = nil
local placeholderData = {}
local sectionNavDropdown = nil
local sectionNavText = nil
local sectionTabBar = nil
local partTabBar = nil
local subNavDropdown = nil
local subNavText = nil
local subNavChevron = nil
local favoriteStar = nil
local mainTitleBar = nil
local UpdateWindowTitle
local pinReorder = nil
local pinPool = {}              -- reuse favorite buttons across nav refreshes
local visibleFavorites = {}
-- Favorites changes the page picker, not the module that owns the open page.
local favoriteViewKey = nil
local FAVORITES_SECTION = "favorites"
local refreshingSubNav = false
local sectionModuleNames = {}  -- hub module names between home and settings (refresh detection)
local sectionLabels = {}       -- moduleName -> display text
local FRAME_NAME = "OneWoWMainWindow"

local function EnsureInUISpecialFrames(name)
    for _, v in ipairs(UISpecialFrames) do
        if v == name then return end
    end
    tinsert(UISpecialFrames, name)
end

hooksecurefunc("ToggleGameMenu", function()
    if MainWindow and MainWindow:IsShown() then
        UI:Hide()
        if GameMenuFrame and GameMenuFrame:IsShown() then
            HideUIPanel(GameMenuFrame)
        end
    end
end)

local function TabIsHidden(tabInfo)
    local hidden = tabInfo.hidden
    if type(hidden) == "function" then
        return hidden() and true or false
    end
    return hidden == true
end

local function GetSectionTabs(moduleName)
    if moduleName == "settings" then
        return UI.settingsTabs or {}
    end
    local mod = ns.ModuleRegistry:GetModule(moduleName)
    if not mod or not mod.tabs then
        return {}
    end
    local visible = {}
    for _, tabInfo in ipairs(mod.tabs) do
        if ns:RunsOn(tabInfo.games) and not TabIsHidden(tabInfo) then
            tinsert(visible, tabInfo)
        end
    end
    return visible
end

local function GetTabDisplayName(tabInfo)
    if not tabInfo then return "" end
    return type(tabInfo.displayName) == "function" and tabInfo.displayName() or (tabInfo.displayName or tabInfo.name or "")
end

local function FindSectionTab(moduleName, subTabName)
    for _, tabInfo in ipairs(GetSectionTabs(moduleName)) do
        if tabInfo.name == subTabName then
            return tabInfo
        end
    end
    return nil
end

-- One shared pin order for every hub section. Each entry is { module, tab }.
-- A pin whose addon is not loaded stays in the list and is not drawn.
local FAV_SEP = "\31"

-- Core settings pages. An absent name here is an addon settings page and
-- stays saved while that addon is unloaded. Names match t-settings.lua.
local CORE_SETTINGS_TABS = {
    settings = true,
    rolesandalts = true,
    searchshortcuts = true,
    profiles = true,
    managefeatures = true,
    bugreport = true,
}

local function GetFavoritesList()
    ns:MigrateSubTabFavorites()
    return ns.db.global.subTabFavorites
end

local function FavoriteKey(moduleName, subTabName)
    return moduleName .. FAV_SEP .. subTabName
end

local function ModuleDeclaresTab(moduleName, subTabName)
    local mod = ns.ModuleRegistry:GetModule(moduleName)
    if not mod or not mod.tabs then
        return false
    end
    for _, tabInfo in ipairs(mod.tabs) do
        if tabInfo.name == subTabName then
            return true
        end
    end
    return false
end

-- Drop tabs a loaded module no longer has. Keep pins for addons that are
-- not loaded so they return with that addon.
local function ShouldKeepFavorite(entry)
    local moduleName = entry.module
    local subTabName = entry.tab
    if moduleName == "settings" then
        if not UI.settingsTabs then
            return true
        end
        if FindSectionTab("settings", subTabName) then
            return true
        end
        if CORE_SETTINGS_TABS[subTabName] then
            return false
        end
        if ns.ModuleRegistry:IsRegistered(subTabName) then
            return false
        end
        return true
    end
    if not ns.ModuleRegistry:IsRegistered(moduleName) then
        return true
    end
    return ModuleDeclaresTab(moduleName, subTabName)
end

local function PruneFavorites()
    local list = GetFavoritesList()
    local seen = {}
    for i = #list, 1, -1 do
        local entry = list[i]
        local keep = type(entry) == "table"
            and type(entry.module) == "string"
            and type(entry.tab) == "string"
        if keep then
            local key = FavoriteKey(entry.module, entry.tab)
            if seen[key] or not ShouldKeepFavorite(entry) then
                keep = false
            else
                seen[key] = true
            end
        end
        if not keep then
            tremove(list, i)
        end
    end
end

local function IsFavorited(moduleName, subTabName)
    local key = FavoriteKey(moduleName, subTabName)
    for _, entry in ipairs(GetFavoritesList()) do
        if type(entry) == "table" and FavoriteKey(entry.module, entry.tab) == key then
            return true
        end
    end
    return false
end

local function SetFavorited(moduleName, subTabName, on)
    local list = GetFavoritesList()
    local key = FavoriteKey(moduleName, subTabName)
    for i, entry in ipairs(list) do
        if type(entry) == "table" and FavoriteKey(entry.module, entry.tab) == key then
            if not on then
                tremove(list, i)
            end
            return
        end
    end
    if on then
        tinsert(list, { module = moduleName, tab = subTabName })
    end
end

local function FavoriteIsVisible(entry)
    local info = FindSectionTab(entry.module, entry.tab)
    return info and not info.disabled
end

-- Reorder the pins on the row. Hidden entries stay in their saved slots.
local function MoveVisibleFavorite(fromVisible, toVisible)
    local list = GetFavoritesList()
    local slots = {}
    local shown = {}
    for i, entry in ipairs(list) do
        if FavoriteIsVisible(entry) then
            slots[#slots + 1] = i
            shown[#shown + 1] = entry
        end
    end
    local n = #shown
    if fromVisible < 1 or fromVisible > n or toVisible < 1 or toVisible > n or fromVisible == toVisible then
        return
    end
    local moved = tremove(shown, fromVisible)
    tinsert(shown, toVisible, moved)
    for index, slot in ipairs(slots) do
        list[slot] = shown[index]
    end
end

local function OpenFavorite(moduleName, subTabName)
    local info = FindSectionTab(moduleName, subTabName)
    if not info or info.disabled or not IsFavorited(moduleName, subTabName) then return end
    favoriteViewKey = FavoriteKey(moduleName, subTabName)
    if moduleName == currentModuleTab then
        UI:SelectSubTab(moduleName, subTabName)
    else
        UI:SelectModuleTab(moduleName, subTabName)
    end
end

local function SelectSection(id)
    if id == FAVORITES_SECTION then
        favoriteViewKey = FavoriteKey(currentModuleTab, currentSubTab or "")
        UI:RefreshSubNav()
    else
        favoriteViewKey = nil
        UI:SelectModuleTab(id)
    end
end

local function SelectPage(id)
    if favoriteViewKey then
        for _, item in ipairs(visibleFavorites) do
            if item.value == id then
                OpenFavorite(item.module, item.tab)
                return
            end
        end
        return
    end
    local info = FindSectionTab(currentModuleTab, id)
    if info and not info.disabled then UI:SelectSubTab(currentModuleTab, id) end
end

local function UpdatePinStyling()
    for _, btn in ipairs(pinButtons) do
        btn:SetActive(btn.moduleName == currentModuleTab and btn.subTabName == currentSubTab)
    end
end

local function ClearFavoriteTabs()
    if pinReorder then pinReorder:Cancel() end
    for _, btn in ipairs(pinButtons) do
        pinReorder:Detach(btn)
        btn:Hide()
        btn:ClearAllPoints()
        btn:SetParent(favoriteTabBar)
    end
    wipe(pinButtons)
    favoriteTabBar:Hide()
end

local function EnsurePinReorder()
    if pinReorder then return pinReorder end
    pinReorder = OneWoW_GUI:CreateReorderDrag({
        getItems = function()
            return pinButtons
        end,
        onReorder = function(from, to)
            MoveVisibleFavorite(from, to)
            UI:RefreshSubNav()
        end,
        onPickup = function(btn)
            OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_FOCUS")
        end,
        onRestore = UpdatePinStyling,
        onHover = function(btn)
            OneWoW_GUI:BindThemeColor(btn, "border", "ACCENT_PRIMARY")
        end,
        onUnhover = UpdatePinStyling,
    })
    return pinReorder
end

local function SectionLabelFor(moduleName)
    local known = sectionLabels[moduleName]
    if known then
        return known
    end
    if moduleName == "settings" then
        return SETTINGS
    end
    if moduleName == "home" then
        return L["HOME_TAB"]
    end
    local mod = ns.ModuleRegistry:GetModule(moduleName)
    if mod then
        local displayText = type(mod.displayName) == "function" and mod.displayName() or mod.displayName
        if type(displayText) == "string" and displayText ~= "" then
            return displayText
        end
    end
    return moduleName
end

local function SetSubNavChrome(showDropdown, showStar)
    subNavChevron:SetShown(showDropdown)
    subNavDropdown:SetShown(showDropdown)
    favoriteStar:SetShown(showStar)
end

local function FavoritePinText(page, section, disambiguate)
    if disambiguate and section ~= "" and section ~= page then
        return section .. " - " .. page
    end
    return page
end

local function RefreshFavorites()
    PruneFavorites()
    wipe(visibleFavorites)
    local counts = {}
    local active
    for _, entry in ipairs(GetFavoritesList()) do
        local info = FindSectionTab(entry.module, entry.tab)
        if info and not info.disabled then
            local page = GetTabDisplayName(info)
            local item = {
                value = FavoriteKey(entry.module, entry.tab),
                module = entry.module,
                tab = entry.tab,
                page = page,
                section = SectionLabelFor(entry.module),
            }
            counts[page] = (counts[page] or 0) + 1
            tinsert(visibleFavorites, item)
            if entry.module == currentModuleTab and entry.tab == currentSubTab then
                active = item
            end
        end
    end
    for _, item in ipairs(visibleFavorites) do
        item.text = FavoritePinText(item.page, item.section, counts[item.page] > 1)
    end
    if #visibleFavorites == 0 or favoriteViewKey ~= FavoriteKey(currentModuleTab, currentSubTab or "") then
        favoriteViewKey = nil
    end
    return active
end

local function BuildSubNavItems()
    if favoriteViewKey then return visibleFavorites end
    local items = {}
    local moduleName = currentModuleTab
    local tabs = GetSectionTabs(moduleName)
    local favSet = {}
    for _, entry in ipairs(GetFavoritesList()) do
        if type(entry) == "table" and entry.module == moduleName then
            favSet[entry.tab] = true
        end
    end

    for _, tabInfo in ipairs(tabs) do
        local entry = {
            value = tabInfo.name,
            text = GetTabDisplayName(tabInfo),
            filterKey = GetTabDisplayName(tabInfo),
            disabled = tabInfo.disabled,
        }
        if favSet[tabInfo.name] then
            entry.iconAtlas = "CampCollection-icon-star"
            entry.iconSize = 11
        end
        items[#items + 1] = entry
    end
    return items
end

local function LiveSectionLabel(moduleName)
    if moduleName == "home" then return L["HOME_TAB"] end
    if moduleName == "settings" then return SETTINGS end
    local mod = ns.ModuleRegistry:GetModule(moduleName)
    if mod then
        local displayText = type(mod.displayName) == "function" and mod.displayName() or mod.displayName
        if type(displayText) == "string" and displayText ~= "" then
            return displayText
        end
    end
    return SectionLabelFor(moduleName)
end

local function ApplyHubNavChrome(showPages, showStar)
    local useTabs = OneWoW_GUI:GetSetting("hubNav") == "tabs"
    local sm = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local tabH = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    if not useTabs then
        sectionTabBar:Hide()
        partTabBar:Hide()
        row1Container:SetHeight(OneWoW_GUI.Constants.GUI.ROW1_HEIGHT)
        sectionNavDropdown:Show()
        SetSubNavChrome(showPages, showStar)
        if showStar then
            favoriteStar:ClearAllPoints()
            local anchor = showPages and subNavDropdown or sectionNavDropdown
            favoriteStar:SetPoint("LEFT", anchor, "RIGHT", sm, 0)
        end
        return
    end

    sectionNavDropdown:Hide()
    SetSubNavChrome(false, showStar)

    local sectionTabs = {
        { id = "home", label = LiveSectionLabel("home") },
    }
    for _, name in ipairs(sectionModuleNames) do
        sectionTabs[#sectionTabs + 1] = { id = name, label = LiveSectionLabel(name) }
    end
    sectionTabs[#sectionTabs + 1] = { id = "settings", label = LiveSectionLabel("settings") }
    if #visibleFavorites > 0 then
        tinsert(sectionTabs, { id = FAVORITES_SECTION, label = L["HUB_NAV_FAVS"] })
    end

    sectionTabBar:Show()
    local rowH = xs + tabH + xs
    if showPages then rowH = rowH + tabH + xs end
    row1Container:SetHeight(rowH)
    local reserve = 0
    if showStar then
        local anchor = showPages and partTabBar or sectionTabBar
        favoriteStar:ClearAllPoints()
        favoriteStar:SetPoint("RIGHT", anchor, "RIGHT", 0, 0)
        favoriteStar:SetFrameLevel(anchor:GetFrameLevel() + 10)
        reserve = favoriteStar:GetWidth() + xs
    end
    sectionTabBar:SetState({
        tabs = sectionTabs,
        selected = favoriteViewKey and FAVORITES_SECTION or currentModuleTab,
        reserveRight = showPages and 0 or reserve,
    })
    partTabBar:SetShown(showPages and not favoriteViewKey)
    if favoriteViewKey then
        favoriteTabBar:ClearAllPoints()
        favoriteTabBar:SetPoint("TOPLEFT", partTabBar, "TOPLEFT")
        favoriteTabBar:SetPoint("TOPRIGHT", partTabBar, "TOPRIGHT", -reserve, 0)
        favoriteTabBar:Show()
    elseif showPages then
        local partTabs = {}
        for _, tabInfo in ipairs(GetSectionTabs(currentModuleTab)) do
            partTabs[#partTabs + 1] = {
                id = tabInfo.name,
                label = GetTabDisplayName(tabInfo),
                disabled = tabInfo.disabled and true or false,
            }
        end
        partTabBar:SetState({
            tabs = partTabs,
            selected = currentSubTab,
            reserveRight = reserve,
        })
    end
end

local function AcquirePin(index, text)
    local pin = pinPool[index]
    if pin then
        pin:SetFitText(text)
        return pin
    end
    pin = OneWoW_GUI:CreateFitTextButton(favoriteTabBar, {
        text = text,
        height = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT,
        toggleable = true,
        onClick = function(myself)
            if not pinReorder or not pinReorder:ShouldSuppressClick() then
                OpenFavorite(myself.moduleName, myself.subTabName)
            end
        end,
    })
    pin:Hide()
    pin:HookScript("OnEnter", function(myself)
        if pinReorder and pinReorder:IsActive() then return end
        GameTooltip:SetOwner(myself, "ANCHOR_BOTTOM")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(myself._pinPage or "", tr, tg, tb)
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        if myself._pinSection and myself._pinSection ~= "" then
            GameTooltip:AddLine(myself._pinSection, sr, sg, sb, true)
        end
        GameTooltip:Show()
    end)
    pin:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    pinPool[index] = pin
    return pin
end

local function FitFavoriteTabs()
    local width = favoriteTabBar:GetWidth()
    if width <= 1 or #pinButtons == 0 then return end
    OneWoW_GUI:LayoutPackedButtons(favoriteTabBar, pinButtons, { width = width, fill = true })
end

local function LayoutFavoriteTabs()
    local reorder = EnsurePinReorder()
    local height = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    for index, item in ipairs(visibleFavorites) do
        local pin = AcquirePin(index, item.text)
        pin.moduleName = item.module
        pin.subTabName = item.tab
        pin._pinPage = item.page
        pin._pinSection = item.section
        OneWoW_GUI:ApplyFontToFrame(pin)
        height = math.max(height, pin:GetHeight())
        pinButtons[index] = pin
        reorder:Attach(pin, index)
    end
    favoriteTabBar:SetHeight(height)
    row1Container:SetHeight(OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT + height + 3 * OneWoW_GUI:GetSpacing("XS"))
    FitFavoriteTabs()
    UpdatePinStyling()
end

function UI:RefreshSubNav()
    if not isInitialized or refreshingSubNav then return end
    refreshingSubNav = true
    ClearFavoriteTabs()
    local active = RefreshFavorites()
    local showStar = currentModuleTab ~= "home" and #GetSectionTabs(currentModuleTab) > 1
    local showPages = showStar and currentModuleTab ~= "settings"

    if favoriteViewKey then
        sectionNavText:SetText(FAVORITES)
        sectionNavDropdown._activeValue = FAVORITES_SECTION
        subNavText:SetText(active and active.text or L["HUB_NAV_CHOOSE_FAVORITE"])
        subNavDropdown._activeValue = active and active.value
        showStar = active ~= nil
        showPages = true
    else
        sectionNavText:SetText(SectionLabelFor(currentModuleTab))
        sectionNavDropdown._activeValue = currentModuleTab
        subNavDropdown._activeValue = currentSubTab
        if showPages then
            subNavText:SetText(GetTabDisplayName(FindSectionTab(currentModuleTab, currentSubTab)))
        end
    end
    favoriteStar:SetFavorite(active ~= nil)
    ApplyHubNavChrome(showPages, showStar)
    if favoriteTabBar:IsShown() then LayoutFavoriteTabs() end
    refreshingSubNav = false
    UpdateWindowTitle()
end

local activeContentFrame = nil

-- Retired tab content parks here, hidden and outside MainWindow, so a stray
-- Show cannot paint it and font-root walks skip it.
local contentSink = CreateFrame("Frame", nil, UIParent)
contentSink:Hide()
local reselectQueued = false

local function HideAllContent()
    if activeContentFrame and activeContentFrame.Deactivate then
        activeContentFrame:Deactivate()
    end
    activeContentFrame = nil
    if homePanel then homePanel:Hide() end
    if settingsPanel then settingsPanel:Hide() end
    for _, frame in pairs(moduleContentFrames) do
        frame:Hide()
    end
end

local function RetireContentFrame(frame)
    if frame == activeContentFrame then
        if frame.Deactivate then frame:Deactivate() end
        activeContentFrame = nil
    end
    frame:Hide()
    OneWoW_GUI:UnbindThemeSubtree(frame)
    frame:SetParent(contentSink)
end

--- Retire cached tab content. With keepThemed, frames that implement
--- ApplyTheme repaint in place instead. Returns true when visible content went.
local function RetireContent(keepThemed)
    local retiredVisible = false
    local function retire(frame)
        if keepThemed and frame.ApplyTheme then
            frame:ApplyTheme()
            return false
        end
        retiredVisible = retiredVisible or frame:IsShown()
        RetireContentFrame(frame)
        return true
    end
    for key, frame in pairs(moduleContentFrames) do
        if retire(frame) then
            moduleContentFrames[key] = nil
        end
    end
    if homePanel and retire(homePanel) then homePanel = nil end
    if settingsPanel and retire(settingsPanel) then settingsPanel = nil end
    return retiredVisible
end

-- Rebuild the visible tab on the next frame: appearance changes usually come
-- from a control inside that tab, and several can arrive together (profiles).
local function QueueReselect()
    if reselectQueued then return end
    reselectQueued = true
    C_Timer.After(0, function()
        reselectQueued = false
        if not isInitialized then return end
        UI.NavHistory.SetApplying(true)
        UI:SelectModuleTab(currentModuleTab, currentSubTab)
        UI.NavHistory.SetApplying(false)
    end)
end

-- Module sections between Home and Settings. Favorites is a picker, not a module.
-- An addon that is not loaded does not get a row. Rebuilt when the registry
-- gains a module after MainWindow init.
local function BuildDisplayModules()
    wipe(placeholderData)

    local modules = ns.ModuleRegistry:GetModules()
    local registeredNames = {}
    for _, mod in ipairs(modules) do
        registeredNames[mod.name] = true
    end

    local displayModules = {}
    for _, mod in ipairs(modules) do
        tinsert(displayModules, mod)
    end
    for _, info in ipairs(ns:GetAlwaysShowModules()) do
        if not registeredNames[info.name] and info.addonName and C_AddOns.IsAddOnLoaded(info.addonName) then
            placeholderData[info.name] = info
            tinsert(displayModules, {
                name = info.name,
                displayName = function() return L[info.localeKey] end,
                order = info.order,
            })
        end
    end
    sort(displayModules, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    return displayModules
end

--- Ordered section entries for the nav dropdown: { value, text }.
---@return table[]
local function BuildSectionList()
    local sections = {
        { value = "home", text = L["HOME_TAB"] },
    }
    wipe(sectionModuleNames)
    wipe(sectionLabels)
    sectionLabels.home = L["HOME_TAB"]
    for _, mod in ipairs(BuildDisplayModules()) do
        local displayText = type(mod.displayName) == "function" and mod.displayName() or mod.displayName
        tinsert(sections, { value = mod.name, text = displayText })
        tinsert(sectionModuleNames, mod.name)
        sectionLabels[mod.name] = displayText
    end
    tinsert(sections, { value = "settings", text = SETTINGS })
    sectionLabels.settings = SETTINGS
    if #visibleFavorites > 0 then
        tinsert(sections, { value = FAVORITES_SECTION, text = FAVORITES })
    end
    return sections
end

UpdateWindowTitle = function()
    if not mainTitleBar then
        return
    end
    local name
    if currentSubTab then
        local tabInfo = FindSectionTab(currentModuleTab, currentSubTab)
        name = tabInfo and GetTabDisplayName(tabInfo) or currentSubTab
    end
    if not name or name == "" then
        name = SectionLabelFor(currentModuleTab)
    end
    mainTitleBar:SetTitle(name)
end

local function IsValidSection(moduleName)
    return sectionLabels[moduleName] ~= nil
end

local function SectionModuleNamesMatch(displayModules)
    if #sectionModuleNames ~= #displayModules then return false end
    for i, mod in ipairs(displayModules) do
        if sectionModuleNames[i] ~= mod.name then return false end
    end
    return true
end

function UI:RefreshRow1ModuleTabs()
    if not isInitialized or not sectionNavDropdown then return end

    local displayModules = BuildDisplayModules()
    if SectionModuleNamesMatch(displayModules) then return end

    BuildSectionList()

    -- A placeholder section may have been showing; re-select so real module content loads.
    if currentModuleTab ~= "home" and currentModuleTab ~= "settings" then
        if ns.ModuleRegistry:IsRegistered(currentModuleTab) then
            UI:SelectModuleTab(currentModuleTab)
            return
        end
    end
    UI:RefreshSubNav()
end

-- Re-query the Home tab's per-feature status rows in place. Safe before the panel
-- is built and after RebuildContent (homePanel is nil); the OnShow hook covers those.
function UI:RefreshHomeStatus()
    if homePanel and homePanel.RefreshStatus then
        homePanel.RefreshStatus()
    end
end

local function GetNavContentFrame(moduleName, subTabName)
    if moduleName == "home" then
        return homePanel
    end
    if subTabName then
        return moduleContentFrames[moduleName .. ":" .. subTabName]
    end
    if moduleName == "settings" then
        return settingsPanel
    end
    return nil
end

local function SnapshotLocation()
    local frame = GetNavContentFrame(currentModuleTab, currentSubTab)
    local kind, id
    if frame and frame.GetNavEntity then
        kind, id = frame.GetNavEntity()
    end
    return {
        module = currentModuleTab,
        subtab = currentSubTab,
        kind = kind,
        id = id,
    }
end

local function FormatNavLabel(entry)
    if not entry then
        return nil
    end
    local section = SectionLabelFor(entry.module)
    if not entry.subtab then
        return section
    end
    local tabInfo = FindSectionTab(entry.module, entry.subtab)
    local subName = GetTabDisplayName(tabInfo)
    if subName ~= "" then
        return section .. " / " .. subName
    end
    return section
end

local function PaintNavIcon(btn, hover)
    local hot = btn._navEnabled and hover
    OneWoW_GUI:BindThemeColor(btn._icon, "vertex", hot and "TEXT_PRIMARY" or "TEXT_MUTED")
    btn._icon:SetAlpha(btn._navEnabled and 1 or 0.45)
end

local function SetNavButtonState(btn, enabled)
    if not btn then
        return
    end
    btn._navEnabled = enabled
    btn:SetEnabled(enabled)
    btn:EnableMouse(true)
    PaintNavIcon(btn, btn:IsMouseOver())
end

function UI:RefreshNavButtons()
    local history = UI.NavHistory
    SetNavButtonState(navBackBtn, history.CanBack())
    SetNavButtonState(navForwardBtn, history.CanForward())
end

local function FlushHubNav()
    local leave = pendingCoalesceLeave
    local arrive = pendingCoalesceArrive
    pendingCoalesceLeave = nil
    pendingCoalesceArrive = nil
    coalesceQueued = false
    if arrive then
        UI.NavHistory.Commit(leave, arrive)
    end
    UI:RefreshNavButtons()
end

local function QueueHubNav(leave, arrive)
    if UI.NavHistory.IsApplying() or not UI.NavHistory.IsArmed() then
        return
    end
    if not pendingCoalesceLeave then
        pendingCoalesceLeave = leave
    end
    pendingCoalesceArrive = arrive
    if not coalesceQueued then
        coalesceQueued = true
        C_Timer.After(0, FlushHubNav)
    end
end

local function ApplyNavEntry(entry)
    if not entry then
        return
    end
    if entry.subtab then
        UI:SelectModuleTab(entry.module, entry.subtab)
    else
        UI:SelectModuleTab(entry.module)
    end
    local frame = GetNavContentFrame(entry.module, entry.subtab)
    if frame and frame.RestoreNavEntity and entry.kind ~= nil and entry.id ~= nil then
        frame.RestoreNavEntity(entry.kind, entry.id)
    end
end

function UI:GoBack()
    FlushHubNav()
    if not UI.NavHistory.CanBack() then
        return
    end
    UI.NavHistory.SetApplying(true)
    ApplyNavEntry(UI.NavHistory.Back())
    UI.NavHistory.SetApplying(false)
    UI:RefreshNavButtons()
end

function UI:GoForward()
    FlushHubNav()
    if not UI.NavHistory.CanForward() then
        return
    end
    UI.NavHistory.SetApplying(true)
    ApplyNavEntry(UI.NavHistory.Forward())
    UI.NavHistory.SetApplying(false)
    UI:RefreshNavButtons()
end

--- Stamp or push an entity after an Open* jump lands on the current tab.
---@param kind string
---@param id number|string
function UI:CommitNavEntity(kind, id)
    if not kind or id == nil then
        return
    end
    if UI.NavHistory.IsApplying() or not UI.NavHistory.IsArmed() then
        return
    end
    if pendingCoalesceArrive
        and pendingCoalesceArrive.module == currentModuleTab
        and pendingCoalesceArrive.subtab == currentSubTab then
        pendingCoalesceArrive.kind = kind
        pendingCoalesceArrive.id = id
        return
    end
    if UI.NavHistory.FillCurrentEntity(kind, id) then
        UI:RefreshNavButtons()
        return
    end
    local current = UI.NavHistory.Current()
    if not current then
        return
    end
    if current.module ~= currentModuleTab or current.subtab ~= currentSubTab then
        return
    end
    if current.kind == kind and current.id == id then
        return
    end
    QueueHubNav(current, {
        module = currentModuleTab,
        subtab = currentSubTab,
        kind = kind,
        id = id,
    })
end

function UI:SelectModuleTab(moduleName, targetSub)
    -- Lazy modules load the first time their tab is opened. Dormant until modules
    -- become LoadOnDemand; a no-op while all modules are login-phase.
    ns.LoadOrchestrator:EnsureModuleForTab(moduleName)

    local leave = nil
    if not UI.NavHistory.IsApplying() and UI.NavHistory.IsArmed() then
        leave = SnapshotLocation()
    end
    pendingLeaveSnapshot = leave

    currentModuleTab = moduleName
    currentSubTab = nil

    ns.db.global.lastModuleTab = moduleName

    if OneWoW_Notes_API and OneWoW_Notes_API.CloseHelpPanel then
        OneWoW_Notes_API.CloseHelpPanel()
    end

    HideAllContent()

    if moduleName == "home" then
        UI:RefreshSubNav()
        if not homePanel then
            homePanel = CreateFrame("Frame", nil, contentArea)
            homePanel:SetAllPoints()
            UI:CreateHomeTab(homePanel)
            OneWoW_GUI:ApplyFontToFrame(homePanel)
        end
        homePanel:Show()
        pendingLeaveSnapshot = nil
        QueueHubNav(leave, { module = moduleName, subtab = nil })
        return
    end

    if moduleName == "settings" then
        if UI.settingsTabs and #UI.settingsTabs > 0 then
            local lastSub = ns.db.global.lastSubTabs["settings"]
            local firstTab = UI.settingsTabs[1].name
            local targetTab = targetSub or lastSub or firstTab

            local found = false
            for _, tabInfo in ipairs(UI.settingsTabs) do
                if tabInfo.name == targetTab and not tabInfo.disabled then
                    found = true
                    break
                end
            end
            if not found then targetTab = firstTab end

            UI:SelectSubTab("settings", targetTab)
        else
            UI:RefreshSubNav()
            if not settingsPanel then
                settingsPanel = CreateFrame("Frame", nil, contentArea)
                settingsPanel:SetAllPoints()
                UI:CreateSettingsMainTab(settingsPanel)
            end
            settingsPanel:Show()
            pendingLeaveSnapshot = nil
            QueueHubNav(leave, { module = moduleName, subtab = nil })
        end
        return
    end

    if placeholderData[moduleName] then
        UI:RefreshSubNav()
        local key = moduleName .. ":placeholder"
        if not moduleContentFrames[key] then
            local frame = CreateFrame("Frame", nil, contentArea)
            frame:SetAllPoints()
            UI:CreateAddonPlaceholderFrame(frame, placeholderData[moduleName])
            moduleContentFrames[key] = frame
            OneWoW_GUI:ApplyFontToFrame(frame)
        end
        moduleContentFrames[key]:Show()
        pendingLeaveSnapshot = nil
        QueueHubNav(leave, { module = moduleName, subtab = nil })
        return
    end

    local tabs = GetSectionTabs(moduleName)
    if #tabs > 0 then
        local lastSub = ns.db.global.lastSubTabs[moduleName]
        local firstTab = tabs[1].name
        local targetTab = targetSub or lastSub or firstTab

        local found = false
        for _, tabInfo in ipairs(tabs) do
            if tabInfo.name == targetTab then
                found = true
                break
            end
        end
        if not found then targetTab = firstTab end

        UI:SelectSubTab(moduleName, targetTab)
    else
        UI:RefreshSubNav()
        pendingLeaveSnapshot = nil
        QueueHubNav(leave, { module = moduleName, subtab = nil })
    end
end

-- A sub-tab whose content depends on optional data addon(s) can declare
-- `requiresCatalogRole` (CatDB role: loads runtime + enabled era topics),
-- `requiresAddon` (single string), `requiresAnyAddon` (array; available when ANY
-- listed addon is loaded -- for aggregator panels), and/or `isAvailable`
-- (predicate, highest priority). When unavailable, the sub-tab renders a "Not
-- loaded" placeholder instead of its content. A tab with none of these is always
-- available (current behavior).
-- Catalog data packs are lazyStores: opening a pack-backed tab is the load
-- trigger (explicit user action), not login BringUp.
local function EnsureSubTabAddons(tabInfo)
    if not tabInfo then return end
    if tabInfo.requiresCatalogRole then
        ns:EnsureCatalogPack(tabInfo.requiresCatalogRole)
        return
    end
    if tabInfo.requiresAddon then
        ns:EnsureLoaded(tabInfo.requiresAddon)
    end
end

local function SubTabContentAvailable(tabInfo)
    if tabInfo.isAvailable then return tabInfo.isAvailable() and true or false end
    if tabInfo.requiresCatalogRole then
        return ns:IsCatalogPackAvailable(tabInfo.requiresCatalogRole)
    end
    if tabInfo.requiresAddon then return C_AddOns.IsAddOnLoaded(tabInfo.requiresAddon) end
    if tabInfo.requiresAnyAddon then
        for _, addon in ipairs(tabInfo.requiresAnyAddon) do
            if C_AddOns.IsAddOnLoaded(addon) then return true end
        end
        return false
    end
    return true
end

-- Builds a module sub-tab's content frame: real content when available, otherwise
-- the shared placeholder. Tags the frame so SelectSubTab can detect a stale
-- placeholder once the backing addon loads and rebuild it in place.
local function BuildModuleSubTabFrame(tabInfo)
    local frame = CreateFrame("Frame", nil, contentArea)
    frame:SetAllPoints()
    if SubTabContentAvailable(tabInfo) then
        tabInfo.create(frame)
        frame._isPlaceholder = false
    elseif tabInfo.requiresAnyAddon then
        UI:CreateAggregatorPlaceholderFrame(frame, {
            name = (type(tabInfo.displayName) == "function" and tabInfo.displayName()) or tabInfo.displayName,
            addons = tabInfo.requiresAnyAddon,
        })
        frame._isPlaceholder = true
        frame._requiresAnyAddon = tabInfo.requiresAnyAddon
    else
        UI:CreateAddonPlaceholderFrame(frame, {
            addonName = tabInfo.requiresAddon,
            name = (type(tabInfo.displayName) == "function" and tabInfo.displayName()) or tabInfo.displayName,
        })
        frame._isPlaceholder = true
        frame._requiresAddon = tabInfo.requiresAddon
    end
    OneWoW_GUI:ApplyFontToFrame(frame)
    return frame
end

local function EnsureSettingsShell()
    if settingsPanel and settingsPanel.Host then
        return settingsPanel
    end
    settingsPanel = CreateFrame("Frame", nil, contentArea)
    settingsPanel:SetAllPoints()
    function settingsPanel:OnSelect(name)
        UI:SelectSubTab("settings", name)
    end
    UI:BuildSettingsShell(settingsPanel)
    OneWoW_GUI:ApplyFontToFrame(settingsPanel)
    return settingsPanel
end

local function ShowSettingsPage(subTabName)
    local shell = EnsureSettingsShell()
    shell:Show()
    shell:SetSelected(subTabName)
    local host = shell:Host()
    local key = "settings:" .. subTabName
    for frameKey, frame in pairs(moduleContentFrames) do
        if type(frameKey) == "string" and frameKey:sub(1, 9) == "settings:" and frameKey ~= key then
            frame:Hide()
        end
    end
    local frame = moduleContentFrames[key]
    if frame then
        frame:SetParent(host)
        frame:ClearAllPoints()
        frame:SetAllPoints()
    else
        local tabInfo = FindSectionTab("settings", subTabName)
        if tabInfo and tabInfo.create then
            frame = CreateFrame("Frame", nil, host)
            frame:SetAllPoints()
            tabInfo.create(frame)
            moduleContentFrames[key] = frame
            OneWoW_GUI:ApplyFontToFrame(frame)
        end
    end
    if frame then
        frame:Show()
    end
    return frame
end

local function FindModuleTab(moduleName, subTabName)
    local mod = ns.ModuleRegistry:GetModule(moduleName)
    if not mod or not mod.tabs then return nil end
    for _, tabInfo in ipairs(mod.tabs) do
        if tabInfo.name == subTabName then return tabInfo end
    end
    return nil
end

-- Hub Init can show a tab while MainWindow is still hidden. After the window
-- is actually shown, lay the active table out once. CreateDataTable owns the
-- wait if width is still 0; this is the kick OnSizeChanged may never send.
local function KickActiveTableLayout()
    local frame = activeContentFrame
    if frame and frame.dataTable then
        frame.dataTable.UpdateColumnLayout()
    end
end

function UI:SelectSubTab(moduleName, subTabName)
    local leave = pendingLeaveSnapshot
    pendingLeaveSnapshot = nil
    if not leave and not UI.NavHistory.IsApplying() and UI.NavHistory.IsArmed() then
        leave = SnapshotLocation()
    end

    currentSubTab = subTabName

    ns.db.global.lastSubTabs[moduleName] = subTabName

    if OneWoW_Notes_API and OneWoW_Notes_API.CloseHelpPanel then
        OneWoW_Notes_API.CloseHelpPanel()
    end

    UI:RefreshSubNav()
    HideAllContent()

    if moduleName == "settings" then
        local frame = ShowSettingsPage(subTabName)
        if frame then
            activeContentFrame = frame
            if frame.Activate then
                frame:Activate()
            end
            KickActiveTableLayout()
        end
        QueueHubNav(leave, { module = moduleName, subtab = subTabName })
        return
    end

    local key = moduleName .. ":" .. subTabName

    local moduleTab = FindModuleTab(moduleName, subTabName)
    if moduleTab then
        EnsureSubTabAddons(moduleTab)
    end

    -- Drop a stale placeholder so it rebuilds as real content now that its backing
    -- addon is available (e.g. after a mid-session "Load Data Addons").
    local cached = moduleContentFrames[key]
    if cached and cached._isPlaceholder then
        if moduleTab and SubTabContentAvailable(moduleTab) then
            RetireContentFrame(cached)
            moduleContentFrames[key] = nil
        end
    end

    if not moduleContentFrames[key] then
        if moduleTab and moduleTab.create then
            moduleContentFrames[key] = BuildModuleSubTabFrame(moduleTab)
        end
    end

    if moduleContentFrames[key] then
        moduleContentFrames[key]:Show()
        activeContentFrame = moduleContentFrames[key]
        if activeContentFrame.Activate then
            activeContentFrame:Activate()
        end
        KickActiveTableLayout()
    end

    QueueHubNav(leave, { module = moduleName, subtab = subTabName })
end

function UI:GetContentFrame(moduleName, subTabName)
    local key = moduleName .. ":" .. subTabName
    return moduleContentFrames[key]
end

function UI:InitMainWindow()
    if isInitialized then return end
    if not ns.Constants or not ns.Constants.GUI then return end

    L = ns.L
    local C = ns.Constants.GUI

    local db = ns.db.global
    -- mainFramePosition is optional (nil = center); not a MergeMissing default.
    local storage = db.mainFramePosition or {}
    if db.mainFrameSize and not storage.width then
        storage.width = db.mainFrameSize.width
        storage.height = db.mainFrameSize.height
        db.mainFramePosition = storage
    end
    local frameW = math.max(C.MIN_WIDTH, math.min(storage.width or C.WINDOW_WIDTH, C.MAX_WIDTH))
    local frameH = math.max(C.MIN_HEIGHT, math.min(storage.height or C.WINDOW_HEIGHT, C.MAX_HEIGHT))

    MainWindow = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoWMainWindow",
        width = frameW,
        height = frameH,
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        shadow = true,
    })

    MainWindow:EnableMouse(true)
    MainWindow:SetFrameStrata("MEDIUM")
    MainWindow:SetToplevel(true)
    MainWindow:SetResizable(true)
    OneWoW_GUI:BindWindowFit(MainWindow, {
        setBounds = function(frame, sw, sh)
            frame:SetResizeBounds(C.MIN_WIDTH, C.MIN_HEIGHT,
                math.max(C.MIN_WIDTH, math.min(C.MAX_WIDTH, sw)),
                math.max(C.MIN_HEIGHT, math.min(C.MAX_HEIGHT, sh)))
        end,
    })
    OneWoW_GUI:RestoreWindowAnchor(MainWindow, storage)
    MainWindow:Hide()
    MainWindow:HookScript("OnHide", function()
        local g = ns.db.global
        g.mainFramePosition = g.mainFramePosition or {}
        OneWoW_GUI:SaveWindowPosition(MainWindow, g.mainFramePosition)
        ClearFavoriteTabs()
        pendingLeaveSnapshot = nil
        pendingCoalesceLeave = nil
        pendingCoalesceArrive = nil
        coalesceQueued = false
        UI.NavHistory.Clear()
        UI:RefreshNavButtons()
    end)

    local titleBar = OneWoW_GUI:CreateTitleBar(MainWindow, {
        showBrand = true,
        onClose = function() UI:Hide() end,
    })
    mainTitleBar = titleBar
    OneWoW_GUI:BindWindowDrag(MainWindow, { handles = { titleBar } })

    local function AttachNavTooltip(btn, title, blizzardTip, peekFn)
        btn:HookScript("OnEnter", function(myself)
            PaintNavIcon(myself, true)
            GameTooltip:SetOwner(myself, "ANCHOR_BOTTOM")
            local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(title, tr, tg, tb)
            if blizzardTip and blizzardTip ~= title then
                GameTooltip:AddLine(blizzardTip, tr, tg, tb, true)
            end
            local dest = peekFn()
            local label = dest and FormatNavLabel(dest)
            if label then
                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                GameTooltip:AddLine(label, sr, sg, sb, true)
            end
            GameTooltip:Show()
        end)
        btn:HookScript("OnLeave", function(myself)
            PaintNavIcon(myself, false)
            GameTooltip:Hide()
        end)
    end

    local closeBtn = titleBar._closeBtn
    local navIcon = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\window-arrow.png"
    local function MakeNavButton(rotation, onClick)
        local btn = OneWoW_GUI:CreateIconButton(titleBar, {
            iconTexture = navIcon,
            size = 26,
            rotation = rotation,
            onClick = onClick,
        })
        btn:SetFrameLevel(titleBar:GetFrameLevel() + 5)
        btn._titleBarIcon = true
        btn._icon = btn.icon
        return btn
    end

    local function GoForward() UI:GoForward() end
    local function GoBack() UI:GoBack() end
    navForwardBtn = MakeNavButton(math.pi / 2, GoForward)
    navForwardBtn:SetPoint("RIGHT", closeBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS") / 2, 0)
    AttachNavTooltip(navForwardBtn, BROWSER_FORWARD_TOOLTIP, BROWSER_FORWARD_TOOLTIP, UI.NavHistory.PeekForward)

    navBackBtn = MakeNavButton(-math.pi / 2, GoBack)
    navBackBtn:SetPoint("RIGHT", navForwardBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS") / 2, 0)
    AttachNavTooltip(navBackBtn, BACK, BROWSER_BACK_TOOLTIP, UI.NavHistory.PeekBack)

    local searchBoxFrame = ns.Search:Init(titleBar, navBackBtn)
    searchBoxFrame:ClearAllPoints()
    searchBoxFrame:SetPoint("RIGHT", navBackBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    searchBoxFrame:SetFrameLevel(titleBar:GetFrameLevel() + 6)
    titleBar:RegisterAction(SEARCH, function() ns.Search:Open() end)
    titleBar:RegisterAction(BACK, GoBack, navBackBtn)
    titleBar:RegisterAction(BROWSER_FORWARD_TOOLTIP, GoForward, navForwardBtn)
    UI:RefreshNavButtons()

    row1Container = CreateFrame("Frame", nil, MainWindow)
    row1Container:SetHeight(C.ROW1_HEIGHT)
    row1Container:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    row1Container:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("XS"))
    titleBar:SetDockInsetTarget(row1Container)

    contentArea = OneWoW_GUI:CreatePageHost(MainWindow, {
        titleBar = titleBar, below = row1Container, topGap = OneWoW_GUI:GetSpacing("XS"),
    })

    BuildSectionList()
    sectionNavDropdown, sectionNavText = OneWoW_GUI:CreateDropdown(row1Container, {
        width = 170,
        height = 26,
        text = SectionLabelFor(currentModuleTab),
    })
    sectionNavDropdown:SetPoint("LEFT", row1Container, "LEFT", OneWoW_GUI:SettingsPageGap(), 0)
    OneWoW_GUI:AttachFilterMenu(sectionNavDropdown, {
        searchable = false,
        menuWidth = 180,
        buildItems = BuildSectionList,
        onSelect = SelectSection,
    })

    subNavChevron = row1Container:CreateTexture(nil, "ARTWORK")
    subNavChevron:SetSize(12, 12)
    subNavChevron:SetPoint("LEFT", sectionNavDropdown, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
    subNavChevron:SetTexture(navIcon)
    subNavChevron:SetRotation(math.pi / 2)
    OneWoW_GUI:BindThemeColor(subNavChevron, "vertex", "ACCENT_PRIMARY")
    subNavChevron:Hide()

    subNavDropdown, subNavText = OneWoW_GUI:CreateDropdown(row1Container, {
        width = 190,
        height = 26,
        text = "",
    })
    subNavDropdown:SetPoint("LEFT", subNavChevron, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
    OneWoW_GUI:AttachFilterMenu(subNavDropdown, {
        searchable = false,
        menuWidth = 220,
        buildItems = BuildSubNavItems,
        onSelect = SelectPage,
    })
    subNavDropdown:Hide()

    local tabH = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    local tabPad = OneWoW_GUI:SettingsPageGap()
    sectionTabBar = OneWoW_GUI:CreatePackedTabBar(row1Container, {
        height = tabH,
        menuWidth = 180,
        fill = true,
        onSelect = SelectSection,
    })
    sectionTabBar:SetPoint("TOPLEFT", row1Container, "TOPLEFT", tabPad, -OneWoW_GUI:GetSpacing("XS"))
    sectionTabBar:SetPoint("TOPRIGHT", row1Container, "TOPRIGHT", -tabPad, -OneWoW_GUI:GetSpacing("XS"))
    sectionTabBar:Hide()

    partTabBar = OneWoW_GUI:CreatePackedTabBar(row1Container, {
        height = tabH,
        menuWidth = 220,
        fill = true,
        onSelect = SelectPage,
    })
    partTabBar:SetPoint("TOPLEFT", sectionTabBar, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    partTabBar:SetPoint("TOPRIGHT", sectionTabBar, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("XS"))
    partTabBar:Hide()

    -- Draggable favorites occupy the page tabs' slot only while Favs is selected.
    favoriteTabBar = OneWoW_GUI:CreateLayoutFrame(row1Container, { height = tabH })
    favoriteTabBar:SetClipsChildren(true)
    favoriteTabBar:Hide()
    favoriteTabBar:SetScript("OnSizeChanged", function(myself)
        if myself:IsShown() and not refreshingSubNav then FitFavoriteTabs() end
    end)

    favoriteStar = OneWoW_GUI:CreateFavoriteToggleButton(row1Container, {
        size = 16,
        favorite = false,
        tooltipTitle = FAVORITES,
        tooltipText = L["SUBNAV_FAVORITE_TIP"],
        onClick = function(_, isFavorite)
            if not currentSubTab then return end
            SetFavorited(currentModuleTab, currentSubTab, isFavorite)
            UI:RefreshSubNav()
        end,
    })
    favoriteStar:SetPoint("LEFT", subNavDropdown, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
    favoriteStar:Hide()

    UI:BuildSettingsTabs()

    OneWoW_GUI:CreateResizeGrip(MainWindow)

    EnsureInUISpecialFrames(FRAME_NAME)
    isInitialized = true

    OneWoW_GUI:ApplyFontToFrame(MainWindow)
    OneWoW_GUI:RegisterFontRoot(MainWindow, function()
        if isInitialized and not refreshingSubNav then
            UI:RefreshSubNav()
        end
    end)
    OneWoW_GUI:RegisterSettingsCallback("OnHubNavChanged", MainWindow, function()
        if not isInitialized or refreshingSubNav then return end
        UI:RefreshSubNav()
    end)
end

function UI:Show(moduleName, targetSub)
    local wasHidden = not (MainWindow and MainWindow:IsShown())
    if not isInitialized then
        UI:InitMainWindow()
        wasHidden = true
    else
        UI:RefreshRow1ModuleTabs()
    end
    if MainWindow then
        MainWindow:Show()
        if wasHidden then
            OneWoW_GUI:FadeIn(MainWindow)
        end
        MainWindow:Raise()
        if wasHidden or not UI.NavHistory.IsArmed() then
            UI.NavHistory.SetArmed(true)
            if not UI.NavHistory.Current() then
                UI.NavHistory.Seed(SnapshotLocation())
            end
        end
        if moduleName then
            favoriteViewKey = nil
            UI:SelectModuleTab(moduleName, targetSub)
        elseif wasHidden then
            local lastTab = ns.db.global.lastModuleTab
            if not IsValidSection(lastTab) then
                lastTab = "home"
            end
            UI:SelectModuleTab(lastTab)
        else
            UI:RefreshSubNav()
        end
        KickActiveTableLayout()
        UI:RefreshNavButtons()
    end
end

function UI:Hide()
    if MainWindow then
        MainWindow:Hide()
    end
end

function UI:Toggle(moduleName, targetSub)
    local atTarget = (not moduleName or currentModuleTab == moduleName)
        and (not targetSub or currentSubTab == targetSub)
    if MainWindow and MainWindow:IsShown() and atTarget then
        UI:Hide()
    else
        UI:Show(moduleName, targetSub)
    end
end

function UI:GetMainWindow()
    return MainWindow
end

function UI:CreateAddonPlaceholderFrame(parent, info)
    parent.addonName = info.addonName

    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(96, 96)
    icon:SetPoint("CENTER", parent, "CENTER", 0, 60)
    icon:SetTexture(OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\Crests\\Crests-Other\\OneWoW-Crest-Neutral2.png")

    local nameText = OneWoW_GUI:CreateFS(parent, 16)
    nameText:SetPoint("TOP", icon, "BOTTOM", 0, -16)
    nameText:SetText(ns.Locale:GetOptional(ADDON_NAME, info.localeKey) or info.name)
    OneWoW_GUI:BindThemeColor(nameText, "text", "TEXT_PRIMARY")

    local statusText = OneWoW_GUI:CreateFS(parent, 12)
    statusText:SetPoint("TOP", nameText, "BOTTOM", 0, -8)
    OneWoW_GUI:BindThemeColor(statusText, "text", "TEXT_MUTED")

    local function RefreshPlaceholderStatus()
        local state = ns:GetFeatureUnitState(parent.addonName)
        statusText:SetText(ns:GetFeatureUnitStatusLabel(state))
    end

    parent:SetScript("OnShow", RefreshPlaceholderStatus)
    RefreshPlaceholderStatus()

    local linkRow = CreateFrame("Frame", nil, parent)
    linkRow:SetSize(400, 20)
    linkRow:SetPoint("TOP", statusText, "BOTTOM", 0, -24)
    UI:CreateManageFeaturesLinkRow(linkRow, {
        pointerKey = "PLACEHOLDER_ENABLE_POINTER",
        center = true,
    })
end

--- Placeholder for an aggregator panel that has no single backing addon: it draws
--- from several optional data addons (info.addons) and is "available" when ANY of
--- them is loaded. Lists each source with its current load state so the user knows
--- what to enable in Manage Features.
---@param parent Frame
---@param info table { name: string, addons: string[] }
function UI:CreateAggregatorPlaceholderFrame(parent, info)
    local addons = info.addons or {}

    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(96, 96)
    icon:SetPoint("CENTER", parent, "CENTER", 0, 110)
    icon:SetTexture(OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\Crests\\Crests-Other\\OneWoW-Crest-Neutral2.png")

    local nameText = OneWoW_GUI:CreateFS(parent, 16)
    nameText:SetPoint("TOP", icon, "BOTTOM", 0, -16)
    nameText:SetText(info.name or "")
    OneWoW_GUI:BindThemeColor(nameText, "text", "TEXT_PRIMARY")

    local descText = OneWoW_GUI:CreateFS(parent, 12)
    descText:SetWidth(440)
    descText:SetJustifyH("CENTER")
    descText:SetPoint("TOP", nameText, "BOTTOM", 0, -10)
    descText:SetText(ns.L["AGGREGATOR_PLACEHOLDER_DESC"])
    OneWoW_GUI:BindThemeColor(descText, "text", "TEXT_SECONDARY")

    -- One status line per source addon (localized name + current load state).
    local sourceRows = {}
    local anchor = descText
    for _, addon in ipairs(addons) do
        local labelKey = ns:GetStoreLabelKey(addon)
        local fs = OneWoW_GUI:CreateFS(parent, 12)
        fs:SetPoint("TOP", anchor, "BOTTOM", 0, anchor == descText and -16 or -6)
        fs._addon = addon
        fs._label = (labelKey and ns.L[labelKey]) or addon
        sourceRows[#sourceRows + 1] = fs
        anchor = fs
    end

    local function RefreshSourceRows()
        for _, fs in ipairs(sourceRows) do
            local state = ns:GetFeatureUnitState(fs._addon)
            local loaded = C_AddOns.IsAddOnLoaded(fs._addon)
            fs:SetText(fs._label .. "  -  " .. ns:GetFeatureUnitStatusLabel(state))
            OneWoW_GUI:BindThemeColor(fs, "text", loaded and "TEXT_PRIMARY" or "TEXT_MUTED")
        end
    end

    parent:SetScript("OnShow", RefreshSourceRows)
    RefreshSourceRows()

    local linkRow = CreateFrame("Frame", nil, parent)
    linkRow:SetSize(400, 20)
    linkRow:SetPoint("TOP", anchor, "BOTTOM", 0, -24)
    UI:CreateManageFeaturesLinkRow(linkRow, {
        pointerKey = "PLACEHOLDER_ENABLE_POINTER",
        center = true,
    })
end

function UI:ResetUIToDefaults()
    local C = ns.Constants.GUI
    local defW, defH = C.WINDOW_WIDTH, C.WINDOW_HEIGHT
    ns.db.global.mainFrameSize = { width = defW, height = defH }
    ns.db.global.mainFramePosition = nil
    if MainWindow then
        MainWindow:SetSize(defW, defH)
        OneWoW_GUI:RefreshWindowFit(MainWindow)
        MainWindow:ClearAllPoints()
        MainWindow:SetPoint("CENTER")
    end
    UI:Show()
end

--- Theme change: window chrome repaints through its theme bindings. Cached tab
--- content that implements frame:ApplyTheme() repaints in place; the rest is
--- retired and rebuilt when next shown (the visible tab on the next frame).
function UI:RefreshTheme()
    if not isInitialized then return end
    UpdatePinStyling()
    UI:RefreshNavButtons()
    if RetireContent(true) then
        QueueReselect()
    end
end

--- Font size: font roots re-apply the face. Hidden tabs are dropped so the next
--- visit builds at the new size. The page on screen stays, scroll position included.
function UI:ReflowForFontSize()
    if not isInitialized then return end
    local function drop(frame)
        if not frame or frame == activeContentFrame or frame:IsShown() then
            return false
        end
        RetireContentFrame(frame)
        return true
    end
    for key, frame in pairs(moduleContentFrames) do
        if drop(frame) then
            moduleContentFrames[key] = nil
        end
    end
    if drop(homePanel) then homePanel = nil end
    if drop(settingsPanel) then settingsPanel = nil end
end

--- Language, font, or icon change: relabel the window chrome, retire all tab
--- content, and rebuild the visible tab on the next frame. The window itself
--- is kept.
function UI:RebuildContent()
    if not isInitialized then return end
    favoriteStar.tooltipText = L["SUBNAV_FAVORITE_TIP"]
    UI:BuildSettingsTabs()
    BuildSectionList()
    UI:RefreshSubNav()
    RetireContent(false)
    QueueReselect()
end

EventRegistry:RegisterCallback("ns.ModuleRegistered", function()
    UI:RefreshRow1ModuleTabs()
    if not isInitialized then return end
    -- RegisterModule fires before that addon's settings page is registered.
    C_Timer.After(0, function()
        if not isInitialized then return end
        UI:BuildSettingsTabs()
        BuildSectionList()
        UI:RefreshSubNav()
        if settingsPanel and settingsPanel.RefreshNav then
            settingsPanel:RefreshNav()
        end
    end)
end)

EventRegistry:RegisterCallback("ns.FeatureStateChanged", function(_, name)
    UI:RefreshHomeStatus()
    -- A data addon loaded while its placeholder sub-tab is on screen: rebuild it in
    -- place. Off-screen placeholders rebuild lazily on next SelectSubTab. Covers
    -- both single-addon (`_requiresAddon`) and aggregator (`_requiresAnyAddon`) tabs.
    if not (activeContentFrame and activeContentFrame._isPlaceholder
        and currentModuleTab and currentSubTab) then
        return
    end
    local matches = activeContentFrame._requiresAddon == name
    if not matches and activeContentFrame._requiresAnyAddon then
        for _, addon in ipairs(activeContentFrame._requiresAnyAddon) do
            if addon == name then matches = true break end
        end
    end
    if matches then
        UI:SelectSubTab(currentModuleTab, currentSubTab)
    end
end)
