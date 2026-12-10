-- Self-test area; inert until `/1wdt selftest` runs it (see OneWoW/Docs/SELFTEST.md).

local open, close, frame = OneWoW.SelfTest.HubSection("alttracker", "auctions")

OneWoW.SelfTest.Register("alttracker_auctions", open, close, frame, {
    checks = {
        { name = "API published", run = function() return next(OneWoW_AltTracker_Auctions_API) ~= nil end },
    },
})

-- The auction house is opened by a person (or the test PC), never by the
-- addon; the step skips when it is closed and leaves it open afterwards.
OneWoW.SelfTest.Register("ah",
    function()
        if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then
            return false, "auction house is not open"
        end
    end,
    function() end,
    function() return AuctionHouseFrame end)
