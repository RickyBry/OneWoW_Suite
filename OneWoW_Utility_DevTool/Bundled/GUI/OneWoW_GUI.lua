-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local _, ns = ...

-- ============================================================================
-- OneWoW/GUI/OneWoW_GUI.lua
-- THIS IS THE GUI TOOLKIT (OneWoW_GUI global) - The single source of truth for
-- all shared UI creation functions. Other addons consume the plain global.
-- ALL reusable UI functions (buttons, scroll frames, split panels, etc.)
-- MUST be defined here. Do NOT duplicate these functions in any addon.
-- ============================================================================
local OneWoW_GUI = OneWoW_GUI

local CreateFrame = CreateFrame
local unpack = unpack
local pairs, ipairs = pairs, ipairs
local wipe = wipe
local abs = math.abs

local Constants = OneWoW_GUI.Constants
local DEFAULT_THEME_COLOR = Constants.DEFAULT_THEME_COLOR
local DEFAULT_THEME_SPACING = Constants.DEFAULT_THEME_SPACING
local DEFAULT_THEME_KEY = Constants.DEFAULT_THEME_KEY
local DEFAULT_ICON_TEXTURE = Constants.ICON_TEXTURES.horde

local noop = OneWoW_GUI.noop

local guiConstantsMetatable = {
    __index = function(_, key)
        return Constants.GUI[key] or 0
    end,
    __newindex = noop,
}

local themeMetatable = {
    __index = function(_, key)
        -- Use rawget to avoid recursion when FALLBACK_THEME == self
        return rawget(Constants.FALLBACK_THEME, key) or DEFAULT_THEME_COLOR
    end,
    __newindex = noop,
}

---@param key string
---@param themeKey string|nil When set, resolves from Constants.THEMES[themeKey] instead of ACTIVE_THEME (settings preview).
local function GetThemeColor(key, themeKey)
    if themeKey then
        local theme = Constants.THEMES[themeKey]
        if theme and theme[key] then
            return unpack(theme[key])
        end
        return unpack(rawget(Constants.FALLBACK_THEME, key) or DEFAULT_THEME_COLOR)
    end
    if Constants.ACTIVE_THEME and Constants.ACTIVE_THEME[key] then
        return unpack(Constants.ACTIVE_THEME[key])
    end
    return unpack(DEFAULT_THEME_COLOR)
end

local function GetSpacing(key)
    return Constants.SPACING[key] or DEFAULT_THEME_SPACING
end

---@param key string
---@param themeKey string|nil Optional palette key for non-active theme preview (e.g. settings swatches).
function OneWoW_GUI:GetThemeColor(key, themeKey)
    return GetThemeColor(key, themeKey)
end

function OneWoW_GUI:WrapThemeColor(text, themeKey)
    local r, g, b, a = GetThemeColor(themeKey)
    return CreateColor(r or 1, g or 1, b or 1, a or 1):WrapTextInColorCode(text)
end

-- Scrollbar thumb color, derived from the theme's brightest accent and blended
-- hard toward white so it reads as a vivid, fully-opaque handle that clearly
-- stands out from the ACCENT_PRIMARY row selection (same hue family, but much
-- lighter). hover = true brightens it further. Theme-matched, no per-theme token.
local function BlendToWhite(r, g, b, t)
    return r + (1 - r) * t, g + (1 - g) * t, b + (1 - b) * t
end

function OneWoW_GUI:GetScrollThumbColor(hover)
    local r, g, b = GetThemeColor("ACCENT_HIGHLIGHT")
    r, g, b = BlendToWhite(r, g, b, hover and 0.75 or 0.5)
    return r, g, b, 1
end

function OneWoW_GUI:GetSpacing(key)
    return GetSpacing(key)
end

function OneWoW_GUI:GetBrandIcon(factionTheme, large)
    if factionTheme == "seasonal" then
        return self:ResolveSeasonalCrest()
    end
    local textures = OneWoW_GUI.Constants.ICON_TEXTURES
    return textures[factionTheme] or (large and textures.horde) or DEFAULT_ICON_TEXTURE
end

local function GetRawThemeKeyFromSources(self, addon)
    -- _settingsDB is ns.db.global (core's OneWoW_DB); the addon fallback
    -- covers calls before InitializeSettings binds.
    local themeKey
    if self._settingsDB and self._settingsDB.theme then
        themeKey = self._settingsDB.theme
    elseif addon and addon.db and addon.db.global and addon.db.global.theme then
        themeKey = addon.db.global.theme
    end
    if not themeKey or themeKey == "" then
        themeKey = DEFAULT_THEME_KEY
    end
    return themeKey
end

-- Palette key actually driving colors this session (resolves "random").
function OneWoW_GUI:GetEffectiveThemeKey()
    local raw = GetRawThemeKeyFromSources(self, nil)
    if raw == "random" then
        if not Constants.SESSION_RANDOM_THEME_KEY then
            self:ApplyTheme()
        end
        return Constants.SESSION_RANDOM_THEME_KEY or DEFAULT_THEME_KEY
    end
    return raw
end

-- Localized display name for a theme key. Theme names live in the shared locale
-- scope as THEME_<UPPER themeKey> (e.g. green -> THEME_GREEN); resolved at runtime
-- because the locale files load after this GUI block. Falls back to the English
-- Constants.THEMES[key].name when no translation is registered.
function OneWoW_GUI:GetThemeName(themeKey)
    local data = Constants.THEMES[themeKey]
    if themeKey then
        local v = ns.Locale:GetOptional("OneWoW", "THEME_" .. string.upper(themeKey))
        if v then return v end
    end
    return (data and data.name) or themeKey or Constants.DEFAULT_THEME_NAME
end

-- Human-readable label for the settings UI (includes Random → resolved name).
function OneWoW_GUI:GetThemeDisplayName()
    local raw = GetRawThemeKeyFromSources(self, nil)
    if raw == "random" then
        local eff = self:GetEffectiveThemeKey()
        local fmt = ns.Locale:GetTable("OneWoW")["THEME_RANDOM_CURRENT"]
        return string.format(fmt, self:GetThemeName(eff))
    end
    return self:GetThemeName(raw)
end

-- ============================================================================
-- Theme bindings
-- ============================================================================
-- A bound region remembers, per slot, the theme key it was last painted with.
-- When the active theme changes, a binding repaints only if the region still
-- shows that key's color from the previous theme; a region that other code
-- recolored since (hover, selection, a caller's own color) is left to its
-- owner. Color textures can't be read back, so the texture slot always
-- repaints. Painters cover colors derived from the theme rather than a key.
local SLOT_SETTERS = {
    bg = "SetBackdropColor",
    border = "SetBackdropBorderColor",
    vertex = "SetVertexColor",
    texture = "SetColorTexture",
}
local SLOT_GETTERS = {
    bg = "GetBackdropColor",
    border = "GetBackdropBorderColor",
    vertex = "GetVertexColor",
}
-- Method names for the text slot. Not player copy.
local textSlot = "text"
SLOT_SETTERS[textSlot] = "SetTextColor"
SLOT_GETTERS[textSlot] = "GetTextColor"
local COLOR_TOLERANCE = 0.006

local themeBindings = {}
for slot in pairs(SLOT_SETTERS) do
    themeBindings[slot] = setmetatable({}, { __mode = "k" })
end
local themePainters = setmetatable({}, { __mode = "k" })

--- Paint a region with a theme color now and again on every theme change.
--- Re-binding the same slot replaces its key.
---@param region Region
---@param slot "bg"|"border"|"text"|"vertex"|"texture"
---@param colorKey string
function OneWoW_GUI:BindThemeColor(region, slot, colorKey)
    themeBindings[slot][region] = colorKey
    region[SLOT_SETTERS[slot]](region, GetThemeColor(colorKey))
end

--- Run paint(region) now and on every theme change, for colors computed from
--- the theme (blends, state-dependent tints) rather than a single key.
---@param region Region
---@param paint fun(region: Region)
function OneWoW_GUI:BindThemePainter(region, paint)
    themePainters[region] = paint
    paint(region)
end

local function UnbindRegion(region)
    for _, bucket in pairs(themeBindings) do
        bucket[region] = nil
    end
    themePainters[region] = nil
end

local function UnbindTree(frame)
    if not frame then
        return
    end
    UnbindRegion(frame)
    -- FontStrings and Textures are regions, not frames: no GetRegions/GetChildren.
    if frame.GetRegions then
        for _, region in ipairs({ frame:GetRegions() }) do
            UnbindRegion(region)
        end
    end
    if frame.GetChildren then
        for _, child in ipairs({ frame:GetChildren() }) do
            UnbindTree(child)
        end
    end
end

--- Drop every theme binding under a frame that is being retired, so later
--- theme changes stop repainting it. Safe for Frames and Regions.
---@param frame Frame|Region|nil
function OneWoW_GUI:UnbindThemeSubtree(frame)
    UnbindTree(frame)
end

local function ShowsColor(region, getter, color)
    local r, g, b, a = region[getter](region)
    if not r then return false end
    return abs(r - color[1]) <= COLOR_TOLERANCE
        and abs(g - color[2]) <= COLOR_TOLERANCE
        and abs(b - color[3]) <= COLOR_TOLERANCE
        and abs((a or 1) - (color[4] or 1)) <= COLOR_TOLERANCE
end

local paintQueue = {}

local function RepaintBindings(previousTheme)
    for slot, bucket in pairs(themeBindings) do
        local setter, getter = SLOT_SETTERS[slot], SLOT_GETTERS[slot]
        for region, key in pairs(bucket) do
            if not getter or ShowsColor(region, getter, previousTheme[key]) then
                region[setter](region, GetThemeColor(key))
            end
        end
    end
    -- Snapshot: a painter may bind other regions.
    local n = 0
    for region, paint in pairs(themePainters) do
        n = n + 1
        paintQueue[n * 2 - 1], paintQueue[n * 2] = region, paint
    end
    for i = 1, n do
        paintQueue[i * 2](paintQueue[i * 2 - 1])
    end
    wipe(paintQueue)
end

function OneWoW_GUI:ApplyTheme(addon)
    local raw = GetRawThemeKeyFromSources(self, addon)
    if raw ~= "random" then
        Constants.SESSION_RANDOM_THEME_KEY = nil
    end

    local effectiveKey = raw
    if raw == "random" then
        if not Constants.SESSION_RANDOM_THEME_KEY then
            local order = Constants.THEMES_ORDER
            if order and #order > 0 then
                Constants.SESSION_RANDOM_THEME_KEY = order[math.random(1, #order)]
            else
                Constants.SESSION_RANDOM_THEME_KEY = DEFAULT_THEME_KEY
            end
        end
        effectiveKey = Constants.SESSION_RANDOM_THEME_KEY
    end

    local selectedTheme = Constants.THEMES[effectiveKey] or Constants.THEMES[DEFAULT_THEME_KEY]
    local previousTheme = Constants.ACTIVE_THEME
    Constants.ACTIVE_THEME = setmetatable(selectedTheme, themeMetatable)
    if previousTheme and previousTheme ~= selectedTheme then
        RepaintBindings(previousTheme)
    end
end

function OneWoW_GUI:RegisterGUIConstants(guiConstants)
    return setmetatable(guiConstants, guiConstantsMetatable)
end

function OneWoW_GUI:CreateFrame(parent, options)
    options = options or {}
    local name = options.name
    local width = options.width
    local height = options.height
    local backdrop = options.backdrop or Constants.BACKDROP_INNER_NO_INSETS
    local bgColor = options.bgColor or "BG_PRIMARY"
    -- shadow: true forces the window drop shadow, false removes the role's
    -- shadow. Omit it and the backdrop decides (windows and menus have one).
    parent = parent or UIParent
    local frame = CreateFrame("Frame", name, parent, "BackdropTemplate")
    if width and height then
        frame:SetSize(width, height)
    elseif width then
        frame:SetWidth(width)
    elseif height then
        frame:SetHeight(height)
    end
    if options.shadow ~= nil then
        frame._roundShadow = options.shadow and true or false
    end
    OneWoW_GUI:ApplyRoundChrome(frame, backdrop, options.role)
    OneWoW_GUI:BindThemeColor(frame, "bg", bgColor)
    if options.borderColor then
        OneWoW_GUI:BindThemeColor(frame, "border", options.borderColor)
    end
    local fill = options.fillColor
    local edge = options.edgeColor
    if fill or edge then
        OneWoW_GUI:BindThemePainter(frame, function(region)
            if fill then
                region:SetBackdropColor(fill[1], fill[2], fill[3], fill[4] or 1)
            end
            if edge then
                region:SetBackdropBorderColor(edge[1], edge[2], edge[3], edge[4] or 1)
            end
        end)
    end
    return frame
end

function OneWoW_GUI:CreateLayoutFrame(parent, options)
    options = options or {}
    local frame = CreateFrame("Frame", options.name, parent or UIParent)
    if options.width and options.height then
        frame:SetSize(options.width, options.height)
    elseif options.width then
        frame:SetWidth(options.width)
    elseif options.height then
        frame:SetHeight(options.height)
    end
    return frame
end

--- Reload the UI. This must be ReloadUI() and nothing before it. Blizzard's
--- ReloadUI calls protected Reload(). A Hide() or a restriction check in
--- front of that call makes the client block it (ADDON_ACTION_BLOCKED).
function OneWoW_GUI:ReloadUI()
    ReloadUI()
end

--- Resize grip for a resizable window.
--- Two arcs in Media/ui/tga/ui-grabber.tga, concentric with a radius-16 window corner.
--- The button's top-left is that curve's center. Callbacks bracket actual
--- size changes, never a click. Fitted windows refit before onMouseUp.
---@param parent Frame
---@param options? {inset?:number, heightOnly?:boolean, onMouseDown?:(fun(grip:Button)), onMouseUp?:(fun(grip:Button))}
---@return Button
function OneWoW_GUI:CreateResizeGrip(parent, options)
    options = options or {}
    local inset = options.inset or 0
    local grip = CreateFrame("Button", nil, parent)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset)
    local art = grip:CreateTexture(nil, "ARTWORK")
    art:SetAllPoints()
    art:SetTexture(Constants.UI_TGA .. "ui-grabber.tga", "CLAMP", "CLAMP")
    local function Paint(key)
        OneWoW_GUI:BindThemeColor(art, "vertex", key)
    end
    Paint("TEXT_MUTED")
    grip:SetFrameLevel(parent:GetFrameLevel() + 10)
    grip:SetScript("OnEnter", function()
        Paint("TEXT_ACCENT")
    end)
    grip:SetScript("OnLeave", function()
        Paint("TEXT_MUTED")
    end)
    self:BindWindowResize(parent, grip, {
        heightOnly = options.heightOnly,
        onStart = function()
            Paint("ACCENT_PRIMARY")
            if grip._onResizeStart then grip._onResizeStart() end
            if options.onMouseDown then options.onMouseDown(grip) end
        end,
        onStop = function()
            Paint(grip:IsVisible() and grip:IsMouseOver() and "TEXT_ACCENT" or "TEXT_MUTED")
            if options.onMouseUp then options.onMouseUp(grip) end
            if grip._onResizeStop then grip._onResizeStop() end
        end,
    })
    return grip
end

--- Two muted vertical lines that mark a row as draggable.
--- The host does not take mouse clicks. Reorder drag stays on the row.
---@param parent Frame
---@param options table|nil lineWidth, lineHeight, gap, inset, alpha, colorKey
---@return Frame
function OneWoW_GUI:CreateReorderGrip(parent, options)
    options = options or {}
    local lineWidth = options.lineWidth or 2
    local lineHeight = options.lineHeight or 12
    local gap = options.gap or 3
    local inset = options.inset or 10
    local alpha = options.alpha or 0.55
    local colorKey = options.colorKey or "TEXT_MUTED"

    local grip = CreateFrame("Frame", nil, parent)
    grip:EnableMouse(false)
    grip:SetSize(lineWidth * 2 + gap, lineHeight)
    grip:SetPoint("RIGHT", parent, "RIGHT", -inset, 0)

    local right = grip:CreateTexture(nil, "ARTWORK")
    right:SetSize(lineWidth, lineHeight)
    right:SetPoint("RIGHT", grip, "RIGHT", 0, 0)
    OneWoW_GUI:BindThemeColor(right, "texture", colorKey)
    right:SetAlpha(alpha)

    local left = grip:CreateTexture(nil, "ARTWORK")
    left:SetSize(lineWidth, lineHeight)
    left:SetPoint("RIGHT", right, "LEFT", -gap, 0)
    OneWoW_GUI:BindThemeColor(left, "texture", colorKey)
    left:SetAlpha(alpha)

    return grip
end

-- UIPanelScrollFrameTemplate always paints the thumb. scrollBarHideable would
-- hide it when range is 0, but Blizzard's range-changed handler also re-Shows
-- the up/down buttons we strip in the skin. Hook after that handler instead.
-- Callers that always hide (Bags, Notes pins, Crafting Orders) set
-- _oneWoWAlwaysHidden via SetScrollBarAlwaysHidden so this never Shows.
-- Optional scrollFrame._oneWoWOnScrollBarShown(shown) reclaims reserved gutter.
local floor = math.floor

-- The bar supplies the anchor, not the parent, so hiding it leaves the hint in place.
-- Only allocate the artwork and animation after the first visible overflow.
local function CreateScrollHint(view)
    local hint = CreateFrame("Frame", nil, view)
    hint:SetFrameLevel(view:GetFrameLevel() + 8)
    hint:EnableMouse(false)
    local size = Constants.GUI.SCROLLBAR_WIDTH
    hint:SetSize(size, size)
    if view.ScrollBar then
        hint:SetPoint("BOTTOM", view.ScrollBar, "BOTTOM", 0, 2)
    else
        hint:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", 0, 2)
    end
    local arrow = hint:CreateTexture(nil, "OVERLAY")
    arrow:SetAllPoints()
    arrow:SetTexture(Constants.MEDIA_BASE .. "Icons\\pngs\\_1wUsed\\window-arrow.png")
    OneWoW_GUI:BindThemeColor(arrow, "vertex", "TEXT_ACCENT")
    arrow:SetAlpha(0.85)

    local bounce = arrow:CreateAnimationGroup()
    bounce:SetLooping("REPEAT")
    local up = bounce:CreateAnimation("Translation")
    up:SetOrder(1)
    up:SetOffset(0, 3)
    up:SetDuration(0.175)
    up:SetSmoothing("OUT")
    local down = bounce:CreateAnimation("Translation")
    down:SetOrder(2)
    down:SetOffset(0, -3)
    down:SetDuration(0.175)
    down:SetSmoothing("IN")
    down:SetEndDelay(0.45)
    hint.bounce = bounce
    view._oneWoWScrollHint = hint
    return hint
end

local function HideScrollHint(view)
    local hint = view._oneWoWScrollHint
    if hint and hint:IsShown() then
        hint.bounce:Stop()
        hint:Hide()
    end
end

local function UpdateScrollHint(view, offset, range)
    if not view:IsVisible() or floor((range or view:GetVerticalScrollRange()) - (offset or view:GetVerticalScroll())) <= 0 then
        HideScrollHint(view)
        return
    end
    local hint = view._oneWoWScrollHint or CreateScrollHint(view)
    if not hint.bounce:IsPlaying() then
        hint:Show()
        hint.bounce:Play()
    end
end

--- Shared by styled scroll frames and virtualizers adopting a bare viewport.
---@param view ScrollFrame
function OneWoW_GUI:BindScrollHint(view)
    if view._oneWoWScrollHintWired then return end
    view._oneWoWScrollHintWired = true
    view:HookScript("OnVerticalScroll", UpdateScrollHint)
    view:HookScript("OnScrollRangeChanged", function(myself, _, range)
        UpdateScrollHint(myself, nil, range)
    end)
    view:HookScript("OnShow", function(myself)
        UpdateScrollHint(myself)
    end)
    view:HookScript("OnHide", HideScrollHint)
    UpdateScrollHint(view)
end

local function keepScrollButtonsHidden(scrollBar)
    if scrollBar.ScrollUpButton then
        scrollBar.ScrollUpButton:Hide()
        scrollBar.ScrollUpButton:SetAlpha(0)
        scrollBar.ScrollUpButton:EnableMouse(false)
    end
    if scrollBar.ScrollDownButton then
        scrollBar.ScrollDownButton:Hide()
        scrollBar.ScrollDownButton:SetAlpha(0)
        scrollBar.ScrollDownButton:EnableMouse(false)
    end
end

local function syncScrollBarVisibility(scrollFrame, yrange)
    local scrollBar = scrollFrame.ScrollBar
    if not scrollBar then
        return
    end
    if scrollFrame._oneWoWScrollBarSyncing then
        return
    end
    scrollFrame._oneWoWScrollBarSyncing = true

    keepScrollButtonsHidden(scrollBar)

    if yrange == nil then
        yrange = scrollFrame:GetVerticalScrollRange()
    end
    local needed = (not scrollBar._oneWoWAlwaysHidden) and floor(yrange) > 0
    -- Do not read IsShown() here. Blizzard's OnScrollRangeChanged runs first
    -- and Shows the bar, so IsShown is already true and the gutter callback
    -- would never fire (Category Manager icons sitting under the thumb).
    local prevNeeded = scrollFrame._oneWoWScrollBarNeeded
    scrollFrame._oneWoWScrollBarNeeded = needed
    if needed then
        scrollBar:Show()
    else
        scrollBar:Hide()
    end
    keepScrollButtonsHidden(scrollBar)

    if prevNeeded ~= needed then
        local onShown = scrollFrame._oneWoWOnScrollBarShown
        if onShown then
            onShown(needed)
        end
    end

    scrollFrame._oneWoWScrollBarSyncing = nil
end

local function wireHideIfUnscrollable(scrollBar)
    local scrollFrame = scrollBar:GetParent()
    if not scrollFrame or scrollFrame._oneWoWScrollBarWired then
        return
    end
    scrollFrame._oneWoWScrollBarWired = true
    OneWoW_GUI:BindScrollHint(scrollFrame)
    scrollFrame:HookScript("OnScrollRangeChanged", function(myself, _, yrange)
        syncScrollBarVisibility(myself, yrange)
    end)
    scrollFrame:HookScript("OnShow", function(myself)
        syncScrollBarVisibility(myself)
    end)
    syncScrollBarVisibility(scrollFrame)
end

local function applyScrollBarStyle(scrollBar, container, offset)
    if not scrollBar then return end
    offset = offset or -2
    scrollBar:ClearAllPoints()
    scrollBar:SetPoint("TOPRIGHT", container, "TOPRIGHT", offset, 0)
    scrollBar:SetPoint("BOTTOMRIGHT", container, "BOTTOMRIGHT", offset, 0)
    scrollBar:SetWidth(Constants.GUI.SCROLLBAR_WIDTH)
    keepScrollButtonsHidden(scrollBar)
    if scrollBar.Background then
        OneWoW_GUI:BindThemeColor(scrollBar.Background, "texture", "BG_TERTIARY")
    end
    if scrollBar.Track then
        if scrollBar.Track.Begin then scrollBar.Track.Begin:SetAlpha(0) end
        if scrollBar.Track.End then scrollBar.Track.End:SetAlpha(0) end
        if scrollBar.Track.Middle then OneWoW_GUI:BindThemeColor(scrollBar.Track.Middle, "texture", "BG_TERTIARY") end
    end
    if scrollBar.ThumbTexture then
        scrollBar.ThumbTexture:SetWidth(Constants.GUI.SCROLLBAR_THUMB_WIDTH)
        -- Bright theme-derived thumb so it stands out hard from the
        -- ACCENT_PRIMARY row selection (see GetScrollThumbColor).
        OneWoW_GUI:BindThemePainter(scrollBar.ThumbTexture, function(thumb)
            thumb:SetColorTexture(OneWoW_GUI:GetScrollThumbColor(scrollBar:IsMouseOver()))
        end)
    end
    scrollBar:SetScript("OnEnter", function(self)
        if self.ThumbTexture then self.ThumbTexture:SetColorTexture(OneWoW_GUI:GetScrollThumbColor(true)) end
    end)
    scrollBar:SetScript("OnLeave", function(self)
        if self.ThumbTexture then self.ThumbTexture:SetColorTexture(OneWoW_GUI:GetScrollThumbColor(false)) end
    end)
    wireHideIfUnscrollable(scrollBar)
end

function OneWoW_GUI:ApplyScrollBarStyle(scrollBar, container, offset)
    applyScrollBarStyle(scrollBar, container, offset)
end

function OneWoW_GUI:StyleScrollBar(scrollFrame, options)
    local opt = options or {}
    local scrollBar = scrollFrame.ScrollBar
    if not scrollBar then
        self:BindScrollHint(scrollFrame)
        return
    end
    local container = opt.container or scrollFrame
    local offset = opt.offset or -2
    applyScrollBarStyle(scrollBar, container, offset)
    if opt.alwaysHidden then
        self:SetScrollBarAlwaysHidden(scrollFrame, true)
    end
end

--- Keep a styled bar hidden even when the list overflows (Bags / Notes pins /
--- Crafting Orders "hide scrollbar"). Mouse wheel still scrolls. Pass false to
--- return to hide-when-unscrollable.
---@param scrollFrame Frame
---@param hidden boolean
function OneWoW_GUI:SetScrollBarAlwaysHidden(scrollFrame, hidden)
    local scrollBar = scrollFrame and scrollFrame.ScrollBar
    if not scrollBar then
        return
    end
    scrollBar._oneWoWAlwaysHidden = hidden and true or false
    syncScrollBarVisibility(scrollFrame)
end
