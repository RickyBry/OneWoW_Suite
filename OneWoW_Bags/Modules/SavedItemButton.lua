local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local PixelUtil = PixelUtil
local tinsert, tremove = tinsert, tremove
local pairs = pairs

-- Read-only item buttons for Explorer. Create and paint them the same way
-- as live bag and bank buttons: ItemPool chrome, SetItemButtonTexture,
-- Masque, then overlay callbacks after the slot is shown.

ns.SavedItemButton = {}
local Pool = ns.SavedItemButton

local available = {}
local active = {}
local totalCreated = 0

local ICON_TRIM = { 0.07, 0.93, 0.07, 0.93 }

local function ShowTooltip(button)
    if not button.owb_hasItem or not button.owb_itemInfo then return end
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    local link = button.owb_itemInfo.hyperlink
    if link then
        GameTooltip:SetHyperlink(link)
    else
        GameTooltip:SetItemByID(button.owb_itemInfo.itemID)
    end
    GameTooltip:Show()
end

local function PaintHighlight(button)
    local highlightID = ns.Explorer and ns.Explorer.highlightItemID
    if not button.owb_hasItem or not highlightID then
        button:SetAlpha(1)
        return
    end
    if button.owb_itemInfo and button.owb_itemInfo.itemID == highlightID then
        button:SetAlpha(1)
    else
        button:SetAlpha(0.35)
    end
end

--- Same chrome restore as a live slot after Masque or a quality-border pass.
local function RestoreSlotChrome(button)
    if ns.Masque and ns.Masque:IsActive() then
        ns.Masque:SkinItemButton(button)
        return
    end
    if ns.Masque then
        ns.Masque:UnskinItemButton(button)
    end
    OneWoW_GUI:SkinIconFrame(button, { preset = "slot" })
    if button.icon then
        button.icon:SetDrawLayer("ARTWORK")
        button.icon:Show()
    end
    if button._skinBg then button._skinBg:Show() end
    if button._skinBorder then button._skinBorder:Show() end
    if button._skinHighlight then button._skinHighlight:Show() end
end

local function PaintEmptySlot(button)
    SetItemButtonTexture(button, nil)
    SetItemButtonCount(button, 0)
    SetItemButtonDesaturated(button, false)
    OneWoW_GUI:UpdateIconQuality(button, nil)
    if button.SetItemButtonQuality then
        button:SetItemButtonQuality(nil, nil, true)
    end
    if button.icon then
        button.icon:Show()
        button.icon:SetTexCoord(ICON_TRIM[1], ICON_TRIM[2], ICON_TRIM[3], ICON_TRIM[4])
    end
    if button.EmptyBagIcon then
        button.EmptyBagIcon:Show()
    end
    if button.IconBorder then button.IconBorder:Hide() end
    RestoreSlotChrome(button)
end

function Pool:CreateButton(parent)
    totalCreated = totalCreated + 1
    local button = CreateFrame("ItemButton", "OneWoW_BagsSavedItem" .. totalCreated, parent or UIParent, "ContainerFrameItemButtonTemplate")
    PixelUtil.SetSize(button, 37, 37)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local normalTexture = button:GetNormalTexture()
    if normalTexture then
        normalTexture:SetTexture(nil)
    end
    local highlightTexture = button:GetHighlightTexture()
    if highlightTexture then
        highlightTexture:SetTexture(nil)
    end
    button:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    local pushedTexture = button:GetPushedTexture()
    if pushedTexture then
        pushedTexture:SetAllPoints()
    end

    if button.IconBorder then button.IconBorder:Hide() end
    if button.IconOverlay then button.IconOverlay:Hide() end
    if button.ItemContextOverlay then button.ItemContextOverlay:Hide() end
    if button.ExtendedSlot then button.ExtendedSlot:Hide() end
    if button.IconQuestTexture then button.IconQuestTexture:Hide() end
    if button.NewItemTexture then
        button.NewItemTexture:Hide()
        button.NewItemTexture:SetAlpha(0)
    end
    if button.BattlepayItemTexture then button.BattlepayItemTexture:Hide() end

    -- Saved inventories are not the logged-in bags. The container mixin would
    -- otherwise match these slots against the current character and wash them.
    function button:GetItemContextMatchResult()
        return ItemButtonUtil.ItemContextMatchResult.DoesNotApply
    end

    button._skinnedIcon = button.icon
    OneWoW_GUI:SkinIconFrame(button, { preset = "slot" })
    button.icon:SetDrawLayer("ARTWORK")

    ns:ApplyItemButtonMixin(button)

    button:SetScript("OnEnter", ShowTooltip)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    button:SetScript("OnClick", function(myself)
        if myself.owb_itemInfo and myself.owb_itemInfo.hyperlink and IsModifiedClick("CHATLINK") then
            ChatEdit_InsertLink(myself.owb_itemInfo.hyperlink)
        end
    end)

    button:Hide()
    return button
end

function Pool:Acquire(parent)
    local button
    if #available > 0 then
        button = tremove(available)
    else
        button = Pool:CreateButton(parent)
    end
    if parent then
        button:SetParent(parent)
    end
    active[button] = true
    return button
end

function Pool:Release(button)
    if not button or not active[button] then return end
    if ns.Masque then
        ns.Masque:UnskinItemButton(button)
    end
    button:Hide()
    button:ClearAllPoints()
    button:SetAlpha(1)
    button.owb_hasItem = false
    button.owb_itemInfo = nil
    button.owb_saved = true
    button._owb_isJunk = false
    if button._owbUnusableOverlay then
        button._owbUnusableOverlay:Hide()
    end
    OneWoW.OverlayEngine:CleanButton(button)
    PaintEmptySlot(button)
    active[button] = nil
    tinsert(available, button)
end

function Pool:ReleaseAll()
    for button in pairs(active) do
        Pool:Release(button)
    end
end

--- Fill a saved button from a Storage slot record, or mark it empty.
---@param button table
---@param rec table|nil
---@param bagID number
---@param slotID number
---@param isGuild boolean
---@param containerType string|nil
function Pool:Bind(button, rec, bagID, slotID, isGuild, containerType)
    button.owb_saved = true
    button.owb_bagID = bagID
    button.owb_slotID = slotID
    button.owb_isGuildBank = isGuild == true
    button.owb_isBank = containerType == "character_bank" or containerType == "warband_bank" or containerType == "guild_bank"
    button.owb_savedContainer = containerType
    button.owb_categoryName = nil
    button._owb_expansionID = nil

    if rec and rec.itemID then
        local texture = rec.texture or C_Item.GetItemIconByID(rec.itemID)
        button.owb_hasItem = true
        button.owb_itemInfo = {
            itemID = rec.itemID,
            hyperlink = rec.itemLink,
            stackCount = rec.stackCount or 1,
            quality = rec.quality,
            saved = true,
            containerType = containerType,
        }
        SetItemButtonTexture(button, texture)
        button.icon:SetTexCoord(ICON_TRIM[1], ICON_TRIM[2], ICON_TRIM[3], ICON_TRIM[4])
        button.icon:Show()
        SetItemButtonCount(button, rec.stackCount or 1)
        if button.EmptyBagIcon then
            button.EmptyBagIcon:Hide()
        end
        if button.IconBorder then button.IconBorder:Hide() end
        local masqueActive = ns.Masque and ns.Masque:IsActive()
        if not masqueActive then
            OneWoW_GUI:UpdateIconQuality(button, nil)
        end
        if button.SetItemButtonQuality then
            button:SetItemButtonQuality(rec.quality, rec.itemLink, false)
            if button.IconBorder and not masqueActive then
                button.IconBorder:Hide()
            end
        end
        local props = ns:GetButtonProps(button)
        button._owb_sortName = props and props.nameRaw ~= "" and props.nameRaw or nil
        button._owb_ilvl = props and props.ilvl and props.ilvl > 0 and props.ilvl or nil
        button._owb_expansionID = (props and props.expansionID ~= -1) and props.expansionID or nil
        button._owb_classID = props and props.classID or nil
        button._owb_subClassID = props and props.subClassID or nil
        button._owb_itemQuality = rec.quality
        local isJunk = props and props.isJunk or false
        button._owb_isJunk = isJunk
        button:OWB_UpdateJunkDim(true, isJunk)
        button:OWB_UpdateUnusableOverlay(true, button.owb_itemInfo, props)
        ns:SyncButtonOverlayDim(button)
        RestoreSlotChrome(button)
    else
        button.owb_hasItem = false
        button.owb_itemInfo = nil
        button._owb_isJunk = false
        button._owb_sortName = nil
        button._owb_ilvl = nil
        button._owb_itemQuality = nil
        button:OWB_UpdateJunkDim(false, false)
        button:OWB_UpdateUnusableOverlay(false, nil, nil)
        OneWoW.OverlayEngine:CleanButton(button)
        PaintEmptySlot(button)
    end

    PaintHighlight(button)
end

--- Re-apply slot fill and border after the button is shown.
---@param button table
function Pool:RefreshChrome(button)
    if not button then return end
    if button.owb_hasItem then
        RestoreSlotChrome(button)
    else
        PaintEmptySlot(button)
    end
end
