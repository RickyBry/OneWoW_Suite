local _, ns = ...

local Search = OneWoW.Search
local SR = OneWoW.SearchRegistry

local function ModulePath(scope, titleKey, leafKey)
    return {
        SR.ModuleLabel("qol"),
        function() return ns.L["TAB_FEATURES"] end,
        function() return OneWoW.Locale:GetTable(scope)[titleKey] end,
        function() return OneWoW.Locale:GetTable(scope)[leafKey] end,
    }
end

local ceScope = "OneWoW_QoL.cursorenhancer"
local mmScope = "OneWoW_QoL.minimapbuttons"

local function CESettings()
    local mod = ns.ModuleRegistry:GetById("cursorenhancer")
    return mod.CE:GetSettings()
end

Search:Register({
    id = "qol-mod:cursorenhancer:ring-size",
    title = "CURSORENHANCER_RING_SIZE",
    scope = ceScope,
    tags = { "cursor", "ring size", "cursor size" },
    addonKey = "OneWoW_QoL",
    path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_RING_SIZE"),
    nav = { module = "qol", subtab = "features", open = function() OneWoW_QoL_API.SelectFeature("cursorenhancer") end },
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
        kind = "slider",
        min = 40,
        max = 200,
        step = 1,
        get = function()
            return CESettings().ringSize or 90
        end,
        set = function(value)
            CESettings().ringSize = value
            ns.ModuleRegistry:GetById("cursorenhancer").CE:ApplyAll()
        end,
    },
})

Search:Register({
    id = "qol-mod:cursorenhancer:alpha",
    title = "CURSORENHANCER_BASE_ALPHA",
    scope = ceScope,
    tags = { "cursor", "opacity", "alpha" },
    addonKey = "OneWoW_QoL",
    path = ModulePath(ceScope, "CURSORENHANCER_TITLE", "CURSORENHANCER_BASE_ALPHA"),
    nav = { module = "qol", subtab = "features", open = function() OneWoW_QoL_API.SelectFeature("cursorenhancer") end },
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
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
            ns.ModuleRegistry:GetById("cursorenhancer").CE:ApplyAll()
        end,
    },
})

Search:Register({
    id = "qol-mod:minimapbuttons:size",
    title = function()
        return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"]
    end,
    scope = mmScope,
    tags = { "minimap buttons", "button size", "collector" },
    addonKey = "OneWoW_QoL",
    path = {
        SR.ModuleLabel("qol"),
        function() return ns.L["TAB_FEATURES"] end,
        function() return OneWoW.Locale:GetTable(mmScope)["MMBTNS_TITLE"] end,
        function() return OneWoW.Locale:GetTable("shared")["BUTTON_SIZE"] end,
    },
    nav = { module = "qol", subtab = "features", open = function() OneWoW_QoL_API.SelectFeature("minimapbuttons") end },
    hintKey = "SEARCH_HINT_SLIDER",
    control = {
        kind = "slider",
        min = 24,
        max = 48,
        step = 2,
        get = function()
            return ns.ModuleRegistry:GetById("minimapbuttons").GetSettings().buttonSize
        end,
        set = function(value)
            local mod = ns.ModuleRegistry:GetById("minimapbuttons")
            mod.GetSettings().buttonSize = value
            mod:LayoutContainer()
        end,
    },
})

Search:Register({
    id = "qol-mod:minimapbuttons:lock",
    title = "MMBTNS_LOCK_POSITION",
    scope = mmScope,
    tags = { "minimap buttons", "lock" },
    addonKey = "OneWoW_QoL",
    path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_LOCK_POSITION"),
    nav = { module = "qol", subtab = "features", open = function() OneWoW_QoL_API.SelectFeature("minimapbuttons") end },
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.ModuleRegistry:GetById("minimapbuttons").GetSettings().locked and true or false
        end,
        set = function(on)
            ns.ModuleRegistry:GetById("minimapbuttons").GetSettings().locked = on and true or false
        end,
    },
})

Search:Register({
    id = "qol-mod:minimapbuttons:tooltips",
    title = "MMBTNS_SHOW_TOOLTIPS",
    description = "MMBTNS_SHOW_TOOLTIPS_DESC",
    scope = mmScope,
    tags = { "minimap buttons", "tooltips" },
    addonKey = "OneWoW_QoL",
    path = ModulePath(mmScope, "MMBTNS_TITLE", "MMBTNS_SHOW_TOOLTIPS"),
    nav = { module = "qol", subtab = "features", open = function() OneWoW_QoL_API.SelectFeature("minimapbuttons") end },
    hintKey = "SEARCH_HINT_CHECK",
    control = {
        kind = "check",
        get = function()
            return ns.ModuleRegistry:GetById("minimapbuttons").GetSettings().showTooltips ~= false
        end,
        set = function(on)
            ns.ModuleRegistry:GetById("minimapbuttons").GetSettings().showTooltips = on and true or false
        end,
    },
})
