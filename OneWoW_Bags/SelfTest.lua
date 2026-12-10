-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

local surface = { IsShown = function() return ns.GUI:IsShown() == true end }

OneWoW.SelfTest.Register("bags",
    function() OneWoW_Bags_API.Show() end,
    function() OneWoW_Bags_API.Hide() end,
    function() return surface end)
