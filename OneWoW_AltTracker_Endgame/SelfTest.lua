-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).

local open, close, frame = OneWoW.SelfTest.HubSection("alttracker", "progress")

OneWoW.SelfTest.Register("alttracker_endgame", open, close, frame, {
    checks = {
        { name = "API published", run = function() return next(OneWoW_AltTracker_Endgame_API) ~= nil end },
    },
})
