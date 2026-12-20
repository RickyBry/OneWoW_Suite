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
local row2Buttons = {}
local moduleContentFrames = {}
local row1Container = nil
local row2Container = nil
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
local pinSink = nil             -- hidden host so retired pins never orphan onto UIParent
local pinPool = {}              -- keep animated icon hosts bounded across nav refreshes
local allPinFrames = {}         -- every pin in this layout (visible + spilled)
local spilledFavorites = {}
local pinLayoutPending = false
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
}

local function GetFavoritesList()
    ns:MigrateSubTabFavorites()
    return ns.db.global.subTabFavorites
end

local function FavoriteKey(moduleName, subTabName)
    return moduleName .. FAV_SEP .. subTabName
end

local function FavoriteIconSlot(moduleName, tabName)
    return "core:favorite:" .. moduleName .. ":" .. tabName
end

local function FavoriteMenuValue(moduleName, subTabName)
    return FAV_SEP .. moduleName .. FAV_SEP .. subTabName
end

local function ParseFavoriteMenuValue(value)
    if type(value) ~= "string" or value:sub(1, 1) ~= FAV_SEP then
        return nil
    end
    local moduleName, subTabName = value:match("^\31([^\31]+)\31(.+)$")
    if not moduleName or not subTabName or subTabName == "" then
        return nil
    end
    return moduleName, subTabName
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
    if moduleName == currentModuleTab then
        UI:SelectSubTab(moduleName, subTabName)
    else
        UI:SelectModuleTab(moduleName, subTabName)
    end
end

-- Favorite overflow rows use module .. sep .. tab. A plain tab id returns false.
local function TryOpenFavorite(value)
    local favModule, favTab = ParseFavoriteMenuValue(value)
    if not favModule then return false end
    local tabInfo = FindSectionTab(favModule, favTab)
    if not (tabInfo and tabInfo.disabled) then
        OpenFavorite(favModule, favTab)
    end
    return true
end

local function UpdateRow2Styling()
    for _, btn in ipairs(row2Buttons) do
        if btn.SetActive then
            btn:SetActive(btn.moduleName == currentModuleTab and btn.subTabName == currentSubTab)
        end
    end
end

local function UpdateContentAreaAnchors()
    if not contentArea or not row1Container then return end
    contentArea:ClearAllPoints()
    local gap = OneWoW_GUI:GetSpacing("XS")
    local topOffset = -gap
    if row2Container and row2Container:IsShown() then
        topOffset = -(gap + (row2Container:GetHeight() or 22) + gap)
    end
    -- Same side inset as the toolbar, so every page sits off the window edge.
    local side = OneWoW_GUI:GetSpacing("SM")
    contentArea:SetPoint("TOPLEFT", row1Container, "BOTTOMLEFT", side, topOffset)
    contentArea:SetPoint("TOPRIGHT", row1Container, "BOTTOMRIGHT", -side, topOffset)
    -- Same side edges as the title bar. The grip draws over the corner.
    contentArea:SetPoint("BOTTOM", MainWindow, "BOTTOM", 0, OneWoW_GUI:GetSpacing("SM"))
end

local function RetirePin(btn)
    if not btn or not btn.Hide then return end
    if pinReorder then
        pinReorder:Detach(btn)
    end
    -- Keep retired pins under a hidden sink on MainWindow — never SetParent(nil)
    -- (orphans can keep painting) and never leave them on the visible pin row.
    btn:Hide()
    btn:EnableMouse(false)
    btn:ClearAllPoints()
    local sink = pinSink or MainWindow
    if sink then
        btn:SetParent(sink)
    end
end

local function ClearPinRow()
    if pinReorder and pinReorder.Cancel then
        pinReorder:Cancel()
    end
    for _, btn in ipairs(allPinFrames) do
        RetirePin(btn)
    end
    -- Catch any pin that escaped allPinFrames (re-entrant refresh / deferred layout).
    if row2Container and row2Container.GetChildren then
        for _, child in ipairs({ row2Container:GetChildren() }) do
            RetirePin(child)
        end
    end
    wipe(allPinFrames)
    wipe(row2Buttons)
    wipe(spilledFavorites)
end

local function EnsurePinReorder()
    if pinReorder then return pinReorder end
    pinReorder = OneWoW_GUI:CreateReorderDrag({
        getItems = function()
            return row2Buttons
        end,
        onReorder = function(from, to)
            MoveVisibleFavorite(from, to)
            UI:RefreshSubNav()
        end,
        onPickup = function(btn)
            OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_FOCUS")
        end,
        onRestore = function()
            UpdateRow2Styling()
        end,
        onHover = function(btn)
            OneWoW_GUI:BindThemeColor(btn, "border", "ACCENT_PRIMARY")
        end,
        onUnhover = function()
            UpdateRow2Styling()
        end,
    })
    return pinReorder
end

local function ResolvePinRowWidth()
    if not row2Container then return 0 end
    local w = row2Container:GetWidth() or 0
    if w > 1 then return w end
    if row1Container then
        local sm = OneWoW_GUI:GetSpacing("SM")
        local rowW = row1Container:GetWidth() or 0
        if rowW > 1 then
            return math.max(1, rowW - sm * 2)
        end
    end
    if MainWindow then
        local mw = MainWindow:GetWidth() or 0
        if mw > 1 then
            return math.max(1, mw - 80)
        end
    end
    return 0
end

local function PaintPinIcon(pin)
    local width = pin:GetWidth()
    local size = math.min(OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT - 6, math.max(1, width - 2))
    local design = OneWoW_GUI:GetIconSlot(FavoriteIconSlot(pin.moduleName, pin.subTabName))
    local canvas = OneWoW_GUI:ApplyIconDesign(pin, design, size)
    local inset = 8
    if canvas then
        canvas:ClearAllPoints()
        if width <= size + 20 then
            canvas:SetPoint("CENTER")
            pin.text:Hide()
            return
        end
        canvas:SetPoint("LEFT", pin, "LEFT", 6, 0)
        inset = size + 10
    end
    pin.text:Show()
    pin.text:ClearAllPoints()
    pin.text:SetPoint("LEFT", pin, "LEFT", inset, 0)
    pin.text:SetPoint("RIGHT", pin, "RIGHT", -8, 0)
end

local function LayoutFavoritePins(allPins)
    wipe(spilledFavorites)
    wipe(row2Buttons)

    if not row2Container or not allPins or #allPins == 0 then
        if row2Container then
            row2Container:Hide()
            UpdateContentAreaAnchors()
        end
        return
    end

    local containerWidth = ResolvePinRowWidth()
    if containerWidth <= 1 then
        -- Defer until anchors have a real width. Hide the just-created pins so a
        -- later refresh cannot leave them stacked on the row.
        for _, btn in ipairs(allPins) do
            RetirePin(btn)
        end
        wipe(allPinFrames)
        row2Container:Hide()
        UpdateContentAreaAnchors()
        if not pinLayoutPending then
            pinLayoutPending = true
            C_Timer.After(0, function()
                pinLayoutPending = false
                if isInitialized and currentModuleTab then
                    UI:RefreshSubNav()
                end
            end)
        end
        return
    end

    local reorder = EnsurePinReorder()
    local placed, spilled = OneWoW_GUI:LayoutPackedButtons(row2Container, allPins, {
        width = containerWidth,
        fill = true,
    })
    for i, btn in ipairs(placed) do
        btn:SetParent(row2Container)
        btn:EnableMouse(true)
        row2Buttons[i] = btn
        reorder:Attach(btn, i)
        PaintPinIcon(btn)
    end
    for _, spilledBtn in ipairs(spilled) do
        RetirePin(spilledBtn)
        spilledFavorites[#spilledFavorites + 1] = {
            module = spilledBtn.moduleName,
            tab = spilledBtn.subTabName,
        }
    end

    if #placed > 0 then
        row2Container:Show()
    else
        row2Container:Hide()
    end
    UpdateContentAreaAnchors()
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
    if subNavChevron then
        if showDropdown then subNavChevron:Show() else subNavChevron:Hide() end
    end
    if subNavDropdown then
        if showDropdown then subNavDropdown:Show() else subNavDropdown:Hide() end
    end
    if favoriteStar then
        if showStar then favoriteStar:Show() else favoriteStar:Hide() end
    end
end

local function FavoritePinText(page, section, disambiguate)
    if disambiguate and section ~= "" and section ~= page then
        return section .. " - " .. page
    end
    return page
end

local function BuildSpilledFavoriteItems()
    local rows = {}
    local moduleName = currentModuleTab
    for _, entry in ipairs(spilledFavorites) do
        local tabInfo = FindSectionTab(entry.module, entry.tab)
        if tabInfo and not tabInfo.disabled then
            local page = GetTabDisplayName(tabInfo)
            local text = page
            if entry.module ~= moduleName then
                text = FavoritePinText(page, SectionLabelFor(entry.module), true)
            end
            local value = entry.tab
            if entry.module ~= moduleName then
                value = FavoriteMenuValue(entry.module, entry.tab)
            end
            rows[#rows + 1] = {
                value = value,
                text = text,
                filterKey = text,
                iconAtlas = "CampCollection-icon-star",
                iconSize = 11,
            }
        end
    end
    if #rows == 0 then
        return {}
    end
    local items = { { type = "header", text = FAVORITES } }
    for _, row in ipairs(rows) do
        items[#items + 1] = row
    end
    return items
end

local function BuildSubNavItems()
    local items = {}
    local moduleName = currentModuleTab
    local tabs = GetSectionTabs(moduleName)
    local showSectionTabs = moduleName ~= "home" and #tabs > 1
    local favSet = {}
    for _, entry in ipairs(GetFavoritesList()) do
        if type(entry) == "table" and entry.module == moduleName then
            favSet[entry.tab] = true
        end
    end

    local favItems = BuildSpilledFavoriteItems()
    for _, item in ipairs(favItems) do
        items[#items + 1] = item
    end
    if #favItems > 0 and showSectionTabs then
        items[#items + 1] = { type = "divider" }
    end

    if not showSectionTabs then
        return items
    end

    for _, tabInfo in ipairs(tabs) do
        local entry = {
            value = tabInfo.name,
            text = GetTabDisplayName(tabInfo),
            filterKey = GetTabDisplayName(tabInfo),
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

--- Build from live IDs and labels so renaming, localization and reorder keep the same slots.
---@return table[]
function UI:BuildNavigationIconItems()
    local items = {
        { type = "header", text = L["HUB_NAV"] },
        { value = "core:history:back", text = BACK },
        { value = "core:history:forward", text = BROWSER_FORWARD_TOOLTIP },
        { value = "core:section:home", text = L["HOME_TAB"] },
    }
    for _, name in ipairs(sectionModuleNames) do
        tinsert(items, { value = "core:section:" .. name, text = LiveSectionLabel(name) })
    end
    tinsert(items, { value = "core:section:settings", text = SETTINGS })
    local hasFavorites = false
    for _, entry in ipairs(GetFavoritesList()) do
        local info = FindSectionTab(entry.module, entry.tab)
        if info and not info.disabled then
            if not hasFavorites then
                tinsert(items, { type = "header", text = FAVORITES })
                hasFavorites = true
            end
            tinsert(items, {
                value = FavoriteIconSlot(entry.module, entry.tab),
                text = FavoritePinText(GetTabDisplayName(info), LiveSectionLabel(entry.module), true),
            })
        end
    end
    return items
end

local function PaintSectionIcon()
    local size = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT - 8
    local design = OneWoW_GUI:GetIconSlot("core:section:" .. currentModuleTab)
    local canvas = OneWoW_GUI:ApplyIconDesign(row1Container, design, size)
    local inset = OneWoW_GUI:GetSpacing("SM")
    local gap = OneWoW_GUI:GetSpacing("XS")
    if canvas then
        canvas:ClearAllPoints()
        if sectionTabBar:IsShown() then
            canvas:SetPoint("TOPLEFT", row1Container, "TOPLEFT", inset, -(gap + 4))
        else
            canvas:SetPoint("LEFT", row1Container, "LEFT", inset, 0)
        end
        inset = inset + size + gap
    end
    if row1Container._sectionInset ~= inset then
        row1Container._sectionInset = inset
        sectionNavDropdown:ClearAllPoints()
        sectionNavDropdown:SetPoint("LEFT", row1Container, "LEFT", inset, 0)
        sectionTabBar:ClearAllPoints()
        sectionTabBar:SetPoint("TOPLEFT", row1Container, "TOPLEFT", inset, -gap)
        sectionTabBar:SetPoint("TOPRIGHT", row1Container, "TOPRIGHT", -OneWoW_GUI:GetSpacing("SM"), -gap)
    end
end

local function ApplyHubNavChrome(showDropdown, showStar)
    local useTabs = OneWoW_GUI:GetSetting("hubNav") == "tabs"
    local sm = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local tabH = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    -- Settings keeps its pages in the split list, so the page menu stays off.
    local showPages = showStar and currentModuleTab ~= "settings"

    if not useTabs or not sectionTabBar or not partTabBar then
        if sectionTabBar then sectionTabBar:Hide() end
        if partTabBar then partTabBar:Hide() end
        if row1Container then
            row1Container:SetHeight(OneWoW_GUI.Constants.GUI.ROW1_HEIGHT)
        end
        if sectionNavDropdown then sectionNavDropdown:Show() end
        SetSubNavChrome(showDropdown, showStar)
        if favoriteStar and showStar then
            favoriteStar:ClearAllPoints()
            local anchor = (showDropdown and subNavDropdown) or sectionNavDropdown
            if anchor then
                favoriteStar:SetPoint("LEFT", anchor, "RIGHT", sm, 0)
            end
        end
        return
    end

    if sectionNavDropdown then sectionNavDropdown:Hide() end
    if subNavChevron then subNavChevron:Hide() end
    if subNavDropdown then subNavDropdown:Hide() end

    local favItems = BuildSpilledFavoriteItems()
    local sectionTabs = {
        { id = "home", label = LiveSectionLabel("home") },
    }
    for _, name in ipairs(sectionModuleNames) do
        sectionTabs[#sectionTabs + 1] = { id = name, label = LiveSectionLabel(name) }
    end
    sectionTabs[#sectionTabs + 1] = { id = "settings", label = LiveSectionLabel("settings") }

    sectionTabBar:Show()
    local rowH = xs + tabH + xs
    if showPages then
        partTabBar:Show()
        rowH = xs + tabH + xs + tabH + xs
        row1Container:SetHeight(rowH)
        local partTabs = {}
        for _, tabInfo in ipairs(GetSectionTabs(currentModuleTab)) do
            partTabs[#partTabs + 1] = {
                id = tabInfo.name,
                label = GetTabDisplayName(tabInfo),
                disabled = tabInfo.disabled and true or false,
            }
        end
        local reserve = 0
        if favoriteStar then
            favoriteStar:ClearAllPoints()
            favoriteStar:SetPoint("RIGHT", partTabBar, "RIGHT", 0, 0)
            favoriteStar:SetFrameLevel((partTabBar:GetFrameLevel() or 0) + 10)
            favoriteStar:Show()
            reserve = (favoriteStar:GetWidth() or 16) + xs
        end
        sectionTabBar:SetState({
            tabs = sectionTabs,
            selected = currentModuleTab,
            extra = {},
            reserveRight = 0,
        })
        partTabBar:SetState({
            tabs = partTabs,
            selected = currentSubTab,
            extra = favItems,
            reserveRight = reserve,
        })
    elseif showStar then
        partTabBar:Hide()
        row1Container:SetHeight(rowH)
        local reserve = 0
        if favoriteStar then
            favoriteStar:ClearAllPoints()
            favoriteStar:SetPoint("RIGHT", sectionTabBar, "RIGHT", 0, 0)
            favoriteStar:SetFrameLevel((sectionTabBar:GetFrameLevel() or 0) + 10)
            favoriteStar:Show()
            reserve = (favoriteStar:GetWidth() or 16) + xs
        end
        sectionTabBar:SetState({
            tabs = sectionTabs,
            selected = currentModuleTab,
            extra = favItems,
            reserveRight = reserve,
        })
    else
        partTabBar:Hide()
        row1Container:SetHeight(rowH)
        if favoriteStar then favoriteStar:Hide() end
        sectionTabBar:SetState({
            tabs = sectionTabs,
            selected = currentModuleTab,
            extra = favItems,
            reserveRight = 0,
        })
    end
end

local function AcquirePin(index, text)
    local pin = pinPool[index]
    if pin then
        pin:SetParent(row2Container)
        pin.text:Show()
        pin:SetFitText(text)
        return pin
    end
    pin = OneWoW_GUI:CreateFitTextButton(row2Container, {
        text = text,
        height = OneWoW_GUI.Constants.GUI.ROW2_FAVORITE_HEIGHT,
        toggleable = true,
        onClick = function(myself, button)
            if button == "RightButton" then
                OneWoW_GUI:ShowIconSlotPicker(FavoriteIconSlot(myself.moduleName, myself.subTabName), { allowClear = true })
            elseif not pinReorder or not pinReorder:ShouldSuppressClick() then
                OpenFavorite(myself.moduleName, myself.subTabName)
            end
        end,
    })
    pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pin:HookScript("OnEnter", function(myself)
        if pinReorder and pinReorder:IsActive() then return end
        GameTooltip:SetOwner(myself, "ANCHOR_BOTTOM")
        local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        GameTooltip:SetText(myself._pinPage or "", tr, tg, tb)
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        if myself._pinSection and myself._pinSection ~= "" then
            GameTooltip:AddLine(myself._pinSection, sr, sg, sb, true)
        end
        GameTooltip:AddLine(L["RIGHT_CLICK_FOR_MORE_OPTIONS"], sr, sg, sb, true)
        GameTooltip:Show()
    end)
    pin:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    pinPool[index] = pin
    return pin
end

function UI:RefreshSubNav()
    if not isInitialized or refreshingSubNav then return end
    refreshingSubNav = true

    local function finish()
        refreshingSubNav = false
        UpdateWindowTitle()
    end

    local moduleName = currentModuleTab
    local tabs = GetSectionTabs(moduleName)
    local showStar = moduleName ~= "home" and #tabs > 1
    local showPageMenu = showStar and moduleName ~= "settings"

    PruneFavorites()

    if showStar then
        local tabInfo = FindSectionTab(moduleName, currentSubTab)
        local label = tabInfo and GetTabDisplayName(tabInfo) or (currentSubTab or "")
        if showPageMenu and subNavText then
            subNavText:SetText(label)
        end
        if subNavDropdown then
            subNavDropdown._activeValue = currentSubTab
        end
        if favoriteStar then
            favoriteStar:SetFavorite(currentSubTab and IsFavorited(moduleName, currentSubTab) or false)
        end
    end

    ClearPinRow()
    local shown = {}
    for _, entry in ipairs(GetFavoritesList()) do
        local info = FindSectionTab(entry.module, entry.tab)
        if info and not info.disabled then
            shown[#shown + 1] = {
                module = entry.module,
                tab = entry.tab,
                page = GetTabDisplayName(info),
                section = SectionLabelFor(entry.module),
            }
        end
    end
    local pageCount = {}
    for _, item in ipairs(shown) do
        pageCount[item.page] = (pageCount[item.page] or 0) + 1
    end

    local allPins = {}
    for index, item in ipairs(shown) do
        local text = FavoritePinText(item.page, item.section, (pageCount[item.page] or 0) > 1)
        local pin = AcquirePin(index, text)
        pin.moduleName = item.module
        pin.subTabName = item.tab
        pin._pinPage = item.page
        pin._pinSection = item.section
        allPins[#allPins + 1] = pin
        allPinFrames[#allPinFrames + 1] = pin
    end

    -- Font before measure/fit so pin widths match what players actually see.
    if #allPins > 0 then
        for _, pin in ipairs(allPins) do
            OneWoW_GUI:ApplyFontToFrame(pin)
        end
    end
    LayoutFavoritePins(allPins)

    local showDropdown = showPageMenu or #spilledFavorites > 0
    if not showPageMenu and showDropdown then
        if subNavText then
            subNavText:SetText(FAVORITES)
        end
        if subNavDropdown then
            subNavDropdown._activeValue = nil
        end
    end
    ApplyHubNavChrome(showDropdown, showStar)
    PaintSectionIcon()
    UpdateRow2Styling()
    finish()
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

-- Hub sections for the toolbar dropdown: Home, loaded modules, Settings.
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

local function UpdateSectionNavLabel()
    if sectionNavText then
        sectionNavText:SetText(SectionLabelFor(currentModuleTab))
    end
    if sectionNavDropdown then
        sectionNavDropdown._activeValue = currentModuleTab
    end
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
    UpdateSectionNavLabel()

    -- A placeholder section may have been showing; re-select so real module content loads.
    if currentModuleTab ~= "home" and currentModuleTab ~= "settings" then
        if ns.ModuleRegistry:IsRegistered(currentModuleTab) then
            UI:SelectModuleTab(currentModuleTab)
        end
    end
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
    btn._hover:SetShown(hot)
    OneWoW_GUI:BindThemeColor(btn._icon, "vertex", hot and "TEXT_PRIMARY" or "TEXT_MUTED")
    btn._icon:SetAlpha(btn._navEnabled and 1 or 0.45)
    if btn._historyCanvas then
        btn._historyCanvas:SetAlpha(btn._navEnabled and 1 or 0.45)
    end
end

local function PaintHistoryIcon(btn, slot)
    local size = btn._icon:GetWidth()
    if size <= 0 then return end
    btn._historyCanvas = OneWoW_GUI:ApplyIconDesign(btn, OneWoW_GUI:GetIconSlot(slot), size)
    btn._icon:SetShown(not btn._historyCanvas)
    PaintNavIcon(btn, btn:IsMouseOver())
end

local function RefreshHistoryIcons()
    PaintHistoryIcon(navBackBtn, "core:history:back")
    PaintHistoryIcon(navForwardBtn, "core:history:forward")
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

    UpdateSectionNavLabel()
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

    local screenW, screenH = GetScreenWidth(), GetScreenHeight()
    local db = ns.db.global
    -- mainFramePosition is optional (nil = center); not a MergeMissing default.
    local storage = db.mainFramePosition or {}
    if db.mainFrameSize and not storage.width then
        storage.width = db.mainFrameSize.width
        storage.height = db.mainFrameSize.height
        db.mainFramePosition = storage
    end
    local frameW = storage.width or C.WINDOW_WIDTH
    local frameH = storage.height or C.WINDOW_HEIGHT
    frameW = math.min(frameW, screenW)
    frameH = math.min(frameH, screenH)

    MainWindow = OneWoW_GUI:CreateLayoutFrame(UIParent, {
        name = "OneWoWMainWindow",
        width = frameW,
        height = frameH,
    })
    OneWoW_GUI:ApplyRoundChrome(MainWindow, nil, "window")

    if not OneWoW_GUI:RestoreWindowPosition(MainWindow, storage) then
        MainWindow:SetPoint("CENTER")
    end

    MainWindow:SetMovable(true)
    MainWindow:EnableMouse(true)
    MainWindow:SetClampedToScreen(true)
    MainWindow:SetFrameStrata("MEDIUM")
    MainWindow:SetToplevel(true)
    MainWindow:SetResizable(true)
    local maxW = math.min(C.MAX_WIDTH, screenW)
    local maxH = math.min(C.MAX_HEIGHT, screenH)
    MainWindow:SetResizeBounds(C.MIN_WIDTH, C.MIN_HEIGHT, maxW, maxH)
    MainWindow:SetScript("OnHide", function()
        local g = ns.db.global
        g.mainFramePosition = g.mainFramePosition or {}
        OneWoW_GUI:SaveWindowPosition(MainWindow, g.mainFramePosition)
        -- Cancel any in-flight pin drag (reparents to UIParent) and retire pins.
        ClearPinRow()
        if row2Container then
            row2Container:Hide()
        end
        pendingLeaveSnapshot = nil
        pendingCoalesceLeave = nil
        pendingCoalesceArrive = nil
        coalesceQueued = false
        UI.NavHistory.Clear()
        UI:RefreshNavButtons()
    end)
    MainWindow:Hide()

    local titleBar = OneWoW_GUI:CreateTitleBar(MainWindow, {
        showBrand = true,
        onClose = function() UI:Hide() end,
    })
    mainTitleBar = titleBar
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() MainWindow:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() MainWindow:StopMovingOrSizing() end)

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
    local navIcon = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-arrow.png"
    local function MakeNavButton(rotation, onClick)
        local btn = OneWoW_GUI:CreateChromeButton(titleBar, {
            chrome = false,
            clicks = { "LeftButtonUp" },
            onClick = onClick,
        })
        btn:SetFrameLevel(titleBar:GetFrameLevel() + 5)
        btn._titleBarIcon = true
        btn._hover = OneWoW_GUI:PaintStandardBox(btn, "BTN_NORMAL", 1, "BACKGROUND", -5)
        btn._hover:SetShown(false)
        btn._icon = btn:CreateTexture(nil, "ARTWORK")
        btn._icon:SetPoint("CENTER")
        btn._icon:SetTexture(navIcon)
        btn._icon:SetRotation(rotation)
        return btn
    end

    navForwardBtn = MakeNavButton(math.pi / 2, function() UI:GoForward() end)
    navForwardBtn:SetPoint("RIGHT", closeBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS") / 2, 0)
    AttachNavTooltip(navForwardBtn, BROWSER_FORWARD_TOOLTIP, BROWSER_FORWARD_TOOLTIP, UI.NavHistory.PeekForward)

    navBackBtn = MakeNavButton(-math.pi / 2, function() UI:GoBack() end)
    navBackBtn:SetPoint("RIGHT", navForwardBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS") / 2, 0)
    AttachNavTooltip(navBackBtn, BACK, BROWSER_BACK_TOOLTIP, UI.NavHistory.PeekBack)

    local searchBoxFrame = ns.Search:Init(titleBar, navBackBtn)
    searchBoxFrame:ClearAllPoints()
    searchBoxFrame:SetPoint("RIGHT", navBackBtn, "LEFT", -OneWoW_GUI:GetSpacing("XS"), 0)
    searchBoxFrame:SetFrameLevel(titleBar:GetFrameLevel() + 6)
    titleBar:Relayout()
    UI:RefreshNavButtons()
    -- These children are added after the first ApplyMode. The window's own
    -- title-bar menu can also change their sizes independently of Settings.
    local function SyncTitleControls()
        local shown = titleBar._mode ~= "none"
        navBackBtn:SetShown(shown)
        navForwardBtn:SetShown(shown)
        searchBoxFrame:SetShown(shown)
        if shown then RefreshHistoryIcons() end
    end
    hooksecurefunc(titleBar, "ApplyMode", SyncTitleControls)
    SyncTitleControls()

    row1Container = CreateFrame("Frame", nil, MainWindow)
    row1Container:SetHeight(C.ROW1_HEIGHT)
    row1Container:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    row1Container:SetPoint("TOPRIGHT", titleBar, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("XS"))

    row2Container = CreateFrame("Frame", nil, MainWindow)
    row2Container:SetHeight(C.ROW2_FAVORITE_HEIGHT or 22)
    row2Container:SetClipsChildren(true)
    row2Container:Hide()

    pinSink = CreateFrame("Frame", nil, MainWindow)
    pinSink:Hide()

    contentArea = CreateFrame("Frame", nil, MainWindow)
    UpdateContentAreaAnchors()

    BuildSectionList()
    sectionNavDropdown, sectionNavText = OneWoW_GUI:CreateDropdown(row1Container, {
        width = 170,
        height = 26,
        text = SectionLabelFor(currentModuleTab),
    })
    sectionNavDropdown:SetPoint("LEFT", row1Container, "LEFT", OneWoW_GUI:GetSpacing("SM"), 0)
    OneWoW_GUI:AttachFilterMenu(sectionNavDropdown, {
        searchable = false,
        menuWidth = 180,
        buildItems = function()
            return BuildSectionList()
        end,
        onSelect = function(value, displayText)
            sectionNavText:SetText(displayText)
            UI:SelectModuleTab(value)
        end,
        getActiveValue = function()
            return currentModuleTab
        end,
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
        buildItems = function()
            return BuildSubNavItems()
        end,
        onSelect = function(value, displayText)
            if TryOpenFavorite(value) then return end
            local tabInfo = FindSectionTab(currentModuleTab, value)
            if tabInfo and tabInfo.disabled then
                return
            end
            subNavText:SetText(displayText or value)
            UI:SelectSubTab(currentModuleTab, value)
        end,
        getActiveValue = function()
            return currentSubTab
        end,
    })
    subNavDropdown:Hide()

    local tabH = OneWoW_GUI.Constants.GUI.TAB_BUTTON_HEIGHT
    local tabPad = OneWoW_GUI:GetSpacing("SM")
    sectionTabBar = OneWoW_GUI:CreatePackedTabBar(row1Container, {
        height = tabH,
        menuWidth = 180,
        fill = true,
        onSelect = function(id)
            if TryOpenFavorite(id) then return end
            UI:SelectModuleTab(id)
        end,
    })
    sectionTabBar:SetPoint("TOPLEFT", row1Container, "TOPLEFT", tabPad, -OneWoW_GUI:GetSpacing("XS"))
    sectionTabBar:SetPoint("TOPRIGHT", row1Container, "TOPRIGHT", -tabPad, -OneWoW_GUI:GetSpacing("XS"))
    sectionTabBar:Hide()

    partTabBar = OneWoW_GUI:CreatePackedTabBar(row1Container, {
        height = tabH,
        menuWidth = 220,
        fill = true,
        onSelect = function(id, label)
            if TryOpenFavorite(id) then return end
            local tabInfo = FindSectionTab(currentModuleTab, id)
            if tabInfo and tabInfo.disabled then return end
            if subNavText then
                subNavText:SetText(label or id)
            end
            UI:SelectSubTab(currentModuleTab, id)
        end,
    })
    partTabBar:SetPoint("TOPLEFT", sectionTabBar, "BOTTOMLEFT", 0, -OneWoW_GUI:GetSpacing("XS"))
    partTabBar:SetPoint("TOPRIGHT", sectionTabBar, "BOTTOMRIGHT", 0, -OneWoW_GUI:GetSpacing("XS"))
    partTabBar:Hide()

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

    -- Pin row anchors to the toolbar, not the title-bar search box.
    local row2Gap = OneWoW_GUI:GetSpacing("XS")
    row2Container:ClearAllPoints()
    row2Container:SetPoint("TOP", row1Container, "BOTTOM", 0, -row2Gap)
    row2Container:SetPoint("LEFT", row1Container, "LEFT", OneWoW_GUI:GetSpacing("SM"), 0)
    row2Container:SetPoint("RIGHT", row1Container, "RIGHT", -OneWoW_GUI:GetSpacing("SM"), 0)

    local refreshingPinRow = false
    row2Container:SetScript("OnSizeChanged", function()
        if not isInitialized or refreshingPinRow or refreshingSubNav then return end
        refreshingPinRow = true
        UI:RefreshSubNav()
        refreshingPinRow = false
    end)

    UI:BuildSettingsTabs()

    OneWoW_GUI:CreateResizeGrip(MainWindow, {
        onMouseUp = function()
            MainWindow:StopMovingOrSizing()
            local sw, sh = GetScreenWidth(), GetScreenHeight()
            local w, h = MainWindow:GetWidth(), MainWindow:GetHeight()
            if w > sw then MainWindow:SetWidth(sw) end
            if h > sh then MainWindow:SetHeight(sh) end
        end,
    })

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
    OneWoW_GUI:RegisterIconDesignCallback(MainWindow, function()
        RefreshHistoryIcons()
        PaintSectionIcon()
        for _, pin in ipairs(row2Buttons) do
            PaintPinIcon(pin)
        end
    end)

    local lastTab = ns.db.global.lastModuleTab
    if not IsValidSection(lastTab) then
        lastTab = "home"
    end

    UI:SelectModuleTab(lastTab)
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
            UI:SelectModuleTab(moduleName, targetSub)
        else
            -- Init selects the last tab while the window is still hidden; refit pins now.
            UI:RefreshSubNav()
        end
        UI:RefreshNavButtons()
    end
end

function UI:Hide()
    ClearPinRow()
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
    icon:SetTexture(OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\neutral-large.png")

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
    icon:SetTexture(OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\neutral-large.png")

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
    local screenW, screenH = GetScreenWidth(), GetScreenHeight()
    local defW = math.min(C.WINDOW_WIDTH, screenW)
    local defH = math.min(C.WINDOW_HEIGHT, screenH)
    ns.db.global.mainFrameSize = { width = defW, height = defH }
    ns.db.global.mainFramePosition = nil
    if MainWindow then
        MainWindow:SetSize(defW, defH)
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
    UpdateRow2Styling()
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
    UpdateSectionNavLabel()
    UpdateWindowTitle()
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
