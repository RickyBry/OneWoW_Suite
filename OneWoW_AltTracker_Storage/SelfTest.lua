-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).

local open, close, frame = OneWoW.SelfTest.HubSection("alttracker", "bank")

OneWoW.SelfTest.Register("alttracker_storage", open, close, frame, {
    checks = {
        { name = "API published", run = function() return next(OneWoW_AltTracker_Storage_API) ~= nil end },
    },
})
