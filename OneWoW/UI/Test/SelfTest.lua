-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).
local _, ns = ...

local SelfTest = ns.SelfTest

SelfTest.Register("core",
    function(tab)
        ns.UI:Show()
        if tab then
            ns.UI:SelectModuleTab(tab)
        end
    end,
    function() ns.UI:Hide() end,
    function() return ns.UI:GetMainWindow() end,
    {
        tabs = function() return { "home", "settings" } end,
        checks = {
            { name = "modules registered", run = function() return ns.ModuleRegistry:GetModuleCount() > 0 end },
        },
    })

-- The merchant window is opened by a person (or the test PC), never by the
-- addon; the step skips when it is closed and leaves it open afterwards.
SelfTest.Register("vendor",
    function()
        if not MerchantFrame:IsShown() then
            return false, "merchant window is not open"
        end
    end,
    function() end,
    function() return MerchantFrame end)
