-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local OneWoW_GUI = OneWoW_GUI

-- ============================================================================
-- Seasonal crest resolver
-- ============================================================================
-- Theme - Icon "seasonal" stays one saved key. This file picks the live crest
-- from real-world dates, the in-game calendar, the season, then the backup.
-- Date chart: OneWoW/Docs/SEASONAL_CRESTS.md
-- ============================================================================

local Constants = OneWoW_GUI.Constants
local Data = OneWoW_GUI.SeasonalCrestsData

local date = date
local time = time
local tonumber = tonumber
local pairs = pairs
local ipairs = ipairs
local floor = math.floor

local cacheKey, cachePath
local calendarOpened = false
local watchStarted = false
local lastDay

local function TextureFor(crest)
    return crest and Data.files[crest] or nil
end

local function LocalNow()
    return date("*t")
end

local function DayNumber(year, month, day)
    return time({ year = year, month = month, day = day, hour = 12 })
end

local function AddDays(year, month, day, offset)
    local stamp = DayNumber(year, month, day) + (offset * 86400)
    return date("*t", stamp)
end

local function MdKey(month, day)
    return month * 100 + day
end

local function InRange(month, day, startMonth, startDay, endMonth, endDay)
    local cur = MdKey(month, day)
    local start = MdKey(startMonth, startDay)
    local finish = MdKey(endMonth, endDay)
    if start <= finish then
        return cur >= start and cur <= finish
    end
    return cur >= start or cur <= finish
end

-- Anonymous Gregorian algorithm. Returns month, day of Western Easter.
local function EasterSunday(year)
    local a = year % 19
    local b = floor(year / 100)
    local c = year % 100
    local d = floor(b / 4)
    local e = b % 4
    local f = floor((b + 8) / 25)
    local g = floor((b - f + 1) / 3)
    local h = (19 * a + b - d - g + 15) % 30
    local i = floor(c / 4)
    local k = c % 4
    local l = (32 + 2 * e + 2 * i - h - k) % 7
    local m = floor((a + 11 * h + 22 * l) / 451)
    local month = floor((h + l - 7 * m + 114) / 31)
    local day = ((h + l - 7 * m + 114) % 31) + 1
    return month, day
end

local function NthWeekday(year, month, weekday, n, last)
    local first = date("*t", DayNumber(year, month, 1))
    local delta = (weekday - first.wday) % 7
    local day = 1 + delta + ((n or 1) - 1) * 7
    if last then
        local dim = date("*t", DayNumber(year, month + 1, 1) - 86400).day
        if month == 12 then
            dim = 31
        end
        day = 1 + delta
        while day + 7 <= dim do
            day = day + 7
        end
    end
    return month, day
end

local function RegionKey()
    local saved = OneWoW_GUI:GetSetting("minimap.seasonalRegion")
    if saved == "us" or saved == "eu" or saved == "asia" then
        return saved
    end
    local name = GetCurrentRegionName()
    if name == "EU" then return "eu" end
    if name == "KR" or name == "TW" or name == "CN" then return "asia" end
    return "us"
end

local function RegionAllowed(rule, region)
    return rule.regions:find(region, 1, true) ~= nil
end

local function RuleActive(rule, now)
    local kind = rule.kind
    if kind == "md" then
        return now.month == rule.month and now.day == rule.day
    end
    if kind == "range" then
        return InRange(now.month, now.day, rule.month, rule.day, rule.endMonth, rule.endDay)
    end
    if kind == "nth" then
        local month, day = NthWeekday(now.year, rule.month, rule.weekday, rule.n, rule.last)
        if rule.offset then
            local shifted = AddDays(now.year, month, day, rule.offset)
            return now.month == shifted.month and now.day == shifted.day
        end
        return now.month == month and now.day == day
    end
    if kind == "easter" then
        local month, day = EasterSunday(now.year)
        local span = rule.span or 1
        local start = AddDays(now.year, month, day, rule.offset or 0)
        if span > 1 then
            local finish = AddDays(start.year, start.month, start.day, -(span - 1))
            return InRange(now.month, now.day, finish.month, finish.day, start.month, start.day)
        end
        return now.month == start.month and now.day == start.day
    end
    if kind == "qingming" then
        local day = (now.year % 4 == 0) and 4 or 5
        return now.month == 4 and now.day == day
    end
    if kind == "superbowl" then
        local month, day = NthWeekday(now.year, 2, 1, 2, false)
        return now.month == month and now.day == day
    end
    if kind == "lunar" then
        local row = Data.lunar[rule.key] and Data.lunar[rule.key][now.year]
        if not row then return false end
        local span = rule.span or 1
        if span == 1 then
            return now.month == row.month and now.day == row.day
        end
        local finish = AddDays(now.year, row.month, row.day, span - 1)
        return InRange(now.month, now.day, row.month, row.day, finish.month, finish.day)
    end
    return false
end

local function Consider(best, crest, priority)
    if not crest or not TextureFor(crest) then return best end
    if not best or priority > best.priority then
        return { crest = crest, priority = priority }
    end
    return best
end

local function PickReal(now, region)
    local best
    for i = 1, #Data.real do
        local rule = Data.real[i]
        if RegionAllowed(rule, region) and RuleActive(rule, now) then
            best = Consider(best, rule.crest, rule.priority)
        end
    end
    -- Quiet fallbacks that keep leftover WoW crests in use.
    if now.day == 20 then
        best = Consider(best, "BrewOfTheMonth", 35)
    end
    if now.wday == 1 and OneWoW_GUI:GetSetting("minimap.seasonalCalendar") == false then
        best = Consider(best, "FishingExtravaganza", 30)
    end
    if (now.year == 2028 or now.year == 2032) and InRange(now.month, now.day, 7, 26, 8, 11) then
        best = Consider(best, "SpiritOfCompetition", 50)
    end
    return best
end

local function CalendarMonthOffset(now)
    local monthInfo = C_Calendar.GetMonthInfo(0)
    if not monthInfo then return 0 end
    return (now.year - monthInfo.year) * 12 + (now.month - monthInfo.month)
end

local function PickCalendar()
    if not calendarOpened then
        C_Calendar.OpenCalendar()
        calendarOpened = true
    end
    local now = C_DateAndTime.GetCurrentCalendarTime()
    if not now or not now.monthDay then return nil end
    local monthOffset = CalendarMonthOffset(now)
    local count = C_Calendar.GetNumDayEvents(monthOffset, now.monthDay)
    local best
    for i = 1, count do
        local event = C_Calendar.GetDayEvent(monthOffset, now.monthDay, i)
        if event and event.calendarType == "HOLIDAY" and not event.dontDisplayBanner then
            local seq = event.sequenceType
            if seq == "ONGOING" or seq == "START" or seq == "END" then
                local row = Data.wow[tonumber(event.eventID)]
                if row then
                    local crest = row.crest
                    if crest == "Timewalking" and event.iconTexture then
                        crest = Data.timewalkingTex[event.iconTexture] or crest
                    end
                    best = Consider(best, crest, row.priority)
                end
            end
        end
    end
    return best
end

local function PickSeason(now)
    for i = 1, #Data.seasons do
        local season = Data.seasons[i]
        local endDay = season.endDay
        if season.wrap and season.endMonth == 2 and now.year % 4 == 0 then
            endDay = 29
        end
        if InRange(now.month, now.day, season.startMonth, season.startDay, season.endMonth, endDay) then
            return season.crest
        end
    end
    return "Winter"
end

local function BackupTexture()
    local key = OneWoW_GUI:GetSetting("minimap.seasonalBackup") or Constants.DEFAULT_THEME_ICON
    if key == "seasonal" then
        key = Constants.DEFAULT_THEME_ICON
    end
    return Constants.ICON_TEXTURES[key] or Constants.ICON_TEXTURES[Constants.DEFAULT_THEME_ICON]
end

local function CacheStamp(now, region, calendarOn, backup)
    return table.concat({
        now.year, now.month, now.day, region, calendarOn and "1" or "0", backup or "",
        calendarOpened and "1" or "0",
    }, ":")
end

--- Live crest path for Theme - Icon Seasonal.
---@return string
function OneWoW_GUI:ResolveSeasonalCrest()
    local now = LocalNow()
    local region = RegionKey()
    local calendarOn = OneWoW_GUI:GetSetting("minimap.seasonalCalendar") ~= false
    local backup = OneWoW_GUI:GetSetting("minimap.seasonalBackup") or Constants.DEFAULT_THEME_ICON
    local stamp = CacheStamp(now, region, calendarOn, backup)
    if cacheKey == stamp and cachePath then
        return cachePath
    end

    local best = PickReal(now, region)
    if calendarOn then
        local wow = PickCalendar()
        if wow and (not best or wow.priority > best.priority) then
            best = wow
        end
    end

    local path
    if best then
        path = TextureFor(best.crest)
    end
    if not path then
        path = BackupTexture()
    end
    if not path then
        path = TextureFor(PickSeason(now))
    end

    cacheKey, cachePath = stamp, path
    return path
end

function OneWoW_GUI:InvalidateSeasonalCrest()
    cacheKey, cachePath = nil, nil
end

local function RefreshSeasonal()
    OneWoW_GUI:InvalidateSeasonalCrest()
    if OneWoW_GUI:GetSetting("minimap.theme") == "seasonal" then
        OneWoW_GUI:NotifyIconThemeChanged()
    end
end

--- Open the calendar once and repaint Seasonal when the list or the date changes.
function OneWoW_GUI:StartSeasonalWatch()
    if watchStarted then return end
    watchStarted = true
    lastDay = date("%Y-%m-%d")
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("CALENDAR_UPDATE_EVENT_LIST")
    frame:SetScript("OnEvent", RefreshSeasonal)
    C_Timer.NewTicker(60, function()
        local today = date("%Y-%m-%d")
        if today ~= lastDay then
            lastDay = today
            RefreshSeasonal()
        end
    end)
    if OneWoW_GUI:GetSetting("minimap.theme") == "seasonal" then
        C_Calendar.OpenCalendar()
        calendarOpened = true
    end
end
