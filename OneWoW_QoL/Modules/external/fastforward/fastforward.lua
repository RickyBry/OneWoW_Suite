local _, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local talkingHeadRetail = ns.ModuleRegistry:RunsOn({ "retail" })

local function ShouldSkip()
    if IsModifierKeyDown() then return false end
    if ns.ModuleRegistry:GetToggleValue("fastforward", "instance_only") then
        if not IsInInstance() then return false end
    end
    return true
end

local function StopGameMovieSafe()
    local mf = MovieFrame
    if not mf then return end
    if type(mf.StopMovie) == "function" then
        pcall(mf.StopMovie, mf)
    end
    if mf:IsShown() then
        pcall(mf.Hide, mf)
    end
    if type(CinematicFinished) == "function" then
        pcall(CinematicFinished, Enum.CinematicType.GameMovie)
    end

    pcall(EventRegistry.TriggerEvent, EventRegistry, "Subtitles.OnMovieCinematicStop")
end

local function CancelCinematicSafe()
    if type(CinematicFrame_CancelCinematic) == "function" then
        pcall(CinematicFrame_CancelCinematic)
        return
    end
    local used = false
    if type(StopCinematic) == "function" then
        used = pcall(StopCinematic)
    end
    if not used and type(CanCancelScene) == "function" and CanCancelScene() and type(CancelScene) == "function" then
        used = pcall(CancelScene)
    end
    if not used and type(CanExitVehicle) == "function" and CanExitVehicle() and type(VehicleExit) == "function" then
        used = pcall(VehicleExit)
    end
end

-- TalkingHeadFrame is a bottom-managed frame and the first alert anchor.
-- Hiding that frame pulls it out of the layout and shifts other UI. Leave it
-- shown, and hide only the portrait popup. Edit Mode still shows the frame.
local TALKING_HEAD_POPUP = {
    "MainFrame",
    "NameFrame",
    "TextFrame",
    "BackgroundFrame",
    "PortraitFrame",
}

local talkingHeadActive = false
local talkingHeadHooked = false
local popupSuppressed = false
local savedMouseEnabled

local function TalkingHeadToggle(id)
    return ns.ModuleRegistry:GetToggleValue("fastforward", id)
end

local function TalkingHeadInEditMode(frame)
    return frame.isInEditMode or EditModeManagerFrame:IsEditModeActive()
end

local function RestoreTalkingHeadPopup(frame)
    if not popupSuppressed then return end
    popupSuppressed = false
    for i = 1, #TALKING_HEAD_POPUP do
        local popup = frame[TALKING_HEAD_POPUP[i]]
        popup:Show()
        popup:SetAlpha(1)
    end
    if savedMouseEnabled ~= nil then
        frame:EnableMouse(savedMouseEnabled)
        savedMouseEnabled = nil
    end
end

local function SuppressTalkingHeadPopup(frame)
    if not popupSuppressed then
        savedMouseEnabled = frame:IsMouseEnabled()
    end
    popupSuppressed = true
    -- The parent stays shown and keeps its layout slot. Clicks would land on
    -- an invisible frame, so let them pass through until the portrait returns.
    frame:EnableMouse(false)
    for i = 1, #TALKING_HEAD_POPUP do
        local popup = frame[TALKING_HEAD_POPUP[i]]
        popup:StopAnimating()
        popup:SetAlpha(0)
        popup:Hide()
    end
end

local function SilenceTalkingHead(frame)
    local handle = frame.voHandle
    if not handle then return end
    -- Leave voHandle so the portrait can finish its line and the frame
    -- stays in the layout until the game closes it.
    StopSound(handle)
end

local function ApplyTalkingHeadVisual(frame)
    if not talkingHeadActive or TalkingHeadInEditMode(frame) or not TalkingHeadToggle("hideTalkingHead") then
        RestoreTalkingHeadPopup(frame)
        return
    end
    SuppressTalkingHeadPopup(frame)
end

local function OnTalkingHeadShownState(frame)
    if not talkingHeadActive then return end
    ApplyTalkingHeadVisual(frame)
end

local function OnTalkingHeadPlayCurrent(frame)
    if not talkingHeadActive then return end
    ApplyTalkingHeadVisual(frame)
    if TalkingHeadInEditMode(frame) then return end
    if TalkingHeadToggle("hideTalkingHead") or TalkingHeadToggle("muteTalkingHead") then
        SilenceTalkingHead(frame)
    end
end

local function InstallTalkingHeadHooks()
    if talkingHeadHooked then return end
    talkingHeadHooked = true
    hooksecurefunc(TalkingHeadFrame, "UpdateShownState", OnTalkingHeadShownState)
    hooksecurefunc(TalkingHeadFrame, "PlayCurrent", OnTalkingHeadPlayCurrent)
end

function M:OnEnable()
    if not self._frame then
        self._frame = CreateFrame("Frame", "OneWoW_QoL_FastForward")
        self._frame:SetScript("OnEvent", function(_, event, ...)
            if event == "PLAY_MOVIE" then
                self:PLAY_MOVIE(...)
            elseif event == "CINEMATIC_START" then
                self:CINEMATIC_START(...)
            end
        end)
    end
    self._frame:RegisterEvent("PLAY_MOVIE")
    self._frame:RegisterEvent("CINEMATIC_START")

    if talkingHeadRetail then
        talkingHeadActive = true
        InstallTalkingHeadHooks()
        if TalkingHeadFrame:IsShown() then
            OnTalkingHeadPlayCurrent(TalkingHeadFrame)
        end
    end
end

function M:OnDisable()
    if self._frame then
        self._frame:UnregisterAllEvents()
    end
    talkingHeadActive = false
    if talkingHeadRetail then
        RestoreTalkingHeadPopup(TalkingHeadFrame)
    end
end

function M:OnToggle(toggleId, value)
    if not talkingHeadRetail then return end
    if toggleId ~= "hideTalkingHead" and toggleId ~= "muteTalkingHead" then return end
    local frame = TalkingHeadFrame
    ApplyTalkingHeadVisual(frame)
    if value and frame:IsShown() and not TalkingHeadInEditMode(frame) then
        SilenceTalkingHead(frame)
    end
end

function M:PLAY_MOVIE(movieID)
    if not movieID then return end
    if not ns.ModuleRegistry:GetToggleValue("fastforward", "skip_movies") then return end
    if not ShouldSkip() then return end
    StopGameMovieSafe()
end

function M:CINEMATIC_START(canBeCancelled)
    if not ns.ModuleRegistry:GetToggleValue("fastforward", "skip_cinematics") then return end
    if not ShouldSkip() then return end
    if ns.ModuleRegistry:GetToggleValue("fastforward", "respect_uncancellable") and canBeCancelled == false then
        return
    end
    C_Timer.After(0.01, CancelCinematicSafe)
end
