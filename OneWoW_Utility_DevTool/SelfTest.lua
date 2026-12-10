-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

OneWoW.SelfTest.Register("devtool",
    function() ns.UI:Show() end,
    function() ns.UI:Hide() end,
    function() return ns.UI.mainFrame end)
