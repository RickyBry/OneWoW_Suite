local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local GUI = OneWoW_GUI.Constants.GUI
local ICON = GUI.SELECTABLE_CARD_ICON_SIZE
local BAR_Y = GUI.BUTTON_HEIGHT * 8
local CAST_OWNER = "qol-fishing-cast"
local SESSION_GRACE = 5
local DUCK_SCALE = 0.2
local DUCK_CVARS = {
    "Sound_MusicVolume",
    "Sound_AmbienceVolume",
    "Sound_DialogVolume",
}
local BAGS = {
    Enum.BagIndex.Backpack,
    Enum.BagIndex.Bag_1,
    Enum.BagIndex.Bag_2,
    Enum.BagIndex.Bag_3,
    Enum.BagIndex.Bag_4,
    Enum.BagIndex.ReagentBag,
}

local castButton
local eventFrame
local fishingSpellID
local requestedItems = {}
local savedCVars
local session = false
local endTimer
local refreshQueued = false

local function ToggleOn(id)
    return ns.ModuleRegistry:GetToggleValue("fishing", id)
end

local function Enabled()
    return ns.ModuleRegistry:IsEnabled("fishing")
end

local function ContainsText(haystack, needle)
    if not haystack or haystack == "" or not needle or needle == "" then return false end
    return haystack:find(needle, 1, true) ~= nil
end

local function IsFishingPole(itemID)
    local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
    return classID == Enum.ItemClass.Weapon and subClassID == Enum.ItemWeaponSubclass.Fishingpole
end

local function ItemMinLevel(itemID)
    local name, _, _, _, minLevel = C_Item.GetItemInfo(itemID)
    if not name then
        if not requestedItems[itemID] then
            requestedItems[itemID] = true
            C_Item.RequestLoadItemDataByID(itemID)
        end
        return nil
    end
    return minLevel
end

local function BetterLevel(itemID, currentID)
    if not currentID then return true end
    local level = ItemMinLevel(itemID)
    local current = ItemMinLevel(currentID)
    if not level then return false end
    if not current then return true end
    return level > current
end

local function TooltipHasFishing(itemID)
    local data = C_TooltipInfo.GetItemByID(itemID)
    if not data or not data.lines then return false end
    for i = 1, #data.lines do
        local text = data.lines[i].leftText
        if ContainsText(text, PROFESSIONS_FISHING) then
            return true
        end
    end
    return false
end

local function IsLure(itemID)
    local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
    if classID ~= Enum.ItemClass.Consumable then return false end
    if subClassID ~= Enum.ItemConsumableSubclass.Itemenhancement
        and subClassID ~= Enum.ItemConsumableSubclass.Other
    then
        return false
    end
    local spellName = C_Item.GetItemSpell(itemID)
    if not spellName then return false end
    return TooltipHasFishing(itemID)
end

local function BestInBags(predicate)
    local playerLevel = UnitLevel("player")
    local bestID, bestIcon
    for b = 1, #BAGS do
        local bag = BAGS[b]
        local slots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isLocked and predicate(info.itemID) then
                local minLevel = ItemMinLevel(info.itemID)
                if minLevel and minLevel <= playerLevel and BetterLevel(info.itemID, bestID) then
                    bestID = info.itemID
                    local _, _, _, _, icon = C_Item.GetItemInfoInstant(info.itemID)
                    bestIcon = icon or info.iconFileID
                end
            end
        end
    end
    return bestID, bestIcon
end

local function EquippedPole()
    local invSlot = C_PaperDollInfo.GetInventorySlotInfo("MAINHANDSLOT")
    if not invSlot then return nil end
    local loc = ItemLocation:CreateFromEquipmentSlot(invSlot)
    if not C_Item.DoesItemExist(loc) then return nil end
    local itemID = C_Item.GetItemID(loc)
    if itemID and IsFishingPole(itemID) then
        return itemID
    end
    return nil
end

local function PoleHasEnchant()
    local enchants = C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot.MainHand)
    if not enchants then return false end
    if enchants.hasEnchant then return true end
    for i = 1, #enchants do
        if enchants[i] and enchants[i].hasEnchant then
            return true
        end
    end
    return false
end

local function ResolveFishingSpell()
    if fishingSpellID then return fishingSpellID end
    local bank = Enum.SpellBookSpellBank.Player
    local lines = C_SpellBook.GetNumSpellBookSkillLines()
    local fallback
    for line = 1, lines do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        if info and info.numSpellBookItems and info.numSpellBookItems > 0 then
            local first = info.itemIndexOffset + 1
            local last = info.itemIndexOffset + info.numSpellBookItems
            local lineIsFishing = info.name == PROFESSIONS_FISHING
            for slot = first, last do
                local item = C_SpellBook.GetSpellBookItemInfo(slot, bank)
                if item and item.itemType == Enum.SpellBookItemType.Spell and not item.isPassive then
                    local id = item.spellID or item.actionID
                    if item.name == PROFESSIONS_FISHING and id then
                        fishingSpellID = id
                        return id
                    end
                    if lineIsFishing and id and not fallback then
                        fallback = id
                    end
                end
            end
        end
    end
    fishingSpellID = fallback
    return fishingSpellID
end

local function Duck()
    if savedCVars or not ToggleOn("sounds") then return end
    savedCVars = {}
    for i = 1, #DUCK_CVARS do
        local key = DUCK_CVARS[i]
        local current = GetCVar(key)
        savedCVars[key] = current
        local volume = tonumber(current)
        if volume then
            SetCVar(key, volume * DUCK_SCALE)
        end
    end
end

local function Restore()
    if not savedCVars then return end
    for key, value in pairs(savedCVars) do
        if value ~= nil then
            SetCVar(key, value)
        end
    end
    savedCVars = nil
end

local function EndSession()
    if endTimer then
        endTimer:Cancel()
        endTimer = nil
    end
    session = false
    Restore()
end

local function BeginSession()
    if endTimer then
        endTimer:Cancel()
        endTimer = nil
    end
    session = true
    Duck()
end

local function ScheduleSessionEnd()
    if endTimer then
        endTimer:Cancel()
    end
    endTimer = C_Timer.NewTimer(SESSION_GRACE, function()
        endTimer = nil
        EndSession()
    end)
end

local function EnsureCastButton()
    if castButton then return true end
    if OneWoW.Restriction.IsInCombat() then return false end
    castButton = CreateFrame("Button", "OneWoW_QoL_FishingCast", UIParent, "SecureActionButtonTemplate")
    castButton:SetSize(ICON, ICON)
    castButton:RegisterForClicks("AnyUp", "AnyDown")
    castButton:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, BAR_Y + ICON + GUI.PADDING)
    local icon = castButton:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    castButton.icon = icon
    castButton._skinnedIcon = icon
    OneWoW_GUI:SkinIconFrame(castButton, { preset = "clean" })
    castButton:Hide()
    return true
end

function M:UpdateCastButton()
    if not Enabled() then return end
    if OneWoW.Restriction.IsInCombat() then
        if castButton then
            castButton:Hide()
        end
        OneWoW.Restriction.RunWhenUnrestricted("lockdown", CAST_OWNER, function()
            M:UpdateCastButton()
        end)
        return
    end
    if not ToggleOn("cast") then
        if castButton then
            castButton:Hide()
        end
        return
    end
    if not EnsureCastButton() then
        OneWoW.Restriction.RunWhenUnrestricted("lockdown", CAST_OWNER, function()
            M:UpdateCastButton()
        end)
        return
    end

    local equipped = EquippedPole()
    local action, itemID, icon
    if not equipped then
        itemID, icon = BestInBags(IsFishingPole)
        if itemID then
            action = "equip"
        end
    end
    if not action and ToggleOn("lure") and (equipped or EquippedPole()) and not PoleHasEnchant() then
        itemID, icon = BestInBags(IsLure)
        if itemID then
            action = "lure"
        end
    end
    local spellID = ResolveFishingSpell()
    if not action and spellID then
        action = "cast"
    end

    if action == "equip" or action == "lure" then
        castButton.icon:SetTexture(icon)
        castButton:SetAttribute("type", "item")
        castButton:SetAttribute("item", "item:" .. itemID)
        castButton:SetAttribute("spell", nil)
        castButton:Show()
    elseif action == "cast" then
        local tex = C_Spell.GetSpellTexture(spellID)
        castButton.icon:SetTexture(tex)
        castButton:SetAttribute("type", "spell")
        castButton:SetAttribute("spell", spellID)
        castButton:SetAttribute("item", nil)
        castButton:Show()
    else
        castButton:Hide()
    end
end

local function ScheduleCastRefresh()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if Enabled() then
            M:UpdateCastButton()
        end
    end)
end

local function OnCastEvent(unit, spellID)
    if unit ~= "player" then return end
    local fishingID = ResolveFishingSpell()
    if not fishingID or spellID ~= fishingID then return end
    if OneWoW.Restriction.IsInCombat() then
        EndSession()
        return
    end
    return true
end

local function OnEvent(_, event, unit, _, spellID)
    if not Enabled() then return end
    if event == "PLAYER_REGEN_DISABLED" then
        EndSession()
        if castButton then
            castButton:Hide()
        end
        return
    end
    if event == "PLAYER_REGEN_ENABLED" or event == "ITEM_DATA_LOAD_RESULT"
        or event == "UNIT_INVENTORY_CHANGED" then
        if event == "UNIT_INVENTORY_CHANGED" and unit ~= "player" then return end
        ScheduleCastRefresh()
        return
    end
    if event == "SPELLS_CHANGED" then
        fishingSpellID = nil
        ScheduleCastRefresh()
        return
    end
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        if OnCastEvent(unit, spellID) then
            BeginSession()
        end
        return
    end
    if event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_CHANNEL_INTERRUPTED" then
        if OnCastEvent(unit, spellID) then
            ScheduleSessionEnd()
        end
        return
    end
    if event == "UNIT_SPELLCAST_SUCCEEDED" and unit == "player" then
        ScheduleCastRefresh()
    end
end

function M:OnEnable()
    if not eventFrame then
        eventFrame = CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", OnEvent)
    end
    OneWoW.Inventory.RegisterDelayedCallback("QoL_fishing", function()
        if Enabled() then
            ScheduleCastRefresh()
        end
    end)
    eventFrame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    eventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
    eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    eventFrame:RegisterEvent("SPELLS_CHANGED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_INTERRUPTED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    M:UpdateCastButton()
end

function M:OnDisable()
    OneWoW.Inventory.UnregisterCallback("QoL_fishing")
    OneWoW.Restriction.CancelWhenUnrestricted(CAST_OWNER)
    EndSession()
    if eventFrame then
        eventFrame:UnregisterAllEvents()
    end
    if castButton then
        castButton:Hide()
    end
end

function M:OnToggle(toggleId, value)
    if toggleId == "sounds" then
        if value and session then
            Duck()
        elseif not value then
            Restore()
        end
        return
    end
    if toggleId == "cast" or toggleId == "lure" then
        M:UpdateCastButton()
    end
end
