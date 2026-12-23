local _, ns = ...
local AutoMountModule, L = ns.ModuleRegistry:Current()
if not AutoMountModule then return end

local OneWoW_GUI = OneWoW_GUI

local BACKDROP_SIMPLE = OneWoW_GUI.Constants.BACKDROP_SIMPLE
local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS

local sort = sort
local tinsert = tinsert

-- Session-only collapse memory (survives tab switches; cleared on /reload)
local collapsedCards = {}

local AM = AutoMountModule

local lastCombatTime          = 0
local lastCastingNonMountTime = 0
local lastCastingMountTime    = 0
local lastMountedTime         = 0
local lastMovingTime          = 0
local lastMapUpdate           = 0
local lastDismountTime        = 0
local lastFishingTime         = 0
local wasMounted              = false
local mountIdToSpellId        = {}
local isGathering             = false
local mountFailedReason       = nil

local SPEED_ADVFLYING = { advflying = 5, flying = 4, ground = 3, aquatic = 2, other = 1 }
local SPEED_FLYING    = { advflying = 4, flying = 5, ground = 3, aquatic = 2, other = 1 }
local SPEED_WATER     = { advflying = 2, flying = 4, ground = 3, aquatic = 5, other = 1 }
local SPEED_GROUND    = { advflying = 3, flying = 4, ground = 5, aquatic = 2, other = 1 }

local fastestMountIds = {}
local cachedMountIDs  = nil

local GATHERING_SPELL_IDS = {
    1239682,
    2575,   265837, 265839, 265841, 265843, 265845, 265847, 265849, 265851,
    309835, 366260, 423341, 471013,
    2366,   265819, 265821, 265823, 265825, 265827, 265829, 265834, 265835,
    309780, 366252, 441327, 471009,
}
local gatheringSpellSet = {}
for _, id in ipairs(GATHERING_SPELL_IDS) do
    gatheringSpellSet[id] = true
end

local FISHING_SPELL_IDS = {
    131474, 131490, 131476, 7620, 7731, 7732,
    18248, 33095, 51294, 88868, 110410,
    158743, 377895, 1224771,
}
local fishingSpellSet = {}
for _, id in ipairs(FISHING_SPELL_IDS) do
    fishingSpellSet[id] = true
end

local function GetPreferences()
    local bucket = ns.ModuleRegistry:GetModuleBucket("automount")
    if not bucket.preferences then
        bucket.preferences = { ground = "auto", flying = "auto", aquatic = "auto" }
    end
    local prefs = bucket.preferences
    if prefs.ground         == nil then prefs.ground         = "auto" end
    if prefs.flying         == nil then prefs.flying         = "auto" end
    if prefs.aquatic        == nil then prefs.aquatic        = "auto" end
    if prefs.groundEnabled  == nil then prefs.groundEnabled  = true   end
    if prefs.flyingEnabled  == nil then prefs.flyingEnabled  = true   end
    if prefs.aquaticEnabled == nil then prefs.aquaticEnabled = true   end
    if prefs.druidEnabled   == nil then prefs.druidEnabled   = true   end
    if prefs.druidCancelTravelForm == nil then prefs.druidCancelTravelForm = false end
    if prefs.dismountDelay      == nil then prefs.dismountDelay      = 15  end
    if prefs.fishingDelay       == nil then prefs.fishingDelay       = 15  end
    if prefs.gatherRemountDelay == nil then prefs.gatherRemountDelay = 0.5 end
    if prefs.gatherDisabled     == nil then prefs.gatherDisabled     = false end
    if prefs.dismountDisabled   == nil then prefs.dismountDisabled   = false end
    if prefs.fishingDisabled    == nil then prefs.fishingDisabled    = false end
    return prefs
end

local function SavePreference(key, value)
    local bucket = ns.ModuleRegistry:GetModuleBucket("automount")
    if not bucket.preferences then
        bucket.preferences = { ground = "auto", flying = "auto", aquatic = "auto" }
    end
    bucket.preferences[key] = value
end

local function InitializeMountData()
    cachedMountIDs = C_MountJournal.GetMountIDs()
    for _, mountId in pairs(cachedMountIDs) do
        local _, spellID = C_MountJournal.GetMountInfoByID(mountId)
        if spellID then
            mountIdToSpellId[spellID] = true
        end
    end
end

local function IsMountSpell(spellID)
    return spellID and mountIdToSpellId[spellID]
end

local function updateMountFailedReason(reason, ret)
    if ret then
        if mountFailedReason == nil then
            mountFailedReason = reason
        else
            mountFailedReason = mountFailedReason .. "|" .. reason
        end
    end
    return ret
end

local function IsCastingNonMountSpell()
    local spellID = select(10, UnitCastingInfo("player"))
    return spellID and not IsMountSpell(spellID)
end

local function IsCastingMountSpell()
    local spellID = select(10, UnitCastingInfo("player"))
    return IsMountSpell(spellID)
end

local function IsCasting()
    local name = UnitCastingInfo("player")
    if name == nil then
        name = UnitChannelInfo("player")
    end
    return name ~= nil
end

local function IsLootFrameOpened()
    return GetNumLootItems() > 0
end

local function WasCastingNonMount()
    return (GetTime() - lastCastingNonMountTime) <= 1.0
end

-- Icon families that block remount (food/drink/etc.). Stealth uses IsStealthed()
-- instead — those texture IDs map to hundreds of spell IDs, so icons stay the
-- compression. 12.1+: only scan while auras are readable (see IsPollIdle).
local SPECIAL_BUFF_ICONS = {
    [774121] = true,
    [134062] = true, -- food
    [132805] = true, -- drink
    [266311] = true,
    [136074] = true,
}

local lastBuffCheckTime   = 0
local lastBuffCheckResult = false

local function IsUsingSpecialBuff()
    local now = GetTime()
    if now - lastBuffCheckTime < 2.0 then return lastBuffCheckResult end
    lastBuffCheckTime   = now
    lastBuffCheckResult = false
    -- 12.1+: index UnitAura APIs Lua-error while auras are secret (tainted).
    if OneWoW.Restriction.ShouldAurasBeSecret() then
        return false
    end
    for i = 1, 40 do
        local buffData = C_UnitAuras.GetBuffDataByIndex("player", i)
        if not buffData then break end
        local icon = buffData.icon
        if not OneWoW.Restriction.IsSecret(icon) and SPECIAL_BUFF_ICONS[icon] then
            lastBuffCheckResult = true
            return true
        end
    end
    return false
end

local function IsFeignDeath()
    if UnitIsFeignDeath("player") then return true end
    local mirrorTimer = GetMirrorTimerInfo(3)
    return mirrorTimer == "FEIGNDEATH"
end

local function IsShapeShifted()
    local shapeshiftForm = GetShapeshiftForm()
    if shapeshiftForm and tonumber(shapeshiftForm) > 0 then
        local _, class = UnitClass("player")
        return class == "SHAMAN"
    end
    return false
end

local function GetMountTypeInfo(mountTypeId)
    if mountTypeId == 230 or mountTypeId == 269 or mountTypeId == 284 then
        return "ground"
    elseif mountTypeId == 248 or mountTypeId == 247 then
        return "flying"
    elseif mountTypeId == 398 or mountTypeId == 402 or mountTypeId == 424 then
        return "advflying"
    elseif mountTypeId == 231 or mountTypeId == 232 or mountTypeId == 254 or
           mountTypeId == 407 or mountTypeId == 408 or mountTypeId == 412 or
           mountTypeId == 436 then
        return "aquatic"
    elseif mountTypeId == 241 then
        return "ground"
    else
        return "other"
    end
end

local function GetMountCategory(mountId)
    local _, _, _, _, mountTypeId = C_MountJournal.GetMountInfoExtraByID(mountId)
    if mountTypeId == 230 or mountTypeId == 269 or mountTypeId == 284 or mountTypeId == 241 then
        return "ground"
    elseif mountTypeId == 248 or mountTypeId == 247 then
        return "flying"
    elseif mountTypeId == 398 or mountTypeId == 402 or mountTypeId == 424 then
        return "flying"
    elseif mountTypeId == 231 or mountTypeId == 232 or mountTypeId == 254 or
           mountTypeId == 407 or mountTypeId == 408 or mountTypeId == 412 or
           mountTypeId == 436 then
        return "aquatic"
    else
        return "other"
    end
end

local function GetMountSpeed(mountId, isFlying, isAdvFlying, isInWater, prefs)
    local _, _, _, _, mountType = C_MountJournal.GetMountInfoExtraByID(mountId)
    local _, _, _, _, isUsable, _, isFavorite, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mountId)
    if not isUsable or not isCollected then return nil end

    local namedMountType = GetMountTypeInfo(mountType)
    local speed
    local preferredMount = nil

    if isInWater and prefs.aquatic and prefs.aquatic ~= "auto" then
        preferredMount = prefs.aquatic
    elseif (isFlying or isAdvFlying) and prefs.flying and prefs.flying ~= "auto" then
        preferredMount = prefs.flying
    elseif not isFlying and not isAdvFlying and not isInWater and prefs.ground and prefs.ground ~= "auto" then
        preferredMount = prefs.ground
    end

    if preferredMount and preferredMount == mountId then
        speed = 6
    elseif isAdvFlying then
        speed = SPEED_ADVFLYING[namedMountType]
    elseif isFlying then
        speed = SPEED_FLYING[namedMountType]
    elseif isInWater then
        speed = SPEED_WATER[namedMountType]
    else
        speed = SPEED_GROUND[namedMountType]
    end

    if preferredMount and preferredMount ~= "auto" and preferredMount ~= mountId then
        speed = nil
    end

    if isFavorite and speed ~= nil then
        speed = speed + 0.1
    end

    return speed
end

local function GetFastestMount()
    local isFlying    = IsFlyableArea()
    local isAdvFlying = (IsAdvancedFlyableArea and IsAdvancedFlyableArea()) or false
    local isInWater   = IsSwimming()
    local prefs       = GetPreferences()

    if isInWater and not prefs.aquaticEnabled then return {} end
    if (isFlying or isAdvFlying) and not isInWater and not prefs.flyingEnabled then return {} end
    if not isFlying and not isAdvFlying and not isInWater and not prefs.groundEnabled then return {} end

    wipe(fastestMountIds)
    local highestSpeed = nil

    local mountIDs = cachedMountIDs or C_MountJournal.GetMountIDs()
    for _, mountId in pairs(mountIDs) do
        local speed = GetMountSpeed(mountId, isFlying, isAdvFlying, isInWater, prefs)
        if speed then
            if highestSpeed == nil or speed >= highestSpeed then
                if highestSpeed and speed > highestSpeed then
                    wipe(fastestMountIds)
                end
                tinsert(fastestMountIds, mountId)
                highestSpeed = speed
            end
        end
    end

    return fastestMountIds
end

local function CanMount(opts)
    mountFailedReason = nil
    opts = opts or {}
    local blocked = false
    local now = GetTime()
    local prefs = GetPreferences()

    if updateMountFailedReason("IsFlying", IsFlying()) then blocked = true end
    if updateMountFailedReason("IsIndoors", IsIndoors()) then blocked = true end
    if updateMountFailedReason("IsMounted", IsMounted()) then blocked = true end
    if updateMountFailedReason("IsDead", UnitIsDead("player")) then blocked = true end
    if updateMountFailedReason("IsGhost", UnitIsGhost("player")) then blocked = true end
    if updateMountFailedReason("PetBattle", C_PetBattles.IsInBattle()) then blocked = true end
    if updateMountFailedReason("OnTaxi", UnitOnTaxi("player")) then blocked = true end
    if updateMountFailedReason("IsCasting", IsCasting()) then blocked = true end
    if updateMountFailedReason("InVehicle", UnitInVehicle("player")) then blocked = true end
    if updateMountFailedReason("UsingVehicle", UnitUsingVehicle("player")) then blocked = true end
    if updateMountFailedReason("InCombat", UnitAffectingCombat("player")) then blocked = true end
    if updateMountFailedReason("Stealthed", IsStealthed()) then blocked = true end
    if updateMountFailedReason("SpecialBuff", IsUsingSpecialBuff()) then blocked = true end
    if updateMountFailedReason("FeignDeath", IsFeignDeath()) then blocked = true end
    if updateMountFailedReason("IsFalling", IsFalling()) then blocked = true end

    if not opts.isGather then
        if updateMountFailedReason("IsMoving", IsPlayerMoving()) then blocked = true end
        if updateMountFailedReason("ShapeShifted", IsShapeShifted()) then blocked = true end
        if updateMountFailedReason("LootVisible", LootFrame and LootFrame:IsVisible()) then blocked = true end
        if updateMountFailedReason("LootOpen", IsLootFrameOpened()) then blocked = true end
        if updateMountFailedReason("CombatCooldown", (now - lastCombatTime) <= 1) then blocked = true end
        if updateMountFailedReason("CastingNonMount", WasCastingNonMount()) then blocked = true end
        if updateMountFailedReason("MountCastCooldown", (now - lastCastingMountTime) <= 4) then blocked = true end
        if updateMountFailedReason("CastBarVisible", PlayerCastingBarFrame:IsVisible()) then blocked = true end
        if updateMountFailedReason("MapUpdate", (now - lastMapUpdate) <= 1) then blocked = true end
        if updateMountFailedReason("MountedCooldown", (now - lastMountedTime) <= 1) then blocked = true end
        if updateMountFailedReason("MovingCooldown", (now - lastMovingTime) <= 0.4) then blocked = true end
        if lastFishingTime > lastDismountTime and not prefs.fishingDisabled then
            if updateMountFailedReason("FishingCooldown", (now - lastFishingTime) <= prefs.fishingDelay) then blocked = true end
        else
            if prefs.dismountDisabled then
                if updateMountFailedReason("DismountDisabled", true) then blocked = true end
            else
                local delayStart = prefs.fishingDisabled and math.max(lastDismountTime, lastFishingTime) or lastDismountTime
                if updateMountFailedReason("DismountDelay", (now - delayStart) <= prefs.dismountDelay) then blocked = true end
            end
        end
    end

    local _, class = UnitClass("player")
    if class == "DRUID" then
        if updateMountFailedReason("DruidEnabled", prefs.druidEnabled) then blocked = true end
        if not opts.isGather then
            if updateMountFailedReason("DruidForm", GetShapeshiftForm() > 0) then blocked = true end
        end
    end

    return not blocked
end

local function TryMount(isGather)
    if not ns.ModuleRegistry:IsEnabled(AM.id) then return end
    if not CanMount(isGather and { isGather = true } or nil) then return end
    local mounts = GetFastestMount()
    if #mounts > 0 then
        C_MountJournal.SummonByID(mounts[math.random(1, #mounts)])
    end
end

local function CancelAutoMountingIfNeeded()
    if IsLootFrameOpened() and not IsFlying() and not IsMounted() then
        C_MountJournal.Dismiss()
    end
end

local function EvaluateDruidFlightForm()
    if
        GetPreferences().druidCancelTravelForm and UnitClassBase("player") == "DRUID" and
        GetShapeshiftFormID() == 3 and
        IsFlyableArea() and not IsFlying() and not IsSubmerged() and
        not UnitAffectingCombat("player") and
        not C_ChallengeMode.IsChallengeModeActive() and
        not IsInInstance()
    then
        CancelShapeshiftForm()
    end
end

function AutoMountModule:UpdateDruidFlightWatcher()
    if not self._eventFrame then return end

    -- PLAYER_REGEN_* stay registered for poll idle (UpdatePollingState). Druid
    -- cancel-form only toggles the mount-usability watcher.
    if GetPreferences().druidCancelTravelForm and UnitClassBase("player") == "DRUID" then
        self._eventFrame:RegisterEvent("MOUNT_JOURNAL_USABILITY_CHANGED")
        EvaluateDruidFlightForm()
    else
        self._eventFrame:UnregisterEvent("MOUNT_JOURNAL_USABILITY_CHANGED")
    end
end

local TICK_INTERVAL = 0.5

local function ShouldAutoMountPoll()
    local prefs = GetPreferences()
    local anyEnabled = prefs.groundEnabled or prefs.flyingEnabled or prefs.aquaticEnabled
    if not anyEnabled then return false end
    local _, class = UnitClass("player")
    if class == "DRUID" and prefs.druidEnabled then return false end
    return true
end

--- True while Automount must not poll (cannot mount / cannot safely scan auras).
local function IsPollIdle()
    return UnitAffectingCombat("player") or OneWoW.Restriction.ShouldAurasBeSecret()
end

local function StopCombatClearRecheck()
    if AM._combatClearTicker then
        AM._combatClearTicker:Cancel()
        AM._combatClearTicker = nil
    end
end

local function StopPollTicker()
    if AM._ticker then
        AM._ticker:Cancel()
        AM._ticker = nil
    end
end

local function ScheduleCombatClearRecheck()
    if AM._combatClearTicker then return end
    AM._combatClearTicker = C_Timer.NewTicker(0.5, function()
        if not ns.ModuleRegistry:IsEnabled(AM.id) then
            StopCombatClearRecheck()
            return
        end
        if not UnitAffectingCombat("player") then
            StopCombatClearRecheck()
            AM:UpdatePollingState()
        end
    end)
end

function AutoMountModule:UpdatePollingState()
    if not ns.ModuleRegistry:IsEnabled(self.id) then
        StopPollTicker()
        StopCombatClearRecheck()
        return
    end

    if IsPollIdle() then
        if UnitAffectingCombat("player") then
            lastCombatTime = GetTime()
            ScheduleCombatClearRecheck()
        else
            StopCombatClearRecheck()
        end
        StopPollTicker()
        mountFailedReason = nil
        return
    end

    StopCombatClearRecheck()

    if not self._ticker then
        self._ticker = C_Timer.NewTicker(TICK_INTERVAL, function()
            if not ns.ModuleRegistry:IsEnabled(AM.id) then return end
            if IsPollIdle() then
                AM:UpdatePollingState()
                return
            end

            local mountedNow = IsMounted()
            if wasMounted and not mountedNow then
                lastDismountTime = GetTime()
            end
            wasMounted = mountedNow

            if IsCastingNonMountSpell() then lastCastingNonMountTime = GetTime() end
            if IsMounted()              then lastMountedTime         = GetTime() end
            if IsPlayerMoving()         then lastMovingTime          = GetTime() end
            if IsCastingMountSpell()    then lastCastingMountTime    = GetTime() end

            CancelAutoMountingIfNeeded()
            if not mountedNow and ShouldAutoMountPoll() then
                TryMount(false)
            end
        end)
    end
end

-- Forever flight-path ETA. A route already flown uses the duration stored on
-- this module's bucket. Otherwise distance and speed are used when the client
-- provides both. The flight map pin tooltip adds that same figure with
-- GameTooltip:AddLine; it does not build its own tooltip.

local flight
local pendingRoute
local landingEarly = false
local etaFrame
local etaTicker
local etaArm
local flightHooksInstalled
local flightTooltipHooked
local routeBySlot = {}

local ETA_PAD = OneWoW_GUI.Constants.GUI.PADDING
local ETA_GAP = OneWoW_GUI.Constants.SPACING.XS
local ETA_MIN_WIDTH = 140
local ETA_MAX_WIDTH = 320
-- Farther than this from every straight segment means the map world position
-- and UnitPosition are not the same space, so the live remainder is unused.
local ETA_OFF_PATH = 2500

local function FlightEtaWanted()
    return ns.ModuleRegistry:IsEnabled(AM.id)
        and ns.ModuleRegistry:GetToggleValue(AM.id, "flightEta")
end

local function FormatClock(seconds)
    local total = math.floor(seconds + 0.5)
    if total < 0 then total = 0 end
    local minutes = math.floor(total / 60)
    local secs = total % 60
    if minutes >= 60 then
        local hours = math.floor(minutes / 60)
        minutes = minutes % 60
        return string.format("%d:%02d:%02d", hours, minutes, secs)
    end
    return string.format("%d:%02d", minutes, secs)
end

local function EtaText(seconds)
    return string.format(L["AUTOMOUNT_FLIGHT_ETA_LINE"], FormatClock(seconds))
end

local function Dist2D(ax, ay, bx, by)
    local dx = bx - ax
    local dy = by - ay
    return math.sqrt(dx * dx + dy * dy)
end

local function AddPathPoint(points, x, y)
    if not x or not y then return end
    local prev = points[#points]
    if prev and prev.x == x and prev.y == y then return end
    points[#points + 1] = { x = x, y = y }
end

local function PathLength(points)
    if #points < 2 then return nil end
    local total = 0
    for i = 1, #points - 1 do
        total = total + Dist2D(points[i].x, points[i].y, points[i + 1].x, points[i + 1].y)
    end
    if total <= 0 then return nil end
    return total
end

local function RemainingAlongPath(points, px, py)
    if not px or not py then return nil end
    local total = PathLength(points)
    if not total then return nil end
    local bestOff = math.huge
    local bestRemain
    local before = 0
    for i = 1, #points - 1 do
        local ax, ay = points[i].x, points[i].y
        local bx, by = points[i + 1].x, points[i + 1].y
        local dx, dy = bx - ax, by - ay
        local len2 = dx * dx + dy * dy
        local seg = math.sqrt(len2)
        local t = 0
        if len2 > 0 then
            t = ((px - ax) * dx + (py - ay) * dy) / len2
            if t < 0 then
                t = 0
            elseif t > 1 then
                t = 1
            end
        end
        local off = Dist2D(px, py, ax + dx * t, ay + dy * t)
        if off < bestOff then
            bestOff = off
            bestRemain = total - (before + seg * t)
        end
        before = before + seg
    end
    if bestOff > ETA_OFF_PATH then return nil end
    return bestRemain
end

local function SavedRouteSeconds(key)
    local routes = ns.ModuleRegistry:GetModuleBucket("automount").flightRoutes
    if not routes then return nil end
    local saved = routes[key]
    if saved and saved > 0 then return saved end
    return nil
end

local function KnownFlightSpeed(live)
    if live and live > 1 then return live end
    local saved = ns.ModuleRegistry:GetModuleBucket("automount").flightSpeed
    if saved and saved > 1 then return saved end
    return nil
end

local function BuildRoute(slotIndex)
    local mapID = GetTaxiMapID()
    if not mapID then return nil end
    local nodes = C_TaxiMap.GetAllTaxiNodes(mapID)
    local bySlot = {}
    local current
    for _, node in ipairs(nodes) do
        bySlot[node.slotIndex] = node
        if not current and node.state == Enum.FlightPathState.Current then
            current = node
        end
    end
    local dest = bySlot[slotIndex]
    if not dest or not current or dest.nodeID == current.nodeID then return nil end
    if dest.isMapLayerTransition then return nil end

    local points = {}
    local function addSlot(slot)
        local node = bySlot[slot]
        if not node then return end
        local _, world = C_Map.GetWorldPosFromMapPos(mapID, node.position)
        if not world then return end
        local x, y = world:GetXY()
        AddPathPoint(points, x, y)
    end

    local hops = GetNumRoutes(slotIndex)
    if hops and hops > 0 then
        addSlot(TaxiGetNodeSlot(slotIndex, 1, true))
        for i = 1, hops do
            addSlot(TaxiGetNodeSlot(slotIndex, i, false))
        end
    else
        addSlot(current.slotIndex)
        addSlot(slotIndex)
    end

    local key = current.nodeID .. ":" .. dest.nodeID
    return {
        key = key,
        name = dest.name,
        points = points,
        saved = SavedRouteSeconds(key),
    }
end

-- TakeTaxiNode closes the flight map before a post-hook can read it, so the
-- pin hover keeps the route that was built while the map was still open.
local function RouteForSlot(slotIndex)
    local route = BuildRoute(slotIndex)
    if route then
        routeBySlot[slotIndex] = route
        return route
    end
    return routeBySlot[slotIndex]
end

local function EstimateTotalSeconds(route)
    if route.saved then return route.saved end
    local distance = PathLength(route.points)
    local speed = KnownFlightSpeed(nil)
    if not distance or not speed then return nil end
    return distance / speed
end

local function EstimateRemaining(state, px, py, liveSpeed)
    if state.saved then
        return math.max(0, state.saved - (GetTime() - state.started))
    end
    local speed = KnownFlightSpeed(liveSpeed)
    if not speed then return nil end
    local remain = RemainingAlongPath(state.points, px, py)
    if remain then return remain / speed end
    local distance = PathLength(state.points)
    if not distance then return nil end
    return math.max(0, distance / speed - (GetTime() - state.started))
end

local function RelayoutFlightEta(frame)
    local dest = frame.destText
    local eta = frame.etaText
    local destW = dest:GetUnboundedStringWidth()
    local etaShown = eta:GetText()
    local etaW = 0
    if etaShown and etaShown ~= "" then
        etaW = eta:GetUnboundedStringWidth()
    end
    local width = math.max(destW, etaW) + ETA_PAD * 2
    if width < ETA_MIN_WIDTH then width = ETA_MIN_WIDTH end
    if width > ETA_MAX_WIDTH then width = ETA_MAX_WIDTH end
    frame:SetWidth(width)
    local height = ETA_PAD + dest:GetStringHeight() + ETA_PAD
    if etaShown and etaShown ~= "" then
        height = height + ETA_GAP + eta:GetStringHeight()
    end
    frame:SetHeight(height)
end

local function EnsureFlightEtaFrame()
    if etaFrame then return etaFrame end
    local frame = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_QoL_AutoMountFlightEta",
        width = ETA_MIN_WIDTH,
        height = 44,
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
        shadow = true,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_SUBTLE",
    })
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(false)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -80)
    frame:Hide()

    local dest = OneWoW_GUI:CreateFS(frame, 12)
    dest:SetPoint("TOPLEFT", frame, "TOPLEFT", ETA_PAD, -ETA_PAD)
    dest:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -ETA_PAD, -ETA_PAD)
    dest:SetJustifyH("CENTER")
    dest:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(dest, "text", "TEXT_PRIMARY")

    local eta = OneWoW_GUI:CreateFS(frame, 11)
    eta:SetPoint("TOPLEFT", dest, "BOTTOMLEFT", 0, -ETA_GAP)
    eta:SetPoint("TOPRIGHT", dest, "BOTTOMRIGHT", 0, -ETA_GAP)
    eta:SetJustifyH("CENTER")
    eta:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(eta, "text", "TEXT_ACCENT")

    frame.destText = dest
    frame.etaText = eta
    OneWoW_GUI:RegisterFontRoot(frame, function()
        RelayoutFlightEta(frame)
    end)
    etaFrame = frame
    return frame
end

local function StopFlightTimers()
    if etaArm then
        etaArm:Cancel()
        etaArm = nil
    end
    if etaTicker then
        etaTicker:Cancel()
        etaTicker = nil
    end
end

local function HideFlightEta()
    flight = nil
    pendingRoute = nil
    landingEarly = false
    StopFlightTimers()
    if etaFrame then
        etaFrame:Hide()
    end
end

local function RememberFlight(state)
    local bucket = ns.ModuleRegistry:GetModuleBucket("automount")
    if not state.early and state.key then
        local elapsed = GetTime() - state.started
        if elapsed >= 1 then
            if not bucket.flightRoutes then
                bucket.flightRoutes = {}
            end
            bucket.flightRoutes[state.key] = elapsed
        end
    end
    if state.speed and state.speed > 1 then
        bucket.flightSpeed = state.speed
    end
end

local function EndFlight()
    local state = flight
    if not state then return end
    if UnitOnTaxi("player") then return end
    flight = nil
    RememberFlight(state)
    pendingRoute = nil
    landingEarly = false
    StopFlightTimers()
    if etaFrame then
        etaFrame:Hide()
    end
end

local function UpdateFlightEtaFrame()
    if not flight then return end
    if not FlightEtaWanted() then
        HideFlightEta()
        return
    end
    if not UnitOnTaxi("player") then
        EndFlight()
        return
    end
    local speed = GetUnitSpeed("player")
    if speed > 1 then
        flight.speed = speed
    end
    local px, py = UnitPosition("player")
    local seconds = EstimateRemaining(flight, px, py, speed)
    local frame = EnsureFlightEtaFrame()
    frame.destText:SetText(flight.name)
    if seconds then
        frame.etaText:SetText(EtaText(seconds))
    else
        frame.etaText:SetText("")
    end
    RelayoutFlightEta(frame)
    frame:Show()
end

local function BeginFlight()
    if flight or not FlightEtaWanted() then return end
    if not UnitOnTaxi("player") then return end
    if not pendingRoute then return end
    flight = {
        key = pendingRoute.key,
        name = pendingRoute.name,
        points = pendingRoute.points,
        saved = pendingRoute.saved,
        started = GetTime(),
        early = landingEarly,
    }
    StopFlightTimers()
    etaTicker = C_Timer.NewTicker(0.5, UpdateFlightEtaFrame)
    UpdateFlightEtaFrame()
end

local function ArmFlightWatch()
    if flight or etaArm then return end
    local tries = 0
    etaArm = C_Timer.NewTicker(0.1, function()
        tries = tries + 1
        if flight then
            if etaArm then
                etaArm:Cancel()
                etaArm = nil
            end
            return
        end
        if not FlightEtaWanted() then
            HideFlightEta()
            return
        end
        if UnitOnTaxi("player") then
            BeginFlight()
            return
        end
        if tries >= 50 then
            if etaArm then
                etaArm:Cancel()
                etaArm = nil
            end
            pendingRoute = nil
            landingEarly = false
        end
    end)
end

local function CapturePendingRoute(slotIndex)
    if not FlightEtaWanted() then return end
    -- Hover already stored this slot. TakeTaxiNode closes the map first, so
    -- do not ask the client for nodes again unless that cache is empty.
    local route = routeBySlot[slotIndex] or RouteForSlot(slotIndex)
    if not route then return end
    pendingRoute = route
    ArmFlightWatch()
end

local function OnFlightPinEnter(pin)
    if not FlightEtaWanted() then return end
    local data = pin.taxiNodeData
    if not data or data.state ~= Enum.FlightPathState.Reachable then return end
    if data.isMapLayerTransition then return end
    local route = RouteForSlot(data.slotIndex)
    if not route then return end
    local seconds = EstimateTotalSeconds(route)
    if not seconds then return end
    local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
    GameTooltip:AddLine(EtaText(seconds), r, g, b, true)
    GameTooltip:Show()
end

local function HookFlightMapTooltip()
    if flightTooltipHooked then return end
    -- Load-on-demand flight map. The mixin exists once that UI is open.
    ---@diagnostic disable-next-line: undefined-global
    if not FlightMap_FlightPointPinMixin then return end
    flightTooltipHooked = true
    ---@diagnostic disable-next-line: undefined-global
    hooksecurefunc(FlightMap_FlightPointPinMixin, "OnMouseEnter", OnFlightPinEnter)
end

local function InstallFlightHooks()
    if flightHooksInstalled then return end
    flightHooksInstalled = true
    hooksecurefunc("TakeTaxiNode", function(slotIndex)
        CapturePendingRoute(slotIndex)
    end)
    hooksecurefunc("TaxiRequestEarlyLanding", function()
        landingEarly = true
        if flight then
            flight.early = true
        end
    end)
end

function AutoMountModule:OnEnable()
    InitializeMountData()

    if not self._eventFrame then
        self._eventFrame = CreateFrame("Frame", "OneWoW_QoL_AutoMount")
        self._eventFrame:SetScript("OnEvent", function(_, event, ...)
            if event == "UNIT_SPELLCAST_SUCCEEDED" then
                local unit, _, spellID = ...
                if unit == "player" and gatheringSpellSet[spellID] then
                    isGathering = true
                end
            elseif event == "LOOT_CLOSED" then
                if isGathering then
                    isGathering = false
                    local prefs = GetPreferences()
                    if not prefs.gatherDisabled then
                        C_Timer.After(prefs.gatherRemountDelay, function() TryMount(true) end)
                    end
                end
            elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
                local unit, _, spellID = ...
                if unit == "player" and fishingSpellSet[spellID] then
                    lastFishingTime = GetTime()
                end
            elseif event == "MOUNT_JOURNAL_USABILITY_CHANGED" then
                EvaluateDruidFlightForm()
            elseif event == "PLAYER_REGEN_DISABLED" then
                AM:UpdatePollingState()
            elseif event == "PLAYER_REGEN_ENABLED" then
                AM:UpdatePollingState()
                if GetPreferences().druidCancelTravelForm and UnitClassBase("player") == "DRUID" then
                    C_Timer.After(0.2, EvaluateDruidFlightForm)
                end
            elseif event == "TAXIMAP_OPENED" then
                wipe(routeBySlot)
                HookFlightMapTooltip()
            elseif event == "PLAYER_CONTROL_LOST" then
                if UnitOnTaxi("player") then
                    BeginFlight()
                end
            elseif event == "PLAYER_CONTROL_GAINED" then
                if not UnitOnTaxi("player") then
                    EndFlight()
                end
            end
        end)
    end

    self._eventFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    self._eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    self._eventFrame:RegisterEvent("LOOT_CLOSED")
    self._eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    self._eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    self._eventFrame:RegisterEvent("TAXIMAP_OPENED")
    self._eventFrame:RegisterEvent("PLAYER_CONTROL_LOST")
    self._eventFrame:RegisterEvent("PLAYER_CONTROL_GAINED")

    InstallFlightHooks()
    HookFlightMapTooltip()

    OneWoW.Restriction.RegisterStateCallback("automount", function()
        AM:UpdatePollingState()
    end)

    OneWoW_QoL:RegisterEnteringWorldHandler("automount", function()
        lastMapUpdate = GetTime()
        AM:UpdatePollingState()
    end)

    if self._mountStatusLabel then
        self._mountStatusLabel:Show()
    end

    self:UpdateDruidFlightWatcher()
    self:UpdatePollingState()
end

function AutoMountModule:OnDisable()
    HideFlightEta()
    StopPollTicker()
    StopCombatClearRecheck()
    OneWoW.Restriction.UnregisterStateCallback("automount")
    if self._eventFrame then
        self._eventFrame:UnregisterAllEvents()
    end
    OneWoW_QoL:UnregisterEnteringWorldHandler("automount")
    if self._mountStatusLabel then
        self._mountStatusLabel:Hide()
    end
end

function AutoMountModule:OnToggle(toggleId, value)
    if toggleId == "flightEta" and not value then
        HideFlightEta()
    end
end

function AutoMountModule:CreateCustomDetail(detailScrollChild, yOffset, isEnabled, registerRefresh, rightStatusBar)

    if rightStatusBar then
        if not AM._mountStatusLabel then
            local statusBtn = CreateFrame("Button", nil, rightStatusBar)
            statusBtn:SetHeight(25)
            statusBtn:SetPoint("RIGHT", rightStatusBar, "RIGHT", -10, 0)

            local statusText = statusBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            statusText:SetPoint("RIGHT", statusBtn, "RIGHT", 0, 0)
            statusText:SetText(L["AUTOMOUNT_STATUS_LABEL"])
            statusText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
            statusBtn:SetWidth(statusText:GetStringWidth() + 4)

            statusBtn:SetScript("OnEnter", function(myself)
                statusText:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(L["AUTOMOUNT_STATUS_LABEL"], 1, 1, 1)
                if not ns.ModuleRegistry:IsEnabled(AM.id) then
                    GameTooltip:AddLine(L["AUTOMOUNT_STATUS_DISABLED"], 0.6, 0.6, 0.6, true)
                elseif IsPollIdle() then
                    -- Idle poll: no CanMount / aura scan. Show the hard stop only.
                    if UnitAffectingCombat("player") then
                        GameTooltip:AddLine(L["AUTOMOUNT_STATUS_IN_COMBAT"], 1, 0.5, 0.5)
                    end
                    if OneWoW.Restriction.ShouldAurasBeSecret() then
                        GameTooltip:AddLine(L["AUTOMOUNT_STATUS_AURAS_RESTRICTED"], 1, 0.5, 0.5)
                    end
                else
                    if IsMounted() then
                        GameTooltip:AddLine(L["AUTOMOUNT_STATUS_MOUNTED"], 0.5, 1, 0.5)
                    else
                        -- Refresh reasons on hover when the live ticker is not assembling
                        -- them (Druid mode / categories off suppress TryMount).
                        if not ShouldAutoMountPoll() or not mountFailedReason then
                            CanMount()
                        end
                        if mountFailedReason then
                            local reasons = { strsplit("|", mountFailedReason) }
                            for _, reason in ipairs(reasons) do
                                GameTooltip:AddLine(reason, 1, 0.5, 0.5)
                            end
                        else
                            GameTooltip:AddLine(L["AUTOMOUNT_STATUS_READY"], 0.5, 1, 0.5)
                        end
                    end
                end
                GameTooltip:Show()
            end)
            statusBtn:SetScript("OnLeave", function()
                statusText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                GameTooltip:Hide()
            end)

            AM._mountStatusLabel = statusBtn
        end
        AM._mountStatusLabel:SetParent(rightStatusBar)
        AM._mountStatusLabel:ClearAllPoints()
        AM._mountStatusLabel:SetPoint("RIGHT", rightStatusBar, "RIGHT", -10, 0)
        AM._mountStatusLabel:Show()
    end

    local cardsHost = CreateFrame("Frame", nil, detailScrollChild)
    cardsHost:SetPoint("TOPLEFT", detailScrollChild, "TOPLEFT", 0, yOffset)
    cardsHost:SetPoint("TOPRIGHT", detailScrollChild, "TOPRIGHT", 0, yOffset)

    local stack = OneWoW_GUI:CreateCardStack(cardsHost, {
        getCollapsed = function(key) return collapsedCards[key] end,
        setCollapsed = function(key, collapsed) collapsedCards[key] = collapsed end,
    })

    local function applyHostHeight()
        local h = math.max(1, cardsHost:GetHeight())
        if detailScrollChild.UpdateDetailHeight then
            detailScrollChild:SetHeight(h)
            detailScrollChild.UpdateDetailHeight()
        else
            detailScrollChild:SetHeight(math.abs(yOffset) + h + 20)
            if detailScrollChild.updateThumb then
                detailScrollChild.updateThumb()
            end
        end
    end
    stack.OnRelayout = applyHostHeight

    -- Refresh callbacks rebuilt when card contents reflow.
    local detailRefreshers = {}

    if registerRefresh then
        registerRefresh(function()
            for _, fn in ipairs(detailRefreshers) do
                fn()
            end
        end)
    end

    local mountTypes = {
        { key = "ground",  label = L["AUTOMOUNT_GROUND_LABEL"]  },
        { key = "flying",  label = L["AUTOMOUNT_FLYING_LABEL"]  },
        { key = "aquatic", label = L["AUTOMOUNT_AQUATIC_LABEL"] },
    }

    stack:AddCard("automount:prefs", L["AUTOMOUNT_MOUNT_PREFS"], function(content, contentWidth)
        -- Cleared here so ReflowContents rebuilds replace stale callbacks (cards build in order).
        wipe(detailRefreshers)
        local rowY = 0
        for _, mountInfo in ipairs(mountTypes) do
            local capturedKey   = mountInfo.key
            local catEnabledKey = capturedKey .. "Enabled"
            local UpdateRow
            local mountBtnRef   = {}
            local rowRefresh

            local prefs = GetPreferences()
            rowY, rowRefresh, _ = OneWoW_GUI:CreateToggleRow(content, {
                yOffset = rowY,
                contentWidth = contentWidth,
                label = mountInfo.label,
                createContent = function(container)
                    local mountBtn = OneWoW_GUI:CreateChromeButton(container, {
                        width = 220,
                        height = 30,
                        backdrop = BACKDROP_INNER_NO_INSETS,
                        clicks = { "LeftButtonUp" },
                    })
                    mountBtn:SetPoint("TOPLEFT", container, "TOPLEFT", 0, 0)
                    mountBtn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
                    mountBtn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

                    mountBtn.mountIcon = mountBtn:CreateTexture(nil, "ARTWORK")
                    mountBtn.mountIcon:SetSize(22, 22)
                    mountBtn.mountIcon:SetPoint("LEFT", mountBtn, "LEFT", 4, 0)

                    mountBtn.mountText = mountBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
                    mountBtn.mountText:SetPoint("LEFT", mountBtn.mountIcon, "RIGHT", 6, 0)
                    mountBtn.mountText:SetPoint("RIGHT", mountBtn, "RIGHT", -6, 0)
                    mountBtn.mountText:SetJustifyH("LEFT")

                    mountBtn:SetScript("OnEnter", function(btn)
                        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_HOVER"))
                        btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER_HOVER"))
                        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
                        GameTooltip:SetText(L["AUTOMOUNT_SELECT_TOOLTIP"])
                        GameTooltip:AddLine(L["AUTOMOUNT_SELECT_TOOLTIP_DESC"], 1, 1, 1, true)
                        GameTooltip:Show()
                    end)
                    mountBtn:SetScript("OnLeave", function(btn)
                        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
                        btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
                        GameTooltip:Hide()
                    end)
                    mountBtn:SetScript("OnClick", function()
                        AM:ShowMountPicker(capturedKey, function()
                            local prefs2 = GetPreferences()
                            local sel    = prefs2[capturedKey]
                            if type(sel) ~= "number" then
                                mountBtn.mountIcon:SetTexture("Interface\\Icons\\achievement_guildperk_mountup")
                                mountBtn.mountText:SetText(L["AUTOMOUNT_RANDOM_FAVORITE"])
                            else
                                local name, _, icon = C_MountJournal.GetMountInfoByID(sel)
                                if name then
                                    mountBtn.mountIcon:SetTexture(icon)
                                    mountBtn.mountText:SetText(name)
                                else
                                    mountBtn.mountIcon:SetTexture("Interface\\Icons\\achievement_guildperk_mountup")
                                    mountBtn.mountText:SetText(L["AUTOMOUNT_RANDOM_FAVORITE"])
                                    SavePreference(capturedKey, "auto")
                                end
                            end
                        end)
                    end)

                    mountBtnRef[1] = mountBtn
                    return mountBtn, 30
                end,
                value = prefs[catEnabledKey],
                isEnabled = isEnabled,
                onValueChange = function(val)
                    SavePreference(catEnabledKey, val)
                    UpdateRow()
                    AM:UpdatePollingState()
                end,
                onLabel = L["AUTOMOUNT_CAT_ON"],
                offLabel = L["AUTOMOUNT_CAT_OFF"],
            })

            UpdateRow = function()
                local isEnabledNow = ns.ModuleRegistry:IsEnabled(AM.id)
                local prefs2       = GetPreferences()
                local catEnabled   = prefs2[catEnabledKey]
                local active       = isEnabledNow and catEnabled

                rowRefresh(isEnabledNow, catEnabled)

                local mountBtn = mountBtnRef[1]
                if mountBtn then
                    local sel = prefs2[capturedKey]
                    if type(sel) ~= "number" then
                        mountBtn.mountIcon:SetTexture("Interface\\Icons\\achievement_guildperk_mountup")
                        mountBtn.mountText:SetText(L["AUTOMOUNT_RANDOM_FAVORITE"])
                    else
                        local name, _, icon = C_MountJournal.GetMountInfoByID(sel)
                        if name then
                            mountBtn.mountIcon:SetTexture(icon)
                            mountBtn.mountText:SetText(name)
                        else
                            mountBtn.mountIcon:SetTexture("Interface\\Icons\\achievement_guildperk_mountup")
                            mountBtn.mountText:SetText(L["AUTOMOUNT_RANDOM_FAVORITE"])
                            SavePreference(capturedKey, "auto")
                        end
                    end
                    if active then
                        mountBtn:EnableMouse(true)
                        mountBtn.mountText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                    else
                        mountBtn:EnableMouse(false)
                        mountBtn.mountText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                    end
                end
            end

            tinsert(detailRefreshers, UpdateRow)
            UpdateRow()
        end
        return math.max(1, math.abs(rowY))
    end)

    stack:AddCard("automount:timing", L["AUTOMOUNT_TIMING_SECTION"], function(content, contentWidth)
        local cy = 0
        local timingPrefs = GetPreferences()
        local timingSliders = {}
        local UpdateTimingSliders

        local sliderDefs = {
            { key = "dismountDelay",      disableKey = "dismountDisabled", label = L["AUTOMOUNT_DISMOUNT_DELAY"],  desc = L["AUTOMOUNT_DISMOUNT_DELAY_DESC"],  minVal = 0,   maxVal = 30, step = 0.5 },
            { key = "fishingDelay",       disableKey = "fishingDisabled",  label = L["AUTOMOUNT_FISHING_DELAY"],   desc = L["AUTOMOUNT_FISHING_DELAY_DESC"],   minVal = 0,   maxVal = 30, step = 0.5 },
            { key = "gatherRemountDelay", disableKey = "gatherDisabled", label = L["AUTOMOUNT_GATHER_DELAY"], desc = L["AUTOMOUNT_GATHER_DELAY_DESC"], minVal = 0, maxVal = 30, step = 0.5 },
        }

        local wrapW = tonumber(contentWidth) or 0
        if wrapW < 1 then
            wrapW = content:GetWidth() or 0
        end

        for _, def in ipairs(sliderDefs) do
            local sliderLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            sliderLabel:SetPoint("TOPLEFT", content, "TOPLEFT", 0, cy)
            sliderLabel:SetText(def.label)
            sliderLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            cy = cy - sliderLabel:GetStringHeight() - 2

            local sliderDesc = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            sliderDesc:SetPoint("TOPLEFT", content, "TOPLEFT", 0, cy)
            sliderDesc:SetJustifyH("LEFT")
            sliderDesc:SetWordWrap(true)
            if wrapW >= 1 then
                sliderDesc:SetWidth(wrapW)
            else
                sliderDesc:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, cy)
            end
            sliderDesc:SetText(def.desc)
            sliderDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            cy = cy - sliderDesc:GetStringHeight() - 6

            local sliderContainer = OneWoW_GUI:CreateSlider(content, {
                minVal = def.minVal,
                maxVal = def.maxVal,
                step = def.step,
                currentVal = timingPrefs[def.key],
                onChange = function(val) SavePreference(def.key, val) end,
                width = 200,
                fmt = "%.1fs",
            })
            sliderContainer:SetPoint("TOPLEFT", content, "TOPLEFT", 0, cy)

            local disableCheck = nil
            if def.disableKey then
                local capturedDisableKey = def.disableKey
                disableCheck = OneWoW_GUI:CreateCheckbox(content, {
                    label = DISABLE,
                    checked = timingPrefs[def.disableKey] == true,
                    onClick = function(myself)
                        SavePreference(capturedDisableKey, myself:GetChecked())
                        UpdateTimingSliders()
                    end,
                })
                disableCheck:SetPoint("LEFT", sliderContainer, "RIGHT", 8, 10)
                disableCheck.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            end

            cy = cy - 36 - 8

            tinsert(timingSliders, { container = sliderContainer, label = sliderLabel, desc = sliderDesc, disableCheck = disableCheck, disableKey = def.disableKey })
        end

        UpdateTimingSliders = function()
            local active = ns.ModuleRegistry:IsEnabled(AM.id)
            local currentPrefs = GetPreferences()
            for _, s in ipairs(timingSliders) do
                local sliderChild = select(1, s.container:GetChildren())
                local disabled = s.disableKey and currentPrefs[s.disableKey]
                local sliderActive = active and not disabled
                if sliderChild then sliderChild:EnableMouse(sliderActive) end
                if s.disableCheck then s.disableCheck:EnableMouse(active) end
                if active then
                    if disabled then
                        s.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                        s.desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                        s.container:SetAlpha(0.5)
                    else
                        s.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                        s.desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                        s.container:SetAlpha(1.0)
                    end
                else
                    s.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                    s.desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                    s.container:SetAlpha(0.5)
                end
            end
        end

        tinsert(detailRefreshers, UpdateTimingSliders)
        UpdateTimingSliders()

        return math.max(1, math.abs(cy))
    end)

    stack:AddCard("automount:druid", L["AUTOMOUNT_DRUID_SECTION"], function(content, contentWidth)
        local rowY = 0
        local druidPrefs = GetPreferences()
        local druidRowRefresh
        local UpdateDruidRow
        rowY, druidRowRefresh, _ = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = rowY,
            contentWidth = contentWidth,
            label = L["AUTOMOUNT_DRUID_MODE_LABEL"],
            description = L["AUTOMOUNT_DRUID_MODE_DESC"],
            value = druidPrefs.druidEnabled,
            isEnabled = isEnabled,
            onValueChange = function(val)
                SavePreference("druidEnabled", val)
                UpdateDruidRow()
                AM:UpdatePollingState()
            end,
            onLabel = L["AUTOMOUNT_CAT_ON"],
            offLabel = L["AUTOMOUNT_CAT_OFF"],
        })

        UpdateDruidRow = function()
            local isEnabledNow = ns.ModuleRegistry:IsEnabled(AM.id)
            local prefs        = GetPreferences()
            local druidEnabled = prefs.druidEnabled
            druidRowRefresh(isEnabledNow, druidEnabled)
        end

        tinsert(detailRefreshers, UpdateDruidRow)
        UpdateDruidRow()

        local cancelPrefs = GetPreferences()
        local cancelRowRefresh
        local UpdateCancelRow
        rowY, cancelRowRefresh, _ = OneWoW_GUI:CreateToggleRow(content, {
            yOffset = rowY,
            contentWidth = contentWidth,
            label = L["AUTOMOUNT_DRUID_CANCEL_LABEL"],
            description = L["AUTOMOUNT_DRUID_CANCEL_DESC"],
            value = cancelPrefs.druidCancelTravelForm,
            isEnabled = isEnabled,
            onValueChange = function(val)
                SavePreference("druidCancelTravelForm", val)
                UpdateCancelRow()
                AM:UpdateDruidFlightWatcher()
            end,
            onLabel = L["AUTOMOUNT_CAT_ON"],
            offLabel = L["AUTOMOUNT_CAT_OFF"],
        })

        UpdateCancelRow = function()
            local isEnabledNow = ns.ModuleRegistry:IsEnabled(AM.id)
            local prefs        = GetPreferences()
            local cancelEnabled = prefs.druidCancelTravelForm
            cancelRowRefresh(isEnabledNow, cancelEnabled)
        end

        tinsert(detailRefreshers, UpdateCancelRow)
        UpdateCancelRow()

        return math.max(1, math.abs(rowY))
    end)

    stack:Finish()
    applyHostHeight()

    return yOffset - cardsHost:GetHeight()
end

function AutoMountModule:ShowMountPicker(mountType, onSelect)

    local matchingMounts = {}
    local otherMounts    = {}

    for _, mountId in pairs(C_MountJournal.GetMountIDs()) do
        local name, _, icon, _, _, _, _, isFactionSpecific, faction, _, isCollected = C_MountJournal.GetMountInfoByID(mountId)

        if isCollected then
            local rightFaction = true
            if isFactionSpecific then
                local englishFaction = UnitFactionGroup("player")
                rightFaction = (englishFaction == "Alliance" and faction == 1)
                           or  (englishFaction == "Horde"    and faction == 0)
            end
            if rightFaction then
                local mountCategory = GetMountCategory(mountId)
                local mountData = { name = name, icon = icon, mountId = mountId, category = mountCategory }
                if mountCategory == mountType then
                    tinsert(matchingMounts, mountData)
                else
                    tinsert(otherMounts, mountData)
                end
            end
        end
    end

    sort(matchingMounts, function(a, b) return a.name < b.name end)
    sort(otherMounts,    function(a, b) return a.name < b.name end)

    local popup = AM._mountPickerFrame
    local isNew = not popup

    if isNew then
        local result = OneWoW_GUI:CreateDialog({
            name = "OneWoW_QoL_MountPickerPopup",
            title = "",
            width = 350,
            height = 450,
            onClose = function(frame) frame:Hide() end,
        })
        popup = result.frame
        popup._titleBar = result.titleBar
        local popupContent = result.contentFrame

        popup._searchBox = OneWoW_GUI:CreateEditBox(popupContent, { width = 220, height = 24, placeholderText = L["SEARCH"], maxLetters = 50 })
        popup._searchBox:SetPoint("TOPLEFT",  popupContent, "TOPLEFT",  15, -10)
        popup._searchBox:SetPoint("TOPRIGHT", popupContent, "TOPRIGHT", -15, -10)

        local scrollBarWidth = 10
        local contentWidth   = 350 - 24 - scrollBarWidth
        popup._contentWidth  = contentWidth

        local listContainer = CreateFrame("Frame", nil, popupContent)
        listContainer:SetPoint("TOPLEFT",     popupContent, "TOPLEFT",     12, -40)
        listContainer:SetPoint("BOTTOMRIGHT", popupContent, "BOTTOMRIGHT", -12, 48)

        popup._scrollFrame = CreateFrame("ScrollFrame", nil, listContainer)
        popup._scrollFrame:SetPoint("TOPLEFT",     listContainer, "TOPLEFT",     0, 0)
        popup._scrollFrame:SetPoint("BOTTOMRIGHT", listContainer, "BOTTOMRIGHT", -scrollBarWidth, 0)
        popup._scrollFrame:EnableMouseWheel(true)

        local scrollTrack = OneWoW_GUI:CreateFrame(listContainer, {
            width = 8,
            backdrop = BACKDROP_SIMPLE,
            bgColor = "BG_TERTIARY",
            shadow = false,
        })
        scrollTrack:SetPoint("TOPRIGHT",    listContainer, "TOPRIGHT",    -2, 0)
        scrollTrack:SetPoint("BOTTOMRIGHT", listContainer, "BOTTOMRIGHT", -2, 0)
        scrollTrack:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_TERTIARY"))

        local scrollThumb = OneWoW_GUI:CreateFrame(scrollTrack, {
            width = 6,
            height = 30,
            backdrop = BACKDROP_SIMPLE,
            bgColor = "ACCENT_PRIMARY",
            shadow = false,
        })
        scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, 0)
        scrollThumb:SetBackdropColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))

        popup._scrollChild = CreateFrame("Frame", nil, popup._scrollFrame)
        popup._scrollChild:SetWidth(contentWidth)
        popup._scrollChild:SetHeight(1)
        popup._scrollFrame:SetScrollChild(popup._scrollChild)

        local function UpdateScrollThumb()
            local scrollRange = popup._scrollFrame:GetVerticalScrollRange()
            local scroll      = popup._scrollFrame:GetVerticalScroll()
            local frameH      = popup._scrollFrame:GetHeight()
            local contentH    = popup._scrollChild:GetHeight()
            if scrollRange <= 0 or contentH <= 0 then
                scrollThumb:SetHeight(scrollTrack:GetHeight())
                scrollThumb:ClearAllPoints()
                scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, 0)
                return
            end
            local trackH    = scrollTrack:GetHeight()
            local thumbH    = math.max(20, (frameH / contentH) * trackH)
            scrollThumb:SetHeight(thumbH)
            local maxOffset = trackH - thumbH
            local pct       = scroll / scrollRange
            scrollThumb:ClearAllPoints()
            scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, -(pct * maxOffset))
        end
        popup._updateScrollThumb = UpdateScrollThumb

        popup._scrollFrame:SetScript("OnMouseWheel", function(sf, delta)
            local current   = sf:GetVerticalScroll()
            local maxScroll = sf:GetVerticalScrollRange()
            if delta > 0 then
                sf:SetVerticalScroll(math.max(0, current - 40))
            else
                sf:SetVerticalScroll(math.min(maxScroll, current + 40))
            end
            UpdateScrollThumb()
        end)
        popup._scrollFrame:SetScript("OnVerticalScroll", function() UpdateScrollThumb() end)
        popup._scrollFrame:HookScript("OnSizeChanged",   function() UpdateScrollThumb() end)

        scrollThumb:EnableMouse(true)
        scrollThumb:RegisterForDrag("LeftButton")
        scrollThumb:SetScript("OnDragStart", function(thumb)
            thumb.dragging        = true
            thumb.dragStartY      = select(2, GetCursorPosition()) / thumb:GetEffectiveScale()
            thumb.dragStartScroll = popup._scrollFrame:GetVerticalScroll()
        end)
        scrollThumb:SetScript("OnDragStop", function(thumb)
            thumb.dragging = false
        end)
        scrollThumb:SetScript("OnUpdate", function(thumb)
            if not thumb.dragging then return end
            local curY      = select(2, GetCursorPosition()) / thumb:GetEffectiveScale()
            local delta     = thumb.dragStartY - curY
            local trackH    = scrollTrack:GetHeight()
            local thumbH    = thumb:GetHeight()
            local maxOffset = trackH - thumbH
            if maxOffset <= 0 then return end
            local scrollRange = popup._scrollFrame:GetVerticalScrollRange()
            local newScroll   = thumb.dragStartScroll + (delta / maxOffset) * scrollRange
            popup._scrollFrame:SetVerticalScroll(math.max(0, math.min(scrollRange, newScroll)))
            UpdateScrollThumb()
        end)

        local btnDiv = popupContent:CreateTexture(nil, "ARTWORK")
        btnDiv:SetHeight(1)
        btnDiv:SetPoint("BOTTOMLEFT",  popupContent, "BOTTOMLEFT",  1, 42)
        btnDiv:SetPoint("BOTTOMRIGHT", popupContent, "BOTTOMRIGHT", -1, 42)
        btnDiv:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

        local closeBtn = OneWoW_GUI:CreateFitTextButton(popupContent, { text = CLOSE, height = 32 })
        closeBtn:SetPoint("BOTTOM", popupContent, "BOTTOM", 0, 6)
        closeBtn:SetScript("OnClick", function() popup:Hide() end)

        popup._mountButtons = {}
        AM._mountPickerFrame = popup
    end

    popup._titleBar._titleText:SetText(string.format(L["AUTOMOUNT_SELECT_TITLE"], mountType:gsub("^%l", string.upper)))
    popup._scrollFrame:SetVerticalScroll(0)

    local mountButtons = popup._mountButtons
    local scrollChild  = popup._scrollChild
    local contentWidth = popup._contentWidth
    local rowWidth     = contentWidth - 10

    local function CreateMountRow(mountData, isAuto)
        local btn = OneWoW_GUI:CreateChromeButton(scrollChild, {
            width = rowWidth,
            height = 30,
            backdrop = BACKDROP_INNER_NO_INSETS,
            clicks = { "LeftButtonUp" },
        })
        btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
        btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

        local rowIcon = btn:CreateTexture(nil, "ARTWORK")
        rowIcon:SetSize(22, 22)
        rowIcon:SetPoint("LEFT", btn, "LEFT", 4, 0)
        rowIcon:SetTexture(mountData.icon)

        local rowText = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        rowText:SetPoint("LEFT", rowIcon, "RIGHT", 6, 0)
        rowText:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
        rowText:SetJustifyH("LEFT")
        rowText:SetText(mountData.name)
        rowText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

        btn:SetScript("OnEnter", function(b)
            b:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_HOVER"))
            b:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER_HOVER"))
        end)
        btn:SetScript("OnLeave", function(b)
            b:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
            b:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
        end)
        btn:SetScript("OnClick", function()
            if isAuto then
                SavePreference(mountType, "auto")
            else
                SavePreference(mountType, mountData.mountId)
            end
            if onSelect then onSelect() end
            popup:Hide()
        end)

        return btn
    end

    local function UpdateMountList(searchText)
        for _, btn in ipairs(mountButtons) do
            btn:Hide()
            btn:SetParent(nil)
        end
        wipe(mountButtons)

        local listY  = -5
        searchText   = searchText and searchText:lower() or ""

        local autoBtn = CreateMountRow({
            name = L["AUTOMOUNT_RANDOM_FAVORITE"],
            icon = "Interface\\Icons\\achievement_guildperk_mountup",
        }, true)
        autoBtn:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 5, listY)
        autoBtn:Show()
        tinsert(mountButtons, autoBtn)
        listY = listY - 34

        local function AddIfMatches(mountData)
            if searchText == "" or mountData.name:lower():find(searchText, 1, true) then
                local btn = CreateMountRow(mountData, false)
                btn:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 5, listY)
                btn:Show()
                tinsert(mountButtons, btn)
                listY = listY - 34
            end
        end

        for _, mountData in ipairs(matchingMounts) do AddIfMatches(mountData) end
        for _, mountData in ipairs(otherMounts)    do AddIfMatches(mountData) end

        scrollChild:SetHeight(math.abs(listY) + 10)
        C_Timer.After(0.05, popup._updateScrollThumb)
    end

    popup._searchBox:SetScript("OnTextChanged", function(eb)
        local text = eb:GetText()
        if text == popup._searchBox.placeholderText then text = "" end
        UpdateMountList(text)
    end)

    UpdateMountList("")
    popup:Show()
    popup:Raise()
end
