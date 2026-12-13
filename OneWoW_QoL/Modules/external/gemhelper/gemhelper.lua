local _, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local GUI = OneWoW_GUI.Constants.GUI
local SPACING = OneWoW_GUI.Constants.SPACING
local PANEL_WIDTH = 280
local MAX_ROWS = 8

local BAGS = {
    Enum.BagIndex.Backpack,
    Enum.BagIndex.Bag_1,
    Enum.BagIndex.Bag_2,
    Enum.BagIndex.Bag_3,
    Enum.BagIndex.Bag_4,
    Enum.BagIndex.ReagentBag,
}

-- Colored gems also go in a prismatic socket. Special gems do not.
local COLOR_SOCKET = {
    Red = true,
    Blue = true,
    Yellow = true,
}

local GEM_TEXT_FITS = {
    [GEM_TEXT_RED] = { Red = true, Prismatic = true },
    [GEM_TEXT_BLUE] = { Blue = true, Prismatic = true },
    [GEM_TEXT_YELLOW] = { Yellow = true, Prismatic = true },
    [GEM_TEXT_PURPLE] = { Red = true, Blue = true, Prismatic = true },
    [GEM_TEXT_GREEN] = { Blue = true, Yellow = true, Prismatic = true },
    [GEM_TEXT_ORANGE] = { Red = true, Yellow = true, Prismatic = true },
    [GEM_TEXT_PRISMATIC] = { Red = true, Yellow = true, Blue = true, Prismatic = true },
    [GEM_TEXT_META] = { Meta = true },
    [GEM_TEXT_COGWHEEL] = { Cogwheel = true },
    [GEM_TEXT_HYDRAULIC] = { Hydraulic = true },
    [GEM_TEXT_PRIMORDIAL] = { Primordial = true },
    [GEM_TEXT_PUNCHCARDBLUE] = { PunchcardBlue = true },
    [GEM_TEXT_PUNCHCARDRED] = { PunchcardRed = true },
    [GEM_TEXT_PUNCHCARDYELLOW] = { PunchcardYellow = true },
    [GEM_TEXT_TINKER] = { Tinker = true },
}

-- Cut stat gems have no "matches a socket" line. They fit a prismatic socket.
local PRISMATIC_SUBCLASS = {
    [Enum.ItemGemSubclass.Intellect] = true,
    [Enum.ItemGemSubclass.Agility] = true,
    [Enum.ItemGemSubclass.Strength] = true,
    [Enum.ItemGemSubclass.Stamina] = true,
    [Enum.ItemGemSubclass.Spirit] = true,
    [Enum.ItemGemSubclass.Criticalstrike] = true,
    [Enum.ItemGemSubclass.Mastery] = true,
    [Enum.ItemGemSubclass.Haste] = true,
    [Enum.ItemGemSubclass.Versatility] = true,
    [Enum.ItemGemSubclass.Multiplestats] = true,
}

local function PlainLine(text)
    if type(text) ~= "string" then
        return nil
    end
    if not text:find("|", 1, true) then
        return text
    end
    return text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function AddFit(fits, socketType)
    if type(socketType) ~= "string" or socketType == "" then
        return
    end
    fits[socketType] = true
    if COLOR_SOCKET[socketType] then
        fits.Prismatic = true
    end
end

local function Matches(fits, openTypes)
    for socketType in pairs(openTypes) do
        if fits[socketType] then
            return true
        end
    end
    return false
end

--- nil means the gem tooltip is not ready yet.
local function GemFits(bag, slot, subClassID, openTypes)
    local fits = {}
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    local lines = data and data.lines
    if lines then
        for _, line in ipairs(lines) do
            if line.socketType then
                AddFit(fits, line.socketType)
            end
            local plain = PlainLine(line.leftText)
            local mapped = plain and GEM_TEXT_FITS[plain]
            if mapped then
                for socketType in pairs(mapped) do
                    fits[socketType] = true
                end
            end
        end
    end
    if not next(fits) then
        if not lines then
            return nil
        end
        if PRISMATIC_SUBCLASS[subClassID] then
            fits.Prismatic = true
        end
    end
    return Matches(fits, openTypes)
end

--- Empty sockets win. If every socket already holds a gem, list gems for those types so a gem can be replaced.
local function OpenSocketTypes()
    local numSockets = C_ItemSocketInfo.GetNumSockets()
    if numSockets < 1 then
        return nil
    end
    local empty = {}
    local all = {}
    local emptyCount = 0
    for i = 1, numSockets do
        local socketType = C_ItemSocketInfo.GetSocketTypes(i)
        if socketType and socketType ~= "" then
            all[socketType] = true
            local existingName = C_ItemSocketInfo.GetExistingSocketInfo(i)
            local newName = C_ItemSocketInfo.GetNewSocketInfo(i)
            if not existingName and not newName then
                empty[socketType] = true
                emptyCount = emptyCount + 1
            end
        end
    end
    if emptyCount > 0 then
        return empty
    end
    if next(all) then
        return all
    end
    return nil
end

function M:HideList()
    if self._panel then
        self._panel:Hide()
    end
end

function M:Anchor()
    local host = ItemSocketingFrame
    local panel = self._panel
    panel:ClearAllPoints()
    local gap = GUI.PANEL_GAP
    local right = host:GetRight()
    local room = right and (GetScreenWidth() - right) or (panel:GetWidth() + gap)
    if room >= panel:GetWidth() + gap then
        panel:SetPoint("TOPLEFT", host, "TOPRIGHT", gap, 0)
    else
        panel:SetPoint("TOPRIGHT", host, "TOPLEFT", -gap, 0)
    end
    panel:SetParent(UIParent)
    panel:SetFrameStrata("DIALOG")
    panel:SetFrameLevel(200)
    panel:SetToplevel(true)
end

function M:Layout()
    local panel = self._panel
    local pad = GUI.PADDING
    local textW = PANEL_WIDTH - pad * 2
    self._title:SetWidth(textW)
    local titleText = L["GEMHELPER_TITLE"]
    self._title:SetText(titleText)
    self._title:SetText(titleText)
    local titleH = self._title:GetStringHeight()
    if not titleH or titleH < 1 then
        titleH = GUI.BUTTON_HEIGHT
    end
    local header = pad + titleH + SPACING.SM
    local listH
    if #self._gems == 0 then
        self._emptyText:Show()
        self._scroll:Hide()
        self._emptyText:ClearAllPoints()
        self._emptyText:SetWidth(textW)
        self._emptyText:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -header)
        local emptyText = L["GEMHELPER_EMPTY"]
        self._emptyText:SetText(emptyText)
        self._emptyText:SetText(emptyText)
        local emptyH = self._emptyText:GetStringHeight()
        if not emptyH or emptyH < 1 then
            emptyH = GUI.BUTTON_HEIGHT
        end
        listH = emptyH
    else
        self._emptyText:Hide()
        self._scroll:Show()
        local contentH = self._contentHeight or 1
        local maxH = MAX_ROWS * GUI.BUTTON_HEIGHT + (MAX_ROWS - 1) * SPACING.XS
        listH = contentH
        if listH > maxH then
            listH = maxH
        end
        self._scrollContent:SetHeight(contentH)
    end
    panel:SetHeight(header + listH + pad)
    local side = pad - SPACING.SM
    self._body:ClearAllPoints()
    self._body:SetPoint("TOPLEFT", panel, "TOPLEFT", side, -header)
    self._body:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -side, pad)
end

-- Insets match CreateListRowBasic: left 10, gap 4, value right 8.
local LABEL_LEFT = 10
local LABEL_GAP = 4
local LABEL_RIGHT = 8

local function ListWidth()
    local pad = GUI.PADDING
    local side = pad - SPACING.SM
    local edge = SPACING.SM
    return PANEL_WIDTH - (side * 2) - (edge * 2)
end

local function ApplyGemRow(row, name, count, rowWidth)
    local valueW = 0
    if count and count > 1 then
        row.valueText:SetText(count)
        row.valueText:Show()
        valueW = row.valueText:GetStringWidth() or 0
        if valueW < 1 then
            valueW = 12
        end
    else
        row.valueText:SetText("")
        row.valueText:Hide()
    end
    local labelW = rowWidth - LABEL_LEFT - LABEL_GAP - valueW - LABEL_RIGHT
    if labelW < 40 then
        labelW = 40
    end
    row.label:ClearAllPoints()
    row.label:SetPoint("LEFT", row, "LEFT", LABEL_LEFT, 0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(true)
    row.label:SetWidth(labelW)
    row.label:SetText(name)
    row.label:SetText(name)
    local textH = row.label:GetStringHeight()
    if not textH or textH < 1 then
        textH = GUI.BUTTON_HEIGHT
    end
    local h = GUI.BUTTON_HEIGHT
    if textH + SPACING.SM > h then
        h = textH + SPACING.SM
    end
    row:SetHeight(h)
    return h
end

local function BuildGemRow(parent, index)
    local row = OneWoW_GUI:CreateListRowBasic(parent, {
        height = GUI.BUTTON_HEIGHT,
        label = "",
        zebraIndex = index,
        showValueText = true,
        valueText = "",
        onClick = function(myself, button)
            if button and button ~= "LeftButton" then
                return
            end
            if not myself.bag then
                return
            end
            C_Container.PickupContainerItem(myself.bag, myself.slot)
        end,
    })
    row:HookScript("OnEnter", function(myself)
        if not myself.bag then
            return
        end
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        GameTooltip:SetBagItem(myself.bag, myself.slot)
        GameTooltip:Show()
    end)
    row:HookScript("OnLeave", GameTooltip_Hide)
    return row
end

function M:AcquireRow(index)
    local row = self._rows[index]
    if row then
        return row
    end
    row = BuildGemRow(self._scrollContent, index)
    self._rows[index] = row
    return row
end

function M:LayoutRows()
    local rowW = ListWidth()
    self._scrollContent:SetWidth(rowW)
    local y = 0
    local gems = self._gems
    for i = 1, #gems do
        local gem = gems[i]
        local row = self:AcquireRow(i)
        row.bag = gem.bag
        row.slot = gem.slot
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", self._scrollContent, "TOPLEFT", 0, -y)
        row:SetPoint("TOPRIGHT", self._scrollContent, "TOPRIGHT", 0, -y)
        row:SetWidth(rowW)
        local h = ApplyGemRow(row, gem.name, gem.count, rowW)
        row:Show()
        y = y + h
        if i < #gems then
            y = y + SPACING.XS
        end
    end
    for i = #gems + 1, #self._rows do
        local row = self._rows[i]
        row.bag = nil
        row.slot = nil
        row:Hide()
    end
    self._contentHeight = y > 0 and y or 1
end

function M:QueueRefresh()
    if self._refreshQueued then
        return
    end
    self._refreshQueued = true
    local token = self._refreshToken
    C_Timer.After(0, function()
        self._refreshQueued = false
        if not self._enabled or token ~= self._refreshToken then
            return
        end
        if self._panel and self._panel:IsShown() then
            self:ShowList()
        end
    end)
end

function M:QueueItem(bag, slot)
    local item = Item:CreateFromBagAndSlot(bag, slot)
    if item:IsItemEmpty() or item:IsItemDataCached() then
        return
    end
    local token = self._refreshToken
    item:ContinueOnItemLoad(function()
        if not self._enabled or token ~= self._refreshToken then
            return
        end
        self:QueueRefresh()
    end)
end

function M:CollectGems()
    wipe(self._gems)
    local openTypes = OpenSocketTypes()
    if not openTypes then
        return
    end
    for i = 1, #BAGS do
        local bag = BAGS[i]
        local slots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(info.itemID)
                if not classID then
                    self:QueueItem(bag, slot)
                elseif classID == Enum.ItemClass.Gem then
                    local name = info.itemName
                    if name == "" then
                        name = C_Item.GetItemNameByID(info.itemID)
                    end
                    if not name or name == "" then
                        self:QueueItem(bag, slot)
                    else
                        local fit = GemFits(bag, slot, subClassID, openTypes)
                        if fit == nil then
                            self:QueueItem(bag, slot)
                        elseif fit then
                            tinsert(self._gems, {
                                name = name,
                                bag = bag,
                                slot = slot,
                                count = info.stackCount,
                            })
                        end
                    end
                end
            end
        end
    end
    sort(self._gems, function(a, b)
        if a.name ~= b.name then
            return a.name < b.name
        end
        if a.bag ~= b.bag then
            return a.bag < b.bag
        end
        return a.slot < b.slot
    end)
end

function M:ShowList()
    if not self._enabled then
        return
    end
    if not ns.ModuleRegistry:GetToggleValue("gemhelper", "showList") then
        self:HideList()
        return
    end
    self._refreshToken = (self._refreshToken or 0) + 1
    self._title:SetText(L["GEMHELPER_TITLE"])
    self._emptyText:SetText(L["GEMHELPER_EMPTY"])
    self:CollectGems()
    self:LayoutRows()
    self:Layout()
    if ItemSocketingFrame and ItemSocketingFrame:IsShown() then
        self:Anchor()
        self._panel:Show()
    end
end

function M:OnSocketActivity()
    self:EnsureHooks()
    if self._enabled
        and ItemSocketingFrame
        and ItemSocketingFrame:IsShown()
        and ns.ModuleRegistry:GetToggleValue("gemhelper", "showList")
        and C_ItemSocketInfo.GetNumSockets() > 0 then
        self:ShowList()
    else
        self:HideList()
    end
end

function M:EnsureHooks()
    if self._hostHooked or not ItemSocketingFrame then
        return
    end
    self._hostHooked = true
    ItemSocketingFrame:HookScript("OnShow", function()
        if self._enabled then
            self:OnSocketActivity()
        end
    end)
    ItemSocketingFrame:HookScript("OnHide", function()
        self:HideList()
    end)
end

function M:EnsureLocale()
    if self._localeApplied then
        return
    end
    self._localeApplied = true
    OneWoW.Locale:OnApply(function()
        if self._enabled and self._panel and self._panel:IsShown() then
            self:ShowList()
        end
    end)
end

function M:EnsurePanel()
    if self._panel then
        return
    end
    self._gems = {}
    self._rows = {}
    self._refreshToken = 0

    local panel = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_QoL_GemHelper",
        width = PANEL_WIDTH,
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        shadow = true,
        borderColor = "BORDER_DEFAULT",
    })
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    panel:Hide()
    self._panel = panel

    local title = OneWoW_GUI:CreateFS(panel, 14)
    title:SetPoint("TOPLEFT", panel, "TOPLEFT", GUI.PADDING, -GUI.PADDING)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(true)
    title:SetWidth(PANEL_WIDTH - GUI.PADDING * 2)
    local titleText = L["GEMHELPER_TITLE"]
    title:SetText(titleText)
    title:SetText(titleText)
    OneWoW_GUI:BindThemeColor(title, "text", "TEXT_PRIMARY")
    self._title = title

    local emptyText = OneWoW_GUI:CreateFS(panel, 12)
    emptyText:SetJustifyH("LEFT")
    emptyText:SetWordWrap(true)
    emptyText:SetWidth(PANEL_WIDTH - GUI.PADDING * 2)
    local emptyLabel = L["GEMHELPER_EMPTY"]
    emptyText:SetText(emptyLabel)
    emptyText:SetText(emptyLabel)
    OneWoW_GUI:BindThemeColor(emptyText, "text", "TEXT_MUTED")
    emptyText:Hide()
    self._emptyText = emptyText

    local body = OneWoW_GUI:CreateLayoutFrame(panel, {})
    self._body = body
    local scroll, content = OneWoW_GUI:CreateScrollFrame(body, { name = "OneWoW_QoL_GemHelperScroll" })
    self._scroll = scroll
    self._scrollContent = content

    OneWoW_GUI:RegisterFontRoot(panel, function()
        if not self._panel or not self._panel:IsShown() then
            return
        end
        self:LayoutRows()
        self:Layout()
    end)

    self._eventFrame = CreateFrame("Frame")
    self._eventFrame:SetScript("OnEvent", function(_, event)
        if event == "SOCKET_INFO_CLOSE" then
            self:HideList()
        else
            self:OnSocketActivity()
        end
    end)
end

function M:OpenPanel()
    self:EnsurePanel()
    if self._enabled
        and ItemSocketingFrame
        and ItemSocketingFrame:IsShown()
        and ns.ModuleRegistry:GetToggleValue("gemhelper", "showList") then
        self:ShowList()
        return
    end
    self._title:SetText(L["GEMHELPER_TITLE"])
    self._emptyText:SetText(L["GEMHELPER_EMPTY"])
    wipe(self._gems)
    self:LayoutRows()
    self:Layout()
    self._panel:ClearAllPoints()
    self._panel:SetParent(UIParent)
    self._panel:SetPoint("CENTER")
    self._panel:SetFrameStrata("DIALOG")
    self._panel:SetFrameLevel(200)
    self._panel:SetToplevel(true)
    self._panel:Show()
end

function M:CreateSampleRow(parent)
    local row = BuildGemRow(parent, 1)
    local rowW = ListWidth()
    row:SetWidth(rowW)
    ApplyGemRow(row, L["GEMHELPER_TITLE"], 2, rowW)
    return row
end

function M:OnEnable()
    self._enabled = true
    self:EnsurePanel()
    self:EnsureHooks()
    self:EnsureLocale()
    self._eventFrame:RegisterEvent("SOCKET_INFO_UPDATE")
    self._eventFrame:RegisterEvent("SOCKET_INFO_CLOSE")
    OneWoW.Inventory.RegisterDirtyCallback("QoL_gemhelper", function()
        if self._enabled then
            self:OnSocketActivity()
        end
    end)
    if ItemSocketingFrame and ItemSocketingFrame:IsShown() then
        self:OnSocketActivity()
    end
end

function M:OnDisable()
    self._enabled = false
    OneWoW.Inventory.UnregisterCallback("QoL_gemhelper")
    if self._eventFrame then
        self._eventFrame:UnregisterAllEvents()
    end
    self:HideList()
end

function M:OnToggle(toggleId, value)
    if toggleId ~= "showList" then
        return
    end
    if value and self._enabled and ItemSocketingFrame and ItemSocketingFrame:IsShown() then
        self:ShowList()
    else
        self:HideList()
    end
end
