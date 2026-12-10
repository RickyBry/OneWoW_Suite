-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).

local open, close, frame = OneWoW.SelfTest.HubSection("alttracker", "summary")

OneWoW.SelfTest.Register("alttracker_collections", open, close, frame, {
    checks = {
        { name = "API published", run = function() return next(OneWoW_AltTracker_Collections_API) ~= nil end },
    },
})
