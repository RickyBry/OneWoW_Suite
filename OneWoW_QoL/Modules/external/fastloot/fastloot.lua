-- ============================================================================
-- Fast Loot
-- ============================================================================
-- Loots each slot on LOOT_READY when auto loot applies. Calls are spaced by
-- SLOT_GAP because a same-frame burst stops after the first item. A slot that
-- still holds an item is tried once more. Items at or above the group loot
-- threshold stay on the window. Personal loot and free-for-all still take them.
--
-- confirmBoP (toggle, default off):
--   When on, a bind-on-pickup confirm is accepted only while the player is
--   not in a group. When off, the confirm is left up.
--
-- Hide loot window (toggle):
--   LOOT_READY fires before LOOT_OPENED, so LootFrame is moved under a hidden
--   holder before Blizzard shows it. The frame keeps working (IsShown stays
--   true) but never becomes visible, so it cannot flash. A parent swap is used
--   instead of SetAlpha because the panel's ShowAnim (setToFinalAlpha) would
--   reset the alpha to 1.
--   The window is handed back to its real parent as soon as looting stalls:
--   a UI error (bags full), a bind-on-pickup confirm that is left up, a locked
--   slot, or slots still left after REVEAL_DELAY. On LOOT_CLOSED a still-hidden
--   frame is hidden directly (its close animation cannot finish while invisible)
--   and then returned to its parent.
-- ============================================================================
local _, ns = ...
---@diagnostic disable-next-line: unused-local
local M, L = ns.ModuleRegistry:Current()
if not M then return end

local SLOT_GAP = 0.05
local REVEAL_DELAY = 0.3

function M:OnEnable()
    if not self._frame then
        self._frame = CreateFrame("Frame", "OneWoW_QoL_FastLoot")
        self._frame:SetScript("OnEvent", function(_, event, ...)
            if event == "LOOT_READY" then
                self:LOOT_READY()
            elseif event == "LOOT_CLOSED" then
                self:LOOT_CLOSED()
            elseif event == "LOOT_BIND_CONFIRM" then
                self:LOOT_BIND_CONFIRM(...)
            else
                self:RevealLootFrame()
            end
        end)
    end
    self._frame:RegisterEvent("LOOT_READY")
    self._frame:RegisterEvent("LOOT_CLOSED")
    self._frame:RegisterEvent("LOOT_BIND_CONFIRM")
end

function M:OnDisable()
    self._pass = (self._pass or 0) + 1
    self._looting = false
    if self._frame then
        self._frame:UnregisterAllEvents()
    end
    self:RevealLootFrame()
end

function M:OnToggle(toggleId, value)
    if toggleId == "hide_loot_window" and not value then
        self:RevealLootFrame()
    end
end

function M:LOOT_READY()
    if GetCVarBool("autoLootDefault") ~= IsModifiedClick("AUTOLOOTTOGGLE") then
        local now = GetTime()
        if not self._looting and (now - self._epoch) >= 0.3 then
            if ns.ModuleRegistry:GetToggleValue("fastloot", "hide_loot_window") then
                self:ConcealLootFrame()
            end
            self._epoch = now
            self._looting = true
            self._pass = (self._pass or 0) + 1
            local pass = self._pass
            self:RevealIfLocked()
            self:LootNextSlot(GetNumLootItems(), pass, false)
        end
    end
end

function M:LOOT_CLOSED()
    self._pass = (self._pass or 0) + 1
    self._looting = false
    if self._concealed then
        LootFrame:StopAllAnimations()
        LootFrame:Hide()
        self:RevealLootFrame()
    end
end

-- Accept only when confirmBoP is on and the player is not in a group.
-- Otherwise the dialog stays, and a concealed window is shown so the player can answer it.
function M:LOOT_BIND_CONFIRM(slot)
    if ns.ModuleRegistry:GetToggleValue("fastloot", "confirmBoP") and not IsInGroup() then
        ConfirmLootSlot(slot)
        StaticPopup_Hide("LOOT_BIND")
        -- The dialog is shown from the same event. Hide it again once that Show has run.
        C_Timer.After(0, function()
            StaticPopup_Hide("LOOT_BIND")
        end)
        return
    end
    self._awaitingBind = slot
    if self._concealed then
        self:RevealLootFrame()
    end
end

function M:ConcealLootFrame()
    if self._concealed then return end
    if not self._holder then
        self._holder = CreateFrame("Frame", nil, UIParent)
        self._holder:Hide()
    end
    self._lootParent = LootFrame:GetParent()
    self._lootStrata = LootFrame:GetFrameStrata()
    self._lootLevel = LootFrame:GetFrameLevel()
    LootFrame:SetParent(self._holder)
    self._concealed = true
    self._frame:RegisterEvent("UI_ERROR_MESSAGE")
end

function M:RevealLootFrame()
    if not self._concealed then return end
    self._concealed = false
    self._frame:UnregisterEvent("UI_ERROR_MESSAGE")
    LootFrame:SetParent(self._lootParent)
    LootFrame:SetFrameStrata(self._lootStrata)
    LootFrame:SetFrameLevel(self._lootLevel)
end

-- Group roll, need-before-greed, master loot, and round robin leave threshold
-- items for the player. Personal loot and free-for-all still take them.
-- Quest items ignore the threshold.
function M:IsGroupThresholdSlot(slot)
    if not IsInGroup() then
        return false
    end
    if GetLootSlotType(slot) ~= Enum.LootSlotType.Item then
        return false
    end
    local method = C_PartyInfo.GetLootMethod()
    if method == Enum.LootMethod.Personal or method == Enum.LootMethod.Freeforall then
        return false
    end
    local _, _, _, _, quality, _, isQuestItem = GetLootSlotInfo(slot)
    if isQuestItem or quality == nil then
        return false
    end
    return quality >= GetLootThreshold()
end

function M:RevealIfLocked()
    if not self._concealed then
        return false
    end
    for i = 1, GetNumLootItems() do
        local _, _, _, _, _, locked = GetLootSlotInfo(i)
        if locked then
            self:RevealLootFrame()
            return true
        end
    end
    return false
end

-- didRetry is the one extra try for a slot that still holds an item.
function M:LootNextSlot(slot, pass, didRetry)
    if self._pass ~= pass or not ns.ModuleRegistry:IsEnabled("fastloot") then
        return
    end
    if slot < 1 then
        self:FinishLootPass(pass)
        return
    end
    if not LootSlotHasItem(slot) or self:IsGroupThresholdSlot(slot) then
        self:LootNextSlot(slot - 1, pass, false)
        return
    end
    self._awaitingBind = nil
    LootSlot(slot)
    if self._pass ~= pass or not ns.ModuleRegistry:IsEnabled("fastloot") then
        return
    end
    local skipRetry = self._awaitingBind == slot
    C_Timer.After(SLOT_GAP, function()
        if self._pass ~= pass or not ns.ModuleRegistry:IsEnabled("fastloot") then
            return
        end
        if not didRetry and not skipRetry and LootSlotHasItem(slot) and not self:IsGroupThresholdSlot(slot) then
            self:LootNextSlot(slot, pass, true)
        else
            self:LootNextSlot(slot - 1, pass, false)
        end
    end)
end

function M:FinishLootPass(pass)
    if self._pass ~= pass then return end
    self._looting = false
    self._epoch = GetTime()
    if self._concealed then
        self:CheckStalledLoot(pass)
    end
end

--- Reveals the window right away for locked slots, otherwise once more after
--- REVEAL_DELAY if anything is still left to loot.
---@param pass number token of the LOOT_READY pass that concealed the frame
function M:CheckStalledLoot(pass)
    if self:RevealIfLocked() then
        return
    end
    C_Timer.After(REVEAL_DELAY, function()
        if self._concealed and self._pass == pass then
            for i = 1, GetNumLootItems() do
                if LootSlotHasItem(i) then
                    self:RevealLootFrame()
                    return
                end
            end
        end
    end)
end
