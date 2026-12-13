-- ============================================================================
-- Keystone
-- ============================================================================
-- ShowChallengesKeystoneFrame is the retail open for the keystone receptacle.
-- The frame's OnShow calls Reset() before that function returns, so this hook
-- inserts only after the socket art has been cleared. hooksecurefunc cannot
-- be removed; OnDisable clears _active and the callback returns.
-- ============================================================================
local _, ns = ...
---@diagnostic disable-next-line: unused-local
local M, L = ns.ModuleRegistry:Current()
if not M then return end

function M:OnEnable()
    self._active = true
    if self._hooked then return end
    self._hooked = true
    hooksecurefunc("ShowChallengesKeystoneFrame", function()
        M:TryAutoSlot()
    end)
end

function M:OnDisable()
    self._active = false
end

function M:TryAutoSlot()
    if not self._active then return end
    if not ns.ModuleRegistry:GetToggleValue(self.id, "autoSlot") then return end
    if C_ChallengeMode.HasSlottedKeystone() then return end
    if not C_MythicPlus.GetOwnedKeystoneLevel() then return end
    C_ChallengeMode.SlotKeystone()
end
