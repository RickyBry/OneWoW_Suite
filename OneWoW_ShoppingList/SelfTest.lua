-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

local surface = { IsShown = function() return ns.MainWindow:IsShown() == true end }

OneWoW.SelfTest.Register("shoppinglist",
    function() OneWoW_ShoppingList_API.Show() end,
    function() OneWoW_ShoppingList_API.Hide() end,
    function() return surface end)
