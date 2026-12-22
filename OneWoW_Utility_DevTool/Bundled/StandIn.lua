-- Runs only when OneWoW is not loaded. OneWoW's own GUI sets _fromSuite
-- at the end of its load, and OptionalDeps loads OneWoW first when it is enabled.
-- The bundled GUI files then return immediately and this file does too.

if OneWoW and OneWoW.Locale and OneWoW_GUI and OneWoW_GUI._fromSuite then
    return
end

OneWoW = OneWoW or {}
OneWoW._devToolStandalone = true
OneWoW_GUI = OneWoW_GUI or {}
OneWoW_GUI.noop = OneWoW_GUI.noop or function() end

local Locale = {}
OneWoW.Locale = Locale

local DEFAULT_LOCALE = "enUS"
local SHARED = "shared"
local ALIASES = { enGB = "enUS" }

Locale.store = {}
Locale.resolved = {}
Locale._views = {}
Locale._callbacks = {}
Locale._activeLang = ALIASES[GetLocale()] or GetLocale() or DEFAULT_LOCALE

local function Normalize(locale)
    return ALIASES[locale] or locale or DEFAULT_LOCALE
end

function Locale:_resolveScope(scope)
    local resolved = self.resolved[scope]
    if not resolved then
        resolved = {}
        self.resolved[scope] = resolved
    end
    wipe(resolved)
    local store = self.store[scope]
    if not store then
        return
    end
    local base = store[DEFAULT_LOCALE]
    if base then
        for key, value in pairs(base) do
            resolved[key] = value
        end
    end
    local lang = self._activeLang
    if lang and lang ~= DEFAULT_LOCALE and store[lang] then
        for key, value in pairs(store[lang]) do
            resolved[key] = value
        end
    end
end

function Locale:Register(scope, locale, entries)
    locale = Normalize(locale)
    local scopes = self.store[scope]
    if not scopes then
        scopes = {}
        self.store[scope] = scopes
    end
    local bucket = scopes[locale]
    if not bucket then
        bucket = {}
        scopes[locale] = bucket
    end
    for key, value in pairs(entries) do
        bucket[key] = value
    end
    self:_resolveScope(scope)
    return self
end

function Locale:RegisterShared(locale, entries)
    return self:Register(SHARED, locale, entries)
end

function Locale:GetTable(scope)
    local view = self._views[scope]
    if view then
        return view
    end
    local resolved = self.resolved
    view = setmetatable({}, {
        __index = function(_, key)
            local own = resolved[scope]
            if own and own[key] ~= nil then
                return own[key]
            end
            local shared = resolved[SHARED]
            if shared and shared[key] ~= nil then
                return shared[key]
            end
            return key
        end,
        __newindex = function() end,
    })
    self._views[scope] = view
    return view
end

function Locale:GetStore(scope)
    return self.store[scope]
end

function Locale:GetOptional(scope, key)
    local own = self.resolved[scope]
    if own and own[key] ~= nil then
        return own[key]
    end
    local shared = self.resolved[SHARED]
    if shared and shared[key] ~= nil then
        return shared[key]
    end
    return nil
end

function Locale:SetLanguage(lang)
    self._activeLang = Normalize(lang)
    for scope in pairs(self.store) do
        self:_resolveScope(scope)
    end
    for _, fn in ipairs(self._callbacks) do
        fn(self._activeLang)
    end
    return self
end

function Locale:GetLanguage()
    return self._activeLang
end

function Locale:OnApply(fn)
    self._callbacks[#self._callbacks + 1] = fn
    return self
end

local areas = {}
local SelfTest = {}
OneWoW.SelfTest = SelfTest

function SelfTest.Register(area, openFn, closeFn, frameGetter, opts)
    opts = opts or {}
    areas[area] = {
        name = area,
        open = openFn,
        close = closeFn,
        frame = frameGetter,
        tabs = opts.tabs,
        checks = opts.checks or {},
    }
end

function SelfTest.GetAreaNames()
    local names = {}
    for name in pairs(areas) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

function SelfTest.GetArea(area)
    return areas[area]
end

local function IsSecretValue(value)
    return issecretvalue and issecretvalue(value) or false -- noqa: restriction-funnel
end

local function IsSecretTable(value)
    return issecrettable and issecrettable(value) or false -- noqa: restriction-funnel
end

OneWoW.Restriction = {
    IsSecretValue = IsSecretValue,
    IsSecretTable = IsSecretTable,
    IsSecret = function(value)
        return IsSecretValue(value) or IsSecretTable(value)
    end,
}

OneWoW._loadedComponents = {}
OneWoW._minimapEntries = {}

function OneWoW:GetAddonVersion(addonName)
    if not addonName or not C_AddOns.DoesAddOnExist(addonName) then
        return nil
    end
    return C_AddOns.GetAddOnMetadata(addonName, "Version") or "Unknown"
end

function OneWoW:RegisterLoadComponent(displayName, version, command, addonName)
    self._loadedComponents[#self._loadedComponents + 1] = {
        name = displayName,
        ver = version,
        cmd = command,
        addon = addonName,
    }
end

function OneWoW:GetLoadedComponents()
    return self._loadedComponents
end

function OneWoW:GetFeatureUnitState()
    return "none"
end

function OneWoW:GetFeatureIcon()
    return nil
end

function OneWoW:GetCoreGlobal()
    return {
        itemListSort = {},
    }
end

OneWoW.OverlayIcons = {
    ApplyToTexture = function() end,
    GetTexturePath = function()
        return nil
    end,
}

local watchers = {}
local watcherFrame = CreateFrame("Frame")
watcherFrame:RegisterEvent("ADDON_LOADED") -- noqa: lifecycle
watcherFrame:SetScript("OnEvent", function(_, _, loadedName)
    for i = 1, #watchers do
        local entry = watchers[i]
        local filter = entry.addonName
        if not filter or filter == "" or filter == "*" or filter == loadedName then
            entry.fn(loadedName)
        end
    end
end)

function OneWoW:RegisterAddonLoadedWatcher(addonName, fn)
    if not fn then
        return
    end
    watchers[#watchers + 1] = { addonName = addonName, fn = fn }
    if addonName and addonName ~= "" and addonName ~= "*" and C_AddOns.IsAddOnLoaded(addonName) then
        fn(addonName)
    end
end

function OneWoW:RegisterMinimap(_, label, _, callback)
    if self._devToolMini then
        return
    end
    local btn = CreateFrame("Button", "OneWoW_DevToolMinimapButton", Minimap)
    self._devToolMini = btn
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp")
    btn:RegisterForDrag("LeftButton")

    local angle = 225
    local function place()
        local rad = math.rad(angle)
        local radius = (Minimap:GetWidth() or 140) * 0.5
        btn:ClearAllPoints()
        btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * radius, math.sin(rad) * radius)
    end

    local tex = btn:CreateTexture(nil, "BACKGROUND")
    tex:SetAllPoints()
    tex:SetTexture("Interface\\AddOns\\OneWoW_Utility_DevTool\\Bundled\\Media\\Icons\\Crests\\Crests-Other\\OneWoW-Crest-Neutral.png")

    btn:SetScript("OnClick", function()
        if callback then
            callback()
        end
    end)
    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(label or "DevTool")
        GameTooltip:AddLine("/1wdt", 1, 1, 1)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", GameTooltip_Hide)
    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            angle = math.deg(math.atan2((py / scale) - my, (px / scale) - mx)) % 360
            place()
        end)
    end)
    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    place()
    btn:Show()
    self._minimapEntries[#self._minimapEntries + 1] = { label = label, callback = callback }
end
