local _, ns = ...

-- Metadata table lives in module.lua (loaded first); grab it + this module's locale
-- view here. Capture into file-locals at load -- never read Current() at runtime.
local AFKPanelModule, L = ns.ModuleRegistry:Current()
if not AFKPanelModule then return end

local OneWoW = OneWoW
local OneWoW_GUI = OneWoW_GUI
local C_Timer = C_Timer
local CreateFrame = CreateFrame
local math = math

local CAMERA_SPEED = 0.035
local DOCK_PAD = 16
local CARD_GAP = 8
local HERE_H = 120
local MODEL_GAP = 500
local MODEL_INSET = 8
-- Distance 1 fills a gap-sized PlayerModel. Higher values shrink the figure
-- (the old 3.0 was for a 2x-screen widget).
local MODEL_CAM_DISTANCE = 0.9
local MODEL_LEVEL = 1
local CHROME_LEVEL = 10
local COL_MIN = 320
local IDLE_KINDS = { "session", "mounts", "pets", "toys", "tip" }
-- Must match #IDLE_TIP_KEYS in OneWoW StatusCards.
local IDLE_TIP_COUNT = 4

-- Character actions (saved as GetModuleBucket("afkpanel").action). IDs are
-- PlayerModel AnimationList IDs: 0 Stand, 67 EmoteWave, 69 EmoteDance,
-- 96 SitGroundDown, 97 SitGround. A step with a duration hands off to the next
-- step on a cancellable timer; a step without one holds. loop restarts at step 1.
local ACTION_DEFAULT = "default"
local ACTION_STEPS = {
    default = {
        { anim = 67, duration = 2.3 },
        { anim = 0,  duration = 40 },
        { anim = 69, duration = 300 },
        { anim = 0 },
    },
    dance = { { anim = 69 } },
    sit   = { { anim = 96, duration = 1 }, { anim = 97 } },
    stand = { { anim = 0 } },
    wave  = { { anim = 67, duration = 2.3 }, { anim = 0, duration = 40 }, loop = true },
}
local ACTION_ORDER = { "default", "dance", "sit", "stand", "wave" }

local collapsedCards = {}

-- Intentional cinematic palette; not tied to suite theme.
local PALETTE = {
    BAR_DARK_BG     = { 0.05, 0.05, 0.05, 0.95 },
    BAR_GOLD_BORDER = { 0.8, 0.6, 0.2, 1 },
}

local backdrop = {
    bgFile   = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile     = true,
    tileSize = 16,
    edgeSize = 16,
    insets   = {left = 4, right = 4, top = 4, bottom = 4},
}

local ignoreKeys = {
    LALT   = true,
    LSHIFT = true,
    RSHIFT = true,
}

local printKeys = {
    PRINTSCREEN = true,
}

if IsMacClient() then
    printKeys[KEY_PRINTSCREEN_MAC or "PRINT"] = true
end

local function CreateTopBar(parent)
    local topBar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    topBar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    topBar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    topBar:SetHeight(60)
    topBar:SetFrameLevel(CHROME_LEVEL)
    topBar:SetBackdrop(backdrop)
    topBar:SetBackdropColor(unpack(PALETTE.BAR_DARK_BG))
    topBar:SetBackdropBorderColor(unpack(PALETTE.BAR_GOLD_BORDER))

    local topText = OneWoW_GUI:CreateFS(topBar, 18)
    topText:SetPoint("CENTER", topBar, "CENTER", 0, 0)
    topText:SetText(L["AFKPANEL_MODE_TITLE"])
    topText:SetTextColor(unpack(PALETTE.BAR_GOLD_BORDER))

    return topBar
end

function AFKPanelModule:ApplyDockBackground()
    local parent = self._bottomPanel
    if ns.ModuleRegistry:GetToggleValue("afkpanel", "show_dock_bg") then
        parent:SetBackdrop(backdrop)
        parent:SetBackdropColor(unpack(PALETTE.BAR_DARK_BG))
        parent:SetBackdropBorderColor(unpack(PALETTE.BAR_GOLD_BORDER))
    else
        parent:SetBackdrop(nil)
    end
end

local function DockMetrics()
    local inner = UIParent:GetWidth() - 2 * DOCK_PAD
    local minPair = COL_MIN * 2
    if inner < minPair + CARD_GAP then
        local colW = math.max(200, math.floor((inner - CARD_GAP) / 2))
        return colW, inner - 2 * colW
    end
    local gap = MODEL_GAP
    if inner < minPair + gap then
        gap = inner - minPair
    end
    return math.floor((inner - gap) / 2), gap
end

local function ColumnWidth()
    local colW = DockMetrics()
    return colW
end

local function ApplyModelCamera(model)
    model:SetCamDistanceScale(MODEL_CAM_DISTANCE)
    model:SetFacing(6)
end

local function GetAction()
    local action = ns.ModuleRegistry:GetModuleBucket("afkpanel").action
    if ACTION_STEPS[action] then
        return action
    end
    return ACTION_DEFAULT
end

local function ActionLabel(action)
    if action == "dance" then return L["AFKPANEL_ACTION_DANCE"] end
    if action == "sit" then return L["AFKPANEL_ACTION_SIT"] end
    if action == "stand" then return L["AFKPANEL_ACTION_STAND"] end
    if action == "wave" then return L["AFKPANEL_ACTION_WAVE"] end
    return DEFAULT
end

function AFKPanelModule:ApplyCardWidths()
    local w = ColumnWidth()
    local cards = { self._youPanel, self._herePanel, self._infoPanel }
    for i = 1, #cards do
        local panel = cards[i]
        panel:SetWidth(w)
        panel._width = w
    end
end

function AFKPanelModule:PickIdleLine()
    self._idleKind = IDLE_KINDS[math.random(#IDLE_KINDS)]
    if self._idleKind == "tip" then
        self._idleTipIndex = math.random(IDLE_TIP_COUNT)
    else
        self._idleTipIndex = nil
    end
end

function AFKPanelModule:SetupFrames()
    if self._afkFrame then
        return
    end

    local afkFrame = CreateFrame("Frame", "OneWoW_QoL_AFKFrame")
    afkFrame:SetFrameLevel(1)
    afkFrame:SetScale(UIParent:GetEffectiveScale())
    afkFrame:SetAllPoints(UIParent)
    afkFrame:EnableKeyboard(true)
    afkFrame:SetScript("OnKeyDown", function(_, key)
        AFKPanelModule:OnKeyDown(key)
    end)
    afkFrame:SetScript("OnSizeChanged", function()
        AFKPanelModule:OnDisplaySizeChanged()
    end)
    afkFrame:Hide()
    self._afkFrame = afkFrame

    self._topBar = CreateTopBar(afkFrame)

    local bottomPanel = CreateFrame("Frame", nil, afkFrame, "BackdropTemplate")
    bottomPanel:SetFrameLevel(CHROME_LEVEL)
    bottomPanel:SetPoint("BOTTOMLEFT", afkFrame, "BOTTOMLEFT", 0, 0)
    bottomPanel:SetPoint("BOTTOMRIGHT", afkFrame, "BOTTOMRIGHT", 0, 0)
    bottomPanel:SetHeight(HERE_H + 2 * DOCK_PAD)
    self._bottomPanel = bottomPanel
    self:ApplyDockBackground()
    OneWoW_GUI:RegisterFontRoot(bottomPanel)

    -- PlayerModel paints its 3D mesh in the model frame's rectangle. Size it
    -- to the dock's center gap (not 2x the screen) so the character cannot
    -- cover the cards. Clip + a lower frame level keep any overflow behind chrome.
    local modelHolder = CreateFrame("Frame", nil, afkFrame)
    modelHolder:SetFrameLevel(MODEL_LEVEL)
    modelHolder:SetClipsChildren(true)
    modelHolder:EnableMouse(false)
    self._modelHolder = modelHolder

    local model = CreateFrame("PlayerModel", "OneWoW_QoL_AFKPlayerModel", modelHolder)
    model:SetFrameLevel(MODEL_LEVEL)
    model:EnableMouse(false)
    ApplyModelCamera(model)
    self._model = model

    local colW = ColumnWidth()
    self._youPanel = OneWoW.StatusCards:CreateYou(bottomPanel, {
        name = "OneWoWAFKYou",
        width = colW,
        interactive = false,
        mail = true,
        durability = true,
        vault = true,
        cache = true,
        endeavors = true,
        timer = true,
    })
    self._youPanel:SetPoint("BOTTOMLEFT", bottomPanel, "BOTTOMLEFT", DOCK_PAD, DOCK_PAD)

    self._herePanel = OneWoW.StatusCards:CreateHere(bottomPanel, {
        name = "OneWoWAFKHere",
        width = colW,
        interactive = false,
        collections = false,
        zoneNotes = false,
        fixedHeight = HERE_H,
    })
    self._infoPanel = OneWoW.StatusCards:CreateInfo(bottomPanel, {
        name = "OneWoWAFKInfo",
        width = colW,
    })
    self:LayoutDock()
end

function AFKPanelModule:CameraSpin(status)
    if status and ns.ModuleRegistry:GetToggleValue("afkpanel", "camera_spin") then
        MoveViewLeftStart(CAMERA_SPEED)
    else
        MoveViewLeftStop()
    end
end

function AFKPanelModule:LayoutDock()
    local parent = self._bottomPanel
    local youH = self._youPanel:GetHeight()
    local rightH = self._herePanel:GetHeight() + CARD_GAP + self._infoPanel:GetHeight()
    local innerH = math.max(youH, rightH)
    parent:SetHeight(innerH + 2 * DOCK_PAD)

    -- Character keeps its content minimum, then stretches so a taller
    -- Zone+Info stack does not leave an empty band above it in the dock.
    self._youPanel:ClearAllPoints()
    self._youPanel:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", DOCK_PAD, DOCK_PAD)
    self._youPanel:SetPoint("TOPLEFT", parent, "TOPLEFT", DOCK_PAD, -DOCK_PAD)

    self._infoPanel:ClearAllPoints()
    self._infoPanel:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -DOCK_PAD, DOCK_PAD)

    self._herePanel:ClearAllPoints()
    self._herePanel:SetPoint("BOTTOMRIGHT", self._infoPanel, "TOPRIGHT", 0, CARD_GAP)
    self:LayoutModel()
end

function AFKPanelModule:LayoutModel()
    local holder = self._modelHolder
    local model = self._model
    if not holder or not model or not self._topBar or not self._bottomPanel then
        return
    end
    if not self._youPanel or not self._infoPanel then
        return
    end
    holder:ClearAllPoints()
    holder:SetPoint("TOP", self._topBar, "BOTTOM", 0, 0)
    holder:SetPoint("BOTTOM", self._bottomPanel, "TOP", 0, 0)
    holder:SetPoint("LEFT", self._youPanel, "RIGHT", MODEL_INSET, 0)
    holder:SetPoint("RIGHT", self._infoPanel, "LEFT", -MODEL_INSET, 0)
    model:ClearAllPoints()
    model:SetAllPoints(holder)
end

function AFKPanelModule:OnDisplaySizeChanged()
    if self._sizeQueued or not self._infoPanel then
        return
    end
    self._sizeQueued = true
    C_Timer.After(0, function()
        AFKPanelModule._sizeQueued = false
        if not AFKPanelModule._infoPanel then
            return
        end
        if AFKPanelModule.isAFK then
            AFKPanelModule:RefreshCards()
        else
            AFKPanelModule:ApplyCardWidths()
            AFKPanelModule:LayoutDock()
        end
    end)
end

function AFKPanelModule:RefreshCards()
    self:ApplyCardWidths()
    OneWoW.StatusCards:RefreshYou(self._youPanel, OneWoW.StatusCards:CollectYou({
        vault = true,
        cache = true,
        endeavors = true,
        requestEndeavors = true,
    }))
    OneWoW.StatusCards:SetYouTimer(self._youPanel, 0)
    OneWoW.StatusCards:RefreshHere(self._herePanel, OneWoW.StatusCards:CollectHere())
    OneWoW.StatusCards:RefreshInfo(self._infoPanel, OneWoW.StatusCards:CollectInfo({
        idleKind = self._idleKind,
        idleTipIndex = self._idleTipIndex,
    }))
    self:LayoutDock()
end

function AFKPanelModule:SetAFK(status)
    if status then
        self:CameraSpin(true)
        CloseAllWindows()

        if not self._idleKind then
            self:PickIdleLine()
        end

        self._afkFrame:Show()
        OneWoW.UIParent:Hide()
        self:RefreshCards()

        self:StartModel()

        if self._timer then
            self._timer:Cancel()
            self._timer = nil
        end
        self._startTime = GetTime()
        self._timer = C_Timer.NewTicker(1, function()
            OneWoW.StatusCards:SetYouTimer(self._youPanel, GetTime() - self._startTime)
        end)

        self.isAFK = true

    elseif self.isAFK then
        OneWoW.UIParent:Restore()
        self._afkFrame:Hide()

        self:CameraSpin(false)

        self:StopModel()

        if self._timer then
            self._timer:Cancel()
            self._timer = nil
        end

        OneWoW.StatusCards:SetYouTimer(self._youPanel, 0)
        self._idleKind = nil
        self._idleTipIndex = nil
        self.isAFK = false
    end
end

function AFKPanelModule:OnKeyDown(key)
    if ignoreKeys[key] then
        return
    end

    if printKeys[key] then
        Screenshot()
    elseif self.isAFK then
        self:SetAFK(false)
        C_Timer.After(60, function()
            if AFKPanelModule._eventFrame then
                AFKPanelModule:CheckAFK()
            end
        end)
    end
end

function AFKPanelModule:CheckAFK()
    if OneWoW.Restriction.IsInCombat() then
        return
    end
    if CinematicFrame and CinematicFrame:IsShown() then
        return
    end
    if MovieFrame and MovieFrame:IsShown() then
        return
    end
    if UnitCastingInfo("player") then
        return
    end
    C_Timer.After(0, function()
        local _, instanceType = IsInInstance()
        if instanceType == "pvp" or instanceType == "arena" then
            return
        end
        local isPetBattle = C_PetBattles.IsInBattle()
        self:SetAFK(UnitIsAFK("player") and not isPetBattle)
    end)
end

function AFKPanelModule:StopModel()
    if self._animTimer then
        self._animTimer:Cancel()
        self._animTimer = nil
    end
end

function AFKPanelModule:PlayActionStep(steps, index)
    local step = steps[index]
    if not step then
        if not steps.loop then
            return
        end
        index = 1
        step = steps[1]
    end
    self._model:SetAnimation(step.anim)
    if step.duration then
        self._animTimer = C_Timer.NewTimer(step.duration, function()
            AFKPanelModule._animTimer = nil
            AFKPanelModule:PlayActionStep(steps, index + 1)
        end)
    end
end

-- (Re)starts the character from the first step of the saved action, or hides
-- it when show_model is off. Called on AFK start, show_model flips, and action
-- changes while AFK.
function AFKPanelModule:StartModel()
    self:StopModel()
    if not ns.ModuleRegistry:GetToggleValue("afkpanel", "show_model") then
        self._modelHolder:Hide()
        return
    end
    self._modelHolder:Show()
    local model = self._model
    model:SetUnit("player")
    ApplyModelCamera(model)
    self:PlayActionStep(ACTION_STEPS[GetAction()], 1)
end

function AFKPanelModule:SetAction(action)
    ns.ModuleRegistry:GetModuleBucket("afkpanel").action = action
    if self.isAFK then
        self:StartModel()
    end
end

function AFKPanelModule:CreateCustomDetail(parent, yOffset, _, registerRefresh)
    local cardsHost = CreateFrame("Frame", nil, parent)
    cardsHost:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset)
    cardsHost:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, yOffset)

    local stack = OneWoW_GUI:CreateCardStack(cardsHost, {
        getCollapsed = function(key) return collapsedCards[key] end,
        setCollapsed = function(key, collapsed) collapsedCards[key] = collapsed end,
    })

    local function applyHostHeight()
        local h = math.max(1, cardsHost:GetHeight())
        if parent.UpdateDetailHeight then
            parent:SetHeight(h)
            parent.UpdateDetailHeight()
        else
            parent:SetHeight(math.abs(yOffset) + h + 20)
            if parent.updateThumb then
                parent.updateThumb()
            end
        end
    end
    stack.OnRelayout = applyHostHeight

    stack:AddCard("afkpanel:action", L["AFKPANEL_ACTION"], function(content, contentWidth)
        local gap = 8
        local w = tonumber(contentWidth) or 0
        if w < 1 then
            w = content:GetWidth() or 0
        end

        local actionDesc = OneWoW_GUI:CreateFS(content, 11)
        actionDesc:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
        actionDesc:SetJustifyH("LEFT")
        actionDesc:SetWordWrap(true)
        actionDesc:SetSpacing(2)
        if w >= 1 then
            actionDesc:SetWidth(w)
        else
            actionDesc:SetPoint("RIGHT", content, "RIGHT", 0, 0)
        end
        actionDesc:SetText(L["AFKPANEL_ACTION_DESC"])
        actionDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

        local currentAction = GetAction()
        local actionDropdown, actionDropdownText = OneWoW_GUI:CreateDropdown(content, {
            width = 160,
            height = 26,
            text = ActionLabel(currentAction),
        })
        actionDropdown:SetPoint("TOPLEFT", actionDesc, "BOTTOMLEFT", 0, -gap)
        actionDropdown._activeValue = currentAction

        OneWoW_GUI:AttachFilterMenu(actionDropdown, {
            searchable = false,
            menuHeight = 140,
            buildItems = function()
                local items = {}
                for _, action in ipairs(ACTION_ORDER) do
                    items[#items + 1] = { value = action, text = ActionLabel(action) }
                end
                return items
            end,
            onSelect = function(value, text)
                AFKPanelModule:SetAction(value)
                actionDropdown._activeValue = value
                actionDropdownText:SetText(text)
            end,
            getActiveValue = function()
                return GetAction()
            end,
        })

        -- Also called from OnToggle so flipping show_model updates the open panel.
        AFKPanelModule._actionRefresh = function()
            local usable = ns.ModuleRegistry:IsEnabled("afkpanel")
                and ns.ModuleRegistry:GetToggleValue("afkpanel", "show_model")
            if usable then
                actionDropdown:Enable()
                actionDropdownText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            else
                actionDropdown:Disable()
                actionDropdownText:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            end
        end
        AFKPanelModule._actionRefresh()

        local descH = actionDesc:GetStringHeight() or 14
        return math.max(1, descH + gap + 26 + 4)
    end)

    stack:Finish()
    applyHostHeight()

    if registerRefresh then
        registerRefresh(function()
            AFKPanelModule._actionRefresh()
        end)
    end

    return yOffset - cardsHost:GetHeight()
end

function AFKPanelModule:OnEnable()
    self:SetupFrames()

    self._origAutoClearAFK = GetCVar("autoClearAFK")
    SetCVar("autoClearAFK", 1)

    if not self._eventFrame then
        self._eventFrame = CreateFrame("Frame", "OneWoW_QoL_AFKPanelEvents")
        self._eventFrame:RegisterEvent("PLAYER_FLAGS_CHANGED")
        self._eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
        self._eventFrame:RegisterEvent("LFG_PROPOSAL_SHOW")
        self._eventFrame:RegisterEvent("UPDATE_BATTLEFIELD_STATUS")
        self._eventFrame:SetScript("OnEvent", function(_, event, arg1)
            AFKPanelModule:OnEvent(event, arg1)
        end)
    end
end

function AFKPanelModule:OnEvent(event, arg1)
    if event == "PLAYER_REGEN_ENABLED" then
        self._eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
        return
    elseif event == "UPDATE_BATTLEFIELD_STATUS" or event == "PLAYER_REGEN_DISABLED" or event == "LFG_PROPOSAL_SHOW" then
        if event ~= "UPDATE_BATTLEFIELD_STATUS" or (GetBattlefieldStatus(arg1) == "confirm") then
            self:SetAFK(false)
        end
        if event == "PLAYER_REGEN_DISABLED" then
            self._eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
        return
    end

    if event == "PLAYER_FLAGS_CHANGED" and arg1 ~= "player" then
        return
    end
    if OneWoW.Restriction.IsInCombat() then
        return
    end
    if CinematicFrame and CinematicFrame:IsShown() then
        return
    end
    if MovieFrame and MovieFrame:IsShown() then
        return
    end

    if UnitCastingInfo("player") then
        C_Timer.After(30, function()
            AFKPanelModule:OnEvent("PLAYER_FLAGS_CHANGED", "player")
        end)
        return
    end

    C_Timer.After(0, function()
        local _, instanceType = IsInInstance()
        if instanceType == "pvp" or instanceType == "arena" then
            return
        end
        local isPetBattle = C_PetBattles.IsInBattle()
        self:SetAFK(UnitIsAFK("player") and not isPetBattle)
    end)
end

function AFKPanelModule:OnDisable()
    if self.isAFK then
        self:SetAFK(false)
    end
    if self._eventFrame then
        self._eventFrame:UnregisterAllEvents()
    end
    if self._origAutoClearAFK then
        SetCVar("autoClearAFK", self._origAutoClearAFK)
    end
end

function AFKPanelModule:OnToggle(toggleId, value)
    if toggleId == "camera_spin" then
        if self.isAFK then
            self:CameraSpin(value)
        end
    elseif toggleId == "show_dock_bg" then
        if self._bottomPanel then
            self:ApplyDockBackground()
        end
    elseif toggleId == "show_model" then
        if self.isAFK then
            self:StartModel()
        end
        if self._actionRefresh then
            self._actionRefresh()
        end
    end
end
