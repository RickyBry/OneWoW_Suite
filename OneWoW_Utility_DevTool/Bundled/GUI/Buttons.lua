-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame
local ceil = math.ceil
local tinsert = tinsert

local Constants = OneWoW_GUI.Constants

function OneWoW_GUI:CreateButton(parent, options)
    options = options or {}
    local name = options.name
    local text = options.text or ""
    local width = options.width or Constants.GUI.BUTTON_WIDTH
    local height = options.height or Constants.GUI.BUTTON_HEIGHT
    local btn = CreateFrame("Button", name, parent, "BackdropTemplate")
    btn:SetSize(width, height)
    local box = OneWoW_GUI:PaintStandardBox(btn, nil, 1, "BACKGROUND", -5)
    local br, bgg, bb, ba = 0, 0, 0, 1
    function btn:SetBackdropColor(r, g, b, a)
        br, bgg, bb, ba = r, g, b, a or 1
        box:SetRGBA(br, bgg, bb, ba)
    end
    function btn:GetBackdropColor()
        return br, bgg, bb, ba
    end
    function btn:SetBackdropBorderColor() end
    function btn:GetBackdropBorderColor()
        return 0, 0, 0, 0
    end
    function btn:SetBackdrop() end
    OneWoW_GUI:BindThemeColor(btn, "bg", "BTN_NORMAL")

    btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    OneWoW_GUI:SetFontBaseSize(btn.text, 12)
    OneWoW_GUI:SafeSetFont(btn.text, OneWoW_GUI:GetFont(), 12)
    btn.text:SetPoint("CENTER")
    btn.text:SetText(text)
    btn:SetFontString(btn.text)
    OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_PRIMARY")

    local function applyEnabledChrome(myself)
        OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_NORMAL")
        OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER")
        OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
    end

    local function applyHoverChrome(myself)
        OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_HOVER")
        OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER_HOVER")
        OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
    end

    local function applyDisabledChrome(myself)
        OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_NORMAL")
        OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER")
        OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_MUTED")
    end

    -- Selected tabs keep this fill. Hover and press do not replace it.
    local function applySelectedChrome(myself)
        OneWoW_GUI:BindThemeColor(myself, "bg", "BG_ACTIVE")
        OneWoW_GUI:BindThemeColor(myself, "border", "ACCENT_PRIMARY")
        OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
    end

    local function applyChrome(myself)
        if not myself:IsEnabled() then
            applyDisabledChrome(myself)
        elseif myself._active then
            applySelectedChrome(myself)
        elseif myself:IsMouseOver() then
            applyHoverChrome(myself)
        else
            applyEnabledChrome(myself)
        end
    end

    btn:SetScript("OnEnter", function(myself)
        if not myself:IsEnabled() or myself._active then return end
        applyHoverChrome(myself)
    end)
    btn:SetScript("OnLeave", function(myself)
        if not myself:IsEnabled() then
            applyDisabledChrome(myself)
            return
        end
        if myself._active then
            applySelectedChrome(myself)
            return
        end
        applyEnabledChrome(myself)
    end)
    btn:SetScript("OnMouseDown", function(myself)
        if not myself:IsEnabled() or myself._active then return end
        OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_PRESSED")
    end)
    btn:SetScript("OnMouseUp", function(myself)
        if not myself:IsEnabled() or myself._active then return end
        if myself:IsMouseOver() then
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_HOVER")
        else
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_NORMAL")
        end
    end)

    local widgetSetEnabled = btn.SetEnabled
    function btn:SetEnabled(enabled)
        widgetSetEnabled(self, enabled and true or false)
        applyChrome(self)
    end

    function btn:SetActive(active)
        self._active = active and true or false
        applyChrome(self)
    end

    if options.onClick then
        btn:SetScript("OnClick", options.onClick)
    end

    btn._baseHeight = height
    function btn:FitToFont()
        if not self.text or not self.text:IsShown() then
            return
        end
        local _, size = self.text:GetFont()
        size = size or 12
        local h = math.ceil(size + 12)
        if h < (self._baseHeight or 22) then
            h = self._baseHeight or 22
        end
        if math.abs((self:GetHeight() or 0) - h) > 0.5 then
            self:SetHeight(h)
        end
    end
    OneWoW_GUI:AddFontReflow(btn, function()
        btn:FitToFont()
    end)

    return btn
end

--- Equal-width tab strip. The selected tab stays on the active fill.
--- options.tabs = { { id = string, label = string }, ... }
--- options.onSelect(id) runs after the fill updates.
--- options.height defaults to 28.
---@param parent Frame
---@param options table
---@return Frame bar bar:Select(id) switches the fill and calls onSelect
function OneWoW_GUI:CreateSubTabBar(parent, options)
    options = options or {}
    local tabs = options.tabs or {}
    local height = options.height or 28
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(height)
    local buttons = {}
    local selected

    local function Layout()
        local width = bar:GetWidth()
        local count = #tabs
        if count == 0 or not width or width <= 0 then
            return
        end
        local each = width / count
        for i = 1, count do
            local btn = buttons[tabs[i].id]
            btn:SetWidth(each)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", bar, "TOPLEFT", (i - 1) * each, 0)
            btn:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", (i - 1) * each, 0)
        end
    end

    for i = 1, #tabs do
        local tab = tabs[i]
        local id = tab.id
        buttons[id] = self:CreateButton(bar, {
            text = tab.label,
            height = height,
            onClick = function()
                bar:Select(id)
            end,
        })
    end

    function bar:Select(id)
        selected = id
        for key, btn in pairs(buttons) do
            btn:SetActive(key == id)
        end
        if options.onSelect then
            options.onSelect(id)
        end
    end

    bar:SetScript("OnSizeChanged", Layout)
    bar.buttons = buttons
    C_Timer.After(0, Layout)
    return bar
end

--- Fit-text tabs on one row. Tabs that do not fit, and any extra menu rows,
--- open from a More button through AttachFilterMenu.
--- SetState does not run onSelect, so a refresh can move the highlight
--- without navigating again.
--- info.tabs = { { id, label, disabled? }, ... }
--- info.extra = menu rows (header, divider, item) appended after spilled tabs.
--- info.reserveRight keeps the right edge clear for a sibling control.
--- info.selected is the active id.
---@param parent Frame
---@param options { height?: number, paddingX?: number, menuWidth?: number, fill?: boolean, onSelect?: fun(id: string, label: string|nil) }|nil
---@return Frame bar bar:SetState(info) replaces tabs, selection, extra rows, and the right reserve
function OneWoW_GUI:CreatePackedTabBar(parent, options)
    options = options or {}
    local height = options.height or Constants.GUI.TAB_BUTTON_HEIGHT
    local paddingX = options.paddingX or Constants.SPACING.LG
    local menuWidth = options.menuWidth or 180
    local fill = options.fill and true or false
    local onSelect = options.onSelect

    local bar = CreateFrame("Frame", nil, parent)
    bar:SetHeight(height)
    bar:SetClipsChildren(true)

    local tabList = {}
    local extraItems = {}
    local spilledItems = {}
    local pool = {}
    local selected
    local reserveRight = 0
    local layingOut = false

    local function MoreLabel()
        return CONTEXT_ACTION_LABEL_MORE_ACTIONS
    end

    local function ExtraLabel()
        return FAVORITES
    end

    local function Emit(id, label)
        if not onSelect or id == nil then return end
        for _, tab in ipairs(tabList) do
            if tab.id == id and tab.disabled then
                return
            end
        end
        onSelect(id, label)
    end

    local more = self:CreateFitTextButton(bar, {
        text = MoreLabel(),
        height = height,
        paddingX = paddingX,
        toggleable = true,
    })
    more:Hide()
    self:AttachFilterMenu(more, {
        searchable = false,
        menuWidth = menuWidth,
        buildItems = function()
            local items = {}
            for _, item in ipairs(spilledItems) do
                items[#items + 1] = item
            end
            if #items > 0 and #extraItems > 0 then
                items[#items + 1] = { type = "divider" }
            end
            for _, item in ipairs(extraItems) do
                items[#items + 1] = item
            end
            return items
        end,
        onSelect = function(value, text)
            Emit(value, text)
        end,
        getActiveValue = function()
            return selected
        end,
    })

    local function Acquire(index)
        local btn = pool[index]
        if btn then return btn end
        btn = self:CreateFitTextButton(bar, {
            text = "",
            height = height,
            paddingX = paddingX,
            toggleable = true,
            onClick = function(myself)
                if myself._tabDisabled then return end
                Emit(myself._tabId, myself._tabLabel)
            end,
        })
        pool[index] = btn
        return btn
    end

    local function PlaceMore(placed)
        local spacing = OneWoW_GUI:GetSpacing("XS")
        local x = 0
        for i, btn in ipairs(placed) do
            if i > 1 then x = x + spacing end
            x = x + (btn:GetWidth() or 0)
        end
        if #placed > 0 then x = x + spacing end
        more:ClearAllPoints()
        more:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
        more:SetFrameLevel((bar:GetFrameLevel() or 0) + 5)
    end

    local function Layout()
        if layingOut then return end
        layingOut = true
        local width = bar:GetWidth() or 0
        if width <= 1 then
            layingOut = false
            if bar:IsShown() and not bar._layoutWait then
                bar._layoutWait = true
                C_Timer.After(0, function()
                    bar._layoutWait = false
                    if bar:IsShown() then Layout() end
                end)
            end
            return
        end

        local spacing = OneWoW_GUI:GetSpacing("XS")
        local limit = width - reserveRight
        if limit < 1 then limit = 1 end

        local live = {}
        for i, tab in ipairs(tabList) do
            local btn = Acquire(i)
            btn:SetParent(bar)
            btn:EnableMouse(true)
            btn._tabId = tab.id
            btn._tabLabel = tab.label
            btn._tabDisabled = tab.disabled and true or false
            btn:SetFitText(tab.label)
            btn:SetActive(tab.id == selected)
            live[i] = btn
        end
        for i = #tabList + 1, #pool do
            local btn = pool[i]
            btn:Hide()
            btn:EnableMouse(false)
        end

        more:Hide()
        if fill then
            local count = #live
            local spacing = OneWoW_GUI:GetSpacing("XS")
            local moreW = 0
            if #extraItems > 0 then
                more:SetFitText(ExtraLabel())
                more:Show()
                moreW = (more:GetWidth() or 40) + spacing
            end
            local usable = limit - moreW
            if usable < 1 then usable = 1 end
            if count > 0 then
                local gaps = spacing * math.max(0, count - 1)
                local inner = usable - gaps
                if inner < count then inner = count end
                local each = math.floor(inner / count)
                local leftover = inner - each * count
                local x = 0
                for i, btn in ipairs(live) do
                    local w = each
                    if i <= leftover then w = w + 1 end
                    btn:SetWidth(w)
                    btn:ClearAllPoints()
                    btn:SetPoint("TOPLEFT", bar, "TOPLEFT", x, 0)
                    btn:Show()
                    btn.text:ClearAllPoints()
                    btn.text:SetPoint("LEFT", btn, "LEFT", 8, 0)
                    btn.text:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
                    btn.text:SetJustifyH("CENTER")
                    btn.text:SetJustifyV("MIDDLE")
                    btn.text:SetWordWrap(false)
                    x = x + w + spacing
                end
            end
            if more:IsShown() then
                more:ClearAllPoints()
                more:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -reserveRight, 0)
                more:SetFrameLevel((bar:GetFrameLevel() or 0) + 5)
                more:SetActive(false)
            end
            wipe(spilledItems)
            layingOut = false
            return
        end
        local placed, spilled = OneWoW_GUI:LayoutPackedButtons(bar, live, { width = limit })
        local needMore = #spilled > 0 or #extraItems > 0
        if needMore then
            local function labelFor(spilledNow)
                if #spilledNow > 0 then return MoreLabel() end
                return ExtraLabel()
            end
            more:Show()
            more:SetFitText(labelFor(spilled))
            local function packWithMore()
                local moreW = more:GetWidth() or 40
                local tighter = limit - moreW - spacing
                if tighter < 1 then tighter = 1 end
                placed, spilled = OneWoW_GUI:LayoutPackedButtons(bar, live, { width = tighter })
                local label = labelFor(spilled)
                if more.text:GetText() ~= label then
                    more:SetFitText(label)
                    return false
                end
                return true
            end
            if not packWithMore() then
                packWithMore()
            end
            PlaceMore(placed)
            local placedSet = {}
            for _, btn in ipairs(placed) do
                if btn._tabId ~= nil then
                    placedSet[btn._tabId] = true
                end
            end
            local overflowActive = false
            for _, btn in ipairs(spilled) do
                if btn._tabId == selected then
                    overflowActive = true
                    break
                end
            end
            if not overflowActive and selected ~= nil and not placedSet[selected] then
                for _, item in ipairs(extraItems) do
                    if item.value == selected then
                        overflowActive = true
                        break
                    end
                end
            end
            more:SetActive(overflowActive)
        end

        wipe(spilledItems)
        for _, btn in ipairs(spilled) do
            spilledItems[#spilledItems + 1] = {
                value = btn._tabId,
                text = btn._tabLabel,
                filterKey = btn._tabLabel,
            }
        end
        layingOut = false
    end

    bar:SetScript("OnSizeChanged", function()
        if layingOut then return end
        Layout()
    end)

    ---@param info { tabs?: table, selected?: string|nil, extra?: table, reserveRight?: number }
    function bar:SetState(info)
        info = info or {}
        wipe(tabList)
        for i, tab in ipairs(info.tabs or {}) do
            tabList[i] = {
                id = tab.id,
                label = tab.label or "",
                disabled = tab.disabled and true or false,
            }
        end
        wipe(extraItems)
        for i, item in ipairs(info.extra or {}) do
            extraItems[i] = item
        end
        selected = info.selected
        reserveRight = info.reserveRight or 0
        Layout()
    end

    return bar
end

--- One row in a round menu. Hover fill, label, optional alert icon.
---@param parent Frame
---@param options table|nil height
---@return Button
function OneWoW_GUI:CreateMenuRow(parent, options)
    options = options or {}
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(options.height or 22)
    row:RegisterForClicks("LeftButtonUp")
    row:EnableMouse(true)
    row.hover = self:PaintStandardBox(row, "BG_HOVER", 1, "BACKGROUND", -3)
    row.hover:SetShown(false)
    row.text = self:CreateFS(row, 12)
    row.text:SetJustifyH("LEFT")
    self:BindThemeColor(row.text, "text", "TEXT_PRIMARY")
    row.alertIcon = row:CreateTexture(nil, "OVERLAY")
    row.alertIcon:SetSize(16, 16)
    row.alertIcon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.alertIcon:SetAtlas("Ping_Chat_Warning")
    row.alertIcon:Hide()
    row:SetScript("OnEnter", function(myself)
        myself.hover:SetShown(true)
    end)
    row:SetScript("OnLeave", function(myself)
        myself.hover:SetShown(false)
    end)
    row:SetScript("OnClick", function(myself)
        if myself.action then myself.action() end
    end)
    return row
end

-- Plated icon button (CreateButton chrome). Prefer CreateIconButton for
-- row/header actions; keep this for title-bar clusters that sit on a bar.
function OneWoW_GUI:CreateAtlasIconButton(parent, options)
    options = options or {}
    local atlas = options.atlas
    if not atlas then
        return nil
    end
    local width = options.width or 20
    local height = options.height or 20
    local inset = options.iconInset or 2
    local name = options.name
    local btn = self:CreateButton(parent, {
        name = name,
        text = " ",
        width = width,
        height = height,
        onClick = options.onClick,
    })
    btn.text:Hide()
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", btn, "TOPLEFT", inset, -inset)
    icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -inset, inset)
    icon:SetAtlas(atlas)
    btn.icon = icon
    self:AttachPlatedTooltip(btn, options)
    return btn
end

--- Button scripts live here. Feature files pass onClick / onEnter / onLeave
--- / onMouseDown. They do not SetScript those handlers themselves.
---@param btn Button
---@param options table|nil
function OneWoW_GUI:HandleButton(btn, options)
    options = options or {}
    if options.clicks then
        btn:RegisterForClicks(unpack(options.clicks))
    end
    if options.onClick then
        btn:SetScript("OnClick", function(myself, button)
            options.onClick(myself, button)
        end)
    end
    if options.onEnter then
        btn:SetScript("OnEnter", function(myself)
            options.onEnter(myself)
        end)
    end
    if options.onLeave then
        btn:SetScript("OnLeave", function(myself)
            options.onLeave(myself)
        end)
    end
    if options.onMouseDown then
        btn:SetScript("OnMouseDown", function(myself, button)
            options.onMouseDown(myself, button)
        end)
    end
end

--- Round or bare button. Pass chrome = false for a hit target that does not paint.
---@param parent Frame
---@param options table|nil
---@return Button
function OneWoW_GUI:CreateChromeButton(parent, options)
    options = options or {}
    local btn = CreateFrame("Button", options.name, parent)
    if options.chrome ~= false then
        local backdrop = options.backdrop or Constants.BACKDROP_INNER_NO_INSETS
        if options.shadow ~= nil then
            btn._roundShadow = options.shadow and true or false
        end
        OneWoW_GUI:ApplyRoundChrome(btn, backdrop)
    end
    if options.width and options.height then
        btn:SetSize(options.width, options.height)
    elseif options.height then
        btn:SetHeight(options.height)
    elseif options.width then
        btn:SetWidth(options.width)
    end
    if options.clips then
        btn:SetClipsChildren(true)
    end
    self:HandleButton(btn, options)
    return btn
end

-- Plated icon button (CreateButton chrome). Prefer CreateIconButton for
-- row/header actions; keep this for title-bar clusters that sit on a bar.
function OneWoW_GUI:CreateTextureIconButton(parent, options)
    options = options or {}
    local iconTexture = options.iconTexture
    if not iconTexture then
        return nil
    end
    local width = options.width or 20
    local height = options.height or 20
    local inset = options.iconInset or 2
    local name = options.name
    local btn = self:CreateButton(parent, {
        name = name,
        text = " ",
        width = width,
        height = height,
        onClick = options.onClick,
    })
    btn.text:Hide()
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", btn, "TOPLEFT", inset, -inset)
    icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -inset, inset)
    icon:SetTexture(iconTexture)
    btn.icon = icon
    return btn
end

--- Chrome-less icon button (Notes row/header style). Texture or atlas, no
--- CreateButton plate. Check mode matches Notes header pin/favorite visuals.
---@param parent Frame
---@param options table
---  iconTexture = string file path (xor atlas)
---  atlas = string
---  size / width / height  default Constants.GUI.ICON_BUTTON_SIZE
---  texCoord = {l, r, t, b}
---  desaturated = boolean  grayscale the atlas before a theme tint
---  rotation = number  radians, applied after texCoord (forward arrow down is -pi/2)
---  tint = boolean  vertex-color ACCENT_PRIMARY (atlases next to gold MEDIA)
---  tooltipTitle, tooltipText, tooltipAnchor (default ANCHOR_RIGHT)
---  onEnter, onLeave (used instead of the built-in tooltip when set)
---  onClick
---  check = boolean  CheckButton + SetActiveVisual
---  checked = boolean  initial check visual
---  onToggle = function(isActive)  check mode owns the click
---@return Button|CheckButton
function OneWoW_GUI:CreateIconButton(parent, options)
    options = options or {}
    local iconTexture = options.iconTexture
    local atlas = options.atlas
    assert(iconTexture or atlas, "OneWoW_GUI:CreateIconButton requires iconTexture or atlas")

    local size = options.size or Constants.GUI.ICON_BUTTON_SIZE
    local width = options.width or size
    local height = options.height or size
    local highlightAlpha = options.highlightAlpha or 0.5
    local texCoord = options.texCoord
    local desaturated = options.desaturated == true
    local rotation = options.rotation
    local tint = options.tint == true

    local function applyIconState(tex)
        if desaturated then
            tex:SetDesaturated(true)
        end
        if rotation then
            tex:SetRotation(rotation)
        end
    end

    local function applyFace(tex)
        if atlas then
            tex:SetAtlas(atlas)
        else
            tex:SetTexture(iconTexture)
        end
        if texCoord then
            tex:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
        end
        applyIconState(tex)
        if tint then
            OneWoW_GUI:BindThemeColor(tex, "vertex", "ACCENT_PRIMARY")
        end
    end

    local function applyButtonFaces(faceBtn)
        if atlas then
            faceBtn:SetNormalAtlas(atlas)
            faceBtn:SetPushedAtlas(atlas)
            faceBtn:SetHighlightAtlas(atlas)
        else
            faceBtn:SetNormalTexture(iconTexture)
            faceBtn:SetPushedTexture(iconTexture)
            faceBtn:SetHighlightTexture(iconTexture)
        end
        local normal = faceBtn:GetNormalTexture()
        local pushed = faceBtn:GetPushedTexture()
        local highlight = faceBtn:GetHighlightTexture()
        if texCoord then
            normal:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
            pushed:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
            highlight:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
        end
        applyIconState(normal)
        applyIconState(pushed)
        applyIconState(highlight)
        if tint then
            local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
            normal:SetVertexColor(r, g, b)
            pushed:SetVertexColor(r, g, b)
            highlight:SetVertexColor(r, g, b)
        end
        highlight:SetAlpha(highlightAlpha)
        faceBtn.icon = normal
    end

    local btn
    if options.check then
        btn = CreateFrame("CheckButton", options.name, parent)
        btn:SetSize(width, height)
        btn:EnableMouse(true)
        btn:RegisterForClicks("LeftButtonUp")
        btn._idleTexture = iconTexture
        btn._activeTexture = options.activeTexture
        btn._tint = tint

        local normalTex = btn:CreateTexture(nil, "BACKGROUND")
        normalTex:SetAllPoints()
        applyFace(normalTex)
        btn:SetNormalTexture(normalTex)

        local checkedTex = btn:CreateTexture(nil, "BACKGROUND")
        checkedTex:SetAllPoints()
        applyFace(checkedTex)
        btn:SetCheckedTexture(checkedTex)

        local highlightTex = btn:CreateTexture(nil, "HIGHLIGHT")
        highlightTex:SetAllPoints()
        applyFace(highlightTex)
        highlightTex:SetAlpha(highlightAlpha)
        btn:SetHighlightTexture(highlightTex)
        btn.icon = normalTex

        function btn:SetActiveVisual(active)
            local on = active and true or false
            self._active = on
            local normal = self:GetNormalTexture()
            local checked = self:GetCheckedTexture()
            if self._activeTexture then
                local path = on and self._activeTexture or self._idleTexture
                local key = on and "ACCENT_PRIMARY" or "TEXT_MUTED"
                for _, tex in ipairs({ normal, checked }) do
                    tex:SetTexture(path)
                    tex:SetDesaturated(false)
                    tex:SetAlpha(1)
                    OneWoW_GUI:BindThemeColor(tex, "vertex", key)
                end
                local highlight = self:GetHighlightTexture()
                if highlight then
                    highlight:SetTexture(path)
                    OneWoW_GUI:BindThemeColor(highlight, "vertex", "ACCENT_PRIMARY")
                end
                self:SetChecked(on)
                return
            end
            if self._tint then
                local key = on and "ACCENT_PRIMARY" or "TEXT_MUTED"
                normal:SetDesaturated(false)
                normal:SetAlpha(1)
                OneWoW_GUI:BindThemeColor(normal, "vertex", key)
                self:SetChecked(on)
                return
            end
            if on then
                normal:SetDesaturated(false)
                normal:SetAlpha(1)
                self:SetChecked(true)
            else
                normal:SetDesaturated(true)
                normal:SetAlpha(0.3)
                self:SetChecked(false)
            end
        end

        btn:SetActiveVisual(options.checked)

        if options.onToggle then
            btn:SetScript("OnClick", function(myself)
                local newState = not myself._active
                myself:SetActiveVisual(newState)
                options.onToggle(newState)
            end)
        elseif options.onClick then
            btn:SetScript("OnClick", options.onClick)
        end
    else
        btn = CreateFrame("Button", options.name, parent)
        btn:SetSize(width, height)
        btn:EnableMouse(true)
        btn:RegisterForClicks("LeftButtonUp")
        applyButtonFaces(btn)
        if options.onClick then
            btn:SetScript("OnClick", options.onClick)
        end
    end

    local tTitle = options.tooltipTitle
    local tText = options.tooltipText
    if options.onEnter or options.onLeave then
        if options.onEnter then
            btn:SetScript("OnEnter", options.onEnter)
        end
        if options.onLeave then
            btn:SetScript("OnLeave", options.onLeave)
        end
    elseif tTitle or tText then
        local anchor = options.tooltipAnchor or "ANCHOR_RIGHT"
        btn:SetScript("OnEnter", function(myself)
            GameTooltip:SetOwner(myself, anchor)
            local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            if tTitle then
                GameTooltip:SetText(tTitle, tr, tg, tb)
            end
            if tText then
                local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
                GameTooltip:AddLine(tText, sr, sg, sb, true)
            end
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end

    return btn
end

function OneWoW_GUI:CreateFitTextButton(parent, options)
    options = options or {}
    local text = options.text or ""
    local height = options.height or Constants.GUI.BUTTON_HEIGHT
    local minWidth = options.minWidth or 40
    local paddingX = options.paddingX or 24
    local danger = options.danger == true
    -- danger and toggleable are mutually exclusive; danger wins.
    local toggleable = (not danger) and options.toggleable == true

    local btn = self:CreateButton(parent, {
        text = text,
        width = minWidth,
        height = height,
        onClick = options.onClick,
    })
    local textWidth = btn.text:GetStringWidth()
    local finalWidth = math.max(minWidth, textWidth + paddingX)
    btn:SetWidth(finalWidth)

    btn._minWidth = minWidth
    btn._paddingX = paddingX

    function btn:SetFitText(newText)
        self.text:SetText(newText)
        local w = self.text:GetStringWidth()
        self:SetWidth(math.max(self._minWidth, w + self._paddingX))
        if self.FitToFont then
            self:FitToFont()
        end
    end
    OneWoW_GUI:AddFontReflow(btn, function()
        btn:SetFitText(btn.text:GetText() or "")
    end)

    if danger then
        local function applyNormal(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_DANGER_NORMAL")
            OneWoW_GUI:BindThemeColor(myself, "border", "BTN_DANGER_BORDER")
            OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
        end

        local function applyHover(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_DANGER_HOVER")
            OneWoW_GUI:BindThemeColor(myself, "border", "BTN_DANGER_BORDER_HOVER")
            OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
        end

        local function applyDisabled(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_DANGER_NORMAL")
            OneWoW_GUI:BindThemeColor(myself, "border", "BTN_DANGER_BORDER")
            OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_MUTED")
        end

        btn:SetScript("OnEnter", function(myself)
            if not myself:IsEnabled() then return end
            applyHover(myself)
        end)
        btn:SetScript("OnLeave", function(myself)
            if myself:IsEnabled() then
                applyNormal(myself)
            else
                applyDisabled(myself)
            end
        end)
        btn:SetScript("OnMouseDown", function(myself)
            if not myself:IsEnabled() then return end
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_DANGER_HOVER")
        end)
        btn:SetScript("OnMouseUp", function(myself)
            if not myself:IsEnabled() then return end
            if myself:IsMouseOver() then
                applyHover(myself)
            else
                applyNormal(myself)
            end
        end)

        local widgetSetEnabled = btn.SetEnabled
        function btn:SetEnabled(enabled)
            widgetSetEnabled(self, enabled and true or false)
            if enabled then
                applyNormal(self)
            else
                applyDisabled(self)
            end
        end

        applyNormal(btn)
    elseif toggleable then
        btn.isActive = false

        local function applyNormal(myself)
            if myself.isActive then
                OneWoW_GUI:BindThemeColor(myself, "bg", "BG_ACTIVE")
                OneWoW_GUI:BindThemeColor(myself, "border", "ACCENT_PRIMARY")
                OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
            else
                OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_NORMAL")
                OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER")
                OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_PRIMARY")
            end
        end

        local function applyHover(myself)
            if myself.isActive then
                OneWoW_GUI:BindThemeColor(myself, "bg", "BG_ACTIVE")
                OneWoW_GUI:BindThemeColor(myself, "border", "BORDER_FOCUS")
                OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
            else
                OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_HOVER")
                OneWoW_GUI:BindThemeColor(myself, "border", "BTN_BORDER_HOVER")
                OneWoW_GUI:BindThemeColor(myself.text, "text", "TEXT_ACCENT")
            end
        end

        btn:SetScript("OnEnter", applyHover)
        btn:SetScript("OnLeave", applyNormal)
        btn:SetScript("OnMouseDown", function(myself)
            OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_PRESSED")
        end)
        btn:SetScript("OnMouseUp", function(myself)
            if myself:IsMouseOver() then
                applyHover(myself)
            else
                applyNormal(myself)
            end
        end)

        function btn:SetActive(active)
            self.isActive = active and true or false
            if self:IsMouseOver() then
                applyHover(self)
            else
                applyNormal(self)
            end
        end

        applyNormal(btn)
    end

    self:NoteBuiltWidget("buttons", text, function(parent)
        return self:CreateFitTextButton(parent, {
            text = text,
            height = height,
            minWidth = minWidth,
            paddingX = paddingX,
            danger = danger,
            toggleable = toggleable,
            onClick = function() end,
        })
    end)
    self:AttachPlatedTooltip(btn, options)
    return btn
end

local actionTip

local function LayoutActionTip()
    local box = actionTip
    if not box.owner then return end
    if not GameTooltip:IsOwned(box.owner) then
        box.owner = nil
        box:Hide()
        return
    end
    local pad = OneWoW_GUI:GetSpacing("SM")
    local scale = GameTooltip:GetEffectiveScale() / box:GetEffectiveScale()
    local width = GameTooltip:GetWidth()
    local bottom, top = GameTooltip:GetBottom(), GameTooltip:GetTop()
    local secret = OneWoW.Restriction.IsSecretValue
    if secret(width) or secret(bottom) or secret(top) then
        box:Hide()
        return
    end
    box:SetWidth(math.max(260, math.min(380, width * scale)))
    local height = ceil(box.text:GetStringHeight()) + 2 * pad
    box:SetHeight(height)
    box:ClearAllPoints()
    if not bottom or bottom * scale >= height + pad then
        box:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 0, -pad)
    elseif top and top * scale + height + pad <= UIParent:GetHeight() then
        box:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 0, pad)
    else
        local left = GameTooltip:GetLeft()
        if not secret(left) and left and left * scale >= box:GetWidth() + pad then
            box:SetPoint("BOTTOMRIGHT", GameTooltip, "BOTTOMLEFT", -pad, 0)
        else
            box:SetPoint("BOTTOMLEFT", GameTooltip, "BOTTOMRIGHT", pad, 0)
        end
    end
end

local function CreateActionTip()
    local box = OneWoW_GUI:CreateFrame(UIParent, {
        backdrop = Constants.BACKDROP_SOFT, shadow = true,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE",
    })
    box:Hide()
    box:SetFrameStrata("TOOLTIP")
    box:SetClampedToScreen(true)
    box:EnableMouse(false)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local text = OneWoW_GUI:CreateFS(box, 11)
    text:SetPoint("TOPLEFT", box, "TOPLEFT", pad, -pad)
    text:SetPoint("TOPRIGHT", box, "TOPRIGHT", -pad, -pad)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    text:SetSpacing(3)
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
    box.text = text
    OneWoW_GUI:RegisterFontRoot(box, LayoutActionTip)
    GameTooltip:HookScript("OnHide", function()
        box.owner = nil
        box:Hide()
    end)
    GameTooltip:HookScript("OnSizeChanged", LayoutActionTip)
    return box
end

local function HideItemActionTooltip(owner)
    if actionTip and actionTip.owner == owner then
        actionTip.owner = nil
        actionTip:Hide()
        if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
    end
end

--- Resolve the item and its available actions at hover time so pooled rows can rebind.
---@param owner Frame
---@param getInfo fun(owner:Frame):table|nil { link?, title, details?:string[], actions:string[] }
function OneWoW_GUI:AttachItemActionTooltip(owner, getInfo)
    owner:HookScript("OnEnter", function(myself)
        local info = getInfo(myself)
        if not info then return end
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        if info.link then
            GameTooltip:SetHyperlink(info.link)
        else
            GameTooltip:SetText(info.title)
        end
        if info.details then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            for _, line in ipairs(info.details) do
                GameTooltip:AddLine(line, r, g, b, true)
            end
        end
        GameTooltip:Show()
        actionTip = actionTip or CreateActionTip()
        actionTip.owner = myself
        actionTip.text:SetText(table.concat(info.actions, "\n"))
        actionTip:Show()
        LayoutActionTip()
    end)
    owner:HookScript("OnMouseDown", HideItemActionTooltip)
    owner:HookScript("OnLeave", HideItemActionTooltip)
    owner:HookScript("OnHide", HideItemActionTooltip)
end

-- Hooked so the plated hover fill stays. Title is TEXT_PRIMARY, body is TEXT_SECONDARY.
function OneWoW_GUI:AttachPlatedTooltip(btn, options)
    options = options or {}
    local title = options.tooltipTitle
    local body = options.tooltipText
    if not title and not body then
        return
    end
    local anchor = options.tooltipAnchor or "ANCHOR_TOP"
    btn:HookScript("OnEnter", function(myself)
        GameTooltip:SetOwner(myself, anchor)
        if title then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(title, r, g, b)
        end
        if body then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(body, r, g, b, true)
        end
        GameTooltip:Show()
    end)
    btn:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

--- Pack fit-text buttons from the left. Same row as the hub favorite pins:
--- remeasure, `XS` gaps, top-left. Buttons that do not fit are hidden.
--- `mustFit` tightens padding so every button stays on the row.
--- `fill` gives every button an equal share of `width` and hides none.
---@param parent Frame
---@param buttons table
---@param options table|nil width, mustFit, fill
---@return table placed
---@return table spilled
function OneWoW_GUI:LayoutPackedButtons(parent, buttons, options)
    options = options or {}
    local spacing = self:GetSpacing("XS")
    local limit = options.width
    if not limit or limit <= 1 then
        limit = parent and parent:GetWidth() or 0
    end

    local function measure(btn)
        if btn.Remeasure then
            btn:Remeasure()
        elseif btn.SetFitText and btn.text then
            btn:SetFitText(btn.text:GetText() or "")
        end
        return btn:GetWidth() or 40
    end

    local widths = {}
    local sum = 0
    for i, btn in ipairs(buttons) do
        local w = measure(btn)
        widths[i] = w
        sum = sum + w
    end

    local count = #buttons
    local gaps = spacing * math.max(0, count - 1)
    if options.fill and count > 0 and limit > 1 then
        local inner = limit - gaps
        if inner < count then inner = count end
        local each = math.floor(inner / count)
        local leftover = inner - each * count
        local placed = {}
        local x = 0
        for i, btn in ipairs(buttons) do
            local w = each
            if i <= leftover then w = w + 1 end
            btn:SetWidth(w)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, 0)
            btn:Show()
            if btn.text then
                btn.text:ClearAllPoints()
                btn.text:SetPoint("LEFT", btn, "LEFT", 8, 0)
                btn.text:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
                btn.text:SetJustifyH("CENTER")
                btn.text:SetJustifyV("MIDDLE")
                btn.text:SetWordWrap(false)
            end
            x = x + w + (i < count and spacing or 0)
            placed[#placed + 1] = btn
        end
        return placed, {}
    end
    if options.mustFit and limit > 1 and count > 0 and sum + gaps > limit then
        local spare = limit - gaps
        for i, btn in ipairs(buttons) do
            local textW = (btn.text and btn.text:GetStringWidth()) or widths[i]
            spare = spare - textW
            widths[i] = textW
        end
        local padEach = math.floor(spare / count)
        if padEach < 0 then padEach = 0 end
        sum = 0
        for i = 1, count do
            widths[i] = widths[i] + padEach
            sum = sum + widths[i]
        end
    end

    local placed, spilled = {}, {}
    local x = 0
    local spill = false
    for i, btn in ipairs(buttons) do
        local w = widths[i]
        local gap = (#placed > 0) and spacing or 0
        if not spill and limit > 1 and not options.mustFit and x + gap + w > limit + 0.5 then
            spill = true
        end
        if spill then
            btn:Hide()
            spilled[#spilled + 1] = btn
        else
            btn:SetWidth(w)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x + gap, 0)
            x = x + gap + w
            btn:Show()
            placed[#placed + 1] = btn
        end
    end
    return placed, spilled
end

--- Backdrop-less text that acts as a clickable link. Width fits the label.
--- Idle LINK_IDLE + LINK_UNDERLINE, hover LINK_HOVER, Point cursor.
--- `nav = true` appends a smaller ASCII `>` (font-safe) after the label.
--- Optional tooltipTitle / tooltipText; mutate btn.tooltipTitle / btn.tooltipText later.
---@param parent Frame
---@param options { text?: string, fontSize?: number, nav?: boolean, tooltipTitle?: string, tooltipText?: string, onClick?: fun(self: Button) }
---@return Button
function OneWoW_GUI:CreateTextLink(parent, options)
    options = options or {}
    local text = options.text or ""
    local fontSize = options.fontSize or 12
    local onClick = options.onClick
    local nav = options.nav and true or false

    local btn = CreateFrame("Button", nil, parent)
    btn:EnableMouse(true)

    local label = OneWoW_GUI:CreateFS(btn, fontSize)
    label:SetPoint("LEFT", btn, "LEFT", 0, 0)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    btn.text = label

    local chevron
    if nav then
        local chevronSize = math.max(fontSize - 2, 9)
        chevron = OneWoW_GUI:CreateFS(btn, chevronSize)
        chevron:SetPoint("LEFT", label, "RIGHT", 3, 0)
        chevron:SetJustifyH("LEFT")
        chevron:SetText(">")
        btn.chevron = chevron
    end

    local underline = btn:CreateTexture(nil, "ARTWORK")
    underline:SetHeight(1)
    underline:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -1)
    if chevron then
        underline:SetPoint("TOPRIGHT", chevron, "BOTTOMRIGHT", 0, -1)
    else
        underline:SetPoint("TOPRIGHT", label, "BOTTOMRIGHT", 0, -1)
    end
    btn.underline = underline

    local function PaintLink()
        local state = btn._linkState
        if state == "disabled" then
            OneWoW_GUI:BindThemeColor(label, "text", "TEXT_MUTED")
            if chevron then
                OneWoW_GUI:BindThemeColor(chevron, "text", "TEXT_MUTED")
            end
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
            underline:SetColorTexture(r, g, b, 0.25)
            return
        end
        local textKey = state == "hover" and "LINK_HOVER" or "LINK_IDLE"
        OneWoW_GUI:BindThemeColor(label, "text", textKey)
        if chevron then
            OneWoW_GUI:BindThemeColor(chevron, "text", textKey)
        end
        OneWoW_GUI:BindThemeColor(underline, "texture", "LINK_UNDERLINE")
    end

    OneWoW_GUI:BindThemePainter(label, function()
        PaintLink()
    end)

    local function ApplyLinkColors(state)
        btn._linkState = state
        PaintLink()
    end
    btn._linkState = "idle"
    OneWoW_GUI:BindThemePainter(btn, PaintLink)

    local function FitWidth()
        local w = label:GetStringWidth() or 0
        if chevron then
            w = w + 3 + (chevron:GetStringWidth() or 0)
        end
        local h = label:GetStringHeight() or fontSize
        if w < 1 then w = 1 end
        if h < fontSize then h = fontSize end
        -- +2 leaves room for the underline below the baseline.
        btn:SetSize(w, h + 2)
    end
    FitWidth()

    function btn:SetText(newText)
        label:SetText(newText or "")
        FitWidth()
    end

    local widgetSetEnabled = btn.SetEnabled
    function btn:SetEnabled(enabled)
        widgetSetEnabled(self, enabled and true or false)
        if enabled then
            ApplyLinkColors("idle")
        else
            ApplyLinkColors("disabled")
        end
    end

    btn.tooltipTitle = options.tooltipTitle
    btn.tooltipText = options.tooltipText

    btn:SetScript("OnEnter", function(myself)
        if not myself:IsEnabled() then return end
        ApplyLinkColors("hover")
        SetCursor("Interface\\CURSOR\\Point")
        local title = myself.tooltipTitle
        local tip = myself.tooltipText
        if title or tip then
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            if title then
                GameTooltip:SetText(title, 1, 1, 1)
            end
            if tip then
                GameTooltip:AddLine(tip, 0.8, 0.8, 0.8, true)
            end
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function(myself)
        if myself:IsEnabled() then
            ApplyLinkColors("idle")
        else
            ApplyLinkColors("disabled")
        end
        ResetCursor()
        GameTooltip:Hide()
    end)
    if onClick then
        btn:SetScript("OnClick", onClick)
    end

    return btn
end

function OneWoW_GUI:CreateFitFrameButtons(parent, options)
    options = options or {}
    local yOffset = options.yOffset or 0
    local items = options.items or {}
    local height = options.height or 26
    local gap = options.gap or 4
    local marginX = options.marginX or 12
    local paddingX = options.paddingX or 24
    local onSelect = options.onSelect
    local availWidth = (options.width or parent:GetWidth()) - (marginX * 2)
    local n = #items

    local buttons = {}
    if n == 0 then
        return buttons, yOffset
    end

    local measure = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    measure._owBaseSize = 12
    OneWoW_GUI:SafeSetFont(measure, OneWoW_GUI:GetFont(), 12)
    local minTextWidth = 0
    for _, item in ipairs(items) do
        measure:SetText(item.text or "")
        minTextWidth = math.max(minTextWidth, measure:GetStringWidth())
    end
    OneWoW_GUI:RetireFrame(measure)

    local bw = math.max(30, ceil(minTextWidth + paddingX), math.floor((availWidth - gap * (n - 1)) / n))

    local function applyNormal(btn)
        if btn.isActive then
            OneWoW_GUI:BindThemeColor(btn, "bg", "BG_ACTIVE")
            OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_ACCENT")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_ACCENT")
        else
            OneWoW_GUI:BindThemeColor(btn, "bg", "BTN_NORMAL")
            OneWoW_GUI:BindThemeColor(btn, "border", "BTN_BORDER")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_MUTED")
        end
    end

    local function applyHover(btn)
        if btn.isActive then
            OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_FOCUS")
        else
            OneWoW_GUI:BindThemeColor(btn, "bg", "BTN_HOVER")
            OneWoW_GUI:BindThemeColor(btn, "border", "BTN_BORDER_HOVER")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_SECONDARY")
        end
    end

    local xPos = marginX
    local rowY = yOffset

    for i, item in ipairs(items) do
        local btn = self:CreateButton(parent, { text = item.text, width = bw, height = height })
        btn:SetPoint("TOPLEFT", parent, "TOPLEFT", xPos, rowY)
        btn.itemValue = item.value
        btn.isActive = item.isActive or false

        applyNormal(btn)

        btn:SetScript("OnEnter", function(myself) applyHover(myself) end)
        btn:SetScript("OnLeave", function(myself) applyNormal(myself) end)
        btn:SetScript("OnMouseDown", function(myself) OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_PRESSED") end)
        btn:SetScript("OnMouseUp", function(myself) applyNormal(myself) end)
        btn:SetScript("OnClick", function(myself)
            for _, ob in ipairs(buttons) do
                ob.isActive = (ob == myself)
                applyNormal(ob)
            end
            if onSelect then
                onSelect(myself.itemValue, item.text, myself)
            end
        end)

        tinsert(buttons, btn)
        xPos = xPos + bw + gap

        if i < n and (xPos + bw) > (availWidth + marginX) then
            xPos = marginX
            rowY = rowY - height - gap
        end
    end

    local finalY = rowY - height

    buttons.SetActiveByValue = function(value)
        for _, btn in ipairs(buttons) do
            btn.isActive = (btn.itemValue == value)
            applyNormal(btn)
        end
    end

    return buttons, finalY
end

--- Single-state On/Off toggle. Button shows current state; click flips it.
--- On: soft BG_FEATURES_ENABLED fill + green label. Off: muted chrome + red label.
--- Parent-disabled (isEnabled=false): fully muted / non-interactive.
--- Caller must SetPoint the button (or use CreateToggleRow).
---@param parent Frame
---@param options {
---  onLabel?: string,
---  offLabel?: string,
---  width?: number,
---  height?: number,
---  isEnabled?: boolean,
---  value?: boolean,
---  onValueChange?: fun(newValue: boolean),
---  clickTooltipFormat?: string,
--- }
---@return Button btn
---@return fun(enabled: boolean, value: boolean) refresh
function OneWoW_GUI:CreateOnOffToggleButtons(parent, options)
    options = options or {}
    local onLabel = options.onLabel or "On"
    local offLabel = options.offLabel or "Off"
    local width = options.width or Constants.GUI.TOGGLE_BUTTON_WIDTH
    local height = options.height or Constants.GUI.TOGGLE_BUTTON_HEIGHT
    local isEnabled = options.isEnabled
    local value = options.value
    local onValueChange = options.onValueChange
    local clickFmt = options.clickTooltipFormat
        or OneWoW.Locale:GetOptional("shared", "TOGGLE_CLICK")

    local btn = self:CreateFitTextButton(parent, {
        text = onLabel,
        height = height,
        minWidth = width,
        paddingX = options.paddingX or Constants.GUI.TOGGLE_BUTTON_PADDING_X,
    })

    -- Size to the wider of On/Off so the control does not jump when toggled.
    local wOn = btn:GetWidth()
    btn:SetFitText(offLabel)
    local wOff = btn:GetWidth()
    local maxW = math.max(wOn, wOff)
    btn._minWidth = maxW
    btn:SetWidth(maxW)

    local currentValue = value == true

    local function applyNormal()
        if not btn:GetParent() then return end
        if isEnabled ~= true then
            OneWoW_GUI:BindThemeColor(btn, "bg", "BG_SECONDARY")
            OneWoW_GUI:BindThemeColor(btn, "border", "BORDER_SUBTLE")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_MUTED")
            return
        end
        if currentValue then
            OneWoW_GUI:BindThemeColor(btn, "bg", "BG_FEATURES_ENABLED")
            OneWoW_GUI:BindThemeColor(btn, "border", "DOT_FEATURES_ENABLED")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_FEATURES_ENABLED")
        else
            OneWoW_GUI:BindThemeColor(btn, "bg", "BTN_NORMAL")
            OneWoW_GUI:BindThemeColor(btn, "border", "BTN_BORDER")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_FEATURES_DISABLED")
        end
    end

    local function applyHover()
        if not btn:GetParent() or isEnabled ~= true then return end
        if currentValue then
            OneWoW_GUI:BindThemeColor(btn, "bg", "BG_FEATURES_ENABLED_HOVER")
            OneWoW_GUI:BindThemeColor(btn, "border", "TEXT_FEATURES_ENABLED")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_FEATURES_ENABLED")
        else
            OneWoW_GUI:BindThemeColor(btn, "bg", "BTN_HOVER")
            OneWoW_GUI:BindThemeColor(btn, "border", "BTN_BORDER_HOVER")
            OneWoW_GUI:BindThemeColor(btn.text, "text", "TEXT_FEATURES_DISABLED")
        end
    end

    local function showTooltip(owner)
        if isEnabled ~= true or not clickFmt then return end
        GameTooltip:SetOwner(owner, "ANCHOR_TOP")
        local nextLabel = currentValue and offLabel or onLabel
        GameTooltip:SetText(string.format(clickFmt, nextLabel), 1, 1, 1)
        GameTooltip:Show()
    end

    local function refresh(enabled, val)
        isEnabled = enabled
        currentValue = val == true
        if not btn:GetParent() then return end
        btn:EnableMouse(enabled == true)
        btn:SetFitText(currentValue and onLabel or offLabel)
        if btn:IsMouseOver() and enabled == true then
            applyHover()
        else
            applyNormal()
        end
    end

    btn:SetScript("OnEnter", function(myself)
        applyHover()
        showTooltip(myself)
    end)
    btn:SetScript("OnLeave", function()
        applyNormal()
        GameTooltip:Hide()
    end)
    btn:SetScript("OnMouseDown", function(myself)
        if isEnabled ~= true then return end
        OneWoW_GUI:BindThemeColor(myself, "bg", "BTN_PRESSED")
    end)
    btn:SetScript("OnMouseUp", function(myself)
        if myself:IsMouseOver() and isEnabled == true then
            applyHover()
        else
            applyNormal()
        end
    end)
    btn:SetScript("OnClick", function()
        if isEnabled ~= true or not onValueChange then return end
        local newVal = not currentValue
        if onValueChange(newVal) == false then
            return
        end
        refresh(isEnabled, newVal)
        C_Timer.After(0, function()
            if btn:GetParent() and btn:IsMouseOver() and isEnabled == true then
                applyHover()
                showTooltip(btn)
            end
        end)
    end)

    refresh(isEnabled, value)
    return btn, refresh
end

function OneWoW_GUI:GetFavoriteAtlas()
    return Constants.FAVORITE_ATLAS or "auctionhouse-icon-favorite"
end

--- Paint the filled favorite star. Name kept for existing callers.
function OneWoW_GUI:SetFavoriteAtlasTexture(tex)
    if not tex or not tex.SetTexture then return end
    tex:SetTexture(Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\fav-filled.png")
    self:BindThemeColor(tex, "vertex", "ACCENT_PRIMARY")
end

--- Small icon-only favorite toggle (auction house star).
--- options: size, hitWidth, hitHeight, iconSize, favorite (bool),
--- onClick(btn, isFavorite), tooltipTitle, tooltipText.
--- iconSize keeps the star at a fixed size when the button is the cell hit area.
function OneWoW_GUI:CreateFavoriteToggleButton(parent, options)
    options = options or {}
    local size = options.size or 22
    local hitWidth = options.hitWidth or size
    local hitHeight = options.hitHeight or size
    local iconSize = options.iconSize
    local useAtlas = options.atlasOn and options.atlasOff
    local texOff = Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\fav.png"
    local texOn = Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\fav-filled.png"
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(hitWidth, hitHeight)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp")

    local tex = btn:CreateTexture(nil, "ARTWORK")
    if iconSize then
        tex:SetSize(iconSize, iconSize)
        tex:SetPoint("CENTER")
    else
        tex:SetAllPoints()
    end

    local function applyVisual(on)
        btn._favorite = on and true or false
        if useAtlas then
            tex:SetAtlas(on and options.atlasOn or options.atlasOff)
            tex:SetDesaturated(false)
            tex:SetAlpha(1)
        else
            tex:SetTexture(on and texOn or texOff)
            OneWoW_GUI:BindThemeColor(tex, "vertex", on and "ACCENT_PRIMARY" or "TEXT_MUTED")
        end
    end

    applyVisual(options.favorite)

    btn.SetFavorite = function(_, on)
        applyVisual(on)
    end
    btn.GetFavorite = function(myself)
        return myself._favorite
    end

    btn:SetScript("OnClick", function(myself)
        local nv = not myself._favorite
        applyVisual(nv)
        if options.onClick then
            options.onClick(myself, nv)
        end
    end)

    btn.tooltipTitle = options.tooltipTitle
    btn.tooltipText = options.tooltipText
    btn:SetScript("OnEnter", function(myself)
        local title, tip = myself.tooltipTitle, myself.tooltipText
        if not (title or tip) then return end
        GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
        if title then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:SetText(title, r, g, b)
        end
        if tip then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(tip, r, g, b, true)
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function(myself)
        if GameTooltip:IsOwned(myself) then GameTooltip:Hide() end
    end)

    return btn
end
