local _, ns = ...

local SavedItemButton = ns.SavedItemButton

local ipairs = ipairs
local tinsert, wipe = tinsert, wipe

-- Builds Explorer item buttons from a Storage snapshot. Live BagSet / BankSet
-- buttons stay bound to the logged-in character and are never reused here.
-- Two instances exist so live bags can sit beside a saved bank.

ns.SavedInventoryFactory = {}

function ns.SavedInventoryFactory:Create()
    local Saved = {}
    local buttons = {}
    local buttonsByGroup = {}
    local snapshot = nil
    -- Same host pattern as live BagSet / BankSet: layout reparents this
    -- frame onto the window scroll child so buttons inherit strata and clip.
    local host = CreateFrame("Frame", nil, UIParent)
    host:SetSize(1, 1)
    host:Hide()
    Saved.containerFrames = { host }
    Saved.hostFrame = host

    function Saved:Release()
        for _, button in ipairs(buttons) do
            SavedItemButton:Release(button)
        end
        wipe(buttons)
        wipe(buttonsByGroup)
        snapshot = nil
        host:Hide()
    end

    --- Rebuild buttons from a Storage snapshot.
    ---@param nextSnapshot table|nil
    function Saved:Build(nextSnapshot)
        self:Release()
        snapshot = nextSnapshot
        if not snapshot then return end

        local isGuild = snapshot.container == "guild"
        local isBank = snapshot.container ~= "bags"
        local containerType = "backpack"
        if snapshot.container == "personal" then
            containerType = "character_bank"
        elseif snapshot.container == "warband" then
            containerType = "warband_bank"
        elseif snapshot.container == "guild" then
            containerType = "guild_bank"
        end
        host:Show()
        for _, group in ipairs(snapshot.groups) do
            local groupButtons = {}
            buttonsByGroup[group.id] = groupButtons
            local numSlots = group.numSlots or 0
            for slotID = 1, numSlots do
                local button = SavedItemButton:Acquire(host)
                SavedItemButton:Bind(button, group.slots[slotID], group.id, slotID, isGuild, containerType)
                button.owb_savedBank = isBank
                tinsert(groupButtons, button)
                tinsert(buttons, button)
            end
        end
    end

    function Saved:GetSnapshot()
        return snapshot
    end

    function Saved:GetAllButtons()
        return buttons
    end

    function Saved:GetButtonsByGroup(groupID)
        return buttonsByGroup[groupID] or {}
    end

    function Saved:GetFreeSlotCount()
        local free, total = 0, 0
        for _, button in ipairs(buttons) do
            total = total + 1
            if not button.owb_hasItem then
                free = free + 1
            end
        end
        return free, total
    end

    function Saved:GetGroups()
        return snapshot and snapshot.groups or {}
    end

    function Saved:IsBuilt()
        return snapshot ~= nil
    end

    function Saved:RefreshAllVisuals()
        if not snapshot then return end
        local isGuild = snapshot.container == "guild"
        local containerType = "backpack"
        if snapshot.container == "personal" then
            containerType = "character_bank"
        elseif snapshot.container == "warband" then
            containerType = "warband_bank"
        elseif snapshot.container == "guild" then
            containerType = "guild_bank"
        end
        for _, group in ipairs(snapshot.groups) do
            local groupButtons = buttonsByGroup[group.id]
            if groupButtons then
                for slotID, button in ipairs(groupButtons) do
                    SavedItemButton:Bind(button, group.slots[slotID], group.id, slotID, isGuild, containerType)
                end
            end
        end
        ns:FireCallbacksOnSavedButtons(self)
    end

    return Saved
end

ns.SavedInventory = ns.SavedInventoryFactory:Create()
ns.SavedInventoryBank = ns.SavedInventoryFactory:Create()
