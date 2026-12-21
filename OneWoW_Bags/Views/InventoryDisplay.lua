local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local Constants = ns.Constants
local ListView = ns.ListView
local H = ns.CategoryViewHelpers
local PE = OneWoW.PredicateEngine

local ipairs = ipairs
local tinsert = tinsert
local floor, max = math.floor, math.max

-- Shared inventory layout for live windows and Explorer. Live windows still
-- call ListView / BagView / CategoryView directly; Explorer uses this module
-- so saved buttons follow the same list, group, and category grids.

ns.InventoryDisplay = {}
local Display = ns.InventoryDisplay

local AcquireLabel, ReleaseAllLabels = H.CreateLabelPool()

function Display:ReleaseCompactLabels()
    ReleaseAllLabels()
end

local function LayoutGroupSections(contentFrame, width, groups, getButtons, selectedID, viewContext)
    local db = ns:GetDB()
    local iconSize = Constants.ICON_SIZES[db.global.iconSize] or 37
    local spacing = Constants.GUI.ITEM_BUTTON_SPACING
    local padding = 2
    local acquireSection = viewContext.acquireSection
    local getCollapsed = viewContext.getCollapsed
    local setCollapsed = viewContext.setCollapsed
    local showEmpty = viewContext.showEmptySlots
    local yOffset = 0

    for _, group in ipairs(groups) do
        local buttons = getButtons(group.id)
        local skip = (#buttons == 0)
        if not skip and selectedID ~= nil and group.id ~= selectedID then
            for _, button in ipairs(buttons) do
                button:Hide()
            end
            skip = true
        end

        if not skip then
            local visible = {}
            for _, button in ipairs(buttons) do
                if showEmpty or button.owb_hasItem then
                    tinsert(visible, button)
                else
                    button:Hide()
                end
            end

            if #visible > 0 then
                local section = acquireSection(contentFrame)
                section:ClearAllPoints()
                section:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 0, -yOffset)
                section:SetPoint("RIGHT", contentFrame, "RIGHT", 0, 0)
                section:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
                section:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

                local title = group.name
                if not title or title == "" then
                    title = tostring(group.id)
                end
                section.title:SetText(title)
                section.title:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
                section.count:SetText(tostring(#visible))
                section.count:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

                local collapsed = getCollapsed("bag", group.id) or getCollapsed("tab", group.id)
                section.isCollapsed = collapsed or false
                section.collapseBtn.icon:SetAtlas(section.isCollapsed and "uitools-icon-chevron-right" or "uitools-icon-chevron-down")
                section.collapseBtn.icon:SetVertexColor(OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY"))

                local sectionHeight = 26
                if not section.isCollapsed then
                    local cols = floor((width + spacing) / (iconSize + spacing))
                    cols = max(cols, 1)
                    local row, col = 0, 0
                    section.content:Show()
                    for _, button in ipairs(visible) do
                        -- section.content already sits below the header.
                        local x = padding + (col * (iconSize + spacing))
                        local y = -(padding + (row * (iconSize + spacing)))
                        button:ClearAllPoints()
                        ns.WindowHelpers:SetPointPixelAligned(button, section.content, x, y)
                        button:OWB_SetIconSize(iconSize)
                        button:Show()
                        ns.SavedItemButton:RefreshChrome(button)
                        col = col + 1
                        if col >= cols then
                            col = 0
                            row = row + 1
                        end
                    end
                    local rows = (col > 0) and (row + 1) or row
                    local contentHeight = padding * 2 + rows * (iconSize + spacing)
                    section.content:SetHeight(contentHeight)
                    sectionHeight = sectionHeight + contentHeight
                else
                    section.content:Hide()
                    for _, button in ipairs(visible) do
                        button:Hide()
                    end
                end

                section:SetHeight(sectionHeight)
                section.collapseBtn:SetScript("OnClick", function()
                    local nextCollapsed = not section.isCollapsed
                    if setCollapsed then
                        setCollapsed("bag", group.id, nextCollapsed)
                        setCollapsed("tab", group.id, nextCollapsed)
                    end
                    if viewContext.requestRelayout then
                        viewContext.requestRelayout()
                    end
                end)

                yOffset = yOffset + sectionHeight + 4
            end
        end
    end

    return max(yOffset, 100)
end

local function GroupSavedByCategory(filteredButtons)
    local itemsByCategory = {}
    local Categories = ns.Categories
    for _, button in ipairs(filteredButtons) do
        if button.owb_hasItem and button.owb_itemInfo then
            local categoryName = Categories:GetItemCategory(button.owb_bagID, button.owb_slotID, button.owb_itemInfo)
            button.owb_categoryName = categoryName
            if categoryName then
                if not itemsByCategory[categoryName] then
                    itemsByCategory[categoryName] = {}
                end
                tinsert(itemsByCategory[categoryName], button)
            end
        else
            button:Hide()
        end
    end
    return itemsByCategory
end

--- Lay out Explorer buttons in list, group, or category view.
---@param contentFrame table
---@param width number
---@param filteredButtons table
---@param viewMode string
---@param viewContext table
---@return number layoutHeight
function Display:LayoutSaved(contentFrame, width, filteredButtons, viewMode, viewContext)
    local saved = viewContext.savedInventory or ns.SavedInventory
    if viewMode == "list" then
        return ListView:Layout(contentFrame, filteredButtons, width, viewContext)
    end

    if viewMode == "category" then
        local db = ns:GetDB()
        local iconSize = Constants.ICON_SIZES[db.global.iconSize] or 37
        local spacing = Constants.GUI.ITEM_BUTTON_SPACING
        local padding = 2
        local itemsByCategory = GroupSavedByCategory(filteredButtons)
        local containerType = viewContext.containerType or "backpack"
        local layout = H.GetSectionedLayout(itemsByCategory, containerType)
        local cols = viewContext.columns or db.global.bagColumns
        cols = max(cols, 1)
        local cellSize = iconSize + spacing
        local totalGridWidth = cols * cellSize - spacing
        local leftPadding = max(padding, floor((width - totalGridWidth) / 2))
        local compact = db.global.compactCategories
        local showHeaders = db.global.showCategoryHeaders ~= false
        local verticalSpacing = db.global.categorySpacing
        local compactGapSlots = db.global.compactGap
        if containerType ~= "backpack" then
            local mode = (containerType == "warband_bank") and "warband" or "personal"
            compact = ns.BankController:GetFor(mode, "compactCategories")
            showHeaders = ns.BankController:GetFor(mode, "showCategoryHeaders") ~= false
            verticalSpacing = ns.BankController:GetFor(mode, "categorySpacing") or 1.0
            compactGapSlots = ns.BankController:GetFor(mode, "compactGap") or 1
        end
        return H.LayoutCategoryContent({
            contentFrame = contentFrame,
            viewContext = viewContext,
            itemsByCategory = itemsByCategory,
            layout = layout,
            compact = compact,
            showHeaders = showHeaders,
            verticalSpacing = verticalSpacing,
            compactGapSlots = compactGapSlots,
            cols = cols,
            leftPadding = leftPadding,
            cellSize = cellSize,
            iconSize = iconSize,
            filterToken = filteredButtons and filteredButtons._owb_filterToken,
            db = db,
            PE = PE,
            AcquireLabel = AcquireLabel,
            ReleaseAllLabels = ReleaseAllLabels,
            moveRecentToTop = db.global.moveRecentToTop,
            moveOtherToBottom = db.global.moveOtherToBottom,
            containerType = containerType,
        })
    end

    local groups = saved:GetGroups()
    return LayoutGroupSections(contentFrame, width, groups, function(groupID)
        return saved:GetButtonsByGroup(groupID)
    end, viewContext.selectedGroup, viewContext)
end
