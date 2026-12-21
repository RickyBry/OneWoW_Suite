-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local Constants = OneWoW_GUI.Constants
local noop = OneWoW_GUI.noop

local pairs, ipairs = pairs, ipairs
local floor, ceil = math.floor, math.ceil
local min, max = math.min, math.max
local abs = math.abs
local CreateFrame = CreateFrame

-- Every title bar. The Display setting shows or hides the fill. Weak keys so a
-- discarded window drops out.
OneWoW_GUI._titleBarFills = OneWoW_GUI._titleBarFills or setmetatable({}, { __mode = "k" })

function OneWoW_GUI:ApplyTitleBarFill(bar)
    local box = self._titleBarFills[bar]
    if not box then return end
    if bar._mode == "none" then
        box:SetShown(false)
        return
    end
    if self:GetSetting("titleBarFill") == true then
        if bar._fillOverride then
            box:SetRGBA(bar._fillR, bar._fillG, bar._fillB, bar._fillA or 1)
        else
            box:SetFillKey("TITLEBAR_BG")
        end
        box:SetShown(true)
    else
        box:SetShown(false)
    end
end

function OneWoW_GUI:ApplyTitleBarFills()
    for bar in pairs(self._titleBarFills) do
        self:ApplyTitleBarFill(bar)
    end
end

function OneWoW_GUI:ApplyTitleBarModes()
    for bar in pairs(self._titleBarFills) do
        if bar.ApplyMode then
            bar:ApplyMode()
        end
    end
end

--- Grow a top-anchored strip to fit its shown children. Tabs should not
--- hardcode the bar height; font size and a second row change the need.
---@param frame Frame
---@param pad number|nil space under the lowest child
function OneWoW_GUI:FitToChildren(frame, pad)
    if not frame or frame._fitting then
        return
    end
    pad = pad or 10
    local top = frame:GetTop()
    if not top then
        return
    end
    local lowest = top
    local any = false
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsShown() then
            local bot = child:GetBottom()
            if bot and bot < lowest then
                lowest = bot
                any = true
            end
        end
    end
    if not any then
        return
    end
    local desired = math.ceil((top - lowest) + pad)
    if desired < 28 then
        return
    end
    if math.abs((frame:GetHeight() or 0) - desired) <= 0.5 then
        return
    end
    frame._fitting = true
    frame:SetHeight(desired)
    frame._fitting = false
end

--- Keep fitting after show, font changes, and children resizing.
---@param frame Frame
---@param pad number|nil
function OneWoW_GUI:WatchFitToChildren(frame, pad)
    local function watch(child)
        if not child or child._onewowFitWatch then
            return
        end
        child._onewowFitWatch = true
        child:HookScript("OnSizeChanged", function()
            OneWoW_GUI:FitToChildren(frame, pad)
        end)
        child:HookScript("OnShow", function()
            OneWoW_GUI:FitToChildren(frame, pad)
        end)
        child:HookScript("OnHide", function()
            OneWoW_GUI:FitToChildren(frame, pad)
        end)
    end
    local function scan()
        for _, child in ipairs({ frame:GetChildren() }) do
            watch(child)
        end
        OneWoW_GUI:FitToChildren(frame, pad)
    end
    frame:HookScript("OnShow", function()
        C_Timer.After(0, scan)
    end)
    self:AddFontReflow(frame, function()
        C_Timer.After(0, scan)
    end)
    if (frame:GetHeight() or 0) < 1 then
        frame:SetHeight(36)
    end
    C_Timer.After(0, scan)
end

function OneWoW_GUI:WindowTitleBarMode(window)
    local name = window and window.GetName and window:GetName()
    local modes = self._settingsDB and self._settingsDB.titleBarModes
    local saved = name and modes and modes[name]
    if saved == "normal" or saved == "thin" or saved == "none" then
        return saved
    end
    return self:GetSetting("titleBarMode")
end

function OneWoW_GUI:SetWindowTitleBarMode(window, mode)
    if mode ~= "normal" and mode ~= "none" then
        mode = "thin"
    end
    local name = window and window.GetName and window:GetName()
    if not name or name == "" then
        return mode
    end
    local db = self._settingsDB
    if not db.titleBarModes then
        db.titleBarModes = {}
    end
    if mode == self:GetSetting("titleBarMode") then
        db.titleBarModes[name] = nil
    else
        db.titleBarModes[name] = mode
    end
    return mode
end


--- Round chrome bar for window toolbars. Addon code uses this instead of a
--- private BackdropTemplate. `shadow` defaults to true.
---@param parent Frame
---@param options? {name?:string, height?:number, bgColor?:string, borderColor?:string, shadow?:boolean}
---@return Frame
function OneWoW_GUI:CreateChromeBar(parent, options)
    options = options or {}
    local shadow = options.shadow
    if shadow == nil then shadow = true end
    return self:CreateFrame(parent, {
        name = options.name,
        height = options.height,
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = options.bgColor or "BG_TERTIARY",
        borderColor = options.borderColor or "BORDER_SUBTLE",
        shadow = shadow,
    })
end

function OneWoW_GUI:CreateFilterBar(parent, config)
    config = config or {}
    local height = config.height or 40
    local anchorBelow = config.anchorBelow
    local offset = config.offset or -5

    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    if anchorBelow then
        bar:SetPoint("TOPLEFT", anchorBelow, "BOTTOMLEFT", 0, offset)
        bar:SetPoint("TOPRIGHT", anchorBelow, "BOTTOMRIGHT", 0, offset)
    else
        bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, offset)
        bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, offset)
    end
    bar:SetHeight(height)
    OneWoW_GUI:ApplyRoundChrome(bar, Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(bar, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(bar, "border", "BORDER_DEFAULT")

    return bar
end

function OneWoW_GUI:CreateSortControls(parent, options)
    options = options or {}
    local sortFields   = options.sortFields   or {}
    local defaultField = options.defaultField or (sortFields[1] and sortFields[1].key) or ""
    local defaultAsc   = options.defaultAsc ~= false
    local onChange     = options.onChange or noop
    local dropWidth    = options.dropdownWidth or 110

    local state = { field = defaultField, ascending = defaultAsc }

    local dropdown, textFS = self:CreateDropdown(parent, { width = dropWidth, height = 25 })

    local function RefreshDropText()
        for _, f in ipairs(sortFields) do
            if f.key == state.field then
                textFS:SetText(f.label)
                break
            end
        end
    end
    RefreshDropText()
    dropdown._activeValue = defaultField

    self:AttachFilterMenu(dropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for _, f in ipairs(sortFields) do
                items[#items + 1] = { text = f.label, value = f.key }
            end
            return items
        end,
        onSelect = function(value, label)
            state.field = value
            textFS:SetText(label)
            dropdown._activeValue = value
            onChange(state.field, state.ascending)
        end,
        getActiveValue = function() return state.field end,
    })

    local sortIcon = Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\sort.png"
    local dirBtn = CreateFrame("Button", nil, parent)
    dirBtn:SetSize(24, 25)

    local function PaintSortDir()
        dirBtn:SetNormalTexture(sortIcon)
        dirBtn:SetPushedTexture(sortIcon)
        dirBtn:SetHighlightTexture(sortIcon)
        -- Native art is the long bar on top. Flip it when the list runs ascending.
        local top, bottom = 0, 1
        if state.ascending then
            top, bottom = 1, 0
        end
        local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        for _, tex in ipairs({
            dirBtn:GetNormalTexture(),
            dirBtn:GetPushedTexture(),
            dirBtn:GetHighlightTexture(),
        }) do
            tex:SetTexCoord(0, 1, top, bottom)
            tex:SetVertexColor(r, g, b)
        end
        dirBtn:GetHighlightTexture():SetAlpha(0.5)
    end
    self:BindThemePainter(dirBtn, function()
        PaintSortDir()
    end)

    dirBtn:SetScript("OnClick", function()
        state.ascending = not state.ascending
        PaintSortDir()
        onChange(state.field, state.ascending)
    end)

    local handle = { dropdown = dropdown, dirBtn = dirBtn }

    function handle:GetSort()
        return state.field, state.ascending
    end

    function handle:SetSort(field, ascending)
        state.field     = field
        state.ascending = ascending ~= false
        dropdown._activeValue = field
        RefreshDropText()
        PaintSortDir()
    end

    return handle
end

function OneWoW_GUI:CreateHeader(parent, options)
    options = options or {}
    local text = options.text or ""
    local yOffset = options.yOffset or -OneWoW_GUI:GetSpacing("MD")
    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    OneWoW_GUI:SetFontBaseSize(header, 16)
    OneWoW_GUI:SafeSetFont(header, OneWoW_GUI:GetFont(), 16)
    header:SetPoint("TOPLEFT", OneWoW_GUI:GetSpacing("MD"), yOffset)
    header:SetText(text)
    OneWoW_GUI:BindThemeColor(header, "text", "ACCENT_PRIMARY")
    return header
end

function OneWoW_GUI:CreateDivider(parent, options)
    options = options or {}
    local yOffset = options.yOffset or 0
    local divider = parent:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1)
    divider:SetPoint("LEFT", OneWoW_GUI:GetSpacing("MD"), 0)
    divider:SetPoint("RIGHT", -OneWoW_GUI:GetSpacing("MD"), 0)
    divider:SetPoint("TOP", 0, yOffset)
    OneWoW_GUI:BindThemeColor(divider, "texture", "BORDER_SUBTLE")
    return divider
end

--- A 1px line in its own row, so a vertical stack can separate one block from the next.
---@param parent Frame
---@return Frame
function OneWoW_GUI:CreateStackDivider(parent)
    local gap = self:SettingsPageGap()
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetHeight(gap)
    local line = holder:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("LEFT", holder, "LEFT", 0, 0)
    line:SetPoint("RIGHT", holder, "RIGHT", 0, 0)
    line:SetPoint("CENTER", holder, "CENTER", 0, 0)
    self:BindThemeColor(line, "texture", "BORDER_SUBTLE")
    function holder:GetMeasuredHeight()
        return gap
    end
    return holder
end

function OneWoW_GUI:CreateSection(parent, options)
    options = options or {}
    local title = options.title or ""
    local yOffset = options.yOffset or 0
    local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(header, 12)
    OneWoW_GUI:SafeSetFont(header, OneWoW_GUI:GetFont(), 12)
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", OneWoW_GUI:GetSpacing("MD"), yOffset)
    header:SetText(title)
    OneWoW_GUI:BindThemeColor(header, "text", "ACCENT_SECONDARY")
    yOffset = yOffset - header:GetStringHeight() - 6

    local divider = parent:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1)
    divider:SetPoint("TOPLEFT", parent, "TOPLEFT", OneWoW_GUI:GetSpacing("MD"), yOffset)
    divider:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -OneWoW_GUI:GetSpacing("MD"), yOffset)
    OneWoW_GUI:BindThemeColor(divider, "texture", "BORDER_SUBTLE")
    yOffset = yOffset - 10

    return yOffset
end

--- Parent the gear to the window so hiding the title bar never hides the button.
---@param parent Frame
---@param options? {onClick?: fun(button:Button)}
---@return Button
function OneWoW_GUI:CreateSettingsButton(parent, options)
    local button = self:CreateIconButton(parent, {
        iconTexture = Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\settings.png",
        tooltipTitle = SETTINGS,
        tooltipAnchor = "ANCHOR_TOP",
        onClick = options and options.onClick,
    })
    self:BindThemeColor(button.icon, "vertex", "ACCENT_PRIMARY")
    self:BindThemeColor(button:GetPushedTexture(), "vertex", "ACCENT_PRIMARY")
    return button
end

function OneWoW_GUI:CreateTitleBar(parent, options)
    options = options or {}
    local title = options.title or ""
    local height = options.height or Constants.GUI.TITLEBAR_HEIGHT
    if height < 36 then height = 36 end
    local onClose = options.onClose
    local interactive = options.interactive ~= false
    local showBrand = options.showBrand ~= false
    local GAP = 8

    local titleBg = CreateFrame("Frame", nil, parent)
    -- 1px from the window edge. Callers leave these anchors in place.
    titleBg:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
    titleBg:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -1)
    titleBg:SetHeight(height)
    titleBg._baseHeight = height
    titleBg:SetFrameLevel(parent:GetFrameLevel() + 1)

    local box = OneWoW_GUI:PaintRoundBox(titleBg, 1, nil, 1, "BACKGROUND", -6)
    box:SetFillKey("TITLEBAR_BG")
    OneWoW_GUI._titleBarFills[titleBg] = box

    local function LayoutTitleFill()
        OneWoW_GUI:LayoutCornerCap(titleBg, box)
    end
    LayoutTitleFill()
    parent:HookScript("OnSizeChanged", function()
        LayoutTitleFill()
    end)

    OneWoW_GUI:ApplyTitleBarFill(titleBg)
    OneWoW_GUI:BindThemePainter(titleBg, function(bar)
        OneWoW_GUI:ApplyTitleBarFill(bar)
    end)

    function titleBg:SetBackdropColor(r, g, b, a)
        self._fillOverride = true
        self._fillR, self._fillG, self._fillB, self._fillA = r, g, b, a or 1
        OneWoW_GUI:ApplyTitleBarFill(self)
    end

    function titleBg:GetBackdropColor()
        if self._fillOverride then
            return self._fillR, self._fillG, self._fillB, self._fillA
        end
        return OneWoW_GUI:GetThemeColor("TITLEBAR_BG")
    end

    function titleBg:SetBackdropBorderColor() end

    function titleBg:GetBackdropBorderColor()
        return 0, 0, 0, 0
    end

    function titleBg:SetBackdrop() end

    local factionTheme = options.factionTheme
    if not factionTheme then
        factionTheme = self:GetSetting("minimap.theme") or "horde"
    end
    titleBg._factionTheme = factionTheme

    if showBrand then
        local brand = CreateFrame("Frame", nil, titleBg)
        brand:SetPoint("TOPLEFT", titleBg, "TOPLEFT", 0, 0)
        brand:SetPoint("BOTTOMLEFT", titleBg, "BOTTOMLEFT", 0, 0)
        titleBg._brand = brand

        local brandIcon = brand:CreateTexture(nil, "OVERLAY")
        brandIcon:SetSize(28, 28)
        brandIcon:SetPoint("LEFT", brand, "LEFT", GAP, 0)
        brandIcon:SetTexture(self:GetBrandIcon(factionTheme))
        titleBg.brandIcon = brandIcon

        if not options.factionTheme then
            self:RegisterSettingsCallback("OnIconThemeChanged", titleBg, function(owner)
                local tex = OneWoW_GUI:GetBrandIcon(
                    OneWoW_GUI:GetSetting("minimap.theme") or "horde")
                owner.brandIcon:SetTexture(tex)
                if owner._dock and owner._dock.icon then
                    owner._dock.icon:SetTexture(tex)
                end
            end)
        end

        local brandText = OneWoW_GUI:CreateFS(brand, 12)
        brandText:SetPoint("LEFT", brandIcon, "RIGHT", 6, 0)
        brandText:SetJustifyH("LEFT")
        brandText:SetWordWrap(false)
        brandText:SetText(Constants.BRAND_NAME)
        OneWoW_GUI:BindThemeColor(brandText, "text", "TEXT_PRIMARY")
        titleBg._brandText = brandText

        local textW = brandText:GetStringWidth() or 0
        if textW < 8 then textW = 52 end
        brand:SetWidth(GAP + 28 + 6 + textW + GAP)
    end

    local titleText = OneWoW_GUI:CreateFS(titleBg, 13)
    titleText:SetJustifyH("CENTER")
    titleText:SetWordWrap(false)
    titleText:SetText(title)
    OneWoW_GUI:BindThemeColor(titleText, "text", "TEXT_PRIMARY")
    titleBg._titleText = titleText

    local closeBtn
    if onClose then
        closeBtn = CreateFrame("Button", nil, titleBg)
        closeBtn:SetSize(26, 26)
        closeBtn:SetPoint("RIGHT", titleBg, "RIGHT", -6, 0)
        closeBtn:SetFrameLevel(titleBg:GetFrameLevel() + 5)
        local bg = OneWoW_GUI:PaintStandardBox(closeBtn, "BTN_NORMAL", 1, "BACKGROUND", -5)
        bg:SetShown(false)
        local closeIcon = closeBtn:CreateTexture(nil, "ARTWORK")
        closeIcon:SetPoint("CENTER")
        closeIcon:SetSize(16, 16)
        closeIcon:SetTexture(Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\window-close.png")
        OneWoW_GUI:BindThemeColor(closeIcon, "vertex", "TEXT_MUTED")
        closeBtn._icon = closeIcon
        closeBtn:SetScript("OnEnter", function()
            bg:SetShown(true)
            OneWoW_GUI:BindThemeColor(closeIcon, "vertex", "TEXT_PRIMARY")
        end)
        closeBtn:SetScript("OnLeave", function()
            bg:SetShown(false)
            OneWoW_GUI:BindThemeColor(closeIcon, "vertex", "TEXT_MUTED")
        end)
        closeBtn:SetScript("OnClick", onClose)
        titleBg._closeBtn = closeBtn
    end

    local dockInsetTarget, actionButton, settingsButton
    local actions = {}
    local dockSize, dockGap = 28, 4
    local layingOut = false
    local function BrandWidth(bar, label)
        local textW = 0
        if bar._brandText then
            bar._brandText:SetText(label)
            textW = bar._brandText:GetStringWidth() or 0
        end
        if textW < 8 then
            textW = (label == Constants.BRAND_NAME_SHORT) and 16 or 52
        end
        local iconSize = bar._iconSize or 28
        local width = GAP + iconSize + 6 + textW + GAP
        if bar._brand then
            bar._brand:SetWidth(width)
        end
        return width
    end

    local function RightWidget(bar, minLeft)
        local bestLeft = nil
        local best = nil
        local function consider(widget)
            if not widget or widget == bar._brand or widget == bar._titleText or widget == bar._brandText then
                return
            end
            if widget.IsShown and not widget:IsShown() then
                return
            end
            if widget.GetObjectType and widget:GetObjectType() == "Texture" then
                return
            end
            if not widget.GetLeft then
                return
            end
            local left = widget:GetLeft()
            if left and left > minLeft and (not bestLeft or left < bestLeft) then
                bestLeft = left
                best = widget
            end
        end
        consider(settingsButton)
        for _, child in ipairs({ bar:GetChildren() }) do
            consider(child)
        end
        for _, region in ipairs({ bar:GetRegions() }) do
            consider(region)
        end
        return best
    end

    local function RightWidth(bar, rightWidget)
        local barLeft = bar:GetLeft()
        local barRight = bar:GetRight()
        if barRight and barLeft and rightWidget and rightWidget:GetLeft() then
            return (barRight - rightWidget:GetLeft()) + GAP
        end
        if closeBtn then
            return closeBtn:GetWidth() + 6 + GAP
        end
        return GAP
    end

    local function ContentFits(bar, brandWidth, includeTitle, rightWidget)
        local barLeft = bar:GetLeft()
        local barRight = bar:GetRight()
        if not barLeft or not barRight or barRight <= barLeft then
            return true
        end
        local rightW = RightWidth(bar, rightWidget)
        local titleW = 0
        if includeTitle and bar._titleText then
            titleW = bar._titleText:GetStringWidth() or 0
            if titleW < 8 then
                titleW = 0
            end
        end
        local span = barRight - barLeft
        if titleW > 0 then
            local inset = max(brandWidth, rightW)
            return span - inset * 2 >= titleW + GAP
        end
        return span >= brandWidth + rightW + GAP
    end

    local function Relayout(bar)
        if layingOut then return end
        layingOut = true
        if bar._mode == "none" then
            -- Without an inset-aware first row, keep the dock clear of the body.
            local reserve = interactive and not dockInsetTarget
            bar:ClearAllPoints()
            bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
            bar:SetPoint("BOTTOMRIGHT", parent, "TOPRIGHT", -1, -1 - (reserve and (dockSize + dockGap) or 0))
            layingOut = false
            return
        end
        local thin = bar._mode == "thin"
        if bar._brandText then
            OneWoW_GUI:ApplyFont(bar._brandText, thin and 9 or 12)
            bar._brandText:Show()
        end
        if bar._titleText then
            OneWoW_GUI:ApplyFont(bar._titleText, thin and 10 or 13)
        end
        local chromeSize = thin and 18 or 26
        local iconSize = thin and 12 or 16
        local function SizeTitleIcon(btn)
            if not btn then return end
            btn:SetSize(chromeSize, chromeSize)
            if btn._icon then
                btn._icon:SetSize(iconSize, iconSize)
            end
        end
        SizeTitleIcon(closeBtn)
        for _, child in ipairs({ bar:GetChildren() }) do
            if child._titleBarIcon and child ~= closeBtn then
                SizeTitleIcon(child)
            end
        end
        local leftW = GAP
        local rightWidget = closeBtn
        local showTitle = true
        if bar._brand then
            local short = options.shortBrand and OneWoW_GUI:GetFontSizeOffset() >= 4
            leftW = BrandWidth(bar, short and Constants.BRAND_NAME_SHORT or Constants.BRAND_NAME)
            if bar:GetLeft() then
                rightWidget = RightWidget(bar, bar:GetLeft() + leftW) or closeBtn
            end
            if not ContentFits(bar, leftW, true, rightWidget) then
                showTitle = false
                if not short and not ContentFits(bar, leftW, false, rightWidget) then
                    leftW = BrandWidth(bar, Constants.BRAND_NAME_SHORT)
                    if bar:GetLeft() then
                        rightWidget = RightWidget(bar, bar:GetLeft() + leftW) or closeBtn
                    end
                end
            end
        elseif bar:GetLeft() then
            rightWidget = RightWidget(bar, bar:GetLeft() + GAP) or closeBtn
            showTitle = ContentFits(bar, GAP, true, rightWidget)
        end
        if bar._titleText then
            local hasTitle = (bar._titleText:GetText() or "") ~= ""
            bar._titleText:SetShown(showTitle and hasTitle)
        end
        if bar._iconHit and bar.brandIcon then
            local iconSize = bar._iconSize or 28
            bar._iconHit:SetSize(iconSize + 8, iconSize + 8)
        end
        local inset = max(leftW, RightWidth(bar, rightWidget))
        bar._titleText:ClearAllPoints()
        bar._titleText:SetPoint("LEFT", bar, "LEFT", inset, 0)
        bar._titleText:SetPoint("RIGHT", bar, "RIGHT", -inset, 0)
        bar._titleText:SetJustifyH("CENTER")
        local thinBar = bar._mode == "thin"
        local barH = thinBar and 22 or (bar._baseHeight or 36)
        local textPad = thinBar and 8 or 14
        local function TextNeed(fs)
            if not fs or (fs.IsShown and not fs:IsShown()) then return 0 end
            local sh = fs:GetStringHeight() or 0
            if sh < 1 then return 0 end
            return sh + textPad
        end
        local need = TextNeed(bar._titleText)
        local brandNeed = TextNeed(bar._brandText)
        if brandNeed > need then need = brandNeed end
        if need > barH then barH = need end
        if math.abs((bar:GetHeight() or 0) - barH) > 0.5 then
            bar:SetHeight(barH)
        end
        layingOut = false
    end

    function titleBg:SetTitle(text)
        self._titleText:SetText(text or "")
        Relayout(self)
    end

    function titleBg:Relayout()
        Relayout(self)
    end
    OneWoW_GUI:AddFontReflow(titleBg, function()
        Relayout(titleBg)
    end)

    titleBg:HookScript("OnSizeChanged", function(self)
        LayoutTitleFill()
        Relayout(self)
    end)
    titleBg:HookScript("OnShow", function(self)
        C_Timer.After(0, function()
            if self.Relayout then self:Relayout() end
        end)
    end)

    local dock = CreateFrame("Button", nil, parent)
    dock:SetSize(dockSize, dockSize)
    dock:SetFrameLevel((parent:GetFrameLevel() or 0) + 40)
    dock:RegisterForClicks("RightButtonUp")
    local dockIcon = dock:CreateTexture(nil, "ARTWORK")
    dockIcon:SetSize(22, 22)
    dockIcon:SetPoint("CENTER")
    dock.icon = dockIcon
    dock:Hide()
    titleBg._dock = dock

    local menuBtn = CreateFrame("Button", nil, UIParent)
    menuBtn:SetSize(4, 4)
    menuBtn:SetFrameStrata("TOOLTIP")
    menuBtn:Hide()
    titleBg._menuBtn = menuBtn

    local function BrandTexture()
        if titleBg.brandIcon and titleBg.brandIcon:GetTexture() then
            return titleBg.brandIcon:GetTexture()
        end
        return OneWoW_GUI:GetBrandIcon(titleBg._factionTheme or "horde")
    end

    local function OpenModeMenu()
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        menuBtn:ClearAllPoints()
        menuBtn:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
        menuBtn:Show()
        menuBtn:Click()
    end

    self:AttachFilterMenu(menuBtn, {
        searchable = false,
        menuWidth = 180,
        menuHeight = 200,
        buildItems = function()
            local L = OneWoW.Locale:GetTable("OneWoW")
            local items = {
                { type = "header", text = L["TITLE_BAR"] },
                { text = L["TITLE_BAR_NORMAL"], value = "normal" },
                { text = L["TITLE_BAR_THIN"], value = "thin" },
                { text = NONE, value = "none" },
            }
            if onClose then
                items[#items + 1] = { type = "divider" }
                items[#items + 1] = { text = CLOSE, value = "close" }
            end
            return items
        end,
        onSelect = function(value)
            if value == "close" then
                if onClose then onClose() end
                return
            end
            OneWoW_GUI:SetWindowTitleBarMode(parent, value)
            titleBg:ApplyMode(value)
        end,
        getActiveValue = function()
            return titleBg._mode or "normal"
        end,
    })

    local function ActionShown(action)
        return not action.button or action.button:IsShown()
    end

    local function UpdateDock()
        local none = titleBg._mode == "none"
        local extra = 0
        if actionButton then
            for _, action in ipairs(actions) do
                if none and ActionShown(action) then
                    extra = actionButton:GetWidth() + dockGap
                    break
                end
            end
            actionButton:SetShown(extra > 0)
        end
        dock:ClearAllPoints()
        dock:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -GAP - extra, -dockGap)
        dock:SetShown(none and interactive)
        if none then
            dock:SetFrameLevel(parent:GetFrameLevel() + 80)
            if actionButton then actionButton:SetFrameLevel(dock:GetFrameLevel()) end
        end
        if dockInsetTarget then
            dockInsetTarget(none and (GAP + dockSize + extra) or 0)
        end
    end

    --- Reserve the dock on a two-anchor toolbar, or pass the inset to its layout.
    --- An optional window-owned gear moves from beside Close to the toolbar's
    --- right edge in None mode. The remaining row width is free for tabs.
    ---@param target Frame|fun(inset:number)
    ---@param gear? Button Only for a two-anchor toolbar.
    function titleBg:SetDockInsetTarget(target, gear)
        settingsButton = gear
        if gear then
            gear:SetFrameLevel(self:GetFrameLevel() + 5)
        end
        if type(target) == "function" then
            dockInsetTarget = function(inset)
                if gear then
                    local size = self._mode == "thin" and 18 or Constants.GUI.ICON_BUTTON_SIZE
                    gear:SetSize(size, size)
                    gear:ClearAllPoints()
                    if self._mode == "none" then
                        gear:Hide()
                    elseif closeBtn then
                        gear:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)
                        gear:Show()
                    else
                        gear:SetPoint("RIGHT", self, "RIGHT", -6, 0)
                        gear:Show()
                    end
                end
                target(inset)
            end
        else
            local left, lParent, lPoint, lx, ly = target:GetPoint(1)
            local right, rParent, rPoint, rx, ry = target:GetPoint(2)
            dockInsetTarget = function(inset)
                if gear then
                    local size = self._mode == "thin" and 18 or Constants.GUI.ICON_BUTTON_SIZE
                    gear:SetSize(size, size)
                    gear:ClearAllPoints()
                    if self._mode == "none" then
                        local gap = OneWoW_GUI:GetSpacing("SM")
                        inset = inset + size + gap
                        gear:SetPoint("LEFT", target, "RIGHT", gap, 0)
                    elseif closeBtn then
                        gear:SetPoint("RIGHT", closeBtn, "LEFT", -2, 0)
                    else
                        gear:SetPoint("RIGHT", self, "RIGHT", -6, 0)
                    end
                end
                target:ClearAllPoints()
                target:SetPoint(left, lParent, lPoint, lx, ly)
                target:SetPoint(right, rParent, rPoint, rx - inset, ry)
            end
        end
        UpdateDock()
        Relayout(self)
    end

    --- Register the same command used by the expanded title bar. The optional
    --- button retains its local visibility and enabled state under the hidden bar.
    ---@param label string|fun():string
    ---@param run fun(anchor:Button)
    ---@param button? Button
    function titleBg:RegisterAction(label, run, button)
        tinsert(actions, { label = label, run = run, button = button })
        if not actionButton then
            actionButton = OneWoW_GUI:CreateIconButton(parent, {
                iconTexture = Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\menu.png",
                size = 22,
                tooltipTitle = CONTEXT_ACTION_LABEL_MORE_ACTIONS,
            })
            self._actionButton = actionButton
            actionButton:SetPoint("RIGHT", parent, "TOPRIGHT", -GAP, -dockGap - dockSize / 2)
            OneWoW_GUI:BindThemeColor(actionButton.icon, "vertex", "TEXT_PRIMARY")
            OneWoW_GUI:BindThemeColor(actionButton:GetPushedTexture(), "vertex", "ACCENT_PRIMARY")
            OneWoW_GUI:AttachFilterMenu(actionButton, {
                searchable = false,
                menuWidth = 260,
                buildItems = function()
                    local items = {}
                    for i, action in ipairs(actions) do
                        if ActionShown(action) then
                            local name = action.label
                            tinsert(items, {
                                text = type(name) == "function" and name() or name,
                                value = i,
                                disabled = action.button and not action.button:IsEnabled(),
                            })
                        end
                    end
                    return items
                end,
                onSelect = function(i)
                    actionButton._activeValue = nil
                    local action = actions[i]
                    if ActionShown(action) and (not action.button or action.button:IsEnabled()) then
                        action.run(actionButton)
                    end
                end,
            })
        end
        UpdateDock()
        Relayout(self)
    end

    --- Recompute the dock after changing a registered button's local visibility.
    function titleBg:RefreshActions()
        if actionButton and actionButton._menu then OneWoW_GUI:CloseAttachFilterMenu() end
        UpdateDock()
        Relayout(self)
    end

    function titleBg:ApplyMode(mode)
        if mode ~= "normal" and mode ~= "thin" and mode ~= "none" then
            mode = OneWoW_GUI:WindowTitleBarMode(parent)
        end
        local wasNone = self._mode == "none"
        self._mode = mode
        dock.icon:SetTexture(BrandTexture())
        if mode ~= "none" then
            if wasNone then
                self:ClearAllPoints()
                self:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
                self:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -1)
            end
            self._iconSize = (mode == "thin") and 16 or 28
            if self.brandIcon then
                self.brandIcon:SetSize(self._iconSize, self._iconSize)
            end
        end
        self:SetShown(mode ~= "none")
        OneWoW_GUI:ApplyTitleBarFill(self)
        self:RefreshActions()
    end

    local function BindTitleDrag(button)
        button:RegisterForClicks("RightButtonUp")
        button:RegisterForDrag("LeftButton")
        button:SetScript("OnClick", function(_, button)
            if button == "RightButton" then
                OpenModeMenu()
            end
        end)
        button:SetScript("OnDragStart", function()
            local drag = titleBg:GetScript("OnDragStart")
            if drag then drag(titleBg) end
        end)
        button:SetScript("OnDragStop", function()
            local stop = titleBg:GetScript("OnDragStop")
            if stop then stop(titleBg) end
        end)
        button:SetScript("OnEnter", function(myself)
            local L = OneWoW.Locale:GetTable("OneWoW")
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(L["TITLE_BAR"], r, g, b)
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end

    if interactive and titleBg.brandIcon and titleBg._brand then
        local hit = CreateFrame("Button", nil, titleBg._brand)
        hit:SetPoint("CENTER", titleBg.brandIcon, "CENTER")
        hit:SetSize(30, 30)
        hit:SetFrameLevel(titleBg:GetFrameLevel() + 30)
        BindTitleDrag(hit)
        titleBg._iconHit = hit
    end
    if interactive then BindTitleDrag(dock) end
    titleBg:EnableMouse(interactive)

    titleBg:ApplyMode()
    return titleBg
end

function OneWoW_GUI:CreateSectionHeader(parent, options)
    options = options or {}
    local title = options.title or ""
    local rightText = options.rightText
    local yOffset = options.yOffset or 0
    local fontSize = options.fontSize or 12
    local section = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    section:SetPoint("TOPLEFT", 0, yOffset)
    section:SetPoint("TOPRIGHT", 0, yOffset)
    section:SetHeight(30)
    OneWoW_GUI:ApplyRoundChrome(section, Constants.BACKDROP_INNER_NO_INSETS)
    OneWoW_GUI:BindThemeColor(section, "bg", "BG_SECONDARY")
    OneWoW_GUI:BindThemeColor(section, "border", "BORDER_SUBTLE")

    local countFS
    if rightText and rightText ~= "" then
        countFS = section:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        OneWoW_GUI:SetFontBaseSize(countFS, fontSize)
        OneWoW_GUI:SafeSetFont(countFS, OneWoW_GUI:GetFont(), fontSize)
        countFS:SetPoint("RIGHT", -12, 0)
        countFS:SetJustifyH("RIGHT")
        countFS:SetText(rightText)
        OneWoW_GUI:BindThemeColor(countFS, "text", "TEXT_SECONDARY")
        section.rightText = countFS
    end

    local titleText = section:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(titleText, fontSize)
    OneWoW_GUI:SafeSetFont(titleText, OneWoW_GUI:GetFont(), fontSize)
    titleText:SetPoint("LEFT", 12, 0)
    if countFS then
        titleText:SetPoint("RIGHT", countFS, "LEFT", -8, 0)
    else
        titleText:SetPoint("RIGHT", -12, 0)
    end
    titleText:SetJustifyH("LEFT")
    titleText:SetWordWrap(false)
    titleText:SetText(title)
    OneWoW_GUI:BindThemeColor(titleText, "text", "ACCENT_PRIMARY")
    section.titleText = titleText

    local sectionHeight = max(30, titleText:GetStringHeight() + 14)
    section:SetHeight(sectionHeight)
    section.bottomY = yOffset - sectionHeight
    section._minHeight = 30
    section._yOffset = yOffset

    function section:GetMeasuredHeight()
        local titleH = titleText:GetStringHeight() or 0
        return max(self._minHeight, titleH + 14)
    end

    local function FitSection()
        local newH = section:GetMeasuredHeight()
        if abs(newH - (section:GetHeight() or 0)) > 0.5 then
            section:SetHeight(newH)
            section.bottomY = section._yOffset - newH
        end
    end
    section:HookScript("OnSizeChanged", FitSection)
    OneWoW_GUI:AddFontReflow(section, FitSection)

    return section
end

function OneWoW_GUI:StackVertically(parent, items, options)
    options = options or {}
    local defaultGap = options.gap or OneWoW_GUI:GetSpacing("SM")
    local gaps = options.gaps or {}
    local topPad = options.topPadding or 0
    local sidePad = options.sidePadding or 0
    local onLayout = options.onLayout
    local autoHeight = options.autoHeight ~= false

    local stack = {
        parent = parent,
        items = {},
        _laying = false,
    }

    local function ChildHeight(child)
        if not child then return 0 end
        if type(child.GetMeasuredHeight) == "function" then
            local h = child:GetMeasuredHeight() or 0
            if h > 0 then return h end
        end
        return child:GetHeight() or 0
    end

    local function IsLaidOut(child)
        return child and child.SetPoint and child:IsShown()
    end

    local function AnchorAll(yByIndex)
        local shownIndex = 0
        for _, child in ipairs(stack.items) do
            if IsLaidOut(child) then
                shownIndex = shownIndex + 1
                child:ClearAllPoints()
                local y = yByIndex and yByIndex[shownIndex] or 0
                local leftInset = sidePad + (child._stackLeftInset or 0)
                child:SetPoint("TOPLEFT", parent, "TOPLEFT", leftInset, -y)
                child:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -sidePad, -y)
            elseif child and child.ClearAllPoints then
                child:ClearAllPoints()
            end
        end
    end

    local function RemeasureAll()
        for _, child in ipairs(stack.items) do
            if child and type(child._relayout) == "function" then
                child:_relayout()
            end
        end
    end

    function stack:Layout()
        if self._laying then return end
        self._laying = true
        AnchorAll(nil)
        RemeasureAll()
        local cursor = topPad
        local yByIndex = {}
        local shown = {}
        local shownGap = {}
        for i, child in ipairs(self.items) do
            if IsLaidOut(child) then
                shown[#shown + 1] = child
                shownGap[#shown] = gaps[i]
            end
        end
        for i, child in ipairs(shown) do
            yByIndex[i] = cursor
            local h = ChildHeight(child)
            if h <= 0 then h = 1 end
            cursor = cursor + h
            if i < #shown then
                cursor = cursor + (shownGap[i] or defaultGap)
            end
        end
        AnchorAll(yByIndex)
        if autoHeight and parent.SetHeight then
            parent:SetHeight(max(1, cursor))
        end
        self._totalHeight = cursor
        if onLayout then onLayout(cursor) end
        self._laying = false
    end

    function stack:GetTotalHeight()
        return self._totalHeight or 0
    end

    -- One deferred pass per frame, however many size changes ask for it.
    function stack:ScheduleLayout()
        if self._layoutPending then return end
        self._layoutPending = true
        C_Timer.After(0, function()
            self._layoutPending = false
            self:Layout()
        end)
    end

    -- Hooked once per region; the hook drives whichever stack last claimed it,
    -- so rebuilding a stack on the same parent / child does not stack hooks.
    local function HookSizeChanged(region, field, onSize)
        if not region or not region.HookScript or not region.GetObjectType then return end
        local kind = region:GetObjectType()
        if kind == "FontString" or kind == "Texture" or kind == "Line" then return end
        region[field] = onSize
        local wiredField = field .. "Wired"
        if region[wiredField] then return end
        region[wiredField] = true
        region:HookScript("OnSizeChanged", function(myself)
            myself[field]()
        end)
    end

    local function OnChildSize()
        stack:Layout()
    end

    local function HookChild(child)
        HookSizeChanged(child, "_oneWoWStackChildSize", OnChildSize)
    end

    function stack:Add(child, gap)
        tinsert(self.items, child)
        if gap then gaps[#self.items] = gap end
        HookChild(child)
        if child and type(child.OnHeightChanged) == "function" then
            child:OnHeightChanged(function() stack:Layout() end)
        end
        self:Layout()
    end

    function stack:Refresh()
        self:Layout()
    end

    if items then
        for _, child in ipairs(items) do
            if child then
                tinsert(stack.items, child)
                HookChild(child)
                if type(child.OnHeightChanged) == "function" then
                    child:OnHeightChanged(function() stack:Layout() end)
                end
            end
        end
    end

    HookSizeChanged(parent, "_oneWoWStackParentSize", function()
        stack:Layout()
        stack:ScheduleLayout()
    end)

    stack:Layout()
    stack:ScheduleLayout()

    self:AddFontReflow(parent, function()
        stack:Layout()
    end)

    return stack
end

function OneWoW_GUI:CreateActionBar(parent, options)
    options = options or {}
    local yOffset = options.yOffset or 0
    local insetX = options.insetX or 0
    local gap = options.gap or OneWoW_GUI:GetSpacing("MD")
    local rowHeight = options.rowHeight or Constants.GUI.ACTION_BAR_HEIGHT
    local rowGap = options.rowGap or OneWoW_GUI:GetSpacing("SM")

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetPoint("TOPLEFT", parent, "TOPLEFT", insetX, yOffset)
    bar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -insetX, yOffset)
    bar:SetHeight(rowHeight)
    bar._yOffset = yOffset
    bar._minRowHeight = rowHeight
    bar._heightListeners = {}

    local left = CreateFrame("Frame", nil, bar)
    left:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    left:SetHeight(rowHeight)
    bar.left = left

    local right = CreateFrame("Frame", nil, bar)
    right:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    right:SetHeight(rowHeight)
    bar.right = right

    local function ClusterWidth(cluster)
        if not cluster then return 0 end
        local explicit = cluster:GetWidth() or 0
        if explicit > 0 then return explicit end
        local sumW = 0
        for i = 1, cluster:GetNumChildren() do
            local child = select(i, cluster:GetChildren())
            if child and child.GetWidth then
                local w
                if type(child.GetMeasuredWidth) == "function" then
                    w = child:GetMeasuredWidth() or 0
                else
                    w = child:GetWidth() or 0
                end
                sumW = sumW + w
            end
        end
        return sumW
    end

    local function ClusterHeight(cluster)
        if not cluster then return rowHeight end
        local explicit = cluster:GetHeight() or 0
        if explicit > rowHeight then return explicit end
        local maxH = rowHeight
        for i = 1, cluster:GetNumChildren() do
            local child = select(i, cluster:GetChildren())
            if child and child.GetHeight then
                local h
                if type(child.GetMeasuredHeight) == "function" then
                    h = child:GetMeasuredHeight() or 0
                else
                    h = child:GetHeight() or 0
                end
                if h > maxH then maxH = h end
            end
        end
        return maxH
    end

    bar._isResizing = false
    function bar:Refresh()
        if self._isResizing then return end
        local w = self:GetWidth() or 0
        local lW = ClusterWidth(left)
        local rW = ClusterWidth(right)
        local lH = ClusterHeight(left)
        local rH = ClusterHeight(right)
        local needWrap = false
        if w > 0 and (lW + rW + gap) > w then
            needWrap = true
        end
        if options.minBarWidth and w < options.minBarWidth then
            needWrap = true
        end

        left:ClearAllPoints()
        right:ClearAllPoints()
        local total
        if needWrap then
            left:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
            left:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
            left:SetHeight(lH)
            right:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, -(lH + rowGap))
            right:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, -(lH + rowGap))
            right:SetHeight(rH)
            total = lH + rowGap + rH
        else
            local rowH = max(lH, rH, rowHeight)
            left:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
            left:SetWidth(max(1, lW))
            left:SetHeight(rowH)
            right:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
            right:SetWidth(max(1, rW))
            right:SetHeight(rowH)
            total = rowH
        end

        if abs(total - (bar:GetHeight() or 0)) > 0.5 then
            self._isResizing = true
            bar:SetHeight(total)
            self._isResizing = false
        end
        bar.bottomY = bar._yOffset - total
        for _, fn in ipairs(bar._heightListeners) do
            fn(bar, total)
        end
    end

    function bar:GetMeasuredHeight()
        local lH = ClusterHeight(left)
        local rH = ClusterHeight(right)
        local w = self:GetWidth() or 0
        local lW = ClusterWidth(left)
        local rW = ClusterWidth(right)
        if w > 0 and (lW + rW + gap) > w then
            return lH + rowGap + rH
        end
        return max(lH, rH, rowHeight)
    end

    function bar:OnHeightChanged(fn)
        if type(fn) == "function" then
            tinsert(self._heightListeners, fn)
        end
    end

    bar:HookScript("OnSizeChanged", function() bar:Refresh() end)
    C_Timer.After(0, function() bar:Refresh() end)

    return bar
end

function OneWoW_GUI:CreateHeroPanel(parent, options)
    options = options or {}
    local minHeight = options.height or Constants.GUI.HERO_PANEL_HEIGHT
    local insetX = options.insetX or OneWoW_GUI:GetSpacing("MD")
    local yOffset = options.yOffset or -OneWoW_GUI:GetSpacing("MD")
    local panel = self:CreateFrame(parent, {
        height = minHeight,
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = options.bgColor or "BG_SECONDARY",
        shadow = options.shadow ~= false,
    })
    if options.anchor ~= false then
        panel:SetPoint("TOPLEFT", parent, "TOPLEFT", insetX, yOffset)
        panel:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -insetX, yOffset)
    end
    panel._minHeight = minHeight
    panel._yOffset = yOffset
    panel._heightListeners = {}

    local iconSize = options.iconSize or 48
    local iconFrame = self:CreateFrame(panel, {
        width = iconSize + 10,
        height = iconSize + 10,
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_ACCENT",
    })
    iconFrame:SetPoint("TOPLEFT", panel, "TOPLEFT", OneWoW_GUI:GetSpacing("LG"), -OneWoW_GUI:GetSpacing("LG"))

    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER", iconFrame, "CENTER", 0, 0)
    if options.iconAtlas then
        icon:SetAtlas(options.iconAtlas)
    else
        icon:SetTexture(options.iconTexture or self:GetBrandIcon())
    end
    panel.icon = icon

    local title = self:CreateFS(panel, options.titleSize or 18)
    title:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", OneWoW_GUI:GetSpacing("MD"), -2)
    title:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -OneWoW_GUI:GetSpacing("LG"), -2)
    title:SetJustifyH("LEFT")
    title:SetText(options.title or "")
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    panel.title = title

    local subtitle = self:CreateFS(panel, options.subtitleSize or 12)
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    subtitle:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", 0, -4)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText(options.subtitle or "")
    OneWoW_GUI:BindThemeColor(subtitle, "text", options.subtitleColor or "TEXT_PRIMARY")
    panel.subtitle = subtitle

    local description = self:CreateFS(panel, options.descriptionSize or 11)
    description:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", 0, -6)
    description:SetPoint("TOPRIGHT", subtitle, "BOTTOMRIGHT", 0, -6)
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)
    description:SetText(options.description or "")
    OneWoW_GUI:BindThemeColor(description, "text", "TEXT_SECONDARY")
    panel.description = description

    if options.links and #options.links > 0 then
        panel._linkButtons = {}
        local previous
        for i, link in ipairs(options.links) do
            local btn = self:CreateTextLink(panel, {
                text = link.text,
                fontSize = link.fontSize or 14,
                onClick = link.onClick,
                nav = link.nav,
            })
            if previous then
                btn:SetPoint("LEFT", previous, "RIGHT", 16, 0)
            else
                btn:SetPoint("TOPLEFT", description, "BOTTOMLEFT", 0, -8)
            end
            previous = btn
            panel._linkButtons[i] = btn
        end
    end

    if options.calloutText and options.calloutText ~= "" then
        local callout = CreateFrame("Button", nil, panel)
        callout:RegisterForClicks("LeftButtonUp")
        callout._roundShadow = false
        self:ApplyRoundChrome(callout, Constants.BACKDROP_INNER_NO_INSETS, "panel")
        self:BindThemeColor(callout, "bg", "BG_ACTIVE")
        self:BindThemeColor(callout, "border", "BORDER_ACCENT")
        callout:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -OneWoW_GUI:GetSpacing("MD"), OneWoW_GUI:GetSpacing("MD"))
        callout.text = self:CreateFS(callout, 10)
        callout.text:SetPoint("CENTER", callout, "CENTER", 0, 0)
        callout.text:SetText(options.calloutText)
        self:BindThemeColor(callout.text, "text", "TEXT_ACCENT")
        local textW = callout.text:GetStringWidth() or 80
        callout:SetSize(math.max(options.calloutWidth or 0, textW + 16), Constants.GUI.BADGE_HEIGHT)
        if options.onCalloutClick then
            callout:SetScript("OnClick", options.onCalloutClick)
        end
        panel.callout = callout
    end

    panel.bottomY = yOffset - minHeight

    local pad = OneWoW_GUI:GetSpacing("LG")

    local function MeasureFSHeight(fs, availW)
        if not fs then return 0 end
        if availW > 20 and fs.SetWidth then
            fs:SetWidth(availW)
        end
        local _, fontSize = fs:GetFont()
        local lineH = (fontSize or 12) * 1.2
        local h1 = fs:GetStringHeight() or 0
        local unboundedW = 0
        if fs.GetUnboundedStringWidth then
            unboundedW = fs:GetUnboundedStringWidth() or 0
        end
        if unboundedW <= 0 and fs.GetStringWidth then
            unboundedW = fs:GetStringWidth() or 0
        end
        local h2 = lineH
        if availW > 0 and unboundedW > availW then
            local lines = ceil(unboundedW / availW)
            if lines > 1 then lines = lines + 1 end
            h2 = lines * lineH
        end
        if h1 > h2 then return h1 end
        return h2
    end

    local function ComputeTextWidth()
        local panelW = panel:GetWidth() or 0
        if panelW <= 0 then return 0 end
        local iconBoxW = (options.iconSize or 48) + 10
        return panelW - iconBoxW - (pad * 2) - OneWoW_GUI:GetSpacing("MD")
    end

    local function MeasureHeight()
        local textW = ComputeTextWidth()
        local titleH = MeasureFSHeight(panel.title, textW)
        local subtitleH = MeasureFSHeight(panel.subtitle, textW)
        local descH = MeasureFSHeight(panel.description, textW)
        local textTotal = pad + titleH + 4 + subtitleH + 6 + descH + pad
        if panel._linkButtons then
            textTotal = textTotal + 8 + 20
            if panel.callout then
                textTotal = textTotal + (Constants.GUI.BADGE_HEIGHT or 18)
            end
        end
        local iconH = (options.iconSize or 48) + 10 + (pad * 2)
        local desired = max(panel._minHeight, textTotal, iconH)
        if panel.callout then
            local calloutBottom = (Constants.GUI.BADGE_HEIGHT or 18) + OneWoW_GUI:GetSpacing("MD") * 2
            if calloutBottom > desired then desired = calloutBottom end
        end
        return desired
    end

    panel._isResizing = false
    local function Relayout()
        if panel._isResizing then return end
        local desired = MeasureHeight()
        local current = panel:GetHeight() or 0
        if abs(desired - current) > 0.5 then
            panel._isResizing = true
            panel:SetHeight(desired)
            panel._isResizing = false
        end
        panel.bottomY = panel._yOffset - desired
        for _, fn in ipairs(panel._heightListeners) do
            fn(panel, desired)
        end
    end
    panel._relayout = Relayout

    function panel:GetMeasuredHeight()
        return MeasureHeight()
    end

    function panel:Measure()
        return MeasureHeight()
    end

    function panel:OnHeightChanged(fn)
        if type(fn) == "function" then
            tinsert(self._heightListeners, fn)
        end
    end

    panel:HookScript("OnSizeChanged", function() Relayout() end)
    C_Timer.After(0, Relayout)

    return panel
end

function OneWoW_GUI:CreateSummaryStrip(parent, options)
    options = options or {}
    local minHeight = options.height or Constants.GUI.SUMMARY_STRIP_HEIGHT
    local insetX = options.insetX or OneWoW_GUI:GetSpacing("MD")
    local yOffset = options.yOffset or 0
    local items = options.items or {}
    local strip = self:CreateFrame(parent, {
        height = minHeight,
        backdrop = Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = options.bgColor or "BG_PRIMARY",
        borderColor = options.borderColor or "BORDER_SUBTLE",
        shadow = options.shadow,
    })
    strip:SetPoint("TOPLEFT", parent, "TOPLEFT", insetX, yOffset)
    strip:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -insetX, yOffset)
    strip.itemBoxes = {}
    strip._minHeight = minHeight
    strip._yOffset = yOffset
    strip._heightListeners = {}

    for i, item in ipairs(items) do
        local box = self:CreateFrame(strip, {
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
        })
        local valueRight = OneWoW_GUI:GetSpacing("SM")
        if item.onClick then
            valueRight = valueRight + 16
        end
        box.value = self:CreateFS(box, item.valueSize or 15)
        box.value:SetPoint("TOPLEFT", box, "TOPLEFT", OneWoW_GUI:GetSpacing("SM"), -7)
        box.value:SetPoint("TOPRIGHT", box, "TOPRIGHT", -valueRight, -7)
        box.value:SetJustifyH("LEFT")
        box.value:SetText(item.value or "")
        OneWoW_GUI:BindThemeColor(box.value, "text", item.valueColor or "TEXT_ACCENT")

        box.label = self:CreateFS(box, item.labelSize or 10)
        box.label:SetPoint("TOPLEFT", box.value, "BOTTOMLEFT", 0, -4)
        box.label:SetPoint("TOPRIGHT", box.value, "BOTTOMRIGHT", 0, -4)
        box.label:SetJustifyH("LEFT")
        box.label:SetText(item.label or "")
        OneWoW_GUI:BindThemeColor(box.label, "text", "TEXT_SECONDARY")

        if item.onClick or item.tooltipTitle then
            box:EnableMouse(true)
            if item.onClick then
                box:SetScript("OnMouseUp", function(_, button)
                    if button == "LeftButton" then
                        item.onClick()
                    end
                end)
                local mouse = box:CreateTexture(nil, "OVERLAY")
                mouse:SetSize(13, 17)
                mouse:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -OneWoW_GUI:GetSpacing("XS"), OneWoW_GUI:GetSpacing("XS"))
                mouse:SetAtlas("newplayertutorial-icon-mouse-leftbutton")
                mouse:SetAlpha(0.55)
                box.clickIcon = mouse
            end
            box:SetScript("OnEnter", function(myself)
                if item.onClick then
                    OneWoW_GUI:BindThemeColor(myself, "bg", "BG_HOVER")
                end
                if item.tooltipTitle then
                    local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
                    GameTooltip:SetText(item.tooltipTitle, tr, tg, tb)
                    GameTooltip:Show()
                end
            end)
            box:SetScript("OnLeave", function(myself)
                if item.onClick then
                    OneWoW_GUI:BindThemeColor(myself, "bg", "BG_TERTIARY")
                end
                if item.tooltipTitle then
                    GameTooltip:Hide()
                end
            end)
        end

        strip.itemBoxes[i] = box
    end

    strip._isResizing = false
    local function MeasureHeight()
        local maxText = 0
        for _, box in ipairs(strip.itemBoxes) do
            local vH = box.value and (box.value:GetStringHeight() or 0) or 0
            local lH = box.label and (box.label:GetStringHeight() or 0) or 0
            local total = 7 + vH + 4 + lH + 7
            if total > maxText then maxText = total end
        end
        local pad = OneWoW_GUI:GetSpacing("SM") * 2
        return max(strip._minHeight, maxText + pad)
    end

    local function LayoutBoxes()
        local count = #strip.itemBoxes
        if count == 0 then return end
        local width = strip:GetWidth()
        if width <= 0 then return end
        local gap = OneWoW_GUI:GetSpacing("SM")
        local innerX = OneWoW_GUI:GetSpacing("SM")
        local boxWidth = (width - (innerX * 2) - (gap * (count - 1))) / count
        local textWidth = max(20, boxWidth - (OneWoW_GUI:GetSpacing("SM") * 2))
        for _, box in ipairs(strip.itemBoxes) do
            local boxText = textWidth
            if box.clickIcon then
                boxText = max(20, textWidth - 16)
            end
            if box.value and box.value.SetWidth then box.value:SetWidth(boxText) end
            if box.label and box.label.SetWidth then box.label:SetWidth(boxText) end
        end
        local desired = MeasureHeight()
        if not strip._isResizing then
            local current = strip:GetHeight() or 0
            if abs(desired - current) > 0.5 then
                strip._isResizing = true
                strip:SetHeight(desired)
                strip._isResizing = false
            end
        end
        strip.bottomY = strip._yOffset - desired
        for i, box in ipairs(strip.itemBoxes) do
            box:ClearAllPoints()
            box:SetPoint("TOPLEFT", strip, "TOPLEFT", innerX + ((i - 1) * (boxWidth + gap)), -OneWoW_GUI:GetSpacing("SM"))
            box:SetSize(boxWidth, desired - (gap * 2))
        end
        for _, fn in ipairs(strip._heightListeners) do
            fn(strip, desired)
        end
    end
    strip._relayout = LayoutBoxes

    strip:HookScript("OnSizeChanged", LayoutBoxes)
    C_Timer.After(0, LayoutBoxes)

    function strip:SetItemValue(index, value)
        local box = self.itemBoxes and self.itemBoxes[index]
        if box and box.value then
            box.value:SetText(value or "")
            if self._relayout then self._relayout() end
        end
    end

    function strip:SetItemLabel(index, text)
        local box = self.itemBoxes and self.itemBoxes[index]
        if box and box.label then
            box.label:SetText(text or "")
            if self._relayout then self._relayout() end
        end
    end

    function strip:GetMeasuredHeight()
        return MeasureHeight()
    end

    function strip:Measure()
        if self._relayout then self._relayout() end
        return self:GetMeasuredHeight()
    end

    function strip:OnHeightChanged(fn)
        if type(fn) == "function" then
            tinsert(self._heightListeners, fn)
        end
    end

    strip.bottomY = yOffset - minHeight
    return strip
end

function OneWoW_GUI:CreateSelectableCard(parent, options)
    options = options or {}
    local minHeight = options.height or Constants.GUI.SELECTABLE_CARD_HEIGHT
    local card = CreateFrame("Button", options.name, parent)
    card:SetHeight(minHeight)
    card._roundShadow = options.shadow ~= false
    card._compact = options.compact and true or false
    OneWoW_GUI:ApplyRoundChrome(card, Constants.BACKDROP_INNER_NO_INSETS, "panel")
    card:RegisterForClicks("LeftButtonUp")
    card._checked = options.checked and true or false
    card._onToggle = options.onToggle
    card._minHeight = minHeight
    card._heightListeners = {}
    -- Sub-row support: non-interactive (bundled/forced), muted (parent off), and a
    -- left inset honored by StackVertically so children sit under their parent.
    card._interactive = options.interactive ~= false
    card._muted = options.muted and true or false
    card._showCheck = options.showCheck ~= false
    card._onOpen = options.onOpen
    card._alert = false
    if options.indent then
        card._stackLeftInset = options.indent
    end

    local iconSize = options.iconSize or Constants.GUI.SELECTABLE_CARD_ICON_SIZE
    local iconPlate = options.iconPlate ~= false
    local iconFrame
    if iconPlate then
        iconFrame = self:CreateFrame(card, {
            width = iconSize + 8,
            height = iconSize + 8,
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
        })
    else
        iconFrame = self:CreateLayoutFrame(card, {
            width = iconSize + 8,
            height = iconSize + 8,
        })
    end
    iconFrame:SetPoint("LEFT", card, "LEFT", OneWoW_GUI:GetSpacing("MD"), 0)
    card.iconFrame = iconFrame
    card._iconPlate = iconPlate

    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER", iconFrame, "CENTER", 0, 0)
    if options.iconAtlas then
        icon:SetAtlas(options.iconAtlas, false)
    else
        icon:SetTexture(options.iconTexture or self:GetBrandIcon())
    end
    if options.iconTexCoords then
        icon:SetTexCoord(unpack(options.iconTexCoords))
    end
    card.icon = icon

    local check = self:CreateCheckbox(card, {
        label = "",
        checked = card._checked,
        onClick = function(myself)
            if not card._interactive then
                myself:SetChecked(card._checked)
                return
            end
            card:SetChecked(myself:GetChecked() and true or false)
        end,
    })
    check:SetPoint("RIGHT", card, "RIGHT", -OneWoW_GUI:GetSpacing("MD"), 0)
    card.checkbox = check
    if not card._showCheck then
        check:Hide()
        check:EnableMouse(false)
    elseif not card._interactive then
        check:Disable()
    end

    local title = self:CreateFS(card, options.titleSize or 13)
    title:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", OneWoW_GUI:GetSpacing("MD"), -5)
    title:SetJustifyH("LEFT")
    title:SetText(options.title or "")
    card.title = title

    local summary = self:CreateFS(card, options.summarySize or 11)
    summary:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    summary:SetJustifyH("LEFT")
    summary:SetWordWrap(false)
    summary:SetText(options.summary or "")
    card.summary = summary
    if card._compact then
        summary:Hide()
    end

    -- Right cluster, laid out right-to-left: checkbox, optional "What's affected?"
    -- link, optional badge. Re-run whenever the badge appears/disappears so the
    -- title/summary always stop at the leftmost visible element.
    local function DetailOpen()
        return card._detail and card._detail:IsShown()
    end

    local function AnchorIcon()
        iconFrame:ClearAllPoints()
        if DetailOpen() then
            iconFrame:SetPoint("TOPLEFT", card, "TOPLEFT", OneWoW_GUI:GetSpacing("MD"), -OneWoW_GUI:GetSpacing("SM"))
        else
            iconFrame:SetPoint("LEFT", card, "LEFT", OneWoW_GUI:GetSpacing("MD"), 0)
        end
    end

    local function LayoutRightCluster()
        local anchor = card
        local fromCard = true
        if card._showCheck then
            check:ClearAllPoints()
            if DetailOpen() then
                local iconH = iconFrame:GetHeight() or 0
                check:SetPoint("RIGHT", card, "TOPRIGHT", -OneWoW_GUI:GetSpacing("MD"), -(OneWoW_GUI:GetSpacing("SM") + iconH / 2))
            else
                check:SetPoint("RIGHT", card, "RIGHT", -OneWoW_GUI:GetSpacing("MD"), 0)
            end
            anchor = check
            fromCard = false
        end
        local function Place(widget)
            if not widget or not widget:IsShown() then return end
            widget:ClearAllPoints()
            if fromCard then
                widget:SetPoint("RIGHT", card, "RIGHT", -OneWoW_GUI:GetSpacing("MD"), 0)
            else
                widget:SetPoint("RIGHT", anchor, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
            end
            anchor = widget
            fromCard = false
        end
        Place(card.detailToggle)
        Place(card.affectedBtn)
        Place(card.badge)
        Place(card.marker)
        if card._compact then
            card.title:ClearAllPoints()
            card.title:SetPoint("LEFT", card.iconFrame, "RIGHT", OneWoW_GUI:GetSpacing("SM"), 0)
            card.title:SetPoint("RIGHT", anchor, fromCard and "RIGHT" or "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
        else
            card.title:ClearAllPoints()
            card.title:SetPoint("TOPLEFT", card.iconFrame, "TOPRIGHT", OneWoW_GUI:GetSpacing("MD"), -5)
            card.title:SetPoint("RIGHT", anchor, fromCard and "RIGHT" or "LEFT", -OneWoW_GUI:GetSpacing("MD"), 0)
            card.summary:ClearAllPoints()
            card.summary:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -5)
            card.summary:SetPoint("RIGHT", anchor, fromCard and "RIGHT" or "LEFT", -OneWoW_GUI:GetSpacing("MD"), 0)
        end
    end

    local function EnsureBadge()
        if card.badge then return card.badge end
        local badge = self:CreateFrame(card, {
            width = Constants.GUI.BADGE_HEIGHT,
            height = Constants.GUI.BADGE_HEIGHT,
            backdrop = Constants.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
        })
        badge:SetPoint("RIGHT", check, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
        badge.text = self:CreateFS(badge, 9)
        badge.text:SetPoint("CENTER", badge, "CENTER", 0, 0)
        card.badge = badge
        return badge
    end

    if options.affectedText and options.onAffectedClick then
        local affectedBtn = self:CreateFitTextButton(card, {
            text = options.affectedText,
            height = 18,
            minWidth = 40,
            paddingX = 8,
            onClick = options.onAffectedClick,
        })
        card.affectedBtn = affectedBtn
    end

    local function ApplyVisual(myself, hover)
        if myself._muted then
            OneWoW_GUI:BindThemeColor(myself, "bg", "BG_SECONDARY")
            OneWoW_GUI:BindThemeColor(myself, "border", myself._alert and "TEXT_WARNING" or "BORDER_SUBTLE")
            OneWoW_GUI:BindThemeColor(myself.title, "text", "TEXT_MUTED")
            OneWoW_GUI:BindThemeColor(myself.summary, "text", "TEXT_MUTED")
            myself.icon:SetDesaturated(true)
            myself.icon:SetAlpha(0.4)
            if myself._iconPlate then
                OneWoW_GUI:BindThemeColor(myself.iconFrame, "border", "BORDER_SUBTLE")
            end
            if myself.badge then
                OneWoW_GUI:BindThemeColor(myself.badge, "border", "BORDER_SUBTLE")
                OneWoW_GUI:BindThemeColor(myself.badge.text, "text", "TEXT_MUTED")
            end
            return
        end
        if myself._checked then
            OneWoW_GUI:BindThemeColor(myself, "bg", hover and "BG_HOVER" or "BG_ACTIVE")
            OneWoW_GUI:BindThemeColor(myself, "border", myself._alert and "TEXT_WARNING" or (hover and "BORDER_FOCUS" or "BORDER_ACCENT"))
            OneWoW_GUI:BindThemeColor(myself.title, "text", "TEXT_ACCENT")
            OneWoW_GUI:BindThemeColor(myself.summary, "text", "TEXT_SECONDARY")
            myself.icon:SetDesaturated(false)
            myself.icon:SetAlpha(1)
            if myself._iconPlate then
                OneWoW_GUI:BindThemeColor(myself.iconFrame, "border", "BORDER_ACCENT")
            end
            if myself.badge then
                OneWoW_GUI:BindThemeColor(myself.badge, "border", "BORDER_ACCENT")
                OneWoW_GUI:BindThemeColor(myself.badge.text, "text", "TEXT_ACCENT")
            end
        else
            local action = not myself._showCheck and myself._interactive and myself._onOpen
            OneWoW_GUI:BindThemeColor(myself, "bg", hover and "BG_HOVER" or "BG_SECONDARY")
            OneWoW_GUI:BindThemeColor(myself, "border", myself._alert and "TEXT_WARNING" or (hover and "BORDER_FOCUS" or "BORDER_SUBTLE"))
            OneWoW_GUI:BindThemeColor(myself.title, "text", hover and "TEXT_ACCENT" or "TEXT_PRIMARY")
            OneWoW_GUI:BindThemeColor(myself.summary, "text", action and "TEXT_SECONDARY" or "TEXT_MUTED")
            myself.icon:SetDesaturated(not action)
            myself.icon:SetAlpha(action and 1 or 0.68)
            if myself._iconPlate then
                OneWoW_GUI:BindThemeColor(myself.iconFrame, "border", "BORDER_SUBTLE")
            end
            if myself.badge then
                OneWoW_GUI:BindThemeColor(myself.badge, "border", "BORDER_SUBTLE")
                OneWoW_GUI:BindThemeColor(myself.badge.text, "text", "TEXT_SECONDARY")
            end
        end
        if myself.marker and myself.marker:IsShown() then
            if myself._muted then
                OneWoW_GUI:BindThemeColor(myself.marker, "vertex", "TEXT_MUTED")
            else
                myself.marker:SetVertexColor(1, 1, 1, 1)
            end
        end
    end

    function card:SetChecked(checked, silent)
        self._checked = checked and true or false
        self.checkbox:SetChecked(self._checked)
        ApplyVisual(self, self:IsMouseOver())
        if not silent and self._onToggle then
            self._onToggle(self, self._checked)
        end
    end

    function card:GetChecked()
        return self._checked
    end

    function card:SetMuted(muted)
        self._muted = muted and true or false
        ApplyVisual(self, self:IsMouseOver())
    end

    function card:SetInteractive(interactive)
        self._interactive = interactive and true or false
        if self._interactive then
            self.checkbox:Enable()
        else
            self.checkbox:Disable()
        end
    end

    function card:SetBadgeText(text)
        if not text or text == "" then
            if self.badge then self.badge:Hide() end
            LayoutRightCluster()
            return
        end
        local b = EnsureBadge()
        b.text:SetText(text)
        local badgeMeasure = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        OneWoW_GUI:SafeSetFont(badgeMeasure, OneWoW_GUI:GetFont(), 9)
        badgeMeasure:SetText(text)
        b:SetWidth(max(options.badgeWidth or 0, badgeMeasure:GetStringWidth() + 18))
        OneWoW_GUI:RetireFrame(badgeMeasure)
        b:Show()
        LayoutRightCluster()
        ApplyVisual(self, self:IsMouseOver())
    end

    LayoutRightCluster()
    if options.badgeText and options.badgeText ~= "" then
        card:SetBadgeText(options.badgeText)
    end

    local tipTitle = options.tooltipTitle
    local tipBody = options.tooltipText
    local function ShowCardTip(owner)
        if (not tipTitle or tipTitle == "") and (not tipBody or tipBody == "") then return end
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        if tipTitle and tipTitle ~= "" then
            GameTooltip:SetText(tipTitle, r, g, b, 1, true)
        end
        if tipBody and tipBody ~= "" and tipBody ~= tipTitle then
            local br, bg, bb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(tipBody, br, bg, bb, true)
        end
        GameTooltip:Show()
    end
    card:SetScript("OnEnter", function(myself)
        ApplyVisual(myself, true)
        ShowCardTip(myself)
    end)
    card:SetScript("OnLeave", function(myself)
        ApplyVisual(myself, false)
        local statusOver = myself.statusHit and myself.statusHit:IsMouseOver()
        if not myself.checkbox:IsMouseOver() and not statusOver then
            GameTooltip:Hide()
        end
    end)
    card.checkbox:HookScript("OnEnter", function()
        ShowCardTip(card)
    end)
    card.checkbox:HookScript("OnLeave", function()
        if not card:IsMouseOver() then
            GameTooltip:Hide()
        end
    end)
    card:SetScript("OnClick", function(myself)
        if not myself._showCheck then
            if myself._onOpen and not myself._muted then
                myself._onOpen(myself)
            end
            return
        end
        if not myself._interactive then return end
        myself:SetChecked(not myself._checked)
    end)

    card:SetChecked(card._checked, true)

    local pad = OneWoW_GUI:GetSpacing("SM")
    local titleTopOffset = 5
    local summaryGap = 5
    local bottomPad = pad

    local function MeasureFSHeight(fs, availW)
        if not fs then return 0 end
        if availW > 20 and fs.SetWidth then
            fs:SetWidth(availW)
        end
        local _, fontSize = fs:GetFont()
        local lineH = (fontSize or 12) * 1.2
        local h1 = fs:GetStringHeight() or 0
        local unboundedW = 0
        if fs.GetUnboundedStringWidth then
            unboundedW = fs:GetUnboundedStringWidth() or 0
        end
        if unboundedW <= 0 and fs.GetStringWidth then
            unboundedW = fs:GetStringWidth() or 0
        end
        local h2 = lineH
        if availW > 0 and unboundedW > availW then
            local lines = ceil(unboundedW / availW)
            if lines > 1 then lines = lines + 1 end
            h2 = lines * lineH
        end
        if h1 > h2 then return h1 end
        return h2
    end

    local function ComputeTextWidth()
        local cardW = card:GetWidth() or 0
        if cardW <= 0 then return 0 end
        local iconFrameW = card.iconFrame and (card.iconFrame:GetWidth() or 0) or 0
        local checkW = 0
        if card._showCheck and card.checkbox then
            checkW = card.checkbox:GetWidth() or 0
        end
        if card.affectedBtn and card.affectedBtn:IsShown() then
            checkW = checkW + (card.affectedBtn:GetWidth() or 0)
        end
        if card.marker and card.marker:IsShown() then
            checkW = checkW + 16
        end
        if card.detailToggle and card.detailToggle:IsShown() then
            checkW = checkW + (card.detailToggle:GetWidth() or 0)
        end
        if card.badge and card.badge:IsShown() then
            checkW = checkW + (card.badge:GetWidth() or 0)
        end
        return cardW - iconFrameW - checkW - (OneWoW_GUI:GetSpacing("MD") * 4)
    end

    local function MeasureHeader()
        local textW = ComputeTextWidth()
        local titleH = MeasureFSHeight(card.title, textW)
        local summaryH = card._compact and 0 or MeasureFSHeight(card.summary, textW)
        local iconH = card.iconFrame and (card.iconFrame:GetHeight() or 0) or 0
        local textGap = card._compact and 0 or summaryGap
        local textTotal = titleTopOffset + titleH + textGap + summaryH + bottomPad
        local footerH = 0
        if (card.footerLeft and card.footerLeft:IsShown()) or (card.footerRight and card.footerRight:IsShown()) then
            footerH = 16
        end
        local iconTotal = iconH + (pad * 2)
        return max(card._minHeight, textTotal + footerH, iconTotal)
    end

    local function PrepareDetail()
        if not (card._detail and card._detail:IsShown() and card._detailLayout) then
            return
        end
        local innerW = (card:GetWidth() or 0) - pad * 2
        if innerW > 40 then
            card._detailLayout(innerW)
        end
    end

    local function MeasureHeight()
        PrepareDetail()
        local header = MeasureHeader()
        if card._detail and card._detail:IsShown() then
            local detailH = card._detail:GetHeight() or 0
            if detailH > 0 then
                header = header + OneWoW_GUI:GetSpacing("XS") + detailH + pad
            end
        end
        return header
    end

    card._isResizing = false
    local function Relayout()
        if card._isResizing then return end
        local desired = MeasureHeight()
        local current = card:GetHeight() or 0
        local changed = abs(desired - current) > 0.5
        if changed then
            card._isResizing = true
            card:SetHeight(desired)
            card._isResizing = false
        end
        if card._detail and card._detail:IsShown() then
            local headerH = MeasureHeader()
            card._detail:ClearAllPoints()
            card._detail:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -(headerH + OneWoW_GUI:GetSpacing("XS")))
            card._detail:SetPoint("TOPRIGHT", card, "TOPRIGHT", -pad, -(headerH + OneWoW_GUI:GetSpacing("XS")))
        end
        card.bottomY = -desired
        if changed then
            for _, fn in ipairs(card._heightListeners) do
                fn(card, desired)
            end
        end
    end
    card._relayout = Relayout

    function card:GetMeasuredHeight()
        return MeasureHeight()
    end

    function card:OnHeightChanged(fn)
        if type(fn) == "function" then
            tinsert(self._heightListeners, fn)
        end
    end

    if options.showStatus then
        local status = card:CreateTexture(nil, "OVERLAY")
        status:SetSize(14, 14)
        status:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", 4, -4)
        card.status = status
        local hit = CreateFrame("Frame", nil, card)
        hit:SetSize(18, 18)
        hit:SetPoint("CENTER", status, "CENTER")
        hit:EnableMouse(true)
        hit:SetScript("OnEnter", function(myself)
            if not card._statusTip or card._statusTip == "" then return end
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            local r, g, b = OneWoW_GUI:GetThemeColor(card._statusColor or "TEXT_PRIMARY")
            GameTooltip:SetText(card._statusTip, r, g, b, 1, true)
            GameTooltip:Show()
        end)
        hit:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        card.statusHit = hit
    end

    if options.showFooter then
        local footerLeft = self:CreateFS(card, 11)
        footerLeft:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", OneWoW_GUI:GetSpacing("MD"), 6)
        footerLeft:Hide()
        card.footerLeft = footerLeft
        local footerRight = self:CreateFS(card, 11)
        footerRight:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -OneWoW_GUI:GetSpacing("MD"), 6)
        footerRight:SetJustifyH("RIGHT")
        footerRight:Hide()
        card.footerRight = footerRight
    end

    function card:SetStatus(texture, colorKey, tip)
        if not self.status then return end
        self._statusTip = tip
        self._statusColor = colorKey
        self.status:SetTexture(texture)
        if colorKey then
            self.status:SetVertexColor(OneWoW_GUI:GetThemeColor(colorKey))
        else
            self.status:SetVertexColor(1, 1, 1, 1)
        end
    end

    function card:SetFooter(left, leftColor, right, rightColor)
        if self.footerLeft then
            if left and left ~= "" then
                self.footerLeft:SetText(left)
                self.footerLeft:Show()
                OneWoW_GUI:BindThemeColor(self.footerLeft, "text", leftColor or "TEXT_MUTED")
            else
                self.footerLeft:Hide()
            end
        end
        if self.footerRight then
            if right and right ~= "" then
                self.footerRight:SetText(right)
                self.footerRight:Show()
                OneWoW_GUI:BindThemeColor(self.footerRight, "text", rightColor or "TEXT_WARNING")
            else
                self.footerRight:Hide()
            end
        end
        if self._relayout then self._relayout() end
    end

    function card:SetAction(text, handler)
        self._onAction = handler
        if not text or text == "" then
            if self.affectedBtn then self.affectedBtn:Hide() end
            LayoutRightCluster()
            return
        end
        if not self.affectedBtn then
            self.affectedBtn = OneWoW_GUI:CreateFitTextButton(self, {
                text = text,
                height = 18,
                minWidth = 48,
                paddingX = 12,
                onClick = function()
                    if self._onAction then self._onAction() end
                end,
            })
        else
            self.affectedBtn:SetFitText(text)
            self.affectedBtn:Show()
        end
        LayoutRightCluster()
    end

    --- Body drawn under the header while shown. layout(width) sets the body's height.
    function card:SetDetail(frame, layout)
        self._detail = frame
        self._detailLayout = layout
        if frame then
            frame:SetParent(self)
            frame:Hide()
            frame:EnableMouse(true)
        end
    end

    function card:SetDetailShown(shown)
        if not self._detail then return end
        shown = shown and true or false
        local changed = self._detail:IsShown() ~= shown
        self._detail:SetShown(shown)
        if changed then
            AnchorIcon()
        end
        LayoutRightCluster()
        if changed then
            self:_relayout()
        end
    end

    --- Button parked just left of the checkbox. Hidden buttons are skipped.
    function card:SetDetailToggle(button)
        self.detailToggle = button
        if button then
            button:SetParent(self)
        end
        LayoutRightCluster()
    end

    function card:SetMarker(atlas)
        if not atlas or atlas == "" then
            if self.marker then self.marker:Hide() end
            LayoutRightCluster()
            return
        end
        if not self.marker then
            self.marker = self:CreateTexture(nil, "ARTWORK")
            self.marker:SetSize(12, 12)
        end
        self.marker:SetAtlas(atlas, false)
        self.marker:Show()
        LayoutRightCluster()
        ApplyVisual(self, self:IsMouseOver())
    end

    function card:SetAlert(alert)
        self._alert = alert and true or false
        ApplyVisual(self, self:IsMouseOver())
    end

    card:HookScript("OnSizeChanged", function()
        Relayout()
        C_Timer.After(0, Relayout)
    end)
    self:AddFontReflow(card, Relayout)
    C_Timer.After(0, Relayout)
    C_Timer.After(0.05, Relayout)

    return card
end

--- One warning row: icon, text, optional dismiss link.
---@param parent Frame
---@return Frame
function OneWoW_GUI:CreateNoticeRow(parent)
    local row = self:CreateFrame(parent, {
        height = 36,
        bgColor = "BG_SECONDARY",
        borderColor = "TEXT_WARNING",
        shadow = true,
    })
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(16, 16)
    icon:SetPoint("LEFT", row, "LEFT", 10, 0)
    icon:SetAtlas("transmog-icon-warning", false)
    self:BindThemeColor(icon, "vertex", "TEXT_WARNING")

    local dismiss = self:CreateTextLink(row, {
        text = "",
        fontSize = 11,
        onClick = function()
            if row._onDismiss then row._onDismiss() end
        end,
    })
    dismiss:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    dismiss:Hide()
    row.dismiss = dismiss

    local text = self:CreateFS(row, 12)
    text:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    text:SetPoint("RIGHT", row, "RIGHT", -10, 0)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    self:BindThemeColor(text, "text", "TEXT_WARNING")
    row.text = text

    function row:SetNotice(body, dismissText, onDismiss)
        self.text:SetText(body or "")
        self._onDismiss = onDismiss
        if dismissText and dismissText ~= "" and onDismiss then
            self.dismiss:SetText(dismissText)
            self.dismiss:Show()
            self.text:SetPoint("RIGHT", self.dismiss, "LEFT", -8, 0)
        else
            self.dismiss:Hide()
            self.text:SetPoint("RIGHT", self, "RIGHT", -10, 0)
        end
    end

    function row:GetMeasuredHeight()
        return 36
    end

    return row
end

--- Stack the shown rows in `host` and set its height. Hidden rows take no space.
---@param host Frame
---@param rows Frame[]
function OneWoW_GUI:LayoutNoticeRows(host, rows)
    local gap = self:SettingsPageGap()
    local y = 0
    local shown = 0
    for _, row in ipairs(rows) do
        if row:IsShown() then
            if shown > 0 then y = y + gap end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, -y)
            local h = (row.GetMeasuredHeight and row:GetMeasuredHeight()) or row:GetHeight() or 36
            y = y + h
            shown = shown + 1
        end
    end
    host:SetHeight(math.max(y, 1))
    host:SetShown(shown > 0)
end

--- Title plus one or two columns of command / description lines.
---@param parent Frame
---@param options table { title, columns = { { title, lines = { { left, right } } } }, shadow }
---@return Frame
function OneWoW_GUI:CreateSplitTextCard(parent, options)
    options = options or {}
    local card = self:CreateFrame(parent, {
        height = 48,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = options.shadow ~= false,
    })
    local title = self:CreateFS(card, 16)
    title:SetPoint("TOPLEFT", card, "TOPLEFT", 15, -12)
    title:SetPoint("TOPRIGHT", card, "TOPRIGHT", -15, -12)
    title:SetJustifyH("LEFT")
    title:SetText(options.title or "")
    self:BindThemeColor(title, "text", "ACCENT_PRIMARY")

    local rule = card:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -36)
    rule:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -36)
    self:BindThemeColor(rule, "texture", "BORDER_SUBTLE")

    card._columns = options.columns or {}
    card._heads = {}
    card._lines = {}
    local LINE_H = 20

    local function Build()
        for _, head in ipairs(card._heads) do head:Hide() end
        for _, line in ipairs(card._lines) do
            line.left:Hide()
            line.right:Hide()
        end
        local headN, lineN = 0, 0
        local function Head(parentFrame)
            headN = headN + 1
            local fs = card._heads[headN]
            if not fs then
                fs = OneWoW_GUI:CreateFS(card, 10)
                self:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
                card._heads[headN] = fs
            end
            fs:SetParent(parentFrame)
            fs:Show()
            return fs
        end
        local function Line()
            lineN = lineN + 1
            local row = card._lines[lineN]
            if not row then
                row = {
                    left = OneWoW_GUI:CreateFS(card, 12),
                    right = OneWoW_GUI:CreateFS(card, 12),
                }
                self:BindThemeColor(row.left, "text", "TEXT_PRIMARY")
                self:BindThemeColor(row.right, "text", "TEXT_SECONDARY")
                row.right:SetJustifyH("LEFT")
                card._lines[lineN] = row
            end
            row.left:Show()
            row.right:Show()
            return row
        end
        card._builtHeads = {}
        card._builtLines = {}
        for index, col in ipairs(card._columns) do
            local head = Head(card)
            head:SetText(col.title or "")
            card._builtHeads[index] = head
            card._builtLines[index] = {}
            for _, item in ipairs(col.lines or {}) do
                local row = Line()
                row.left:SetText(item[1] or item.left or "")
                row.right:SetText(item[2] or item.right or "")
                card._builtLines[index][#card._builtLines[index] + 1] = row
            end
        end
    end

    local function Place()
        local width = card:GetWidth() or 0
        if width < 80 then
            if (card._placeTries or 0) < 8 then
                card._placeTries = (card._placeTries or 0) + 1
                C_Timer.After(0, Place)
            end
            return
        end
        card._placeTries = 0
        local count = #card._columns
        if count < 1 then return end
        local gap = OneWoW_GUI:GetSpacing("MD")
        local colW = (width - 24 - gap * (count - 1)) / count
        for index, col in ipairs(card._columns) do
            local x = 12 + (index - 1) * (colW + gap)
            local head = card._builtHeads[index]
            head:ClearAllPoints()
            head:SetPoint("TOPLEFT", card, "TOPLEFT", x + 4, -44)
            head:SetWidth(math.max(20, colW - 8))
            local y = -44 - 18
            for _, row in ipairs(card._builtLines[index]) do
                row.left:ClearAllPoints()
                row.left:SetPoint("TOPLEFT", card, "TOPLEFT", x + 8, y)
                row.left:SetWidth(math.max(20, colW * 0.42))
                row.right:ClearAllPoints()
                row.right:SetPoint("TOPLEFT", row.left, "TOPRIGHT", 8, 0)
                row.right:SetWidth(math.max(20, colW * 0.5))
                y = y - LINE_H
            end
        end
    end

    function card:Measure()
        local most = 0
        for _, col in ipairs(self._columns) do
            local n = 1 + #(col.lines or {})
            if n > most then most = n end
        end
        if most < 1 then return 48 end
        return 44 + 18 + (most - 1) * LINE_H + 16
    end

    function card:GetMeasuredHeight()
        return self:Measure()
    end

    Build()
    card:HookScript("OnSizeChanged", Place)
    C_Timer.After(0, Place)
    return card
end

local commandGroups = {}

--- Player slash commands for one loaded addon. `lines` are { cmd, localeKey }.
---@param group table addon, order, titleKey, lines
function OneWoW_GUI:RegisterCommandGroup(group)
    commandGroups[#commandGroups + 1] = group
end

--- Command blocks for OneWoW plus every suite addon that is loaded right now.
---@return table[] { title, addon, lines = { { cmd, desc } } }
function OneWoW_GUI:GetLoadedCommandGroups()
    local L = OneWoW.Locale:GetTable("OneWoW")
    local list = {}
    for _, group in ipairs(commandGroups) do
        if group.addon == "OneWoW" or C_AddOns.IsAddOnLoaded(group.addon) then
            local lines = {}
            for _, line in ipairs(group.lines) do
                lines[#lines + 1] = { line[1], L[line[2]] }
            end
            list[#list + 1] = {
                title = L[group.titleKey],
                addon = group.addon,
                lines = lines,
                order = group.order or 100,
            }
        end
    end
    sort(list, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.title < b.title
    end)
    return list
end

--- Slash lines registered for one addon. Includes the description in the
--- current language. Empty when that addon has no registered commands.
---@param addonName string
---@return table[] { cmd, desc }
function OneWoW_GUI:GetAddonCommandLines(addonName)
    local L = OneWoW.Locale:GetTable("OneWoW")
    for _, group in ipairs(commandGroups) do
        if group.addon == addonName then
            local lines = {}
            for _, line in ipairs(group.lines) do
                lines[#lines + 1] = { line[1], L[line[2]] }
            end
            return lines
        end
    end
    return {}
end

--- Command Options panel. One bubble per loaded addon, three columns.
--- Core is always the first block. Fewer than three addons use fewer columns.
---@param parent Frame
---@param options table|nil title
---@return Frame
function OneWoW_GUI:CreateCommandList(parent, options)
    options = options or {}
    local card = self:CreateFrame(parent, {
        height = 48,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local title = self:CreateFS(card, 16)
    title:SetPoint("TOPLEFT", card, "TOPLEFT", 15, -12)
    title:SetPoint("TOPRIGHT", card, "TOPRIGHT", -15, -12)
    title:SetJustifyH("LEFT")
    title:SetText(options.title or "")
    self:BindThemeColor(title, "text", "ACCENT_PRIMARY")

    card._groups = {}
    card._rows = {}
    card._sections = {}
    card._sectionN = 0
    card._height = 48
    local LINE_H = 20
    local HEAD_H = 22
    local GROUP_GAP = 10

    local function Acquire(kind)
        for _, row in ipairs(card._rows) do
            if not row._used and row.kind == kind then
                row._used = true
                if row.head then row.head:Show() end
                if row.icon then row.icon:Show() end
                if row.left then row.left:Show() end
                if row.right then row.right:Show() end
                return row
            end
        end
        local row = { kind = kind, _used = true }
        if kind == "head" then
            row.icon = self:CreateFeatureIcon(card, { size = 16, plate = false })
            row.head = self:CreateFS(card, 12)
            self:BindThemeColor(row.head, "text", "ACCENT_PRIMARY")
        else
            row.left = self:CreateFS(card, 12)
            row.right = self:CreateFS(card, 12)
            row.left:SetJustifyH("LEFT")
            row.right:SetJustifyH("LEFT")
            self:BindThemeColor(row.left, "text", "TEXT_PRIMARY")
            self:BindThemeColor(row.right, "text", "TEXT_SECONDARY")
        end
        card._rows[#card._rows + 1] = row
        return row
    end

    local function HideUnused()
        for _, row in ipairs(card._rows) do
            if not row._used then
                if row.head then row.head:Hide() end
                if row.icon then row.icon:Hide() end
                if row.left then row.left:Hide() end
                if row.right then row.right:Hide() end
            end
        end
    end

    local function AcquireSection()
        card._sectionN = card._sectionN + 1
        local section = card._sections[card._sectionN]
        if not section then
            section = OneWoW_GUI:CreateFrame(card, {
                backdrop = Constants.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = false,
            })
            card._sections[card._sectionN] = section
        end
        section:Show()
        return section
    end

    local function HideSections()
        for i = card._sectionN + 1, #card._sections do
            card._sections[i]:Hide()
        end
    end

    function card:SetGroups(groups)
        if self._applying then return end
        self._applying = true
        self._groups = groups or {}
        for _, row in ipairs(self._rows) do
            row._used = false
        end
        self._sectionN = 0
        for _, section in ipairs(self._sections) do
            section:Hide()
        end
        local width = self:GetWidth() or 0
        if width < 80 then
            HideUnused()
            self._applying = false
            if (self._tries or 0) < 8 then
                self._tries = (self._tries or 0) + 1
                C_Timer.After(0, function()
                    self:SetGroups(self._groups)
                end)
            end
            return
        end
        self._tries = 0
        local count = #self._groups
        local columns = count
        if columns > 3 then columns = 3 end
        if columns < 1 then columns = 1 end
        local usable = width - 24
        local colW = (usable - GROUP_GAP * (columns - 1)) / columns
        local y = -40
        local rowTop = y
        local rowH = 0
        for index, group in ipairs(self._groups) do
            local col = (index - 1) % columns
            if col == 0 and index > 1 then
                y = rowTop - rowH - GROUP_GAP
                rowTop = y
                rowH = 0
            end
            local section = AcquireSection()
            local head = Acquire("head")
            head.icon:SetParent(section)
            head.head:SetParent(section)
            if group.addon == "OneWoW" then
                head.icon:SetFeatureFace({ texture = OneWoW_GUI:GetBrandIcon(), texCoords = { 0, 1, 0, 1 } })
            else
                local face = OneWoW:GetFeatureIcon(group.addon)
                head.icon:SetFeatureFace(face or { texture = OneWoW_GUI:GetBrandIcon() })
            end
            head.icon:ClearAllPoints()
            head.icon:SetPoint("TOPLEFT", section, "TOPLEFT", 10, -10)
            head.head:ClearAllPoints()
            head.head:SetPoint("LEFT", head.icon, "RIGHT", 6, 0)
            head.head:SetWidth(math.max(40, colW - 48))
            head.head:SetText(group.title)
            local lineY = -10 - HEAD_H
            local cmdW = math.floor(colW * 0.42)
            if cmdW < 64 then cmdW = 64 end
            if cmdW > colW - 80 then cmdW = math.max(40, colW - 80) end
            for _, item in ipairs(group.lines) do
                local line = Acquire("line")
                line.left:SetParent(section)
                line.right:SetParent(section)
                line.left:ClearAllPoints()
                line.left:SetPoint("TOPLEFT", section, "TOPLEFT", 10, lineY)
                line.left:SetWidth(cmdW)
                line.left:SetText(item[1])
                line.right:ClearAllPoints()
                line.right:SetPoint("TOPLEFT", line.left, "TOPRIGHT", 8, 0)
                line.right:SetPoint("TOPRIGHT", section, "TOPRIGHT", -10, lineY)
                line.right:SetText(item[2])
                lineY = lineY - LINE_H
            end
            local h = 10 + HEAD_H + (#group.lines * LINE_H) + 10
            local x = 12 + col * (colW + GROUP_GAP)
            section:ClearAllPoints()
            section:SetPoint("TOPLEFT", card, "TOPLEFT", x, rowTop)
            section:SetWidth(colW)
            section:SetHeight(h)
            if h > rowH then rowH = h end
        end
        y = rowTop - rowH - GROUP_GAP
        HideSections()
        HideUnused()
        self._height = math.max(48, math.abs(y) + 6)
        self:SetHeight(self._height)
        self._applying = false
    end

    function card:Measure()
        return self._height or 48
    end

    function card:GetMeasuredHeight()
        return self:Measure()
    end

    card:HookScript("OnSizeChanged", function(self, width)
        if self._applying then return end
        if self._groups and width and width >= 80 then
            self:SetGroups(self._groups)
        end
    end)
    return card
end

--- Home feature card. Status, addon icon, name, and arrow share one line.
--- Summary sits under the name. Commands and the version share the bottom.
---@param parent Frame
---@param options table|nil title, summary, addonName, onClick
---@return Button
function OneWoW_GUI:CreateFeatureStatusCard(parent, options)
    options = options or {}
    local card = CreateFrame("Button", nil, parent)
    card:SetHeight(118)
    card._roundShadow = options.shadow ~= false
    card._minHeight = 118
    self:ApplyRoundChrome(card, Constants.BACKDROP_INNER_NO_INSETS, "panel")
    self:BindThemeColor(card, "bg", "BG_SECONDARY")
    self:BindThemeColor(card, "border", "BORDER_SUBTLE")
    card:RegisterForClicks("LeftButtonUp")

    local status = self:CreateStatusMark(card, { size = 14 })
    card.status = status

    local featureIcon = self:CreateFeatureIcon(card, {
        addonName = options.addonName,
        size = 36,
        texture = options.iconTexture,
        atlas = options.iconAtlas,
        texCoords = options.iconTexCoords,
        plate = options.iconPlate,
    })
    card.featureIcon = featureIcon
    card.icon = featureIcon.icon

    local marker = card:CreateTexture(nil, "ARTWORK")
    marker:SetSize(12, 12)
    marker:Hide()
    card.marker = marker

    local title = self:CreateFS(card, 13)
    title:SetJustifyH("LEFT")
    title:SetJustifyV("MIDDLE")
    title:SetWordWrap(false)
    title:SetText(options.title or "")
    self:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    card.title = title

    local summary = self:CreateFS(card, 11)
    summary:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    summary:SetJustifyH("LEFT")
    summary:SetJustifyV("TOP")
    summary:SetWordWrap(true)
    summary:SetText(options.summary or "")
    self:BindThemeColor(summary, "text", "TEXT_SECONDARY")
    card.summary = summary

    local footerLeft = self:CreateFS(card, 11)
    footerLeft:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 10, 8)
    footerLeft:SetJustifyH("LEFT")
    footerLeft:SetWordWrap(false)
    footerLeft:Hide()
    self:BindThemeColor(footerLeft, "text", "TEXT_MUTED")
    card.footerLeft = footerLeft

    local footerRight = self:CreateFS(card, 11)
    footerRight:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -10, 8)
    footerRight:SetJustifyH("RIGHT")
    footerRight:SetWordWrap(false)
    footerRight:Hide()
    self:BindThemeColor(footerRight, "text", "TEXT_WARNING")
    card.footerRight = footerRight

    local function Paint(hover)
        local borderKey = "BORDER_SUBTLE"
        if card._alert then
            borderKey = "TEXT_WARNING"
        elseif hover and card._hoverable then
            borderKey = "BORDER_FOCUS"
        end
        self:BindThemeColor(card, "bg", (hover and card._hoverable) and "BG_HOVER" or "BG_SECONDARY")
        self:BindThemeColor(card, "border", borderKey)
        if card._muted then
            self:BindThemeColor(title, "text", "TEXT_MUTED")
            self:BindThemeColor(summary, "text", "TEXT_MUTED")
            featureIcon:SetMuted(true)
            if marker:IsShown() then
                self:BindThemeColor(marker, "vertex", "TEXT_MUTED")
            end
        else
            self:BindThemeColor(title, "text", "ACCENT_PRIMARY")
            self:BindThemeColor(summary, "text", "TEXT_SECONDARY")
            featureIcon:SetMuted(false)
            if marker:IsShown() then
                marker:SetVertexColor(1, 1, 1, 1)
            end
        end
    end

    function card:SetStatus(texture, colorKey, tip)
        status:SetMark(texture, colorKey, tip)
    end

    function card:SetMuted(muted)
        self._muted = muted and true or false
        Paint(self:IsMouseOver())
    end

    function card:SetHoverable(hoverable)
        self._hoverable = hoverable and true or false
        Paint(self:IsMouseOver())
    end

    function card:SetAlert(alert)
        self._alert = alert and true or false
        Paint(self:IsMouseOver())
    end

    card._commands = {}
    card._cmdRows = {}

    function card:SetFooter(left, right)
        self._footerLeft = left or ""
        self._footerRight = right or ""
        if self._footerRight ~= "" then
            footerRight:SetText(self._footerRight)
            footerRight:Show()
        else
            footerRight:Hide()
        end
        if self._footerLeft ~= "" then
            footerLeft:SetText(self._footerLeft)
            footerLeft:Show()
        else
            footerLeft:Hide()
        end
        if self.Reflow then
            self:Reflow()
        end
    end

    function card:SetCommands(lines)
        self._commands = lines or {}
        if self.Reflow then
            self:Reflow()
        end
    end

    function card:SetAction(text, handler)
        self._onAction = handler
        if not text or text == "" then
            if self.action then self.action:Hide() end
            return
        end
        if not self.action then
            self.action = OneWoW_GUI:CreateFitTextButton(self, {
                text = text,
                height = 18,
                minWidth = 48,
                paddingX = 12,
                onClick = function()
                    if self._onAction then self._onAction() end
                end,
            })
            self.action:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -8, 6)
        else
            self.action:SetFitText(text)
            self.action:Show()
        end
    end

    function card:SetMarker(atlas)
        if not atlas or atlas == "" then
            marker:Hide()
        else
            marker:SetAtlas(atlas, false)
            marker:Show()
        end
        Paint(self:IsMouseOver())
        if self.Reflow then
            self:Reflow()
        end
    end

    function card:OnHeightChanged(fn)
        self._heightListeners = self._heightListeners or {}
        tinsert(self._heightListeners, fn)
    end

    function card:Measure()
        return self._contentHeight or self._minHeight
    end

    function card:GetMeasuredHeight()
        return self._contentHeight or self._minHeight
    end

    card:SetScript("OnEnter", function(myself)
        Paint(true)
        if myself._hoverable then
            SetCursor("Interface\\CURSOR\\Point")
        end
    end)
    card:SetScript("OnLeave", function(myself)
        Paint(false)
        ResetCursor()
    end)
    card:SetScript("OnClick", function(myself)
        if myself._onClick then myself._onClick(myself) end
    end)
    card._onClick = options.onClick

    local function AcquireCmdRow()
        for _, row in ipairs(card._cmdRows) do
            if not row._used then
                row._used = true
                row.cmd:Show()
                row.desc:Show()
                return row
            end
        end
        local row = { _used = true }
        row.cmd = OneWoW_GUI:CreateFS(card, 11)
        row.desc = OneWoW_GUI:CreateFS(card, 11)
        row.cmd:SetJustifyH("LEFT")
        row.desc:SetJustifyH("LEFT")
        row.cmd:SetWordWrap(false)
        row.desc:SetWordWrap(false)
        OneWoW_GUI:BindThemeColor(row.cmd, "text", "TEXT_PRIMARY")
        OneWoW_GUI:BindThemeColor(row.desc, "text", "TEXT_SECONDARY")
        card._cmdRows[#card._cmdRows + 1] = row
        return row
    end

    function card:Reflow()
        if self._reflowing then return end
        local w = self:GetWidth() or 0
        if w < 80 then return end
        self._reflowing = true
        local iconH = featureIcon:GetHeight() or 36
        local iconW = featureIcon:GetWidth() or 36
        local iconX = 8 + 14 + 6
        featureIcon:ClearAllPoints()
        featureIcon:SetPoint("TOPLEFT", self, "TOPLEFT", iconX, -10)
        status:ClearAllPoints()
        status:SetPoint("RIGHT", featureIcon, "LEFT", -6, 0)
        marker:ClearAllPoints()
        if marker:IsShown() then
            marker:SetPoint("CENTER", self, "TOPRIGHT", -16, -(10 + iconH / 2))
        end
        local titleRight = marker:IsShown() and 28 or 10
        title:ClearAllPoints()
        title:SetPoint("LEFT", featureIcon, "RIGHT", 8, 0)
        title:SetWidth(math.max(20, w - iconX - iconW - 8 - titleRight))
        local textLeft = iconX + iconW + 8
        local textW = math.max(20, w - textLeft - 10)
        summary:ClearAllPoints()
        summary:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
        summary:SetWidth(textW)
        local summaryH = summary:GetStringHeight() or 0
        local showLeft = footerLeft:IsShown()
        local showRight = footerRight:IsShown()
        local showAction = self.action and self.action:IsShown()
        local commands = self._commands or {}
        local lines = #commands
        if showLeft then lines = lines + 1 end
        if lines < 1 and (showRight or showAction) then lines = 1 end
        local contentH = 10 + iconH + 6 + summaryH + 8 + (lines * 16) + 10
        if contentH < 96 then contentH = 96 end
        local prevContent = self._contentHeight
        self._contentHeight = contentH
        local boxH = self:GetHeight() or 0
        if boxH < contentH then boxH = contentH end
        local y = -(boxH - 10 - (lines * 16))
        for _, row in ipairs(self._cmdRows) do
            row._used = false
        end
        if showLeft then
            footerLeft:ClearAllPoints()
            footerLeft:SetPoint("TOPLEFT", self, "TOPLEFT", 10, y)
            footerLeft:SetWidth(math.max(20, w - (showRight and 140 or 20)))
            y = y - 16
        end
        local lastY = y
        for index, item in ipairs(commands) do
            local row = AcquireCmdRow()
            local last = index == #commands
            row.cmd:SetText(item[1] or "")
            local cmdW = row.cmd:GetStringWidth() or 40
            if cmdW < 36 then cmdW = 36 end
            if cmdW > w * 0.4 then cmdW = math.floor(w * 0.4) end
            local reserve = (last and showRight) and 120 or 10
            row.cmd:ClearAllPoints()
            row.cmd:SetPoint("TOPLEFT", self, "TOPLEFT", 10, y)
            row.cmd:SetWidth(cmdW)
            row.desc:ClearAllPoints()
            row.desc:SetPoint("TOPLEFT", row.cmd, "TOPRIGHT", 8, 0)
            row.desc:SetWidth(math.max(20, w - 10 - cmdW - 8 - reserve))
            row.desc:SetText(item[2] or "")
            lastY = y
            y = y - 16
        end
        for _, row in ipairs(self._cmdRows) do
            if not row._used then
                row.cmd:Hide()
                row.desc:Hide()
            end
        end
        if showAction then
            self.action:ClearAllPoints()
            self.action:SetPoint("TOPRIGHT", self, "TOPRIGHT", -8, lastY + 2)
        end
        if showRight then
            footerRight:ClearAllPoints()
            if showAction then
                footerRight:SetPoint("RIGHT", self.action, "LEFT", -8, 0)
            else
                footerRight:SetPoint("TOPRIGHT", self, "TOPRIGHT", -10, lastY)
            end
        end
        local prevH = self:GetHeight() or 0
        local stretched = prevContent and prevH > prevContent + 1
        if (not stretched and math.abs(prevH - contentH) > 0.5) or prevH < contentH - 0.5 then
            self:SetHeight(contentH)
        end
        self._reflowing = false
        if (not prevContent or math.abs(prevContent - contentH) > 0.5) and self._heightListeners then
            for _, fn in ipairs(self._heightListeners) do
                fn()
            end
        end
    end
    card:HookScript("OnSizeChanged", function()
        card:Reflow()
    end)
    self:AddFontReflow(card, function()
        card:Reflow()
    end)
    Paint(false)
    return card
end

--- One-line status bar: mark, label, centered value, room on the right for a link.
---@param parent Frame
---@return Frame
function OneWoW_GUI:CreateStatusLine(parent)
    local bar = self:CreateFrame(parent, {
        height = 32,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local mark = self:CreateStatusMark(bar, { size = 14 })
    mark:SetPoint("LEFT", bar, "LEFT", 12, 0)
    bar.mark = mark

    local label = self:CreateFS(bar, 12)
    label:SetPoint("LEFT", mark, "RIGHT", 8, 0)
    label:SetJustifyH("LEFT")
    self:BindThemeColor(label, "text", "TEXT_PRIMARY")
    bar.label = label

    local center = self:CreateFS(bar, 12)
    center:SetPoint("CENTER", bar, "CENTER", 0, 0)
    self:BindThemeColor(center, "text", "TEXT_MUTED")
    bar.center = center

    function bar:SetStatus(texture, colorKey)
        mark:SetMark(texture, colorKey)
    end

    function bar:SetText(text)
        label:SetText(text or "")
    end

    function bar:SetCenter(text)
        center:SetText(text or "")
    end

    function bar:Measure()
        return 32
    end

    function bar:GetMeasuredHeight()
        return 32
    end

    return bar
end

--- Centered suite logo, link row, and thanks line. The logo is a feature icon
--- with no extra plate, at logo size.
---@param parent Frame
---@param options table logo, logoSize, links, thanksTitle, thanksNames
---@return Frame
function OneWoW_GUI:CreateBrandHeader(parent, options)
    options = options or {}
    local logoSize = options.logoSize or 128
    local host = self:CreateLayoutFrame(parent)
    local logo = self:CreateFeatureIcon(host, {
        size = logoSize,
        texture = options.logo,
        plate = false,
    })
    logo:SetPoint("TOP", host, "TOP", 0, 0)
    host.logo = logo

    local linkY = -(logoSize + 8)
    local previousRight
    local leftLink
    for _, link in ipairs(options.links or {}) do
        local btn = self:CreateTextLink(host, {
            text = link.text,
            fontSize = 14,
            onClick = link.onClick,
        })
        if link.side == "right" then
            if previousRight then
                btn:SetPoint("RIGHT", previousRight, "LEFT", -16, 0)
            else
                btn:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, linkY)
            end
            previousRight = btn
        else
            if not leftLink then
                btn:SetPoint("TOPLEFT", host, "TOPLEFT", 0, linkY)
                leftLink = btn
            else
                btn:SetPoint("LEFT", leftLink, "RIGHT", 16, 0)
                leftLink = btn
            end
        end
    end

    local thanksTitle = self:CreateFS(host, 11)
    thanksTitle:SetPoint("TOPLEFT", host, "TOPLEFT", 0, linkY - 28)
    thanksTitle:SetText(options.thanksTitle or "")
    self:BindThemeColor(thanksTitle, "text", "ACCENT_PRIMARY")

    local thanksNames = self:CreateFS(host, 11)
    thanksNames:SetPoint("LEFT", thanksTitle, "RIGHT", 10, 0)
    thanksNames:SetPoint("RIGHT", host, "RIGHT", 0, 0)
    thanksNames:SetJustifyH("LEFT")
    thanksNames:SetWordWrap(false)
    thanksNames:SetText(options.thanksNames or "")
    self:BindThemeColor(thanksNames, "text", "TEXT_SECONDARY")

    local height = logoSize + 8 + 24 + 8 + 20
    host:SetHeight(height)

    function host:Measure()
        return height
    end

    function host:GetMeasuredHeight()
        return height
    end

    return host
end

--- Indented selectable row for Manage Features data-store sub-rows.
--- Thin preset over CreateSelectableCard: smaller icon/text and a left inset so
--- children align under the midpoint of their parent's icon. Returns the card
--- frame (same stacking contract as CreateSelectableCard) and reuses all of its
--- behavior (muted, non-interactive, badge, "What's affected?" link).
---@param parent Frame
---@param options table?
---@return Button card
function OneWoW_GUI:CreateSelectableSubCard(parent, options)
    options = options or {}
    local parentIconSize = Constants.GUI.SELECTABLE_CARD_ICON_SIZE
    local defaultIndent = OneWoW_GUI:GetSpacing("MD") + (parentIconSize + 8) / 2

    local subOptions = {}
    for k, v in pairs(options) do
        subOptions[k] = v
    end
    subOptions.indent = options.indent or defaultIndent
    subOptions.height = options.height or OneWoW_GUI:StandardListRowHeight(1)
    subOptions.iconSize = options.iconSize or 36
    subOptions.titleSize = options.titleSize or 12
    subOptions.summarySize = options.summarySize or 10

    return OneWoW_GUI:CreateSelectableCard(parent, subOptions)
end

function OneWoW_GUI:CreateVerticalPaneResizer(options)
    options = options or {}
    local parent = options.parent
    local leftPanel = options.leftPanel
    local rightPanel = options.rightPanel
    if not parent or not leftPanel or not rightPanel then
        error("OneWoW_GUI:CreateVerticalPaneResizer requires parent, leftPanel, and rightPanel")
    end

    local dividerWidth = options.dividerWidth or 6
    local leftMinWidth = options.leftMinWidth or 200
    local rightMinWidth = options.rightMinWidth or 280
    local splitPadding = options.splitPadding
    if splitPadding == nil then
        splitPadding = dividerWidth + 10
    end
    local bottomOuterInset = options.bottomOuterInset or 5
    local rightOuterInset = options.rightOuterInset or 5
    local resizeCap = options.resizeCap or 0.95
    local mainFrame = options.mainFrame -- widened when drag would leave less than dynamic right reserve
    local getMinRightWidth = options.getMinRightWidth -- fun() -> number; used only to grow mainFrame (e.g. unbounded text width)
    local onWidthChanged = options.onWidthChanged -- fun(leftWidth) after mouse release (persist)
    local maxAutoGrowSteps = options.maxAutoGrowSteps or 12 -- max mainFrame widen attempts per drag tick; handles deferred layout width

    local function effectiveRightReserveForGrow()
        local r = rightMinWidth
        if getMinRightWidth then
            local n = getMinRightWidth()
            if type(n) == "number" and n > r then
                r = n
            end
        end
        return r
    end

    local divider = CreateFrame("Button", nil, parent)
    divider:SetWidth(dividerWidth)
    divider:SetPoint("TOPLEFT", leftPanel, "TOPRIGHT", 0, 0)
    divider:SetPoint("BOTTOM", parent, "BOTTOM", 0, bottomOuterInset)
    divider:EnableMouse(true)

    local dividerTex = divider:CreateTexture(nil, "OVERLAY")
    dividerTex:SetWidth(2)
    dividerTex:SetPoint("TOP", divider, "TOP", 0, 0)
    dividerTex:SetPoint("BOTTOM", divider, "BOTTOM", 0, 0)
    OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")

    divider:SetScript("OnEnter", function()
        OneWoW_GUI:BindThemeColor(dividerTex, "texture", "ACCENT_PRIMARY")
        SetCursor("UI_RESIZE_CURSOR")
    end)
    divider:SetScript("OnLeave", function(myself)
        if not myself._owPaneDragActive then
            OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")
            SetCursor(nil)
        end
    end)

    divider:SetScript("OnMouseDown", function(myself, button)
        if button == "LeftButton" then
            myself._owPaneDragActive = true
            local x = GetCursorPosition()
            myself._owPaneStartCursorX = x / myself:GetEffectiveScale()
            myself._owPaneStartLeftW = leftPanel:GetWidth()
            myself:SetScript("OnUpdate", myself._owPaneDragUpdate)
        end
    end)

    divider:SetScript("OnMouseUp", function(myself, button)
        if button == "LeftButton" and myself._owPaneDragActive then
            myself._owPaneDragActive = false
            OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")
            SetCursor(nil)
            myself:SetScript("OnUpdate", nil)
            if onWidthChanged then
                onWidthChanged(leftPanel:GetWidth())
            end
        end
    end)

    -- Installed as OnUpdate only between mouse down and up.
    divider._owPaneDragUpdate = function(myself)
        local cursorX = GetCursorPosition() / myself:GetEffectiveScale()
        local delta = cursorX - myself._owPaneStartCursorX
        local desiredLeftWidth = max(leftMinWidth, myself._owPaneStartLeftW + delta)

        local neededRightGrow = effectiveRightReserveForGrow()
        local screenMax = floor(GetScreenWidth() * resizeCap)
        -- Grow host until tab can fit desiredLeft + dynamic right reserve (handles layout lag with multiple steps).
        if mainFrame then
            for _ = 1, maxAutoGrowSteps do
                local tabW = parent:GetWidth()
                local minTabW = desiredLeftWidth + neededRightGrow + splitPadding
                if tabW >= minTabW then
                    break
                end
                local gap = minTabW - tabW
                local shortage = max(1, ceil(gap - 1e-6))
                local currentMainW = mainFrame:GetWidth()
                local newMainW = min(currentMainW + shortage, screenMax)
                if newMainW <= currentMainW then
                    break
                end
                mainFrame:SetWidth(newMainW)
            end
        end

        local tabWidth = parent:GetWidth()
        -- Clamp uses fixed rightMinWidth only
        local maxLeftWidth = tabWidth - rightMinWidth - splitPadding
        if maxLeftWidth < leftMinWidth then
            maxLeftWidth = leftMinWidth
        end
        local newLeftWidth = max(leftMinWidth, min(desiredLeftWidth, maxLeftWidth))
        leftPanel:SetWidth(newLeftWidth)
    end

    rightPanel:ClearAllPoints()
    rightPanel:SetPoint("TOPLEFT", divider, "TOPRIGHT", 0, 0)
    rightPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -rightOuterInset, bottomOuterInset)

    parent:HookScript("OnSizeChanged", function(_, w)
        local maxLeftWidth = w - rightMinWidth - splitPadding
        if maxLeftWidth < leftMinWidth then
            maxLeftWidth = leftMinWidth
        end
        local currentLeftWidth = leftPanel:GetWidth()
        if currentLeftWidth > maxLeftWidth then
            leftPanel:SetWidth(maxLeftWidth)
        end
    end)

    return divider
end

function OneWoW_GUI:CreateHorizontalPaneResizer(options)
    options = options or {}
    local parent = options.parent
    local topPanel = options.topPanel
    local bottomPanel = options.bottomPanel
    if not parent or not topPanel or not bottomPanel then
        error("OneWoW_GUI:CreateHorizontalPaneResizer requires parent, topPanel, and bottomPanel")
    end

    local dividerHeight = options.dividerHeight or 6
    local topMinHeight = options.topMinHeight or 100
    local bottomMinHeight = options.bottomMinHeight or 60
    local onHeightChanged = options.onHeightChanged

    local divider = CreateFrame("Button", nil, parent)
    divider:SetHeight(dividerHeight)
    divider:SetPoint("TOPLEFT", topPanel, "BOTTOMLEFT", 0, 0)
    divider:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
    divider:EnableMouse(true)

    local dividerTex = divider:CreateTexture(nil, "OVERLAY")
    dividerTex:SetHeight(2)
    dividerTex:SetPoint("LEFT", divider, "LEFT", 0, 0)
    dividerTex:SetPoint("RIGHT", divider, "RIGHT", 0, 0)
    OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")

    divider:SetScript("OnEnter", function()
        OneWoW_GUI:BindThemeColor(dividerTex, "texture", "ACCENT_PRIMARY")
        SetCursor("UI_RESIZE_CURSOR")
    end)
    divider:SetScript("OnLeave", function(myself)
        if not myself._owPaneDragActive then
            OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")
            SetCursor(nil)
        end
    end)

    divider:SetScript("OnMouseDown", function(myself, button)
        if button == "LeftButton" then
            myself._owPaneDragActive = true
            local _, y = GetCursorPosition()
            myself._owPaneStartCursorY = y / myself:GetEffectiveScale()
            myself._owPaneStartTopH = topPanel:GetHeight()
            myself:SetScript("OnUpdate", myself._owPaneDragUpdate)
        end
    end)

    divider:SetScript("OnMouseUp", function(myself, button)
        if button == "LeftButton" and myself._owPaneDragActive then
            myself._owPaneDragActive = false
            OneWoW_GUI:BindThemeColor(dividerTex, "texture", "BORDER_DEFAULT")
            SetCursor(nil)
            myself:SetScript("OnUpdate", nil)
            if onHeightChanged then
                onHeightChanged(bottomPanel:GetHeight())
            end
        end
    end)

    -- Installed as OnUpdate only between mouse down and up.
    divider._owPaneDragUpdate = function(myself)
        local _, cursorY = GetCursorPosition()
        cursorY = cursorY / myself:GetEffectiveScale()
        local delta = myself._owPaneStartCursorY - cursorY
        local desiredTopH = max(topMinHeight, myself._owPaneStartTopH + delta)

        local totalH = parent:GetHeight()
        local maxTopH = totalH - bottomMinHeight - dividerHeight
        if maxTopH < topMinHeight then maxTopH = topMinHeight end
        local newTopH = max(topMinHeight, min(desiredTopH, maxTopH))
        topPanel:SetHeight(newTopH)
    end

    bottomPanel:ClearAllPoints()
    bottomPanel:SetPoint("TOPLEFT", divider, "BOTTOMLEFT", 0, 0)
    bottomPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    parent:HookScript("OnSizeChanged", function(_, _, h)
        if not h then return end
        local maxTopH = h - bottomMinHeight - dividerHeight
        if maxTopH < topMinHeight then maxTopH = topMinHeight end
        local currentTopH = topPanel:GetHeight()
        if currentTopH > maxTopH then
            topPanel:SetHeight(maxTopH)
        end
    end)

    return divider
end

OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW",
    order = 0,
    titleKey = "MODULE_ONEWOW",
    lines = {
        { "/1w", "CMD_TOGGLE_ONEWOW" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_AltTracker",
    order = 10,
    titleKey = "MODULE_ALTTRACKER",
    lines = {
        { "/1wat", "CMD_OPEN_ALTTRACKER" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Catalog",
    order = 20,
    titleKey = "MODULE_CATALOG",
    lines = {
        { "/1wcat", "CMD_OPEN_CATALOG" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Notes",
    order = 30,
    titleKey = "MODULE_NOTES",
    lines = {
        { "/1wn", "CMD_OPEN_NOTES" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Trackers",
    order = 40,
    titleKey = "MODULE_TRACKERS",
    lines = {
        { "/1wt", "CMD_OPEN_TRACKERS" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_QoL",
    order = 50,
    titleKey = "MODULE_QOL",
    lines = {
        { "/1wqol", "CMD_OPEN_QOL" },
        { "/1wbb", "CMD_BAG_BAR" },
        { "/1wcopytext, /1wct", "CMD_COPY_TEXT" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Bags",
    order = 60,
    titleKey = "MODULE_BAGS",
    lines = {
        { "/1wbags", "CMD_OPEN_BAGS" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_DirectDeposit",
    order = 70,
    titleKey = "MODULE_DIRECTDEPOSIT",
    lines = {
        { "/1wdd", "CMD_OPEN_DD" },
        { "/1wdd deposit", "CMD_MANUAL_DEPOSIT" },
        { "/1wdd pause|stop", "CMD_DEPOSIT_PAUSE" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_ShoppingList",
    order = 80,
    titleKey = "MODULE_SHOPPINGLIST",
    lines = {
        { "/1wsl", "CMD_OPEN_SL" },
        { "/1wsl add <id>", "CMD_SL_ADD" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Mail",
    order = 90,
    titleKey = "WIZARD_FEATURE_MAIL",
    lines = {
        { "/1wmail", "CMD_OPEN_MAIL" },
    },
})
OneWoW_GUI:RegisterCommandGroup({
    addon = "OneWoW_Utility_DevTool",
    order = 100,
    titleKey = "MODULE_DEVTOOLS",
    lines = {
        { "/1wdt", "CMD_OPEN_DEVTOOLS" },
    },
})
