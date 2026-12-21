-- ============================================================================
-- Account storage provider
-- ============================================================================
-- Item names from AltTracker Storage: bags, banks, warband, guild, mail,
-- equipped, and auctions on every scanned character. Click opens AltTracker
-- Items. Location on the row comes from the same index.
-- ============================================================================

local _, ns = ...

local strlower, strfind = strlower, strfind
local tinsert = tinsert

local CAP = 12

local function ItemName(itemID)
    local items = OneWoW_CatDB_ItemDB_API
    if items then
        local name = items.GetItemName(itemID)
        if name and name ~= "" then
            return name
        end
    end
    return C_Item.GetItemNameByID(itemID)
end

local function NameMatches(name, tokens)
    local hay = strlower(name)
    for i = 1, #tokens do
        if not strfind(hay, tokens[i], 1, true) then
            return false
        end
    end
    return true
end

local function OpenItems()
    OneWoW.UI:Show("alttracker")
    OneWoW.UI:SelectSubTab("alttracker", "items")
end

ns.SearchRegistry:RegisterProvider({
    id = "storage",
    games = { "retail", "forever" },
    always = true,
    rows = function(_, content)
        if #content == 0 then
            return nil
        end
        local api = OneWoW_AltTracker_Storage_API
        if not api then
            return nil
        end
        local index = api.GetItemIndex()
        local hits = {}
        index:EachItemID(function(itemID)
            local name = ItemName(itemID)
            if name and NameMatches(name, content) then
                local id = itemID
                local title = name
                tinsert(hits, {
                    entry = {
                        id = "store:" .. id,
                        tipKind = "item",
                        tipID = id,
                        owned = true,
                        hintKey = "SEARCH_HINT_STORAGE",
                        control = {
                            kind = "press",
                            press = OpenItems,
                        },
                    },
                    score = 114,
                    installed = true,
                    path = title,
                    title = title,
                    desc = ns.L["SEARCH_LINE_STORAGE"],
                    icon = C_Item.GetItemIconByID(itemID),
                })
            end
            return #hits >= CAP
        end)
        if #hits == 0 then
            return nil
        end
        return hits
    end,
})
