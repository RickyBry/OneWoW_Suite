local _, ns = ...

local Search = OneWoW.Search
local SR = OneWoW.SearchRegistry

Search:Register({
    id = "catalog:settings",
    title = function() return SETTINGS end,
    tags = { "catalog settings", "icon designer", "database" },
    addonKey = "OneWoW_Catalog",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
    },
    nav = { module = "settings", subtab = "catalog" },
})

Search:Register({
    id = "catalog:icon-designer",
    title = function()
        return ns.L["ICON_DESIGNER"]
    end,
    tags = { "icon designer", "catalog icons" },
    addonKey = "OneWoW_Catalog",
    path = {
        SR.ModuleLabel("settings"),
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return ns.L["ICON_DESIGNER"] end,
    },
    nav = { module = "settings", subtab = "catalog" },
})
