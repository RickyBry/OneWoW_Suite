-- ============================================================================
-- Companion
-- ============================================================================
-- After a summoned companion disappears, bring a random favorite back a few
-- seconds later when the game removed it: death, loading screen, taxi,
-- vehicle, mount, stealth, or a pet battle.
--
-- Only the summoned -> gone transition can count as a dismiss. A later empty
-- journal update (including a failed resummon) does not. A dismiss sticks
-- until the player summons a companion again.
-- ============================================================================

local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

local RESUMMON_DELAY = 3
local CLASSIFY_DELAY = 0.5
local SUMMON_RETRIES = 1

local EVENTS = {
    "COMPANION_UPDATE",
    "PLAYER_DEAD",
    "PLAYER_ALIVE",
    "PLAYER_UNGHOST",
    "PLAYER_LEAVING_WORLD",
    "PLAYER_CONTROL_LOST",
    "PLAYER_CONTROL_GAINED",
    "PLAYER_MOUNT_DISPLAY_CHANGED",
    "PLAYER_REGEN_ENABLED",
    "UPDATE_STEALTH",
    "PET_BATTLE_OPENING_START",
    "PET_BATTLE_CLOSE",
}

local function CooldownRemaining()
    local start, duration = C_PetJournal.GetSummonBattlePetCooldown()
    if not start or not duration or start <= 0 or duration <= 0 then return 0 end
    local remain = start + duration - GetTime()
    if remain < 0 then return 0 end
    return remain
end

local function InSkippedInstance()
    local _, instanceType = IsInInstance()
    return instanceType == "party"
        or instanceType == "raid"
        or instanceType == "pvp"
        or instanceType == "arena"
end

local function ResummonEnabled()
    return ns.ModuleRegistry:GetToggleValue("companion", "resummon")
end

function M:SummonBlocked()
    if self._zoning or self._controlLost or self._petBattle then return true end
    if OneWoW.Restriction.IsInCombat() then return true end
    if IsMounted() or IsStealthed() then return true end
    if UnitIsDeadOrGhost("player") or UnitOnTaxi("player") or UnitInVehicle("player") then return true end
    if C_PetBattles.IsInBattle() then return true end
    return InSkippedInstance()
end

function M:AbsenceIsGame()
    return self._zoning
        or self._restoreAfterLoad
        or self._controlLost
        or self._died
        or self._petBattle
        or UnitIsDeadOrGhost("player")
        or UnitOnTaxi("player")
        or UnitInVehicle("player")
        or IsMounted()
        or IsStealthed()
        or C_PetBattles.IsInBattle()
end

function M:CancelResummon()
    self._resummonToken = (self._resummonToken or 0) + 1
end

local function Bucket()
    return ns.ModuleRegistry:GetModuleBucket("companion")
end

function M:NoteSummoned()
    self._wasSummoned = true
    self._wantsPet = true
    Bucket().wantsPet = true
    self._restoreAfterLoad = false
    self._died = false
    self._classifyToken = (self._classifyToken or 0) + 1
    self:CancelResummon()
end

function M:ScheduleResummon()
    if not ns.ModuleRegistry:IsEnabled("companion") then return end
    if not ResummonEnabled() then return end
    if not self._wantsPet then return end
    if C_PetJournal.GetSummonedPetGUID() then return end
    self._summonFails = 0
    self._resummonToken = (self._resummonToken or 0) + 1
    local token = self._resummonToken
    C_Timer.After(RESUMMON_DELAY, function()
        if self._resummonToken ~= token then return end
        self:TryResummon(token)
    end)
end

function M:TryResummon(token)
    if self._resummonToken ~= token then return end
    if not ns.ModuleRegistry:IsEnabled("companion") then return end
    if not ResummonEnabled() then return end
    if not self._wantsPet then return end
    if C_PetJournal.GetSummonedPetGUID() then
        self:NoteSummoned()
        return
    end
    if self:SummonBlocked() then return end
    if not C_PetJournal.HasFavoritePets() then return end
    local remain = CooldownRemaining()
    if remain > 0 then
        C_Timer.After(remain, function()
            if self._resummonToken ~= token then return end
            self:TryResummon(token)
        end)
        return
    end
    self._summoning = true
    C_PetJournal.SummonRandomPet(true)
    self._summoning = false
    if C_PetJournal.GetSummonedPetGUID() then
        self._summonFails = 0
        self:NoteSummoned()
        return
    end
    local fails = (self._summonFails or 0) + 1
    self._summonFails = fails
    if fails <= SUMMON_RETRIES then
        C_Timer.After(RESUMMON_DELAY, function()
            if self._resummonToken ~= token then return end
            self:TryResummon(token)
        end)
    end
end

function M:ResolveAbsence()
    if not ns.ModuleRegistry:IsEnabled("companion") then return end
    if C_PetJournal.GetSummonedPetGUID() then
        self:NoteSummoned()
        return
    end
    if self:AbsenceIsGame() then
        self._wantsPet = true
        self:ScheduleResummon()
        return
    end
    self._wantsPet = false
    Bucket().wantsPet = false
    self._restoreAfterLoad = false
    self:CancelResummon()
end

function M:QueueAbsenceResolve()
    self._classifyToken = (self._classifyToken or 0) + 1
    local token = self._classifyToken
    C_Timer.After(CLASSIFY_DELAY, function()
        if self._classifyToken ~= token then return end
        self:ResolveAbsence()
    end)
end

function M:OnCompanionUpdate()
    if C_PetJournal.GetSummonedPetGUID() then
        self:NoteSummoned()
        return
    end
    if self._summoning or not self._wasSummoned then return end
    self._wasSummoned = false
    self:QueueAbsenceResolve()
end

function M:OnEnteringWorld()
    self._zoning = false
    if not ns.ModuleRegistry:IsEnabled("companion") then return end
    if C_PetJournal.GetSummonedPetGUID() then
        self:NoteSummoned()
        return
    end
    self._wasSummoned = false
    if self._wantsPet or self._restoreAfterLoad or Bucket().wantsPet then
        self._wantsPet = true
        Bucket().wantsPet = true
        self:ScheduleResummon()
    end
end

function M:OnEvent(event, unit)
    if event == "COMPANION_UPDATE" then
        self:OnCompanionUpdate()
    elseif event == "PLAYER_LEAVING_WORLD" then
        self._zoning = true
        if self._wantsPet or self._wasSummoned then
            self._wantsPet = true
            self._restoreAfterLoad = true
        end
    elseif event == "PLAYER_CONTROL_LOST" then
        self._controlLost = true
    elseif event == "PLAYER_CONTROL_GAINED" then
        self._controlLost = false
        self:ScheduleResummon()
    elseif event == "PLAYER_DEAD" then
        self._died = true
    elseif event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        -- Keep _died until a companion is actually out again. A fast resurrect
        -- can land before the despawn is classified; clearing it here would
        -- look like the player dismissed the pet.
        if not UnitIsDeadOrGhost("player") and C_PetJournal.GetSummonedPetGUID() then
            self._died = false
        end
        if not C_PetJournal.GetSummonedPetGUID() then
            self._wasSummoned = false
        end
        self:ScheduleResummon()
    elseif event == "UNIT_ENTERED_VEHICLE" then
        if unit == "player" then
            self:ScheduleResummon()
        end
    elseif event == "UNIT_EXITED_VEHICLE" then
        if unit == "player" then
            self:ScheduleResummon()
        end
    elseif event == "PLAYER_MOUNT_DISPLAY_CHANGED"
        or event == "UPDATE_STEALTH"
        or event == "PLAYER_REGEN_ENABLED" then
        self:ScheduleResummon()
    elseif event == "PET_BATTLE_OPENING_START" then
        self._petBattle = true
    elseif event == "PET_BATTLE_CLOSE" then
        self._petBattle = false
        self:ScheduleResummon()
    end
end

function M:OnEnable()
    if not self._frame then
        self._frame = CreateFrame("Frame", "OneWoW_QoL_Companion")
        self._frame:SetScript("OnEvent", function(_, event, ...)
            if not ns.ModuleRegistry:IsEnabled("companion") then return end
            self:OnEvent(event, ...)
        end)
    end
    for _, event in ipairs(EVENTS) do
        self._frame:RegisterEvent(event)
    end
    self._frame:RegisterUnitEvent("UNIT_ENTERED_VEHICLE", "player")
    self._frame:RegisterUnitEvent("UNIT_EXITED_VEHICLE", "player")
    OneWoW_QoL:RegisterEnteringWorldHandler("companion", function()
        self:OnEnteringWorld()
    end)
    if C_PetJournal.GetSummonedPetGUID() then
        self:NoteSummoned()
    elseif Bucket().wantsPet then
        self._wantsPet = true
        self:ScheduleResummon()
    end
end

function M:OnDisable()
    if self._frame then
        self._frame:UnregisterAllEvents()
    end
    OneWoW_QoL:UnregisterEnteringWorldHandler("companion")
    self:CancelResummon()
    self._classifyToken = (self._classifyToken or 0) + 1
    self._wantsPet = false
    self._wasSummoned = false
    self._restoreAfterLoad = false
    self._zoning = false
    self._controlLost = false
    self._petBattle = false
    self._died = false
    self._summoning = false
end

function M:OnToggle(toggleId, value)
    if toggleId ~= "resummon" then return end
    if value then
        self:ScheduleResummon()
    else
        self:CancelResummon()
    end
end
