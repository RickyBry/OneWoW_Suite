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

local CatMgrUI = ns.CategoryManagerUI

function CatMgrUI:RefreshLeft()
    if CatMgrUI.sectionReorder then
        CatMgrUI.sectionReorder:Cancel()
    end
    if CatMgrUI.categoryReorder then
        CatMgrUI.categoryReorder:Cancel()
    end
    CatMgrUI.StopDwellTimer()
    CatMgrUI.EndDragCollapse()
    CatMgrUI.leftLayoutFrames = nil
    CatMgrUI.leftWrapper = CatMgrUI.ReleaseWrapper(CatMgrUI.leftWrapper)
    if not CatMgrUI.leftScrollContent then return end

    local sections   = db.global.categorySections
    local sectOrder  = db.global.sectionOrder

    CatMgrUI.leftWrapper = CreateFrame("Frame", nil, CatMgrUI.leftScrollContent)
    CatMgrUI.leftWrapper:SetPoint("TOPLEFT", CatMgrUI.leftScrollContent, "TOPLEFT", 0, 0)
    CatMgrUI.leftWrapper:SetPoint("RIGHT",   CatMgrUI.leftScrollContent, "RIGHT",   0, 0)

    CatMgrUI.leftLayoutFrames = {}
    local yOffset = 0

    CatMgrUI.sectionRowFrames = {}
    CatMgrUI.categoryRowFrames = {}
    local sReorder = CatMgrUI.EnsureSectionReorder()
    CatMgrUI.EnsureCategoryReorder()
    for secIdx, sectionID in ipairs(sectOrder) do
        local section = sections[sectionID]
        if section then
            local sKey      = "section:" .. sectionID
            local isSelSec  = (CatMgrUI.selectedCatKey == sKey)
            local collapsed = section.collapsed

            local secRow = OneWoW_GUI:CreateChromeButton(CatMgrUI.leftWrapper, {
                height = 28,
                bgColor = "BG_PRIMARY",
                borderColor = "BORDER_DEFAULT",
            })
            secRow:SetPoint("TOPLEFT", CatMgrUI.leftWrapper, "TOPLEFT", 0, -yOffset)
            secRow:SetPoint("RIGHT",   CatMgrUI.leftWrapper, "RIGHT",   0, 0)
            secRow:EnableMouse(true)
            secRow:RegisterForClicks("LeftButtonUp")
            secRow._catMgrSelected   = isSelSec
            secRow._catMgrKind       = "header"
            secRow._catMgrSectionID  = sectionID
            tinsert(CatMgrUI.leftLayoutFrames, { frame = secRow, origX = 0, origY = yOffset })
            secRow._catMgrTailIndex = #CatMgrUI.leftLayoutFrames

            if isSelSec then
                secRow:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
                secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            else
                secRow:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
                secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
            end

            local collapseBtn = CreateFrame("Button", nil, secRow)
            collapseBtn:SetSize(22, 22)
            collapseBtn:SetPoint("LEFT", secRow, "LEFT", 2, 0)
            collapseBtn:SetFrameLevel(secRow:GetFrameLevel() + 1)
            local collapseTex = collapseBtn:CreateTexture(nil, "ARTWORK")
            collapseTex:SetAllPoints()
            if collapsed then
                collapseTex:SetAtlas("uitools-icon-chevron-right")
            else
                collapseTex:SetAtlas("uitools-icon-chevron-down")
            end
            collapseTex:SetVertexColor(OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY"))

            local captSKey = sKey
            local captSecId = sectionID
            collapseBtn:SetScript("OnClick", function()
                local controller = GetController()
                if controller and controller.SetSectionCollapsed then
                    controller:SetSectionCollapsed(captSecId, not section.collapsed)
                end
                CatMgrUI.selectedCatKey = captSKey
                CatMgrUI:Refresh()
            end)

            local secOriginKind, secImportKind = CategoryOrigin:ResolveSectionOrigin(sectionID, section)
            local captSecOriginKey = CategoryOrigin:GetOriginTooltipKey(secOriginKind, secImportKind, true)
            CatMgrUI.AttachOriginDot(secRow, secOriginKind, captSecOriginKey)

            local secName = secRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            CatMgrUI.PlaceManagerName(secRow, secName, collapseBtn, 4, section.iconDesign)
            secName:SetText(section.name)
            if isSelSec then
                secName:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            else
                secName:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            end

            secRow:SetScript("OnClick", function()
                CatMgrUI.selectedCatKey = captSKey
                CatMgrUI:Refresh()
            end)

            secRow:SetScript("OnEnter", function(myself)
                if sReorder:IsActive() or (CatMgrUI.categoryReorder and CatMgrUI.categoryReorder:IsActive()) then return end
                CatMgrUI.ShowOriginTooltip(myself, section.name, captSecOriginKey, "SECTION_DRAG_HINT")
            end)
            secRow:SetScript("OnLeave", GameTooltip_Hide)

            secRow._catMgrCollapseTex = collapseTex
            secRow._catMgrMemberRows = {}

            tinsert(CatMgrUI.sectionRowFrames, secRow)
            tinsert(CatMgrUI.categoryRowFrames, secRow)
            sReorder:Attach(secRow, secIdx)
            yOffset = yOffset + CatMgrUI.SECTION_ROW_HEIGHT

            if not collapsed then
                yOffset = CatMgrUI.BuildSectionMemberRows(secRow, section, sectionID, yOffset)
            end
        end
    end

    local totalH = max(yOffset + 4, 40)
    CatMgrUI.leftWrapper:SetHeight(totalH)
    CatMgrUI.leftWrapper._catMgrBaseHeight = totalH
    if CatMgrUI.leftScrollFrame then
        CatMgrUI.leftScrollFrame:GetScrollChild():SetHeight(totalH)
    end
end

-- ============================================================
-- Public API
-- ============================================================
