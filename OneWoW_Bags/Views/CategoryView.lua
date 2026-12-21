local _, ns = ...

local Constants = ns.Constants
local CategoryManager = ns.CategoryManager
local H = ns.CategoryViewHelpers
local PE = OneWoW.PredicateEngine

local floor, max = math.floor, math.max
ns.CategoryView = {}
local View = ns.CategoryView

local function GetDB()
    return ns:GetDB()
end

local AcquireLabel, ReleaseAllLabels = H.CreateLabelPool()

function View:ReleaseCompactLabels()
    ReleaseAllLabels()
end

function View:Layout(contentFrame, width, filteredButtons, containerType, viewContext)
    local db = GetDB()
    local iconSize = Constants.ICON_SIZES[db.global.iconSize] or 37
    local spacing = Constants.GUI.ITEM_BUTTON_SPACING
    local padding = 2
    local compact = db.global.compactCategories
    local showHeaders = db.global.showCategoryHeaders ~= false
    local verticalSpacing = db.global.categorySpacing
    local compactGapSlots = db.global.compactGap
    local cols = db.global.bagColumns
    if containerType == "character_bank" or containerType == "warband_bank" or containerType == "guild_bank" then
        compact = ns.BankController:Get("compactCategories")
        showHeaders = ns.BankController:Get("showCategoryHeaders") ~= false
        verticalSpacing = ns.BankController:Get("categorySpacing") or 1.0
        compactGapSlots = ns.BankController:Get("compactGap") or 1
        cols = ns.BankController:Get("columns")
    end

    local filterToken = filteredButtons and filteredButtons._owb_filterToken

    local itemsByCategory = CategoryManager:AssignAndGroupCategories()
    local layout = H.GetSectionedLayout(itemsByCategory, containerType)

    cols = max(cols, 1)
    local cellSize = iconSize + spacing
    local totalGridWidth = cols * cellSize - spacing
    local leftPadding = max(padding, floor((width - totalGridWidth) / 2))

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
        filterToken = filterToken,
        db = db,
        PE = PE,
        AcquireLabel = AcquireLabel,
        ReleaseAllLabels = ReleaseAllLabels,
        moveRecentToTop = db.global.moveRecentToTop,
        moveOtherToBottom = db.global.moveOtherToBottom,
        containerType = containerType,
    })
end
