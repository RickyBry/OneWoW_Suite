local _, ns = ...

local MinimapButtonsModule, L = ns.ModuleRegistry:Current()
if not MinimapButtonsModule then return end

local OneWoW_GUI = OneWoW_GUI

-- ─── Raw UIParent methods (bypass noop overrides when positioning buttons) ──

local RawClearAllPoints      = UIParent.ClearAllPoints
local RawSetPoint            = UIParent.SetPoint
local RawSetScale            = UIParent.SetScale
local RawSetParent           = UIParent.SetParent
local RawSetAlpha            = UIParent.SetAlpha
local RawSetFrameStrata      = UIParent.SetFrameStrata
local RawSetFrameLevel       = UIParent.SetFrameLevel
local RawSetFixedFrameStrata = UIParent.SetFixedFrameStrata
local RawSetFixedFrameLevel  = UIParent.SetFixedFrameLevel
local RawHide                = UIParent.Hide
local RawShow                = UIParent.Show

local IS_RETAIL = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE)

-- ─── Constants ──────────────────────────────────────────────────────────────

local CONTAINER_STRATA = "MEDIUM"
local CONTAINER_LEVEL  = 7

-- ─── State ──────────────────────────────────────────────────────────────────

local hubButton        = nil
local containerFrame   = nil
local hiddenContainer  = nil          -- parent for buttons whose pref is "hide"
local collectedButtons = {}
local collectedNames   = {}
local collectedMap     = {}
local hiddenButtons    = {}           -- [frame] = true for currently-hidden buttons
-- Dual-display ("Also Show on Minimap"): when on, real buttons stay on the
-- minimap and the panel shows these lightweight proxy icons that forward clicks.
local proxyButtons     = {}           -- array of proxy frames shown in the panel
local proxyByName      = {}           -- [frameName] = proxy frame
local enhancedRow      = {}
local enhancedBuiltCount = 0          -- #_loadedComponents the row was last built from
local searchBox        = nil
local searchFilter     = ""
local autoCloseTimer   = nil
local _layouting       = false
local _relayoutTimer   = nil
local openingFly       = false
local flyDriver        = CreateFrame("Frame")
local flyToken         = 0
local lastFlyButtons   = {}
local _compartmentHooksRegistered = false
local _minimapFadeHooks = false

-- Fan layout (toggle layoutFan). Off keeps the click-to-open grid. On, the
-- OneWoW icons and addon icons leave the hub in a fan or ring and fold back
-- when the pointer leaves. No second window.
local fanExpanded = false
local fanClosing = false
local fanButtons = {}
local fanRadius = 0
local fanCollapseTimer = nil
local fanWatch = nil
local NoteFanHover
local NoteFanLeave
local LayoutFan
local CollapseFan
local ExpandFan
local ScheduleFanCollapse

local function FanLayoutOn()
    return ns.ModuleRegistry:GetToggleValue("minimapbuttons", "layoutFan") == true
end

-- ─── Blizzard frames that must never be collected ───────────────────────────

local BLIZZARD_SKIP = {
    MiniMapMailFrame                    = true,
    MinimapZoomIn                       = true,
    MinimapZoomOut                      = true,
    MiniMapTracking                     = true,
    MinimapBackdrop                     = true,
    GameTimeFrame                       = true,
    TimeManagerClockButton              = true,
    GarrisonLandingPageMinimapButton    = true,
    QueueStatusMinimapButton            = true,
    MinimapZoneTextButton               = true,
    AddonCompartmentFrame               = true,
    ExpansionLandingPageMinimapButton   = true,
    MinimapCluster                      = true,
    MinimapCompassTexture               = true,
    MiniMapInstanceDifficulty           = true,
    GuildInstanceDifficulty             = true,
    MiniMapChallengeMode                = true,
    MiniMapMailBorder                   = true,
    MiniMapTrackingButton               = true,
    MiniMapWorldMapButton               = true,
    MiniMapBattlefieldFrame             = true,
    MiniMapRecordingButton              = true,
    MinimapBorder                       = true,
    MinimapBorderTop                    = true,
}

local OWN_BUTTON_NAME = "OneWoW_QoL_MMBtnCollector"

-- ─── Helpers ────────────────────────────────────────────────────────────────

local noop = function(...) end

local function ScheduleRelayout()
    if _relayoutTimer then
        _relayoutTimer:Cancel()
    end
    _relayoutTimer = C_Timer.NewTimer(0.15, function()
        _relayoutTimer = nil
        if containerFrame and containerFrame:IsShown() then
            MinimapButtonsModule:LayoutContainer()
        end
    end)
end

-- Existing collectors already saved buttonsSchema (or a button list / position).
-- A brand-new profile has none of that yet. buttonsSchema is written below for
-- every profile, so the check has to run first, and collectPromptEra stops a
-- later login from looking like an old install.
local function NoteCollectConsent(s)
    if s.collectConsent ~= nil or s.collectPromptEra then
        return
    end
    local prior = s.buttonsSchema ~= nil or s.hubPosition ~= nil or s.closeMode ~= nil
    if not prior and type(s.buttons) == "table" then
        for _ in pairs(s.buttons) do
            prior = true
            break
        end
    end
    if prior then
        s.collectConsent = true
    else
        s.collectPromptEra = true
    end
end

local function GetSettings()
    local s = ns.ModuleRegistry:GetModuleBucket("minimapbuttons")
    NoteCollectConsent(s)
    if s.closeMode       == nil then s.closeMode       = "autoclose" end
    if s.autoCloseDelay  == nil then s.autoCloseDelay  = 3           end
    if s.enhancedMenu    == nil then s.enhancedMenu    = false       end
    if s.showDisabled   == nil then s.showDisabled   = false       end
    if s.showPanel      == nil then s.showPanel      = true        end
    if s.enhancedMail     == nil then s.enhancedMail     = true        end
    if s.enhancedSettings == nil then s.enhancedSettings = true        end
    if s.enhancedPortals  == nil then s.enhancedPortals  = true        end
    -- Exclusive per-icon list for the OneWoW launcher row. Missing ids default
    -- to shown. First load copies the old Mail / Settings / Portals checkboxes.
    if not s.enhancedTiles then
        s.enhancedTiles = {
            settings = s.enhancedSettings ~= false,
            portals = s.enhancedPortals ~= false,
            OneWoW_Mail = s.enhancedMail ~= false,
        }
    end
    if s.maxColumns      == nil then s.maxColumns      = 6           end
    if s.maxRows         == nil then s.maxRows         = 0           end
    if s.buttonSize      == nil then s.buttonSize      = 34          end
    if s.buttonSpacing   == nil then s.buttonSpacing   = 2           end
    if s.buttonScale     == nil then s.buttonScale     = 10          end
    if s.locked          == nil then s.locked          = false       end
    if s.growDirection   == nil then s.growDirection    = "down"      end
    if s.fanDirection    == nil then s.fanDirection     = "auto"      end
    if s.fanShape        == nil then s.fanShape         = "fan"       end
    if s.fanOneWoW       == nil then s.fanOneWoW        = true        end
    if s.fanButtonSize   == nil then s.fanButtonSize    = 30          end
    if s.fanButtonScale  == nil then s.fanButtonScale   = 10          end
    if s.fanButtonSpacing == nil then s.fanButtonSpacing = 1          end
    s.fanCloseMode = nil
    if s.fanCloseDelay == nil or s.fanCloseDelay < 1 then
        s.fanCloseDelay = 2
    elseif s.fanCloseDelay > 30 then
        s.fanCloseDelay = 30
    end
    if s.alsoShowOnMinimap == nil then s.alsoShowOnMinimap = false    end
    if s.proxyPos        == nil then s.proxyPos        = {}          end
    if s.showTooltips    == nil then s.showTooltips    = true        end

    -- The old text-input whitelist / blacklist never worked reliably (see the
    -- bug report that triggered this rewrite). Drop them on first load so
    -- users don't carry around stale entries.
    s.whitelist        = nil
    s.blacklist        = nil
    s.mbbWhitelistSeed = nil

    -- Unified per-button preference model with three states:
    --
    --   "mini" — collected into the OneWoW panel (default for new entries)
    --   "map"  — left on the minimap (button stays where the addon put it)
    --   "hide" — hidden entirely (reparented to an offscreen hidden frame)
    --
    -- The DB remembers the user's choice across sessions so addons being
    -- temporarily disabled don't reset their preference.
    --
    --   s.buttons[frameName] = {
    --       pref        = "mini" | "map" | "hide",
    --       seen        = boolean,
    --       displayName = string,
    --   }
    if not s.buttons then s.buttons = {} end

    -- One-shot schema upgrade. v1 was the binary "show" / "hide" pair shipped
    -- briefly between this and the previous rewrite; map it onto the ternary
    -- "mini" / "map" / "hide" so "hide" doesn't silently change meaning.
    if (s.buttonsSchema or 1) < 2 then
        for _, info in pairs(s.buttons) do
            if info.pref == "show" then
                info.pref = "mini"
            elseif info.pref == "hide" then
                info.pref = "map"
            end
        end
        s.buttonsSchema = 2
    end

    return s
end

MinimapButtonsModule.GetSettings = GetSettings

-- Disabling tears down hooks/parenting; LibDBIcon + square minimap need a full UI reload to behave (same class of issue as Leatrix/minimap shape).
local disableReloadConfirm

local function ShowDisableReloadDialog()
    if not disableReloadConfirm then
        disableReloadConfirm = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_MMBtnsReload",
            title = L["MMBTNS_DISABLE_RELOAD_BTN"],
            message = L["MMBTNS_DISABLE_RELOAD_TEXT"],
            buttons = {
                {
                    text = L["MMBTNS_DISABLE_RELOAD_BTN"],
                    onClick = function(dialog)
                        dialog:Hide()
                        OneWoW_GUI:ReloadUI()
                    end,
                },
                {
                    text = CANCEL,
                    onClick = function(dialog)
                        dialog:Hide()
                        print("|cFFFFD100OneWoW QoL:|r " .. L["MMBTNS_DISABLE_RELOAD_CHAT"])
                    end,
                },
            },
        })
    end
    disableReloadConfirm.messageLabel:SetText(L["MMBTNS_DISABLE_RELOAD_TEXT"])
    disableReloadConfirm.frame:Show()
end

-- ─── Per-button preference model ────────────────────────────────────────────

-- Derive a friendly UI label from a raw frame name. LibDBIcon frames follow
-- "LibDBIcon10_<Addon>" so the addon name shows up cleanly in the settings
-- list. Anything else falls back to the raw frame name.
local function MakeDisplayName(frameName, hint)
    if type(hint) == "string" and hint ~= "" and not hint:find("^LibDBIcon10_") then
        return hint
    end
    if type(frameName) ~= "string" then return tostring(frameName or "?") end
    local addonName = frameName:match("^LibDBIcon10_(.+)$")
    if addonName then return addonName end
    return frameName
end

local VALID_PREFS = { mini = true, map = true, hide = true }

local function RegisterDetectedButton(frameName, hint)
    if not frameName or frameName == "" then return end
    if BLIZZARD_SKIP[frameName] or frameName == OWN_BUTTON_NAME then return end
    local s = GetSettings()
    local info = s.buttons[frameName]
    if not info then
        info = { pref = "mini", seen = true, displayName = MakeDisplayName(frameName, hint) }
        s.buttons[frameName] = info
    else
        info.seen = true
        if not VALID_PREFS[info.pref] then info.pref = "mini" end
        -- Refresh displayName if it was previously missing or if the new hint
        -- is more user-friendly than what we had.
        local better = MakeDisplayName(frameName, hint)
        if not info.displayName or info.displayName == "" or info.displayName == frameName then
            info.displayName = better
        end
    end
end

local function GetButtonPref(frameName)
    if not frameName then return "mini" end
    local s = GetSettings()
    local info = s.buttons[frameName]
    if info and VALID_PREFS[info.pref] then return info.pref end
    return "mini"
end

local function SetButtonPref(frameName, pref)
    if not frameName or not VALID_PREFS[pref] then return end
    local s = GetSettings()
    local info = s.buttons[frameName]
    if not info then
        info = { pref = pref, seen = false, displayName = MakeDisplayName(frameName) }
        s.buttons[frameName] = info
    else
        info.pref = pref
    end
end

local function RemoveKnownButton(frameName)
    if not frameName then return end
    local s = GetSettings()
    s.buttons[frameName] = nil
end

local function ResetAllSeenFlags()
    local s = GetSettings()
    for _, info in pairs(s.buttons) do
        info.seen = false
    end
end

MinimapButtonsModule.MakeDisplayName       = MakeDisplayName
MinimapButtonsModule.RegisterDetectedButton = RegisterDetectedButton
MinimapButtonsModule.GetButtonPref          = GetButtonPref
MinimapButtonsModule.SetButtonPref          = SetButtonPref
MinimapButtonsModule.RemoveKnownButton      = RemoveKnownButton

local function GetCurrentIcon()
    return OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
end

-- ─── Hub button position (free-floating on UIParent) ────────────────────────

local function SaveHubPosition()
    if not hubButton then return end
    local s = GetSettings()
    local point, _, relPoint, x, y = hubButton:GetPoint()
    if point then
        s.hubPosition = { point = point, relativePoint = relPoint, x = x, y = y }
    end
end

local function RestoreHubPosition()
    if not hubButton or OneWoW_GUI:IsWindowDragging(hubButton) then return end
    local s = GetSettings()
    if s.hubPosition then
        OneWoW_GUI:RestoreWindowAnchor(hubButton, s.hubPosition)
    else
        hubButton:ClearAllPoints()
        hubButton:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -200)
    end
end

-- ─── Button Detection (aligned with MinimapButtonButton Logic/Main.lua) ─────

local function isValidFrame(frame)
    return type(frame) == "table" and frame.IsObjectType and frame:IsObjectType("Frame")
end

local function isTomCatsButton(frameName)
    return frameName:match("^TomCats%-") ~= nil
end

local function nameEndsWithNumber(frameName)
    return frameName:match("%d$") ~= nil
end

local function nameMatchesButtonPattern(frameName)
    local patterns = {
        "^LibDBIcon10_",
        "MinimapButton",
        "MinimapFrame",
        "MinimapIcon",
        "[-_]Minimap[-_]",
        "Minimap$",
    }
    for _, pattern in ipairs(patterns) do
        if frameName:match(pattern) then return true end
    end
    return false
end

local function isMinimapButton(frame)
    local frameName = frame and frame.GetName and frame:GetName()
    if not frameName then return false end

    if issecurevariable and _G[frameName] and issecurevariable(_G, frameName) then
        return false
    end

    if isTomCatsButton(frameName) then return true end
    if nameEndsWithNumber(frameName) then return false end

    return nameMatchesButtonPattern(frameName)
end

local function ValueIsSecret(value)
    return OneWoW.Restriction.IsSecret(value)
end

local function FrameHasClick(frame)
    if frame:IsObjectType("Button") then
        return true
    end
    if frame:HasScript("OnClick") and frame:GetScript("OnClick") then
        return true
    end
    if frame:HasScript("OnMouseUp") and frame:GetScript("OnMouseUp") then
        return true
    end
    return false
end

-- Addon buttons parented to the minimap whose names do not contain "Minimap".
-- Name-pattern buttons stay on isMinimapButton. Map pins (numbered names) and
-- secure or protected frames stay put.
local function isHandMadeMinimapButton(frame)
    local frameName = frame and frame.GetName and frame:GetName()
    if not frameName or frameName == "" then return false end
    if BLIZZARD_SKIP[frameName] or frameName == OWN_BUTTON_NAME then return false end
    if nameEndsWithNumber(frameName) then return false end
    if issecurevariable and _G[frameName] and issecurevariable(_G, frameName) then
        return false
    end
    if frame:IsProtected() then return false end
    -- Another collector hides buttons in place. They keep their size, so a
    -- shown-only check would miss every button it already took.
    if not FrameHasClick(frame) then return false end
    local w, h = frame:GetSize()
    if ValueIsSecret(w) or ValueIsSecret(h) then return false end
    if w < 20 or h < 20 or w > 48 or h > 48 or math.abs(w - h) > 8 then
        return false
    end
    return true
end

-- Parent hide (e.g. closing the collector) can fire Hide on children and poison
-- collectedMap; reset when reopening or after addon compartment toggles.
local function ResetCollectedVisibilityMap()
    for _, btn in ipairs(collectedButtons) do
        if btn and btn._OneWoWMBBCollected then
            collectedMap[btn] = true
        end
    end
end

-- Match Leatrix Plus / LibDBIcon: square minimap uses a small radius; round uses full orbit.
local function SyncLibDBIconRadiusToMinimapShape()
    local lib = LibStub and LibStub("LibDBIcon-1.0", true)
    if not lib or not lib.SetButtonRadius then return end
    local shape = "ROUND"
    if GetMinimapShape then
        shape = GetMinimapShape() or "ROUND"
    end
    if type(shape) == "string" and strupper(shape) == "SQUARE" then
        lib:SetButtonRadius(0.165)
    else
        lib:SetButtonRadius(1)
    end
end

local function LibDBIconNotifyRestored(frame)
    local lib = LibStub and LibStub("LibDBIcon-1.0", true)
    if not lib or not frame then return end
    local list = lib.GetButtonList and lib:GetButtonList()
    if not list then return end
    for _, n in ipairs(list) do
        if type(n) == "string" then
            local btn = lib.GetMinimapButton and lib:GetMinimapButton(n)
            if btn == frame then
                if type(lib.Show) == "function" then
                    pcall(lib.Show, lib, n)
                end
                break
            end
        end
    end
end

local function RefreshAllLibDBIcons()
    local lib = LibStub and LibStub("LibDBIcon-1.0", true)
    if not lib or not lib.GetButtonList or not lib.Show then return end
    SyncLibDBIconRadiusToMinimapShape()
    local list = lib:GetButtonList()
    if not list then return end
    for _, n in ipairs(list) do
        pcall(lib.Show, lib, n)
    end
end

-- ─── Button Collection (MBB-style: reparent, raw scale, hooksecurefunc Show/Hide)

local function ApplyCollectedButtonScale(frame)
    local s = GetSettings()
    local scale = (s.buttonScale or 10) / 10
    if scale > 0 then
        RawSetScale(frame, scale)
    end
end

function MinimapButtonsModule:ApplyButtonScale()
    for _, frame in ipairs(collectedButtons) do
        if frame and frame._OneWoWMBBCollected then
            ApplyCollectedButtonScale(frame)
        end
    end
    self:LayoutContainer()
end

-- LibDBIcon ShowOnEnter (and Mini Tools "Hide Addon Icons") plays a C-side
-- Alpha animation (fadeOut) when the mouse leaves the minimap or any LDB
-- button. SetAlpha = noop does not stop that, so collected icons appeared
-- then faded out. Clear the mouseover flag and stop the group while collected.
---@param frame table
local function SuppressLibDBIconMouseoverFade(frame)
    if frame.showOnMouseover then
        frame._OneWoWMBBStashedShowOnMouseover = true
        frame.showOnMouseover = false
    end
    if frame.fadeOut and frame.fadeOut.Stop then
        frame.fadeOut:Stop()
    end
end

local function RestoreLibDBIconMouseoverFade(frame)
    if frame._OneWoWMBBStashedShowOnMouseover then
        frame.showOnMouseover = true
        frame._OneWoWMBBStashedShowOnMouseover = nil
    end
end

-- LibDBIcon OnEnter/OnLeave fades every showOnMouseover button, not just
-- the one under the cursor. Re-pin the whole collected set after those run.
local function PinAllCollectedLibDBIconFades()
    for _, btn in ipairs(collectedButtons) do
        if btn and btn._OneWoWMBBCollected then
            SuppressLibDBIconMouseoverFade(btn)
            RawSetAlpha(btn, 1)
        end
    end
end

-- Mini Tools reapplies ShowOnEnter from its hide-addon-icons toggle. Call after
-- collect / uncollect so map-pref buttons pick up that fade again and panel
-- buttons stay excluded.
local function SyncMiniToolsHideAddonIcons()
    if not ns.ModuleRegistry:IsEnabled("map_mini_tools") then return end
    local mtm = ns.ModuleRegistry:GetById("map_mini_tools")
    if mtm then
        mtm:ApplyHideAddonIcons()
    end
end

-- Rival collectors hook Show and then Hide the real button, which emptied the
-- grid. Hide from anyone else is ignored while we own the button.
---@param frame table
local function OwnHide(frame)
    if frame._OneWoWMBBInHide then return end
    frame._OneWoWMBBInHide = true
    if frame._OneWoWMBBCollected and not frame._OneWoWMBBAllowHide then
        if frame.db and frame.db.hide then
            collectedMap[frame] = false
            RawHide(frame)
            if not _layouting then
                ScheduleRelayout()
            end
        end
        frame._OneWoWMBBInHide = false
        return
    end
    RawHide(frame)
    frame._OneWoWMBBInHide = false
end

-- Pin strata, level, and alpha through the raw methods. The button's own
-- setters are nooped while it is collected.
---@param frame table
local function PinCollectedStacking(frame)
    RawSetFixedFrameStrata(frame, false)
    RawSetFixedFrameLevel(frame, false)
    RawSetFrameStrata(frame, CONTAINER_STRATA)
    RawSetFrameLevel(frame, CONTAINER_LEVEL + 2)
    SuppressLibDBIconMouseoverFade(frame)
    RawSetAlpha(frame, 1)
end

local function CollectButton(frame)
    local name = frame:GetName()
    if not name or collectedNames[name] then return end

    local origEnter = frame:GetScript("OnEnter")
    local origLeave = frame:GetScript("OnLeave")

    collectedNames[name] = true
    frame._OneWoWMBBCollected = true

    frame:SetParent(containerFrame)
    PinCollectedStacking(frame)
    -- Stash the button's own drag handlers so Map / uncollect can restore them;
    -- otherwise the icon is stuck undraggable once it has been collected.
    frame._OneWoWMBBOrigDragStart = frame:GetScript("OnDragStart")
    frame._OneWoWMBBOrigDragStop  = frame:GetScript("OnDragStop")
    frame:SetScript("OnDragStart", nil)
    frame:SetScript("OnDragStop", nil)
    if frame.SetIgnoreParentScale then
        frame:SetIgnoreParentScale(false)
    end
    ApplyCollectedButtonScale(frame)

    -- Seize every mutator a rival collector uses to fight us. We already blocked
    -- position (Parent/Point/Scale); the visibility + stacking group closes the
    -- rest. EllesmereUI's minimap flyout, for example, hard-locks strata/level
    -- via SetFixedFrame* and forces SetAlpha(0) on buttons it sweeps — which left
    -- our collected icons transparent-but-clickable. With the instance methods
    -- noop'd, no addon can override our layout while the button is collected; we
    -- drive the real values through the Raw* UIParent methods. Show/Hide stay
    -- hooked (not blocked) so genuine visibility changes still reflow the panel.
    frame.ClearAllPoints      = noop
    frame.SetPoint            = noop
    frame.SetParent           = noop
    frame.SetScale            = noop
    frame.SetAlpha            = noop
    frame.SetFrameStrata      = noop
    frame.SetFrameLevel       = noop
    frame.SetFixedFrameStrata = noop
    frame.SetFixedFrameLevel  = noop

    if not frame._OneWoWMBBShowHooked then
        hooksecurefunc(frame, "Show", function()
            if not frame._OneWoWMBBCollected or _layouting or frame._OneWoWMBBInHide then
                return
            end
            if fanExpanded and hubButton and not (frame.db and frame.db.hide) then
                if frame:GetParent() ~= UIParent then
                    RawSetParent(frame, UIParent)
                    if not fanClosing and frame._fanX ~= nil and frame._fanY ~= nil then
                        RawClearAllPoints(frame)
                        RawSetPoint(frame, "CENTER", hubButton, "CENTER", frame._fanX, frame._fanY)
                    end
                end
                return
            end
            if frame.db and frame.db.hide then
                collectedMap[frame] = false
                ScheduleRelayout()
                return
            end
            collectedMap[frame] = true
            RawShow(frame)
            RawSetParent(frame, containerFrame)
            PinCollectedStacking(frame)
        end)
        frame.Hide = OwnHide
        frame._OneWoWMBBShowHooked = true
    end

    frame._OneWoWMBBOrigEnter = origEnter
    frame._OneWoWMBBOrigLeave = origLeave
    frame:SetScript("OnEnter", function(self)
        if frame._OneWoWMBBOrigEnter then frame._OneWoWMBBOrigEnter(self) end
        PinAllCollectedLibDBIconFades()
        if not GetSettings().showTooltips then
            GameTooltip:Hide()
        end
        NoteFanHover()
    end)
    frame:SetScript("OnLeave", function(self)
        if frame._OneWoWMBBOrigLeave then frame._OneWoWMBBOrigLeave(self) end
        PinAllCollectedLibDBIconFades()
        if not GetSettings().showTooltips then
            GameTooltip:Hide()
        end
        NoteFanLeave()
    end)

    table.insert(collectedButtons, frame)
    collectedMap[frame] = frame:IsShown()
end

local function UncollectButton(frame)
    frame._OneWoWMBBCollected = false
    local n = frame:GetName()
    if n then
        collectedNames[n] = nil
    end
    collectedMap[frame] = nil

    -- Release every mutator we seized in CollectButton (revert to the metatable
    -- method), then reset the values we forced so the button behaves normally
    -- back on the minimap.
    frame.ClearAllPoints      = nil
    frame.SetPoint            = nil
    frame.SetParent           = nil
    frame.SetScale            = nil
    frame.SetAlpha            = nil
    frame.SetFrameStrata      = nil
    frame.SetFrameLevel       = nil
    frame.SetFixedFrameStrata = nil
    frame.SetFixedFrameLevel  = nil
    frame.Hide                = nil
    RawSetScale(frame, 1)
    RawSetAlpha(frame, 1)
    RestoreLibDBIconMouseoverFade(frame)

    frame:SetScript("OnEnter", frame._OneWoWMBBOrigEnter)
    frame:SetScript("OnLeave", frame._OneWoWMBBOrigLeave)
    frame._OneWoWMBBOrigEnter = nil
    frame._OneWoWMBBOrigLeave = nil

    -- Restore the button's own drag handlers so it can be repositioned on the
    -- minimap again (LibDBIcon and most addons drive dragging through these).
    frame:SetScript("OnDragStart", frame._OneWoWMBBOrigDragStart)
    frame:SetScript("OnDragStop", frame._OneWoWMBBOrigDragStop)
    frame._OneWoWMBBOrigDragStart = nil
    frame._OneWoWMBBOrigDragStop = nil

    -- Drop layout anchors from the collector grid; otherwise icons stay where the panel was.
    RawClearAllPoints(frame)
    frame:SetParent(Minimap)
    if frame.Show then frame:Show() end
    LibDBIconNotifyRestored(frame)
end

-- Locate frame for `frameName` regardless of whether we're already holding
-- it. Walks our own collected/hidden tables first (fastest), then falls back
-- to LibDBIcon, LibMapButton, Minimap children, and finally _G.
local function FindButtonFrame(frameName)
    if not frameName then return nil end

    for _, btn in ipairs(collectedButtons) do
        if btn and btn.GetName and btn:GetName() == frameName then
            return btn
        end
    end
    for btn in pairs(hiddenButtons) do
        if btn and btn.GetName and btn:GetName() == frameName then
            return btn
        end
    end

    local lib = LibStub and LibStub("LibDBIcon-1.0", true)
    if lib and lib.GetButtonList then
        local list = lib:GetButtonList()
        if list then
            for _, n in ipairs(list) do
                if type(n) == "string" then
                    local btn = lib.GetMinimapButton and lib:GetMinimapButton(n)
                    if btn and btn.GetName and btn:GetName() == frameName then
                        return btn
                    end
                end
            end
        end
    end

    local libMap = LibStub and LibStub("LibMapButton-1.1", true)
    if libMap and libMap.buttons then
        for _, btn in pairs(libMap.buttons) do
            if btn and btn.GetName and btn:GetName() == frameName then
                return btn
            end
        end
    end

    local parents = { Minimap, MinimapBackdrop, MinimapCluster }
    for _, parent in ipairs(parents) do
        if parent and parent.GetChildren then
            for _, child in ipairs({ parent:GetChildren() }) do
                if child and child.GetName and child:GetName() == frameName then
                    return child
                end
            end
        end
    end

    local g = _G[frameName]
    if type(g) == "table" and g.GetObjectType then
        return g
    end
    return nil
end

local function UncollectByName(frameName)
    for i = #collectedButtons, 1, -1 do
        local btn = collectedButtons[i]
        if btn and btn.GetName and btn:GetName() == frameName then
            tremove(collectedButtons, i)
            UncollectButton(btn)
            return btn
        end
    end
    return nil
end

-- Hidden buttons live as children of an offscreen, permanently :Hide()-ed
-- frame. Children of a hidden parent never render even if their own :Show()
-- has been called, so we don't need to fight the owning addon every frame.
local function EnsureHiddenContainer()
    if hiddenContainer then return hiddenContainer end
    hiddenContainer = CreateFrame("Frame", "OneWoW_QoL_MMBtnHidden", UIParent)
    hiddenContainer:SetSize(1, 1)
    hiddenContainer:Hide()
    return hiddenContainer
end

local function HideButton(frame)
    if not frame or hiddenButtons[frame] then return end
    EnsureHiddenContainer()

    -- Stash originals so we can put them back when the user switches pref.
    -- _OneWoWMBBOrigShow is unused right now (the hidden parent is enough)
    -- but kept as a marker for future swap-back logic.
    frame._OneWoWMBBHidden = true

    -- The addon may still call SetParent on its own button; noop it so we
    -- don't lose the hidden parent. Restored in UnhideButton.
    frame.SetParent = noop
    frame.ClearAllPoints = noop
    frame.SetPoint = noop

    RawClearAllPoints(frame)
    RawSetParent(frame, hiddenContainer)
    if frame.Hide then frame:Hide() end

    hiddenButtons[frame] = true
end

local function UnhideButton(frame)
    if not frame or not hiddenButtons[frame] then return end

    frame.SetParent = nil
    frame.ClearAllPoints = nil
    frame.SetPoint = nil
    frame._OneWoWMBBHidden = nil

    RawClearAllPoints(frame)
    frame:SetParent(Minimap)
    if frame.Show then frame:Show() end

    hiddenButtons[frame] = nil
    LibDBIconNotifyRestored(frame)
end

-- ─── Dual-display proxies (Also Show on Minimap) ────────────────────────────
--
-- The real button is collected into the panel as normal (100% the same look,
-- tooltip, and clicks there). When "Also Show on Minimap" is on we additionally
-- place a lightweight proxy back on the minimap edge that mirrors the icon and
-- forwards clicks/tooltips to the collected real.

local PROXY_SIZE = 31

-- Best-effort icon lookup for an arbitrary minimap button: LibDBIcon exposes
-- `.icon`; otherwise grab the first textured layer; fall back to a placeholder.
local function ExtractButtonIcon(frame)
    if frame.icon and frame.icon.GetTexture then
        local t = frame.icon:GetTexture()
        if t then return t end
    end
    if frame.GetRegions then
        for _, r in ipairs({ frame:GetRegions() }) do
            if r and r.GetObjectType and r:GetObjectType() == "Texture" then
                local t = r:GetTexture()
                if t then return t end
            end
        end
    end
    return "Interface\\ICONS\\INV_Misc_QuestionMark"
end

local function RemoveProxy(frameName)
    local proxy = proxyByName[frameName]
    if not proxy then return end
    proxyByName[frameName] = nil
    for i = #proxyButtons, 1, -1 do
        if proxyButtons[i] == proxy then
            tremove(proxyButtons, i)
            break
        end
    end
    proxy:Hide()
    proxy:SetParent(nil)
end

local function ProxyRadius()
    return (Minimap:GetWidth() or 140) / 2 + 6
end

local function PositionProxyAtAngle(proxy, angleDeg)
    local a = math.rad(angleDeg)
    local r = ProxyRadius()
    proxy:ClearAllPoints()
    proxy:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
    proxy._angle = angleDeg
end

-- Save a proxy's hand-placed angle so it persists across reloads / re-collects.
local function SaveProxyAngle(frameName, angleDeg)
    if not frameName then return end
    local s = GetSettings()
    s.proxyPos = s.proxyPos or {}
    s.proxyPos[frameName] = angleDeg
end

-- Create (or refresh) the minimap proxy for a collected button. The proxy lives
-- on the minimap edge and forwards clicks/tooltip to the real (collected) frame.
local function EnsureProxy(frameName)
    local real = FindButtonFrame(frameName)
    if not real then return nil end

    local proxy = proxyByName[frameName]
    if not proxy then
        proxy = CreateFrame("Button", nil, Minimap)
        proxy:SetSize(PROXY_SIZE, PROXY_SIZE)
        proxy:SetFrameStrata("MEDIUM")
        proxy:SetFrameLevel((Minimap:GetFrameLevel() or 0) + 8)
        proxy:RegisterForClicks("LeftButtonUp", "RightButtonUp")

        -- Standard LibDBIcon-style minimap button look: background, cropped icon,
        -- round tracking-border ring, and the minimap zoom-button highlight.
        local bg = proxy:CreateTexture(nil, "BACKGROUND")
        bg:SetSize(20, 20)
        bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
        bg:SetPoint("TOPLEFT", 7, -5)

        local icon = proxy:CreateTexture(nil, "ARTWORK")
        icon:SetSize(17, 17)
        icon:SetPoint("TOPLEFT", 7, -6)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        proxy.icon = icon

        local border = proxy:CreateTexture(nil, "OVERLAY")
        border:SetSize(53, 53)
        border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        border:SetPoint("TOPLEFT")

        proxy:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

        proxy:SetScript("OnClick", function(_, button)
            local target = FindButtonFrame(proxy._realName)
            if target and target.Click then pcall(target.Click, target, button) end
        end)
        proxy:SetScript("OnEnter", function(myself)
            if not GetSettings().showTooltips then return end
            local target = FindButtonFrame(proxy._realName)
            local onEnter = target and target:GetScript("OnEnter")
            if onEnter then
                pcall(onEnter, target)
            else
                GameTooltip:SetOwner(myself, "ANCHOR_LEFT")
                GameTooltip:AddLine(myself._realName or "", 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)
        proxy:SetScript("OnLeave", function() GameTooltip:Hide() end)

        -- Draggable around the minimap edge (LibDBIcon-style angle), unless the
        -- collector position is locked. A plain left-click still triggers OnClick.
        proxy:RegisterForDrag("LeftButton")
        proxy:SetScript("OnDragStart", function(myself)
            if GetSettings().locked then return end
            myself:SetScript("OnUpdate", function(s2)
                local mx, my = Minimap:GetCenter()
                if not mx then return end
                local scale = Minimap:GetEffectiveScale() or 1
                local cx, cy = GetCursorPosition()
                cx, cy = cx / scale, cy / scale
                PositionProxyAtAngle(s2, math.deg(math.atan2(cy - my, cx - mx)))
            end)
        end)
        proxy:SetScript("OnDragStop", function(myself)
            myself:SetScript("OnUpdate", nil)
            SaveProxyAngle(myself._realName, myself._angle)
        end)

        proxyByName[frameName] = proxy
        table.insert(proxyButtons, proxy)
    end

    proxy._realName = frameName
    proxy.icon:SetTexture(ExtractButtonIcon(real))
    return proxy
end

local function ClearProxies()
    for _, proxy in ipairs(proxyButtons) do
        proxy:Hide()
        proxy:SetParent(nil)
    end
    wipe(proxyButtons)
    wipe(proxyByName)
end

local function SortProxies()
    table.sort(proxyButtons, function(a, b)
        return (a._realName or "") < (b._realName or "")
    end)
end

-- Position proxies around the minimap edge: each uses its saved angle if the
-- user has dragged it, otherwise a default clockwise arc slot (which is saved so
-- it stays put afterwards).
local function LayoutMinimapProxies()
    if #proxyButtons == 0 then return end
    local s = GetSettings()
    s.proxyPos = s.proxyPos or {}
    local step = 30  -- degrees between proxies on the default arc
    for i, proxy in ipairs(proxyButtons) do
        local name = proxy._realName
        local angle = name and s.proxyPos[name]
        if not angle then
            angle = 90 - (i - 1) * step
            if name then s.proxyPos[name] = angle end
        end
        PositionProxyAtAngle(proxy, angle)
        proxy:Show()
    end
end

MinimapButtonsModule.LayoutMinimapProxies = LayoutMinimapProxies

-- Move a single button to the state implied by `pref`. Idempotent — calling
-- twice with the same pref is a no-op. Caller is responsible for triggering
-- LayoutContainer / UpdateBadge afterwards if it's batching multiple updates.
local function ApplyPrefImmediate(frameName, pref)
    if not VALID_PREFS[pref] then return end
    -- Saved "mini" stays mini. Until the player agrees to collect, leave the
    -- button on the minimap. Turning collection on applies the saved pref.
    if pref == "mini" and GetSettings().collectConsent ~= true then
        pref = "map"
    end
    local frame = FindButtonFrame(frameName)
    if not frame then return end

    local isCollected = collectedNames[frameName] == true
    local isHidden    = hiddenButtons[frame] == true

    if pref == "mini" then
        if isHidden then UnhideButton(frame) end
        if not isCollected and containerFrame then
            CollectButton(frame)
        end
        -- Dual-display: also mirror the collected button onto the minimap edge.
        if GetSettings().alsoShowOnMinimap then
            EnsureProxy(frameName)
        else
            RemoveProxy(frameName)
        end
    elseif pref == "map" then
        RemoveProxy(frameName)
        if isCollected then UncollectByName(frameName) end
        if isHidden then UnhideButton(frame) end
    elseif pref == "hide" then
        RemoveProxy(frameName)
        if isCollected then UncollectByName(frameName) end
        if not isHidden then HideButton(frame) end
    end
end

-- Discovery + collection are decoupled: ConsiderButton always registers the
-- button (so the settings UI can list it even when the collector is off),
-- then delegates the "where should this live?" decision to ApplyPrefImmediate
-- so the same logic is shared between scans and direct UI clicks.
-- Frames we have already accepted. A rival collector reparents them off the
-- minimap, so a later child scan would never see them again.
local rememberedButtons = {}

local function ConsiderButton(frame, hint)
    if not frame or not frame.GetName then return end
    local frameName = frame:GetName()
    if not frameName
        or BLIZZARD_SKIP[frameName]
        or frameName == OWN_BUTTON_NAME then
        return
    end
    rememberedButtons[frame] = true
    RegisterDetectedButton(frameName, hint)

    if not containerFrame then return end
    ApplyPrefImmediate(frameName, GetButtonPref(frameName))
end

-- Some addons parent their button to MinimapBackdrop or MinimapCluster instead
-- of Minimap directly; walk all three so they're picked up.
local function ScanMinimapChildren()
    local parents = { Minimap, MinimapBackdrop, MinimapCluster }
    for _, parent in ipairs(parents) do
        if parent and parent.GetChildren then
            for _, child in ipairs({ parent:GetChildren() }) do
                if (child:IsObjectType("Button") or child:IsObjectType("Frame"))
                    and isValidFrame(child)
                    and (isMinimapButton(child) or isHandMadeMinimapButton(child)) then
                    ConsiderButton(child)
                end
            end
        end
    end
end

local function ScanLibDBIcon()
    local libDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)
    if not libDBIcon then return end

    local list = libDBIcon:GetButtonList()
    if not list then return end
    for _, name in ipairs(list) do
        if type(name) == "string" then
            local btn = libDBIcon:GetMinimapButton(name)
            ConsiderButton(btn, name)
        end
    end
end

local function ScanLibMapButton()
    local libMap = LibStub and LibStub("LibMapButton-1.1", true)
    if not libMap or not libMap.buttons then return end
    for _, btn in pairs(libMap.buttons) do
        ConsiderButton(btn)
    end
end

-- Lightweight discovery-only pass: refreshes seen flags and the s.buttons
-- map without touching collection state. Used by the settings UI before
-- listing rows so "Enabled/Disabled" status is always current.
function MinimapButtonsModule:DiscoverButtons()
    ResetAllSeenFlags()
    ScanLibDBIcon()
    ScanLibMapButton()
    ScanMinimapChildren()

    -- Buttons we're already holding (collected into the panel or stashed in
    -- the hidden container) are no longer children of Minimap, so the scans
    -- above can't see them. Mark them seen explicitly — by definition the
    -- owning addon is loaded if we still have the frame reference.
    for _, btn in ipairs(collectedButtons) do
        local n = btn and btn.GetName and btn:GetName()
        if n then RegisterDetectedButton(n) end
    end
    for btn in pairs(hiddenButtons) do
        local n = btn and btn.GetName and btn:GetName()
        if n then RegisterDetectedButton(n) end
    end
    for frame in pairs(rememberedButtons) do
        if frame and frame.GetName and frame:GetName() then
            ConsiderButton(frame)
        end
    end
end

local function SortCollected()
    table.sort(collectedButtons, function(a, b)
        return (a:GetName() or "") < (b:GetName() or "")
    end)
end

-- Returns a sorted array of { name, displayName, pref, seen } for the UI.
function MinimapButtonsModule:GetKnownButtons()
    local s = GetSettings()
    local out = {}
    for name, info in pairs(s.buttons) do
        out[#out + 1] = {
            name        = name,
            displayName = info.displayName or MakeDisplayName(name),
            pref        = info.pref or "show",
            seen        = info.seen == true,
        }
    end
    table.sort(out, function(a, b)
        if a.seen ~= b.seen then
            return a.seen
        end
        local ad = (a.displayName or ""):lower()
        local bd = (b.displayName or ""):lower()
        if ad == bd then return (a.name or "") < (b.name or "") end
        return ad < bd
    end)
    return out
end

-- Called by the UI when the user picks Mini / Map / Hide on a row. Applies
-- the change immediately via the shared ApplyPrefImmediate helper so the
-- click-driven path goes through exactly the same state machine as scans.
function MinimapButtonsModule:ApplyButtonPref(frameName, pref)
    if not frameName or not VALID_PREFS[pref] then return end
    SetButtonPref(frameName, pref)
    -- Picking Collector is a yes: start collection and apply every saved pref.
    if pref == "mini" and GetSettings().collectConsent ~= true then
        self:SetCollectConsent(true)
        return
    end
    ApplyPrefImmediate(frameName, pref)
    self:LayoutContainer()
    self:UpdateBadge()
    SyncMiniToolsHideAddonIcons()
end

function MinimapButtonsModule:CollectAll()
    local s = GetSettings()

    -- If dual-display was just turned off, drop any minimap proxies first.
    if not s.alsoShowOnMinimap then
        ClearProxies()
    end

    -- Discovery refreshes seen flags and, via ConsiderButton -> ApplyPrefImmediate,
    -- collects / leaves-on-map / hides each button per its stored pref (and mirrors
    -- "mini" buttons to a minimap proxy when dual-display is on).
    self:DiscoverButtons()

    -- Reconcile any buttons we're still holding that no longer have a
    -- matching pref (e.g. user toggled MAP or HIDE on a collected button
    -- when the settings panel was closed and the discovery scan can't undo
    -- that on its own).
    for i = #collectedButtons, 1, -1 do
        local btn = collectedButtons[i]
        local n = btn and btn.GetName and btn:GetName()
        if n then
            local pref = GetButtonPref(n)
            if pref ~= "mini" then
                tremove(collectedButtons, i)
                RemoveProxy(n)
                UncollectButton(btn)
                if pref == "hide" then HideButton(btn) end
            end
        end
    end

    SortCollected()

    if s.alsoShowOnMinimap then
        SortProxies()
        LayoutMinimapProxies()
    end

    self:LayoutContainer()
    self:UpdateBadge()
    SyncMiniToolsHideAddonIcons()
end

-- ─── Enhanced OneWoW Row ────────────────────────────────────────────────────

-- Standalone windows own their toggles. Hub entries share the minimap destination.
---@param addonName string|nil
---@return (fun())|nil
local function FindMinimapEntryAction(addonName)
    if not addonName then return nil end
    local entries = OneWoW:GetMinimapEntries()
    if not entries then return nil end
    for _, entry in ipairs(entries) do
        if entry.addon == addonName then
            if entry.callback then
                return entry.callback
            elseif entry.tabKey then
                local tabKey, subTabKey = entry.tabKey, entry.subTabKey
                return function()
                    OneWoW.UI:Toggle(tabKey, subTabKey)
                end
            end
            return nil
        end
    end
    return nil
end

local function GetCompanionAction(comp)
    if not comp then return nil end
    if comp.name == "Core" or comp.name == "GUI" then
        return function()
            OneWoW.UI:Toggle("home")
        end
    end
    local entryAction = FindMinimapEntryAction(comp.addon)
    if entryAction then
        return entryAction
    end
    if comp.cmd then
        return function()
            local cmd = comp.cmd:gsub("^/", "")
            local slashKey
            for k, _ in pairs(SlashCmdList) do
                for i = 1, 10 do
                    local s = _G["SLASH_" .. k .. i]
                    if s and s:lower() == ("/" .. cmd):lower() then
                        slashKey = k
                        break
                    end
                end
                if slashKey then break end
            end
            if slashKey then
                SlashCmdList[slashKey]("")
            end
        end
    end
    return nil
end

local enhancedPool = {}

local function PaintLauncher(btn, hovered)
    local design = OneWoW_GUI:GetIconSlot(btn.designSlot)
    if btn._addon then
        OneWoW:ApplyFeatureIconAlert(btn._icon, btn._addon)
        if OneWoW:FeatureIconHasAlert(btn._addon) then design = nil end
    end
    local size = btn:GetWidth()
    local canvas = OneWoW_GUI:ApplyIconDesign(btn, design, hovered and size * 1.12 or size, nil, hovered)
    btn._icon:SetShown(not canvas)
end

local function AddEnhancedButton(comp, action)
    local info = OneWoW:GetFeatureIcon(comp.addon)
    local texture, atlas
    if comp.name == "Core" or not comp.addon then
        texture = OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
    elseif info and info.atlas then
        atlas = info.atlas
    else
        texture = (info and info.texture) or OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme"))
    end
    local id = comp.addon or comp.name
    local btn = enhancedPool[id]
    if not btn then
        btn = OneWoW_GUI:CreateRoundIcon(containerFrame, { size = 28, texture = texture, atlas = atlas })
        enhancedPool[id] = btn
        btn.designSlot = "qol:collector:" .. id
    else
        btn:SetRoundIcon({ texture = texture, atlas = atlas })
    end
    btn._addon = comp.addon

    btn:SetScript("OnEnter", function(self)
        PaintLauncher(self, true)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(comp.name, 1, 0.82, 0, true)
        if comp.ver and comp.ver ~= "" then
            GameTooltip:AddLine("v" .. comp.ver, 0.7, 0.7, 0.7)
        end
        if comp.cmd then
            GameTooltip:AddLine(comp.cmd, 0.5, 0.5, 0.6)
        end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function(self)
        PaintLauncher(self, false)
        GameTooltip:Hide()
    end)

    btn:SetScript("OnClick", function()
        -- Suite tiles resolve on click. This row is built during QoL login,
        -- before later units call RegisterMinimap. A handler saved at build
        -- time is a slash scan that returns without opening anything.
        local clickAction = action or GetCompanionAction(comp)
        local click = OneWoW:ResolveFeatureIconClick(comp.addon, clickAction, true)
        if click then
            click()
        else
            OneWoW.UI:Toggle("home")
        end
    end)

    table.insert(enhancedRow, btn)
end

local ENHANCED_TILE_SETTINGS = "settings"
local ENHANCED_TILE_PORTALS  = "portals"

local function EnhancedTileId(comp)
    if not comp then return nil end
    if comp.addon == ENHANCED_TILE_SETTINGS or comp.addon == ENHANCED_TILE_PORTALS then
        return comp.addon
    end
    return comp.addon or comp.name
end

local function IsEnhancedTileShown(id)
    if not id then return false end
    local v = GetSettings().enhancedTiles[id]
    if v == nil then return true end
    return v == true
end

function MinimapButtonsModule:IsEnhancedTileShown(id)
    return IsEnhancedTileShown(id)
end

function MinimapButtonsModule:SetEnhancedTileShown(id, shown)
    if not id then return end
    GetSettings().enhancedTiles[id] = shown and true or false
    self:Refresh()
end

-- Exclusive catalog: Core + every manifest load unit + Settings + Portals,
-- plus any loaded component that is not already on that list (except GUI).
function MinimapButtonsModule:GetEnhancedTileCatalog()
    local seen = {}
    local out = {}

    local function add(id, label, available)
        if not id or seen[id] then return end
        seen[id] = true
        out[#out + 1] = {
            id = id,
            label = label,
            available = available == true,
            shown = IsEnhancedTileShown(id),
        }
    end

    add("OneWoW", "Core", C_AddOns.IsAddOnLoaded("OneWoW"))

    for _, entry in ipairs(OneWoW.ModuleManifest) do
        local label = entry.display
        if entry.addon == "OneWoW_Mail" then
            label = MAIL_LABEL
        end
        add(entry.addon, label, C_AddOns.IsAddOnLoaded(entry.addon))
    end

    for _, comp in ipairs(OneWoW:GetLoadedComponents()) do
        if comp.name ~= "GUI" then
            add(EnhancedTileId(comp), comp.name, true)
        end
    end

    add(ENHANCED_TILE_SETTINGS, SETTINGS, true)
    add(ENHANCED_TILE_PORTALS, ns.L["PORTALS_SUBTAB"], C_AddOns.IsAddOnLoaded("OneWoW_QoL"))

    return out
end

local function AppendHubLaunchers()
    if IsEnhancedTileShown(ENHANCED_TILE_SETTINGS) then
        AddEnhancedButton({
            name  = SETTINGS,
            addon = ENHANCED_TILE_SETTINGS,
        }, function()
            OneWoW.UI:Toggle("settings")
        end)
    end
    if IsEnhancedTileShown(ENHANCED_TILE_PORTALS) then
        AddEnhancedButton({
            name  = ns.L["PORTALS_SUBTAB"],
            addon = ENHANCED_TILE_PORTALS,
        }, function()
            OneWoW.UI:Toggle("qol", "portals")
        end)
    end
end

local function BuildEnhancedRow()
    if not containerFrame then return end
    for _, btn in ipairs(enhancedRow) do
        btn:Hide()
    end
    wipe(enhancedRow)

    local companions = OneWoW:GetLoadedComponents()
    if not companions then return end

    enhancedBuiltCount = #companions

    for _, comp in ipairs(companions) do
        -- GUI and Core share the Home destination.
        if comp.name ~= "GUI" and IsEnhancedTileShown(EnhancedTileId(comp)) then
            AddEnhancedButton(comp)
        end
    end

    AppendHubLaunchers()
end

-- ─── Container Layout ───────────────────────────────────────────────────────

local function FilteredButtons()
    local filtered = {}
    local lower = searchFilter ~= "" and searchFilter:lower() or nil
    for _, btn in ipairs(collectedButtons) do
        if collectedMap[btn] ~= false then
            if not lower then
                table.insert(filtered, btn)
            else
                local name = btn:GetName() or ""
                if name:lower():find(lower, 1, true) then
                    table.insert(filtered, btn)
                end
            end
        end
    end
    return filtered
end

local addonIconPool = {}

local function PlainAddonTitle(title, name)
    local text = tostring(title or name or "")
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then text = name end
    return text
end

local function IsOneWoWAddon(name)
    return name == "OneWoW" or name:find("^OneWoW_") ~= nil or name:find("^OneWoW%-") ~= nil
end

local function IsChildAddon(name, installed)
    local parent = name:match("^(.-)[_%-]")
    return parent and parent ~= "" and parent ~= name and installed[parent] or false
end

local function ClickCollectedButton(frame)
    if not frame then return end
    local click = frame.GetScript and frame:GetScript("OnClick")
    if click then
        click(frame, "LeftButton", true)
        return
    end
    local up = frame.GetScript and frame:GetScript("OnMouseUp")
    if up then
        up(frame, "LeftButton")
    end
end

local function LauncherForAddon(addonName)
    local want = addonName:lower()
    local function matches(frame)
        local n = frame and frame.GetName and frame:GetName()
        if not n then return false end
        local ldb = n:match("^LibDBIcon10_(.+)$")
        if ldb and ldb:lower() == want then return true end
        return n:lower():find(want, 1, true) ~= nil
    end
    for _, frame in ipairs(collectedButtons) do
        if matches(frame) then return frame end
    end
    for frame in pairs(rememberedButtons) do
        if matches(frame) then return frame end
    end
end

local function TakeButtonArt(tex)
    if type(tex) ~= "table" or not tex.GetTexture then return nil end
    if tex.GetDrawLayer and tex:GetDrawLayer() == "HIGHLIGHT" then return nil end
    local val = tex:GetTexture()
    if not val or val == "" or ValueIsSecret(val) then return nil end
    return val, { tex:GetTexCoord() }
end

local function ButtonArt(frame)
    local art, coords = TakeButtonArt(frame.icon)
    if art then return art, coords end
    art, coords = TakeButtonArt(frame.Icon)
    if art then return art, coords end
    if frame.GetNormalTexture then
        art, coords = TakeButtonArt(frame:GetNormalTexture())
        if art then return art, coords end
    end
    for _, region in ipairs({ frame:GetRegions() }) do
        if region.IsObjectType and region:IsObjectType("Texture") then
            art, coords = TakeButtonArt(region)
            if art then return art, coords end
        end
    end
end

-- Live minimap art first, then the TOC icon the addon list uses.
local function AddonIconArt(addonName)
    local launcher = LauncherForAddon(addonName)
    if launcher then
        local art = ButtonArt(launcher)
        if art then
            return art, nil
        end
    end
    local texture = C_AddOns.GetAddOnMetadata(addonName, "IconTexture")
    local atlas = C_AddOns.GetAddOnMetadata(addonName, "IconAtlas")
    if texture and texture ~= "" then
        return texture, nil
    end
    if atlas and atlas ~= "" then
        return nil, atlas
    end
    return nil, nil
end

-- Good Addons draws every installed addon, including ones that are off.
-- This panel used to draw only grabbed minimap frames plus the OneWoW tile,
-- so Pawn, Shared Media, and disabled addons never appeared.
local function BuildAddonGridButtons()
    local installed = {}
    local count = C_AddOns.GetNumAddOns()
    for i = 1, count do
        local name = C_AddOns.GetAddOnInfo(i)
        if name then installed[name] = true end
    end

    local entries = {}
    local query = searchFilter ~= "" and searchFilter:lower() or nil
    for i = 1, count do
        local name, title, _, _, reason = C_AddOns.GetAddOnInfo(i)
        if name and not IsChildAddon(name, installed) and not IsOneWoWAddon(name) then
            local loaded = C_AddOns.IsAddOnLoaded(name) and true or false
            local lod = C_AddOns.IsAddOnLoadOnDemand(name)
            local disabled = reason == "DISABLED"
            if (loaded or not lod) and (not disabled or GetSettings().showDisabled) then
                local label = PlainAddonTitle(title, name)
                local notes = PlainAddonTitle(C_AddOns.GetAddOnMetadata(name, "Notes"), "")
                local version = C_AddOns.GetAddOnMetadata(name, "Version") or ""
                local blob = (label .. " " .. name):lower()
                if not query or blob:find(query, 1, true) then
                    entries[#entries + 1] = {
                        name = name,
                        label = label,
                        notes = notes,
                        version = version,
                        loaded = loaded,
                        disabled = disabled,
                    }
                end
            end
        end
    end
    sort(entries, function(a, b)
        if a.loaded ~= b.loaded then return a.loaded end
        return a.label:lower() < b.label:lower()
    end)

    for i = #entries + 1, #addonIconPool do
        addonIconPool[i]:Hide()
    end

    local buttons = {}
    for i, entry in ipairs(entries) do
        local texture, atlas = AddonIconArt(entry.name)
        local off = not entry.loaded
        local btn = addonIconPool[i]
        local iconOptions = {
            size = 34,
            texture = (texture and texture ~= "") and texture or nil,
            atlas = (atlas and atlas ~= "") and atlas or nil,
            desaturate = off,
            alpha = off and 0.45 or 1,
        }
        if not btn then
            btn = OneWoW_GUI:CreateRoundIcon(containerFrame, iconOptions)
            addonIconPool[i] = btn
        else
            btn:SetRoundIcon(iconOptions)
        end
        btn._owFlyRaw = false
        btn._addonName = entry.name
        local function BindAddonIcon(entry, off)
            btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            btn:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(entry.label, 1, 0.82, 0)
                if entry.version ~= "" then
                    GameTooltip:AddLine(entry.version, 0.7, 0.7, 0.7)
                end
                if entry.notes ~= "" then
                    local notes = entry.notes
                    if #notes > 160 then
                        notes = notes:sub(1, 157) .. "..."
                    end
                    GameTooltip:AddLine(notes, 1, 1, 1, true)
                end
                if entry.disabled then
                    GameTooltip:AddLine(L["MMBTNS_ADDON_OFF"], 0.85, 0.65, 0.2)
                elseif entry.loaded then
                    GameTooltip:AddLine(L["MMBTNS_ADDON_RUNNING"], 0.4, 0.8, 0.4)
                    if LauncherForAddon(entry.name) then
                        GameTooltip:AddLine(L["MMBTNS_ADDON_CLICK"], 0.6, 0.6, 0.6)
                    end
                else
                    GameTooltip:AddLine(L["MMBTNS_ADDON_NOT_RUNNING"], 0.6, 0.6, 0.6)
                end
                GameTooltip:AddLine(L["MMBTNS_ADDON_RIGHT"], 0.6, 0.6, 0.6)
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
            btn:SetScript("OnClick", function(self, button)
                if button == "RightButton" then
                    local entries = {
                        { kind = "title", label = entry.label },
                    }
                    if entry.disabled then
                        tinsert(entries, { label = ENABLE, action = function()
                            C_AddOns.EnableAddOn(entry.name)
                            print("|cFFFFD100OneWoW QoL:|r " .. L["MMBTNS_ADDON_AFTER_RELOAD"])
                            MinimapButtonsModule:LayoutContainer()
                        end })
                    else
                        tinsert(entries, { label = DISABLE, action = function()
                            C_AddOns.DisableAddOn(entry.name)
                            print("|cFFFFD100OneWoW QoL:|r " .. L["MMBTNS_ADDON_AFTER_RELOAD"])
                            MinimapButtonsModule:LayoutContainer()
                        end })
                    end
                    OneWoW_GUI:ShowContextMenu(self, entries)
                    return
                end
                if off then return end
                ClickCollectedButton(LauncherForAddon(entry.name))
            end)
        end
        BindAddonIcon(entry, off)
        btn:Show()
        buttons[#buttons + 1] = btn
    end
    return buttons
end

local function ApplyPanelChrome()
    if not containerFrame then return end
    local show = GetSettings().showPanel ~= false
    local chrome = containerFrame._roundChrome
    if chrome then
        if chrome.surface then chrome.surface:SetShown(show) end
        if chrome.shadow then chrome.shadow:SetShown(show) end
        if chrome.box then chrome.box:SetShown(show) end
    end
    if containerFrame._divider and not show then
        containerFrame._divider:Hide()
    end
end

function MinimapButtonsModule:LayoutContainer()
    if not containerFrame then return end
    if fanExpanded then
        if not fanClosing then
            LayoutFan(false)
        end
        return
    end
    _layouting = true
    local s = GetSettings()
    local btnSize = s.buttonSize
    local spacing = s.buttonSpacing
    local maxCols = s.maxColumns
    local maxRows = s.maxRows

    wipe(lastFlyButtons)

    for _, btn in ipairs(collectedButtons) do
        if btn.db and btn.db.hide then
            collectedMap[btn] = false
        else
            collectedMap[btn] = true
        end
        RawHide(btn)
    end

    local visibleButtons = FilteredButtons()
    local totalCount = #visibleButtons + (s.enhancedMenu and #enhancedRow or 0)

    if maxRows == 1 and maxCols == 1 and totalCount > 1 then
        s.maxRows = 0
        maxRows = 0
        print("|cFFFFD100OneWoW QoL:|r " .. (L["MMBTNS_1X1_WARNING"]))
    end

    local yOff = 0
    local maxW = 0

    if s.enhancedMenu and #enhancedRow > 0 then
        -- Same cell size and column count as the collected grid so Max Columns
        -- applies to the OneWoW row. A fixed 28px pitch left an empty last
        -- column once the panel grew to the collected-button width.
        local owSize = btnSize
        local owSpacing = spacing
        local owCols = math.min(#enhancedRow, maxCols)
        local owRows = math.ceil(#enhancedRow / owCols)

        for i, btn in ipairs(enhancedRow) do
            local row = math.floor((i - 1) / owCols)
            local col = (i - 1) % owCols
            local x = 4 + col * (owSize + owSpacing)
            local y = -(4 + yOff + row * (owSize + owSpacing))
            btn._owFlyX, btn._owFlyY, btn._owFlyRaw = x, y, false
            btn:ClearAllPoints()
            btn:SetSize(owSize, owSize)
            btn:SetPoint("TOPLEFT", containerFrame, "TOPLEFT", x, y)
            PaintLauncher(btn, false)
            if openingFly then
                btn:SetAlpha(0)
            else
                btn:SetAlpha(1)
            end
            btn:Show()
            lastFlyButtons[#lastFlyButtons + 1] = btn
        end

        local owWidth = owCols * (owSize + owSpacing) - owSpacing + 8
        if owWidth > maxW then maxW = owWidth end
        yOff = yOff + owRows * (owSize + owSpacing) + 2

        if not containerFrame._divider then
            containerFrame._divider = containerFrame:CreateTexture(nil, "ARTWORK")
            containerFrame._divider:SetHeight(1)
        end
        local div = containerFrame._divider
        div:ClearAllPoints()
        div:SetPoint("TOPLEFT", containerFrame, "TOPLEFT", 4, -(4 + yOff))
        div:SetPoint("TOPRIGHT", containerFrame, "TOPRIGHT", -4, -(4 + yOff))
        div:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
        div:Show()
        yOff = yOff + 4
    else
        for _, btn in ipairs(enhancedRow) do btn:Hide() end
        if containerFrame._divider then containerFrame._divider:Hide() end
    end

    local showSearch = C_AddOns.GetNumAddOns() > 12 or #collectedButtons > 12 or searchFilter ~= ""
    if showSearch then
        if not searchBox then
            searchBox = OneWoW_GUI:CreateEditBox(containerFrame, {
                width = 140,
                height = 26,
                placeholderText = L["SEARCH"],
                maxLetters = 30,
                showClear = false,
                textInsets = { 4, 4, 0, 0 },
                onTextChanged = function(text)
                    searchFilter = text or ""
                    MinimapButtonsModule:LayoutContainer()
                end,
                onEscapePressed = function(myself)
                    myself:SetText("")
                end,
            })
            searchBox:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
            searchBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        end

        searchBox:ClearAllPoints()
        searchBox:SetPoint("TOPLEFT", containerFrame, "TOPLEFT", 4, -(4 + yOff))
        searchBox:SetPoint("TOPRIGHT", containerFrame, "TOPRIGHT", -4, -(4 + yOff))
        searchBox:Show()
        yOff = yOff + 34
    else
        if searchBox then
            searchBox:Hide()
            searchFilter = ""
        end
    end

    local addonButtons = BuildAddonGridButtons()
    local gridButtons = #addonButtons > 0 and addonButtons or visibleButtons
    local cols = math.min(#gridButtons, maxCols)
    if cols < 1 then cols = 1 end
    local rows = math.ceil(#gridButtons / cols)
    if maxRows > 0 and rows > maxRows then rows = maxRows end
    local maxVisible = cols * rows

    for i, btn in ipairs(gridButtons) do
        if i <= maxVisible then
            local row = math.floor((i - 1) / cols)
            local col = (i - 1) % cols
            local bSize = btnSize
            local x = 4 + col * (bSize + spacing)
            local y = -(4 + yOff + row * (bSize + spacing))
            local raw = btn._owFlyRaw ~= false and not btn._addonName
            btn._owFlyX, btn._owFlyY, btn._owFlyRaw = x, y, raw
            btn:SetSize(bSize, bSize)
            if raw then
                RawSetParent(btn, containerFrame)
                RawClearAllPoints(btn)
                RawSetPoint(btn, "TOPLEFT", containerFrame, "TOPLEFT", x, y)
                PinCollectedStacking(btn)
                if openingFly then
                    RawSetAlpha(btn, 0)
                end
                RawShow(btn)
            else
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", containerFrame, "TOPLEFT", x, y)
                if openingFly then
                    btn:SetAlpha(0)
                else
                    btn:SetAlpha(1)
                end
                btn:Show()
            end
            lastFlyButtons[#lastFlyButtons + 1] = btn
        elseif btn._addonName then
            btn:Hide()
        end
    end

    local gridW = cols * (btnSize + spacing) - spacing + 8
    if gridW > maxW then maxW = gridW end
    local gridH = rows * (btnSize + spacing) - spacing

    local totalH = yOff + gridH + 8
    if totalH < 20 then totalH = 20 end
    if maxW < 40 then maxW = 40 end

    containerFrame:SetSize(maxW, totalH)
    ApplyPanelChrome()
    _layouting = false
end

-- ─── Container Frame ────────────────────────────────────────────────────────

local function CreateContainer()
    if containerFrame then return end

    containerFrame = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_QoL_MMBtnContainer",
        width = 100,
        height = 100,
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
        role = "menu",
        shadow = true,
    })
    containerFrame:SetFrameStrata(CONTAINER_STRATA)
    containerFrame:SetFrameLevel(CONTAINER_LEVEL)
    containerFrame:SetClampedToScreen(true)
    containerFrame:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
    containerFrame:Hide()
end

local function PositionContainer()
    if not containerFrame or not hubButton then return end
    local s = GetSettings()
    containerFrame:ClearAllPoints()
    local dir = s.growDirection or "down"
    if dir == "up" then
        containerFrame:SetPoint("BOTTOMLEFT", hubButton, "TOPLEFT", 0, 4)
    elseif dir == "left" then
        containerFrame:SetPoint("TOPRIGHT", hubButton, "TOPLEFT", -4, 0)
    elseif dir == "right" then
        containerFrame:SetPoint("TOPLEFT", hubButton, "TOPRIGHT", 4, 0)
    else
        containerFrame:SetPoint("TOPLEFT", hubButton, "BOTTOMLEFT", 0, -4)
    end
end

local function StopFly()
    flyToken = flyToken + 1
    flyDriver:SetScript("OnUpdate", nil)
end

local function EaseOut(p)
    local inv = 1 - p
    return 1 - inv * inv * inv
end

-- Hub center expressed as the button's TOPLEFT inside the collector panel.
local function HubTopLeft(size)
    if not hubButton or not containerFrame then return nil end
    local hx, hy = hubButton:GetCenter()
    local left, top = containerFrame:GetLeft(), containerFrame:GetTop()
    if not hx or not hy or not left or not top then return nil end
    if ValueIsSecret(hx) or ValueIsSecret(hy) or ValueIsSecret(left) or ValueIsSecret(top) then
        return nil
    end
    local scale = containerFrame:GetEffectiveScale()
    if not scale or scale == 0 or ValueIsSecret(scale) then return nil end
    local cx = (hx - left) / scale
    local cy = (hy - top) / scale
    return cx - size / 2, cy + size / 2
end

local function PlaceFlyButton(btn, x, y)
    if btn._owFlyRaw then
        RawClearAllPoints(btn)
        RawSetPoint(btn, "TOPLEFT", containerFrame, "TOPLEFT", x, y)
    else
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", containerFrame, "TOPLEFT", x, y)
    end
end

local function ButtonFlyScale(btn, p)
    if not btn._owFlyRaw then return end
    local base = (GetSettings().buttonScale or 10) / 10
    RawSetScale(btn, base * (0.55 + 0.45 * p))
end

local function FinishFlyButton(btn)
    PlaceFlyButton(btn, btn._owFlyX or 0, btn._owFlyY or 0)
    if btn._owFlyRaw then
        RawSetAlpha(btn, 1)
        ApplyCollectedButtonScale(btn)
        PinCollectedStacking(btn)
        RawShow(btn)
    else
        btn:SetAlpha(1)
        btn:Show()
    end
end

-- Buttons leave the hub and settle into the grid the player already chose
-- (columns, spacing, grow direction). Closing runs the same path backward.
local function FlyButtons(towardHub, onDone)
    local jobs = {}
    for i, btn in ipairs(lastFlyButtons) do
        if btn and btn._owFlyX then
            local size = btn:GetWidth() or 0
            if ValueIsSecret(size) then size = 0 end
            local hx, hy = HubTopLeft(size > 0 and size or 34)
            if not hx then
                StopFly()
                for _, doneBtn in ipairs(lastFlyButtons) do
                    FinishFlyButton(doneBtn)
                end
                if onDone then onDone() end
                return
            end
            local x1, y1 = btn._owFlyX, btn._owFlyY
            local x0, y0 = hx, hy
            if towardHub then
                x0, y0, x1, y1 = x1, y1, hx, hy
            end
            jobs[#jobs + 1] = {
                btn = btn,
                x0 = x0, y0 = y0, x1 = x1, y1 = y1,
                delay = 0,
                dur = 0.28,
            }
        end
    end
    if #jobs == 0 then
        if onDone then onDone() end
        return
    end
    StopFly()
    local token = flyToken
    local elapsed = 0
    flyDriver:SetScript("OnUpdate", function(_, dt)
        if token ~= flyToken then return end
        elapsed = elapsed + dt
        local allDone = true
        for _, job in ipairs(jobs) do
            local t = elapsed - job.delay
            local p
            if t < 0 then
                allDone = false
                p = 0
            elseif t >= job.dur then
                p = 1
            else
                allDone = false
                p = EaseOut(t / job.dur)
            end
            local showP = towardHub and (1 - p) or p
            PlaceFlyButton(job.btn, job.x0 + (job.x1 - job.x0) * p, job.y0 + (job.y1 - job.y0) * p)
            ButtonFlyScale(job.btn, showP)
            if job.btn._owFlyRaw then
                RawSetAlpha(job.btn, showP)
                RawShow(job.btn)
            else
                job.btn:SetAlpha(showP)
                job.btn:Show()
            end
        end
        if allDone then
            flyDriver:SetScript("OnUpdate", nil)
            for _, job in ipairs(jobs) do
                if not towardHub then
                    FinishFlyButton(job.btn)
                end
            end
            if onDone then onDone() end
        end
    end)
end

-- ─── Fan layout ─────────────────────────────────────────────────────────────

local function EnsureFanHover(btn)
    if not btn or btn._owFanHover then
        return
    end
    btn._owFanHover = true
    btn:HookScript("OnEnter", NoteFanHover)
    btn:HookScript("OnLeave", NoteFanLeave)
end

local function IconsForFan()
    CreateContainer()
    searchFilter = ""
    if searchBox then
        searchBox:SetText("")
    end
    local list = {}
    local s = GetSettings()
    local companions = OneWoW:GetLoadedComponents()
    if #enhancedRow == 0 or (companions and enhancedBuiltCount ~= #companions) then
        BuildEnhancedRow()
    end
    if s.fanOneWoW ~= false then
        for _, btn in ipairs(enhancedRow) do
            list[#list + 1] = btn
        end
    else
        -- Turning the OneWoW row off still leaves the suite Home icon.
        local coreBtn
        for _, btn in ipairs(enhancedRow) do
            if btn._addon == "OneWoW" then
                coreBtn = btn
                break
            end
        end
        if not coreBtn then
            AddEnhancedButton({ name = "Core", addon = "OneWoW" })
            coreBtn = enhancedRow[#enhancedRow]
        end
        if coreBtn then
            list[#list + 1] = coreBtn
        end
    end
    local addons = BuildAddonGridButtons()
    for _, btn in ipairs(addons) do
        list[#list + 1] = btn
    end
    return list
end

local FAN_DIR_ANGLE = {
    right = 0,
    up = math.pi / 2,
    left = math.pi,
    down = -math.pi / 2,
}

local function ResolveFanDirection()
    local dir = GetSettings().fanDirection or "auto"
    if dir ~= "auto" and FAN_DIR_ANGLE[dir] then
        return dir
    end
    if not hubButton then
        return "left"
    end
    local hx, hy = hubButton:GetCenter()
    local ux, uy = UIParent:GetCenter()
    if not hx or not hy or not ux or not uy
        or ValueIsSecret(hx) or ValueIsSecret(hy)
        or ValueIsSecret(ux) or ValueIsSecret(uy) then
        return "left"
    end
    local dx, dy = ux - hx, uy - hy
    if math.abs(dx) >= math.abs(dy) then
        return dx >= 0 and "right" or "left"
    end
    return dy >= 0 and "up" or "down"
end

local function FanArcWidth()
    if (GetSettings().fanShape or "fan") == "ring" then
        return math.pi * 2
    end
    return math.pi
end

local function FanHubClear(visual)
    return 22 + visual * 0.5 + 4
end

local function FanSlot(i, count, radius, dirAngle, arc)
    if count <= 1 then
        return math.cos(dirAngle) * radius, math.sin(dirAngle) * radius
    end
    local ring = arc >= (math.pi * 2 - 0.01)
    local start = ring and dirAngle or (dirAngle + arc / 2)
    local step = ring and (arc / count) or (arc / (count - 1))
    local angle = start - ((i - 1) * step)
    return math.cos(angle) * radius, math.sin(angle) * radius
end

local function FanSlots(count, visual, spacing)
    local slots = {}
    local dirAngle = FAN_DIR_ANGLE[ResolveFanDirection()] or math.pi
    local arc = FanArcWidth()
    local gap = visual + spacing
    local remaining = count
    local placed = 0
    local ring = 0
    local maxRadius = FanHubClear(visual)
    while remaining > 0 do
        local radius = FanHubClear(visual) + ring * gap
        local capacity
        if arc >= (math.pi * 2 - 0.01) then
            capacity = math.max(1, math.floor((2 * math.pi * radius) / gap))
        else
            capacity = math.max(1, math.floor((arc * radius) / gap) + 1)
        end
        local n = math.min(remaining, capacity)
        for i = 1, n do
            local x, y = FanSlot(i, n, radius, dirAngle, arc)
            slots[placed + i] = { x = x, y = y }
        end
        placed = placed + n
        remaining = remaining - n
        if radius > maxRadius then
            maxRadius = radius
        end
        ring = ring + 1
    end
    return slots, maxRadius
end

local function PlaceFanButton(btn, x, y)
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", hubButton, "CENTER", x, y)
end

local function ReadFanPoint(btn)
    local _, _, _, x, y = btn:GetPoint(1)
    if x == nil or y == nil or ValueIsSecret(x) or ValueIsSecret(y) then
        return nil
    end
    return x, y
end

local function PointerInFan()
    if hubButton and hubButton:IsMouseOver() then
        return true
    end
    for _, btn in ipairs(fanButtons) do
        if btn:IsShown() and btn:IsMouseOver() then
            return true
        end
    end
    if GameTooltip:IsShown() and GameTooltip:IsMouseOver() then
        return true
    end
    if not hubButton or fanRadius <= 0 then
        return false
    end
    local hx, hy = hubButton:GetCenter()
    if not hx or not hy or ValueIsSecret(hx) or ValueIsSecret(hy) then
        return false
    end
    local scale = hubButton:GetEffectiveScale()
    if not scale or scale == 0 or ValueIsSecret(scale) then
        return false
    end
    local cx, cy = GetCursorPosition()
    if ValueIsSecret(cx) or ValueIsSecret(cy) then
        return false
    end
    cx, cy = cx / scale, cy / scale
    local dx, dy = cx - hx, cy - hy
    return (dx * dx + dy * dy) <= (fanRadius * fanRadius)
end

local function ParkFanButton(btn)
    if not btn then
        return
    end
    btn:SetAlpha(1)
    btn:SetScale(1)
    if containerFrame then
        btn:SetParent(containerFrame)
    end
    btn:Hide()
end

local function ParkFanButtons()
    fanRadius = 0
    local list = fanButtons
    wipe(fanButtons)
    for _, btn in ipairs(list) do
        ParkFanButton(btn)
    end
    for _, btn in ipairs(enhancedRow) do
        if btn and btn:GetParent() == UIParent then
            ParkFanButton(btn)
        end
    end
    for _, btn in ipairs(addonIconPool) do
        if btn and btn:GetParent() == UIParent then
            ParkFanButton(btn)
        end
    end
    for _, btn in ipairs(collectedButtons) do
        if btn and btn._OneWoWMBBCollected and btn:GetParent() == UIParent then
            RawSetAlpha(btn, 1)
            ApplyCollectedButtonScale(btn)
            if containerFrame then
                RawSetParent(btn, containerFrame)
            end
            RawHide(btn)
        end
    end
end

local function StopFanWatch()
    if fanWatch then
        fanWatch:Cancel()
        fanWatch = nil
    end
end

-- Eases the fan icons between the hub and their slots. towardHub folds
-- them back; otherwise they fly out. onDone runs once the last slot settles.
local function FanProgress(x, y, tx, ty)
    local full = tx * tx + ty * ty
    if full <= 1 then
        return 0
    end
    local p = (x * tx + y * ty) / full
    if p < 0 then
        return 0
    end
    if p > 1 then
        return 1
    end
    return p
end

local function FlyFan(towardHub, onDone)
    local jobs = {}
    local fromHub = true
    for _, btn in ipairs(fanButtons) do
        if btn and btn._fanX then
            local cx, cy = ReadFanPoint(btn)
            local x0, y0, x1, y1
            if towardHub then
                x0 = cx or btn._fanX
                y0 = cy or btn._fanY
                x1, y1 = 0, 0
            else
                x0 = cx or 0
                y0 = cy or 0
                x1, y1 = btn._fanX, btn._fanY
            end
            local along = FanProgress(x0, y0, btn._fanX, btn._fanY)
            if along > 0.08 then
                fromHub = false
            end
            local remain
            if towardHub then
                remain = along
            else
                remain = 1 - along
            end
            if remain < 0.05 then
                remain = 0.05
            end
            jobs[#jobs + 1] = {
                btn = btn,
                x0 = x0, y0 = y0, x1 = x1, y1 = y1,
                startShow = along,
                delay = 0,
                dur = (towardHub and 0.16 or 0.2) * remain,
            }
        end
    end
    if fromHub and not towardHub and #jobs > 1 then
        local step = math.min(0.012, 0.08 / (#jobs - 1))
        for i, job in ipairs(jobs) do
            job.delay = (i - 1) * step
        end
    end
    if #jobs == 0 then
        if onDone then
            onDone()
        end
        return
    end
    StopFly()
    local token = flyToken
    local elapsed = 0
    ---@param dt number
    flyDriver:SetScript("OnUpdate", function(_, dt)
        if token ~= flyToken then
            return
        end
        elapsed = elapsed + dt
        local allDone = true
        for _, job in ipairs(jobs) do
            local t = elapsed - job.delay
            local p
            if t < 0 then
                allDone = false
                p = 0
            elseif t >= job.dur then
                p = 1
            else
                allDone = false
                p = EaseOut(t / job.dur)
            end
            local showP = towardHub and (job.startShow * (1 - p))
                or (job.startShow + (1 - job.startShow) * p)
            local x = job.x0 + (job.x1 - job.x0) * p
            local y = job.y0 + (job.y1 - job.y0) * p
            job.btn:Show()
            PlaceFanButton(job.btn, x, y)
            job.btn:SetAlpha(showP)
        end
        if allDone then
            flyDriver:SetScript("OnUpdate", nil)
            if not towardHub then
                for _, job in ipairs(jobs) do
                    PlaceFanButton(job.btn, job.btn._fanX or 0, job.btn._fanY or 0)
                    job.btn:Show()
                    job.btn:SetAlpha(1)
                end
            end
            if onDone then
                onDone()
            end
        end
    end)
end

LayoutFan = function(animate)
    if not hubButton then
        return
    end
    StopFly()
    local list = IconsForFan()
    local keep = {}
    wipe(fanButtons)
    for _, btn in ipairs(list) do
        fanButtons[#fanButtons + 1] = btn
        keep[btn] = true
        EnsureFanHover(btn)
    end
    for _, btn in ipairs(enhancedRow) do
        if btn and not keep[btn] then
            ParkFanButton(btn)
        end
    end
    for _, btn in ipairs(addonIconPool) do
        if btn and not keep[btn] then
            ParkFanButton(btn)
        end
    end
    if #fanButtons == 0 then
        fanRadius = 0
        if fanExpanded then
            CollapseFan(true)
        end
        return
    end

    local s = GetSettings()
    local btnSize = s.fanButtonSize or 30
    local spacing = s.fanButtonSpacing or 1
    local scale = (s.fanButtonScale or 10) / 10
    local visual = btnSize * scale
    local slots, radius = FanSlots(#fanButtons, visual, spacing)
    fanRadius = radius + visual * 0.5 + 8

    _layouting = true
    for i, btn in ipairs(fanButtons) do
        local slot = slots[i]
        local x, y = slot.x, slot.y
        btn._fanX, btn._fanY = x, y
        btn._owFanRound = true
        btn:SetSize(btnSize, btnSize)
        btn:SetScale(scale)
        btn:EnableMouse(true)
        local already = btn:GetParent() == UIParent
        if not already then
            btn:SetParent(UIParent)
        end
        btn:SetFrameStrata(CONTAINER_STRATA)
        btn:SetFrameLevel(CONTAINER_LEVEL + 8)
        if not animate then
            btn:SetAlpha(1)
            PlaceFanButton(btn, x, y)
        elseif not already then
            btn:SetAlpha(0)
            PlaceFanButton(btn, 0, 0)
        end
        btn:Show()
        if animate and not already then
            btn:SetAlpha(0)
            PlaceFanButton(btn, 0, 0)
        elseif animate then
            local cx, cy = ReadFanPoint(btn)
            local along = 0
            if cx then
                along = FanProgress(cx, cy, x, y)
            end
            btn:SetAlpha(along)
        end
    end
    _layouting = false
    if animate then
        FlyFan(false)
    end
end

local function CancelFanCollapseTimer()
    if fanCollapseTimer then
        fanCollapseTimer:Cancel()
        fanCollapseTimer = nil
    end
end

CollapseFan = function(immediate)
    if not fanExpanded and not fanClosing then
        return
    end
    CancelFanCollapseTimer()
    if immediate then
        StopFly()
        StopFanWatch()
        fanExpanded = false
        fanClosing = false
        ParkFanButtons()
        return
    end
    if fanClosing then
        return
    end
    fanClosing = true
    FlyFan(true, function()
        fanExpanded = false
        fanClosing = false
        StopFanWatch()
        ParkFanButtons()
    end)
end

ScheduleFanCollapse = function()
    if fanCollapseTimer or fanClosing or not fanExpanded then
        return
    end
    local delay = GetSettings().fanCloseDelay or 2
    fanCollapseTimer = C_Timer.NewTimer(delay, function()
        fanCollapseTimer = nil
        if not fanExpanded or fanClosing then
            return
        end
        if PointerInFan() then
            return
        end
        CollapseFan(false)
    end)
end

local function StartFanWatch()
    if fanWatch then
        return
    end
    fanWatch = C_Timer.NewTicker(0.1, function()
        if not fanExpanded then
            StopFanWatch()
            return
        end
        if PointerInFan() then
            CancelFanCollapseTimer()
            if fanClosing then
                ExpandFan()
            end
            return
        end
        if not fanClosing then
            ScheduleFanCollapse()
        end
    end)
end

ExpandFan = function()
    if not FanLayoutOn() or not hubButton then
        return
    end
    CancelFanCollapseTimer()
    if fanExpanded and not fanClosing then
        return
    end
    if #IconsForFan() == 0 then
        if fanExpanded then
            CollapseFan(true)
        end
        return
    end
    fanExpanded = true
    fanClosing = false
    if containerFrame and containerFrame:IsShown() then
        MinimapButtonsModule:CancelAutoCloseTimer()
        StopFly()
        containerFrame:Hide()
    end
    LayoutFan(true)
    if fanExpanded then
        StartFanWatch()
    end
end

NoteFanHover = function()
    if not FanLayoutOn() then
        return
    end
    CancelFanCollapseTimer()
    if fanClosing then
        ExpandFan()
    end
end

NoteFanLeave = function()
    if not FanLayoutOn() or not fanExpanded then
        return
    end
    ScheduleFanCollapse()
end

local function ShowContainer()
    if FanLayoutOn() then return end
    if not containerFrame then return end
    -- Units that finish loading after the collector enables are missing from
    -- the row until the component count changes. Click actions are resolved
    -- on click, so a tile built early still opens the window it registered.
    local companions = OneWoW:GetLoadedComponents()
    if GetSettings().enhancedMenu and companions
        and enhancedBuiltCount ~= #companions then
        BuildEnhancedRow()
    end
    ResetCollectedVisibilityMap()
    StopFly()
    PositionContainer()
    openingFly = true
    local s = GetSettings()
    -- Opening the collector is the player using it. Leave an explicit "no"
    -- alone; otherwise gather now so the panel is not an empty list.
    if s.collectConsent == nil and not s.collectNoAsk then
        MinimapButtonsModule:SetCollectConsent(true)
    else
        MinimapButtonsModule:CollectAll()
    end
    openingFly = false
    containerFrame:Show()
    FlyButtons(false)
    MinimapButtonsModule:StartAutoCloseTimer()
    C_Timer.After(0.2, function()
        MinimapButtonsModule:TryCollectPrompt(true)
    end)
end

local function HideContainer(immediate)
    if not containerFrame or not containerFrame:IsShown() then return end
    MinimapButtonsModule:CancelAutoCloseTimer()
    if immediate or #lastFlyButtons == 0 then
        StopFly()
        containerFrame:Hide()
        return
    end
    FlyButtons(true, function()
        containerFrame:Hide()
        for _, btn in ipairs(lastFlyButtons) do
            FinishFlyButton(btn)
        end
    end)
end

local function ToggleContainer()
    if not containerFrame then return end
    if containerFrame:IsShown() then
        HideContainer()
    else
        ShowContainer()
    end
end

-- ─── Auto-close ─────────────────────────────────────────────────────────────

function MinimapButtonsModule:StartAutoCloseTimer()
    self:CancelAutoCloseTimer()
    local s = GetSettings()
    if s.closeMode ~= "autoclose" then return end

    local delay = s.autoCloseDelay or 3
    autoCloseTimer = C_Timer.NewTimer(delay, function()
        if containerFrame and containerFrame:IsShown() then
            if not containerFrame:IsMouseOver() and not (hubButton and hubButton:IsMouseOver()) then
                HideContainer()
            else
                MinimapButtonsModule:StartAutoCloseTimer()
            end
        end
    end)
end

function MinimapButtonsModule:CancelAutoCloseTimer()
    if autoCloseTimer then
        autoCloseTimer:Cancel()
        autoCloseTimer = nil
    end
end

-- ─── Hub Button ─────────────────────────────────────────────────────────────

local function CreateHubButton()
    if hubButton then
        MinimapButtonsModule:UpdateIcon()
        hubButton:Show()
        return
    end

    hubButton = CreateFrame("Button", OWN_BUTTON_NAME, UIParent)
    hubButton:SetSize(36, 36)
    hubButton:SetFrameStrata(CONTAINER_STRATA)
    hubButton:SetFrameLevel(CONTAINER_LEVEL)
    hubButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local tex = hubButton:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(GetCurrentIcon())
    tex:SetAllPoints()
    hubButton.icon = tex
    hubButton._icon = tex
    hubButton.designSlot = "qol:collector:hub"
    PaintLauncher(hubButton, false)

    local badgeHost = OneWoW_GUI:CreateLayoutFrame(hubButton, {})
    badgeHost:SetAllPoints()
    badgeHost:SetFrameLevel(hubButton:GetFrameLevel() + 12)
    local badge = badgeHost:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    badge:SetPoint("BOTTOMRIGHT", 2, -2)
    badge:SetText("")
    hubButton.badge = badge

    hubButton:SetScript("OnEnter", function(self)
        PaintLauncher(self, true)
        if FanLayoutOn() then
            ExpandFan()
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(L["MMBTNS_TOOLTIP_LINE1"], 1, 0.82, 0)
        local count = #collectedButtons
        GameTooltip:AddLine(string.format(L["MMBTNS_TOOLTIP_BUTTONS"], count), 0.7, 0.7, 0.8)
        if FanLayoutOn() then
            GameTooltip:AddLine(L["MMBTNS_TOOLTIP_HINT_FAN"], 0.5, 0.5, 0.6)
        else
            GameTooltip:AddLine(L["MMBTNS_TOOLTIP_HINT"], 0.5, 0.5, 0.6)
        end
        GameTooltip:AddLine(L["MMBTNS_TOOLTIP_HINT_RIGHT"], 0.5, 0.5, 0.6)
        if not GetSettings().locked then
            GameTooltip:AddLine(L["MMBTNS_TOOLTIP_DRAG"], 0.5, 0.5, 0.6)
        end
        GameTooltip:Show()
    end)
    hubButton:SetScript("OnLeave", function(self)
        PaintLauncher(self, false)
        GameTooltip:Hide()
        NoteFanLeave()
    end)

    hubButton:SetScript("OnClick", function(self, button)
        if button == "LeftButton" then
            if FanLayoutOn() then
                ExpandFan()
            else
                ToggleContainer()
            end
        elseif button == "RightButton" then
            MinimapButtonsModule:ShowContextMenu(self)
        end
    end)

    OneWoW_GUI:BindWindowDrag(hubButton, {
        canStart = function() return not GetSettings().locked end,
        onStop = SaveHubPosition,
    })

    RestoreHubPosition()
    hubButton:Show()
end

function MinimapButtonsModule:UpdateIcon()
    if hubButton and hubButton.icon then
        hubButton.icon:SetTexture(GetCurrentIcon())
        PaintLauncher(hubButton, hubButton:IsVisible() and hubButton:IsMouseOver())
    end
    for _, btn in ipairs(enhancedRow) do
        PaintLauncher(btn, btn:IsVisible() and btn:IsMouseOver())
    end
end

function MinimapButtonsModule:UpdateBadge()
    if not hubButton or not hubButton.badge then return end
    local count = #collectedButtons
    if count > 0 then
        hubButton.badge:SetText(tostring(count))
    else
        hubButton.badge:SetText("")
    end
end

-- ─── Context Menu ───────────────────────────────────────────────────────────

function MinimapButtonsModule:ShowContextMenu(anchor)
    local s = GetSettings()
    OneWoW_GUI:ShowContextMenu(anchor, {
        { kind = "title", label = L["MMBTNS_TITLE"] },
        { label = s.locked and L["UNLOCK_POSITION"] or L["MMBTNS_CONTEXT_LOCK"], action = function()
            s.locked = not s.locked
        end },
        { label = L["MMBTNS_CONTEXT_REFRESH"], action = function()
            MinimapButtonsModule:CollectAll()
        end },
        { label = L["OPEN_SETTINGS"], action = function()
            MinimapButtonsModule:OpenSettings()
        end },
    })
end

function MinimapButtonsModule:OpenSettings()
    if ns.UI and ns.UI.SelectFeature then
        ns.UI.SelectFeature("minimapbuttons")
    end
end

-- ─── Theme Update ───────────────────────────────────────────────────────────

function MinimapButtonsModule:ApplyTheme()
    if containerFrame then
        containerFrame:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
        containerFrame:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
        ApplyPanelChrome()
    end
    if containerFrame and containerFrame._divider then
        containerFrame._divider:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    end
    if searchBox then
        searchBox:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
        searchBox:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
        searchBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    end
end

-- LibDBIcon hooks Minimap OnEnter/OnLeave to fade showOnMouseover buttons.
-- Register after that library so we run last and re-pin collected icons.
local function RegisterMinimapFadeHooks()
    if _minimapFadeHooks then return end
    _minimapFadeHooks = true
    Minimap:HookScript("OnEnter", PinAllCollectedLibDBIconFades)
    Minimap:HookScript("OnLeave", PinAllCollectedLibDBIconFades)
end

-- ─── Collect prompt ─────────────────────────────────────────────────────────
-- New profiles are asked before addon buttons leave the minimap. collectConsent
-- nil = not asked, true = collect, false = leave them on the minimap.
-- collectNoAsk skips the prompt. People who already had collector data are
-- marked consent true in NoteCollectConsent and never see this.

local collectPrompt
local HideCollectPrompt
local COLLECT_ASK_AGAIN = 30 * 60
local PROMPT_NAME = "OneWoW_QoL_MMBtnCollectPrompt"
local BUSY_FRAMES = {
    "SettingsPanel",
    "GameMenuFrame",
    "AddonList",
    "KeyBindingFrame",
    "MacroFrame",
    "HelpFrame",
}

local function BlizzardWindowOpen()
    for _, name in ipairs(BUSY_FRAMES) do
        local frame = _G[name]
        if frame and not frame:IsForbidden() and frame:IsShown() then
            return true
        end
    end
    return false
end

function MinimapButtonsModule:CollectPromptButtons()
    self:DiscoverButtons()
    local out = {}
    local s = GetSettings()
    for name, info in pairs(s.buttons) do
        if info.seen and info.pref == "mini" then
            local frame = FindButtonFrame(name)
            if frame and not (frame.db and frame.db.hide) then
                out[#out + 1] = frame
            end
        end
    end
    sort(out, function(a, b)
        return (a:GetName() or "") < (b:GetName() or "")
    end)
    return out
end

local function FitCollectPromptHeight(prompt)
    local bodyH = math.max(28, prompt.body:GetStringHeight() or 0)
    local buttonH = math.max(prompt.collectBtn:GetHeight(), prompt.laterBtn:GetHeight(), prompt.neverBtn:GetHeight())
    prompt:SetHeight(1 + prompt.titleBar:GetHeight() + 6 + bodyH + prompt.iconsH + 10 + buttonH + 12)
end

local function SizeCollectPrompt(prompt)
    local buttonsW = 38 + prompt.collectBtn:GetWidth() + prompt.laterBtn:GetWidth()
    if prompt.neverBtn:IsShown() then
        buttonsW = buttonsW + prompt.neverBtn:GetWidth()
    end
    local width = math.max(320, buttonsW)
    prompt:SetWidth(width)
    prompt.body:SetWidth(width - 24)
    FitCollectPromptHeight(prompt)
end

local function EnsureCollectPrompt()
    if collectPrompt then return collectPrompt end

    local dialog = OneWoW_GUI:CreateDialog({
        name = PROMPT_NAME,
        title = L["MMBTNS_PROMPT_TITLE"],
        width = 320,
        height = 160,
        movable = false,
        relayout = function()
            if collectPrompt:IsShown() then SizeCollectPrompt(collectPrompt) end
        end,
    })
    local prompt = dialog.frame
    prompt.titleBar = dialog.titleBar

    local body = OneWoW_GUI:CreateFS(prompt, 12)
    OneWoW_GUI:BindThemeColor(body, "text", "TEXT_SECONDARY")
    body:SetPoint("TOPLEFT", dialog.contentFrame, "TOPLEFT", 11, -6)
    body:SetJustifyH("LEFT")
    body:SetWordWrap(true)
    body:SetSpacing(2)
    prompt.body = body

    prompt.icons = {}
    prompt.iconsH = 0

    local collectBtn = OneWoW_GUI:CreateFitTextButton(prompt, {
        text = L["MMBTNS_PROMPT_COLLECT"],
        height = 24,
        minWidth = 72,
        paddingX = 16,
    })
    collectBtn:SetPoint("BOTTOMRIGHT", -12, 12)
    collectBtn:SetScript("OnClick", function()
        MinimapButtonsModule:SetCollectConsent(true)
    end)
    prompt.collectBtn = collectBtn

    local laterBtn = OneWoW_GUI:CreateFitTextButton(prompt, {
        text = L["MMBTNS_PROMPT_LATER"],
        height = 24,
        minWidth = 72,
        paddingX = 16,
    })
    laterBtn:SetPoint("RIGHT", collectBtn, "LEFT", -6, 0)
    laterBtn:SetScript("OnClick", function()
        HideCollectPrompt("later")
    end)
    prompt.laterBtn = laterBtn

    local neverBtn = OneWoW_GUI:CreateFitTextButton(prompt, {
        text = L["MMBTNS_PROMPT_NEVER"],
        height = 24,
        minWidth = 40,
        paddingX = 12,
    })
    neverBtn:SetPoint("BOTTOMLEFT", 12, 12)
    neverBtn:SetScript("OnClick", function()
        GetSettings().collectNoAsk = true
        HideCollectPrompt("choice")
        print("|cFFFFD100OneWoW QoL:|r " .. L["MMBTNS_PROMPT_SETTINGS_HINT"])
    end)
    prompt.neverBtn = neverBtn

    dialog.titleBar:HookScript("OnSizeChanged", function()
        if prompt:IsShown() then FitCollectPromptHeight(prompt) end
    end)
    prompt:HookScript("OnHide", function(self)
        local reason = self._reason or "later"
        self._reason = nil
        if reason == "pause" then
            if not self._inside then
                MinimapButtonsModule._askedCollectHere = nil
            end
            MinimapButtonsModule._promptWaiting = true
            return
        end
        if reason == "later" then
            GetSettings().collectAskAt = time() + COLLECT_ASK_AGAIN
            MinimapButtonsModule._askedCollectHere = true
        end
    end)

    collectPrompt = prompt
    return prompt
end

HideCollectPrompt = function(reason)
    if not collectPrompt or not collectPrompt:IsShown() then return end
    collectPrompt._reason = reason or "later"
    collectPrompt:Hide()
end

function MinimapButtonsModule:SetCollectConsent(on)
    local s = GetSettings()
    s.collectConsent = on and true or false
    if on then
        s.collectNoAsk = nil
    end
    HideCollectPrompt("choice")
    self:CollectAll()
    local refresh = self._refreshCustomDetail
    if refresh then
        C_Timer.After(0, refresh)
    end
end

local function LayoutCollectPrompt(prompt, buttons)
    local count = #buttons
    prompt.titleBar:SetTitle(L["MMBTNS_PROMPT_TITLE"])
    prompt.neverBtn:SetShown((GetSettings().collectPromptCount or 0) > 1)
    if count == 1 then
        prompt.body:SetText(string.format(L["MMBTNS_PROMPT_ASK_ONE"], count))
    else
        prompt.body:SetText(string.format(L["MMBTNS_PROMPT_ASK_MANY"], count))
    end

    local shown = math.min(count, 22)
    local per, size, gap = 11, 18, 3
    for i = 1, shown do
        local icon = prompt.icons[i]
        if not icon then
            icon = prompt:CreateTexture(nil, "ARTWORK")
            icon:SetSize(size, size)
            prompt.icons[i] = icon
        end
        local art, coords = ButtonArt(buttons[i])
        if art then
            icon:SetTexture(art)
            if coords and #coords >= 4 then
                icon:SetTexCoord(unpack(coords))
            else
                icon:SetTexCoord(0, 1, 0, 1)
            end
        else
            icon:SetColorTexture(0.2, 0.2, 0.2, 1)
            icon:SetTexCoord(0, 1, 0, 1)
        end
        local col = (i - 1) % per
        local row = math.floor((i - 1) / per)
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", prompt.body, "BOTTOMLEFT", col * (size + gap), -8 - row * (size + gap))
        icon:Show()
    end
    for i = shown + 1, #prompt.icons do
        prompt.icons[i]:Hide()
    end

    local rows = shown > 0 and math.ceil(shown / per) or 0
    prompt.iconsH = rows > 0 and (8 + rows * size + (rows - 1) * gap) or 0
    SizeCollectPrompt(prompt)
end

function MinimapButtonsModule:ShowCollectPrompt(buttons, inside)
    if not hubButton then return end
    local prompt = EnsureCollectPrompt()
    prompt._inside = inside and true or false
    prompt._reason = nil
    local s = GetSettings()
    s.collectPromptCount = (s.collectPromptCount or 0) + 1
    LayoutCollectPrompt(prompt, buttons)
    local anchor = (inside and containerFrame and containerFrame:IsShown()) and containerFrame or hubButton
    local panelOpen = inside and containerFrame and containerFrame:IsShown()
    prompt:ClearAllPoints()
    local cx = anchor:GetCenter()
    -- Settings has no collector panel to sit beside, so the question is centered.
    if (inside and not panelOpen) or not cx or ValueIsSecret(cx) then
        prompt:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    elseif cx > UIParent:GetWidth() / 2 then
        prompt:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -8, 0)
    else
        prompt:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, 0)
    end
    prompt:Show()
    C_Timer.After(0, function()
        if prompt:IsShown() then
            LayoutCollectPrompt(prompt, buttons)
        end
    end)
end

function MinimapButtonsModule:TryCollectPrompt(forceInside)
    local s = GetSettings()
    if s.collectConsent ~= nil or s.collectNoAsk then
        self._promptWaiting = false
        return
    end
    if not hubButton or not hubButton:IsShown() then
        self._promptWaiting = true
        return
    end
    if OneWoW.Restriction.IsInCombat() or BlizzardWindowOpen() then
        self._promptWaiting = true
        return
    end
    if collectPrompt and collectPrompt:IsShown() then
        return
    end
    local inside = forceInside or (containerFrame and containerFrame:IsShown())
    if inside then
        if time() < (s.collectAskAt or 0) then
            return
        end
    elseif self._askedCollectHere then
        return
    end
    local buttons = self:CollectPromptButtons()
    if #buttons == 0 then
        return
    end
    if not inside then
        self._askedCollectHere = true
    end
    self._promptWaiting = false
    self:ShowCollectPrompt(buttons, inside)
end

-- ─── Lifecycle ──────────────────────────────────────────────────────────────

function MinimapButtonsModule:OnEnable()
    CreateContainer()
    CreateHubButton()

    if GetSettings().enhancedMenu then
        BuildEnhancedRow()
    end

    self:RegisterEvents()
    RegisterMinimapFadeHooks()

    C_Timer.After(0, function() self:CollectAll() end)
    C_Timer.After(1, function() self:CollectAll() end)
    C_Timer.After(3, function() self:CollectAll() end)
    C_Timer.After(8, function() self:CollectAll() end)
    C_Timer.After(6, function() self:TryCollectPrompt() end)
    if not self._collectPromptTicker then
        self._collectPromptTicker = C_Timer.NewTicker(30, function()
            self:TryCollectPrompt()
        end)
    end

    local libDBIcon = LibStub and LibStub("LibDBIcon-1.0", true)
    if libDBIcon and libDBIcon.RegisterCallback then
        libDBIcon.RegisterCallback(self, "LibDBIcon_IconCreated", function()
            C_Timer.After(0.2, function() self:CollectAll() end)
        end)
    end

    OneWoW_GUI:RegisterSettingsCallback("OnThemeChanged", self, function()
        MinimapButtonsModule:ApplyTheme()
    end)
    OneWoW_GUI:RegisterSettingsCallback("OnIconThemeChanged", self, function()
        MinimapButtonsModule:UpdateIcon()
    end)

    local alertEvent = OneWoW:GetFeatureIconAlertEvent()
    EventRegistry:UnregisterCallback(alertEvent, self)
    EventRegistry:RegisterCallback(alertEvent, function()
        for _, btn in ipairs(enhancedRow) do
            PaintLauncher(btn, btn:IsVisible() and btn:IsMouseOver())
        end
    end, self)
end

function MinimapButtonsModule:OnDisable()
    EventRegistry:UnregisterCallback(OneWoW:GetFeatureIconAlertEvent(), self)
    if self._collectPromptTicker then
        self._collectPromptTicker:Cancel()
        self._collectPromptTicker = nil
    end
    HideCollectPrompt("choice")
    if self._eventFrame then
        self._eventFrame:UnregisterAllEvents()
    end

    SyncLibDBIconRadiusToMinimapShape()
    ClearProxies()
    for _, btn in ipairs(collectedButtons) do
        UncollectButton(btn)
    end
    wipe(collectedButtons)
    wipe(collectedNames)
    wipe(collectedMap)

    -- Disabling the feature must release every button we were hiding —
    -- otherwise icons stay invisible until the user notices and re-enables.
    local hiddenCopy = {}
    for btn in pairs(hiddenButtons) do
        hiddenCopy[#hiddenCopy + 1] = btn
    end
    for _, btn in ipairs(hiddenCopy) do
        UnhideButton(btn)
    end

    RefreshAllLibDBIcons()
    SyncMiniToolsHideAddonIcons()
    C_Timer.After(0, function()
        SyncLibDBIconRadiusToMinimapShape()
        RefreshAllLibDBIcons()
        SyncMiniToolsHideAddonIcons()
    end)

    if containerFrame then
        containerFrame:Hide()
    end
    if hubButton then
        hubButton:Hide()
    end

    C_Timer.After(0, ShowDisableReloadDialog)
end

function MinimapButtonsModule:OnToggle(toggleId, value)
    if toggleId ~= "layoutFan" then
        return
    end
    CollapseFan(true)
    if containerFrame and containerFrame:IsShown() then
        HideContainer(true)
    end
    if value and hubButton and hubButton:IsMouseOver() then
        ExpandFan()
    end
    if MinimapButtonsModule._refreshCustomDetail then
        MinimapButtonsModule._refreshCustomDetail()
    end
end

function MinimapButtonsModule:RegisterAddonCompartmentHooks()
    if _compartmentHooksRegistered then return end
    local f = AddonCompartmentFrame
    if not f or not f.HookScript then return end
    _compartmentHooksRegistered = true
    local function onCompartmentVisibility()
        if not containerFrame or not containerFrame:IsShown() then return end
        ResetCollectedVisibilityMap()
        ScheduleRelayout()
    end
    f:HookScript("OnShow", onCompartmentVisibility)
    f:HookScript("OnHide", onCompartmentVisibility)
end

function MinimapButtonsModule:RegisterEvents()
    if not self._eventFrame then
        self._eventFrame = CreateFrame("Frame", "OneWoW_QoL_MMBtnEvents")
    end
    self._eventFrame:UnregisterAllEvents()
    self._eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    self._eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    if IS_RETAIL then
        self._eventFrame:RegisterEvent("PET_BATTLE_OPENING_START")
        self._eventFrame:RegisterEvent("PET_BATTLE_CLOSE")
    end

    self._eventFrame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            HideCollectPrompt("pause")
        elseif event == "PLAYER_REGEN_ENABLED" then
            if MinimapButtonsModule._promptWaiting then
                C_Timer.After(3, function()
                    MinimapButtonsModule:TryCollectPrompt()
                end)
            end
        elseif event == "PET_BATTLE_OPENING_START" then
            if hubButton then hubButton:Hide() end
            HideCollectPrompt("pause")
        elseif event == "PET_BATTLE_CLOSE" then
            if hubButton then hubButton:Show() end
            if MinimapButtonsModule._promptWaiting then
                C_Timer.After(1, function()
                    MinimapButtonsModule:TryCollectPrompt()
                end)
            end
        end
    end)

    self:RegisterAddonCompartmentHooks()
end

function MinimapButtonsModule:Refresh()
    if GetSettings().enhancedMenu then
        BuildEnhancedRow()
    end
    self:CollectAll()
end

function MinimapButtonsModule:ApplyMinimapShapeToLibDBIcons()
    SyncLibDBIconRadiusToMinimapShape()
    RefreshAllLibDBIcons()
    C_Timer.After(0, function()
        SyncLibDBIconRadiusToMinimapShape()
        RefreshAllLibDBIcons()
    end)
end
