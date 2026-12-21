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

function CatMgrUI.ApplySectionHeaderReorderVisual(secRow)
    if not secRow then return end
    ---@diagnostic disable-next-line: undefined-field
    if secRow._catMgrSelected then
        secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
    else
        secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
    end
end

-- Visually collapse the dragged section for the duration of the drag.
-- We hide its member rows one-by-one from the bottom up and slide every frame
-- below the section's tail up by one row-height per step, producing a rollup
-- animation that keeps the scroll list gap-free and always exposes a drop
-- target. CatMgrUI.EndDragCollapse cancels the animation and snaps everything back.
-- On a successful drop the controller's RefreshUI rebuilds the list from
-- scratch and the temporary shift state is discarded naturally.
function CatMgrUI.StopDragDriver()
    if CatMgrUI.dragDriver then
        CatMgrUI.dragDriver:SetScript("OnUpdate", nil)
        CatMgrUI.dragDriver:Hide()
    end
end

function CatMgrUI.ApplyFollowerShift(dy)
    local st = CatMgrUI.dragCollapseState
    if not st or not CatMgrUI.leftWrapper then return end
    for frame, orig in pairs(st.shifted) do
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", CatMgrUI.leftWrapper, "TOPLEFT", orig.origX, -(orig.origY - dy))
        frame:SetPoint("RIGHT",   CatMgrUI.leftWrapper, "RIGHT",   0, 0)
    end
    if CatMgrUI.leftWrapper._catMgrBaseHeight then
        local newH = max(CatMgrUI.leftWrapper._catMgrBaseHeight - dy, 40)
        CatMgrUI.leftWrapper:SetHeight(newH)
        if CatMgrUI.leftScrollFrame then
            CatMgrUI.leftScrollFrame:GetScrollChild():SetHeight(newH)
        end
    end
end

function CatMgrUI.BeginDragCollapse(secRow)
    if CatMgrUI.dragCollapseState then return end
    if not secRow or not CatMgrUI.leftLayoutFrames or not CatMgrUI.leftWrapper then return end
    local members = secRow._catMgrMemberRows
    if not members or #members == 0 then return end
    local tailIdx = secRow._catMgrTailIndex
    if not tailIdx then return end

    local shifted = {}
    for i = tailIdx + 1, #CatMgrUI.leftLayoutFrames do
        local e = CatMgrUI.leftLayoutFrames[i]
        shifted[e.frame] = { origX = e.origX, origY = e.origY }
    end

    CatMgrUI.dragCollapseState = {
        secRow      = secRow,
        members     = members,
        shifted     = shifted,
        nextIdx     = #members,
        hiddenCount = 0,
        stepAccum   = 0,
    }

    if not CatMgrUI.dragDriver then
        CatMgrUI.dragDriver = CreateFrame("Frame")
    end
    CatMgrUI.dragDriver:Show()
    CatMgrUI.dragDriver:SetScript("OnUpdate", function(_, dt)
        local st = CatMgrUI.dragCollapseState
        if not st then
            CatMgrUI.StopDragDriver()
            return
        end
        st.stepAccum = st.stepAccum + dt
        while st.stepAccum >= CatMgrUI.COLLAPSE_STEP_SEC and st.nextIdx > 0 do
            st.stepAccum = st.stepAccum - CatMgrUI.COLLAPSE_STEP_SEC
            local row = st.members[st.nextIdx]
            if row then row:Hide() end
            st.nextIdx = st.nextIdx - 1
            st.hiddenCount = st.hiddenCount + 1
            CatMgrUI.ApplyFollowerShift(st.hiddenCount * 28)
        end
        if st.nextIdx == 0 then
            CatMgrUI.StopDragDriver()
        end
    end)
end

function CatMgrUI.EndDragCollapse()
    CatMgrUI.StopDragDriver()
    if not CatMgrUI.dragCollapseState then return end
    local st = CatMgrUI.dragCollapseState
    CatMgrUI.dragCollapseState = nil

    for frame, orig in pairs(st.shifted) do
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", CatMgrUI.leftWrapper, "TOPLEFT", orig.origX, -orig.origY)
        frame:SetPoint("RIGHT",   CatMgrUI.leftWrapper, "RIGHT",   0, 0)
    end

    local secRow = st.secRow
    if secRow and secRow._catMgrMemberRows then
        for _, r in ipairs(secRow._catMgrMemberRows) do r:Show() end
    end

    if CatMgrUI.leftWrapper and CatMgrUI.leftWrapper._catMgrBaseHeight then
        CatMgrUI.leftWrapper:SetHeight(CatMgrUI.leftWrapper._catMgrBaseHeight)
        if CatMgrUI.leftScrollFrame then
            CatMgrUI.leftScrollFrame:GetScrollChild():SetHeight(CatMgrUI.leftWrapper._catMgrBaseHeight)
        end
    end
end

function CatMgrUI.EnsureSectionReorder()
    if CatMgrUI.sectionReorder then return CatMgrUI.sectionReorder end
    local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
    CatMgrUI.sectionReorder = OneWoW_GUI:CreateReorderDrag({
        getItems = function()
            return CatMgrUI.sectionRowFrames
        end,
        dropIndicator = {
            thickness         = 2,
            horizontalPadding = 4,
            color             = { r, g, b, 1 },
        },
        autoScroll = {
            getFrame = function() return CatMgrUI.leftScrollFrame end,
            edgeZone = 40,
            maxSpeed = 14,
            minSpeed = 2,
        },
        onReorder = function(fromIdx, toIdx, insertBefore)
            local destIdx = insertBefore and toIdx or (toIdx + 1)
            if destIdx > fromIdx then destIdx = destIdx - 1 end
            if destIdx == fromIdx then return end
            local controller = GetController()
            if controller and controller.MoveSectionOrder then
                controller:MoveSectionOrder(fromIdx, destIdx)
            end
        end,
        onPickup = function(secRow)
            ---@diagnostic disable-next-line: undefined-field
            secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_FOCUS"))
            CatMgrUI.BeginDragCollapse(secRow)
        end,
        onRestore = function(secRow)
            CatMgrUI.EndDragCollapse()
            CatMgrUI.ApplySectionHeaderReorderVisual(secRow)
        end,
        onHover = function(secRow)
            ---@diagnostic disable-next-line: undefined-field
            secRow:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        end,
        onUnhover = function(secRow)
            CatMgrUI.ApplySectionHeaderReorderVisual(secRow)
        end,
    })
    return CatMgrUI.sectionReorder
end

-- ============================================================
-- Category drag/drop (intra- and inter-section)
-- ============================================================

function CatMgrUI.RestoreMemberRowBorder(row)
    if not row then return end
    if row._catMgrSelected then
        row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
    else
        row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
    end
end

CatMgrUI.ApplyMemberRowReorderVisual = function(row, picked)
    if not row then return end
    if picked then
        row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_FOCUS"))
    else
        CatMgrUI.RestoreMemberRowBorder(row)
    end
end

CatMgrUI.StopDwellTimer = function()
    CatMgrUI.dwellState = nil
    if CatMgrUI.dwellDriver then CatMgrUI.dwellDriver:Hide() end
end

function CatMgrUI.StartDwellTimer(target)
    if not target then return end
    CatMgrUI.dwellState = {
        sectionID = target._catMgrSectionID,
        startedAt = GetTime(),
        target    = target,
    }
    if not CatMgrUI.dwellDriver then
        CatMgrUI.dwellDriver = CreateFrame("Frame")
        CatMgrUI.dwellDriver:SetScript("OnUpdate", function()
            local st = CatMgrUI.dwellState
            if not st then
                CatMgrUI.dwellDriver:Hide()
                return
            end
            if GetTime() - st.startedAt >= CatMgrUI.CATEGORY_DWELL_EXPAND_SEC then
                local sid = st.sectionID
                local tgt = st.target
                CatMgrUI.dwellState = nil
                CatMgrUI.dwellDriver:Hide()
                if sid and tgt and CatMgrUI.InlineExpandSection then
                    CatMgrUI.InlineExpandSection(sid, tgt)
                end
            end
        end)
    end
    CatMgrUI.dwellDriver:Show()
end

CatMgrUI.ApplyCategoryHoverVisual = function(target, _)
    if not target then return end
    if target._catMgrKind == "header" then
        if CatMgrUI.categoryReorder then CatMgrUI.categoryReorder:SetIndicatorVisible(false) end
        target:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
        target:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        local section = db.global.categorySections[target._catMgrSectionID]
        if section and section.collapsed then
            if not CatMgrUI.dwellState or CatMgrUI.dwellState.target ~= target then
                CatMgrUI.StartDwellTimer(target)
            end
        else
            CatMgrUI.StopDwellTimer()
        end
    else
        if CatMgrUI.categoryReorder then CatMgrUI.categoryReorder:SetIndicatorVisible(true) end
        target:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_SECONDARY"))
        CatMgrUI.StopDwellTimer()
    end
end

CatMgrUI.ClearCategoryHoverVisual = function(target)
    if not target then return end
    if target._catMgrKind == "header" then
        if target._catMgrSelected then
            target:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
            target:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
        else
            target:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_PRIMARY"))
            target:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_DEFAULT"))
        end
    else
        CatMgrUI.RestoreMemberRowBorder(target)
    end
    CatMgrUI.StopDwellTimer()
end

CatMgrUI.EnsureCategoryReorder = function()
    if CatMgrUI.categoryReorder then return CatMgrUI.categoryReorder end
    local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
    CatMgrUI.categoryReorder = OneWoW_GUI:CreateReorderDrag({
        getItems = function()
            return CatMgrUI.categoryRowFrames
        end,
        dropIndicator = {
            thickness         = 2,
            horizontalPadding = 6,
            color             = { r, g, b, 1 },
        },
        autoScroll = {
            getFrame = function() return CatMgrUI.leftScrollFrame end,
            edgeZone = 40,
            maxSpeed = 14,
            minSpeed = 2,
        },
        onPickup = function(row)
            CatMgrUI.ApplyMemberRowReorderVisual(row, true)
        end,
        onRestore = function(row)
            CatMgrUI.ApplyMemberRowReorderVisual(row, false)
            CatMgrUI.StopDwellTimer()
        end,
        onHover = function(target, _, insertBefore)
            CatMgrUI.ApplyCategoryHoverVisual(target, insertBefore)
        end,
        onUnhover = function(target)
            CatMgrUI.ClearCategoryHoverVisual(target)
        end,
        onReorder = function(fromIdx, toIdx, insertBefore)
            local src = CatMgrUI.categoryRowFrames and CatMgrUI.categoryRowFrames[fromIdx]
            local tgt = CatMgrUI.categoryRowFrames and CatMgrUI.categoryRowFrames[toIdx]
            if not src or not tgt or src._catMgrKind ~= "member" then return end
            if tgt == src then return end

            local destSection, destIdx
            if tgt._catMgrKind == "header" then
                destSection = tgt._catMgrSectionID
                destIdx = 1
            else
                destSection = tgt._catMgrSectionID
                destIdx = insertBefore and tgt._catMgrSectionIdx or (tgt._catMgrSectionIdx + 1)
            end
            local controller = GetController()
            if controller and controller.MoveCategoryToSection then
                controller:MoveCategoryToSection(src._catMgrSectionID, src._catMgrSectionIdx,
                                                 destSection, destIdx)
            end
        end,
    })
    return CatMgrUI.categoryReorder
end

CatMgrUI.BuildSectionMemberRows = function(secRow, section, sectionID, startY)
    local customCats = db.global.customCategoriesV2
    local disabled   = db.global.disabledCategories
    local reorder    = CatMgrUI.EnsureCategoryReorder()

    local y = startY
    local cats = section.categories or {}
    for catIdx, catName in ipairs(cats) do
        local isBuiltin = CatMgrUI.BUILTIN_PRIORITY[catName] ~= nil
        local catID = nil
        if not isBuiltin then
            for id, data in pairs(customCats) do
                if data.name == catName then catID = id break end
            end
        end
        local key = isBuiltin and ("builtin:" .. catName) or catID
        if key then
            local isSelCat = (CatMgrUI.selectedCatKey == key)

            local row = OneWoW_GUI:CreateChromeButton(CatMgrUI.leftWrapper, {
                height = OneWoW_GUI:StandardListRowHeight(1),
            })
            row:SetPoint("TOPLEFT", CatMgrUI.leftWrapper, "TOPLEFT", 16, -y)
            row:SetPoint("RIGHT",   CatMgrUI.leftWrapper, "RIGHT",    0, 0)
            ---@diagnostic disable-next-line: param-type-mismatch
            tinsert(CatMgrUI.leftLayoutFrames, { frame = row, origX = 16, origY = y })
            secRow._catMgrTailIndex = #CatMgrUI.leftLayoutFrames
            if isSelCat then
                row:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_ACTIVE"))
                row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            elseif isBuiltin then
                row:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_TERTIARY"))
                row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
            else
                row:SetBackdropColor(OneWoW_GUI:GetThemeColor("BG_SECONDARY"))
                row:SetBackdropBorderColor(OneWoW_GUI:GetThemeColor("BORDER_SUBTLE"))
            end

            row._catMgrKind       = "member"
            row._catMgrSectionID  = sectionID
            row._catMgrSectionIdx = catIdx
            row._catMgrSelected   = isSelCat

            local captEKey = key
            row:SetScript("OnClick", function()
                if reorder:IsActive() then return end
                CatMgrUI.selectedCatKey = captEKey
                CatMgrUI:Refresh()
            end)

            local captName = catName
            local catData = (not isBuiltin and catID) and customCats[catID] or nil
            local originKind, importKind = CategoryOrigin:ResolveCategoryOrigin(isBuiltin, catData)
            local captOriginKey = CategoryOrigin:GetOriginTooltipKey(originKind, importKind, false)
            CatMgrUI.AttachOriginDot(row, originKind, captOriginKey)
            row:SetScript("OnEnter", function(self)
                if reorder:IsActive() then return end
                local locKey = CatMgrUI.BUILTIN_LOCALE_KEYS[captName]
                local displayName = (locKey and OneWoW.Locale:GetOptional(ADDON_NAME, locKey)) or captName
                CatMgrUI.ShowOriginTooltip(self, displayName, captOriginKey, "CATEGORY_REORDER_HINT")
            end)
            row:SetScript("OnLeave", GameTooltip_Hide)

            local nameX = 8
            if catName ~= "Other" then
                local capN2 = catName
                local isDisabled2 = disabled[catName]
                local cb2 = OneWoW_GUI:CreateCheckbox(row, {
                    checked = not isDisabled2,
                    onClick = function(myself)
                        local controller = GetController()
                        if controller and controller.SetCategoryEnabled then
                            controller:SetCategoryEnabled(capN2, myself:GetChecked())
                        end
                    end,
                })
                cb2:SetPoint("LEFT", row, "LEFT", 4, 0)
                nameX = 22
            end

            local locKey2 = CatMgrUI.BUILTIN_LOCALE_KEYS[catName]
            local nTxt = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            local mod = db.global.categoryModifications[catName]
            CatMgrUI.PlaceManagerName(row, nTxt, row, nameX, mod and mod.iconDesign)
            nTxt:SetText((locKey2 and OneWoW.Locale:GetOptional(ADDON_NAME, locKey2)) or catName)
            if isSelCat then
                nTxt:SetTextColor(OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY"))
            else
                nTxt:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            end

            tinsert(secRow._catMgrMemberRows, row)
            ---@diagnostic disable-next-line: param-type-mismatch
            tinsert(CatMgrUI.categoryRowFrames, row)
            reorder:Attach(row)
            y = y + CatMgrUI.MEMBER_ROW_HEIGHT
        end
    end
    return y
end

CatMgrUI.InlineExpandSection = function(sectionID, secRow)
    if not secRow or not CatMgrUI.leftWrapper or not CatMgrUI.leftLayoutFrames then return end
    local section = db.global.categorySections[sectionID]
    if not section or not section.collapsed then return end

    section.collapsed = false

    local tailIdx = secRow._catMgrTailIndex
    if not tailIdx or not CatMgrUI.leftLayoutFrames[tailIdx] then return end
    local headerEntry = CatMgrUI.leftLayoutFrames[tailIdx]

    local trailing = {}
    for i = tailIdx + 1, #CatMgrUI.leftLayoutFrames do
        trailing[#trailing + 1] = CatMgrUI.leftLayoutFrames[i]
        CatMgrUI.leftLayoutFrames[i] = nil
    end

    local startY = headerEntry.origY + CatMgrUI.SECTION_ROW_HEIGHT
    local newEndY = CatMgrUI.BuildSectionMemberRows(secRow, section, sectionID, startY)
    local dy = newEndY - startY
    local addedCount = #CatMgrUI.leftLayoutFrames - tailIdx

    for _, e in ipairs(trailing) do
        e.origY = e.origY + dy
        e.frame:ClearAllPoints()
        e.frame:SetPoint("TOPLEFT", CatMgrUI.leftWrapper, "TOPLEFT", e.origX, -e.origY)
        e.frame:SetPoint("RIGHT",   CatMgrUI.leftWrapper, "RIGHT",   0, 0)
        tinsert(CatMgrUI.leftLayoutFrames, e)
    end

    if CatMgrUI.sectionRowFrames then
        for i = 1, #CatMgrUI.sectionRowFrames do
            local otherRow = CatMgrUI.sectionRowFrames[i]
            if otherRow ~= secRow and otherRow._catMgrTailIndex and otherRow._catMgrTailIndex > tailIdx then
                otherRow._catMgrTailIndex = otherRow._catMgrTailIndex + addedCount
            end
        end
    end

    local newH = (CatMgrUI.leftWrapper._catMgrBaseHeight or CatMgrUI.leftWrapper:GetHeight()) + dy
    CatMgrUI.leftWrapper._catMgrBaseHeight = newH
    CatMgrUI.leftWrapper:SetHeight(newH)
    if CatMgrUI.leftScrollFrame then
        CatMgrUI.leftScrollFrame:GetScrollChild():SetHeight(newH)
    end

    if secRow._catMgrCollapseTex then
        secRow._catMgrCollapseTex:SetAtlas("uitools-icon-chevron-down")
    end
end

-- ============================================================
-- Name / confirm dialogs
-- ============================================================

local namePrompt

local function EnsureNamePrompt()
    if namePrompt then return namePrompt end
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_BagsCatMgrName",
        title = "",
        width = 380,
        height = 156,
        movable = false,
        escClose = true,
        buttons = {
            {
                text = OKAY,
                onClick = function(frame)
                    if namePrompt and namePrompt._onAccept then
                        namePrompt._onAccept(frame)
                    end
                end,
            },
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
        },
    }, function(built)
        built.hint = OneWoW_GUI:CreateFS(built.contentFrame, 12)
        built.hint:SetPoint("TOPLEFT", built.contentFrame, "TOPLEFT", 15, -12)
        built.hint:SetPoint("TOPRIGHT", built.contentFrame, "TOPRIGHT", -15, -12)
        built.hint:SetJustifyH("LEFT")
        built.hint:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(built.hint, "text", "TEXT_SECONDARY")
        built.editBox = OneWoW_GUI:CreateEditBox(built.contentFrame, { height = 24 })
        built.editBox:SetPoint("TOPLEFT", built.contentFrame, "TOPLEFT", 15, -48)
        built.editBox:SetPoint("TOPRIGHT", built.contentFrame, "TOPRIGHT", -15, -48)
        built.editBox:SetScript("OnEnterPressed", function()
            if namePrompt and namePrompt._onAccept then
                namePrompt._onAccept(built.frame)
            end
        end)
        built.editBox:SetScript("OnEscapePressed", function(myself)
            myself:ClearFocus()
            built.frame:Hide()
        end)
    end)
    namePrompt = result
    return result
end

local function ShowNamePrompt(title, hint, acceptText, initial, onAccept)
    local prompt = EnsureNamePrompt()
    if prompt.titleBar and prompt.titleBar._titleText then
        prompt.titleBar._titleText:SetText(title)
    end
    prompt.hint:SetText(hint)
    prompt.buttons[1]:SetFitText(acceptText)
    prompt._onAccept = onAccept
    prompt.editBox:SetText(initial or "")
    prompt.frame:Show()
    prompt.editBox:SetFocus()
    prompt.editBox:HighlightText()
end

function CatMgrUI.ShowCreateCategoryDialog(prefill)
    ShowNamePrompt(L["NEW_CATEGORY"], L["CATEGORY_CREATE_ENTER"], L["CREATE"], prefill or "", function(frame)
        local name = strtrim(namePrompt.editBox:GetSearchText() or "")
        if name == "" then return end
        local controller = GetController()
        if not controller or not controller.CreateCategory then return end
        local prevSel = CatMgrUI.selectedCatKey
        local id, err = controller:CreateCategory(name)
        if not id then
            if err then
                UIErrorsFrame:AddMessage(L[err], 1, 0, 0)
            end
            namePrompt.editBox:SetText(name)
            namePrompt.editBox:SetFocus()
            return
        end
        frame:Hide()
        CatMgrUI.selectedCatKey = id
        local g = GetDB().global
        local secId = prevSel and prevSel:match("^section:(.+)$")
        if secId then
            controller:SetSectionMembership(secId, name, true)
        else
            local anchorName = nil
            if prevSel and prevSel:sub(1, 8) == "builtin:" then
                anchorName = prevSel:sub(9)
            elseif prevSel and g.customCategoriesV2[prevSel] then
                anchorName = strtrim(g.customCategoriesV2[prevSel].name or "")
                if anchorName == "" then anchorName = nil end
            end
            local placedAfterRow = false
            if anchorName then
                local sid, idx = controller:FindSectionIndexForCategoryName(anchorName)
                if sid and idx then
                    controller:SetSectionMembership(sid, name, true, idx + 1)
                    placedAfterRow = true
                end
            end
            if not placedAfterRow and g.categorySections[SD.SEC_ONEWOW_BAGS] then
                SD:SyncOnewowSectionCategories(g)
                controller:RefreshUI()
            end
        end
    end)
end

function CatMgrUI.ShowRenameCategoryDialog(catID, prefill)
    local cat = catID and db.global.customCategoriesV2[catID]
    ShowNamePrompt(L["RENAME"], L["CATEGORY_RENAME_ENTER"], L["RENAME"], prefill or (cat and cat.name) or "", function(frame)
        local name = strtrim(namePrompt.editBox:GetSearchText() or "")
        if name == "" or not catID then return end
        local controller = GetController()
        if not controller or not controller.RenameCategory then return end
        frame:Hide()

        -- A rename keeps the old name working, so this normally confirms nothing
        -- and runs straight through. The exceptions are taking back a name
        -- another category retired, and the per-entry cap dropping the oldest
        -- former name to make room; both silently change what stored text means.
        OneWoW_GUI:ConfirmCatalogRenameById("category", catID, name, function()
            local ok, err = controller:RenameCategory(catID, name)
            if ok then return end
            if err then
                UIErrorsFrame:AddMessage(L[err], 1, 0, 0)
            end
            CatMgrUI.ShowRenameCategoryDialog(catID, name)
        end)
    end)
end

-- Deleting a category also removes the name every CATEGORY(...) in the suite
-- resolves through, so the confirmation is the shared catalog dialog rather than
-- a StaticPopup: a reference list is a structured thing, and a StaticPopup
-- centre-justifies it into an unreadable block. The category's own question
-- leads, because losing the items is a cost the reference report does not cover.
function CatMgrUI.ConfirmDeleteCategory(catKey, catName)
    if not catKey then return end
    OneWoW_GUI:ConfirmCatalogDeleteById("category", catKey, function()
        local controller = GetController()
        if controller and controller.DeleteCategory then
            controller:DeleteCategory(catKey)
        end
        if CatMgrUI.selectedCatKey == catKey then CatMgrUI.selectedCatKey = nil end
    end, {
        prompt = L["CATEGORY_DELETE_CONFIRM"]:format(catName or ""),
        -- The delete removes the category's manual item assignments along with
        -- the rule. Said explicitly because the dialog lists references directly
        -- below, and a reader scanning it should not take that list for a list
        -- of things about to be destroyed.
        note = L["CATEGORY_DELETE_ITEMS_NOTE"],
        proceedText = DELETE,
    })
end

function CatMgrUI.ShowCreateSectionDialog(prefill)
    ShowNamePrompt(L["SECTION_CREATE"], L["SECTION_CREATE_ENTER"], L["CREATE"], prefill or "", function(frame)
        local name = strtrim(namePrompt.editBox:GetSearchText() or "")
        if name == "" then return end
        local controller = GetController()
        if not controller or not controller.CreateSection then return end
        local id, err = controller:CreateSection(name)
        if not id then
            if err then
                UIErrorsFrame:AddMessage(L[err], 1, 0, 0)
            end
            namePrompt.editBox:SetText(name)
            namePrompt.editBox:SetFocus()
            return
        end
        frame:Hide()
        CatMgrUI.selectedCatKey = "section:" .. id
    end)
end

function CatMgrUI.ShowRenameSectionDialog(sectionID, prefill)
    local sec = sectionID and db.global.categorySections[sectionID]
    ShowNamePrompt(L["RENAME"], L["SECTION_RENAME_ENTER"], L["RENAME"], prefill or (sec and sec.name) or "", function(frame)
        local name = strtrim(namePrompt.editBox:GetSearchText() or "")
        if name == "" or not sectionID then return end
        local controller = GetController()
        if not controller or not controller.RenameSection then return end
        local ok, err = controller:RenameSection(sectionID, name)
        if not ok then
            if err then
                UIErrorsFrame:AddMessage(L[err], 1, 0, 0)
            end
            namePrompt.editBox:SetText(name)
            namePrompt.editBox:SetFocus()
            return
        end
        frame:Hide()
    end)
end

function CatMgrUI.ShowDeleteSectionDialog(sectionID)
    if not sectionID then return end
    if not CatMgrUI._deleteSectionConfirm then
        CatMgrUI._deleteSectionConfirm = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_BagsDeleteSection",
            title = DELETE,
            message = L["SECTION_DELETE_CONFIRM"],
            buttons = {
                {
                    text = DELETE,
                    danger = true,
                    onClick = function(dialog)
                        dialog:Hide()
                        local id = dialog._sectionID
                        if not id then return end
                        local controller = GetController()
                        if controller and controller.DeleteSection then
                            controller:DeleteSection(id)
                        end
                        if CatMgrUI.selectedCatKey == ("section:" .. id) then
                            CatMgrUI.selectedCatKey = nil
                        end
                    end,
                },
                { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
            },
        })
    end
    CatMgrUI._deleteSectionConfirm.frame._sectionID = sectionID
    CatMgrUI._deleteSectionConfirm.frame:Show()
end

-- ============================================================
-- Right Panel
-- ============================================================

function CatMgrUI.SetEditBoxValue(box, value)
    if value and value ~= "" then
        box:SetText(value)
        box:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    else
        box:SetText(box.placeholderText or "")
        box:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
    end
end

function CatMgrUI.MakeEditBoxWithSave(parent, opts, getValue, setValue)
    local box = OneWoW_GUI:CreateEditBox(parent, opts)
    CatMgrUI.SetEditBoxValue(box, getValue())
    local function Save(self)
        local val = self.GetSearchText and self:GetSearchText() or self:GetText()
        if val == self.placeholderText then val = "" end
        setValue((val ~= "") and val or nil)
    end
    box:SetScript("OnEnterPressed", function(self) Save(self); self:ClearFocus() end)
    box:SetScript("OnEscapePressed", function(self) CatMgrUI.SetEditBoxValue(self, getValue()); self:ClearFocus() end)
    box:HookScript("OnEditFocusLost", function(self)
        local val = self.GetSearchText and self:GetSearchText() or self:GetText()
        if val == self.placeholderText then val = "" end
        if val ~= (getValue() or "") then Save(self) end
    end)
    box:HookScript("OnEditFocusGained", function(self)
        local cur = getValue()
        if cur and cur ~= "" then
            self:SetText(cur)
            self:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            self:HighlightText()
        end
    end)
    return box
end
