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

function CatMgrUI:RefreshRight()
    CatMgrUI.rightTopWrapper  = CatMgrUI.ReleaseWrapper(CatMgrUI.rightTopWrapper)
    CatMgrUI.rightItemWrapper = CatMgrUI.ReleaseWrapper(CatMgrUI.rightItemWrapper)
    if not CatMgrUI.rightItemArea then return end

    if not CatMgrUI.selectedCatKey then
        CatMgrUI.rightTopWrapper = CreateFrame("Frame", nil, CatMgrUI.rightItemScrollContent)
        CatMgrUI.rightTopWrapper:SetPoint("TOPLEFT", CatMgrUI.rightItemScrollContent, "TOPLEFT", 0, 0)
        CatMgrUI.rightTopWrapper:SetPoint("RIGHT", CatMgrUI.rightItemScrollContent, "RIGHT", 0, 0)
        CatMgrUI.rightTopWrapper:SetHeight(80)
        local hint = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        hint:SetPoint("CENTER")
        hint:SetText(L["CATEGORY_SELECT_PROMPT"])
        hint:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        if CatMgrUI.rightScrollFrame then
            CatMgrUI.rightScrollFrame:GetScrollChild():SetHeight(80)
        end
        return
    end

    if CatMgrUI.selectedCatKey:sub(1, 8) == "section:" then
        local sectionID = CatMgrUI.selectedCatKey:sub(9)
        local section   = db.global.categorySections[sectionID]
        if not section then CatMgrUI.selectedCatKey = nil; self:RefreshRight(); return end

        CatMgrUI.rightTopWrapper = CreateFrame("Frame", nil, CatMgrUI.rightItemScrollContent)
        CatMgrUI.rightTopWrapper:SetPoint("TOPLEFT", CatMgrUI.rightItemScrollContent, "TOPLEFT", 0, 0)
        CatMgrUI.rightTopWrapper:SetPoint("RIGHT", CatMgrUI.rightItemScrollContent, "RIGHT", 0, 0)

        local header = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        header:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 10, -10)
        header:SetText(section.name)
        header:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))

        local sectionTypeKey = CategoryOrigin:GetSectionTypeLabelKey(sectionID, section)
        local secTypeLabel = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        secTypeLabel:SetPoint("LEFT", header, "RIGHT", 8, 0)
        secTypeLabel:SetText("[" .. (sectionTypeKey and L[sectionTypeKey] or CUSTOM) .. "]")
        secTypeLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

        local captID = sectionID
        local delBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text=DELETE, height=22 })
        delBtn:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -6, -10)
        delBtn:SetScript("OnClick", function()
            CatMgrUI.ShowDeleteSectionDialog(captID)
        end)
        local renBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text=L["RENAME"], height=22 })
        renBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
        renBtn:SetScript("OnClick", function()
            CatMgrUI.ShowRenameSectionDialog(captID)
        end)

        local div = CatMgrUI.rightTopWrapper:CreateTexture(nil, "ARTWORK")
        div:SetHeight(1)
        div:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 4, -36)
        div:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -4, -36)
        div:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))

        local captSectionID = sectionID

        local showHeaderCB = OneWoW_GUI:CreateCheckbox(CatMgrUI.rightTopWrapper, {
            label = L["SECTION_SHOW_HEADER_BAGS"],
            checked = section.showHeader or false,
            onClick = function(myself)
                local controller = GetController()
                if controller and controller.SetSectionShowHeader then
                    controller:SetSectionShowHeader(captSectionID, myself:GetChecked())
                end
            end,
        })
        showHeaderCB:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 8, -42)

        local bankHeaderVal = section.showHeaderBank
        if bankHeaderVal == nil then bankHeaderVal = section.showHeader or false end
        local showHeaderBankCB = OneWoW_GUI:CreateCheckbox(CatMgrUI.rightTopWrapper, {
            label = L["SECTION_SHOW_HEADER_BANK"],
            checked = bankHeaderVal,
            onClick = function(myself)
                local controller = GetController()
                if controller and controller.SetSectionShowHeaderBank then
                    controller:SetSectionShowHeaderBank(captSectionID, myself:GetChecked())
                end
            end,
        })
        showHeaderBankCB:SetPoint("TOPLEFT", showHeaderCB, "BOTTOMLEFT", 0, -6)

        local designer = CatMgrUI.CreateDesignControl(CatMgrUI.rightTopWrapper, section, "iconDesign")
        designer:SetPoint("TOPLEFT", showHeaderBankCB, "BOTTOMLEFT", 0, -8)
        local totalH = 102 + designer:GetHeight()
        CatMgrUI.rightTopWrapper:SetHeight(totalH)
        if CatMgrUI.rightScrollFrame then
            CatMgrUI.rightScrollFrame:GetScrollChild():SetHeight(totalH)
        end
        return
    end

    local isBuiltin = CatMgrUI.selectedCatKey:sub(1, 8) == "builtin:"
    local isCustom = not isBuiltin

    local catName, catData, catID, capturedID
    if isBuiltin then
        catName = CatMgrUI.selectedCatKey:sub(9)
    else
        catID = CatMgrUI.selectedCatKey
        local customCats = db.global.customCategoriesV2
        catData = customCats[catID]
        if not catData then CatMgrUI.selectedCatKey = nil; self:RefreshRight(); return end
        catName = catData.name
        capturedID = catID
    end

    local locKey = CatMgrUI.BUILTIN_LOCALE_KEYS[catName]
    local dispName = (locKey and OneWoW.Locale:GetOptional(ADDON_NAME, locKey)) or catName

    local catMod = ns:EnsureCategoryModification(catName)

    local SORT_OPTIONS = { "none", "default", "name", "rarity", "ilvl", "type", "expansion" }
    local SORT_LABELS = { OFF, L["SORT_DEFAULT"], NAME, RARITY, L["SORT_ITEM_LEVEL"], TYPE, L["EXPANSION"] }
    local GROUP_OPTIONS = { "none", "expansion", "type", "subtype", "slot", "quality", "track", "equipmentset" }
    local GROUP_LABELS = { NONE, L["EXPANSION"], TYPE, L["GROUP_SUBTYPE"], L["SLOT"], QUALITY, L["GROUP_UPGRADE_TRACK"], L["GROUP_EQUIPMENT_SET"] }
    local PRIORITY_OPTIONS = { -2, -1, 0, 1, 2, 3 }
    local PRIORITY_LABELS = { L["PRIORITY_LOWEST"], LOW, L["PRIORITY_NORMAL"], HIGH, L["PRIORITY_HIGHEST"], L["PRIORITY_MAX"] }

    local LABEL_X   = 16
    local CONTROL_X = 140
    local ROW_H     = 26
    local DROPDOWN_W = 140
    local DROPDOWN_H = 22

    CatMgrUI.rightTopWrapper = CreateFrame("Frame", nil, CatMgrUI.rightItemScrollContent)
    CatMgrUI.rightTopWrapper:SetPoint("TOPLEFT", CatMgrUI.rightItemScrollContent, "TOPLEFT", 0, 0)
    CatMgrUI.rightTopWrapper:SetPoint("RIGHT", CatMgrUI.rightItemScrollContent, "RIGHT", 0, 0)

    local capCatName = catName
    local yPos = -10

    local header = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 10, yPos)
    header:SetText(dispName)
    header:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))

    if catMod.color then
        local cr = tonumber(catMod.color:sub(1,2), 16) / 255
        local cg = tonumber(catMod.color:sub(3,4), 16) / 255
        local cb = tonumber(catMod.color:sub(5,6), 16) / 255
        header:SetTextColor(cr, cg, cb, 1.0)
    end

    local typeLabel = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    typeLabel:SetPoint("LEFT", header, "RIGHT", 8, 0)
    local typeKey = CategoryOrigin:GetCategoryTypeLabelKey(catData, isBuiltin)
    typeLabel:SetText("[" .. (typeKey and L[typeKey] or CUSTOM) .. "]")
    typeLabel:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    if isCustom then
        local delBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text=DELETE, height=22 })
        delBtn:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -6, yPos)
        delBtn:SetScript("OnClick", function()
            CatMgrUI.ConfirmDeleteCategory(capturedID, catData.name)
        end)
        local renBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text=L["RENAME"], height=22 })
        renBtn:SetPoint("RIGHT", delBtn, "LEFT", -4, 0)
        renBtn:SetScript("OnClick", function()
            CatMgrUI.ShowRenameCategoryDialog(capturedID)
        end)
    end

    yPos = yPos - 28
    local div1 = CatMgrUI.rightTopWrapper:CreateTexture(nil, "ARTWORK")
    div1:SetHeight(1)
    div1:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 4, yPos)
    div1:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -4, yPos)
    div1:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    yPos = yPos - 8

    local designer = CatMgrUI.CreateDesignControl(CatMgrUI.rightTopWrapper, catMod, "iconDesign")
    designer:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", LABEL_X, yPos)
    yPos = yPos - designer:GetHeight() - 8

    if isBuiltin then
        local descText = Categories:GetCategoryDescription(catName)
        if descText then
            local ruleLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            ruleLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", LABEL_X, yPos)
            ruleLbl:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -10, yPos)
            ruleLbl:SetJustifyH("LEFT")
            ruleLbl:SetWordWrap(true)
            ruleLbl:SetText((L["CATEGORY_RULE"]) .. " " .. descText)
            ruleLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
            yPos = yPos - ruleLbl:GetStringHeight() - 6
        end
    end

    if isCustom and catData then
        -- Which editor to show. Type fields are checked before searchExpression
        -- because a type-built category now has *both* — the expression is what
        -- matches, the type fields are what the editor round-trips — so keying
        -- off the expression would send every one of them to the wrong editor.
        local filterMode = catData.filterMode
        if not filterMode then
            if (catData.itemType and catData.itemType ~= "")
                or (catData.itemSubType and catData.itemSubType ~= "") then
                filterMode = "type"
            elseif catData.searchExpression and catData.searchExpression ~= "" then
                filterMode = "search"
            else
                filterMode = "type"
            end
        end

        local filterLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        filterLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", LABEL_X, yPos)
        filterLbl:SetText(L["CAT_MATCH_MODE"])
        filterLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

        local typeFilterBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text = L["CAT_MATCH_BY_TYPE"], height = 20, minWidth = 70, toggleable = true })
        typeFilterBtn:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
        local advFilterBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text = L["CAT_MATCH_ADVANCED"], height = 20, minWidth = 70, toggleable = true })
        advFilterBtn:SetPoint("LEFT", typeFilterBtn, "RIGHT", 4, 0)

        local filterContent = CreateFrame("Frame", nil, CatMgrUI.rightTopWrapper)
        filterContent:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 0, yPos - 26)
        filterContent:SetPoint("RIGHT", CatMgrUI.rightTopWrapper, "RIGHT", 0, 0)

        local function BuildTypeFilter(parent)
            local fY = -4
            local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            desc:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            desc:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, fY)
            desc:SetJustifyH("LEFT")
            desc:SetWordWrap(true)
            desc:SetText(L["CAT_TYPE_FILTER_DESC"])
            desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            fY = fY - desc:GetStringHeight() - 12

            local tLbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            tLbl:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            tLbl:SetText(L["CAT_ITEM_TYPE"])
            tLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            local tBox = CatMgrUI.MakeEditBoxWithSave(parent,
                { width=160, height=22, placeholderText = L["CAT_HOUSING"] },
                function() return catData.itemType end,
                function(v)
                    local controller = GetController()
                    if controller and controller.SetCustomCategoryValue then
                        controller:SetCustomCategoryValue(capturedID, "itemType", v)
                    end
                end)
            tBox:SetPoint("TOPLEFT", parent, "TOPLEFT", CONTROL_X, fY + 2)
            tBox:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            fY = fY - ROW_H

            local sLbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            sLbl:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            sLbl:SetText(L["CAT_ITEM_SUBTYPE"])
            sLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            local sBox = CatMgrUI.MakeEditBoxWithSave(parent,
                { width=160, height=22, placeholderText = L["DECOR"] },
                function() return catData.itemSubType end,
                function(v)
                    local controller = GetController()
                    if controller and controller.SetCustomCategoryValue then
                        controller:SetCustomCategoryValue(capturedID, "itemSubType", v)
                    end
                end)
            sBox:SetPoint("TOPLEFT", parent, "TOPLEFT", CONTROL_X, fY + 2)
            sBox:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            fY = fY - ROW_H

            local mLbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            mLbl:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            mLbl:SetText(L["CAT_TYPE_MATCH_MODE"])
            mLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            local curMode = catData.typeMatchMode or "and"
            local andB = OneWoW_GUI:CreateFitTextButton(parent, { text = L["CAT_TYPE_MATCH_AND"], height = 20, minWidth = 40, toggleable = true })
            andB:SetPoint("TOPLEFT", parent, "TOPLEFT", CONTROL_X, fY + 2)
            local orB = OneWoW_GUI:CreateFitTextButton(parent, { text = L["CAT_TYPE_MATCH_OR"], height = 20, minWidth = 40, toggleable = true })
            orB:SetPoint("LEFT", andB, "RIGHT", 4, 0)
            andB:SetActive(curMode ~= "or")
            orB:SetActive(curMode == "or")
            andB:SetScript("OnClick", function()
                local controller = GetController()
                if controller and controller.SetCustomCategoryValue then
                    controller:SetCustomCategoryValue(capturedID, "typeMatchMode", "and")
                end
                andB:SetActive(true); orB:SetActive(false)
            end)
            orB:SetScript("OnClick", function()
                local controller = GetController()
                if controller and controller.SetCustomCategoryValue then
                    controller:SetCustomCategoryValue(capturedID, "typeMatchMode", "or")
                end
                andB:SetActive(false); orB:SetActive(true)
            end)
            fY = fY - 26 - 8
            return abs(fY)
        end

        local function BuildSearchFilter(parent)
            local fY = -4
            local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            desc:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            desc:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, fY)
            desc:SetJustifyH("LEFT")
            desc:SetWordWrap(true)
            desc:SetText(L["SEARCH_HELP_DESC"])
            desc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            fY = fY - desc:GetStringHeight() - 12

            local sBox = CatMgrUI.MakeEditBoxWithSave(parent,
                { width=200, height=22, placeholderText = L["SEARCH_HELP_PLACEHOLDER"] },
                function() return catData.searchExpression end,
                function(v)
                    local controller = GetController()
                    if controller and controller.SetCustomCategoryValue then
                        controller:SetCustomCategoryValue(capturedID, "searchExpression", v)
                    end
                end)
            sBox:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
            sBox:SetPoint("RIGHT", parent, "RIGHT", -8, 0)
            fY = fY - 28

            local helpLines = {
                L["SEARCH_HELP_OPERATORS"],
                L["SEARCH_HELP_ILVL"],
                L["SEARCH_HELP_EXAMPLE"],
            }
            for _, line in ipairs(helpLines) do
                if line ~= "" then
                    local hl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    hl:SetPoint("TOPLEFT", parent, "TOPLEFT", LABEL_X, fY)
                    hl:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, fY)
                    hl:SetJustifyH("LEFT")
                    hl:SetWordWrap(true)
                    hl:SetText(line)
                    hl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
                    fY = fY - hl:GetStringHeight() - 2
                end
            end
            fY = fY - 8
            return abs(fY)
        end

        local filterH = 0
        local function ShowFilter(mode)
            for _, child in pairs({filterContent:GetChildren()}) do child:Hide(); child:SetParent(UIParent) end
            for _, region in pairs({filterContent:GetRegions()}) do region:Hide(); region:SetParent(UIParent) end
            local controller = GetController()
            if controller and controller.SetCustomCategoryValue then
                controller:SetCustomCategoryValue(capturedID, "filterMode", mode, { refreshUI = false })
            end
            typeFilterBtn:SetActive(mode == "type")
            advFilterBtn:SetActive(mode == "search")
            if mode == "type" then
                filterH = BuildTypeFilter(filterContent)
            else
                filterH = BuildSearchFilter(filterContent)
            end
            filterContent:SetHeight(filterH)
        end
        typeFilterBtn:SetScript("OnClick", function() ShowFilter("type"); CatMgrUI:RefreshRight() end)
        advFilterBtn:SetScript("OnClick", function() ShowFilter("search"); CatMgrUI:RefreshRight() end)
        ShowFilter(filterMode)
        yPos = yPos - 26 - filterH - 4
    end

    local div2 = CatMgrUI.rightTopWrapper:CreateTexture(nil, "ARTWORK")
    div2:SetHeight(1)
    div2:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 4, yPos)
    div2:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -4, yPos)
    div2:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    yPos = yPos - 10

    local function BuildLabelRow(textKey, yOffset)
        local lbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", LABEL_X, yOffset)
        lbl:SetText(L[textKey])
        lbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        return lbl
    end

    local function LabelFromOptions(options, labels, value, fallbackIdx)
        for i, v in ipairs(options) do
            if v == value then return labels[i] end
        end
        return labels[fallbackIdx or 1]
    end

    local SORT_DIR_ATLAS = "CovenantSanctum-Renown-DoubleArrow"
    local SORT_DIR_BTN_SIZE = 22
    local SORT_DIR_ROT_ASC = -math.pi / 2
    local SORT_DIR_ROT_DESC = math.pi / 2

    local MODE_DEFAULT_DESCENDING = {
        default = false,
        name = false,
        rarity = true,
        ilvl = true,
        type = false,
        expansion = true,
    }

    local SORT_DIR_TOOLTIP = {
        default = { asc = "CAT_SORT_DIR_DEFAULT_ASC", desc = "CAT_SORT_DIR_DEFAULT_DESC" },
        name = { asc = "CAT_SORT_DIR_NAME_ASC", desc = "CAT_SORT_DIR_NAME_DESC" },
        rarity = { asc = "CAT_SORT_DIR_RARITY_ASC", desc = "CAT_SORT_DIR_RARITY_DESC" },
        ilvl = { asc = "CAT_SORT_DIR_ILVL_ASC", desc = "CAT_SORT_DIR_ILVL_DESC" },
        type = { asc = "CAT_SORT_DIR_TYPE_ASC", desc = "CAT_SORT_DIR_TYPE_DESC" },
        expansion = { asc = "CAT_SORT_DIR_EXPANSION_ASC", desc = "CAT_SORT_DIR_EXPANSION_DESC" },
    }

    local function EffectiveDescending(mode, stored)
        if stored ~= nil then return stored end
        return MODE_DEFAULT_DESCENDING[mode] or false
    end

    local function ShowSortDirectionTooltip(btn)
        GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        if btn.sortDirEnabled and btn.sortDirMode ~= "none" then
            GameTooltip:AddLine(L["CAT_SORT_DIRECTION"], 1, 1, 1)
            local keys = SORT_DIR_TOOLTIP[btn.sortDirMode]
            local tipKey = keys and (btn.sortDirDescending and keys.desc or keys.asc)
            if tipKey then
                GameTooltip:AddLine(L[tipKey], 0.8, 0.8, 0.8, true)
            end
        else
            GameTooltip:AddLine(L[btn.sortDirDisabledKey or "CAT_SORT_DIRECTION_DISABLED"], 0.8, 0.8, 0.8, true)
        end
        GameTooltip:Show()
    end

    local function ApplySortDirectionButton(btn, mode, descending, enabled, disabledTooltipKey)
        if not btn then return end
        btn.sortDirMode = mode
        btn.sortDirDescending = descending
        btn.sortDirEnabled = enabled
        btn.sortDirDisabledKey = disabledTooltipKey
        if enabled and mode ~= "none" then
            btn.icon:SetRotation(descending and SORT_DIR_ROT_DESC or SORT_DIR_ROT_ASC)
            btn.icon:SetDesaturated(false)
            btn.icon:SetAlpha(1)
            btn:Enable()
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BTN_NORMAL"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BTN_BORDER"))
        else
            btn.icon:SetRotation(SORT_DIR_ROT_DESC)
            btn.icon:SetDesaturated(true)
            btn.icon:SetAlpha(0.45)
            btn:Disable()
            btn:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
            btn:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
        end
    end

    local sortDirBtn
    local subSortDirBtn

    local function RefreshSubSortDirectionState()
        if not subSortDirBtn then return end
        local primary = catMod.sortMode or "none"
        local sub = catMod.subSortMode or "none"
        local subEnabled = sub ~= "none" and sub ~= primary
        ApplySortDirectionButton(
            subSortDirBtn,
            sub,
            EffectiveDescending(sub, catMod.subSortDescending),
            subEnabled,
            "CAT_SUB_SORT_DIRECTION_DISABLED"
        )
    end

    local function RefreshPrimarySortDirectionState()
        if not sortDirBtn then return end
        local mode = catMod.sortMode or "none"
        ApplySortDirectionButton(
            sortDirBtn,
            mode,
            EffectiveDescending(mode, catMod.sortDescending),
            mode ~= "none",
            "CAT_SORT_DIRECTION_DISABLED"
        )
    end

    BuildLabelRow("CAT_SORT", yPos)
    local currentSort = catMod.sortMode or "none"
    local sortDropdown, sortDropdownText = OneWoW_GUI:CreateDropdown(CatMgrUI.rightTopWrapper, {
        width = DROPDOWN_W,
        height = DROPDOWN_H,
        text = LabelFromOptions(SORT_OPTIONS, SORT_LABELS, currentSort, 1),
    })
    sortDropdown:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    sortDirBtn = OneWoW_GUI:CreateAtlasIconButton(CatMgrUI.rightTopWrapper, {
        atlas = SORT_DIR_ATLAS,
        width = SORT_DIR_BTN_SIZE,
        height = SORT_DIR_BTN_SIZE,
    })
    sortDirBtn:SetPoint("LEFT", sortDropdown, "RIGHT", 6, 0)
    sortDirBtn:SetScript("OnEnter", function(myself) ShowSortDirectionTooltip(myself) end)
    sortDirBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    sortDirBtn:SetScript("OnClick", function(myself)
        if not myself:IsEnabled() then return end
        local mode = catMod.sortMode or "none"
        local controller = GetController()
        if controller and controller.SetCategorySortDescending then
            controller:SetCategorySortDescending(capCatName, not EffectiveDescending(mode, catMod.sortDescending))
        end
    end)
    OneWoW_GUI:AttachFilterMenu(sortDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i, v in ipairs(SORT_OPTIONS) do
                tinsert(items, { text = SORT_LABELS[i], value = v })
            end
            return items
        end,
        getActiveValue = function() return catMod.sortMode or "none" end,
        onSelect = function(value, text)
            sortDropdownText:SetText(text)
            local controller = GetController()
            if controller and controller.SetCategorySortMode then
                controller:SetCategorySortMode(capCatName, value)
            end
        end,
    })
    RefreshPrimarySortDirectionState()
    yPos = yPos - ROW_H

    BuildLabelRow("CAT_SUB_SORT", yPos)
    local currentSubSort = catMod.subSortMode or "none"
    local subSortDropdown, subSortDropdownText = OneWoW_GUI:CreateDropdown(CatMgrUI.rightTopWrapper, {
        width = DROPDOWN_W,
        height = DROPDOWN_H,
        text = LabelFromOptions(SORT_OPTIONS, SORT_LABELS, currentSubSort, 1),
    })
    subSortDropdown:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    subSortDirBtn = OneWoW_GUI:CreateAtlasIconButton(CatMgrUI.rightTopWrapper, {
        atlas = SORT_DIR_ATLAS,
        width = SORT_DIR_BTN_SIZE,
        height = SORT_DIR_BTN_SIZE,
    })
    subSortDirBtn:SetPoint("LEFT", subSortDropdown, "RIGHT", 6, 0)
    subSortDirBtn:SetScript("OnEnter", function(myself) ShowSortDirectionTooltip(myself) end)
    subSortDirBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    subSortDirBtn:SetScript("OnClick", function(myself)
        if not myself:IsEnabled() then return end
        local mode = catMod.subSortMode or "none"
        local controller = GetController()
        if controller and controller.SetCategorySubSortDescending then
            controller:SetCategorySubSortDescending(capCatName, not EffectiveDescending(mode, catMod.subSortDescending))
        end
    end)
    OneWoW_GUI:AttachFilterMenu(subSortDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i, v in ipairs(SORT_OPTIONS) do
                tinsert(items, { text = SORT_LABELS[i], value = v })
            end
            return items
        end,
        getActiveValue = function() return catMod.subSortMode or "none" end,
        onSelect = function(value, text)
            subSortDropdownText:SetText(text)
            local controller = GetController()
            if controller and controller.SetCategorySubSortMode then
                controller:SetCategorySubSortMode(capCatName, value)
            end
        end,
    })
    RefreshSubSortDirectionState()
    yPos = yPos - ROW_H

    BuildLabelRow("GROUP_BY", yPos)
    local currentGroup = catMod.groupBy or "none"
    local groupDropdown, groupDropdownText = OneWoW_GUI:CreateDropdown(CatMgrUI.rightTopWrapper, {
        width = DROPDOWN_W,
        height = DROPDOWN_H,
        text = LabelFromOptions(GROUP_OPTIONS, GROUP_LABELS, currentGroup, 1),
    })
    groupDropdown:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    if currentGroup ~= "none" then
        local groupDesigner = CatMgrUI.CreateDesignControl(CatMgrUI.rightTopWrapper, catMod, "groupIconDesign")
        groupDesigner:SetPoint("TOPLEFT", groupDropdown, "BOTTOMLEFT", 0, -4)
        yPos = yPos - groupDesigner:GetHeight() - 4
    end
    OneWoW_GUI:AttachFilterMenu(groupDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i, v in ipairs(GROUP_OPTIONS) do
                tinsert(items, { text = GROUP_LABELS[i], value = v })
            end
            return items
        end,
        getActiveValue = function() return catMod.groupBy or "none" end,
        onSelect = function(value, text)
            groupDropdownText:SetText(text)
            local controller = GetController()
            if controller and controller.SetCategoryGroupBy then
                controller:SetCategoryGroupBy(capCatName, value)
            end
        end,
    })
    yPos = yPos - ROW_H

    BuildLabelRow("SUB_GROUP_BY", yPos)
    local currentSubGroup = catMod.subGroupBy or "none"
    local subGroupDropdown, subGroupDropdownText = OneWoW_GUI:CreateDropdown(CatMgrUI.rightTopWrapper, {
        width = DROPDOWN_W,
        height = DROPDOWN_H,
        text = LabelFromOptions(GROUP_OPTIONS, GROUP_LABELS, currentSubGroup, 1),
    })
    subGroupDropdown:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    local function RefreshSubGroupState()
        local primary = catMod.groupBy or "none"
        local enabled = primary ~= "none"
        if enabled then
            subGroupDropdown:Enable()
            subGroupDropdownText:SetTextColor(1, 1, 1)
        else
            subGroupDropdown:Disable()
            subGroupDropdownText:SetTextColor(0.5, 0.5, 0.5)
        end
    end
    OneWoW_GUI:AttachFilterMenu(subGroupDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i, v in ipairs(GROUP_OPTIONS) do
                tinsert(items, { text = GROUP_LABELS[i], value = v })
            end
            return items
        end,
        getActiveValue = function() return catMod.subGroupBy or "none" end,
        onSelect = function(value, text)
            subGroupDropdownText:SetText(text)
            local controller = GetController()
            if controller and controller.SetCategorySubGroupBy then
                controller:SetCategorySubGroupBy(capCatName, value)
            end
        end,
    })
    RefreshSubGroupState()
    yPos = yPos - ROW_H

    BuildLabelRow("PRIORITY", yPos)
    local currentPrio = catMod.priority or 0
    local prioDropdown, prioDropdownText = OneWoW_GUI:CreateDropdown(CatMgrUI.rightTopWrapper, {
        width = DROPDOWN_W,
        height = DROPDOWN_H,
        text = LabelFromOptions(PRIORITY_OPTIONS, PRIORITY_LABELS, currentPrio, 3),
    })
    prioDropdown:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    OneWoW_GUI:AttachFilterMenu(prioDropdown, {
        searchable = false,
        buildItems = function()
            local items = {}
            for i, v in ipairs(PRIORITY_OPTIONS) do
                tinsert(items, { text = PRIORITY_LABELS[i], value = v })
            end
            return items
        end,
        getActiveValue = function() return catMod.priority or 0 end,
        onSelect = function(value, text)
            prioDropdownText:SetText(text)
            local controller = GetController()
            if controller and controller.SetCategoryPriority then
                controller:SetCategoryPriority(capCatName, value)
            end
        end,
    })
    yPos = yPos - ROW_H

    BuildLabelRow("COLOR", yPos)
    local colorSwatch = OneWoW_GUI:CreateColorSwatch(CatMgrUI.rightTopWrapper, {
        size = 20,
        getColor = function()
            local hex = catMod.color
            if not hex then return OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY") end
            return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
        end,
        -- Committing rebuilds the category panel, including this swatch.
        onAccept = function(r, g, b)
            local hex = format("%02X%02X%02X", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
            GetController():SetCategoryColor(capCatName, hex)
        end,
    })
    colorSwatch:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)

    local clearColorBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text = L["COLOR_CLEAR"], height = 20 })
    clearColorBtn:SetPoint("LEFT", colorSwatch, "RIGHT", 6, 0)
    clearColorBtn:SetScript("OnClick", function()
        local controller = GetController()
        if controller and controller.ClearCategoryColor then
            controller:ClearCategoryColor(capCatName)
        end
        colorSwatch.refresh()
    end)
    yPos = yPos - ROW_H

    BuildLabelRow("APPLIES_TO", yPos)

    local appliesContainers = {
        { key = "backpack", label = L["APPLIES_BACKPACK"] },
        { key = "character_bank", label = L["APPLIES_CHAR_BANK"] },
        { key = "warband_bank", label = L["APPLIES_WARBAND_BANK"] },
    }
    local appliesX = CONTROL_X
    for _, hc in ipairs(appliesContainers) do
        local isApplied = not (catMod.appliesIn and catMod.appliesIn[hc.key] == false)
        local capKey = hc.key
        local cb = OneWoW_GUI:CreateCheckbox(CatMgrUI.rightTopWrapper, {
            label = hc.label,
            checked = isApplied,
            onClick = function(myself)
                local controller = GetController()
                if controller and controller.SetCategoryAppliesIn then
                    controller:SetCategoryAppliesIn(capCatName, capKey, myself:GetChecked())
                end
            end,
        })
        cb:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", appliesX, yPos + 2)
        appliesX = appliesX + cb:GetMeasuredWidth() + 14
    end
    yPos = yPos - ROW_H

    BuildLabelRow("CAT_FORCE_OWN_LINE", yPos)

    local compactForKey = {
        backpack       = db.global.compactCategories and true or false,
        character_bank = ns.BankController:GetFor("personal", "compactCategories") and true or false,
        warband_bank   = ns.BankController:GetFor("warband", "compactCategories") and true or false,
    }

    local ownLineX = CONTROL_X
    for _, hc in ipairs(appliesContainers) do
        local isApplied = not (catMod.appliesIn and catMod.appliesIn[hc.key] == false)
        local enabled = isApplied and compactForKey[hc.key]
        local capKey = hc.key
        local cb = OneWoW_GUI:CreateCheckbox(CatMgrUI.rightTopWrapper, {
            label = hc.label,
            checked = catMod.forceOwnLine and catMod.forceOwnLine[hc.key] and true or false,
            onClick = function(myself)
                local controller = GetController()
                if controller and controller.SetCategoryForceOwnLine then
                    controller:SetCategoryForceOwnLine(capCatName, capKey, myself:GetChecked())
                end
            end,
        })
        cb:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", ownLineX, yPos + 2)

        if enabled then
            cb:Enable()
            cb.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        else
            cb:Disable()
            cb.label:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        end

        ownLineX = ownLineX + cb:GetMeasuredWidth() + 14
    end
    yPos = yPos - ROW_H

    local div3 = CatMgrUI.rightTopWrapper:CreateTexture(nil, "ARTWORK")
    div3:SetHeight(1)
    div3:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 4, yPos)
    div3:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -4, yPos)
    div3:SetColorTexture(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    yPos = yPos - 8

    local addItemsLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    addItemsLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 10, yPos)
    addItemsLbl:SetText(L["ADDED_ITEMS"])
    addItemsLbl:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY"))
    local sortDrop = OneWoW_GUI:CreateItemListSortDropdown(CatMgrUI.rightTopWrapper, {
        sortKey = "bags:categoryAdded",
        onChange = function()
            CatMgrUI:RefreshRight()
        end,
    })
    sortDrop:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -10, yPos + 2)
    yPos = yPos - 26

    local addDescLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    addDescLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 10, yPos)
    addDescLbl:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -10, yPos)
    addDescLbl:SetJustifyH("LEFT")
    addDescLbl:SetWordWrap(true)
    addDescLbl:SetText(L["ADDED_ITEMS_DESC"])
    addDescLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    yPos = yPos - addDescLbl:GetStringHeight() - 10

    local dropZone = OneWoW_GUI:CreateChromeButton(CatMgrUI.rightTopWrapper, {
        height = 28,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
    })
    dropZone:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 4, yPos)
    dropZone:SetPoint("TOPRIGHT", CatMgrUI.rightTopWrapper, "TOPRIGHT", -4, yPos)
    dropZone:EnableMouse(true)
    dropZone:RegisterForDrag("LeftButton")

    local dropTxt = dropZone:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    dropTxt:SetPoint("CENTER")
    dropTxt:SetText(L["CATEGORY_DRAG_HINT"])
    dropTxt:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))

    dropZone:SetScript("OnEnter", function()
        if GetCursorInfo() == "item" then
            dropZone:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
            dropTxt:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        end
    end)
    dropZone:SetScript("OnLeave", function()
        dropZone:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_TERTIARY"))
        dropTxt:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    end)
    local function handleDrop()
        local cType, itemID = GetCursorInfo()
        if cType == "item" and itemID then
            ClearCursor()
            local controller = GetController()
            if controller then
                local ok, ownerName
                if isCustom and capturedID and controller.AddItemToCategory then
                    ok, ownerName = controller:AddItemToCategory(capturedID, itemID)
                elseif isBuiltin and controller.AddItemToCategory then
                    ok, ownerName = controller:AddItemToCategory(CatMgrUI.selectedCatKey, itemID)
                end
                if ok == false then
                    if ownerName then
                        UIErrorsFrame:AddMessage(format(L["ERR_ITEM_ALREADY_MANUAL_CATEGORY"], ownerName), 1, 0, 0)
                    else
                        UIErrorsFrame:AddMessage(L["ERR_ITEM_ALREADY_MANUAL_CATEGORY_GENERIC"], 1, 0, 0)
                    end
                end
            end
        end
    end
    dropZone:SetScript("OnReceiveDrag", handleDrop)
    dropZone:SetScript("OnMouseUp", function(_, btn) if btn == "LeftButton" then handleDrop() end end)
    yPos = yPos - 44

    local addLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    addLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", LABEL_X, yPos)
    addLbl:SetText(L["CATEGORY_ADD_BY_ID"])
    addLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    local addBox = OneWoW_GUI:CreateEditBox(CatMgrUI.rightTopWrapper, { width=120, height=22 })
    addBox:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", CONTROL_X, yPos + 2)
    local addBtn = OneWoW_GUI:CreateFitTextButton(CatMgrUI.rightTopWrapper, { text=L["ADD_ITEM"], height=22 })
    addBtn:SetPoint("LEFT", addBox, "RIGHT", 6, 0)
    addBtn:SetScript("OnClick", function()
        local text = addBox.GetSearchText and addBox:GetSearchText() or addBox:GetText()
        if not text or text == "" then return end
        local addedItems = {}
        for idStr in text:gmatch("[^%s,;]+") do
            local id = tonumber(idStr)
            if id and id > 0 then
                tinsert(addedItems, id)
            end
        end
        if #addedItems > 0 then
            local controller = GetController()
            if controller and controller.AddItemsToCategory then
                local ok, ownerName = controller:AddItemsToCategory(CatMgrUI.selectedCatKey, addedItems)
                if not ok then
                    if ownerName then
                        UIErrorsFrame:AddMessage(format(L["ERR_ITEM_ALREADY_MANUAL_CATEGORY"], ownerName), 1, 0, 0)
                    else
                        UIErrorsFrame:AddMessage(L["ERR_ITEM_ALREADY_MANUAL_CATEGORY_GENERIC"], 1, 0, 0)
                    end
                end
            end
            addBox:SetText("")
        end
    end)
    yPos = yPos - 28

    local allItems = {}
    if isCustom and catData and catData.items then
        for idStr in pairs(catData.items) do
            local id = tonumber(idStr)
            if id then
                C_Item.RequestLoadItemDataByID(id)
                tinsert(allItems, {
                    id = id,
                    label = C_Item.GetItemNameByID(id) or string.format(L["ITEM_FALLBACK_NAME"], id),
                    isCustom = true,
                })
            end
        end
    end
    if catMod.addedItems then
        for idStr in pairs(catMod.addedItems) do
            local id = tonumber(idStr)
            if id then
                C_Item.RequestLoadItemDataByID(id)
                tinsert(allItems, {
                    id = id,
                    label = C_Item.GetItemNameByID(id) or string.format(L["ITEM_FALLBACK_NAME"], id),
                    isCustom = false,
                })
            end
        end
    end
    OneWoW_GUI:SortItemEntries(allItems, "bags:categoryAdded")

    if #allItems == 0 then
        local emptyLbl = CatMgrUI.rightTopWrapper:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        emptyLbl:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 8, yPos - 8)
        emptyLbl:SetText(L["ADDED_ITEMS_NONE"])
        emptyLbl:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
        yPos = yPos - 28
    else
        for _, itemEntry in ipairs(allItems) do
            local itemID = itemEntry.id
            local row = OneWoW_GUI:CreateFrame(CatMgrUI.rightTopWrapper, {
                height = 26,
                bgColor = "BG_SECONDARY",
                borderColor = "BORDER_SUBTLE",
                shadow = true,
            })
            row:SetPoint("TOPLEFT", CatMgrUI.rightTopWrapper, "TOPLEFT", 0, yPos)
            row:SetPoint("RIGHT", CatMgrUI.rightTopWrapper, "RIGHT", 0, 0)

            local icon = row:CreateTexture(nil, "ARTWORK")
            icon:SetSize(20, 20)
            icon:SetPoint("LEFT", row, "LEFT", 4, 0)
            local tex = C_Item.GetItemIconByID(itemID)
            if tex then icon:SetTexture(tex) end

            local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            nameTxt:SetPoint("LEFT", icon, "RIGHT", 6, 0)
            nameTxt:SetPoint("RIGHT", row, "RIGHT", -72, 0)
            nameTxt:SetJustifyH("LEFT")
            nameTxt:SetText(itemEntry.label or string.format(L["ITEM_FALLBACK_NAME"], itemID))
            nameTxt:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))

            local captItemID = itemID
            local captIsCustom = itemEntry.isCustom
            local remBtn = OneWoW_GUI:CreateFitTextButton(row, { text=L["REMOVE_ITEM"], height=18 })
            remBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
            remBtn:SetScript("OnClick", function()
                local controller = GetController()
                if controller and controller.RemoveItemFromCategory then
                    if captIsCustom and capturedID then
                        controller:RemoveItemFromCategory(capturedID, captItemID)
                    else
                        controller:RemoveItemFromCategory(CatMgrUI.selectedCatKey, captItemID)
                    end
                end
            end)
            yPos = yPos - 28
        end
    end

    local totalH = max(abs(yPos) + 8, 100)
    CatMgrUI.rightTopWrapper:SetHeight(totalH)
    if CatMgrUI.rightScrollFrame then
        CatMgrUI.rightScrollFrame:GetScrollChild():SetHeight(totalH)
    end
end

-- ============================================================
-- Left Panel
-- ============================================================
