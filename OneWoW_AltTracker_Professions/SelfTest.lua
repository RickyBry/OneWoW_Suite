-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).

local open, close, frame = OneWoW.SelfTest.HubSection("alttracker", "professions")

OneWoW.SelfTest.Register("alttracker_professions", open, close, frame, {
    checks = {
        { name = "API published", run = function() return next(OneWoW_AltTracker_Professions_API) ~= nil end },
    },
})
