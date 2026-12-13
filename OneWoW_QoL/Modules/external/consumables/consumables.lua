local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

local OneWoW_GUI = OneWoW_GUI

local GUI = OneWoW_GUI.Constants.GUI
local ICON = GUI.SELECTABLE_CARD_ICON_SIZE
local BAR_Y = GUI.BUTTON_HEIGHT * 8
local OWNER = "qol-consumables"
local KINDS = { "food", "drink", "bandage", "mana" }
local BAGS = {
    Enum.BagIndex.Backpack,
    Enum.BagIndex.Bag_1,
    Enum.BagIndex.Bag_2,
    Enum.BagIndex.Bag_3,
    Enum.BagIndex.Bag_4,
    Enum.BagIndex.ReagentBag,
}

local bar
local buttons = {}
local eventFrame
local refreshQueued = false
local requestedItems = {}
local requestedSpells = {}

local function ToggleOn(id)
    return ns.ModuleRegistry:GetToggleValue("consumables", id)
end

local function ContainsText(haystack, needle)
    if not haystack or haystack == "" or not needle or needle == "" then return false end
    return haystack:lower():find(needle:lower(), 1, true) ~= nil
end

local function EffectKind(itemID, classID, subClassID)
    if classID ~= Enum.ItemClass.Consumable then return nil end
    if subClassID == Enum.ItemConsumableSubclass.Bandage then return "bandage" end
    local _, spellID = C_Item.GetItemSpell(itemID)
    if not spellID then return nil end
    local desc = C_Spell.GetSpellDescription(spellID)
    if not desc or desc == "" then
        if not requestedSpells[spellID] then
            requestedSpells[spellID] = true
            C_Spell.RequestLoadSpellData(spellID)
        end
        return nil
    end
    local health = ContainsText(desc, HEALTH)
    local mana = ContainsText(desc, MANA)
    if subClassID == Enum.ItemConsumableSubclass.Fooddrink then
        if health then return "food" end
        if mana then return "drink" end
        return nil
    end
    if (subClassID == Enum.ItemConsumableSubclass.Potion or subClassID == Enum.ItemConsumableSubclass.Draught) and mana then
        return "mana"
    end
    return nil
end

local function Better(candidate, current)
    if not current then return true end
    if candidate.minLevel ~= current.minLevel then
        return candidate.minLevel > current.minLevel
    end
    return candidate.itemLevel > current.itemLevel
end

local function ScanBags()
    local playerLevel = UnitLevel("player")
    local best = {}
    local totals = {}
    for b = 1, #BAGS do
        local bag = BAGS[b]
        local slots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID and not info.isLocked then
                local itemID = info.itemID
                local _, _, _, _, icon, classID, subClassID = C_Item.GetItemInfoInstant(itemID)
                local kind = classID and EffectKind(itemID, classID, subClassID)
                if kind then
                    local name, _, quality, itemLevel, minLevel = C_Item.GetItemInfo(itemID)
                    if not name then
                        if not requestedItems[itemID] then
                            requestedItems[itemID] = true
                            C_Item.RequestLoadItemDataByID(itemID)
                        end
                    elseif minLevel <= playerLevel then
                        totals[itemID] = (totals[itemID] or 0) + (info.stackCount or 1)
                        local candidate = {
                            itemID = itemID,
                            icon = icon or info.iconFileID,
                            quality = quality or info.quality,
                            minLevel = minLevel,
                            itemLevel = itemLevel or 0,
                        }
                        if Better(candidate, best[kind]) then
                            best[kind] = candidate
                        end
                    end
                end
            end
        end
    end
    for _, candidate in pairs(best) do
        candidate.count = totals[candidate.itemID] or 1
    end
    return best
end

local function CreateItemButton(name)
    local button = CreateFrame("Button", name, bar, "SecureActionButtonTemplate")
    button:SetSize(ICON, ICON)
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:EnableMouse(true)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    button.icon = icon
    button._skinnedIcon = icon
    OneWoW_GUI:SkinIconFrame(button, { preset = "clean" })
    button.count = OneWoW_GUI:CreateFS(button, 10, "OVERLAY")
    button.count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
    OneWoW_GUI:BindThemeColor(button.count, "text", "TEXT_PRIMARY")
    button:Hide()
    return button
end

local function EnsureBar()
    if bar then return true end
    if OneWoW.Restriction.IsInCombat() then
        OneWoW.Restriction.RunWhenUnrestricted("lockdown", OWNER, function()
            EnsureBar()
            M:RefreshButtons()
        end)
        return false
    end
    bar = OneWoW_GUI:CreateLayoutFrame(UIParent, { name = "OneWoW_QoL_ConsumableBar" })
    bar:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, BAR_Y)
    bar:EnableMouse(false)
    OneWoW_GUI:RegisterFontRoot(bar)
    buttons.food = CreateItemButton("OneWoW_QoL_ConsumableFood")
    buttons.drink = CreateItemButton("OneWoW_QoL_ConsumableDrink")
    buttons.bandage = CreateItemButton("OneWoW_QoL_ConsumableBandage")
    buttons.mana = CreateItemButton("OneWoW_QoL_ConsumableMana")
    return true
end

function M:RefreshButtons()
    if not ns.ModuleRegistry:IsEnabled("consumables") then return end
    if OneWoW.Restriction.IsInCombat() then
        OneWoW.Restriction.RunWhenUnrestricted("lockdown", OWNER, function()
            M:RefreshButtons()
        end)
        return
    end
    if not EnsureBar() then return end

    local best = ScanBags()
    local shown = {}
    local gap = GUI.PADDING
    for i = 1, #KINDS do
        local kind = KINDS[i]
        local button = buttons[kind]
        local item = best[kind]
        if ToggleOn(kind) and item then
            button.icon:SetTexture(item.icon)
            OneWoW_GUI:UpdateIconQuality(button, item.quality)
            if item.count > 1 then
                button.count:SetText(item.count)
            else
                button.count:SetText("")
            end
            button:SetAttribute("type", "item")
            button:SetAttribute("item", "item:" .. item.itemID)
            tinsert(shown, button)
        else
            button:Hide()
            button:SetAttribute("type", nil)
            button:SetAttribute("item", nil)
        end
    end

    local count = #shown
    if count == 0 then
        bar:Hide()
        return
    end
    local width = count * ICON + (count - 1) * gap
    bar:SetSize(width, ICON)
    for i = 1, count do
        local button = shown[i]
        button:ClearAllPoints()
        button:SetPoint("LEFT", bar, "LEFT", (i - 1) * (ICON + gap), 0)
        button:Show()
    end
    bar:Show()
end

local function ScheduleRefresh()
    if refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.ModuleRegistry:IsEnabled("consumables") then
            M:RefreshButtons()
        end
    end)
end

local function OnEvent()
    if not ns.ModuleRegistry:IsEnabled("consumables") then return end
    ScheduleRefresh()
end

function M:OnEnable()
    if not eventFrame then
        eventFrame = CreateFrame("Frame")
        eventFrame:SetScript("OnEvent", OnEvent)
    end
    OneWoW.Inventory.RegisterDelayedCallback("QoL_consumables", function()
        if ns.ModuleRegistry:IsEnabled("consumables") then
            ScheduleRefresh()
        end
    end)
    eventFrame:RegisterEvent("PLAYER_LEVEL_UP")
    eventFrame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
    eventFrame:RegisterEvent("SPELL_DATA_LOAD_RESULT")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    M:RefreshButtons()
end

function M:OnDisable()
    OneWoW.Inventory.UnregisterCallback("QoL_consumables")
    OneWoW.Restriction.CancelWhenUnrestricted(OWNER)
    if eventFrame then
        eventFrame:UnregisterAllEvents()
    end
    if bar then
        bar:Hide()
    end
end

function M:OnToggle()
    M:RefreshButtons()
end
