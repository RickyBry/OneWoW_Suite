-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

local surface = { IsShown = function() return ns.Shell:IsShown() == true end }

OneWoW.SelfTest.Register("mail",
    function() OneWoW_Mail_API.Show() end,
    function() OneWoW_Mail_API.Hide() end,
    function() return surface end)
