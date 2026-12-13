local _, ns = ...
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local GUI = OneWoW_GUI.Constants.GUI
local ARRIVED_YARDS = 3
local SAMPLE_YARDS = 100

local holder
local arrowFrame
local arrow
local distanceFS
local distanceWash
local eventFrame
local arrived = false
local arrowKey

local DISTANCE_WASH = {
    padX = 4,
    padY = 2,
    justifyH = "CENTER",
}

local function RefitDistanceWash(wash, shown)
    wash:Refit({
        padX = DISTANCE_WASH.padX,
        padY = DISTANCE_WASH.padY,
        justifyH = DISTANCE_WASH.justifyH,
        shown = shown,
    })
end

local function GuideOn()
    return ns.ModuleRegistry:IsEnabled("wayguide")
        and ns.ModuleRegistry:GetToggleValue("wayguide", "guide")
end

local function TrackingQuestOrWaypoint()
    local questID = C_SuperTrack.GetSuperTrackedQuestID()
    if questID and questID > 0 then return true end
    return C_SuperTrack.IsSuperTrackingUserWaypoint()
end

local function CenterOnUIParent(region)
    local x, y = region:GetCenter()
    if not x or not y then return nil end
    local scale = region:GetEffectiveScale()
    local parentScale = UIParent:GetEffectiveScale()
    if not parentScale or parentScale == 0 then return nil end
    return x * scale / parentScale, y * scale / parentScale
end

local function HideMarker()
    if arrowFrame then
        arrowFrame:Hide()
    end
end

local function EnsureMarker()
    if holder then return end
    holder = OneWoW_GUI:CreateLayoutFrame(UIParent, {
        name = "OneWoW_QoL_Wayguide",
    })
    holder:SetAllPoints(UIParent)
    holder:EnableMouse(false)
    holder:SetFrameStrata("MEDIUM")

    arrowFrame = CreateFrame("Frame", nil, holder)
    arrowFrame:EnableMouse(false)
    arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    arrow:SetAllPoints()
    arrow:SetTexture("Interface\\Minimap\\MinimapArrow")
    OneWoW_GUI:BindThemeColor(arrow, "vertex", "ACCENT_PRIMARY")
    arrowKey = "ACCENT_PRIMARY"

    distanceFS = OneWoW_GUI:CreateFS(arrowFrame, 12, "OVERLAY")
    distanceFS:SetPoint("TOP", arrowFrame, "BOTTOM", 0, -2)
    OneWoW_GUI:BindThemeColor(distanceFS, "text", "TEXT_PRIMARY")
    distanceWash = OneWoW_GUI:CreateTextWash(distanceFS, {
        parent = arrowFrame,
        padX = DISTANCE_WASH.padX,
        padY = DISTANCE_WASH.padY,
        justifyH = DISTANCE_WASH.justifyH,
        shown = false,
    })
    OneWoW_GUI:RegisterFontRoot(holder, function()
        RefitDistanceWash(distanceWash, arrowFrame:IsShown())
    end)

    holder:SetScript("OnUpdate", function()
        M:UpdateGuide()
    end)
    arrowFrame:Hide()
end

function M:UpdateGuide()
    if not GuideOn() then
        HideMarker()
        return
    end
    if arrived or not TrackingQuestOrWaypoint() then
        HideMarker()
        return
    end
    local state = C_Navigation.GetTargetState()
    if state == Enum.NavigationState.Invalid or state == Enum.NavigationState.Disabled then
        HideMarker()
        return
    end
    local nav = C_Navigation.GetFrame()
    local dist = C_Navigation.GetDistance()
    if not nav or type(dist) ~= "number" or dist < ARRIVED_YARDS then
        HideMarker()
        return
    end
    local x, y = CenterOnUIParent(nav)
    if not x or not y then
        HideMarker()
        return
    end

    local clamped = C_Navigation.WasClampedToScreen()
    local size = clamped and GUI.SELECTABLE_CARD_ICON_SIZE or GUI.CHECKBOX_SIZE
    local key = clamped and "ACCENT_HIGHLIGHT" or "ACCENT_PRIMARY"
    if key ~= arrowKey then
        arrowKey = key
        OneWoW_GUI:BindThemeColor(arrow, "vertex", key)
    end
    arrowFrame:SetSize(size, size)
    arrowFrame:ClearAllPoints()
    arrowFrame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)

    local px, py = UIParent:GetCenter()
    if px and py then
        local dx, dy = x - px, y - py
        if dx ~= 0 or dy ~= 0 then
            arrow:SetRotation(-math.atan2(dx, dy))
        end
    end
    distanceFS:SetText(string.format(L["WAYGUIDE_DISTANCE"], math.floor(dist + 0.5)))
    arrowFrame:Show()
    RefitDistanceWash(distanceWash, true)
end

--- Arrow and sample distance for the UI Test row. Navigation still drives the live marker.
---@param parent Frame
---@return Frame readout
function M:CreateReadoutSample(parent)
    local size = GUI.SELECTABLE_CARD_ICON_SIZE
    local frame = OneWoW_GUI:CreateLayoutFrame(parent)
    frame:EnableMouse(false)
    local tex = frame:CreateTexture(nil, "OVERLAY")
    tex:SetTexture("Interface\\Minimap\\MinimapArrow")
    tex:SetSize(size, size)
    tex:SetPoint("TOP", frame, "TOP", 0, 0)
    OneWoW_GUI:BindThemeColor(tex, "vertex", "ACCENT_PRIMARY")
    local fs = OneWoW_GUI:CreateFS(frame, 12, "OVERLAY")
    fs:SetPoint("TOP", tex, "BOTTOM", 0, -2)
    fs:SetText(string.format(L["WAYGUIDE_DISTANCE"], SAMPLE_YARDS))
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    OneWoW_GUI:CreateTextWash(fs, {
        parent = frame,
        padX = DISTANCE_WASH.padX,
        padY = DISTANCE_WASH.padY,
        justifyH = DISTANCE_WASH.justifyH,
        shown = true,
    })
    local textH = fs:GetStringHeight()
    if not textH or textH < 1 then
        textH = 12
    end
    local textW = fs:GetStringWidth()
    if not textW or textW < 1 then
        textW = size
    end
    frame:SetSize(math.max(size, textW + DISTANCE_WASH.padX * 2), size + 2 + textH + DISTANCE_WASH.padY)
    return frame
end

local function OnEvent(_, event)
    if event == "NAVIGATION_DESTINATION_REACHED" then
        arrived = true
        HideMarker()
        return
    end
    arrived = false
end

function M:OnEnable()
    EnsureMarker()
    if not eventFrame then
        eventFrame = CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", OnEvent)
    end
    eventFrame:RegisterEvent("NAVIGATION_DESTINATION_REACHED")
    eventFrame:RegisterEvent("SUPER_TRACKING_CHANGED")
    eventFrame:RegisterEvent("USER_WAYPOINT_UPDATED")
    if GuideOn() then
        holder:Show()
    else
        holder:Hide()
    end
end

function M:OnDisable()
    arrived = false
    if eventFrame then
        eventFrame:UnregisterAllEvents()
    end
    if holder then
        holder:Hide()
    end
    HideMarker()
end

function M:OnToggle(toggleId, value)
    if toggleId ~= "guide" or not holder then return end
    if value and ns.ModuleRegistry:IsEnabled("wayguide") then
        arrived = false
        holder:Show()
    else
        holder:Hide()
        HideMarker()
    end
end
