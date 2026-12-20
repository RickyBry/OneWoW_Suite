-- ============================================================================
-- Shipments
-- ============================================================================
-- Both browsers edit the same records. Quick is a sender-bound preset of the
-- specific-item rule. Only an acknowledged letter advances an item's total.
-- ============================================================================

local ADDON_NAME, ns = ...
local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.Shipments = {}
local Shipments = ns.Shipments

function Shipments:Get(id)
    for index, shipment in ipairs(ns.db.global.mail.shipments) do
        if shipment.id == id then return shipment, index end
    end
end

function Shipments:IsBusy(id)
    return ns.SendQueue:HasShipment(id)
end

local function Editable(id)
    local s, index = Shipments:Get(id)
    if not s then return nil, "ERR_SHIPMENT_MISSING" end
    if Shipments:IsBusy(id) then return nil, "FARM_MAIL_BUSY" end
    return s, index
end

local function NewID()
    local id
    repeat
        id = "ship_" .. time() .. "_" .. math.random(1000, 9999)
    until not Shipments:Get(id)
    return id
end

local function NewShipment(id, name)
    return {
        id = id, name = name, editedAt = time(),
        mode = "manual", frequency = "session",
        targetKind = "char", target = "", targetRoleId = "",
        roleDistribute = "fill_first", crossRealm = "send",
        kind = "items", matchMode = "search", match = "", exclusions = {},
        keepQty = 0, maxQtyEnabled = false, maxQty = 0,
        restock = false, restockSources = ns:NewRestockSources(),
        keepCopper = 0, maxCopperEnabled = false, maxCopper = 0, restockCopper = 0,
    }
end

local function QuickName(items, target)
    local first = ns.ItemLabel.ResolveName(items[1].itemID)
    if #items > 1 then first = first .. " +" .. (#items - 1) end
    return first .. " >> " .. target
end

function Shipments:NewQuick(id, sender, target, items, restock, repeating, review)
    local s = NewShipment(id, QuickName(items, target))
    s.quick, s.autoName = true, true
    s.sender, s.target = sender, target
    s.mode, s.frequency = review and "auto_preview" or "auto", "visit"
    s.matchMode, s.items = "specific", items
    s.restock, s.repeatUntilStopped = restock == true, repeating == true
    s.restockSources.warband = false
    return s
end

function Shipments:CreateAdvanced(name)
    name = strtrim(name or "")
    if name == "" then return nil, "ERR_SHIPMENT_NAME_EMPTY" end
    local s = NewShipment(NewID(), name)
    tinsert(ns.db.global.mail.shipments, s)
    ns.ShipmentsUI:RefreshVisible(s.id)
    return s.id
end

function Shipments:Changed(s, source)
    s.editedAt = time()
    ns.AutoRun:ShipmentChanged(s.id)
    ns.ShipmentsUI:RefreshVisible(nil, source)
end

function Shipments:Rename(id, name)
    name = strtrim(name or "")
    if name == "" then return false, "ERR_SHIPMENT_NAME_EMPTY" end
    local s, err = Editable(id)
    if not s then return false, err end
    s.name, s.autoName = name, nil
    s.editedAt = time()
    ns.ShipmentsUI:RefreshVisible()
    return true
end

local function Remove(index)
    local removed = tremove(ns.db.global.mail.shipments, index)
    ns.AutoRun:ShipmentChanged(removed.id)
end

function Shipments:Delete(id)
    local s, index = Editable(id)
    if not s then return false, index end
    Remove(index)
    ns.ShipmentsUI:RefreshVisible()
    return true
end

function Shipments:Convert(id)
    local s, err = Editable(id)
    if not s then return false, err end
    if not s.quick then return false, "ERR_SHIPMENT_MISSING" end
    s.quick, s.autoName = nil, nil
    self:Changed(s)
    return true
end

local function Tracked(sender, target, restock)
    local storage = OneWoW_AltTracker_Storage_API
    return storage and storage.IsMailTrackingEnabled(restock)
        and type(sender) == "string" and type(target) == "string"
        and sender:lower() ~= target:lower()
        and ns.AddressBook:ResolveCharKey(target) == target
        and (sender ~= OneWoW_GUI:GetCharacterKey() or not ns.AddressBook:IsSelfRecipient(target))
end

local function PositiveInteger(n)
    return type(n) == "number" and n > 0 and n < math.huge and n % 1 == 0
end

local function ValidateItems(items)
    local ids = {}
    for _, item in ipairs(items) do
        local id = item.itemID
        if not PositiveInteger(id) or id > 2147483647 or ids[id] or not PositiveInteger(item.quantity) then
            return nil
        end
        ids[id] = true
    end
    if #items > 0 then return ids end
end

function Shipments:SaveQuick(existing, target, draft, restock, repeating, review)
    local sender, index = OneWoW_GUI:GetCharacterKey()
    if existing then
        local current, result = Editable(existing.id)
        if not current then return nil, L[result] end
        if current ~= existing or not current.quick then return nil, L["ERR_SHIPMENT_MISSING"] end
        sender, index = current.sender, result
    end
    if not Tracked(sender, target, restock) then return nil, L["FARM_MAIL_UNAVAILABLE"] end
    local ids = ValidateItems(draft)
    if not ids then return nil, L["FARM_MAIL_INVALID"] end
    local shipments = ns.db.global.mail.shipments
    for _, other in ipairs(shipments) do
        if other ~= existing and other.quick and other.sender == sender and other.target == target then
            for _, item in ipairs(other.items) do
                if ids[item.itemID] then return nil, L["FARM_MAIL_DUPLICATE"] end
            end
        end
    end

    -- The editor may have opened before another letter was acknowledged.
    -- Preserve live progress by item ID, never by draft position or draft count.
    local sent, items = {}, {}
    if existing and existing.target == target and (not existing.repeatUntilStopped or repeating) then
        for _, item in ipairs(existing.items) do sent[item.itemID] = item.sent end
    end
    for i, item in ipairs(draft) do
        items[i] = { itemID = item.itemID, quantity = item.quantity, sent = sent[item.itemID] or 0 }
    end
    local s = self:NewQuick(existing and existing.id or NewID(), sender, target, items, restock, repeating, review)
    if existing then
        s.crossRealm = existing.crossRealm
        if not existing.autoName then s.name, s.autoName = existing.name, nil end
        shipments[index] = s
        ns.AutoRun:ShipmentChanged(s.id)
    else
        tinsert(shipments, s)
    end
    ns.ShipmentsUI:RefreshVisible(s.id)
    return s
end

function Shipments:CanRun(s)
    if s.sender and s.sender ~= OneWoW_GUI:GetCharacterKey() then return false end
    if s.quick then
        if s.matchMode ~= "specific" or s.kind ~= "items" or s.targetKind ~= "char" then
            return false, L["FARM_MAIL_INVALID"]
        end
        if not Tracked(s.sender, s.target, s.restock) then return false, L["FARM_MAIL_UNAVAILABLE"] end
        if s.restock then
            local bags = OneWoW_AltTracker_Storage_API.GetBags(s.target)
            if not bags or not bags[0] then return false, L["FARM_MAIL_NEED_DATA"] end
        end
    end
    if s.kind == "items" then
        if s.matchMode == "specific" then
            if not ValidateItems(s.items) then return false, L["FARM_MAIL_INVALID"] end
        elseif s.matchMode ~= "search" or strtrim(s.match or "") == "" then
            return false, L["FARM_MAIL_INVALID"]
        end
    end
    return true
end

local function Filled(s)
    if s.repeatUntilStopped ~= false or s.kind ~= "items" or s.matchMode ~= "specific" then return false end
    for _, item in ipairs(s.items) do
        if (item.sent or 0) < item.quantity then
            if not s.restock or not ns.ShipmentEvaluator:HasStock(s, item) then return false end
        end
    end
    return #s.items > 0
end

function Shipments:FinishSatisfied()
    local shipments = ns.db.global.mail.shipments
    local changed = false
    for i = #shipments, 1, -1 do
        local s = shipments[i]
        if s.repeatUntilStopped == false and s.mode ~= "manual" and self:CanRun(s) and Filled(s) then
            Remove(i)
            changed = true
        end
    end
    if changed then ns.ShipmentsUI:RefreshVisible() end
end

function Shipments:OnSent(job)
    local s, index = self:Get(job.shipmentId)
    if not s or s.repeatUntilStopped == nil or s.matchMode ~= "specific" or s.kind ~= "items" then return end
    local amounts = {}
    for _, slot in ipairs(job.slots) do
        amounts[slot.itemID] = (amounts[slot.itemID] or 0) + slot.count
    end
    for _, item in ipairs(s.items) do
        item.sent = (item.sent or 0) + (amounts[item.itemID] or 0)
    end
    if Filled(s) then Remove(index) end
end
