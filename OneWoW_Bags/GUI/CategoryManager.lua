local ADDON_NAME, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
local function GetDB()
    return ns:GetDB()
end

local function GetController()
    return ns.CategoryController
end

local function HasBaganator()
    return rawget(_G, "BAGANATOR_CONFIG") ~= nil
end

local db = setmetatable({}, {
    __index = function(_, key)
        local liveDB = GetDB()
        return liveDB and liveDB[key]
    end,
    __newindex = function(_, key, value)
        local liveDB = GetDB()
        if liveDB then
            liveDB[key] = value
        end
    end,
})

local Categories = ns.Categories
local SD = ns.SectionDefaults
local CategoryOrigin = ns.CategoryOrigin

local max, floor = math.max, math.floor
local pairs, ipairs = pairs, ipairs
local strtrim = strtrim
local tonumber, format = tonumber, format
local tinsert = tinsert
local C_Timer = C_Timer
local GameTooltip = GameTooltip

ns.CategoryManagerUI = ns.CategoryManagerUI or {}
local CatMgrUI = ns.CategoryManagerUI



-- Rollup pacing for the drag-collapse animation. Each step hides one member
-- row (from the bottom up) and slides the followers up by one row-height.
-- 8ms yields ~208ms total for a 26-member section, which still feels snappy.
CatMgrUI.COLLAPSE_STEP_SEC = 0.008

-- How long the cursor must dwell on a collapsed section header during a
-- category drag before we auto-expand it in place.
CatMgrUI.CATEGORY_DWELL_EXPAND_SEC = 0.4
CatMgrUI.SECTION_ROW_HEIGHT = 30
CatMgrUI.MEMBER_ROW_HEIGHT = 28

CatMgrUI.BUILTIN_LOCALE_KEYS = {
    ["Recent Items"]     = "CAT_RECENT_ITEMS",
    ["Hearthstone"]      = "CAT_HEARTHSTONE",
    ["Keystone"]         = "CAT_KEYSTONE",
    ["Potions"]          = "CAT_POTIONS",
    ["Food"]             = "CAT_FOOD",
    ["Consumables"]      = "CAT_CONSUMABLES",
    ["Quest Items"]      = "CAT_QUEST_ITEMS",
    ["Equipment Sets"]   = "CAT_EQUIPMENT_SETS",
    ["Weapons"]          = "CAT_WEAPONS",
    ["Armor"]            = "CAT_ARMOR",
    ["Mats"]             = "CAT_MATS",
    ["Reagents"]         = "CAT_REAGENTS",
    ["Trade Goods"]      = "CAT_TRADE_GOODS",
    ["Tradeskill"]       = "CAT_TRADESKILL",
    ["Recipes"]          = "CAT_RECIPES",
    ["Housing"]          = "CAT_HOUSING",
    ["Gems"]             = "CAT_GEMS",
    ["Item Enhancement"] = "CAT_ITEM_ENHANCEMENT",
    ["Containers"]       = "CAT_CONTAINERS",
    ["Keys"]             = "CAT_KEYS",
    ["Miscellaneous"]    = "CAT_MISCELLANEOUS",
    ["Battle Pets"]      = "CAT_BATTLE_PETS",
    ["Toys"]             = "CAT_TOYS",
    ["Other"]            = "CAT_OTHER",
    ["Junk"]             = "CAT_JUNK",
    ["1W Junk"]          = "CAT_1W_JUNK",
    ["1W Upgrades"]      = "CAT_1W_UPGRADES",
}

CatMgrUI.BUILTIN_PRIORITY = {
    ["1W Junk"]=1,          ["1W Upgrades"]=1,
    ["Recent Items"]=1,     ["Hearthstone"]=2,      ["Keystone"]=3,
    ["Potions"]=4,          ["Food"]=5,             ["Consumables"]=6,
    ["Quest Items"]=7,      ["Equipment Sets"]=8,   ["Weapons"]=9,
    ["Armor"]=10,           ["Mats"]=10.5,          ["Reagents"]=11,        ["Trade Goods"]=12,
    ["Tradeskill"]=13,      ["Recipes"]=14,         ["Housing"]=15,
    ["Gems"]=16,            ["Item Enhancement"]=17,["Containers"]=18,
    ["Keys"]=19,            ["Miscellaneous"]=20,   ["Battle Pets"]=21,
    ["Toys"]=22,            ["Junk"]=90,
    ["Other"]=98,
}

-- ============================================================
-- Helpers
-- ============================================================
function CatMgrUI.EnsureDefaultSection()
    local sections = db.global.categorySections
    local sectOrder = db.global.sectionOrder

    if #sectOrder > 0 then return end

    local secEquip = SD.SEC_EQUIPMENT
    local secCraft = SD.SEC_CRAFTING
    local secHouse = SD.SEC_HOUSING
    local secOw = SD.SEC_ONEWOW_BAGS

    sections[secEquip] = { name = "EQUIPMENT", categories = CopyTable(SD.EQUIPMENT_CATEGORIES), collapsed = false, showHeader = true }
    sections[secCraft] = { name = "CRAFTING",  categories = CopyTable(SD.CRAFTING_CATEGORIES), collapsed = false, showHeader = true }
    sections[secHouse] = { name = "HOUSING",   categories = CopyTable(SD.HOUSING_CATEGORIES), collapsed = false, showHeader = true }

    local members = SD:BuildOnewowMembers(db.global)
    sections[secOw] = {
        name = L["SECTION_ONEWOW_BAGS"],
        categories = members,
        collapsed = false,
        showHeader = false,
    }

    sectOrder[1] = secOw
    sectOrder[2] = secEquip
    sectOrder[3] = secCraft
    sectOrder[4] = secHouse
end

function CatMgrUI.ReleaseWrapper(w)
    if w then
        w:Hide()
        w:SetParent(UIParent)
    end
    return nil
end

CatMgrUI.ORIGIN_DOT_SIZE = 10

function CatMgrUI.PlaceManagerName(row, label, anchor, offset, design)
    local canvas = OneWoW_GUI:ApplyIconDesign(row, design, OneWoW_GUI.Constants.GUI.ENTRY_LIST_ICON_SIZE)
    if canvas then
        canvas:ClearAllPoints()
        canvas:SetPoint("LEFT", anchor, anchor == row and "LEFT" or "RIGHT", offset, 0)
        anchor, offset = canvas, 4
    end
    label:SetPoint("LEFT", anchor, anchor == row and "LEFT" or "RIGHT", offset, 0)
    label:SetPoint("RIGHT", row._catMgrOriginDot, "LEFT", -4, 0)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(false)
end

function CatMgrUI.AttachOriginDot(row, kind, originKey)
    local slot = "bags:origin:" .. kind
    local dot = OneWoW_GUI:CreateChromeButton(row, {
        chrome = false, width = CatMgrUI.ORIGIN_DOT_SIZE, height = CatMgrUI.ORIGIN_DOT_SIZE,
        onClick = function()
            OneWoW_GUI:ShowIconSlotPicker(slot, {
                allowClear = true,
                onAccept = function() CatMgrUI:RefreshLeft() end,
            })
        end,
        onEnter = function(myself)
            GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
            GameTooltip:SetText(L["ICON_DESIGNER"])
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
            GameTooltip:AddLine(L[originKey], r, g, b, true)
            GameTooltip:Show()
        end,
        onLeave = GameTooltip_Hide,
    })
    dot:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    local fallback = dot:CreateTexture(nil, "OVERLAY")
    fallback:SetAllPoints()
    fallback:SetAtlas(CategoryOrigin:GetOriginAtlas(kind))
    fallback:SetShown(not OneWoW_GUI:ApplyIconDesign(dot, OneWoW_GUI:GetIconSlot(slot), CatMgrUI.ORIGIN_DOT_SIZE))
    row._catMgrOriginDot = dot
end

function CatMgrUI.CreateDesignControl(parent, record, field)
    local button = OneWoW_GUI:CreateFitTextButton(parent, {
        text = L["ICON_DESIGNER"],
        height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
        onClick = function()
            OneWoW_GUI:ShowIconPickerDialog({
                current = record[field],
                allowClear = true,
                onAccept = function(design)
                    record[field] = design
                    GetController():RefreshUI({ invalidate = false })
                end,
            })
        end,
    })
    local canvas = OneWoW_GUI:ApplyIconDesign(button, record[field], 18)
    if canvas then
        canvas:ClearAllPoints()
        canvas:SetPoint("LEFT", button, "RIGHT", 6, 0)
    end
    return button
end

function CatMgrUI.ShowOriginTooltip(owner, title, originKey, hintKey)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, 1, 1, 1)
    GameTooltip:AddLine(L[originKey], 0.8, 0.8, 0.8)
    GameTooltip:AddLine(" ")
    local tr, tg, tb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
    GameTooltip:AddLine(L[hintKey], tr, tg, tb, true)
    GameTooltip:Show()
end

function CatMgrUI:Refresh()
    self:RefreshLeft()
    self:RefreshRight()
end

--- Open the Category Manager and select a custom category by id
--- (`customCategoriesV2` key — the same id SearchCatalog uses for category entries).
---@param catId string|nil
function CatMgrUI:ShowAndSelect(catId)
    if type(catId) == "string" and catId ~= "" then
        CatMgrUI.selectedCatKey = catId
    end
    self:Show()
end

function CatMgrUI:Show()
    CatMgrUI.EnsureDefaultSection()

    if CatMgrUI.managerFrame then
        CatMgrUI:Refresh()
        CatMgrUI.managerFrame:Show()
        CatMgrUI.managerFrame:Raise()
        return
    end

    local dialog = OneWoW_GUI:CreateDialog({
        name       = "OneWoW_BagsCatManager",
        title      = L["CATEGORY_MANAGER_TITLE"],
        width      = 740,
        height     = 580,
        strata     = "DIALOG",
        movable    = true,
        escClose   = true,
        shortBrand = true,
    })
    CatMgrUI.managerFrame       = dialog.frame
    CatMgrUI.dialogContentFrame = dialog.contentFrame
    CatMgrUI.managerFrame:HookScript("OnHide", function()
        if CatMgrUI.sectionReorder then
            CatMgrUI.sectionReorder:Cancel()
        end
        if CatMgrUI.categoryReorder then
            CatMgrUI.categoryReorder:Cancel()
        end
        CatMgrUI.StopDwellTimer()
    end)

    -- ---- Action bar ----
    local actionBar = OneWoW_GUI:CreateFrame(CatMgrUI.dialogContentFrame, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
    })
    actionBar:SetPoint("TOPLEFT",  CatMgrUI.dialogContentFrame, "TOPLEFT",  4, -4)
    actionBar:SetPoint("TOPRIGHT", CatMgrUI.dialogContentFrame, "TOPRIGHT", -4, -4)
    actionBar:SetHeight(32)

    local sectionBtn = OneWoW_GUI:CreateFitTextButton(actionBar, { text=L["SECTION_CREATE"], height=24 })
    sectionBtn:SetPoint("LEFT", actionBar, "LEFT", 6, 0)
    sectionBtn:SetScript("OnClick", function() CatMgrUI.ShowCreateSectionDialog() end)

    local createBtn = OneWoW_GUI:CreateFitTextButton(actionBar, { text=L["NEW_CATEGORY"], height=24 })
    createBtn:SetPoint("LEFT", sectionBtn, "RIGHT", 6, 0)
    createBtn:SetScript("OnClick", function() CatMgrUI.ShowCreateCategoryDialog() end)

    CatMgrUI.BuildImportBar(actionBar)

    local splitArea = OneWoW_GUI:CreateFrame(CatMgrUI.dialogContentFrame, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_SUBTLE",
    })
    splitArea:SetPoint("TOPLEFT",     actionBar,         "BOTTOMLEFT",  0, -4)
    splitArea:SetPoint("BOTTOMRIGHT", CatMgrUI.dialogContentFrame, "BOTTOMRIGHT", -4, 4)

    -- Left panel
    local leftPanel = OneWoW_GUI:CreateFrame(splitArea, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
    })
    leftPanel:SetPoint("TOPLEFT",    splitArea, "TOPLEFT",    0, 0)
    leftPanel:SetPoint("BOTTOMLEFT", splitArea, "BOTTOMLEFT", 0, 0)
    leftPanel:SetWidth(235)

    local leftInner = CreateFrame("Frame", nil, leftPanel)
    leftInner:SetPoint("TOPLEFT",     leftPanel, "TOPLEFT",     4, -8)
    leftInner:SetPoint("BOTTOMRIGHT", leftPanel, "BOTTOMRIGHT", -4,  4)

    CatMgrUI.leftScrollFrame, CatMgrUI.leftScrollContent = OneWoW_GUI:CreateScrollFrame(leftInner, {
        name = "OneWoW_BagsCatMgrLeft",
        layoutRightInset = 24,
    })

    -- Right panel (resizer will reanchor it)
    local rightPanel = OneWoW_GUI:CreateFrame(splitArea, {
        backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_PRIMARY",
        borderColor = "BORDER_DEFAULT",
    })

    -- Vertical pane resizer
    OneWoW_GUI:CreateVerticalPaneResizer({
        parent          = splitArea,
        leftPanel       = leftPanel,
        rightPanel      = rightPanel,
        leftMinWidth    = 180,
        rightMinWidth   = 320,
        bottomOuterInset = 0,
        rightOuterInset  = 0,
    })

    CatMgrUI.rightItemArea = CreateFrame("Frame", nil, rightPanel)
    CatMgrUI.rightItemArea:SetPoint("TOPLEFT",     rightPanel, "TOPLEFT",      8, -8)
    CatMgrUI.rightItemArea:SetPoint("BOTTOMRIGHT", rightPanel, "BOTTOMRIGHT", -8,  8)

    CatMgrUI.rightScrollFrame, CatMgrUI.rightItemScrollContent = OneWoW_GUI:CreateScrollFrame(CatMgrUI.rightItemArea, {
        name = "OneWoW_BagsCatMgrItems",
        layoutRightInset = 24,
    })

    CatMgrUI:Refresh()
    if CatMgrUI.managerFrame then
        CatMgrUI.managerFrame:Show()
    end
end

function CatMgrUI:Toggle()
    if CatMgrUI.managerFrame and CatMgrUI.managerFrame:IsShown() then
        if CatMgrUI.sectionReorder then
            CatMgrUI.sectionReorder:Cancel()
        end
        if CatMgrUI.categoryReorder then
            CatMgrUI.categoryReorder:Cancel()
        end
        CatMgrUI.StopDwellTimer()
        CatMgrUI.managerFrame:Hide()
    else
        CatMgrUI:Show()
    end
end

function CatMgrUI:IsOpen()
    return CatMgrUI.managerFrame ~= nil and CatMgrUI.managerFrame:IsShown() == true
end
