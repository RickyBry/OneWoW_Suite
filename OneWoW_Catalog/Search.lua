local _, ns = ...

local Search = OneWoW.Search

Search:Register({
    id = "catalog:settings",
    title = function() return SETTINGS end,
    tags = { "catalog settings", "database" },
    addonKey = "OneWoW_Catalog",
    path = {
        function() return ns.L["ADDON_TITLE_SHORT"] end,
        function() return SETTINGS end,
    },
    nav = { module = "settings", subtab = "catalog" },
})
