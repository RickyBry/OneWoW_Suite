local _, ns = ...
local OneWoW_GUI = OneWoW_GUI
local L = ns.L

ns.Alerts = {}
local Alerts = ns.Alerts

local function GetDB()
    return ns.db
end

-- Chat can show one texture or atlas, not the layered status canvas.
local function AlertPrefix(list, complete)
    local field = complete and "completionIconDesign" or "reminderIconDesign"
    local design = OneWoW_GUI:ResolveIconDesign(list[field])
    if not design or not design.style.icon.visible then return "" end
    local kind, path = design.icon:match("^(%a+):(.+)$")
    if not path then return "" end
    if kind == "atlas" then return "|A:" .. path .. ":16:16|a " end
    if kind == "file" then path = OneWoW_GUI.Constants.MEDIA_BASE .. "Picker\\" .. path end
    if kind == "media" then path = OneWoW_GUI.Constants.MEDIA_BASE .. path end
    return "|T" .. path .. ":16|t "
end

local function ShowAlert(itemID, itemName, alertType)
    if not ns.ShoppingList then return end
    if not ns.ShoppingList:CanShowAlert(itemID, alertType) then return end

    local isOnList, lists = ns.ShoppingList:IsOnAnyList(itemID)
    if not isOnList then return end

    local listName = lists[1]
    local status   = ns.ShoppingList:GetItemStatus(itemID, listName)
    if not status then return end

    local prefix = AlertPrefix(ns.ShoppingList:GetList(listName), status.totalOwned >= status.needed)
    print(string.format("%s %s%s: |cFFFFFFFF%s|r (%d/%d)", L["ADDON_CHAT_PREFIX"], prefix, L["OWSL_ALERT_TITLE"], itemName or tostring(itemID), status.totalOwned, status.needed))
end

local function HandleLoot(_, message)
    if not ns.ShoppingList then return end
    if OneWoW.Restriction.IsSecret(message) then return end
    local link = string.match(message, "|H(item:[^|]+)|h")
    if not link then return end

    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then return end

    local isOnList = ns.ShoppingList:IsOnAnyList(itemID)
    if not isOnList then return end

    local itemName = C_Item.GetItemNameByID(itemID) or tostring(itemID)
    ShowAlert(itemID, itemName, "loot")
end

local function HandleAHShow()
    if not ns.ShoppingList then return end
    local db = GetDB()
    if not db then return end

    local lists = ns.ShoppingList:GetAllLists()
    for _, list in pairs(lists) do
        for itemID in pairs(list.items or {}) do
            C_AuctionHouse.GetReplicateItemInfo(itemID)
        end
    end
end

function Alerts:Initialize()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("CHAT_MSG_LOOT")
    frame:RegisterEvent("AUCTION_HOUSE_SHOW")

    frame:SetScript("OnEvent", function(_, event, ...)
        if event == "CHAT_MSG_LOOT" then
            HandleLoot(event, ...)
        elseif event == "AUCTION_HOUSE_SHOW" then
            HandleAHShow()
        end
    end)
end
