local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

local BANK = Enum.SpellBookSpellBank.Player
local ACTION_SLOTS = 180
local OWNER = "qol-spellranks"

local eventFrame
local awaitingBook = false
local retryScheduled = false
local replacements = {}

local function UpgradeOn()
    return ns.ModuleRegistry:IsEnabled("spellranks")
        and ns.ModuleRegistry:GetToggleValue("spellranks", "upgrade")
end

local function SpellName(spellID)
    if not spellID then return nil end
    return C_Spell.GetSpellName(spellID)
end

local function LineSkipped(info)
    return not info or info.shouldHide or info.isGuild or info.offSpecID or not info.numSpellBookItems or info.numSpellBookItems <= 0
end

local function HighestKnown(spellName)
    local lines = C_SpellBook.GetNumSpellBookSkillLines()
    for line = 1, lines do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        if not LineSkipped(info) then
            local first = info.itemIndexOffset + 1
            local last = info.itemIndexOffset + info.numSpellBookItems
            for slot = first, last do
                local item = C_SpellBook.GetSpellBookItemInfo(slot, BANK)
                if item
                    and item.itemType == Enum.SpellBookItemType.Spell
                    and not item.isPassive
                    and item.name == spellName
                    and not C_SpellBook.IsSpellBookItemLowRank(slot, BANK)
                then
                    return item.spellID or item.actionID
                end
            end
        end
    end
end

local function ShouldReplace(barSpellID, bestID)
    if not barSpellID or not bestID or barSpellID == bestID then return false end
    local barName = SpellName(barSpellID)
    local bestName = SpellName(bestID)
    if not barName or barName ~= bestName then return false end
    local slot, bank = C_SpellBook.FindSpellBookSlotForSpell(barSpellID, true, false, false, false)
    if slot then
        return C_SpellBook.IsSpellBookItemLowRank(slot, bank)
    end
    return true
end

local function ApplyReplacements()
    if not UpgradeOn() then
        wipe(replacements)
        return
    end
    if not next(replacements) then return end
    if OneWoW.Restriction.IsProtectedActionBlocked() or GetCursorInfo() then
        if retryScheduled then return end
        retryScheduled = true
        C_Timer.After(1, function()
            retryScheduled = false
            OneWoW.Restriction.RunWhenUnrestricted( "protected", OWNER, ApplyReplacements)
        end)
        return
    end

    for actionSlot, bestID in pairs(replacements) do
        local actionType, id = GetActionInfo(actionSlot)
        if actionType == "spell" and id ~= bestID then
            local bookSlot, bookBank = C_SpellBook.FindSpellBookSlotForSpell(bestID, false, false, false, false)
            if bookSlot then
                C_SpellBook.PickupSpellBookItem(bookSlot, bookBank)
                if GetCursorInfo() then
                    PlaceAction(actionSlot)
                end
                ClearCursor()
            end
        end
    end
    wipe(replacements)
end

local function Scan()
    if not UpgradeOn() then return end
    if C_SpellBook.GetNumSpellBookSkillLines() == 0 then
        awaitingBook = true
        return
    end
    awaitingBook = false
    wipe(replacements)
    local bestByName = {}
    for actionSlot = 1, ACTION_SLOTS do
        if C_ActionBar.HasAction(actionSlot) then
            local actionType, id = GetActionInfo(actionSlot)
            if actionType == "spell" and id then
                local name = SpellName(id)
                if name then
                    local bestID = bestByName[name]
                    if bestID == nil then
                        bestID = HighestKnown(name) or false
                        bestByName[name] = bestID
                    end
                    if bestID and ShouldReplace(id, bestID) then
                        replacements[actionSlot] = bestID
                    end
                end
            end
        end
    end
    if next(replacements) then
        OneWoW.Restriction.RunWhenUnrestricted("protected", OWNER, ApplyReplacements)
    end
end

local function OnEvent(_, event, _, _, isGuildPerk)
    if not UpgradeOn() then return end
    if event == "LEARNED_SPELL_IN_SKILL_LINE" and isGuildPerk then return end
    if event == "SPELLS_CHANGED" and not awaitingBook then return end
    Scan()
end

function M:OnEnable()
    if not eventFrame then
        eventFrame = CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", OnEvent)
    end
    eventFrame:RegisterEvent("LEARNED_SPELL_IN_SKILL_LINE")
    eventFrame:RegisterEvent("SPELLS_CHANGED")
    Scan()
end

function M:OnDisable()
    OneWoW.Restriction.CancelWhenUnrestricted(OWNER)
    wipe(replacements)
    awaitingBook = false
    if eventFrame then
        eventFrame:UnregisterAllEvents()
    end
end

function M:OnToggle(toggleId, value)
    if toggleId == "upgrade" and value then
        Scan()
    elseif toggleId == "upgrade" then
        OneWoW.Restriction.CancelWhenUnrestricted(OWNER)
        wipe(replacements)
    end
end
