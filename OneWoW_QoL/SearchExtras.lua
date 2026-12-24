local _, ns = ...

local Search = OneWoW.Search
local SR = OneWoW.SearchRegistry
local OneWoW_GUI = OneWoW_GUI
local tinsert = tinsert

local function ModulePath(scope, titleKey, leafKey)
    return {
        SR.ModuleLabel("qol"),
        function() return ns.L["TAB_FEATURES"] end,
        function() return OneWoW.Locale:GetTable(scope)[titleKey] end,
        function() return OneWoW.Locale:GetTable(scope)[leafKey] end,
    }
end

local function SharedPath(scope, titleKey, leafKey)
    return {
        SR.ModuleLabel("qol"),
        function() return ns.L["TAB_FEATURES"] end,
        function() return OneWoW.Locale:GetTable(scope)[titleKey] end,
        function() return OneWoW.Locale:GetTable("shared")[leafKey] end,
    }
end

local function FeatureNav(id)
    return {
        module = "qol",
        subtab = "features",
        open = function()
            OneWoW_QoL_API.SelectFeature(id)
        end,
    }
end

local function Mod(id)
    return ns.ModuleRegistry:GetById(id)
end

local ceScope = "OneWoW_QoL.cursorenhancer"
local mmScope = "OneWoW_QoL.minimapbuttons"
local bagScope = "OneWoW_QoL.bagbar"
local qibScope = "OneWoW_QoL.questitembar"
local amScope = "OneWoW_QoL.automount"
local coScope = "OneWoW_QoL.craftingorders"
local miniScope = "OneWoW_QoL.map_mini_tools"
local worldScope = "OneWoW_QoL.map_world_tools"

local function CESettings()
    return Mod("cursorenhancer").CE:GetSettings()
end

local function CEApply()
    Mod("cursorenhancer").CE:ApplyAll()
end

local function MMSettings()
    return Mod("minimapbuttons").GetSettings()
end

local function BagSettings()
    return Mod("bagbar").GetSettings()
end

local function QibSettings()
    return Mod("questitembar").GetSettings()
end

local function AMPrefs()
    local bucket = ns.ModuleRegistry:GetModuleBucket("automount")
    if not bucket.preferences then
        bucket.preferences = { ground = "auto", flying = "auto", aquatic = "auto" }
    end
    local prefs = bucket.preferences
    if prefs.druidEnabled == nil then prefs.druidEnabled = true end
    if prefs.druidCancelTravelForm == nil then prefs.druidCancelTravelForm = false end
    if prefs.dismountDelay == nil then prefs.dismountDelay = 15 end
    if prefs.fishingDelay == nil then prefs.fishingDelay = 15 end
    if prefs.gatherRemountDelay == nil then prefs.gatherRemountDelay = 0.5 end
    return prefs
end

local function MiniSettings()
    return Mod("map_mini_tools").GetSettings()
end

local function WorldSettings()
    return Mod("map_world_tools").GetSettings()
end

local function MiniOn()
    return ns.ModuleRegistry:IsEnabled("map_mini_tools")
end

local function WorldOn()
    return ns.ModuleRegistry:IsEnabled("map_world_tools")
end

local function FontOptions(scope)
    return function()
        local L = OneWoW.Locale:GetTable(scope)
        local items = {
            { value = "global", text = L["MMSKIN_FONT_GLOBAL"] },
            { value = "wow_default", text = L["MMSKIN_FONT_WOW_DEFAULT"] },
        }
        local list = OneWoW_GUI:GetFontList()
        for i = 1, #list do
            tinsert(items, { value = list[i].key, text = list[i].label })
        end
        return items
    end
end

local function FontLabel(scope, value)
    local L = OneWoW.Locale:GetTable(scope)
    if not value or value == "global" then
        return L["MMSKIN_FONT_GLOBAL"]
    end
    if value == "wow_default" then
        return L["MMSKIN_FONT_WOW_DEFAULT"]
    end
    local list = OneWoW_GUI:GetFontList()
    for i = 1, #list do
        if list[i].key == value then
            return list[i].label
        end
    end
    return value
end

local function AlignOptions(scope)
    return function()
        local L = OneWoW.Locale:GetTable(scope)
        return {
            { value = "LEFT", text = L["MMSKIN_ALIGN_LEFT"] },
            { value = "CENTER", text = L["MMSKIN_ALIGN_CENTER"] },
            { value = "RIGHT", text = L["MMSKIN_ALIGN_RIGHT"] },
        }
    end
end

local function AlignLabel(scope, value)
    local L = OneWoW.Locale:GetTable(scope)
    if value == "LEFT" then
        return L["MMSKIN_ALIGN_LEFT"]
    end
    if value == "RIGHT" then
        return L["MMSKIN_ALIGN_RIGHT"]
    end
    return L["MMSKIN_ALIGN_CENTER"]
end

local CLICK_OPTIONS = { "none", "calendar", "tracking", "missions", "map" }
local CLICK_LABEL_KEYS = {
    none = "MMSKIN_ACTION_NONE",
    calendar = "MMSKIN_ACTION_CALENDAR",
    tracking = "MMSKIN_ACTION_TRACKING",
    missions = "MMSKIN_ACTION_MISSIONS",
    map = "MMSKIN_ACTION_MAP",
}

local function ClickOptions()
    local L = OneWoW.Locale:GetTable(miniScope)
    local items = {}
    for i = 1, #CLICK_OPTIONS do
        local opt = CLICK_OPTIONS[i]
        tinsert(items, { value = opt, text = L[CLICK_LABEL_KEYS[opt]] })
    end
    return items
end

local function ClickLabel(value)
    local L = OneWoW.Locale:GetTable(miniScope)
    return L[CLICK_LABEL_KEYS[value]] or tostring(value or "")
end

Search:RegisterSettings({
    {
        id = "qol-mod:cursorenhancer:ring-size",
        title = "CURSORENHANCER_RING_SIZE",
        scope = ceScope,
        tags = { "cursor", "ring size", "cursor size" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_RING_SIZE"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = 40,
        max = 200,
        step = 1,
        get = function()
            return CESettings().ringSize or 90
        end,
        set = function(value)
            CESettings().ringSize = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:alpha",
        title = "CURSORENHANCER_BASE_ALPHA",
        scope = ceScope,
        tags = { "cursor", "opacity", "alpha" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_BASE_ALPHA"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = 0,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((CESettings().alpha or 1) * 100 + 0.5)
        end,
        set = function(value)
            CESettings().alpha = value / 100
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:offset-x",
        title = "CURSORENHANCER_OFFSET_X",
        scope = ceScope,
        tags = { "cursor", "offset" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_OFFSET_X"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = -200,
        max = 200,
        step = 1,
        get = function()
            return CESettings().offsetX or 0
        end,
        set = function(value)
            CESettings().offsetX = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:offset-y",
        title = "CURSORENHANCER_OFFSET_Y",
        scope = ceScope,
        tags = { "cursor", "offset" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_OFFSET_Y"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = -200,
        max = 200,
        step = 1,
        get = function()
            return CESettings().offsetY or 0
        end,
        set = function(value)
            CESettings().offsetY = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:only-mouselook",
        title = "CURSORENHANCER_ONLY_MOUSELOOK",
        description = "CURSORENHANCER_ONLY_MOUSELOOK_TIP",
        scope = ceScope,
        tags = { "cursor", "mouselook", "camera" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_ONLY_MOUSELOOK"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().onlyWhileMouseLook == true
        end,
        set = function(on)
            CESettings().onlyWhileMouseLook = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:outer-class-color",
        title = "CURSORENHANCER_USE_CLASS_COLOR",
        description = "CURSORENHANCER_USE_CLASS_COLOR_TIP",
        scope = ceScope,
        tags = { "cursor", "class color", "outer ring" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_USE_CLASS_COLOR"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().outerRingClassColor == true
        end,
        set = function(on)
            CESettings().outerRingClassColor = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:trail-style",
        title = "CURSORENHANCER_TRAIL_STYLE",
        scope = ceScope,
        tags = { "cursor", "trail" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_TRAIL_STYLE"),
        nav = FeatureNav("cursorenhancer"),
        kind = "dropdown",
        get = function()
            return CESettings().trailStyle or "ring"
        end,
        set = function(value)
            CESettings().trailStyle = value
            Mod("cursorenhancer").CE:ApplyTrail()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(ceScope)
            return {
                { value = "ring", text = L["CURSORENHANCER_TRAIL_STYLE_RING"] },
                { value = "glow", text = L["CURSORENHANCER_TRAIL_STYLE_GLOW"] },
                { value = "spark", text = L["CURSORENHANCER_TRAIL_STYLE_SPARK"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(ceScope)
            if value == "glow" then
                return L["CURSORENHANCER_TRAIL_STYLE_GLOW"]
            end
            if value == "spark" then
                return L["CURSORENHANCER_TRAIL_STYLE_SPARK"]
            end
            return L["CURSORENHANCER_TRAIL_STYLE_RING"]
        end,
    },
    {
        id = "qol-mod:cursorenhancer:trail-size",
        title = "CURSORENHANCER_TRAIL_SIZE",
        scope = ceScope,
        tags = { "cursor", "trail size" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_TRAIL_SIZE"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = 8,
        max = 96,
        step = 1,
        get = function()
            return CESettings().trailSize or 36
        end,
        set = function(value)
            CESettings().trailSize = value
            Mod("cursorenhancer").CE:ApplyTrail()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:trail-fade",
        title = "CURSORENHANCER_TRAIL_FADE",
        scope = ceScope,
        tags = { "cursor", "trail fade" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_TRAIL_FADE"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = 0.2,
        max = 2.0,
        step = 0.1,
        fmt = "%.1f",
        get = function()
            return CESettings().trailFadeTime or 0.6
        end,
        set = function(value)
            CESettings().trailFadeTime = value
            Mod("cursorenhancer").CE:ApplyTrail()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:gcd-middle",
        title = "CURSORENHANCER_GCD_MIDDLE",
        scope = ceScope,
        tags = { "cursor", "gcd", "swipe" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_GCD_MIDDLE"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().middleSwipe.enabled == true
        end,
        set = function(on)
            CESettings().middleSwipe.enabled = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:gcd-middle-fill",
        title = "CURSORENHANCER_SWIPE_FILL",
        scope = ceScope,
        tags = { "cursor", "gcd", "swipe fill" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_SWIPE_FILL"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().middleSwipe.fill == true
        end,
        set = function(on)
            CESettings().middleSwipe.fill = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-outer",
        title = "CURSORENHANCER_CAST_OUTER",
        scope = ceScope,
        tags = { "cursor", "cast", "swipe" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_CAST_OUTER"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().outerSwipe.enabled == true
        end,
        set = function(on)
            CESettings().outerSwipe.enabled = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-outer-fill",
        title = "CURSORENHANCER_SWIPE_FILL",
        scope = ceScope,
        tags = { "cursor", "cast", "swipe fill" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_SWIPE_FILL"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().outerSwipe.fill == true
        end,
        set = function(on)
            CESettings().outerSwipe.fill = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pips",
        title = "CURSORENHANCER_PIPS_ENABLE",
        description = "CURSORENHANCER_PIPS_ENABLE_TIP",
        scope = ceScope,
        tags = { "cursor", "pips", "resource" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_PIPS_ENABLE"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().pipsEnabled == true
        end,
        set = function(on)
            CESettings().pipsEnabled = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pip-size",
        title = "CURSORENHANCER_PIP_SIZE",
        scope = ceScope,
        tags = { "cursor", "pips" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_PIP_SIZE"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = 12,
        max = 64,
        step = 1,
        get = function()
            return CESettings().pipSize or 28
        end,
        set = function(value)
            CESettings().pipSize = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pip-offset-x",
        title = "CURSORENHANCER_PIP_OFFSET_X",
        scope = ceScope,
        tags = { "cursor", "pips" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_PIP_OFFSET_X"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = -80,
        max = 80,
        step = 1,
        get = function()
            return CESettings().pipOffsetX or 0
        end,
        set = function(value)
            CESettings().pipOffsetX = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pip-offset-y",
        title = "CURSORENHANCER_PIP_OFFSET_Y",
        scope = ceScope,
        tags = { "cursor", "pips" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_PIP_OFFSET_Y"),
        nav = FeatureNav("cursorenhancer"),
        kind = "slider",
        min = -80,
        max = 80,
        step = 1,
        get = function()
            return CESettings().pipOffsetY or 0
        end,
        set = function(value)
            CESettings().pipOffsetY = value
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pip-class-color",
        title = "CURSORENHANCER_USE_CLASS_COLOR",
        description = "CURSORENHANCER_USE_CLASS_COLOR_TIP",
        scope = ceScope,
        tags = { "cursor", "pips", "class color" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_USE_CLASS_COLOR"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().pipClassColor == true
        end,
        set = function(on)
            CESettings().pipClassColor = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:pip-fill-ltr",
        title = "CURSORENHANCER_PIP_FILL_LTR",
        description = "CURSORENHANCER_PIP_FILL_LTR_TIP",
        scope = ceScope,
        tags = { "cursor", "pips" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_PIP_FILL_LTR"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().pipFillLtr ~= false
        end,
        set = function(on)
            CESettings().pipFillLtr = on and true or false
            CEApply()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:gcd-enable",
        title = "CURSORENHANCER_ENABLE_GCD",
        scope = ceScope,
        tags = { "cursor", "gcd" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_ENABLE_GCD"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().gcd.enabled == true
        end,
        set = function(on)
            CESettings().gcd.enabled = on and true or false
            Mod("cursorenhancer").CE:ApplyGCD()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:gcd-attach",
        title = "CURSORENHANCER_ATTACH",
        scope = ceScope,
        tags = { "cursor", "gcd" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_ATTACH"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().gcd.attached ~= false
        end,
        set = function(on)
            CESettings().gcd.attached = on and true or false
            Mod("cursorenhancer").CE:ApplyGCD()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:gcd-class-color",
        title = "CURSORENHANCER_USE_CLASS_COLOR",
        description = "CURSORENHANCER_USE_CLASS_COLOR_TIP",
        scope = ceScope,
        tags = { "cursor", "gcd", "class color" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_USE_CLASS_COLOR"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().gcd.useClassColor == true
        end,
        set = function(on)
            CESettings().gcd.useClassColor = on and true or false
            Mod("cursorenhancer").CE:ApplyGCD()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-enable",
        title = "CURSORENHANCER_ENABLE_CAST",
        scope = ceScope,
        tags = { "cursor", "cast" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_ENABLE_CAST"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().castCircle.enabled == true
        end,
        set = function(on)
            CESettings().castCircle.enabled = on and true or false
            Mod("cursorenhancer").CE:ApplyCast()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-attach",
        title = "CURSORENHANCER_ATTACH",
        scope = ceScope,
        tags = { "cursor", "cast" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_ATTACH"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().castCircle.attached ~= false
        end,
        set = function(on)
            CESettings().castCircle.attached = on and true or false
            Mod("cursorenhancer").CE:ApplyCast()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-spark",
        title = "CURSORENHANCER_SHOW_SPARK",
        scope = ceScope,
        tags = { "cursor", "cast", "spark" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_SHOW_SPARK"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().castCircle.sparkEnabled ~= false
        end,
        set = function(on)
            CESettings().castCircle.sparkEnabled = on and true or false
            Mod("cursorenhancer").CE:ApplyCast()
        end,
    },
    {
        id = "qol-mod:cursorenhancer:cast-class-color",
        title = "CURSORENHANCER_USE_CLASS_COLOR",
        description = "CURSORENHANCER_USE_CLASS_COLOR_TIP",
        scope = ceScope,
        tags = { "cursor", "cast", "class color" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_USE_CLASS_COLOR"),
        nav = FeatureNav("cursorenhancer"),
        get = function()
            return CESettings().castCircle.useClassColor == true
        end,
        set = function(on)
            CESettings().castCircle.useClassColor = on and true or false
            Mod("cursorenhancer").CE:ApplyCast()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:size",
        title = function()
            return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"]
        end,
        scope = mmScope,
        tags = { "minimap buttons", "button size", "collector" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(mmScope, "MMBTNS_TITLE", "BUTTON_SIZE"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 24,
        max = 48,
        step = 2,
        get = function()
            return MMSettings().buttonSize
        end,
        set = function(value)
            MMSettings().buttonSize = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:lock",
        title = "MMBTNS_LOCK_POSITION",
        scope = mmScope,
        tags = { "minimap buttons", "lock" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_LOCK_POSITION"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().locked and true or false
        end,
        set = function(on)
            MMSettings().locked = on and true or false
        end,
    },
    {
        id = "qol-mod:minimapbuttons:tooltips",
        title = "MMBTNS_SHOW_TOOLTIPS",
        description = "MMBTNS_SHOW_TOOLTIPS_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "tooltips" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_SHOW_TOOLTIPS"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().showTooltips ~= false
        end,
        set = function(on)
            MMSettings().showTooltips = on and true or false
        end,
    },
    {
        id = "qol-mod:minimapbuttons:collect",
        title = "MMBTNS_COLLECT",
        description = "MMBTNS_COLLECT_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "collect", "collector" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_COLLECT"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().collectConsent == true
        end,
        set = function(on)
            Mod("minimapbuttons"):SetCollectConsent(on and true or false)
        end,
    },
    {
        id = "qol-mod:minimapbuttons:show-panel",
        title = "MMBTNS_SHOW_PANEL",
        description = "MMBTNS_SHOW_PANEL_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "background" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_SHOW_PANEL"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().showPanel ~= false
        end,
        set = function(on)
            MMSettings().showPanel = on and true or false
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:enhanced-menu",
        title = "MMBTNS_ENHANCED_MENU",
        description = "MMBTNS_ENHANCED_MENU_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "enhanced menu", "quick launch" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_ENHANCED_MENU"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().enhancedMenu == true
        end,
        set = function(on)
            MMSettings().enhancedMenu = on and true or false
            Mod("minimapbuttons"):Refresh()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:show-hub-minimap",
        title = "MMBTNS_SHOW_HUB_MINIMAP",
        description = "MMBTNS_SHOW_HUB_MINIMAP_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "onewow minimap", "1w icon", "collector" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_SHOW_HUB_MINIMAP"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().showHubMinimap == true
        end,
        set = function(on)
            MMSettings().showHubMinimap = on and true or false
            Mod("minimapbuttons"):ApplyHubMinimapVisibility()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:also-show",
        title = "MMBTNS_ALSO_SHOW_ON_MINIMAP",
        description = "MMBTNS_ALSO_SHOW_ON_MINIMAP_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "also show", "minimap" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_ALSO_SHOW_ON_MINIMAP"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().alsoShowOnMinimap == true
        end,
        set = function(on)
            MMSettings().alsoShowOnMinimap = on and true or false
            Mod("minimapbuttons"):Refresh()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:close-mode",
        title = "MMBTNS_CLOSE_MODE",
        scope = mmScope,
        tags = { "minimap buttons", "auto close", "stay open" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_CLOSE_MODE"),
        nav = FeatureNav("minimapbuttons"),
        kind = "dropdown",
        get = function()
            return MMSettings().closeMode or "autoclose"
        end,
        set = function(value)
            local s = MMSettings()
            local prev = s.closeMode
            s.closeMode = value
            if value == "stayopen" then
                Mod("minimapbuttons"):CancelAutoCloseTimer()
            end
            if prev ~= value and Mod("minimapbuttons")._refreshCustomDetail then
                Mod("minimapbuttons")._refreshCustomDetail()
            end
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(mmScope)
            return {
                { value = "stayopen", text = L["MMBTNS_STAY_OPEN"] },
                { value = "autoclose", text = L["MMBTNS_AUTO_CLOSE"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(mmScope)
            if value == "stayopen" then
                return L["MMBTNS_STAY_OPEN"]
            end
            return L["MMBTNS_AUTO_CLOSE"]
        end,
    },
    {
        id = "qol-mod:minimapbuttons:close-delay",
        title = "MMBTNS_AUTO_CLOSE_DELAY",
        scope = mmScope,
        tags = { "minimap buttons", "auto close delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_AUTO_CLOSE_DELAY"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 1,
        max = 10,
        step = 1,
        get = function()
            return MMSettings().autoCloseDelay or 3
        end,
        set = function(value)
            MMSettings().autoCloseDelay = value
        end,
    },
    {
        id = "qol-mod:minimapbuttons:grow",
        title = function()
            return OneWoW.Locale:GetTable("shared")["GROW_DIRECTION"]
        end,
        scope = mmScope,
        tags = { "minimap buttons", "grow" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(mmScope, "MMBTNS_TITLE", "GROW_DIRECTION"),
        nav = FeatureNav("minimapbuttons"),
        kind = "dropdown",
        get = function()
            return MMSettings().growDirection or "down"
        end,
        set = function(value)
            MMSettings().growDirection = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(mmScope)
            local shared = OneWoW.Locale:GetTable("shared")
            return {
                { value = "down", text = shared["DOWN"] },
                { value = "up", text = shared["UP"] },
                { value = "left", text = L["MMBTNS_GROW_LEFT"] },
                { value = "right", text = L["MMBTNS_GROW_RIGHT"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(mmScope)
            local shared = OneWoW.Locale:GetTable("shared")
            if value == "up" then
                return shared["UP"]
            end
            if value == "left" then
                return L["MMBTNS_GROW_LEFT"]
            end
            if value == "right" then
                return L["MMBTNS_GROW_RIGHT"]
            end
            return shared["DOWN"]
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan",
        title = "MMBTNS_LAYOUT_FAN",
        description = "MMBTNS_LAYOUT_FAN_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "collector" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_LAYOUT_FAN"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return ns.ModuleRegistry:GetToggleValue("minimapbuttons", "layoutFan") == true
        end,
        set = function(on)
            ns.ModuleRegistry:SetToggleValue("minimapbuttons", "layoutFan", on and true or false)
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-shape",
        title = "MMBTNS_FAN_SHAPE",
        description = "MMBTNS_FAN_SHAPE_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "ring" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_FAN_SHAPE"),
        nav = FeatureNav("minimapbuttons"),
        kind = "dropdown",
        get = function()
            return MMSettings().fanShape or "fan"
        end,
        set = function(value)
            MMSettings().fanShape = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(mmScope)
            return {
                { value = "fan", text = L["MMBTNS_FAN_SHAPE_FAN"] },
                { value = "ring", text = L["MMBTNS_FAN_SHAPE_RING"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(mmScope)
            if value == "ring" then return L["MMBTNS_FAN_SHAPE_RING"] end
            return L["MMBTNS_FAN_SHAPE_FAN"]
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-direction",
        title = "MMBTNS_FAN_DIRECTION",
        description = "MMBTNS_FAN_DIR_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "direction" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_FAN_DIRECTION"),
        nav = FeatureNav("minimapbuttons"),
        kind = "dropdown",
        get = function()
            return MMSettings().fanDirection or "auto"
        end,
        set = function(value)
            MMSettings().fanDirection = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(mmScope)
            return {
                { value = "auto", text = L["MMBTNS_FAN_AUTO"] },
                { value = "up", text = L["UP"] },
                { value = "down", text = L["DOWN"] },
                { value = "left", text = L["MMBTNS_GROW_LEFT"] },
                { value = "right", text = L["MMBTNS_GROW_RIGHT"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(mmScope)
            if value == "up" then return L["UP"] end
            if value == "down" then return L["DOWN"] end
            if value == "left" then return L["MMBTNS_GROW_LEFT"] end
            if value == "right" then return L["MMBTNS_GROW_RIGHT"] end
            return L["MMBTNS_FAN_AUTO"]
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-onewow",
        title = "MMBTNS_FAN_ONEWOW",
        description = "MMBTNS_FAN_ONEWOW_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "onewow" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_FAN_ONEWOW"),
        nav = FeatureNav("minimapbuttons"),
        get = function()
            return MMSettings().fanOneWoW ~= false
        end,
        set = function(on)
            MMSettings().fanOneWoW = on and true or false
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-size",
        title = function()
            return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"]
        end,
        scope = mmScope,
        tags = { "minimap buttons", "fan", "button size" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_TITLE"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_LAYOUT_FAN"] end,
            function() return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"] end,
        },
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 24,
        max = 48,
        step = 2,
        get = function()
            return MMSettings().fanButtonSize or 30
        end,
        set = function(value)
            MMSettings().fanButtonSize = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-scale",
        title = "MMBTNS_BUTTON_SCALE",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "scale" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_TITLE"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_LAYOUT_FAN"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_BUTTON_SCALE"] end,
        },
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 1,
        max = 50,
        step = 1,
        get = function()
            return MMSettings().fanButtonScale or 10
        end,
        set = function(value)
            MMSettings().fanButtonScale = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-spacing",
        title = "MMBTNS_BUTTON_SPACING",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "spacing" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_TITLE"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_LAYOUT_FAN"] end,
            function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_BUTTON_SPACING"] end,
        },
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 0,
        max = 8,
        step = 1,
        get = function()
            return MMSettings().fanButtonSpacing or 1
        end,
        set = function(value)
            MMSettings().fanButtonSpacing = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:fan-close-delay",
        title = "MMBTNS_FAN_CLOSE_DELAY",
        scope = mmScope,
        tags = { "minimap buttons", "fan", "close delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_FAN_CLOSE_DELAY"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 1,
        max = 30,
        step = 1,
        get = function()
            return MMSettings().fanCloseDelay or 2
        end,
        set = function(value)
            MMSettings().fanCloseDelay = value
        end,
    },
    {
        id = "qol-mod:minimapbuttons:max-columns",
        title = "MMBTNS_MAX_COLUMNS",
        scope = mmScope,
        tags = { "minimap buttons", "columns" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_MAX_COLUMNS"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 1,
        max = 20,
        step = 1,
        get = function()
            return MMSettings().maxColumns
        end,
        set = function(value)
            MMSettings().maxColumns = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:max-rows",
        title = "MMBTNS_MAX_ROWS",
        description = "MMBTNS_MAX_ROWS_DESC",
        scope = mmScope,
        tags = { "minimap buttons", "rows" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_MAX_ROWS"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 0,
        max = 10,
        step = 1,
        get = function()
            return MMSettings().maxRows
        end,
        set = function(value)
            MMSettings().maxRows = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:scale",
        title = "MMBTNS_BUTTON_SCALE",
        scope = mmScope,
        tags = { "minimap buttons", "scale" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_BUTTON_SCALE"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 1,
        max = 50,
        step = 1,
        get = function()
            return MMSettings().buttonScale or 10
        end,
        set = function(value)
            MMSettings().buttonScale = value
            Mod("minimapbuttons"):ApplyButtonScale()
        end,
    },
    {
        id = "qol-mod:minimapbuttons:spacing",
        title = "MMBTNS_BUTTON_SPACING",
        scope = mmScope,
        tags = { "minimap buttons", "spacing" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_BUTTON_SPACING"),
        nav = FeatureNav("minimapbuttons"),
        kind = "slider",
        min = 0,
        max = 8,
        step = 1,
        get = function()
            return MMSettings().buttonSpacing
        end,
        set = function(value)
            MMSettings().buttonSpacing = value
            Mod("minimapbuttons"):LayoutContainer()
        end,
    },
    {
        id = "qol-mod:bagbar:hide-anchor",
        title = "HIDE_ANCHOR_SHOW_ON_HOVER",
        scope = bagScope,
        tags = { "bag bar", "hide anchor", "hover" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(bagScope, "BAGBAR_TITLE", "HIDE_ANCHOR_SHOW_ON_HOVER"),
        nav = FeatureNav("bagbar"),
        get = function()
            return BagSettings().hideAnchor == true
        end,
        set = function(on)
            BagSettings().hideAnchor = on and true or false
            Mod("bagbar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:bagbar:grow",
        title = function()
            return OneWoW.Locale:GetTable("shared")["GROW_DIRECTION"]
        end,
        scope = bagScope,
        tags = { "bag bar", "grow" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(bagScope, "BAGBAR_TITLE", "GROW_DIRECTION"),
        nav = FeatureNav("bagbar"),
        kind = "dropdown",
        get = function()
            return BagSettings().growDirection or "RIGHT"
        end,
        set = function(value)
            BagSettings().growDirection = value
            Mod("bagbar"):ScheduleUpdate()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(bagScope)
            local shared = OneWoW.Locale:GetTable("shared")
            return {
                { value = "RIGHT", text = L["BAGBAR_GROW_RIGHT"] },
                { value = "LEFT", text = L["BAGBAR_GROW_LEFT"] },
                { value = "DOWN", text = shared["DOWN"] },
                { value = "UP", text = shared["UP"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(bagScope)
            local shared = OneWoW.Locale:GetTable("shared")
            if value == "LEFT" then
                return L["BAGBAR_GROW_LEFT"]
            end
            if value == "DOWN" then
                return shared["DOWN"]
            end
            if value == "UP" then
                return shared["UP"]
            end
            return L["BAGBAR_GROW_RIGHT"]
        end,
    },
    {
        id = "qol-mod:bagbar:max-buttons",
        title = "BAGBAR_MAX_BUTTONS",
        scope = bagScope,
        tags = { "bag bar", "max buttons" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(bagScope, "BAGBAR_TITLE", "BAGBAR_MAX_BUTTONS"),
        nav = FeatureNav("bagbar"),
        kind = "slider",
        min = 1,
        max = 24,
        step = 1,
        get = function()
            return math.min(BagSettings().maxButtons or 12, 24)
        end,
        set = function(value)
            BagSettings().maxButtons = value
            Mod("bagbar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:bagbar:columns",
        title = "BAGBAR_COLUMNS",
        scope = bagScope,
        tags = { "bag bar", "columns" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(bagScope, "BAGBAR_TITLE", "BAGBAR_COLUMNS"),
        nav = FeatureNav("bagbar"),
        kind = "slider",
        min = 1,
        max = 24,
        step = 1,
        get = function()
            return math.min(BagSettings().columns or 12, 24)
        end,
        set = function(value)
            BagSettings().columns = value
            Mod("bagbar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:bagbar:size",
        title = function()
            return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"]
        end,
        scope = bagScope,
        tags = { "bag bar", "button size" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(bagScope, "BAGBAR_TITLE", "BUTTON_SIZE"),
        nav = FeatureNav("bagbar"),
        kind = "slider",
        min = 24,
        max = 48,
        step = 2,
        get = function()
            return BagSettings().buttonSize or 36
        end,
        set = function(value)
            BagSettings().buttonSize = value
            Mod("bagbar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:bagbar:spacing",
        title = function()
            return OneWoW.Locale:GetTable("shared")["ICON_SPACING"]
        end,
        scope = bagScope,
        tags = { "bag bar", "spacing" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(bagScope, "BAGBAR_TITLE", "ICON_SPACING"),
        nav = FeatureNav("bagbar"),
        kind = "slider",
        min = 0,
        max = 12,
        step = 1,
        get = function()
            return BagSettings().iconSpacing or 4
        end,
        set = function(value)
            BagSettings().iconSpacing = value
            Mod("bagbar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:hide-empty",
        title = "QUESTITEMBAR_HIDE_IF_EMPTY",
        scope = qibScope,
        tags = { "quest item bar", "hide empty" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_HIDE_IF_EMPTY"),
        nav = FeatureNav("questitembar"),
        get = function()
            return QibSettings().hideWhenEmpty == true
        end,
        set = function(on)
            QibSettings().hideWhenEmpty = on and true or false
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:hide-anchor",
        title = "HIDE_ANCHOR_SHOW_ON_HOVER",
        scope = qibScope,
        tags = { "quest item bar", "hide anchor", "hover" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(qibScope, "QUESTITEMBAR_TITLE", "HIDE_ANCHOR_SHOW_ON_HOVER"),
        nav = FeatureNav("questitembar"),
        get = function()
            return QibSettings().hideAnchor == true
        end,
        set = function(on)
            QibSettings().hideAnchor = on and true or false
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:grow",
        title = function()
            return OneWoW.Locale:GetTable("shared")["GROW_DIRECTION"]
        end,
        scope = qibScope,
        tags = { "quest item bar", "grow" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(qibScope, "QUESTITEMBAR_TITLE", "GROW_DIRECTION"),
        nav = FeatureNav("questitembar"),
        kind = "dropdown",
        get = function()
            return QibSettings().growDirection or "RIGHT"
        end,
        set = function(value)
            QibSettings().growDirection = value
            Mod("questitembar"):ScheduleUpdate()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(qibScope)
            local shared = OneWoW.Locale:GetTable("shared")
            return {
                { value = "RIGHT", text = L["QUESTITEMBAR_GROW_RIGHT"] },
                { value = "LEFT", text = L["QUESTITEMBAR_GROW_LEFT"] },
                { value = "DOWN", text = shared["DOWN"] },
                { value = "UP", text = shared["UP"] },
            }
        end,
        valueLabel = function(value)
            local L = OneWoW.Locale:GetTable(qibScope)
            local shared = OneWoW.Locale:GetTable("shared")
            if value == "LEFT" then
                return L["QUESTITEMBAR_GROW_LEFT"]
            end
            if value == "DOWN" then
                return shared["DOWN"]
            end
            if value == "UP" then
                return shared["UP"]
            end
            return L["QUESTITEMBAR_GROW_RIGHT"]
        end,
    },
    {
        id = "qol-mod:questitembar:sort",
        title = "QUESTITEMBAR_SORT_MODE",
        scope = qibScope,
        tags = { "quest item bar", "sort" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_SORT_MODE"),
        nav = FeatureNav("questitembar"),
        kind = "dropdown",
        get = function()
            return QibSettings().sortMode or Mod("questitembar").defaultSortMode
        end,
        set = function(value)
            QibSettings().sortMode = value
            Mod("questitembar"):ScheduleUpdate()
        end,
        options = function()
            local L = OneWoW.Locale:GetTable(qibScope)
            local modes = Mod("questitembar").SORT_MODES
            local items = {}
            for i = 1, #modes do
                tinsert(items, { value = modes[i].value, text = L[modes[i].labelKey] })
            end
            return items
        end,
        valueLabel = function(value)
            return Mod("questitembar"):GetSortLabel(value)
        end,
    },
    {
        id = "qol-mod:questitembar:supertracked",
        title = "QUESTITEMBAR_FILTER_SUPERTRACKED",
        description = "QUESTITEMBAR_FILTER_SUPERTRACKED_TOOLTIP",
        scope = qibScope,
        tags = { "quest item bar", "supertracked" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_FILTER_SUPERTRACKED"),
        nav = FeatureNav("questitembar"),
        get = function()
            return QibSettings().showOnlySupertracked == true
        end,
        set = function(on)
            QibSettings().showOnlySupertracked = on and true or false
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:current-zone",
        title = "QUESTITEMBAR_FILTER_CURRENT_ZONE",
        scope = qibScope,
        tags = { "quest item bar", "current zone" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_FILTER_CURRENT_ZONE"),
        nav = FeatureNav("questitembar"),
        get = function()
            return QibSettings().showOnlyCurrentZone == true
        end,
        set = function(on)
            QibSettings().showOnlyCurrentZone = on and true or false
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:tracked",
        title = "QUESTITEMBAR_FILTER_TRACKED",
        scope = qibScope,
        tags = { "quest item bar", "tracked" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_FILTER_TRACKED"),
        nav = FeatureNav("questitembar"),
        get = function()
            return QibSettings().showOnlyTracked == true
        end,
        set = function(on)
            QibSettings().showOnlyTracked = on and true or false
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:size",
        title = function()
            return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"]
        end,
        scope = qibScope,
        tags = { "quest item bar", "button size" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(qibScope, "QUESTITEMBAR_TITLE", "BUTTON_SIZE"),
        nav = FeatureNav("questitembar"),
        kind = "slider",
        min = 24,
        max = 48,
        step = 2,
        get = function()
            return QibSettings().buttonSize or Mod("questitembar").defaultButtonSize
        end,
        set = function(value)
            QibSettings().buttonSize = value
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:columns",
        title = "QUESTITEMBAR_COLUMNS",
        scope = qibScope,
        tags = { "quest item bar", "columns" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(qibScope, "QUESTITEMBAR_TITLE", "QUESTITEMBAR_COLUMNS"),
        nav = FeatureNav("questitembar"),
        kind = "slider",
        min = 1,
        max = 12,
        step = 1,
        get = function()
            return QibSettings().columns or Mod("questitembar").defaultColumns
        end,
        set = function(value)
            QibSettings().columns = value
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:questitembar:spacing",
        title = function()
            return OneWoW.Locale:GetTable("shared")["ICON_SPACING"]
        end,
        scope = qibScope,
        tags = { "quest item bar", "spacing" },
        addonKey = "OneWoW_QoL",
        path = SharedPath(qibScope, "QUESTITEMBAR_TITLE", "ICON_SPACING"),
        nav = FeatureNav("questitembar"),
        kind = "slider",
        min = 0,
        max = 12,
        step = 1,
        get = function()
            return QibSettings().iconSpacing or 4
        end,
        set = function(value)
            QibSettings().iconSpacing = value
            Mod("questitembar"):ScheduleUpdate()
        end,
    },
    {
        id = "qol-mod:automount:druid-mode",
        title = "AUTOMOUNT_DRUID_MODE_LABEL",
        description = "AUTOMOUNT_DRUID_MODE_DESC",
        scope = amScope,
        tags = { "auto mount", "druid", "travel form" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(amScope, "AUTOMOUNT_TITLE", "AUTOMOUNT_DRUID_MODE_LABEL"),
        nav = FeatureNav("automount"),
        get = function()
            return AMPrefs().druidEnabled == true
        end,
        set = function(on)
            AMPrefs().druidEnabled = on and true or false
            Mod("automount"):UpdatePollingState()
        end,
    },
    {
        id = "qol-mod:automount:druid-cancel",
        title = "AUTOMOUNT_DRUID_CANCEL_LABEL",
        description = "AUTOMOUNT_DRUID_CANCEL_DESC",
        scope = amScope,
        tags = { "auto mount", "druid", "travel form" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(amScope, "AUTOMOUNT_TITLE", "AUTOMOUNT_DRUID_CANCEL_LABEL"),
        nav = FeatureNav("automount"),
        get = function()
            return AMPrefs().druidCancelTravelForm == true
        end,
        set = function(on)
            AMPrefs().druidCancelTravelForm = on and true or false
            Mod("automount"):UpdateDruidFlightWatcher()
        end,
    },
    {
        id = "qol-mod:automount:dismount-delay",
        title = "AUTOMOUNT_DISMOUNT_DELAY",
        description = "AUTOMOUNT_DISMOUNT_DELAY_DESC",
        scope = amScope,
        tags = { "auto mount", "dismount delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(amScope, "AUTOMOUNT_TITLE", "AUTOMOUNT_DISMOUNT_DELAY"),
        nav = FeatureNav("automount"),
        kind = "slider",
        min = 0,
        max = 30,
        step = 0.5,
        fmt = "%.1fs",
        get = function()
            return AMPrefs().dismountDelay
        end,
        set = function(value)
            AMPrefs().dismountDelay = value
        end,
    },
    {
        id = "qol-mod:automount:fishing-delay",
        title = "AUTOMOUNT_FISHING_DELAY",
        description = "AUTOMOUNT_FISHING_DELAY_DESC",
        scope = amScope,
        tags = { "auto mount", "fishing delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(amScope, "AUTOMOUNT_TITLE", "AUTOMOUNT_FISHING_DELAY"),
        nav = FeatureNav("automount"),
        kind = "slider",
        min = 0,
        max = 30,
        step = 0.5,
        fmt = "%.1fs",
        get = function()
            return AMPrefs().fishingDelay
        end,
        set = function(value)
            AMPrefs().fishingDelay = value
        end,
    },
    {
        id = "qol-mod:automount:gather-delay",
        title = "AUTOMOUNT_GATHER_DELAY",
        description = "AUTOMOUNT_GATHER_DELAY_DESC",
        scope = amScope,
        tags = { "auto mount", "gather delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(amScope, "AUTOMOUNT_TITLE", "AUTOMOUNT_GATHER_DELAY"),
        nav = FeatureNav("automount"),
        kind = "slider",
        min = 0,
        max = 30,
        step = 0.5,
        fmt = "%.1fs",
        get = function()
            return AMPrefs().gatherRemountDelay
        end,
        set = function(value)
            AMPrefs().gatherRemountDelay = value
        end,
    },
})

if Mod("craftingorders") then
    local function CO()
        return Mod("craftingorders")
    end
    Search:RegisterSettings({
        {
            id = "qol-mod:craftingorders:gold-only",
            title = "CRAFTORDERS_GOLD_ONLY",
            description = "CRAFTORDERS_GOLD_ONLY_DESC",
            scope = coScope,
            tags = { "crafting orders", "gold only" },
            addonKey = "OneWoW_QoL",
            path = ModulePath(coScope, "CRAFTORDERS_TITLE", "CRAFTORDERS_GOLD_ONLY"),
            nav = FeatureNav("craftingorders"),
            get = function()
                return CO():GetLayout().goldOnly == true
            end,
            set = function(on)
                CO():SetGoldOnly(on and true or false)
            end,
        },
        {
            id = "qol-mod:craftingorders:tight",
            title = "CRAFTORDERS_TIGHT",
            description = "CRAFTORDERS_TIGHT_DESC",
            scope = coScope,
            tags = { "crafting orders", "compact view" },
            addonKey = "OneWoW_QoL",
            path = ModulePath(coScope, "CRAFTORDERS_TITLE", "CRAFTORDERS_TIGHT"),
            nav = FeatureNav("craftingorders"),
            get = function()
                return CO():IsTight()
            end,
            set = function(on)
                CO():SetTight(on and true or false)
            end,
        },
        {
            id = "qol-mod:craftingorders:hide-scrollbar",
            title = "CRAFTORDERS_HIDE_SCROLLBAR",
            description = "CRAFTORDERS_HIDE_SCROLLBAR_DESC",
            scope = coScope,
            tags = { "crafting orders", "scrollbar" },
            addonKey = "OneWoW_QoL",
            path = ModulePath(coScope, "CRAFTORDERS_TITLE", "CRAFTORDERS_HIDE_SCROLLBAR"),
            nav = FeatureNav("craftingorders"),
            get = function()
                return CO():IsHideScrollBar()
            end,
            set = function(on)
                CO():SetHideScrollBar(on and true or false)
            end,
        },
        {
            id = "qol-mod:craftingorders:hide-have",
            title = "CRAFTORDERS_HIDE_HAVE",
            description = "CRAFTORDERS_HIDE_HAVE_DESC",
            scope = coScope,
            tags = { "crafting orders", "reagents", "mats" },
            addonKey = "OneWoW_QoL",
            path = ModulePath(coScope, "CRAFTORDERS_TITLE", "CRAFTORDERS_HIDE_HAVE"),
            nav = FeatureNav("craftingorders"),
            get = function()
                return CO():GetLayout().hideHaveMats == true
            end,
            set = function(on)
                CO():SetHideHaveMats(on and true or false)
            end,
        },
        {
            id = "qol-mod:craftingorders:price-source",
            title = "CRAFTORDERS_PROFIT_SOURCE",
            scope = coScope,
            tags = { "crafting orders", "profit", "price source" },
            addonKey = "OneWoW_QoL",
            path = ModulePath(coScope, "CRAFTORDERS_TITLE", "CRAFTORDERS_PROFIT_SOURCE"),
            nav = FeatureNav("craftingorders"),
            kind = "dropdown",
            get = function()
                return CO():GetPriceSource()
            end,
            set = function(value)
                CO():SetPriceSource(value)
                CO():ApplyOverlayLayout()
            end,
            options = function()
                local items = {}
                local list = CO():DetectedPriceSources()
                for i = 1, #list do
                    tinsert(items, { value = list[i], text = CO():PriceSourceLabel(list[i]) })
                end
                return items
            end,
            valueLabel = function(value)
                return CO():PriceSourceLabel(value)
            end,
        },
    })
end

Search:RegisterSettings({
    {
        id = "qol-mod:map_mini_tools:theme-color",
        title = "MMSKIN_USE_THEME_COLOR",
        scope = miniScope,
        tags = { "minimap", "theme color", "border" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_USE_THEME_COLOR"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().useThemeColor == true
        end,
        set = function(on)
            MiniSettings().useThemeColor = on and true or false
            Mod("map_mini_tools").RefreshBorder()
        end,
    },
    {
        id = "qol-mod:map_mini_tools:zoom-btns",
        title = "MMSKIN_SHOW_ZOOM_BTNS",
        scope = miniScope,
        tags = { "minimap", "zoom buttons" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_SHOW_ZOOM_BTNS"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().showZoomBtns == true
        end,
        set = function(on)
            MiniSettings().showZoomBtns = on and true or false
            if MiniOn() then
                Mod("map_mini_tools").RefreshElements()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:compartment",
        title = "MMSKIN_SHOW_COMPARTMENT",
        scope = miniScope,
        tags = { "minimap", "addon compartment" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_SHOW_COMPARTMENT"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().showCompartment == true
        end,
        set = function(on)
            MiniSettings().showCompartment = on and true or false
            if MiniOn() then
                Mod("map_mini_tools").RefreshElements()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:unclamp",
        title = "MMSKIN_UNCLAMP",
        scope = miniScope,
        tags = { "minimap", "unclamp" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_UNCLAMP"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().unclampMinimap == true
        end,
        set = function(on)
            MiniSettings().unclampMinimap = on and true or false
            if MiniOn() then
                Mod("map_mini_tools").RefreshUnclamp()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:zone-bg",
        title = "MMSKIN_ZONE_BG",
        scope = miniScope,
        tags = { "minimap", "zone background" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_ZONE_BG"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().zoneBg == true
        end,
        set = function(on)
            MiniSettings().zoneBg = on and true or false
            if MiniOn() then
                Mod("map_mini_tools").RefreshZoneBackground()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:clock-bg",
        title = "MMSKIN_CLOCK_BG",
        scope = miniScope,
        tags = { "minimap", "clock background" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLOCK_BG"),
        nav = FeatureNav("map_mini_tools"),
        get = function()
            return MiniSettings().clockBg == true
        end,
        set = function(on)
            MiniSettings().clockBg = on and true or false
            if MiniOn() then
                Mod("map_mini_tools").RefreshClockBackground()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:scale",
        title = "MMSKIN_SCALE_LABEL",
        scope = miniScope,
        tags = { "minimap", "scale" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_SCALE_LABEL"),
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 0.5,
        max = 2.0,
        step = 0.1,
        fmt = "%.1f",
        get = function()
            return MiniSettings().scale
        end,
        set = function(value)
            MiniSettings().scale = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshScale()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:opacity",
        title = "MMSKIN_OPACITY",
        scope = miniScope,
        tags = { "minimap", "opacity" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_OPACITY"),
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 10,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((MiniSettings().minimapAlpha or 1) * 100)
        end,
        set = function(value)
            MiniSettings().minimapAlpha = value / 100
            if MiniOn() then
                Mod("map_mini_tools").RefreshAlpha()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:border-size",
        title = "MMSKIN_BORDER_SIZE",
        scope = miniScope,
        tags = { "minimap", "border size" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_BORDER_SIZE"),
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 1,
        max = 15,
        step = 1,
        get = function()
            return MiniSettings().borderSize
        end,
        set = function(value)
            MiniSettings().borderSize = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshBorder()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:auto-zoom-delay",
        title = "MMSKIN_AUTO_ZOOM_DELAY",
        scope = miniScope,
        tags = { "minimap", "auto zoom delay" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_AUTO_ZOOM_DELAY"),
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 3,
        max = 30,
        step = 1,
        get = function()
            return MiniSettings().autoZoomDelay
        end,
        set = function(value)
            MiniSettings().autoZoomDelay = value
        end,
    },
    {
        id = "qol-mod:map_mini_tools:combat-alpha",
        title = "MMSKIN_COMBAT_ALPHA",
        scope = miniScope,
        tags = { "minimap", "combat opacity" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_COMBAT_ALPHA"),
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 10,
        max = 90,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((MiniSettings().combatFadeAlpha or 0.3) * 100)
        end,
        set = function(value)
            MiniSettings().combatFadeAlpha = value / 100
        end,
    },
    {
        id = "qol-mod:map_mini_tools:zone-font",
        title = "MMSKIN_ZONE_FONT_LABEL",
        scope = miniScope,
        tags = { "minimap", "zone font" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_ZONE_FONT_LABEL"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().zoneFont or "global"
        end,
        set = function(value)
            MiniSettings().zoneFont = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshZoneFont()
            end
        end,
        options = FontOptions(miniScope),
        valueLabel = function(value)
            return FontLabel(miniScope, value)
        end,
    },
    {
        id = "qol-mod:map_mini_tools:zone-font-size",
        title = function()
            return FONT_SIZE
        end,
        scope = miniScope,
        tags = { "minimap", "zone font size" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(miniScope)["MMSKIN_TITLE"] end,
            function() return FONT_SIZE end,
        },
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 8,
        max = 24,
        step = 1,
        get = function()
            return MiniSettings().zoneFontSize
        end,
        set = function(value)
            MiniSettings().zoneFontSize = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshZoneFont()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:zone-align",
        title = "MMSKIN_ZONE_ALIGN_LABEL",
        scope = miniScope,
        tags = { "minimap", "zone align" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_ZONE_ALIGN_LABEL"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().zoneAlign or "CENTER"
        end,
        set = function(value)
            MiniSettings().zoneAlign = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshZoneFont()
                Mod("map_mini_tools").RefreshZoneLayout()
                Mod("map_mini_tools").RefreshZoneBackground()
            end
        end,
        options = AlignOptions(miniScope),
        valueLabel = function(value)
            return AlignLabel(miniScope, value)
        end,
    },
    {
        id = "qol-mod:map_mini_tools:clock-font",
        title = "MMSKIN_CLOCK_FONT_LABEL",
        scope = miniScope,
        tags = { "minimap", "clock font" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLOCK_FONT_LABEL"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clockFont or "global"
        end,
        set = function(value)
            MiniSettings().clockFont = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshClockFont()
            end
        end,
        options = FontOptions(miniScope),
        valueLabel = function(value)
            return FontLabel(miniScope, value)
        end,
    },
    {
        id = "qol-mod:map_mini_tools:clock-font-size",
        title = function()
            return FONT_SIZE
        end,
        scope = miniScope,
        tags = { "minimap", "clock font size" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(miniScope)["MMSKIN_TITLE"] end,
            function() return FONT_SIZE end,
        },
        nav = FeatureNav("map_mini_tools"),
        kind = "slider",
        min = 8,
        max = 24,
        step = 1,
        get = function()
            return MiniSettings().clockFontSize
        end,
        set = function(value)
            MiniSettings().clockFontSize = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshClockFont()
            end
        end,
    },
    {
        id = "qol-mod:map_mini_tools:clock-align",
        title = "MMSKIN_CLOCK_ALIGN_LABEL",
        scope = miniScope,
        tags = { "minimap", "clock align" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLOCK_ALIGN_LABEL"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clockAlign or "CENTER"
        end,
        set = function(value)
            MiniSettings().clockAlign = value
            if MiniOn() then
                Mod("map_mini_tools").RefreshClockFont()
                Mod("map_mini_tools").RefreshClockLayout()
                Mod("map_mini_tools").RefreshClockBackground()
            end
        end,
        options = AlignOptions(miniScope),
        valueLabel = function(value)
            return AlignLabel(miniScope, value)
        end,
    },
    {
        id = "qol-mod:map_mini_tools:click-right",
        title = "MMSKIN_CLICK_RIGHT",
        scope = miniScope,
        tags = { "minimap", "right click" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLICK_RIGHT"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clickRight or "calendar"
        end,
        set = function(value)
            MiniSettings().clickRight = value
        end,
        options = ClickOptions,
        valueLabel = ClickLabel,
    },
    {
        id = "qol-mod:map_mini_tools:click-middle",
        title = "MMSKIN_CLICK_MIDDLE",
        scope = miniScope,
        tags = { "minimap", "middle click" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLICK_MIDDLE"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clickMiddle or "tracking"
        end,
        set = function(value)
            MiniSettings().clickMiddle = value
        end,
        options = ClickOptions,
        valueLabel = ClickLabel,
    },
    {
        id = "qol-mod:map_mini_tools:click-btn4",
        title = "MMSKIN_CLICK_BTN4",
        scope = miniScope,
        tags = { "minimap", "button 4" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLICK_BTN4"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clickBtn4 or "none"
        end,
        set = function(value)
            MiniSettings().clickBtn4 = value
        end,
        options = ClickOptions,
        valueLabel = ClickLabel,
    },
    {
        id = "qol-mod:map_mini_tools:click-btn5",
        title = "MMSKIN_CLICK_BTN5",
        scope = miniScope,
        tags = { "minimap", "button 5" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(miniScope, "MMSKIN_TITLE", "MMSKIN_CLICK_BTN5"),
        nav = FeatureNav("map_mini_tools"),
        kind = "dropdown",
        get = function()
            return MiniSettings().clickBtn5 or "none"
        end,
        set = function(value)
            MiniSettings().clickBtn5 = value
        end,
        options = ClickOptions,
        valueLabel = ClickLabel,
    },
    {
        id = "qol-mod:map_world_tools:unex-r",
        title = "MAPWORLD_UNEX_R",
        scope = worldScope,
        tags = { "world map", "unexplored", "red" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_UNEX_R"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().unexploredTintR or 255
        end,
        set = function(value)
            WorldSettings().unexploredTintR = value
            if WorldOn() then
                Mod("map_world_tools").RefreshExploreTint()
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:unex-g",
        title = "MAPWORLD_UNEX_G",
        scope = worldScope,
        tags = { "world map", "unexplored", "green" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_UNEX_G"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().unexploredTintG or 255
        end,
        set = function(value)
            WorldSettings().unexploredTintG = value
            if WorldOn() then
                Mod("map_world_tools").RefreshExploreTint()
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:unex-b",
        title = "MAPWORLD_UNEX_B",
        scope = worldScope,
        tags = { "world map", "unexplored", "blue" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_UNEX_B"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().unexploredTintB or 255
        end,
        set = function(value)
            WorldSettings().unexploredTintB = value
            if WorldOn() then
                Mod("map_world_tools").RefreshExploreTint()
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:unex-a",
        title = "MAPWORLD_UNEX_A",
        scope = worldScope,
        tags = { "world map", "unexplored", "opacity" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_UNEX_A"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 10,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((WorldSettings().unexploredTintA or 1) * 100)
        end,
        set = function(value)
            WorldSettings().unexploredTintA = value / 100
            if WorldOn() then
                Mod("map_world_tools").RefreshExploreTint()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:fog-r",
        title = "MAPWORLD_RED",
        scope = worldScope,
        tags = { "world map", "fog", "red" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_RED"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().fogTintR
        end,
        set = function(value)
            WorldSettings().fogTintR = value
            if WorldOn() then
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:fog-g",
        title = "MAPWORLD_GREEN",
        scope = worldScope,
        tags = { "world map", "fog", "green" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_GREEN"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().fogTintG
        end,
        set = function(value)
            WorldSettings().fogTintG = value
            if WorldOn() then
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:fog-b",
        title = "MAPWORLD_BLUE",
        scope = worldScope,
        tags = { "world map", "fog", "blue" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_BLUE"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().fogTintB
        end,
        set = function(value)
            WorldSettings().fogTintB = value
            if WorldOn() then
                Mod("map_world_tools").RefreshFogAppearance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:battle-opacity",
        title = "MAPWORLD_BATTLE_OPACITY",
        scope = worldScope,
        tags = { "battlefield map", "opacity" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_BATTLE_OPACITY"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 10,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((WorldSettings().battleMapOpacity or 1) * 100)
        end,
        set = function(value)
            WorldSettings().battleMapOpacity = value / 100
            if WorldOn() then
                Mod("map_world_tools").RefreshBattlefieldEnhance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:battle-group",
        title = "MAPWORLD_BATTLE_GROUP",
        scope = worldScope,
        tags = { "battlefield map", "group icon" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_BATTLE_GROUP"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 8,
        max = 32,
        step = 1,
        get = function()
            return WorldSettings().battleGroupIconSize or 8
        end,
        set = function(value)
            WorldSettings().battleGroupIconSize = value
            if WorldOn() then
                Mod("map_world_tools").RefreshBattlefieldEnhance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:battle-player",
        title = "MAPWORLD_BATTLE_PLAYER",
        scope = worldScope,
        tags = { "battlefield map", "player arrow" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_BATTLE_PLAYER"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 12,
        max = 48,
        step = 1,
        get = function()
            return WorldSettings().battlePlayerArrowSize or 12
        end,
        set = function(value)
            WorldSettings().battlePlayerArrowSize = value
            if WorldOn() then
                Mod("map_world_tools").RefreshBattlefieldEnhance()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:canvas-r",
        title = "MAPWORLD_RED",
        scope = worldScope,
        tags = { "world map", "canvas", "red" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_RED"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().canvasR
        end,
        set = function(value)
            WorldSettings().canvasR = value
            if WorldOn() then
                Mod("map_world_tools").RefreshCanvasOverlay()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:canvas-g",
        title = "MAPWORLD_GREEN",
        scope = worldScope,
        tags = { "world map", "canvas", "green" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_GREEN"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().canvasG
        end,
        set = function(value)
            WorldSettings().canvasG = value
            if WorldOn() then
                Mod("map_world_tools").RefreshCanvasOverlay()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:canvas-b",
        title = "MAPWORLD_BLUE",
        scope = worldScope,
        tags = { "world map", "canvas", "blue" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_BLUE"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 255,
        step = 1,
        get = function()
            return WorldSettings().canvasB
        end,
        set = function(value)
            WorldSettings().canvasB = value
            if WorldOn() then
                Mod("map_world_tools").RefreshCanvasOverlay()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:canvas-a",
        title = function()
            return OPACITY
        end,
        scope = worldScope,
        tags = { "world map", "canvas", "opacity" },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            function() return ns.L["TAB_FEATURES"] end,
            function() return OneWoW.Locale:GetTable(worldScope)["MAPWORLD_TITLE"] end,
            function() return OPACITY end,
        },
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 0,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((WorldSettings().canvasA or 0.15) * 100)
        end,
        set = function(value)
            WorldSettings().canvasA = value / 100
            if WorldOn() then
                Mod("map_world_tools").RefreshCanvasOverlay()
            end
        end,
    },
    {
        id = "qol-mod:map_world_tools:map-alpha",
        title = "MAPWORLD_MAP_ALPHA_SLIDER",
        scope = worldScope,
        tags = { "world map", "opacity" },
        addonKey = "OneWoW_QoL",
        path = ModulePath(worldScope, "MAPWORLD_TITLE", "MAPWORLD_MAP_ALPHA_SLIDER"),
        nav = FeatureNav("map_world_tools"),
        kind = "slider",
        min = 10,
        max = 100,
        step = 5,
        fmt = "%d%%",
        get = function()
            return math.floor((WorldSettings().mapFrameAlpha or 1) * 100)
        end,
        set = function(value)
            WorldSettings().mapFrameAlpha = value / 100
            if WorldOn() then
                Mod("map_world_tools").RefreshMapFrameAlpha()
            end
        end,
    },
})

local toastNav = { module = "qol", subtab = "toastalerts" }
local toastReg = OneWoW.SettingsFeatureRegistry

local function ToastPath(leafKey)
    return {
        SR.ModuleLabel("qol"),
        function() return OneWoW.Locale:GetTable("shared")["TOAST_ALERTS_SUBTAB"] end,
        function() return OneWoW.Locale:GetTable("shared")[leafKey] end,
    }
end

local function ToastToggle(id, title, featureId, key)
    return {
        id = id,
        title = title,
        scope = "shared",
        tags = { "toast", "alert" },
        addonKey = "OneWoW_QoL",
        path = ToastPath(title),
        nav = toastNav,
        get = function()
            return toastReg:GetSetting("toastalerts", featureId, key) ~= false
        end,
        set = function(on)
            toastReg:SetSetting("toastalerts", featureId, key, on and true or false)
        end,
    }
end

Search:RegisterSettings({
    ToastToggle("qol:toast:mounts", "TOAST_LOOT_MOUNTS", "detectiontypes", "mounts"),
    ToastToggle("qol:toast:pets", "TOAST_LOOT_PETS", "detectiontypes", "pets"),
    ToastToggle("qol:toast:toys", "TOAST_LOOT_TOYS", "detectiontypes", "toys"),
    ToastToggle("qol:toast:recipes", "TOAST_LOOT_RECIPES", "detectiontypes", "recipes"),
    ToastToggle("qol:toast:tmogs", "TOAST_LOOT_TMOGS", "detectiontypes", "tmogs"),
    {
        id = "qol:toast:recipes-only",
        title = "TOAST_LOOT_RECIPES_ONLY_MY_PROFESSIONS",
        scope = "shared",
        tags = { "toast", "recipes", "professions" },
        addonKey = "OneWoW_QoL",
        path = ToastPath("TOAST_LOOT_RECIPES_ONLY_MY_PROFESSIONS"),
        nav = toastNav,
        get = function()
            return toastReg:GetSetting("toastalerts", "detectiontypes", "recipesOnlyMyProfessions") == true
        end,
        set = function(on)
            toastReg:SetSetting("toastalerts", "detectiontypes", "recipesOnlyMyProfessions", on and true or false)
        end,
    },
    {
        id = "qol:toast:suppress",
        title = "TOAST_LOOT_SUPPRESS_BLIZZARD",
        scope = "shared",
        tags = { "toast", "blizzard alerts" },
        addonKey = "OneWoW_QoL",
        path = ToastPath("TOAST_LOOT_SUPPRESS_BLIZZARD"),
        nav = toastNav,
        get = function()
            return toastReg:GetSetting("toastalerts", "detectiontypes", "suppressBlizzardAlerts") == true
        end,
        set = function(on)
            toastReg:SetSetting("toastalerts", "detectiontypes", "suppressBlizzardAlerts", on and true or false)
            OneWoW.Toasts.ApplyBlizzardSuppression()
        end,
    },
    ToastToggle("qol:toast:npcs", "TOAST_NOTES_NPCS", "notealerts", "npcs"),
    ToastToggle("qol:toast:players", "TOAST_NOTES_PLAYERS", "notealerts", "players"),
    ToastToggle("qol:toast:zones", "TOAST_NOTES_ZONES", "notealerts", "zones"),
    ToastToggle("qol:toast:items", "TOAST_NOTES_ITEMS", "notealerts", "items"),
})

local tipReg = OneWoW.SettingsFeatureRegistry

local function TipNav(featureId)
    return {
        module = "qol",
        subtab = "tooltips",
        open = function()
            OneWoW_QoL_API.SelectTooltipFeature(featureId)
        end,
    }
end

local function TipToggle(featureId, key, title, defaultOn)
    return {
        id = "qol:tips:" .. featureId .. ":" .. key,
        title = title,
        scope = "OneWoW_QoL",
        tags = { "tooltip", featureId },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            SR.TabLabel("qol", "tooltips"),
            function() return ns.L[title] end,
        },
        nav = TipNav(featureId),
        get = function()
            local value = tipReg:GetSetting("tooltips", featureId, key)
            if defaultOn then
                return value ~= false
            end
            return value == true
        end,
        set = function(on)
            tipReg:SetSetting("tooltips", featureId, key, on and true or false)
        end,
    }
end

Search:RegisterSettings({
    TipToggle("customnotes", "showPlayerNotes", "TIPS_CUSTOMNOTES_SHOW_PLAYERS", true),
    TipToggle("customnotes", "showNpcNotes", "TIPS_CUSTOMNOTES_SHOW_NPCS", true),
    TipToggle("customnotes", "showItemNotes", "TIPS_CUSTOMNOTES_SHOW_ITEMS", true),
    TipToggle("customnotes", "showNoteWarning", "TIPS_CUSTOMNOTES_SHOW_NOTEWARNING", true),
    TipToggle("technicalids", "showItemID", "TIPS_TECHID_SHOW_ITEMID", true),
    TipToggle("technicalids", "showSpellID", "TIPS_TECHID_SHOW_SPELLID", true),
    TipToggle("technicalids", "showNpcID", "TIPS_TECHID_SHOW_NPCID", true),
    TipToggle("technicalids", "showAchievementID", "TIPS_TECHID_SHOW_ACHIEVEMENTID", true),
    TipToggle("technicalids", "showQuestID", "TIPS_TECHID_SHOW_QUESTID", true),
    TipToggle("technicalids", "showCurrencyID", "TIPS_TECHID_SHOW_CURRENCYID", true),
    TipToggle("technicalids", "showMountID", "TIPS_TECHID_SHOW_MOUNTID", true),
    TipToggle("technicalids", "showPetID", "TIPS_TECHID_SHOW_PETID", true),
    TipToggle("technicalids", "showEnchantID", "TIPS_TECHID_SHOW_ENCHANTID", true),
    TipToggle("technicalids", "showIconID", "TIPS_TECHID_SHOW_ICONID", true),
    TipToggle("technicalids", "showExpansionID", "TIPS_TECHID_SHOW_EXPANSIONID", true),
    TipToggle("technicalids", "showSetID", "TIPS_TECHID_SHOW_SETID", true),
    TipToggle("technicalids", "showDecorEntryID", "TIPS_TECHID_SHOW_DECORENTRYID", true),
    TipToggle("technicalids", "showRecipeID", "TIPS_TECHID_SHOW_RECIPEID", true),
    TipToggle("technicalids", "showEquipmentSetID", "TIPS_TECHID_SHOW_EQUIPMENTSETID", true),
    TipToggle("technicalids", "showEssenceID", "TIPS_TECHID_SHOW_ESSENCEID", true),
    TipToggle("technicalids", "showConduitID", "TIPS_TECHID_SHOW_CONDUITID", true),
    TipToggle("technicalids", "showOutfitID", "TIPS_TECHID_SHOW_OUTFITID", true),
    TipToggle("technicalids", "showMacroID", "TIPS_TECHID_SHOW_MACROID", true),
    TipToggle("technicalids", "showObjectID", "TIPS_TECHID_SHOW_OBJECTID", true),
    TipToggle("technicalids", "showAbilityID", "TIPS_TECHID_SHOW_ABILITYID", true),
    TipToggle("technicalids", "showAreaPoiID", "TIPS_TECHID_SHOW_AREAPOIID", true),
    TipToggle("technicalids", "showArtifactPowerID", "TIPS_TECHID_SHOW_ARTIFACTPOWERID", true),
    TipToggle("technicalids", "showBonusID", "TIPS_TECHID_SHOW_BONUSID", true),
    TipToggle("technicalids", "showCompanionID", "TIPS_TECHID_SHOW_COMPANIONID", true),
    TipToggle("technicalids", "showCriteriaID", "TIPS_TECHID_SHOW_CRITERIAID", true),
    TipToggle("technicalids", "showGemID", "TIPS_TECHID_SHOW_GEMID", true),
    TipToggle("technicalids", "showSourceID", "TIPS_TECHID_SHOW_SOURCEID", true),
    TipToggle("technicalids", "showTalentID", "TIPS_TECHID_SHOW_TALENTID", true),
    TipToggle("technicalids", "showTraitDefinitionID", "TIPS_TECHID_SHOW_TRAITDEFINITIONID", true),
    TipToggle("technicalids", "showTraitEntryID", "TIPS_TECHID_SHOW_TRAITENTRYID", true),
    TipToggle("technicalids", "showTraitNodeID", "TIPS_TECHID_SHOW_TRAITNODEID", true),
    TipToggle("technicalids", "showVignetteID", "TIPS_TECHID_SHOW_VIGNETTEID", true),
    TipToggle("technicalids", "showVisualID", "TIPS_TECHID_SHOW_VISUALID", true),
    TipToggle("itemtracker", "showAlts", "TIPS_ITEMTRACKER_SHOW_ALTS", true),
    TipToggle("itemtracker", "showBags", "TIPS_ITEMTRACKER_SHOW_BAGS", true),
    TipToggle("itemtracker", "showBank", "TIPS_ITEMTRACKER_SHOW_BANK", true),
    TipToggle("itemtracker", "showEquipped", "TIPS_ITEMTRACKER_SHOW_EQUIPPED", true),
    TipToggle("itemtracker", "showAuctions", "TIPS_ITEMTRACKER_SHOW_AUCTIONS", true),
    TipToggle("itemtracker", "showWarbandBank", "TIPS_ITEMTRACKER_SHOW_WARBAND", true),
    TipToggle("itemtracker", "showGuildBanks", "TIPS_ITEMTRACKER_SHOW_GUILDS", true),
    TipToggle("itemtracker", "showVendors", "TIPS_ITEMTRACKER_SHOW_VENDORS", true),
    TipToggle("itemtracker", "showInstances", "TIPS_ITEMTRACKER_SHOW_INSTANCES", true),
    TipToggle("itemtracker", "showQuests", "TIPS_ITEMTRACKER_SHOW_QUESTS", true),
    TipToggle("itemtracker", "showCrafted", "TIPS_ITEMTRACKER_SHOW_CRAFTED", true),
    TipToggle("pets", "showCollectionStatus", "TIPS_PETS_SHOW_COLLECTION", true),
    TipToggle("pets", "showPetInfo", "TIPS_PETS_SHOW_PETINFO", true),
    TipToggle("pets", "showSource", "TIPS_PETS_SHOW_SOURCE", true),
    TipToggle("pets", "showDescription", "TIPS_PETS_SHOW_DESCRIPTION", true),
    TipToggle("pets", "showValue", "TIPS_PETS_SHOW_VALUE", true),
    TipToggle("pets", "showAHValue", "TIPS_PETS_SHOW_AH_VALUE", true),
    TipToggle("pets", "showItemStatus", "TIPS_PETS_SHOW_ITEMSTATUS", true),
    TipToggle("pets", "showTechnicalIDs", "TIPS_PETS_SHOW_TECHIDS", true),
    TipToggle("talentmods", "includeActive", "TIPS_TALENTMODS_INCLUDE_ACTIVE", false),
    TipToggle("talentmods", "hideInCombat", "TIPS_TALENTMODS_HIDE_COMBAT", false),
    TipToggle("enhancements", "removeBlizzardVendorValue", "TIPS_ENHANCEMENTS_REMOVE_BLIZZ_VENDOR", true),
    TipToggle("enhancements", "hideHealthbar", "TIPS_ENHANCEMENTS_HIDE_HEALTHBAR", false),
    TipToggle("enhancements", "hideInCombat", "TIPS_ENHANCEMENTS_HIDE_COMBAT", false),
    TipToggle("enhancements", "scaleEnabled", "TIPS_ENHANCEMENTS_SCALE", false),
    TipToggle("enhancements", "anchorEnabled", "TIPS_ENHANCEMENTS_ANCHOR", false),
    TipToggle("enhancements", "classColorNames", "TIPS_ENHANCEMENTS_CLASS_COLORS", false),
    TipToggle("enhancements", "guildRank", "TIPS_ENHANCEMENTS_GUILD_RANK", false),
    TipToggle("enhancements", "playerTarget", "TIPS_ENHANCEMENTS_PLAYER_TARGET", false),
    TipToggle("enhancements", "mythicScore", "TIPS_ENHANCEMENTS_MYTHIC_SCORE", false),
    TipToggle("enhancements", "hideServerName", "TIPS_ENHANCEMENTS_HIDE_SERVER", false),
    TipToggle("enhancements", "hideTitles", "TIPS_ENHANCEMENTS_HIDE_TITLES", false),
    TipToggle("enhancements", "removePvpTag", "TIPS_ENHANCEMENTS_REMOVE_PVP_TAG", false),
    TipToggle("enhancements", "borderOpacityEnabled", "TIPS_ENHANCEMENTS_BORDER_OPACITY", false),
    TipToggle("enhancements", "bgOpacityEnabled", "TIPS_ENHANCEMENTS_BG_OPACITY", false),
    TipToggle("enhancements", "colorParty", "TIPS_ENHANCEMENTS_COLOR_PARTY", false),
    TipToggle("enhancements", "colorGuild", "TIPS_ENHANCEMENTS_COLOR_GUILD", false),
    TipToggle("enhancements", "colorFaction", "TIPS_ENHANCEMENTS_COLOR_FACTION", false),
    TipToggle("value", "showVendorPrice", "TIPS_VALUE_SHOW_VENDOR_PRICE", true),
    TipToggle("value", "showAHValue", "TIPS_VALUE_SHOW_AH_VALUE", true),
    TipToggle("value", "showTSMValue", "TIPS_VALUE_SHOW_TSM", false),
    TipToggle("collections", "showNonCollectable", "TIPS_COLLECTIONS_SHOW_NONCOLLECTABLE", false),
})

local function OverlayToggle(featureId, key, title, defaultOn)
    return {
        id = "qol:ovr:" .. featureId .. ":" .. key,
        title = title,
        scope = "OneWoW_QoL",
        tags = { "overlay", featureId },
        addonKey = "OneWoW_QoL",
        path = {
            SR.ModuleLabel("qol"),
            SR.TabLabel("qol", "overlays"),
            function() return ns.L[title] end,
        },
        nav = { module = "qol", subtab = "overlays" },
        get = function()
            local value = tipReg:GetOverlaySetting(featureId, key)
            if defaultOn then
                return value ~= false
            end
            return value == true
        end,
        set = function(on)
            tipReg:SetOverlaySetting(featureId, key, on and true or false)
        end,
    }
end

Search:RegisterSettings({
    OverlayToggle("itemlevel", "applyToVendorItems", "OVR_VENDOR_LABEL", true),
    OverlayToggle("itemlevel", "applyToAuctionHouse", "OVR_AH_LABEL", false),
    OverlayToggle("itemlevel", "showPetLevel", "OVR_ILVL_PET_LEVEL", true),
    OverlayToggle("itemlevel", "showContainerSlots", "OVR_ILVL_CONTAINER_SLOTS", true),
    OverlayToggle("qualityborder", "applyToVendorItems", "OVR_VENDOR_LABEL", false),
    OverlayToggle("qualityborder", "applyToAuctionHouse", "OVR_AH_LABEL", false),
    OverlayToggle("upgrade", "pawnEnforceReqLevel", "OVR_UPGRADE_PAWN_ENFORCE_REQ_LEVEL", true),
    OverlayToggle("upgrade", "selfSpecMatch", "OVR_UPGRADE_SELF_SPEC_MATCH", false),
    OverlayToggle("upgrade", "showInTooltip", "OVR_UPGRADE_TOOLTIP_LABEL", false),
    OverlayToggle("upgrade", "tooltipOnlyUpgrade", "OVR_UPGRADE_TOOLTIP_ONLY_UPGRADE", false),
    OverlayToggle("upgrade", "tooltipShowSkipReason", "OVR_UPGRADE_TOOLTIP_SHOW_SKIP", false),
    OverlayToggle("upgrade", "tooltipShowAlts", "OVR_UPGRADE_TOOLTIP_SHOW_ALTS", true),
    OverlayToggle("upgrade", "altSpecMatch", "OVR_UPGRADE_ALT_SPEC_MATCH", false),
    OverlayToggle("upgrade", "tooltipIgnoreSoulbound", "OVR_UPGRADE_TOOLTIP_IGNORE_SOULBOUND", false),
})
