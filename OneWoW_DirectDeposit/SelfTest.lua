-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

OneWoW.SelfTest.Register("directdeposit",
    function() ns.GUI:Show() end,
    function() ns.GUI:Hide() end,
    function() return ns.GUI:GetMainWindow() end)
