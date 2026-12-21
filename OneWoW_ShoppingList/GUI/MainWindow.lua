local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local SE = OneWoW.SearchExpand
local SYMBOLS = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\symbols\\"

local function MatchesShoppingSearch(searchText, itemID, itemLink, displayName, quantity)
    if not searchText or searchText == "" then return true end
    if itemID then
        local itemInfo = {
            hyperlink = itemLink,
            count = quantity or 1,
            quality = C_Item.GetItemQualityByID(itemID)
        }
        local ok, matched = pcall(SE.CheckItem, SE, searchText, itemID, nil, nil, itemInfo)
        if ok then return matched == true end
    end
    return displayName and displayName:lower():find(searchText:lower(), 1, true) ~= nil
end

ns.MainWindow = {}
local MainWindow = ns.MainWindow

local C = ns.Constants

local POOL_SIZE   = 32
local listRowPool = {}
local itemRows    = {}

local mainFrame
local sidebarPanel
local contentPanel
local settingsPanel
local searchBox
local searchAltsBtn
local statusLabel
local searchFilter   = ""
local inSettingsView = false
local contentHeaderFrame
local addButtonRowFrame
local newListBtn
local windowMode = "shopping"
local selectedFarmItemID
local tabShoppingBtn
local tabFarmingBtn
local tabShipmentsBtn
local shipmentsHost
local columnsHost
local farmIntro
local farmAddByIdBtn
local shoppingSidebarScroll
local farmSidebarScrollContainer
local farmDetailPanel
local farmDetail
local farmRowPool = {}
local farmHeaderPool = {}

local function GetDB()
    return ns.db
end

local function GetSettings()
    return GetDB().global.settings
end

local function HideAllRows(pool)
    for _, row in ipairs(pool) do
        row:Hide()
        row:ClearAllPoints()
    end
end

-- Refresh the current list and picker, never a row that may have been recycled.
local loadingNames = {}
---@param itemID number
---@return string|nil
function ns.GetShoppingItemName(itemID)
    local name = C_Item.GetItemNameByID(itemID)
    if not name and not loadingNames[itemID] then
        loadingNames[itemID] = true
        Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
            loadingNames[itemID] = nil
            if C_Item.GetItemNameByID(itemID) then ns.ShoppingList:RequestRefresh() end
        end)
    end
    return name
end

local function DeleteShoppingList(listName)
    local function Delete()
        ns.ShoppingList:DeleteList(listName)
        MainWindow:RefreshSidebar()
        MainWindow:RefreshItemList()
    end
    if GetSettings().confirmListDelete == false then
        Delete()
        return
    end
    ns.Dialogs:ConfirmDialog(
        string.format(L["OWSL_DIALOG_DELETE_CONFIRM"], listName),
        L["OWSL_DIALOG_DELETE_CONFIRM2"], Delete, DELETE, mainFrame, {
            showDontAskAgain = true,
            onDontAskAgain = function() GetSettings().confirmListDelete = false end,
        }
    )
end

local function CreateListRow(parent)
    local row
    row = OneWoW_GUI:CreateListingRow(parent, {
        optionalIcons = {
            {
                id = "favorite", toggle = true, tint = true,
                iconTexture = SYMBOLS .. "fav.png", activeTexture = SYMBOLS .. "fav-filled.png",
                tooltipTitle = L["OWSL_TT_FAVORITE_LIST"],
                tooltipText = L["OWSL_TT_FAVORITE_LIST_DESC"],
                onToggle = function(isFav)
                    ns.ShoppingList:SetListFavorite(row.listName, isFav)
                    MainWindow:RefreshSidebar()
                end,
            },
            {
                id = "delete", iconTexture = SYMBOLS .. "trash.png", tint = true,
                tooltipTitle = L["OWSL_TT_DELETE_LIST"],
                onClick = function() DeleteShoppingList(row.listName) end,
            },
            {
                id = "default", toggle = true, tint = true,
                iconTexture = SYMBOLS .. "home.png",
                tooltipTitle = L["OWSL_TT_DEFAULT_LIST"],
                tooltipText = L["OWSL_TT_DEFAULT_LIST_DESC"],
                onClick = function()
                    ns.ShoppingList:SetDefaultList(row.listName)
                    MainWindow:RefreshSidebar()
                end,
            },
        },
        onClick = function(myself)
            ns.ShoppingList:SetActiveList(myself.listName)
            MainWindow:RefreshSidebar()
            MainWindow:RefreshItemList()
        end,
        contextMenu = function(myself) MainWindow:ShowListContextMenu(myself, myself.listName) end,
    })
    row:Hide()
    return row
end

local function CreateFarmGroupHeader(parent)
    local h = OneWoW_GUI:CreateListingRow(parent, {
        zebra = false,
        contextMenu = function(myself)
            local slot = myself._placeSlot
            ns.ListMenu:Show(myself, {
                { kind = "title", label = myself.title:GetText() },
                { label = L["OWSL_GROUP_ICON"], action = function()
                    OneWoW_GUI:ShowIconSlotPicker(slot, {
                        allowClear = true,
                        defaultNoIcon = true,
                        onAccept = function() MainWindow:RefreshFarmSidebar() end,
                    })
                end },
            })
        end,
    })
    h:Hide()
    return h
end

local function CreateFarmItemRow(parent)
    local function SelectItem(myself)
        selectedFarmItemID = myself.itemID
        MainWindow:RefreshFarmSidebar()
        MainWindow:RefreshFarmDetail()
    end
    local row = OneWoW_GUI:CreateListingRow(parent, {
        icon = true,
        onClick = SelectItem,
        contextMenu = function(myself)
            SelectItem(myself)
            MainWindow:ShowFarmItemContextMenu(myself, selectedFarmItemID)
        end,
    })
    OneWoW_GUI:AttachItemActionTooltip(row, function(myself)
        local _, link = C_Item.GetItemInfo(myself.itemID)
        return {
            link = link, title = myself.title:GetText(),
            actions = { L["OWSL_TT_FARM_SELECT"], L["OWSL_TT_FARM_MENU"], L["OWSL_TT_ROW_DROP"] },
        }
    end)
    MainWindow:RegisterDragDrop(row)
    row:Hide()
    return row
end

local function PaintOwnershipAccent(row, color)
    if not color then
        row:SetLeftAccent()
        return
    end
    local r, g, b = OneWoW_GUI:GetThemeColor("BG_SECONDARY")
    local strength = 0.65
    row:SetLeftAccent(r + (color[1] - r) * strength, g + (color[2] - g) * strength, b + (color[3] - b) * strength)
end

local function ConfigureListRow(row, listName, list, isSelected, isDefault, childCount, ownershipColor)
    row.listName = listName
    local displayName = listName
    local design = OneWoW_GUI:ApplyIconDesign(row, list.iconDesign, row:GetHeight() - 6)
    row._leading = design
    row._textIndent = 0

    if list.isCraftOrder then
        local prefix = "Craft: "
        displayName = listName:sub(#prefix + 1)
        local gap = OneWoW_GUI:GetSpacing("SM")
        if not row.craftIcons then
            row.craftIcons = OneWoW_GUI:CreateIconRow(row, {
                iconSize = row.optionalIcons.favorite:GetWidth(),
                spacing = gap,
                preset = "none",
                icons = { { iconTexture = SYMBOLS .. "craft.png" }, {} },
            })
            OneWoW_GUI:BindThemeColor(row.craftIcons._icons[1]._skinnedIcon, "vertex", "ACCENT_PRIMARY")
        end
        local texture = list.craftedItem and C_Item.GetItemIconByID(list.craftedItem.itemID)
        OneWoW_GUI:UpdateIconTexture(row.craftIcons._icons[2], texture or "Interface\\Icons\\INV_Misc_QuestionMark")
        row.craftIcons:Show()
        row._leading = row.craftIcons
        if design then
            design:ClearAllPoints()
            design:SetPoint("LEFT", row.craftIcons, "RIGHT", gap, 0)
            row._textIndent = design:GetWidth() + gap
        end
    elseif row.craftIcons then
        row.craftIcons:Hide()
    end

    local totalItems = 0
    if list.items then
        for _ in pairs(list.items) do totalItems = totalItems + 1 end
    end
    if list.unresolvedItems then
        for _ in pairs(list.unresolvedItems) do totalItems = totalItems + 1 end
    end

    PaintOwnershipAccent(row, ownershipColor)
    row.optionalIcons.default:SetShown(not list.parentList)
    row.optionalIcons.default:SetActiveVisual(isDefault)
    row.optionalIcons.delete:SetShown(listName ~= ns.MAIN_LIST_KEY)
    row.optionalIcons.favorite:SetActiveVisual(ns.ShoppingList:IsListFavorite(listName))
    row:SetText(1, displayName)
    row:SetRightText(childCount > 0 and string.format("(%d+%d)", totalItems, childCount) or tostring(totalItems))
    row:SetActive(isSelected)
    OneWoW_GUI:BindThemeColor(row.rightText, "text", list.isCraftOrder and "ACCENT_MUTED" or "TEXT_MUTED")
end

local function FitItemText(row)
    local gap = OneWoW_GUI:GetSpacing("SM")
    local title, status = row.title, row.statusText
    title:SetTextScale(1)
    status:SetTextScale(1)
    local room = row.textArea:GetWidth()
    local width = math.ceil(title:GetUnboundedStringWidth()) + 2
    local markWidth = row.statusMark and row.statusMark:GetWidth() + gap or 0
    local countWidth = math.ceil(status:GetUnboundedStringWidth()) + 2
    local reserve = status:IsShown() and markWidth + countWidth + gap or 0
    local stacked = status:IsShown() and width + reserve > room

    -- Relative anchors remain valid even before the scroll child has a width.
    local offset = stacked and row:GetHeight() / 4 or 0
    title:ClearAllPoints()
    title:SetPoint("LEFT", row.textArea, "LEFT", 0, offset)
    status:ClearAllPoints()
    if stacked then
        status:SetPoint("LEFT", row.textArea, "LEFT", markWidth, -offset)
        if room > markWidth and countWidth > room - markWidth then
            status:SetTextScale((room - markWidth) / countWidth)
        end
    else
        status:SetPoint("RIGHT", row.textArea, "RIGHT")
    end
    if room > 0 and width > room then title:SetTextScale(room / width) end
end

local function LayoutItemControls(row)
    local accessoryWidth = row.qtyBox:GetWidth()
    if row.idBox and row.idBox:IsShown() then
        accessoryWidth = accessoryWidth + row.idBox:GetWidth() + 2 * OneWoW_GUI:GetSpacing("SM")
            + math.ceil(row.idLabel:GetUnboundedStringWidth())
    end
    row.accessory:SetWidth(accessoryWidth)
    row:Layout()
    FitItemText(row)
end

local function LayoutShoppingRows(scrollContent)
    local gap = C.GUI.ROW_GAP
    local y = -gap
    local locationRows = scrollContent.locationRows
    local n = 0
    for _, row in ipairs(itemRows) do
        if not row:IsShown() then break end
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
        row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, y)
        LayoutItemControls(row)
        y = y - row:GetHeight() - gap
        if row.isActive then
            for _, text in ipairs(row.data.status.locations) do
                n = n + 1
                local detail = locationRows[n]
                if not detail then
                    detail = OneWoW_GUI:CreateListingRow(scrollContent, { zebra = false })
                    locationRows[n] = detail
                    MainWindow:RegisterDragDrop(detail)
                end
                detail:ClearAllPoints()
                detail:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 16, y)
                detail:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, y)
                detail:SetText(1, text)
                detail:Show()
                y = y - detail:GetHeight() - gap
            end
        end
    end
    for i = n + 1, #locationRows do locationRows[i]:Hide() end
    scrollContent:SetHeight(math.abs(y) + 10)
end

local function CreateFarmIntro(parent)
    local card = OneWoW_GUI:CreateFrame(parent, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT, shadow = true,
        bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE",
    })
    card:SetPoint("TOPLEFT")
    card:SetPoint("TOPRIGHT")
    local pad = OneWoW_GUI:GetSpacing("SM")
    local text = OneWoW_GUI:CreateFS(card, 12)
    text:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -pad)
    text:SetPoint("TOPRIGHT", card, "TOPRIGHT", -pad, -pad)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(true)
    text:SetText(L["OWSL_FARM_DESC"])
    OneWoW_GUI:BindThemeColor(text, "text", "TEXT_SECONDARY")
    local function Measure()
        card:SetHeight(math.ceil(text:GetStringHeight()) + 2 * pad)
    end
    parent:HookScript("OnSizeChanged", Measure)
    card:HookScript("OnShow", Measure)
    OneWoW_GUI:AddFontReflow(card, Measure)
    Measure()
    return card
end

local function ShowShipments(host)
    local function Failed(reason)
        if host ~= shipmentsHost or not host:IsVisible() then return end
        host.notice:SetText(L["MAIL"] .. ": " .. OneWoW:GetLoadFailureText(reason or "UNKNOWN"))
        host.notice:Show()
    end
    host.notice:Hide()
    OneWoW:WithAddon("OneWoW_Mail", function()
        if host ~= shipmentsHost or not host:IsVisible() then return end
        if not OneWoW_Mail_API then return Failed("MISSING") end
        if not host.panel then host.panel = OneWoW_Mail_API.CreateShipmentsPanel(host) end
        host.panel:Show()
    end, Failed, { deferInCombat = true })
end

function MainWindow:Create()
    if mainFrame then return end

    local position = GetDB().global.mainFramePosition
    local gui = C.GUI
    mainFrame = OneWoW_GUI:CreateFrame(UIParent, {
        name     = "OneWoW_ShoppingList_MainFrame",
        width    = math.max(gui.MIN_WIDTH, position.width or gui.WINDOW_WIDTH),
        height   = math.max(gui.MIN_HEIGHT, position.height or gui.WINDOW_HEIGHT),
        backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT,
    })
    mainFrame:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
    mainFrame:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    mainFrame:SetResizable(true)
    OneWoW_GUI:BindWindowFit(mainFrame, {
        setBounds = function(frame, sw, sh)
            frame:SetResizeBounds(gui.MIN_WIDTH, gui.MIN_HEIGHT, math.max(gui.MIN_WIDTH, sw), math.max(gui.MIN_HEIGHT, sh))
        end,
    })
    OneWoW_GUI:RestoreWindowAnchor(mainFrame, position)
    OneWoW_GUI:RegisterFontRoot(mainFrame)
    mainFrame:SetFrameStrata("MEDIUM")
    mainFrame:SetToplevel(true)
    mainFrame:HookScript("OnHide", function()
        OneWoW_GUI:SaveWindowPosition(mainFrame, GetDB().global.mainFramePosition)
    end)
    mainFrame:Hide()

    tinsert(UISpecialFrames, "OneWoW_ShoppingList_MainFrame")

    local titleBar = OneWoW_GUI:CreateTitleBar(mainFrame, {
        title     = L["OWSL_WINDOW_TITLE"],
        showBrand = true,
        onClose   = function() mainFrame:Hide() end,
    })
    OneWoW_GUI:BindWindowDrag(mainFrame, { handles = { mainFrame, titleBar } })
    local grip = OneWoW_GUI:CreateResizeGrip(mainFrame, {
        onMouseUp = function()
            OneWoW_GUI:SaveWindowPosition(mainFrame, GetDB().global.mainFramePosition)
        end,
    })

    local tabBar = OneWoW_GUI:CreateLayoutFrame(mainFrame)
    local pageHost = OneWoW_GUI:CreatePageHost(mainFrame, {
        titleBar = titleBar, tabs = tabBar, topGap = OneWoW_GUI:GetSpacing("XS"),
        bottomInset = grip:GetHeight(),
    })
    local settingsBtn = OneWoW_GUI:CreateSettingsButton(mainFrame, {
        onClick = function() MainWindow:ToggleSettings() end,
    })
    titleBar:SetDockInsetTarget(tabBar, settingsBtn)

    tabShoppingBtn = OneWoW_GUI:CreateFitTextButton(tabBar, { text = L["OWSL_TAB_SHOPPING"], height = 22, toggleable = true })
    tabShoppingBtn:SetPoint("LEFT", tabBar, "LEFT", 0, 0)
    tabShoppingBtn:SetScript("OnClick", function() MainWindow:SetWindowMode("shopping") end)
    tabFarmingBtn = OneWoW_GUI:CreateFitTextButton(tabBar, {
        text = L["FARMING"], height = 22, toggleable = true,
        tooltipTitle = L["FARMING"], tooltipText = L["OWSL_FARM_DESC"],
    })
    tabFarmingBtn:SetPoint("LEFT", tabShoppingBtn, "RIGHT", 6, 0)
    tabFarmingBtn:SetScript("OnClick", function() MainWindow:SetWindowMode("farming") end)
    tabShipmentsBtn = OneWoW_GUI:CreateFitTextButton(tabBar, { text = L["TAB_SHIPMENTS"], height = 22, toggleable = true })
    tabShipmentsBtn:SetPoint("LEFT", tabFarmingBtn, "RIGHT", 6, 0)
    tabShipmentsBtn:SetScript("OnClick", function() MainWindow:SetWindowMode("shipments") end)

    local function FitTabStrip()
        tabBar:SetHeight(math.max(C.GUI.TAB_STRIP_HEIGHT, titleBar._dock:GetHeight(),
            tabShoppingBtn:GetHeight(), tabFarmingBtn:GetHeight(), tabShipmentsBtn:GetHeight()))
    end
    tabShoppingBtn:HookScript("OnSizeChanged", FitTabStrip)
    tabFarmingBtn:HookScript("OnSizeChanged", FitTabStrip)
    tabShipmentsBtn:HookScript("OnSizeChanged", FitTabStrip)
    FitTabStrip()

    shipmentsHost = OneWoW_GUI:CreateLayoutFrame(pageHost)
    shipmentsHost:SetAllPoints()
    shipmentsHost:Hide()
    shipmentsHost.notice = OneWoW_GUI:CreateFS(shipmentsHost, 12)
    shipmentsHost.notice:SetAllPoints()
    shipmentsHost.notice:SetJustifyH("CENTER")
    OneWoW_GUI:BindThemeColor(shipmentsHost.notice, "text", "TEXT_WARNING")
    shipmentsHost:HookScript("OnShow", ShowShipments)
    shipmentsHost:HookScript("OnHide", function(host)
        if host.panel then host.panel:Hide() end
    end)

    local columnGap = OneWoW_GUI:SettingsPageGap()
    farmIntro = CreateFarmIntro(pageHost)
    columnsHost = OneWoW_GUI:CreateLayoutFrame(pageHost)
    columnsHost:SetPoint("TOPLEFT")
    columnsHost:SetPoint("BOTTOMRIGHT")
    sidebarPanel = OneWoW_GUI:CreateLayoutFrame(columnsHost)
    sidebarPanel:SetPoint("TOPLEFT")
    sidebarPanel:SetPoint("BOTTOMLEFT")
    sidebarPanel:SetWidth(C.GUI.SIDEBAR_WIDTH)

    local divider = OneWoW_GUI:CreateDivider(columnsHost)
    divider:ClearAllPoints()
    divider:SetWidth(1)
    divider:SetPoint("TOP", sidebarPanel, "TOPRIGHT", columnGap / 2, 0)
    divider:SetPoint("BOTTOM", sidebarPanel, "BOTTOMRIGHT", columnGap / 2, 0)

    local sidebarHeader = OneWoW_GUI:CreateFrame(sidebarPanel, {
        bgColor     = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    sidebarHeader:SetHeight(34)
    sidebarHeader:SetPoint("TOPLEFT",  sidebarPanel, "TOPLEFT",  0, 0)
    sidebarHeader:SetPoint("TOPRIGHT", sidebarPanel, "TOPRIGHT", 0, 0)

    newListBtn = OneWoW_GUI:CreateFitTextButton(sidebarHeader, { text = L["OWSL_BTN_NEW_LIST"], height = 22 })
    newListBtn:SetPoint("LEFT", sidebarHeader, "LEFT", 6, 0)
    newListBtn:SetScript("OnClick", function()
        ns.Dialogs:InputDialog(L["OWSL_DIALOG_NEW_LIST"], "", function(name)
            if name == "" then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ENTER_LIST_NAME"])
                return
            end
            local ok, err = ns.ShoppingList:CreateList(name)
            if not ok then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. (err or ""))
            else
                ns.ShoppingList:SetActiveList(name)
                MainWindow:RefreshSidebar()
                MainWindow:RefreshItemList()
            end
        end)
    end)

    farmAddByIdBtn = OneWoW_GUI:CreateFitTextButton(sidebarHeader, { text = L["ADD_BY_ID"], height = 22 })
    farmAddByIdBtn:SetPoint("LEFT", sidebarHeader, "LEFT", 6, 0)
    farmAddByIdBtn:Hide()
    farmAddByIdBtn:SetScript("OnClick", function()
        ns.Dialogs:InputDialog(L["OWSL_DIALOG_ADD_BY_ID"], "", function(val)
            local id = tonumber(val)
            if not id or id <= 0 then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ENTER_VALID_ID"])
                return
            end
            local ok = ns.FarmList:AddItem(id, "farming")
            if ok then
                selectedFarmItemID = id
                local name = C_Item.GetItemNameByID(id) or string.format(L["OWSL_ITEM_PREFIX"], id)
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, L["FARMING"]))
                MainWindow:RefreshFarmSidebar()
                MainWindow:RefreshFarmDetail()
            else
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["INVALID_ITEM_ID"])
            end
        end, L["OWSL_BTN_ADD"])
    end)

    shoppingSidebarScroll = OneWoW_GUI:CreateLayoutFrame(sidebarPanel)
    shoppingSidebarScroll:SetPoint("TOPLEFT",     sidebarHeader, "BOTTOMLEFT")
    shoppingSidebarScroll:SetPoint("BOTTOMRIGHT", sidebarPanel, "BOTTOMRIGHT", 0,   0)

    local sidebarScrollFrame, sidebarScrollContent = OneWoW_GUI:CreateScrollFrame(shoppingSidebarScroll, {})
    sidebarPanel.scrollFrame   = sidebarScrollFrame
    sidebarPanel.scrollContent = sidebarScrollContent

    for i = 1, POOL_SIZE do
        listRowPool[i] = CreateListRow(sidebarScrollContent)
    end

    farmSidebarScrollContainer = OneWoW_GUI:CreateLayoutFrame(sidebarPanel)
    farmSidebarScrollContainer:SetPoint("TOPLEFT",     sidebarHeader, "BOTTOMLEFT")
    farmSidebarScrollContainer:SetPoint("BOTTOMRIGHT", sidebarPanel, "BOTTOMRIGHT", 0,   0)
    farmSidebarScrollContainer:Hide()

    local farmScrollFrame, farmScrollContent = OneWoW_GUI:CreateScrollFrame(farmSidebarScrollContainer, {})
    sidebarPanel.farmScrollFrame   = farmScrollFrame
    sidebarPanel.farmScrollContent = farmScrollContent

    OneWoW_GUI:AddFontReflow(sidebarPanel, function() MainWindow:RefreshSidebar() end)

    contentPanel = OneWoW_GUI:CreateLayoutFrame(columnsHost)
    contentPanel:SetPoint("TOPLEFT", sidebarPanel, "TOPRIGHT", columnGap, 0)
    contentPanel:SetPoint("BOTTOMRIGHT")

    local contentHeader = OneWoW_GUI:CreateFrame(contentPanel, {
        bgColor     = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    contentHeader:SetHeight(34)
    contentHeader:SetPoint("TOPLEFT",  contentPanel, "TOPLEFT",  0, 0)
    contentHeader:SetPoint("TOPRIGHT", contentPanel, "TOPRIGHT", 0, 0)

    local importBtn = OneWoW_GUI:CreateFitTextButton(contentHeader, { text = L["OWSL_BTN_IMPORT"], height = 22 })
    importBtn:SetPoint("RIGHT", contentHeader, "RIGHT", -4, 0)
    importBtn:SetScript("OnClick", function()
        ns.Dialogs:ImportDialog(function(text)
            local activeList = ns.ShoppingList:GetActiveListName()
            local ok, count, nameOnly = ns.ShoppingList:ImportTextFormat(text, activeList)
            if ok then
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_IMPORTED_SUMMARY"], count - (nameOnly or 0), nameOnly or 0))
                if nameOnly and nameOnly > 0 then
                    print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_BY_NAME_NOTE"], nameOnly))
                end
                MainWindow:RefreshItemList()
                if nameOnly and nameOnly > 0 then
                    C_Timer.After(0.5, function()
                        ns.ShoppingList:ScanUnresolvedItems(activeList)
                        MainWindow:RefreshItemList()
                    end)
                end
            else
                print(L["ADDON_CHAT_PREFIX"] .. " " .. (count or L["OWSL_MSG_NO_VALID_ITEMS"]))
            end
        end, mainFrame)
    end)

    local scanBtn = OneWoW_GUI:CreateFitTextButton(contentHeader, {
        text = L["OWSL_BTN_SCAN_ALL"], height = 22,
        tooltipAnchor = "ANCHOR_BOTTOM", tooltipTitle = L["OWSL_TT_SCAN_ALL_TITLE"],
        tooltipText = table.concat({
            L["OWSL_TT_SCAN_ALL_DESC"], L["OWSL_TT_SCAN_ALL_AUTO"], L["OWSL_TT_SCAN_ALL_IMPORTANT"],
        }, "\n"),
    })
    scanBtn:SetPoint("RIGHT", importBtn, "LEFT", -4, 0)
    scanBtn:SetScript("OnClick", function()
        local activeList = ns.ShoppingList:GetActiveListName()
        ns.ShoppingList:ScanUnresolvedItems(activeList)
        MainWindow:RefreshItemList()
    end)

    searchAltsBtn = OneWoW_GUI:CreateCheckbox(contentHeader, {
        label = L["OWSL_LABEL_SEARCH_ALTS"], labelSide = "left",
    })
    searchAltsBtn:SetPoint("RIGHT", scanBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    searchAltsBtn:SetScript("OnClick", function(myself)
        local activeList = ns.ShoppingList:GetActiveListName()
        local list = ns.ShoppingList:GetList(activeList)
        if list then
            list.searchAlts = myself:GetChecked()
            ns.ShoppingList:RequestRefresh()
        end
    end)
    OneWoW_GUI:AttachPlatedTooltip(searchAltsBtn, {
        tooltipAnchor = "ANCHOR_BOTTOM", tooltipTitle = L["OWSL_LABEL_SEARCH_ALTS"],
        tooltipText = L["OWSL_TT_SEARCH_ALTS_DESC"]:format(ACCOUNT_BANK_PANEL_TITLE),
    })

    local searchLabel = OneWoW_GUI:CreateFS(contentHeader, 10)
    searchLabel:SetPoint("LEFT", contentHeader, "LEFT", 8, 0)
    searchLabel:SetText(L["OWSL_LABEL_SEARCH"])
    searchLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

    searchBox = OneWoW_GUI:CreateEditBox(contentHeader, { name = "OWSL_SearchBox", height = 22 })
    local shopHelpBtn = OneWoW_GUI:CreateKeywordHelpButton(contentHeader, { size = 20, editBox = searchBox })
    shopHelpBtn:SetPoint("RIGHT", searchAltsBtn.label, "LEFT", -8, 0)
    searchBox:SetPoint("LEFT", searchLabel, "RIGHT", 4, 0)
    searchBox:SetPoint("RIGHT", shopHelpBtn, "LEFT", -8, 0)
    searchBox:SetScript("OnTextChanged", function(myself, userInput)
        if userInput then
            searchFilter = myself:GetText():lower()
            MainWindow:RefreshItemList()
        end
    end)
    OneWoW_GUI:AttachSearchTooltip(searchBox)

    contentHeaderFrame = contentHeader

    local addButtonRow = OneWoW_GUI:CreateFrame(contentPanel, {
        bgColor     = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    addButtonRow:SetHeight(32)
    addButtonRow:SetPoint("BOTTOMLEFT",  contentPanel, "BOTTOMLEFT",  0, 0)
    addButtonRow:SetPoint("BOTTOMRIGHT", contentPanel, "BOTTOMRIGHT", 0, 0)
    addButtonRowFrame = addButtonRow

    statusLabel = OneWoW_GUI:CreateFS(addButtonRow, 10)
    statusLabel:SetPoint("LEFT", addButtonRow, "LEFT", 8, 0)
    statusLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    local dragBtn = OneWoW_GUI:CreateFitTextButton(addButtonRow, { text = L["DRAG_ITEM_HERE"], height = 24 })
    dragBtn:SetPoint("RIGHT", addButtonRow, "RIGHT", -4, 0)

    local function HandleDrop()
        local dragType, id = GetCursorInfo()
        if dragType == "item" then
            ClearCursor()
            local activeList = ns.ShoppingList:GetActiveListName()
            local ok = ns.ShoppingList:AddItemToList(activeList, id, 1)
            if ok then
                local name = id and C_Item.GetItemNameByID(id) or string.format(L["OWSL_ITEM_PREFIX"], id)
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, activeList))
                MainWindow:RefreshItemList()
            end
        end
    end

    dragBtn:SetScript("OnReceiveDrag", HandleDrop)
    dragBtn:SetScript("OnClick",       HandleDrop)

    local addByIdBtn = OneWoW_GUI:CreateFitTextButton(addButtonRow, { text = L["ADD_BY_ID"], height = 24 })
    addByIdBtn:SetPoint("RIGHT", dragBtn, "LEFT", -4, 0)
    addByIdBtn:SetScript("OnClick", function()
        ns.Dialogs:InputDialog(L["OWSL_DIALOG_ADD_BY_ID"], "", function(val)
            local id = tonumber(val)
            if not id or id <= 0 then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ENTER_VALID_ID"])
                return
            end
            local activeList = ns.ShoppingList:GetActiveListName()
            local ok = ns.ShoppingList:AddItemToList(activeList, id, 1)
            if ok then
                local name = C_Item.GetItemNameByID(id) or string.format(L["OWSL_ITEM_PREFIX"], id)
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, activeList))
                MainWindow:RefreshItemList()
            else
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["INVALID_ITEM_ID"])
            end
        end, L["OWSL_BTN_ADD"])
    end)

    local listContainer = OneWoW_GUI:CreateLayoutFrame(contentPanel)
    listContainer:SetPoint("TOPLEFT",     contentHeader,  "BOTTOMLEFT",  0,  -2)
    listContainer:SetPoint("BOTTOMRIGHT", addButtonRow,   "TOPRIGHT",    0,   2)

    local _, scrollContent = OneWoW_GUI:CreateScrollFrame(listContainer, {})
    contentPanel.listContainer  = listContainer
    contentPanel.scrollContent  = scrollContent
    scrollContent.locationRows = {}
    scrollContent.rowWidth = scrollContent:GetWidth()
    OneWoW_GUI:AddFontReflow(scrollContent, function() LayoutShoppingRows(scrollContent) end)
    scrollContent:HookScript("OnSizeChanged", function(myself, width)
        if myself.rowWidth == width then return end
        myself.rowWidth = width
        LayoutShoppingRows(myself)
    end)

    self:BuildSettingsPanel(pageHost)
    self:BuildFarmDetailPanel()
    self:RegisterDragDrop(mainFrame)
    self:ApplyWindowMode()

    ns.ShoppingList:SetActiveList(ns.ShoppingList:GetActiveListName())
end

function MainWindow:BuildSettingsPanel(pageHost)
    settingsPanel = OneWoW_GUI:CreateFrame(pageHost, {
        backdrop    = OneWoW_GUI.Constants.BACKDROP_SOFT,
        bgColor     = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
    })
    settingsPanel:SetAllPoints(pageHost)
    settingsPanel:Hide()

    local gap = OneWoW_GUI:SettingsPageGap()
    local settingsTitle = OneWoW_GUI:CreateFS(settingsPanel, 16)
    settingsTitle:SetPoint("TOPLEFT", settingsPanel, "TOPLEFT", gap, -gap)
    settingsTitle:SetText(SETTINGS)
    settingsTitle:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))

    local backBtn = OneWoW_GUI:CreateFitTextButton(settingsPanel, { text = BACK, height = 24 })
    backBtn:SetPoint("TOPRIGHT", settingsPanel, "TOPRIGHT", -gap, -gap)
    backBtn:SetScript("OnClick", function() MainWindow:ToggleSettings() end)

    local settingsScrollContainer = OneWoW_GUI:CreatePageHost(settingsPanel, { below = backBtn })
    local _, scrollContent = OneWoW_GUI:CreateSettingsPage(settingsScrollContainer)
    local yOff = 0

    local curS = GetSettings()

    local tooltipCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_ENABLE_TOOLTIP"] })
    tooltipCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    tooltipCb:SetChecked(curS.enableTooltips)
    tooltipCb:SetScript("OnClick", function(myself)
        GetSettings().enableTooltips = myself:GetChecked()
    end)
    yOff = yOff - 26

    local bagBtnCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_SHOW_BAG_BUTTONS"] })
    bagBtnCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    bagBtnCb:SetChecked(curS.showBagButtons ~= false)
    bagBtnCb:SetScript("OnClick", function(myself)
        GetSettings().showBagButtons = myself:GetChecked()
        ns.BagButton:UpdateVisibility()
    end)
    yOff = yOff - 26

    local profBtnCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_SHOW_PROF_BUTTONS"] })
    profBtnCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    profBtnCb:SetChecked(curS.showProfessionButtons ~= false)
    profBtnCb:SetScript("OnClick", function(myself)
        GetSettings().showProfessionButtons = myself:GetChecked()
        ns.ProfessionUI:UpdateVisibility()
    end)
    yOff = yOff - 26

    local ordersBtnCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_SHOW_ORDERS_BUTTONS"] })
    ordersBtnCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    ordersBtnCb:SetChecked(curS.showOrdersButtons ~= false)
    ordersBtnCb:SetScript("OnClick", function(myself)
        GetSettings().showOrdersButtons = myself:GetChecked()
        if ns.OrdersUI and ns.OrdersUI.UpdateVisibility then
            ns.OrdersUI:UpdateVisibility()
        end
    end)
    yOff = yOff - 26

    local ahBtnCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_SHOW_AH_BUTTON"] })
    ahBtnCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    ahBtnCb:SetChecked(curS.showAHButton ~= false)
    ahBtnCb:SetScript("OnClick", function(myself)
        GetSettings().showAHButton = myself:GetChecked()
        ns.BagButton:UpdateAHVisibility()
    end)
    yOff = yOff - 30

    local function AddSectionHeader(text, y)
        local h = OneWoW_GUI:CreateFS(scrollContent, 11)
        h:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
        h:SetText(text)
        h:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        return h
    end

    AddSectionHeader(L["OWSL_SETTINGS_CONFIRMATIONS"], yOff)
    yOff = yOff - 22

    local confirmItemCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_CONFIRM_ITEM_DELETE"] })
    confirmItemCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    confirmItemCb:SetChecked(curS.confirmItemDelete ~= false)
    confirmItemCb:SetScript("OnClick", function(myself)
        GetSettings().confirmItemDelete = myself:GetChecked()
    end)
    yOff = yOff - 26

    local confirmListCb = OneWoW_GUI:CreateCheckbox(scrollContent, { label = L["OWSL_SETTINGS_CONFIRM_LIST_DELETE"] })
    confirmListCb:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    confirmListCb:SetChecked(curS.confirmListDelete ~= false)
    confirmListCb:SetScript("OnClick", function(myself)
        GetSettings().confirmListDelete = myself:GetChecked()
    end)
    yOff = yOff - 30

    local function SetStatusText(status, detected)
        if detected then
            status:SetText(L["OWSL_SETTINGS_DETECTED"])
            status:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_FEATURES_ENABLED"))
        else
            status:SetText(L["OWSL_SETTINGS_NOT_DETECTED"])
            status:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    end

    local function AddStatusRow(labelText, detected, y)
        local lbl = OneWoW_GUI:CreateFS(scrollContent, 12)
        lbl:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
        lbl:SetText(labelText)
        lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

        local status = OneWoW_GUI:CreateFS(scrollContent, 12)
        status:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 220, y)
        SetStatusText(status, detected)
        return status
    end

    AddSectionHeader(L["OWSL_SETTINGS_ADDON_STATUS"], yOff)
    yOff = yOff - 22

    local altStatus = AddStatusRow(L["OWSL_SETTINGS_ALT_ACCESS"], ns.DataAccess:HasAltData(), yOff); yOff = yOff - 20
    local warbandStatus = AddStatusRow(L["OWSL_SETTINGS_WARBAND_ACCESS"], ns.DataAccess:HasAltData(), yOff); yOff = yOff - 20
    local recipeStatus = AddStatusRow(L["OWSL_SETTINGS_RECIPE_DATA"], ns.DataAccess:HasRecipeData(), yOff); yOff = yOff - 24

    function MainWindow:RefreshAddonStatus()
        if not altStatus then return end
        local hasAlt = ns.DataAccess:HasAltData()
        SetStatusText(altStatus, hasAlt)
        SetStatusText(warbandStatus, hasAlt)
        SetStatusText(recipeStatus, ns.DataAccess:HasRecipeData())
    end

    AddSectionHeader(L["OWSL_SETTINGS_KEYBINDS"], yOff)
    yOff = yOff - 22

    local function AddKeybindRow(labelText, bindingName, y)
        local lbl = OneWoW_GUI:CreateFS(scrollContent, 12)
        lbl:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
        lbl:SetText(labelText)
        lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))

        local binding = GetBindingKey(bindingName)
        local bVal = OneWoW_GUI:CreateFS(scrollContent, 12)
        bVal:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 220, y)
        bVal:SetText(binding or NOT_BOUND)
        if binding then
            bVal:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
        else
            bVal:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end
    end

    AddKeybindRow(L["OWSL_SETTINGS_TOGGLE_KEY"],   "ONEWOW_SHOPPING_LIST_TOGGLE",   yOff); yOff = yOff - 20
    AddKeybindRow(L["OWSL_SETTINGS_ADD_ITEM_KEY"], "ONEWOW_SHOPPING_LIST_ADD_ITEM", yOff); yOff = yOff - 20

    local bindInfoLabel = OneWoW_GUI:CreateFS(scrollContent, 10)
    bindInfoLabel:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, yOff)
    bindInfoLabel:SetText(L["OWSL_SETTINGS_KEYBIND_INFO"])
    bindInfoLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    scrollContent:SetHeight(math.abs(yOff) + 20)
end

function MainWindow:Rebuild()
    if mainFrame then
        OneWoW_GUI:UnregisterFontRoot(mainFrame)
        mainFrame:Hide()
    end
    mainFrame          = nil
    sidebarPanel       = nil
    contentPanel       = nil
    settingsPanel      = nil
    contentHeaderFrame = nil
    addButtonRowFrame  = nil
    newListBtn         = nil
    tabShoppingBtn     = nil
    tabFarmingBtn      = nil
    tabShipmentsBtn    = nil
    shipmentsHost      = nil
    columnsHost        = nil
    farmIntro          = nil
    farmAddByIdBtn     = nil
    shoppingSidebarScroll = nil
    farmSidebarScrollContainer = nil
    farmDetailPanel    = nil
    farmDetail         = nil
    farmHeaderPool     = {}
    searchBox          = nil
    searchAltsBtn      = nil
    statusLabel        = nil
    inSettingsView     = false
    listRowPool        = {}
    itemRows           = {}
    farmRowPool        = {}
end

function MainWindow:ShowSettings()
    self:Show()
    if not inSettingsView then self:ToggleSettings() end
end

function MainWindow:ToggleSettings()
    inSettingsView = not inSettingsView
    self:ApplyWindowMode()
    if inSettingsView then self:RefreshAddonStatus() end
end

function MainWindow:RegisterDragDrop(frame)
    frame:SetScript("OnReceiveDrag", function()
        if inSettingsView or windowMode == "shipments" then return end
        local dragType, id = GetCursorInfo()
        if dragType ~= "item" then return end
        ClearCursor()
        if windowMode == "farming" then
            local ok = ns.FarmList:AddItem(id, "farming")
            if ok then
                selectedFarmItemID = id
                local name = id and C_Item.GetItemNameByID(id) or string.format(L["OWSL_ITEM_PREFIX"], id)
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, L["FARMING"]))
                MainWindow:RefreshFarmSidebar()
                MainWindow:RefreshFarmDetail()
            end
            return
        end
        local activeList = ns.ShoppingList:GetActiveListName()
        local ok = ns.ShoppingList:AddItemToList(activeList, id, 1)
        if ok then
            local name = id and C_Item.GetItemNameByID(id) or string.format(L["OWSL_ITEM_PREFIX"], id)
            print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, activeList))
            MainWindow:RefreshItemList()
        end
    end)
end

function MainWindow:RefreshSidebar()
    if windowMode == "shipments" then return end
    if windowMode == "farming" then
        self:RefreshFarmSidebar()
        return
    end
    if not sidebarPanel then return end

    HideAllRows(listRowPool)

    local allLists    = ns.ShoppingList:GetAllLists()
    local activeList  = ns.ShoppingList:GetActiveListName()
    local defaultList = ns.ShoppingList:GetDefaultListName()

    local parentLists = {}
    local childrenOf  = {}

    for listName, listData in pairs(allLists) do
        if listData.parentList then
            childrenOf[listData.parentList] = childrenOf[listData.parentList] or {}
            table.insert(childrenOf[listData.parentList], listName)
        else
            table.insert(parentLists, listName)
        end
    end

    table.sort(parentLists, function(a, b)
        if a == defaultList then return true end
        if b == defaultList then return false end
        local fa = ns.ShoppingList:IsListFavorite(a)
        local fb = ns.ShoppingList:IsListFavorite(b)
        if fa ~= fb then return fa end
        if a == ns.MAIN_LIST_KEY then return true end
        if b == ns.MAIN_LIST_KEY then return false end
        return a < b
    end)

    local scrollContent = sidebarPanel.scrollContent
    local rowIdx  = 1
    local yOff    = 0

    local INDENT   = { [0] = 0,  [1] = 16, [2] = 28, [3] = 40 }
    local MAX_DEPTH = 3

    local function RenderListEntry(listName, depth)
        if rowIdx > POOL_SIZE then return end

        local row        = listRowPool[rowIdx]
        local isSelected = (listName == activeList)
        local isDefault  = (depth == 0) and (listName == defaultList)
        local childCount = childrenOf[listName] and #childrenOf[listName] or 0
        local color = ns.ShoppingList:GetListOwnershipColor(listName, childrenOf)
        ConfigureListRow(row, listName, allLists[listName], isSelected, isDefault, childCount, color)

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT",  scrollContent, "TOPLEFT",  INDENT[depth], -yOff)
        row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, -yOff)
        row:Show()
        rowIdx = rowIdx + 1
        yOff   = yOff + row:GetHeight() + C.GUI.ROW_GAP

        if depth < MAX_DEPTH then
            local children = childrenOf[listName]
            if children then
                table.sort(children)
                for _, childName in ipairs(children) do
                    RenderListEntry(childName, depth + 1)
                end
            end
        end
    end

    for _, listName in ipairs(parentLists) do
        RenderListEntry(listName, 0)
    end

    scrollContent:SetHeight(math.max(yOff + 4, 1))
end

local function SearchAuctionHouse(displayName)
    if not displayName or displayName == "" then
        return
    end
    if AuctionHouseFrame and AuctionHouseFrame:IsVisible() then
        AuctionHouseFrame.SearchBar:SetSearchText(displayName)
        AuctionHouseFrame.SearchBar:StartSearch()
        print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_AH"], displayName))
        return
    end
    print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_OPEN_AH_FIRST"])
end

local function RemoveShoppingItem(listName, data)
    local function Remove()
        if data.isUnresolved then
            ns.ShoppingList:RemoveUnresolvedItem(listName, data.key)
        else
            ns.ShoppingList:RemoveItemFromList(listName, data.itemID)
        end
        MainWindow:RefreshItemList()
    end
    if data.isUnresolved or GetSettings().confirmItemDelete == false then
        Remove()
        return
    end
    ns.Dialogs:ConfirmDialog(
        L["OWSL_DIALOG_DELETE_CONFIRM"]:format(data.displayName),
        L["OWSL_DIALOG_DELETE_CONFIRM2"], Remove, DELETE, mainFrame, {
            showDontAskAgain = true,
            onDontAskAgain = function() GetSettings().confirmItemDelete = false end,
        }
    )
end

local function CraftShoppingItem(listName, data)
    if not data.isCraftable then return end
    local choices = ns.ShoppingList:GetRecipeChoices(data.recipes, data.quantity)
    ns.Dialogs:RecipeSelectDialog(data, choices, ns.ShoppingList:GetList(listName), function(recipe)
        MainWindow:StartCraftOrder(listName, data.itemID, data.quantity, recipe)
    end)
end

local function ItemMenuHint(row)
    local labels = {}
    for name, list in pairs(ns.ShoppingList:GetAllLists()) do
        if name ~= row.listName and not list.isCraftOrder and not list.parentList then
            if row.data.isCraftable then return L["OWSL_TT_ROW_MENU"] end
            tinsert(labels, L["OWSL_MENU_MOVE_TO"])
            break
        end
    end
    tinsert(labels, L["OWSL_SEND_TO_FARM"])
    if row.data.isCraftable then tinsert(labels, L["OWSL_MENU_CREATE_CRAFT_ORDER"]) end
    return L["RIGHT_CLICK_FOR_MORE_OPTIONS"] .. ": " .. table.concat(labels, ", ")
end

local function ShoppingItemTooltip(row)
    local data = row.data
    local locations = data.status and data.status.locations
    local actions = {}
    if data.isUnresolved then
        tinsert(actions, L["OWSL_TT_UNRESOLVED_DESC"])
    else
        if locations and #locations > 0 then tinsert(actions, L["OWSL_TT_ROW_LOCATIONS"]) end
        tinsert(actions, ItemMenuHint(row))
        if data.itemLink then tinsert(actions, L["OWSL_TT_SHIFT_CLICK_AH"]) end
    end
    tinsert(actions, L["OWSL_TT_ROW_QTY"])
    tinsert(actions, L["OWSL_TT_ROW_DROP"])
    return { link = data.itemLink, title = data.displayName, details = locations, actions = actions }
end

local function CreateShoppingItemRow(parent, index)
    local row
    row = OneWoW_GUI:CreateListingRow(parent, {
        icon = true, linesSize = 2, linesText = 1, zebraIndex = index, accessory = true,
        expand = {
            tooltipTitle = L["OWSL_TT_ROW_LOCATIONS"],
            onToggle = function(expanded)
                row:SetActive(expanded)
                if row:IsShown() then LayoutShoppingRows(parent) end
            end,
        },
        optionalIcons = {
            {
                id = "remove", iconTexture = SYMBOLS .. "trash.png", tint = true,
                tooltipTitle = L["OWSL_TT_REMOVE"],
                onClick = function() RemoveShoppingItem(row.listName, row.data) end,
            },
            {
                id = "craft", iconTexture = SYMBOLS .. "craft.png", tint = true,
                tooltipTitle = L["OWSL_TT_CRAFT_TITLE"], tooltipText = L["OWSL_TT_CRAFT_DESC"],
                onClick = function() CraftShoppingItem(row.listName, row.data) end,
            },
        },
        contextMenu = function(myself)
            if myself.data.itemID then MainWindow:ShowItemContextMenu(myself) end
        end,
        onClick = function(myself)
            if IsShiftKeyDown() and myself.data.itemLink then
                SearchAuctionHouse(myself.data.displayName)
            elseif myself.expandBtn:IsShown() then
                myself.expandBtn:Click()
            end
        end,
    })
    row:Hide()
    MainWindow:RegisterDragDrop(row)
    OneWoW_GUI:AttachItemActionTooltip(row, ShoppingItemTooltip)
    row.title:SetMaxLines(1)
    row.title:SetNonSpaceWrap(false)
    row.qtyBox = OneWoW_GUI:CreateEditBox(row.accessory, { width = 60, maxLetters = 5, showClear = false })
    row.qtyBox:SetPoint("RIGHT", row.accessory, "RIGHT")
    OneWoW_GUI:AttachPlatedTooltip(row.qtyBox, { tooltipTitle = L["OWSL_TT_ROW_QTY"] })
    row.qtyBox:SetNumeric(true)
    row.qtyBox:SetJustifyH("CENTER")
    row.qtyBox:SetScript("OnEnterPressed", function(myself)
        local data = row.data
        local qty = tonumber(myself:GetText()) or 0
        myself:ClearFocus()
        if qty <= 0 then
            myself:SetText(tostring(data.quantity))
            return
        end
        if data.isUnresolved then
            ns.ShoppingList:UpdateUnresolvedQuantity(row.listName, data.key, qty)
        else
            ns.ShoppingList:UpdateItemQuantity(row.listName, data.itemID, qty)
        end
        MainWindow:RefreshItemList()
    end)
    row.statusText = OneWoW_GUI:CreateFS(row.accessory, 10)
    row.statusText:SetJustifyH("RIGHT")
    row.statusText:SetWordWrap(false)
    local gap = OneWoW_GUI:GetSpacing("SM")
    row.textArea = OneWoW_GUI:CreateLayoutFrame(row, { height = 1 })
    row.textArea:SetPoint("LEFT", row.icon, "RIGHT", gap, 0)
    row.textArea:SetPoint("RIGHT", row.accessory, "LEFT", -gap, 0)
    row.textArea:HookScript("OnSizeChanged", function() FitItemText(row) end)
    return row
end

local function CreateItemResolver(row)
    local gap = OneWoW_GUI:GetSpacing("SM")
    local box = OneWoW_GUI:CreateEditBox(row.accessory, { width = 72, maxLetters = 6, showClear = false })
    box:SetPoint("RIGHT", row.qtyBox, "LEFT", -gap, 0)
    OneWoW_GUI:AttachPlatedTooltip(box, {
        tooltipTitle = L["OWSL_TT_ENTER_ID_TITLE"], tooltipText = L["OWSL_TT_ENTER_ID_DESC"],
    })
    box:SetNumeric(true)
    box:SetScript("OnEnterPressed", function(myself)
        local id = tonumber(myself:GetText())
        local data = row.data
        myself:ClearFocus()
        if id and id > 0 then
            local ok, name = ns.ShoppingList:ConvertUnresolvedToResolved(row.listName, data.key, id)
            if ok then
                print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_RESOLVED"], data.displayName, name, id))
                MainWindow:RefreshItemList()
                return
            end
        end
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ENTER_VALID_ID"])
    end)
    row.idBox = box
    row.idLabel = OneWoW_GUI:CreateFS(row.accessory, 10)
    row.idLabel:SetPoint("RIGHT", box, "LEFT", -gap, 0)
    row.idLabel:SetText(L["ID"])
    OneWoW_GUI:BindThemeColor(row.idLabel, "text", "TEXT_MUTED")
end

---@param row Button
---@param status table|nil
local function PaintItemOwnership(row, status)
    PaintOwnershipAccent(row, status and status.statusColor)
    if status then
        row:SetIconRing(unpack(status.statusColor))
    else
        row:SetIconRing()
    end
end

local function ConfigureItemRow(row, listName, list, data)
    local status = data.status
    local canExpand = status ~= nil and #status.locations > 0
    if row.isActive and (not canExpand or row.listName ~= listName or row.data.itemID ~= data.itemID) then
        row.expandBtn:Click()
    end
    row.listName = listName
    row.data = data
    row.expandBtn:SetShown(canExpand)
    row:SetIcon(data.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    row:SetText(1, data.displayName)
    row.qtyBox:SetText(tostring(data.quantity or 1))
    if data.isUnresolved and not row.idBox then CreateItemResolver(row) end
    if row.idBox then
        row.idBox:SetText("")
        row.idBox:SetShown(data.isUnresolved)
        row.idLabel:SetShown(data.isUnresolved)
    end
    local craft = row.optionalIcons.craft
    craft:SetEnabled(data.isCraftable)
    craft:EnableMouse(data.isCraftable)
    craft:SetAlpha(data.isCraftable and 1 or 0.14)

    PaintItemOwnership(row, status)
    local design
    if status then
        design = list[status.totalOwned >= status.needed and "completionIconDesign" or "reminderIconDesign"]
        row.statusText:SetTextColor(unpack(status.statusColor))
        if list.searchAlts then
            row.statusText:SetText(string.format(L["OWSL_STATUS_ALTS"], status.totalOwned, status.needed))
        else
            row.statusText:SetText(string.format(L["OWSL_STATUS_TOTAL"], status.owned, status.needed))
        end
    end
    row.statusText:SetShown(status ~= nil)
    row.statusMark = OneWoW_GUI:ApplyIconDesign(row.accessory, design, row.optionalIcons.remove:GetHeight())
    if row.statusMark then
        row.statusMark:ClearAllPoints()
        row.statusMark:SetPoint("RIGHT", row.statusText, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    end
    row:Show()
end

function MainWindow:RefreshItemList()
    if windowMode == "shipments" then return end
    if windowMode == "farming" then
        self:RefreshFarmSidebar()
        self:RefreshFarmDetail()
        return
    end
    local scrollContent = contentPanel and contentPanel.scrollContent
    if not scrollContent then return end

    HideAllRows(itemRows)
    HideAllRows(scrollContent.locationRows)

    local activeList = ns.ShoppingList:GetActiveListName()
    local list       = ns.ShoppingList:GetList(activeList)
    searchAltsBtn:SetChecked(list and list.searchAlts or false)

    if not list then
        scrollContent:SetHeight(1)
        return
    end

    local items = {}

    for itemID, itemInfo in pairs(list.items or {}) do
        local displayName = ns.GetShoppingItemName(itemID) or string.format(L["OWSL_ITEM_PREFIX"], itemID)
        local _, itemLink, _, _, _, _, _, _, _, iconFile = C_Item.GetItemInfo(itemID)
        if MatchesShoppingSearch(searchFilter, itemID, itemLink, displayName, itemInfo.quantity) then
            local status               = ns.ShoppingList:GetItemStatus(itemID, activeList)
            local isCraftable, recipes = ns.ShoppingList:IsItemCraftable(itemID)
            table.insert(items, {
                key          = tostring(itemID),
                itemID       = itemID,
                displayName  = displayName,
                quantity     = itemInfo.quantity,
                icon         = iconFile,
                itemLink     = itemLink,
                status       = status,
                isCraftable  = isCraftable,
                recipes      = recipes,
                isUnresolved = false,
            })
        end
    end

    for uid, unresolvedItem in pairs(list.unresolvedItems or {}) do
        local name = unresolvedItem.itemName
        if searchFilter == "" or (name and name:lower():find(searchFilter, 1, true)) then
            table.insert(items, {
                key          = uid,
                itemID       = nil,
                displayName  = name,
                quantity     = unresolvedItem.quantity,
                icon         = "Interface\\Icons\\INV_Misc_QuestionMark",
                status       = nil,
                isCraftable  = false,
                isUnresolved = true,
            })
        end
    end

    table.sort(items, function(a, b)
        if a.isUnresolved ~= b.isUnresolved then return b.isUnresolved end
        if a.status and b.status then
            local priority = { red = 0, yellow = 1, blue = 2, green = 3 }
            local pa = priority[a.status.status] or 0
            local pb = priority[b.status.status] or 0
            if pa ~= pb then return pa < pb end
        end
        return (a.displayName or "") < (b.displayName or "")
    end)

    for i, itemData in ipairs(items) do
        local row = itemRows[i]
        if not row then
            row = CreateShoppingItemRow(scrollContent, i)
            itemRows[i] = row
        end
        ConfigureItemRow(row, activeList, list, itemData)
    end
    LayoutShoppingRows(scrollContent)

    if statusLabel then
        local totalItems     = 0
        local completedItems = 0
        for _, item in ipairs(items) do
            if not item.isUnresolved and item.status then
                totalItems = totalItems + 1
                if item.status.status == "green" or item.status.status == "blue" then
                    completedItems = completedItems + 1
                end
            end
        end
        statusLabel:SetText(string.format(L["OWSL_STATUS_ITEMS_SUMMARY"], totalItems, completedItems))
        statusLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    end
end

function MainWindow:StartCraftOrder(listName, itemID, quantity, recipe)
    local ingredients, _ = ns.ShoppingList:CalculateCraftIngredients(recipe.recipeID, quantity)

    if not ingredients or #ingredients == 0 then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_NO_INGREDIENTS"])
        return
    end

    local ok, craftOrderName, merged = ns.ShoppingList:CreateCraftOrder(
        listName, itemID, quantity, recipe.recipeID, recipe.name)

    if not ok then
        print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_CRAFT_ORDER_FAILED"])
        return
    end

    for _, ingredient in ipairs(ingredients) do
        ns.ShoppingList:AddItemToList(craftOrderName, ingredient.itemID, ingredient.baseQuantity)
    end

    local s = #ingredients ~= 1 and "s" or ""
    local mergedSuffix = ""
    if merged then
        mergedSuffix = L["OWSL_MSG_MERGED_SUFFIX"]
    end
    print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_CRAFT_ORDER_UNDER"],
        craftOrderName, #ingredients, s, mergedSuffix))

    MainWindow:RefreshSidebar()
    MainWindow:RefreshItemList()
end

function MainWindow:ShowItemContextMenu(anchor)
    local data, listName = anchor.data, anchor.listName
    local itemID = data.itemID
    local entries = { { kind = "title", label = L["OWSL_TT_ITEM_TITLE"] } }
    local destinations = {}
    for _, otherListName in ipairs(ns.ShoppingList:GetParentLists()) do
        if otherListName ~= listName then
            tinsert(destinations, {
                label = otherListName,
                action = function()
                    local ok, err = ns.ShoppingList:MoveItem(itemID, listName, otherListName)
                    if ok then
                        local name = C_Item.GetItemNameByID(itemID) or tostring(itemID)
                        print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_MOVED_ITEM"], name, listName, otherListName))
                        MainWindow:RefreshSidebar()
                        MainWindow:RefreshItemList()
                    else
                        print(L["ADDON_CHAT_PREFIX"] .. " " .. (err or L["OWSL_MSG_MOVE_FAILED"]:format("")))
                    end
                end,
            })
        end
    end
    if #destinations > 0 then
        tinsert(entries, {
            kind = "submenu", label = L["OWSL_MENU_MOVE_TO"],
            openSub = function(row) ns.ListMenu:ShowFlyout(1, row, destinations) end,
        })
    end

    tinsert(entries, {
        label = L["OWSL_SEND_TO_FARM"], flyoutLevel = 1,
        action = function()
            ns.FarmList:AddFromShoppingList(itemID, listName, "farming")
            local name = C_Item.GetItemNameByID(itemID) or tostring(itemID)
            print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, L["FARMING"]))
        end,
    })

    if data.isCraftable then
        tinsert(entries, {
            label = L["OWSL_MENU_CREATE_CRAFT_ORDER"], flyoutLevel = 1,
            action = function() CraftShoppingItem(listName, data) end,
        })
    end
    ns.ListMenu:Show(anchor, entries)
end

function MainWindow:ShowListContextMenu(anchor, listName)
    local list = ns.ShoppingList:GetList(listName)
    if not list then return end

    local function PickIcon(key)
        OneWoW_GUI:ShowIconPickerDialog({
            current = list[key],
            allowClear = true,
            defaultNoIcon = true,
            onAccept = function(design)
                list[key] = design
                if key == "iconDesign" then
                    MainWindow:RefreshSidebar()
                elseif ns.ShoppingList:GetActiveListName() == listName then
                    MainWindow:RefreshItemList()
                end
            end,
        })
    end

    local entries = {
        { kind = "title", label = listName },
        {
            kind = "submenu", label = L["OWSL_CUSTOMIZE_ICONS"],
            openSub = function(row)
                ns.ListMenu:ShowFlyout(1, row, {
                    { label = L["OWSL_LIST_ICON"], action = function() PickIcon("iconDesign") end },
                    { label = L["OWSL_REMINDER_ICON"], action = function() PickIcon("reminderIconDesign") end },
                    { label = L["OWSL_COMPLETION_ICON"], action = function() PickIcon("completionIconDesign") end },
                })
            end,
        },
    }

    if listName ~= ns.MAIN_LIST_KEY then
        tinsert(entries, {
            label = L["OWSL_MENU_RENAME_LIST"], flyoutLevel = 1,
            action = function()
                ns.Dialogs:InputDialog(
                    string.format(L["OWSL_DIALOG_RENAME"], listName),
                    listName,
                    function(newName)
                        if newName == "" then return end
                        local ok, err = ns.ShoppingList:RenameList(listName, newName)
                        if not ok then
                            print(L["ADDON_CHAT_PREFIX"] .. " " .. (err or ""))
                        else
                            MainWindow:RefreshSidebar()
                            MainWindow:RefreshItemList()
                        end
                    end,
                    L["RENAME"]
                )
            end,
        })
    end

    tinsert(entries, {
        label = L["OWSL_MENU_EXPORT_LIST"], flyoutLevel = 1,
        action = function()
            local exportText = ns.ShoppingList:ExportList(listName)
            if exportText then
                ns.Dialogs:ExportDialog(string.format(L["OWSL_EXPORT_TITLE"], listName), exportText, mainFrame)
            else
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_EXPORT_FAILED"])
            end
        end,
    })

    if ns.ShoppingList:GetDefaultListName() ~= listName then
        tinsert(entries, {
            label = L["OWSL_TT_SET_DEFAULT"], flyoutLevel = 1,
            action = function()
                ns.ShoppingList:SetDefaultList(listName)
                MainWindow:RefreshSidebar()
            end,
        })
    end

    if listName ~= ns.MAIN_LIST_KEY then
        tinsert(entries, {
            label = L["OWSL_MENU_DELETE_LIST"], flyoutLevel = 1,
            action = function()
                if GetSettings().confirmListDelete == false then
                    ns.ShoppingList:DeleteList(listName)
                    MainWindow:RefreshSidebar()
                    MainWindow:RefreshItemList()
                    return
                end
                local childCount = #ns.ShoppingList:GetChildLists(listName)
                local bodyText   = L["OWSL_DIALOG_DELETE_CONFIRM2"]
                if childCount > 0 then
                    bodyText = string.format(L["OWSL_TT_DELETE_CRAFT_ORDERS"], childCount) .. "\n" .. bodyText
                end
                ns.Dialogs:ConfirmDialog(
                    string.format(L["OWSL_DIALOG_DELETE_CONFIRM"], listName),
                    bodyText,
                    function()
                        ns.ShoppingList:DeleteList(listName)
                        MainWindow:RefreshSidebar()
                        MainWindow:RefreshItemList()
                    end,
                    DELETE,
                    mainFrame,
                    {
                        showDontAskAgain = true,
                        onDontAskAgain = function()
                            GetSettings().confirmListDelete = false
                        end,
                    }
                )
            end,
        })
    end
    ns.ListMenu:Show(anchor, entries)
end

function MainWindow:ApplyWindowMode()
    local shopping = not inSettingsView and windowMode == "shopping"
    local farming = not inSettingsView and windowMode == "farming"
    local shipments = not inSettingsView and windowMode == "shipments"
    tabShoppingBtn:SetActive(shopping)
    tabFarmingBtn:SetActive(farming)
    tabShipmentsBtn:SetActive(shipments)
    settingsPanel:SetShown(inSettingsView)
    columnsHost:SetShown(shopping or farming)
    farmIntro:SetShown(farming)
    shipmentsHost:SetShown(shipments)
    if not (shopping or farming) then return end

    if farming then
        columnsHost:SetPoint("TOPLEFT", farmIntro, "BOTTOMLEFT", 0, -OneWoW_GUI:SettingsPageGap())
    else
        columnsHost:SetPoint("TOPLEFT", columnsHost:GetParent(), "TOPLEFT")
    end
    newListBtn:SetShown(shopping)
    farmAddByIdBtn:SetShown(farming)
    shoppingSidebarScroll:SetShown(shopping)
    farmSidebarScrollContainer:SetShown(farming)
    contentHeaderFrame:SetShown(shopping)
    addButtonRowFrame:SetShown(shopping)
    contentPanel.listContainer:SetShown(shopping)
    farmDetailPanel:SetShown(farming)
end

function MainWindow:SetWindowMode(mode)
    if mode ~= "farming" and mode ~= "shipments" then
        mode = "shopping"
    end
    inSettingsView = false
    windowMode = mode
    if not mainFrame then return end
    self:ApplyWindowMode()
    if mainFrame:IsShown() then
        self:RefreshSidebar()
        self:RefreshItemList()
    end
end

function MainWindow:BuildFarmDetailPanel()
    farmDetailPanel = OneWoW_GUI:CreateLayoutFrame(contentPanel)
    farmDetailPanel:SetAllPoints()
    farmDetailPanel:Hide()

    local pad = C.GUI.PADDING
    local gap = OneWoW_GUI:GetSpacing("SM")
    local small = OneWoW_GUI:GetSpacing("XS")
    local scroll, content = OneWoW_GUI:CreateSettingsPage(farmDetailPanel)
    local d = { scroll = scroll, groups = {} }
    farmDetail = d

    local function Text(card, size, color, text)
        local fs = OneWoW_GUI:CreateFS(card, size)
        fs:SetJustifyH("LEFT")
        fs:SetJustifyV("TOP")
        fs:SetWordWrap(true)
        fs:SetNonSpaceWrap(true)
        OneWoW_GUI:BindThemeColor(fs, "text", color)
        if text then fs:SetText(text) end
        return fs
    end

    local function PlaceText(card, fs, y, inset)
        local x = pad + (inset or 0)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", card, "TOPLEFT", x, -y)
        fs:SetWidth(math.max(1, content:GetWidth() - pad - x))
        return y + math.ceil(fs:GetStringHeight())
    end

    local function Section(title)
        local card = OneWoW_GUI:CreateFrame(content, {
            backdrop = OneWoW_GUI.Constants.BACKDROP_SOFT, shadow = true,
            bgColor = "BG_SECONDARY", borderColor = "BORDER_SUBTLE",
        })
        if title then card.heading = Text(card, 14, "ACCENT_PRIMARY", title) end
        card:Hide()
        return card
    end

    local empty = Section()
    local hint = Text(empty, 12, "TEXT_MUTED", L["OWSL_FARM_SELECT_ITEM"])
    function empty:Measure()
        return PlaceText(empty, hint, pad) + pad
    end

    local summary = Section()
    local buy = Section(L["OWSL_BUY_INSTEAD"])
    local owned = Section(L["WHERE_IT_IS"])
    local sources = Section(L["WHERE_TO_GET"])
    d.emptyCards = { empty }
    d.itemCards = { summary, buy, owned }

    function d.Layout()
        local width = content:GetWidth()
        if not d.cards or d.measuring or width <= 2 * pad then return end
        d.width = width
        d.measuring = true
        OneWoW_GUI:LayoutSettingsCards(content, d.cards)
        d.measuring = false
    end
    content:HookScript("OnSizeChanged", function(_, width)
        if width ~= d.width then d.Layout() end
    end)

    d.icon = OneWoW_GUI:CreateSkinnedIcon(summary, {
        tooltip = function() GameTooltip:SetItemByID(d.row.itemID) end,
    })
    d.icon:SetPoint("TOPLEFT", summary, "TOPLEFT", pad, -pad)
    d.nameText = Text(summary, 16, "TEXT_PRIMARY")
    d.idText = Text(summary, 11, "TEXT_MUTED")
    d.statusText = Text(summary, 12, "TEXT_PRIMARY")
    d.mailNotice = Text(summary, 12, "TEXT_WARNING")
    local noteLabel = Text(summary, 12, "TEXT_SECONDARY", NOTE_COLON)
    local qtyLabel = Text(summary, 12, "TEXT_SECONDARY", L["OWSL_LABEL_QTY"])

    -- Selection may have changed before focus leaves the old item's editor.
    local function BeginEdit(box)
        box.editRow = d.row
        box.original = box:GetText()
    end
    local function EndEdit(box)
        local row, text = box.editRow, box:GetText()
        box.editRow = nil
        if not row or ns.FarmList:GetItem(row.itemID) ~= row then return end
        if box == d.qtyBox then
            local qty = tonumber(text)
            if qty and qty > 0 and text ~= box.original and qty ~= row.quantity then
                ns.FarmList:SetQuantity(row.itemID, qty)
            end
            box:SetText(tostring(row.quantity or 1))
        elseif text ~= box.original and text ~= (row.notes or "") then
            ns.FarmList:SetNotes(row.itemID, text)
        end
    end
    d.qtyBox = OneWoW_GUI:CreateEditBox(summary, {
        maxLetters = 4, showClear = false, height = C.GUI.BUTTON_HEIGHT,
        onFocusGained = BeginEdit, onFocusLost = EndEdit,
        onEnterPressed = function(box) box:ClearFocus() end,
    })
    d.qtyBox:SetNumeric(true)
    d.qtyBox:SetJustifyH("CENTER")
    OneWoW_GUI:AttachPlatedTooltip(d.qtyBox, { tooltipTitle = L["OWSL_TT_ROW_QTY"] })
    d.noteBox = OneWoW_GUI:CreateEditBox(summary, {
        onFocusGained = BeginEdit, onFocusLost = EndEdit,
        onClear = function()
            local row = d.row
            if row and ns.FarmList:GetItem(row.itemID) == row and (row.notes or "") ~= "" then
                ns.FarmList:SetNotes(row.itemID, "")
            end
        end,
    })
    d.noteBox:SetMultiLine(true)
    d.noteBox:HookScript("OnSizeChanged", d.Layout)

    function d.EndEditing()
        d.qtyBox:ClearFocus()
        d.noteBox:ClearFocus()
        d.mailRequest = nil
    end
    farmDetailPanel:HookScript("OnHide", d.EndEditing)

    local function ActiveRow()
        local row = d.row
        if row and selectedFarmItemID == row.itemID and ns.FarmList:GetItem(row.itemID) == row then
            d.qtyBox:ClearFocus()
            d.noteBox:ClearFocus()
            return row
        end
    end

    local mailBtn = OneWoW_GUI:CreateFitTextButton(summary, { text = L["CREATE_SHIPMENT"] })
    OneWoW_GUI:AttachPlatedTooltip(mailBtn, {
        tooltipTitle = L["CREATE_SHIPMENT"], tooltipText = L["OWSL_TT_CREATE_SHIPMENT"],
    })
    function d.UpdateMail(reason)
        local state = OneWoW:GetFeatureUnitState("OneWoW_Mail")
        local unavailable = state == "missing" or state == "disabled"
        mailBtn:SetEnabled(not unavailable)
        if unavailable then reason = state:upper() end
        d.mailNotice:SetShown(reason ~= nil)
        if reason then
            d.mailNotice:SetText(L["MAIL"] .. ": " .. OneWoW:GetLoadFailureText(reason))
        end
    end
    mailBtn:SetScript("OnClick", function()
        local row = ActiveRow()
        if not row then return end
        local request = {}
        d.mailRequest = request
        local function Failed(reason)
            if d.mailRequest ~= request then return end
            d.UpdateMail(reason or "UNKNOWN")
            d.Layout()
        end
        OneWoW:WithAddon("OneWoW_Mail", function()
            if d.mailRequest ~= request or selectedFarmItemID ~= row.itemID
                or ns.FarmList:GetItem(row.itemID) ~= row then return end
            if not OneWoW_Mail_API then return Failed("MISSING") end
            OneWoW_Mail_API.OpenQuickShipment(row.itemID, row.quantity or 1, mainFrame)
        end, Failed, { deferInCombat = true })
    end)

    local ahBtn = OneWoW_GUI:CreateFitTextButton(buy, { text = L["OWSL_SEARCH_AH"] })
    ahBtn:SetScript("OnClick", function()
        local row = ActiveRow()
        if row then SearchAuctionHouse(C_Item.GetItemNameByID(row.itemID) or row.name or "") end
    end)
    local sendBtn = OneWoW_GUI:CreateFitTextButton(summary, { text = L["OWSL_SEND_TO_SHOPPING"] })
    sendBtn:SetScript("OnClick", function(myself)
        local row = ActiveRow()
        if row then MainWindow:ShowSendToShoppingMenu(myself, row.itemID) end
    end)

    local removeBtn = OneWoW_GUI:CreateFitTextButton(summary, { text = DELETE, danger = true })
    removeBtn:SetScript("OnClick", function()
        local row = ActiveRow()
        if not row then return end
        local itemID = row.itemID
        local name = C_Item.GetItemNameByID(itemID) or string.format(L["OWSL_ITEM_PREFIX"], itemID)
        local function DoRemove()
            if ns.FarmList:GetItem(itemID) ~= row then return end
            ns.FarmList:RemoveItem(itemID)
            if selectedFarmItemID == itemID then selectedFarmItemID = nil end
            MainWindow:RefreshFarmSidebar()
            MainWindow:RefreshFarmDetail()
        end
        if GetSettings().confirmItemDelete == false then
            DoRemove()
            return
        end
        ns.Dialogs:ConfirmDialog(
            L["OWSL_DIALOG_DELETE_CONFIRM"]:format(name),
            L["OWSL_DIALOG_DELETE_CONFIRM2"],
            DoRemove,
            DELETE,
            mainFrame,
            {
                showDontAskAgain = true,
                onDontAskAgain = function()
                    GetSettings().confirmItemDelete = false
                end,
            }
        )
    end)

    local function PlaceButtons(card, buttons, y, x, rowHeight)
        local width = content:GetWidth() - 2 * pad
        for _, btn in ipairs(buttons) do
            btn.text:SetWidth(0)
            btn:SetFitText(btn.text:GetText())
            if btn:GetWidth() > width then
                btn:SetWidth(width)
                btn.text:SetWordWrap(true)
                btn.text:SetNonSpaceWrap(true)
                btn.text:SetWidth(math.max(1, width - 2 * gap))
                btn:SetHeight(math.max(btn:GetHeight(), math.ceil(btn.text:GetStringHeight()) + gap))
            end
            if x > 0 and x + btn:GetWidth() > width then
                x, y, rowHeight = 0, y + rowHeight + gap, 0
            end
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", card, "TOPLEFT", pad + x, -y)
            rowHeight = math.max(rowHeight, btn:GetHeight())
            x = x + btn:GetWidth() + gap
        end
        return y + rowHeight
    end
    local actions = { mailBtn, sendBtn, removeBtn }
    local buyActions = { ahBtn }
    function summary:Measure()
        local width = content:GetWidth() - 2 * pad
        local inset = d.icon:GetWidth() + gap
        local y = PlaceText(summary, d.nameText, pad, inset)
        y = PlaceText(summary, d.idText, y + small, inset)
        y = math.max(y, pad + d.icon:GetHeight())
        if d.statusText:IsShown() then y = PlaceText(summary, d.statusText, y + gap) end

        y = y + pad
        local qtyWidth = math.min(width, math.ceil(OneWoW_GUI:MeasureStringWidth("8888", 12)) + 2 * pad)
        d.qtyBox:SetWidth(qtyWidth)
        local labelWidth = math.ceil(qtyLabel:GetUnboundedStringWidth())
        local x = labelWidth + gap
        qtyLabel:ClearAllPoints()
        d.qtyBox:ClearAllPoints()
        if x + qtyWidth > width then
            y = PlaceText(summary, qtyLabel, y) + small
            x = 0
        else
            qtyLabel:SetWidth(labelWidth)
            qtyLabel:SetPoint("LEFT", d.qtyBox, "LEFT", -x, 0)
        end
        d.qtyBox:SetPoint("TOPLEFT", summary, "TOPLEFT", pad + x, -y)
        y = PlaceButtons(summary, actions, y, x + qtyWidth + gap, d.qtyBox:GetHeight())
        if d.mailNotice:IsShown() then y = PlaceText(summary, d.mailNotice, y + gap) end
        y = PlaceText(summary, noteLabel, y + pad) + small
        d.noteBox:ClearAllPoints()
        d.noteBox:SetPoint("TOPLEFT", summary, "TOPLEFT", pad, -y)
        d.noteBox:SetWidth(width)
        return y + math.max(C.GUI.SEARCH_HEIGHT, d.noteBox:GetHeight()) + pad
    end

    d.vendor = Text(buy, 12, "TEXT_PRIMARY")
    function buy:Measure()
        local y = PlaceText(buy, buy.heading, pad)
        if d.vendor:IsShown() then y = PlaceText(buy, d.vendor, y + gap) end
        return PlaceButtons(buy, buyActions, y + gap, 0, 0) + pad
    end
    d.locations = Text(owned, 12, "TEXT_PRIMARY")
    function owned:Measure()
        local y = PlaceText(owned, owned.heading, pad)
        return PlaceText(owned, d.locations, y + gap) + pad
    end

    d.catalogNotice = Text(sources, 12, "TEXT_WARNING")
    function d.SetSources(groups, notice)
        d.catalogNotice:SetShown(notice ~= nil)
        if notice then d.catalogNotice:SetText(notice) end
        for i, group in ipairs(groups) do
            local block = d.groups[i]
            if not block then
                block = { heading = Text(sources, 12, "TEXT_ACCENT"), body = Text(sources, 12, "TEXT_PRIMARY") }
                d.groups[i] = block
            end
            block.heading:SetText(group.header)
            block.body:SetText(table.concat(group.lines, "\n"))
        end
        for i, block in ipairs(d.groups) do
            block.heading:SetShown(i <= #groups)
            block.body:SetShown(i <= #groups)
        end
        d.itemCards[4] = (#groups > 0 or notice) and sources or nil
        sources:SetShown(d.itemCards[4] ~= nil)
    end
    function sources:Measure()
        local y = PlaceText(sources, sources.heading, pad)
        if d.catalogNotice:IsShown() then y = PlaceText(sources, d.catalogNotice, y + gap) end
        for _, block in ipairs(d.groups) do
            if block.heading:IsShown() then
                y = PlaceText(sources, block.heading, y + gap)
                y = PlaceText(sources, block.body, y + small, gap)
            end
        end
        return y + pad
    end
end

function MainWindow:RefreshFarmSidebar()
    if not sidebarPanel or not sidebarPanel.farmScrollContent then return end
    if windowMode ~= "farming" then return end

    HideAllRows(farmRowPool)
    HideAllRows(farmHeaderPool)

    local groups = ns.FarmList:GetPlaceGroups()
    local scrollContent = sidebarPanel.farmScrollContent
    local yOff = C.GUI.ROW_GAP
    local rowIdx = 1
    local headerIdx = 1
    local rowGap = C.GUI.ROW_GAP

    local function PlaceHeader(group)
        local header = farmHeaderPool[headerIdx]
        if not header then
            header = CreateFarmGroupHeader(scrollContent)
            farmHeaderPool[headerIdx] = header
        end
        header:ClearAllPoints()
        header:SetPoint("TOPLEFT",  scrollContent, "TOPLEFT",  0, -yOff)
        header:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, -yOff)
        header._placeSlot = "shopping:place:" .. (group.kind == "other" and group.kind or group.key)
        local design = OneWoW_GUI:GetIconSlot(header._placeSlot)
        header._leading = OneWoW_GUI:ApplyIconDesign(header, design, header:GetHeight() - 6)
        header:SetText(1, group.title)
        header:SetRightText(tostring(#group.items))
        header:Show()
        headerIdx = headerIdx + 1
        yOff = yOff + header:GetHeight() + rowGap
    end

    local function PlaceRows(items)
        for i = 1, #items do
            local item = items[i]
            local row = farmRowPool[rowIdx]
            if not row then
                row = CreateFarmItemRow(scrollContent)
                farmRowPool[rowIdx] = row
            end
            row.itemID = item.itemID
            row:SetIcon(C_Item.GetItemIconByID(item.itemID) or "Interface\\Icons\\INV_Misc_QuestionMark")
            row:SetText(1, item.name)
            row:SetRightText(tostring(item.quantity or 1))
            row:SetActive(selectedFarmItemID == item.itemID)
            PaintItemOwnership(row, ns.FarmList:GetItemStatus(item.itemID))

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT",  scrollContent, "TOPLEFT",  0, -yOff)
            row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, -yOff)
            row:Show()
            rowIdx = rowIdx + 1
            yOff = yOff + row:GetHeight() + rowGap
        end
    end

    for i = 1, #groups do
        local group = groups[i]
        PlaceHeader(group)
        PlaceRows(group.items)
    end

    scrollContent:SetHeight(math.max(yOff + 4, 1))
end

function MainWindow:RefreshFarmDetail()
    if not farmDetailPanel or not farmDetail then return end
    if windowMode ~= "farming" then return end

    local d = farmDetail
    local row = selectedFarmItemID and ns.FarmList:GetItem(selectedFarmItemID)
    if row ~= d.row then
        d.EndEditing()
        d.row = row
        d.scroll:SetVerticalScroll(0)
    end
    d.cards = row and d.itemCards or d.emptyCards
    d.emptyCards[1]:SetShown(not row)
    for _, card in ipairs(d.itemCards) do card:SetShown(row ~= nil) end
    if not row then
        d.Layout()
        return
    end

    local itemID = row.itemID
    local name = ns.GetShoppingItemName(itemID)
    local iconTex = C_Item.GetItemIconByID(itemID)
    OneWoW_GUI:UpdateIconTexture(d.icon, iconTex or "Interface\\Icons\\INV_Misc_QuestionMark")
    OneWoW_GUI:UpdateIconQuality(d.icon, C_Item.GetItemQualityByID(itemID))
    d.nameText:SetText(name or row.name or string.format(L["OWSL_ITEM_PREFIX"], itemID))
    d.idText:SetText(L["ITEM_ID"] .. " " .. tostring(itemID))

    local status = ns.FarmList:GetItemStatus(itemID)
    d.statusText:SetShown(status ~= nil)
    if status then
        d.statusText:SetTextColor(unpack(status.statusColor))
        d.statusText:SetText(string.format(L["OWSL_STATUS_ALTS"], status.totalOwned, status.needed))
    end

    if not d.noteBox:HasFocus() then d.noteBox:SetText(row.notes or "") end
    if not d.qtyBox:HasFocus() then d.qtyBox:SetText(tostring(row.quantity or 1)) end
    d.UpdateMail()

    local buy = ns.FarmList:GetBuyInstead(itemID)
    d.vendor:SetShown(buy.hasVendor)
    if buy.hasVendor then
        d.vendor:SetText(string.format(L["OWSL_SOLD_BY_VENDOR"], buy.vendorName))
    end

    local locations = status and status.locations or {}
    d.locations:SetText(#locations > 0 and table.concat(locations, "\n") or NONE)
    OneWoW_GUI:BindThemeColor(d.locations, "text", #locations > 0 and "TEXT_PRIMARY" or "TEXT_MUTED")

    local sources = ns.FarmList:GetCatalogSources(itemID)
    local catalogNotice
    if #sources == 0 then
        catalogNotice = OneWoW:GetCatalogUnavailableNotice({ "journal", "vendors", "quests", "tradeskills" })
    end
    d.SetSources(sources, catalogNotice)
    d.Layout()
end

function MainWindow:ShowSendToShoppingMenu(anchor, itemID, asFlyout)
    local entries = {}
    if not asFlyout then
        tinsert(entries, { kind = "title", label = L["OWSL_SEND_TO_SHOPPING"] })
    end
    for _, listName in ipairs(ns.ShoppingList:GetParentLists()) do
        tinsert(entries, {
            label = listName,
            action = function()
                local ok = ns.FarmList:SendToShoppingList(itemID, listName)
                if ok then
                    local name = C_Item.GetItemNameByID(itemID) or tostring(itemID)
                    print(string.format(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_ADDED_TO_LIST"], name, listName))
                else
                    print(L["ADDON_CHAT_PREFIX"] .. " " .. L["OWSL_MSG_MOVE_FAILED"]:format(""))
                end
            end,
        })
    end
    if asFlyout then
        ns.ListMenu:ShowFlyout(1, anchor, entries)
    else
        ns.ListMenu:Show(anchor, entries)
    end
end

function MainWindow:ShowFarmItemContextMenu(anchor, itemID)
    local row = ns.FarmList:GetItem(itemID)
    if not row then return end
    ns.ListMenu:Show(anchor, {
        { kind = "title", label = C_Item.GetItemNameByID(itemID) or row.name or L["ITEM"] },
        { label = L["OWSL_SEARCH_AH"], flyoutLevel = 1, action = function()
            SearchAuctionHouse(C_Item.GetItemNameByID(itemID) or row.name or "")
        end },
        { kind = "submenu", label = L["OWSL_SEND_TO_SHOPPING"], openSub = function(menuRow)
            MainWindow:ShowSendToShoppingMenu(menuRow, itemID, true)
        end },
        { label = DELETE, flyoutLevel = 1, action = function()
            ns.FarmList:RemoveItem(itemID)
            if selectedFarmItemID == itemID then
                selectedFarmItemID = nil
            end
            MainWindow:RefreshFarmSidebar()
            MainWindow:RefreshFarmDetail()
        end },
    })
end

function MainWindow:Show()
    if not mainFrame then self:Create() end
    mainFrame:Show()
    self:ApplyWindowMode()
    self:RefreshSidebar()
    self:RefreshItemList()
end

function MainWindow:Hide()
    if mainFrame then mainFrame:Hide() end
end

function MainWindow:Toggle()
    if not mainFrame then
        self:Create()
        mainFrame:Show()
        self:ApplyWindowMode()
        self:RefreshSidebar()
        self:RefreshItemList()
    elseif mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
        self:ApplyWindowMode()
        self:RefreshSidebar()
        self:RefreshItemList()
    end
end

function MainWindow:IsShown()
    return mainFrame and mainFrame:IsShown()
end
