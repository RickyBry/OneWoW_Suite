-- ============================================================================
-- Bag, bank, and mailbox provider
-- ============================================================================
-- Bags and bank are counted from the inventory service. The count is rebuilt
-- when those bags change, not on every letter. Mail is whatever the inbox
-- currently has.
-- ============================================================================

local _, ns = ...

local format = format
local tinsert = tinsert
local wipe = wipe

local CAP = 8
local cache = {}
local cacheDirty = true

local function AddScope(scope, field)
    ns.Inventory.ForEachSlot(scope, function(_, _, info)
        if not info or not info.itemID then
            return
        end
        local row = cache[info.itemID]
        if not row then
            row = {
                name = C_Item.GetItemNameByID(info.itemID),
                icon = info.iconFileID,
                bag = 0,
                bank = 0,
                warband = 0,
            }
            cache[info.itemID] = row
        end
        row[field] = row[field] + (info.stackCount or 1)
        if not row.name then
            row.name = C_Item.GetItemNameByID(info.itemID)
        end
    end)
end

local function Rebuild()
    if not cacheDirty then
        return
    end
    cacheDirty = false
    wipe(cache)
    AddScope("player", "bag")
    AddScope("personal", "bank")
    AddScope("warband", "warband")
end

ns.Inventory.RegisterDirtyCallback("SearchInventory", function()
    cacheDirty = true
end)
ns.Inventory.RegisterBankOpenCallback("SearchInventory", function()
    cacheDirty = true
end)

local function ItemDesc(row)
    local lines = {}
    if row.bag > 0 then
        tinsert(lines, format(ns.L["SEARCH_LINE_BAG"], row.bag))
    end
    if row.bank > 0 then
        tinsert(lines, format(ns.L["SEARCH_LINE_BANK"], row.bank))
    end
    if row.warband > 0 then
        tinsert(lines, format(ns.L["SEARCH_LINE_WARBAND"], row.warband))
    end
    if #lines == 0 then
        return nil
    end
    return table.concat(lines, "\n")
end

local function OpenBags()
    if OneWoW_Bags_API then
        OneWoW_Bags_API.Show()
    end
end

ns.SearchRegistry:RegisterProvider({
    id = "inventory",
    games = { "retail", "forever" },
    always = true,
    rows = function(_, content)
        if #content == 0 then
            return nil
        end
        Rebuild()
        local hits = {}
        for itemID, row in pairs(cache) do
            if row.name and ns.SearchRegistry:TextMatches(row.name, content) then
                local id = itemID
                local name = row.name
                local entry = {
                    id = "bag:" .. id,
                    tipKind = "item",
                    tipID = id,
                    owned = true,
                }
                if row.bag > 0 then
                    entry.hintKey = "SEARCH_HINT_BAGS"
                    entry.control = { kind = "press", press = OpenBags }
                end
                tinsert(hits, {
                    entry = entry,
                    score = 112,
                    installed = true,
                    path = name,
                    title = name,
                    desc = ItemDesc(row),
                    icon = row.icon,
                })
                if #hits >= CAP then
                    break
                end
            end
        end

        local numInbox = GetInboxNumItems()
        for i = 1, numInbox do
            if #hits >= CAP * 2 then
                break
            end
            local _, _, sender, subject = GetInboxHeaderInfo(i)
            local label = subject
            if sender and sender ~= "" then
                if label and label ~= "" then
                    label = sender .. " - " .. label
                else
                    label = sender
                end
            end
            if label and ns.SearchRegistry:TextMatches(label, content) then
                local text = label
                tinsert(hits, {
                    entry = {
                        id = "mail:" .. i,
                        hintKey = "SEARCH_HINT_MAIL",
                        control = {
                            kind = "press",
                            press = function()
                                if OneWoW_Mail_API then
                                    OneWoW_Mail_API.Show()
                                end
                            end,
                        },
                    },
                    score = 90,
                    installed = true,
                    path = text,
                    title = text,
                    desc = ns.L["SEARCH_LINE_MAIL"],
                })
            end
        end
        return hits
    end,
})
