local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI

ns.UI = ns.UI or {}

local TABLE_ID = "AltTracker.professions"
-- Initial sizes until a font string has width. Live height is the text plus inset.
local HEADER_FALLBACK = 26
local ROW_FALLBACK = 32
local HEADER_PAD = 16
local ROW_PAD = 16
local ROW_GAP = 2

local headerHeight = HEADER_FALLBACK
local rowHeight = ROW_FALLBACK
local syncing = false
local applying = false
local reopenKey = nil

local currentSortColumn = nil
local currentSortAscending = true
local characterRows = {}

local GEAR_SLOTS = {
    { slot = "Primary1", accessories = 2 },
    { slot = "Primary2", accessories = 2 },
    { slot = "Cooking", accessories = 1 },
    { slot = "Fishing", accessories = 0 },
}

local SKILL_SLOT = {
    primary1 = "Primary1",
    primary2 = "Primary2",
    cooking = "Cooking",
    fishing = "Fishing",
    archeology = "Archaeology",
}

local CONC_SLOT = {
    conc1 = "Primary1",
    conc2 = "Primary2",
}

local CONCENTRATION_RATE = 1 / 360

local function SavedColumnKeys()
    local keys = ns.db and ns.db.global and ns.db.global.professionColumns
    if type(keys) == "table" and #keys > 0 then
        return keys
    end
end

local function SaveColumnKeys(tab, keys)
    tab.columnKeys = keys
    if ns.db and ns.db.global then
        ns.db.global.professionColumns = keys
    end
end

local function ColumnKeys(cols)
    local keys = {}
    for i = 1, #cols do
        keys[i] = cols[i].key
    end
    return keys
end

local function CopyCol(col)
    return {
        key = col.key,
        label = col.label,
        width = col.width,
        minWidth = col.minWidth or col.width,
        fixed = col.fixed,
        align = col.align,
        sortable = col.sortable,
        flexWeight = col.flexWeight,
        ttTitle = col.ttTitle,
        ttDesc = col.ttDesc,
        headerIcon = col.headerIcon,
        headerIconAtlas = col.headerIconAtlas,
        headerIconSize = col.headerIconSize,
        dungData = col.dungData,
        raidData = col.raidData,
        currencyData = col.currencyData,
    }
end

local function DefForKey(key, byKey)
    if byKey[key] then
        return byKey[key]
    end
    if key == "expand" then
        return ns.Fields:ColumnDef("expand")
    end
    local def = ns.Fields:Get(key)
    if def and ns.Fields:Runs(def) then
        return ns.Fields:ColumnDef(key)
    end
end

local function ResolveColumns(catalog, savedKeys)
    ns.Fields:RegisterRosterColumns()
    local byKey = {}
    for i = 1, #catalog do
        byKey[catalog[i].key] = catalog[i]
    end
    local source = savedKeys
    if type(source) ~= "table" or #source == 0 then
        source = {}
        for i = 1, #catalog do
            source[i] = catalog[i].key
        end
    end
    local out = {}
    local seen = {}
    for i = 1, #source do
        local def = DefForKey(source[i], byKey)
        if def and not seen[def.key] then
            out[#out + 1] = CopyCol(def)
            seen[def.key] = true
        end
    end
    if not seen.expand then
        local expandDef = DefForKey("expand", byKey)
        if expandDef then
            tinsert(out, 1, CopyCol(expandDef))
            seen.expand = true
        end
    end
    if not seen.name then
        local nameDef = DefForKey("name", byKey)
        if nameDef then
            local at = 1
            for i = 1, #out do
                if out[i].key == "expand" or out[i].align == "icon" then
                    at = i + 1
                end
            end
            tinsert(out, at, CopyCol(nameDef))
        end
    end
    if #out == 0 and savedKeys ~= nil then
        return ResolveColumns(catalog, nil)
    end
    return out
end

local function IdsWithoutExpand(tab)
    local keys = {}
    local cols = tab.columnsConfig or {}
    for i = 1, #cols do
        if cols[i].key ~= "expand" then
            keys[#keys + 1] = cols[i].key
        end
    end
    return keys
end

local function ExpandIndex(tab)
    local cols = tab.columnsConfig or {}
    for i = 1, #cols do
        if cols[i].key == "expand" then
            return i
        end
    end
    return 1
end

local function KeysFromMenu(tab, ids)
    local expandAt = ExpandIndex(tab)
    local keys = {}
    for i = 1, #ids do
        keys[i] = ids[i]
    end
    if expandAt < 1 then
        expandAt = 1
    end
    if expandAt > #keys + 1 then
        expandAt = #keys + 1
    end
    tinsert(keys, expandAt, "expand")
    local hasName = false
    for i = 1, #keys do
        if keys[i] == "name" then
            hasName = true
            break
        end
    end
    if not hasName then
        local at = expandAt + 1
        if at > #keys + 1 then
            at = #keys + 1
        end
        tinsert(keys, at, "name")
    end
    return keys
end

local function DefaultColumns()
    return ns.UI.ColumnsForFlavor({
        {key = "expand", label = "", width = 25, fixed = true, align = "icon", sortable = false, ttTitle = L["TT_COL_EXPAND"], ttDesc = L["TT_COL_EXPAND_DESC"]},
        {key = "star", label = "", width = 30, fixed = true, align = "icon", sortable = false, ttTitle = L["TT_COL_STAR"], ttDesc = L["TT_COL_STAR_DESC"]},
        {key = "faction", label = L["COL_FACTION"], width = 25, fixed = true, align = "icon", sortable = false, ttTitle = FACTION, ttDesc = L["PROF_TT_FACTION_DESC"]},
        {key = "mail", label = L["COL_MAIL"], width = 35, fixed = true, align = "icon", sortable = false, ttTitle = L["MAIL"], ttDesc = L["PROF_TT_MAIL_DESC"]},
        {key = "name", label = CHARACTER, width = 135, fixed = false, align = "left", ttTitle = CHARACTER, ttDesc = L["PROF_TT_CHAR_NAME_DESC"]},
        {key = "level", label = L["COL_LEVEL"], width = 40, fixed = true, align = "center", ttTitle = LEVEL, ttDesc = L["PROF_TT_CHAR_LEVEL_DESC"]},
        {key = "primary1", label = L["PROF_COL_PRIMARY_1"], width = 90, fixed = false, align = "left", ttTitle = L["PROF_COL_PRIMARY_1"], ttDesc = L["PROF_TT_PRIMARY_1_DESC"]},
        {key = "conc1", games = { "retail" }, label = L["PROF_COL_CONC"], width = 40, fixed = true, align = "center", ttTitle = L["PROF_COL_CONC"], ttDesc = L["PROF_TT_CONC_DESC"]},
        {key = "primary2", label = L["PROF_COL_PRIMARY_2"], width = 90, fixed = false, align = "left", ttTitle = L["PROF_COL_PRIMARY_2"], ttDesc = L["PROF_TT_PRIMARY_2_DESC"]},
        {key = "conc2", games = { "retail" }, label = L["PROF_COL_CONC"], width = 40, fixed = true, align = "center", ttTitle = L["PROF_COL_CONC"], ttDesc = L["PROF_TT_CONC_DESC"]},
        {key = "cooking", label = L["PROF_COL_COOKING"], width = 60, fixed = false, align = "center", ttTitle = L["PROF_COL_COOKING"], ttDesc = L["PROF_TT_COOKING_DESC"]},
        {key = "fishing", label = L["PROF_COL_FISHING"], width = 60, fixed = false, align = "center", ttTitle = L["PROF_COL_FISHING"], ttDesc = L["PROF_TT_FISHING_DESC"]},
        {key = "archeology", games = { "retail" }, label = L["PROF_COL_ARCHEOLOGY"], width = 80, fixed = false, align = "center", ttTitle = L["PROF_COL_ARCHEOLOGY"], ttDesc = L["PROF_TT_ARCHAEOLOGY_DESC"]},
        {key = "gear", games = { "retail" }, label = L["PROF_COL_GEAR"], width = 50, fixed = false, align = "left", ttTitle = L["PROF_COL_GEAR"], ttDesc = L["PROF_TT_GEAR_DESC"]},
    })
end

local function OnHeaderCreate(btn, col)
    if btn.text then
        btn.text:SetWordWrap(false)
    end
    if col.key == "expand" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("CENTER")
        icon:SetAtlas("Gamepad_Rev_Plus_64")
        btn.icon = icon
        if btn.text then btn.text:SetText("") end
    elseif col.key == "faction" then
        if btn.text then btn.text:SetText("") end
    elseif col.key == "mail" then
        local mail = OneWoW_GUI:CreateMailIcon(btn, { size = 12, plain = true })
        mail:SetPoint("CENTER")
        btn.icon = mail
        if btn.text then btn.text:SetText("") end
    elseif col.key == "star" then
        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(12, 12)
        icon:SetPoint("CENTER")
        OneWoW_GUI:SetFavoriteAtlasTexture(icon)
        btn.icon = icon
        if btn.text then btn.text:SetText("") end
    end
    local custom = col.key and OneWoW_GUI:ColumnTitle(TABLE_ID, col.key)
    if custom and custom ~= "" then
        if btn.text then
            btn.text:SetText(custom)
        end
        if btn.icon then
            btn.icon:Hide()
        end
    end
end

local function ApplyNameLabel(tab)
    local cols = tab.columnsConfig
    if not cols then
        return
    end
    local label = (ns.Fields:NameStyle() == "nameSmall") and L["COL_NAME_SMALL"] or CHARACTER
    for i = 1, #cols do
        if cols[i].key == "name" then
            cols[i].label = label
        end
    end
    if tab.dataTable then
        tab.dataTable:ApplyColumnTitles()
    end
end

local function MeasureColumns(tab, allChars)
    local cols = tab.columnsConfig
    if not cols then
        return
    end
    local nameCol, serverCol
    for i = 1, #cols do
        if cols[i].key == "name" then
            nameCol = cols[i]
        elseif cols[i].key == "server" then
            serverCol = cols[i]
        end
    end
    local maxName = nameCol and (nameCol.width or 135) or 0
    local maxServer = serverCol and (serverCol.width or 90) or 0
    for i = 1, #allChars do
        local info = allChars[i]
        if nameCol then
            local w = ns.UI.RosterNameWidth(info.key, info.data) + 16
            if w > maxName then
                maxName = w
            end
        end
        if serverCol then
            local text = ns.Fields:Text("server", info.key, info.data)
            local w = OneWoW_GUI:MeasureStringWidth(text, 12) + 12
            if w > maxServer then
                maxServer = w
            end
        end
    end
    if nameCol then
        nameCol.minWidth = maxName
    end
    if serverCol then
        serverCol.minWidth = maxServer
    end
end

local function GetSkillColor(current, max)
    local percent = max > 0 and (current / max * 100) or 0
    if percent >= 100 then
        return 0.30, 0.69, 0.31
    elseif percent >= 75 then
        return 0, 0.74, 0.83
    elseif percent >= 50 then
        return 1, 0.84, 0
    end
    return 1, 0.34, 0.13
end

local function GetEstimatedConcentration(concData)
    if not concData or not concData.value then
        return nil
    end
    local timeSince = time() - (concData.ts or time())
    local estimated = math.min(concData.max or 0, math.floor(concData.value + (timeSince * CONCENTRATION_RATE)))
    return estimated, concData.max or 0, concData.value, concData.ts or time()
end

local function AttachTooltip(region, fill)
    region:EnableMouse(true)
    region:SetScript("OnEnter", function(self)
        fill(self)
    end)
    region:SetScript("OnLeave", GameTooltip_Hide)
end

local function CreateHitButton(parent, anchor, options)
    local btn = OneWoW_GUI:CreateChromeButton(parent, {
        chrome = false,
        clicks = options.onClick and { "AnyUp" } or nil,
        onClick = options.onClick,
        onEnter = options.onEnter,
        onLeave = options.onLeave,
    })
    btn:SetAllPoints(anchor)
    return btn
end

local function ProfessionSlot(prof)
    return "alttracker:profession:" .. (prof.skillLine or ("legacy:" .. prof.name))
end

local function RememberExpanded()
    for i = 1, #characterRows do
        if characterRows[i].isExpanded then
            reopenKey = characterRows[i].charKey
            return
        end
    end
end

local function EditCellIcon(frame, slot, tab, align)
    frame:SetScript("OnMouseUp", function(_, button)
        if button ~= "RightButton" then return end
        OneWoW_GUI:ShowIconSlotPicker(slot, {
            allowClear = true,
            onAccept = function()
                RememberExpanded()
                ns.UI.RefreshProfessionsTab(tab)
            end,
        })
    end)
    local design = OneWoW_GUI:GetIconSlot(slot)
    if not design then return end
    local canvas = OneWoW_GUI:ApplyIconDesign(frame, design, 14, nil, false)
    if not canvas then return end
    local text = frame.text
    text:ClearAllPoints()
    if align == "center" then
        text:SetPoint("CENTER", frame, "CENTER", 9, 0)
    elseif align == "right" then
        text:SetPoint("RIGHT", frame, "RIGHT")
    else
        text:SetPoint("LEFT", frame, "LEFT", 18, 0)
    end
    canvas:ClearAllPoints()
    canvas:SetPoint("RIGHT", text, "LEFT", -4, 0)
    frame.iconWidth = 18
    return canvas
end

local function AddConcentrationTooltip(frame, concData, profName)
    AttachTooltip(frame, function(self)
        local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(profName or L["PROF_COL_CONC"], pr, pg, pb)
        if concData and concData.value then
            local current, max = GetEstimatedConcentration(concData)
            local r, g, b = GetSkillColor(current, max)
            GameTooltip:AddDoubleLine(L["SEASON_CURRENT"], string.format("%d / %d", current, max), pr, pg, pb, r, g, b)
            if current < max then
                local remaining = (max - current) / CONCENTRATION_RATE
                GameTooltip:AddDoubleLine(L["PROF_TT_CONC_TIME_TO_FULL"], SecondsToTime(remaining), pr, pg, pb, sr, sg, sb)
            else
                GameTooltip:AddDoubleLine(L["PROF_TT_CONC_TIME_TO_FULL"], L["PROF_TT_CONC_FULL"], pr, pg, pb, r, g, b)
            end
        else
            GameTooltip:AddLine(L["PROF_TT_CONC_NO_DATA"], mr, mg, mb, true)
        end
        GameTooltip:AddLine(L["RIGHT_CLICK_FOR_MORE_OPTIONS"] .. ": " .. L["ICON_DESIGNER"], sr, sg, sb)
        GameTooltip:Show()
    end)
end

local function AddProfessionTooltip(frame, profData, profRecipes)
    if not profData or not profData.name then
        return
    end
    AttachTooltip(frame, function(self)
        local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
        local sr, sg, sb = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        local mr, mg, mb = OneWoW_GUI:GetThemeColor("TEXT_MUTED")
        local ar, ag, ab = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(profData.name, pr, pg, pb)

        local totalCurrent = profData.currentSkill or 0
        local totalMax = profData.maxSkill or 0
        local expansionData = profData.expansions or {}

        if #expansionData > 0 then
            totalCurrent = 0
            totalMax = 0
            for _, expansion in ipairs(expansionData) do
                totalCurrent = totalCurrent + (expansion.currentSkill or 0)
                totalMax = totalMax + (expansion.maxSkill or 0)
            end
        end

        local r, g, b = GetSkillColor(totalCurrent, totalMax)
        GameTooltip:AddLine(" ")
        GameTooltip:AddDoubleLine(L["PROF_LABEL_TOTAL_SKILL"], string.format("%d / %d", totalCurrent, totalMax), pr, pg, pb, r, g, b)

        if #expansionData > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["PROF_LABEL_BY_EXPANSION"], ar, ag, ab)

            for _, expansion in ipairs(expansionData) do
                local curSkill = expansion.currentSkill or 0
                local maxSkill = expansion.maxSkill or 0
                local expR, expG, expB = GetSkillColor(curSkill, maxSkill)
                GameTooltip:AddDoubleLine(
                    expansion.name or UNKNOWN,
                    string.format("%d / %d", curSkill, maxSkill),
                    pr, pg, pb,
                    expR, expG, expB
                )
            end
        end

        if profRecipes and type(profRecipes) == "table" then
            local totalRecipes = 0
            local totalLearned = 0
            for _, expData in pairs(profRecipes) do
                if type(expData) == "table" then
                    totalRecipes = totalRecipes + (expData.totalRecipes or 0)
                    totalLearned = totalLearned + (expData.learnedRecipes or 0)
                end
            end

            if totalRecipes > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(string.format(L["PROF_RECIPES_FORMAT"], totalLearned, totalRecipes), sr, sg, sb)
            end
        end

        if #expansionData == 0 and (not profRecipes or not next(profRecipes)) then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L["PROF_NO_EXPANSION_DATA"], sr, sg, sb)
            GameTooltip:AddLine(L["PROF_OPEN_TO_SCAN"], mr, mg, mb)
        end

        GameTooltip:AddLine(L["RIGHT_CLICK_FOR_MORE_OPTIONS"] .. ": " .. L["ICON_DESIGNER"], sr, sg, sb)
        GameTooltip:Show()
    end)
end

local function GetTotalSkill(profData)
    return ns.Fields.ProfessionSkill(profData)
end

local function GearCounts(professions, equipment)
    local equipped, total = 0, 0
    for i = 1, #GEAR_SLOTS do
        local spec = GEAR_SLOTS[i]
        local prof = professions and professions[spec.slot]
        if prof and prof.name then
            local row = equipment and equipment[prof.name]
            total = total + 1 + spec.accessories
            if row and row.tool then
                equipped = equipped + 1
            end
            if spec.accessories >= 1 and row and row.accessory1 then
                equipped = equipped + 1
            end
            if spec.accessories >= 2 and row and row.accessory2 then
                equipped = equipped + 1
            end
        end
    end
    return equipped, total
end

local function BuildExpandedPanels(ef, data, row)
    local grid = OneWoW_GUI:CreateExpandedPanelGrid(ef)

    local shiftHeld = IsShiftKeyDown()
    ef._renderedShift = shiftHeld

    if row and not ef._shiftWatcherHooked then
        ef._shiftWatcherHooked = true
        ef:RegisterEvent("MODIFIER_STATE_CHANGED")
        ef:SetScript("OnEvent", function(self, event, key)
            if event ~= "MODIFIER_STATE_CHANGED" then
                return
            end
            if key ~= "LSHIFT" and key ~= "RSHIFT" then
                return
            end
            if not self:IsShown() then
                return
            end
            if IsShiftKeyDown() ~= self._renderedShift then
                row:RefreshDetails()
            end
        end)
    end

    local professions = data.professions
    local professionEquipment = data.professionEquipment
    local recipeProgress = data.recipeProgress or {}

    local hasProfessions = false
    if professions then
        for _, profData in pairs(professions) do
            if profData and profData.name and profData.name ~= "" then
                hasProfessions = true
                break
            end
        end
    end

    if not hasProfessions then
        local p1 = grid:AddPanel(L["PROF_EXPANDED_PROFESSIONS"])
        grid:AddLine(p1, L["PROF_NO_PROFESSIONS_LEARNED"], "TEXT_SECONDARY")
        grid:Finish()
        return
    end

    local pSkills = grid:AddPanel(L["PROF_EXPANDED_PROFESSIONS"])
    local pEquip = grid:AddPanel(L["PROF_EXPANDED_EQUIPMENT"])
    local pRecipes = grid:AddPanel(L["PROF_EXPANDED_RECIPE_DATA"])

    local isCurrentPlayer = (data.charKey == OneWoW_GUI:GetCharacterKey())

    local function MakeProfClickable(fs, panel, profData)
        if not fs or not isCurrentPlayer or not profData or not profData.skillLine then
            return
        end
        CreateHitButton(panel, fs, {
            onClick = function()
                if OneWoW.Restriction.IsProtectedActionBlocked() then
                    return
                end
                C_TradeSkillUI.OpenTradeSkill(profData.skillLine)
            end,
            onEnter = function(self)
                local pr, pg, pb = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
                local ar, ag, ab = OneWoW_GUI:GetThemeColor("TEXT_ACCENT")
                GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
                GameTooltip:SetText(profData.name, pr, pg, pb)
                GameTooltip:AddLine(L["PROF_CLICK_TO_OPEN"], ar, ag, ab)
                GameTooltip:Show()
            end,
            onLeave = GameTooltip_Hide,
        })
    end

    local function AddProfessionName(panel, profData)
        local prefix = ns.ProfessionData:GetProfIconMarkup(profData, 16, 16) .. " "
        local nameFS = ns.UI.AddRosterDetailLine(grid, panel, ProfessionSlot(profData), profData.name, nil, prefix)
        MakeProfClickable(nameFS, panel, profData)
    end

    local function AddSkillLines(profData)
        if not profData or not profData.name then
            return
        end
        AddProfessionName(pSkills, profData)
        local totalCurrent, totalMax = GetTotalSkill(profData)
        local r, g, b = GetSkillColor(totalCurrent, totalMax)
        grid:AddLine(pSkills, "  " .. L["PROF_LABEL_SKILL"] .. " " .. string.format("%d / %d", totalCurrent, totalMax), {r, g, b})
        local hasExpansions = profData.expansions and #profData.expansions > 0
        if hasExpansions and shiftHeld then
            for _, expansion in ipairs(profData.expansions) do
                local curSkill = expansion.currentSkill or 0
                local maxSkill = expansion.maxSkill or 0
                local er, eg, eb = GetSkillColor(curSkill, maxSkill)
                grid:AddLine(pSkills, "    " .. (expansion.name or UNKNOWN) .. ": " .. string.format("%d / %d", curSkill, maxSkill), {er, eg, eb})
            end
        elseif hasExpansions then
            grid:AddLine(pSkills, "  " .. L["PROF_SHIFT_FOR_EXPANSION"], "TEXT_SECONDARY")
        end
        grid:AddLine(pSkills, " ")
    end

    local function AddEquipLink(panel, label, itemData)
        local display = itemData.itemLink or itemData.itemName or UNKNOWN
        local fs = grid:AddLine(panel, "  " .. label .. " " .. display)
        if itemData.itemLink then
            CreateHitButton(panel, fs, {
                onEnter = function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
                    GameTooltip:SetHyperlink(itemData.itemLink)
                    GameTooltip:Show()
                end,
                onLeave = GameTooltip_Hide,
            })
        end
    end

    local function AddEquipmentLines(profData)
        if not profData or not profData.name then
            return
        end
        AddProfessionName(pEquip, profData)

        local profEquipData = professionEquipment and professionEquipment[profData.name]

        if profData.name ~= "Fishing" and profData.name ~= "Archaeology" then
            local accLabelText = (profData.name == "Cooking") and L["PROF_LABEL_ACC"] or L["PROF_LABEL_ACC_1"]
            if profEquipData and profEquipData.accessory1 then
                AddEquipLink(pEquip, accLabelText, profEquipData.accessory1)
            else
                grid:AddLine(pEquip, "  " .. accLabelText .. " " .. NONE, "TEXT_WARNING")
            end

            if profData.name ~= "Cooking" then
                if profEquipData and profEquipData.accessory2 then
                    AddEquipLink(pEquip, L["PROF_LABEL_ACC_2"], profEquipData.accessory2)
                else
                    grid:AddLine(pEquip, "  " .. L["PROF_LABEL_ACC_2"] .. " " .. NONE, "TEXT_WARNING")
                end
            end
        end

        if profEquipData and profEquipData.tool then
            AddEquipLink(pEquip, L["PROF_LABEL_TOOL"], profEquipData.tool)
        else
            grid:AddLine(pEquip, "  " .. L["PROF_LABEL_TOOL"] .. " " .. NONE, "TEXT_WARNING")
        end
        grid:AddLine(pEquip, " ")
    end

    local function AddRecipeLines(profData)
        if not profData or not profData.name then
            return
        end
        AddProfessionName(pRecipes, profData)

        local progress = recipeProgress[profData.name]

        if not progress or not progress.catalogLoaded then
            local stored = (progress and progress.stored) or 0
            grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_TOTAL"] .. " -", "TEXT_SECONDARY")
            grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_KNOWN"] .. " " .. tostring(stored), "TEXT_PRIMARY")
            grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_MISSING"] .. " -", "TEXT_SECONDARY")
            grid:AddLine(pRecipes, " ")
            return
        end

        local totalRecipes = progress.total or 0
        local totalLearned = progress.known or 0

        grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_TOTAL"] .. " " .. tostring(totalRecipes))

        local r, g, b = GetSkillColor(totalLearned, totalRecipes)
        grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_KNOWN"] .. " " .. tostring(totalLearned), {r, g, b})

        local missing = totalRecipes - totalLearned
        local missKey = (missing > 0) and "TEXT_WARNING" or "TEXT_FEATURES_ENABLED"
        grid:AddLine(pRecipes, "  " .. L["PROF_LABEL_MISSING"] .. " " .. tostring(missing), missKey)
        grid:AddLine(pRecipes, " ")
    end

    if professions.Primary1 and professions.Primary1.name then
        AddSkillLines(professions.Primary1)
        AddEquipmentLines(professions.Primary1)
        AddRecipeLines(professions.Primary1)
    end

    if professions.Primary2 and professions.Primary2.name then
        AddSkillLines(professions.Primary2)
        AddEquipmentLines(professions.Primary2)
        AddRecipeLines(professions.Primary2)
    end

    if professions.Cooking and professions.Cooking.name then
        AddSkillLines(professions.Cooking)
        AddEquipmentLines(professions.Cooking)
        AddRecipeLines(professions.Cooking)
    end

    if professions.Fishing and professions.Fishing.name then
        AddSkillLines(professions.Fishing)
        AddEquipmentLines(professions.Fishing)
        AddRecipeLines(professions.Fishing)
    end

    if professions.Archaeology and professions.Archaeology.name then
        AddSkillLines(professions.Archaeology)
    end

    grid:Finish()
end

local function Justify(fs, align)
    fs:SetWordWrap(false)
    if align == "right" then
        fs:SetJustifyH("RIGHT")
    elseif align == "center" then
        fs:SetJustifyH("CENTER")
    else
        fs:SetJustifyH("LEFT")
    end
end

local function AnchorLabel(fs, parent, align)
    Justify(fs, align)
    if align == "right" then
        fs:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
    elseif align == "center" then
        fs:SetPoint("CENTER", parent, "CENTER", 0, 0)
    else
        fs:SetPoint("LEFT", parent, "LEFT", 0, 0)
    end
end

local function PaintRosterText(fs, key, charData)
    if key == "itemLevel" and charData.itemLevelColor then
        local c = charData.itemLevelColor
        fs:SetTextColor(c.r, c.g, c.b)
        return
    end
    if key == "class" or (key == "name" and ns.Fields:NameUsesClassColor()) then
        local classColor = RAID_CLASS_COLORS[charData.class]
        if classColor then
            fs:SetTextColor(classColor.r, classColor.g, classColor.b)
            return
        end
    end
    if key == "server" or key == "lastSeen" then
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_SECONDARY")
        return
    end
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
end

local function Tag(cell, key)
    if cell then
        cell.columnKey = key
    end
    return cell
end

local function CreateSkillCell(charRow, slot, col, ctx)
    local frame = CreateFrame("Frame", nil, charRow)
    frame:SetHeight(rowHeight)
    local text = OneWoW_GUI:CreateFS(frame, 12)
    frame.text = text
    AnchorLabel(text, frame, col.align)
    local prof = ctx.professions[slot]
    if prof and prof.name then
        local current, maxSkill = GetTotalSkill(prof)
        local canvas = EditCellIcon(frame, ProfessionSlot(prof), ctx.tab, col.align)
        local prefix = canvas and "" or ns.ProfessionData:GetProfIconMarkup(prof, 14, 14) .. " "
        text:SetText(prefix .. string.format("%d/%d", current, maxSkill))
        OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
        local recipes = ctx.recipes and ctx.recipes[prof.name]
        AddProfessionTooltip(frame, prof, recipes)
    else
        text:SetText("-")
        OneWoW_GUI:BindThemeColor(text, "text", "TEXT_SECONDARY")
    end
    return frame
end

local function CreateConcCell(charRow, slot, col, ctx)
    local frame = CreateFrame("Frame", nil, charRow)
    frame:SetHeight(rowHeight)
    local text = OneWoW_GUI:CreateFS(frame, 12)
    frame.text = text
    AnchorLabel(text, frame, col.align)
    local prof = ctx.professions[slot]
    local conc = ctx.concentration and ctx.concentration[slot]
    if prof and prof.name and conc and conc.value and conc.max and conc.max > 0 then
        local current, maxConc = GetEstimatedConcentration(conc)
        local state = current < maxConc and "charging" or "full"
        EditCellIcon(frame, "alttracker:concentration:" .. state, ctx.tab, col.align)
        text:SetText(tostring(current))
        text:SetTextColor(GetSkillColor(current, maxConc))
        AddConcentrationTooltip(frame, conc, prof.name)
    else
        text:SetText("-")
        OneWoW_GUI:BindThemeColor(text, "text", "TEXT_SECONDARY")
    end
    return frame
end

local function CreateGearCell(charRow, col, ctx)
    local text = OneWoW_GUI:CreateFS(charRow, 12)
    Justify(text, col.align)
    local equipped, total = GearCounts(ctx.professions, ctx.equipment)
    if total > 0 then
        text:SetText(string.format("%d/%d", equipped, total))
        local key = (equipped == total) and "TEXT_FEATURES_ENABLED" or "ACCENT_PRIMARY"
        OneWoW_GUI:BindThemeColor(text, "text", key)
    else
        text:SetText("-")
        OneWoW_GUI:BindThemeColor(text, "text", "TEXT_SECONDARY")
    end
    return text
end

local function CreateTextCell(charRow, col, text)
    local fs = OneWoW_GUI:CreateFS(charRow, 12)
    fs:SetText(text)
    Justify(fs, col.align)
    return fs
end

local function CreateCell(charRow, col, ctx)
    local key = col.key
    if key == "expand" then
        return Tag(charRow.cells[1], "expand")
    end
    if key == "star" then
        return Tag(ns.UI.CreateFavoriteStarButton(charRow, ctx.charKey), key)
    end
    if key == "name" then
        return ns.UI.CreateRosterNameCell(charRow, ctx.charKey, ctx.charData)
    end
    if key == "faction" then
        return Tag(OneWoW_GUI:CreateFactionIcon(charRow, { faction = ctx.charData.faction }), key)
    end
    if key == "mail" then
        local hasMail = ns.UI.GetHasMailForChar(ctx.charKey)
        local mailCell = OneWoW_GUI:CreateMailIcon(charRow, { hasMail = hasMail })
        charRow.mailCell = mailCell
        ns.UI.RegisterMailIconCell(mailCell, ctx.charKey)
        return Tag(mailCell, key)
    end
    if SKILL_SLOT[key] then
        return Tag(CreateSkillCell(charRow, SKILL_SLOT[key], col, ctx), key)
    end
    if CONC_SLOT[key] then
        return Tag(CreateConcCell(charRow, CONC_SLOT[key], col, ctx), key)
    end
    if key == "gear" then
        return Tag(CreateGearCell(charRow, col, ctx), key)
    end
    if key == "money" then
        local copper = ctx.charData.money or 0
        local fs = CreateTextCell(charRow, col, OneWoW.Format.FormatGold(copper))
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        return Tag(fs, key)
    end
    local fs = CreateTextCell(charRow, col, ns.Fields:Text(key, ctx.charKey, ctx.charData))
    PaintRosterText(fs, key, ctx.charData)
    return Tag(fs, key)
end

local function SortValue(charKey, charData, col)
    if col == "conc1" or col == "conc2" then
        local bundle = ns.ProfessionsModule:GetCharacterProfessions(charKey)
        local slot = CONC_SLOT[col]
        local conc = bundle.concentration and bundle.concentration[slot]
        return GetEstimatedConcentration(conc) or 0
    end
    if col == "gear" then
        local bundle = ns.ProfessionsModule:GetCharacterProfessions(charKey)
        local equipped, total = GearCounts(bundle.professions, bundle.professionEquipment)
        if total > 0 then
            return equipped / total
        end
        return 0
    end
    if ns.Fields:Get(col) then
        return ns.Fields:SortValue(col, charKey, charData)
    end
    return charData.name or ""
end

local function StringWidth(fs)
    local text = fs:GetText()
    if not text or text == "" then
        return 0
    end
    local w = fs:GetUnboundedStringWidth() or 0
    if w <= 1 then
        w = fs:GetStringWidth() or 0
    end
    if w <= 1 then
        return 0
    end
    return w
end

local function StringHeight(fs)
    if StringWidth(fs) <= 0 then
        return 0
    end
    local h = fs:GetStringHeight() or 0
    if h < 1 then
        return 0
    end
    return math.ceil(h)
end

local function CellTextWidth(cell)
    if not cell then
        return 0
    end
    if cell:GetObjectType() == "FontString" then
        return StringWidth(cell)
    end
    local best = 0
    local regions = { cell:GetRegions() }
    for i = 1, #regions do
        local region = regions[i]
        if region:GetObjectType() == "FontString" then
            local w = StringWidth(region)
            if w > best then
                best = w
            end
        end
    end
    return best + (cell.iconWidth or 0)
end

local function CellTextHeight(cell)
    if not cell then
        return 0
    end
    if cell:GetObjectType() == "FontString" then
        return StringHeight(cell)
    end
    local best = 0
    if cell.text then
        best = StringHeight(cell.text)
    end
    local regions = { cell:GetRegions() }
    for i = 1, #regions do
        local region = regions[i]
        if region:GetObjectType() == "FontString" then
            local h = StringHeight(region)
            if h > best then
                best = h
            end
        end
    end
    return best
end

local function HeaderHeight(tab)
    local header = tab.headerRow
    local buttons = header and header.columnButtons
    local best = 0
    if buttons then
        for i = 1, #buttons do
            local btn = buttons[i]
            local h = btn.text and StringHeight(btn.text) or 0
            if h > best then
                best = h
            end
        end
    end
    if best < 1 then
        return headerHeight
    end
    return best + HEADER_PAD
end

local function RowHeightFromText()
    local best = 0
    for i = 1, #characterRows do
        local cells = characterRows[i].cells
        if cells then
            for c = 1, #cells do
                local h = CellTextHeight(cells[c])
                if h > best then
                    best = h
                end
            end
        end
    end
    if best < 1 then
        return rowHeight
    end
    return best + ROW_PAD
end

local function ApplyHeaderHeight(tab, h)
    if h < 1 then
        return
    end
    headerHeight = h
    local header = tab.headerRow
    if not header then
        return
    end
    if math.abs((header:GetHeight() or 0) - h) > 0.5 then
        header:SetHeight(h)
    end
    local buttons = header.columnButtons
    if not buttons then
        return
    end
    local btnH = h - 4
    if btnH < 1 then
        btnH = h
    end
    local known = {}
    for i = 1, #buttons do
        local btn = buttons[i]
        known[btn] = true
        if math.abs((btn:GetHeight() or 0) - btnH) > 0.5 then
            btn:SetHeight(btnH)
        end
    end
    local kids = { header:GetChildren() }
    for i = 1, #kids do
        local kid = kids[i]
        if not known[kid] and kid.text and math.abs((kid:GetHeight() or 0) - btnH) > 0.5 then
            kid:SetHeight(btnH)
        end
    end
end

local function ApplyRowChrome(tab)
    local cols = tab.columnsConfig
    for i = 1, #characterRows do
        local row = characterRows[i]
        if math.abs((row:GetHeight() or 0) - rowHeight) > 0.5 then
            row:SetHeight(rowHeight)
        end
        local cells = row.cells
        if cells and cols then
            for c = 1, #cells do
                local col = cols[c]
                local cell = cells[c]
                if cell and col and (col.align == "icon" or cell.text) then
                    if math.abs((cell:GetHeight() or 0) - rowHeight) > 0.5 then
                        cell:SetHeight(rowHeight)
                    end
                end
            end
        end
    end
end

local function ApplyStatusChrome(tab)
    local text = tab.statusText
    local bar = tab.statusBar
    local roster = tab.rosterPanel
    local overview = tab.overviewPanel
    if not text or not bar or not roster or not overview then
        return
    end
    local textH = StringHeight(text)
    local barH = (textH < 1) and (bar:GetHeight() or 25) or (textH + 10)
    local inset = barH + 5
    local heightChanged = math.abs((bar:GetHeight() or 0) - barH) > 0.5
    local insetChanged = math.abs((tab._rosterInset or 30) - inset) > 0.5
    if not heightChanged and not insetChanged then
        return
    end
    if heightChanged then
        bar:SetHeight(barH)
    end
    tab._rosterInset = inset
    roster:ClearAllPoints()
    roster:SetPoint("TOPLEFT", overview, "BOTTOMLEFT", 0, -8)
    roster:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", 0, inset)
end

-- Floors follow the live text so a wider face takes width or yields the column,
-- instead of drawing across the next cell.
local function RaiseColumnFloors(tab)
    local cols = tab.columnsConfig
    local header = tab.headerRow
    if not cols or not header or not header.columnButtons then
        return
    end
    local need = {}
    for i = 1, #cols do
        local col = cols[i]
        if col.align ~= "icon" then
            local btn = header.columnButtons[i]
            local w = btn and btn.text and StringWidth(btn.text) or 0
            if w > 0 then
                local pad = (col.sortable ~= false) and 22 or 10
                need[i] = math.ceil(w + pad)
            end
        end
    end
    for r = 1, #characterRows do
        local cells = characterRows[r].cells
        if cells then
            for i = 1, #cols do
                if cols[i].align ~= "icon" then
                    local w = CellTextWidth(cells[i])
                    if w > 0 then
                        local padded = math.ceil(w + 10)
                        if not need[i] or padded > need[i] then
                            need[i] = padded
                        end
                    end
                end
            end
        end
    end
    for i = 1, #cols do
        local col = cols[i]
        local want = need[i]
        if col.align ~= "icon" and want and want > 0 then
            local base = col.width or want
            col.minWidth = math.max(base, want)
        end
    end
end

local function RebuildForRowHeight(tab, measured)
    if #characterRows == 0 or math.abs(measured - rowHeight) <= 0.5 then
        return false
    end
    RememberExpanded()
    rowHeight = measured
    syncing = true
    ns.UI.RefreshProfessionsTab(tab)
    syncing = false
    return true
end

local function ReflowProfessions(tab)
    if syncing or applying then
        return
    end
    if RebuildForRowHeight(tab, RowHeightFromText()) then
        return
    end
    if tab.dataTable then
        tab.dataTable.UpdateColumnLayout()
    end
end

function ns.UI.CreateProfessionsTab(parent)
    local overview = OneWoW_GUI:CreateOverviewPanel(parent, {
        height = 110,
        columns = 5,
        stats = {
            { label = L["ATTENTION"], value = "0", ttTitle = L["ATTENTION"], ttDesc = L["TT_PROF_ATTENTION_DESC"] },
            { label = L["CHARACTERS"], value = "0", ttTitle = L["CHARACTERS"], ttDesc = L["TT_PROF_CHARACTERS_DESC"] },
            { label = L["PROF_PRIMARY_PROFS"], value = "0/11", ttTitle = L["PRIMARY_PROFESSIONS"], ttDesc = L["TT_PROF_PRIMARY_PROFS_DESC"] },
            { label = L["PROF_SECONDARY_PROFS"], value = "0/3", ttTitle = L["TT_PROF_SECONDARY_PROFS"], ttDesc = L["TT_PROF_SECONDARY_PROFS_DESC"] },
            { label = L["PROF_MAX_LEVEL"], value = "0", ttTitle = L["PROF_MAX_LEVEL"], ttDesc = L["TT_PROF_MAX_LEVEL_DESC"] },
            { label = L["PROF_NO_PROFESSIONS"], value = "0", ttTitle = L["PROF_NO_PROFESSIONS"], ttDesc = L["TT_PROF_NO_PROFESSIONS_DESC"] },
            { label = L["PROF_INCOMPLETE_SECONDARY"], value = "0", ttTitle = L["PROF_INCOMPLETE_SECONDARY"], ttDesc = L["TT_PROF_INCOMPLETE_SECONDARY_DESC"] },
            { label = L["PROF_MISSING_EQUIPMENT"], value = "0", ttTitle = L["PROF_MISSING_EQUIPMENT"], ttDesc = L["TT_PROF_MISSING_EQUIPMENT_DESC"] },
            { label = L["PROF_RECIPES"], value = "0/0", ttTitle = L["TT_PROF_RECIPES"], ttDesc = L["TT_PROF_RECIPES_DESC"] },
            { label = L["PROF_TOOLS_MISSING"], value = "0", ttTitle = L["PROF_TOOLS_MISSING"], ttDesc = L["TT_PROF_TOOLS_MISSING_DESC"] },
        },
    })

    local rosterPanel = OneWoW_GUI:CreateRosterPanel(parent, overview.panel)
    local catalog = DefaultColumns()
    parent.columnCatalog = catalog
    parent.columnKeys = SavedColumnKeys()
    local columns = ResolveColumns(catalog, parent.columnKeys)
    parent.columnsConfig = columns

    local dt
    dt = OneWoW_GUI:CreateDataTable(rosterPanel, {
        columns = columns,
        headerHeight = headerHeight,
        rowHeight = rowHeight,
        reorderColumns = true,
        tableId = TABLE_ID,
        tabName = L["SUBTAB_PROFESSIONS"],
        hiddenColumnChip = {
            format = L["EQUIPMENT_HIDDEN_COLS"],
            title = L["TT_HIDDEN_COLS_TITLE"],
            desc = L["TT_HIDDEN_COLS_DESC"],
        },
        onHeaderCreate = OnHeaderCreate,
        buildColumnMenu = function(col, menu)
            return ns.UI.RosterColumnMenuEntries(col.key, menu, {
                getIds = function()
                    return IdsWithoutExpand(parent)
                end,
                setIds = function(ids)
                    local keys = KeysFromMenu(parent, ids)
                    SaveColumnKeys(parent, keys)
                    local cols = ResolveColumns(parent.columnCatalog, keys)
                    parent.columnsConfig = cols
                    dt:SetColumns(cols)
                end,
                refresh = function()
                    ns.UI.RefreshProfessionsTab(parent)
                end,
            })
        end,
        onColumnsReordered = function(cols)
            parent.columnsConfig = cols
            SaveColumnKeys(parent, ColumnKeys(cols))
        end,
        onResetColumns = function()
            SaveColumnKeys(parent, nil)
            local fresh = ResolveColumns(parent.columnCatalog, nil)
            parent.columnsConfig = fresh
            dt:SetColumns(fresh)
            ns.UI.RefreshProfessionsTab(parent)
        end,
        onSort = function(sortColumn, sortAscending)
            currentSortColumn = sortColumn
            currentSortAscending = sortAscending
            ns.UI.RefreshProfessionsTab(parent)
        end,
    })

    local statusBar = OneWoW_GUI:CreateStatusBar(parent, rosterPanel, {
        text = ns.UI.CharactersTrackedText(0),
    })

    parent.dataTable = dt
    parent.headerRow = dt.headerRow
    parent.scrollContent = dt.scrollContent
    parent.rosterPanel = rosterPanel
    parent.overviewPanel = overview.panel
    parent.statBoxes = overview.statBoxes
    parent.statusText = statusBar.text
    parent.statusBar = statusBar.bar
    parent._rosterInset = 30

    local runLayout = dt.UpdateColumnLayout
    dt.UpdateColumnLayout = function(fromFollowUp)
        if applying then
            return
        end
        applying = true
        ApplyStatusChrome(parent)
        RaiseColumnFloors(parent)
        runLayout(fromFollowUp)
        ApplyHeaderHeight(parent, HeaderHeight(parent))
        ApplyRowChrome(parent)
        applying = false
        if syncing or not fromFollowUp then
            return
        end
        RebuildForRowHeight(parent, RowHeightFromText())
    end

    OneWoW_GUI:ApplyFontToFrame(parent)

    -- MainWindow is already the font root and rebuilds this tab when the face
    -- changes. Size changes keep the open page, so remeasure on that walk.
    OneWoW_GUI:AddFontReflow(parent, function()
        ReflowProfessions(parent)
    end)

    ns.UI.RegisterRosterTabFrame("professions", parent)

    OneWoW.ProfessionRecipe.RegisterScanCallback("AltTracker_ProfessionsTab", function()
        if parent:IsShown() then
            ns.UI.RefreshProfessionsTab(parent)
        end
    end)

    OneWoW:RegisterDataReadyWatcher(OneWoW:ResolveCatalogPack("tradeskills"), function()
        ns.UI.RefreshProfessionsTab(parent)
    end)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Character", function()
        ns.UI.RefreshProfessionsTab(parent)
    end)
    OneWoW:RegisterDataReadyWatcher("OneWoW_AltTracker_Professions", function()
        ns.UI.RefreshProfessionsTab(parent)
    end)
end

function ns.UI.RefreshProfessionsTab(professionsTab)
    if not professionsTab then
        return
    end
    if not OneWoW_AltTracker_Character_API then
        return
    end
    local columns = professionsTab.columnsConfig
    if not columns then
        return
    end

    ApplyNameLabel(professionsTab)

    local allChars = ns.UI.GetSortedCharacters(SortValue, currentSortColumn, currentSortAscending)
    if professionsTab.statusText then
        professionsTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    local scrollContent = professionsTab.scrollContent
    local dt = professionsTab.dataTable
    if not scrollContent then
        return
    end

    OneWoW_GUI:ClearDataRows(scrollContent)
    wipe(characterRows)
    if dt then
        dt:ClearRows()
    end

    if #allChars == 0 then
        ns.UI.RefreshProfessionsStats(professionsTab)
        if dt and not syncing then
            dt.UpdateColumnLayout()
        end
        return
    end

    MeasureColumns(professionsTab, allChars)

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local charData = charInfo.data
        local professionData = ns.ProfessionsModule:GetCharacterProfessions(charKey)
        local professions = professionData.professions or {}
        local professionEquipment = professionData.professionEquipment or {}
        local recipesByExpansion = professionData.recipesByExpansion or {}
        local recipeProgress = professionData.recipeProgress or {}
        local concentration = professionData.concentration or {}

        local charRow = OneWoW_GUI:CreateDataRow(scrollContent, {
            rowHeight = rowHeight,
            rowGap = ROW_GAP,
            data = {
                charKey = charKey,
                charData = charData,
                professions = professions,
                professionEquipment = professionEquipment,
                recipesByExpansion = recipesByExpansion,
                recipeProgress = recipeProgress,
            },
            exclusiveExpand = true,
            createDetails = function(ef, d, expandedRow)
                BuildExpandedPanels(ef, d, expandedRow)
                OneWoW_GUI:ApplyFontToFrame(ef)
            end,
        })
        charRow.charKey = charKey
        charRow.professionData = professionData

        local ctx = {
            tab = professionsTab,
            charKey = charKey,
            charData = charData,
            professions = professions,
            equipment = professionEquipment,
            recipes = recipesByExpansion,
            concentration = concentration,
        }
        local ordered = {}
        for i = 1, #columns do
            local cell = CreateCell(charRow, columns[i], ctx)
            if cell then
                ordered[#ordered + 1] = cell
            end
        end
        charRow.cells = ordered

        tinsert(characterRows, charRow)
        if dt then
            dt:RegisterRow(charRow)
        end
    end

    OneWoW_GUI:LayoutDataRows(scrollContent, { rowHeight = rowHeight, rowGap = ROW_GAP })

    if reopenKey then
        local key = reopenKey
        reopenKey = nil
        for i = 1, #characterRows do
            if characterRows[i].charKey == key then
                characterRows[i]:Expand()
                break
            end
        end
    elseif not professionsTab._didInitialExpand and characterRows[1] then
        characterRows[1]:Expand()
        professionsTab._didInitialExpand = true
    end

    if professionsTab.statusText then
        professionsTab.statusText:SetText(ns.UI.CharactersTrackedText(#allChars))
    end

    ns.UI.RefreshProfessionsStats(professionsTab)
    OneWoW_GUI:ApplyFontToFrame(professionsTab)
    if dt then
        dt.UpdateColumnLayout()
        dt.UpdateSortIndicators()
    end
    if not syncing then
        RebuildForRowHeight(professionsTab, RowHeightFromText())
    end
end

function ns.UI.RefreshProfessionsStats(professionsTab)
    if not professionsTab or not professionsTab.statBoxes then
        return
    end
    if not OneWoW_AltTracker_Character_API then
        return
    end

    local stats = {
        attention = 0,
        characters = 0,
        primaryProfs = 0,
        secondaryProfs = 0,
        maxLevelProfs = 0,
        noProfessions = 0,
        incompleteSecondary = 0,
        missingEquipment = 0,
        recipesKnown = 0,
        recipesTotal = 0,
        toolsMissing = 0
    }

    local allChars = {}
    for charKey, charData in pairs(OneWoW_AltTracker_Character_API.GetAllCharacters()) do
        tinsert(allChars, {
            key = charKey,
            data = charData
        })
    end
    stats.characters = #allChars

    local uniquePrimaryProfs = {}
    local uniqueSecondaryProfs = {}

    for _, charInfo in ipairs(allChars) do
        local charKey = charInfo.key
        local professionData = ns.ProfessionsModule:GetCharacterProfessions(charKey)
        local professions = professionData.professions or {}
        local professionEquipment = professionData.professionEquipment or {}
        local charRecipeProgress = professionData.recipeProgress or {}

        local function AccumulateRecipes(profName)
            local progress = charRecipeProgress[profName]
            if not progress then
                return
            end
            if progress.catalogLoaded then
                stats.recipesKnown = stats.recipesKnown + (progress.known or 0)
                stats.recipesTotal = stats.recipesTotal + (progress.total or 0)
            else
                stats.recipesKnown = stats.recipesKnown + (progress.stored or 0)
            end
        end

        local hasPrimary1 = false
        local hasPrimary2 = false
        local hasCooking = false
        local hasFishing = false

        if professions.Primary1 and professions.Primary1.name then
            hasPrimary1 = true
            uniquePrimaryProfs[professions.Primary1.name] = true

            local totalCurrent, totalMax = GetTotalSkill(professions.Primary1)
            if totalCurrent >= totalMax and totalMax > 0 then
                stats.maxLevelProfs = stats.maxLevelProfs + 1
            end

            AccumulateRecipes(professions.Primary1.name)
        end

        if professions.Primary2 and professions.Primary2.name then
            hasPrimary2 = true
            uniquePrimaryProfs[professions.Primary2.name] = true

            local totalCurrent, totalMax = GetTotalSkill(professions.Primary2)
            if totalCurrent >= totalMax and totalMax > 0 then
                stats.maxLevelProfs = stats.maxLevelProfs + 1
            end

            AccumulateRecipes(professions.Primary2.name)
        end

        if professions.Cooking and professions.Cooking.name then
            hasCooking = true
            uniqueSecondaryProfs["Cooking"] = true
            AccumulateRecipes("Cooking")
        end

        if professions.Fishing and professions.Fishing.name then
            hasFishing = true
            uniqueSecondaryProfs["Fishing"] = true
            AccumulateRecipes("Fishing")
        end

        if professions.Archaeology and professions.Archaeology.name then
            uniqueSecondaryProfs["Archaeology"] = true
        end

        if not hasPrimary1 or not hasPrimary2 then
            stats.noProfessions = stats.noProfessions + 1
            stats.attention = stats.attention + 1
        end

        if not hasCooking or not hasFishing then
            stats.incompleteSecondary = stats.incompleteSecondary + 1
        end

        local gearEquipped, gearTotal = GearCounts(professions, professionEquipment)
        stats.missingEquipment = stats.missingEquipment + (gearTotal - gearEquipped)

        local gatheringProfs = {
            ["Herbalism"] = true,
            ["Mining"] = true,
            ["Skinning"] = true
        }

        if professions.Primary1 and professions.Primary1.name and gatheringProfs[professions.Primary1.name] then
            if not (professionEquipment[professions.Primary1.name] and professionEquipment[professions.Primary1.name].tool) then
                stats.toolsMissing = stats.toolsMissing + 1
            end
        end

        if professions.Primary2 and professions.Primary2.name and gatheringProfs[professions.Primary2.name] then
            if not (professionEquipment[professions.Primary2.name] and professionEquipment[professions.Primary2.name].tool) then
                stats.toolsMissing = stats.toolsMissing + 1
            end
        end
    end

    local primaryCount = 0
    for _ in pairs(uniquePrimaryProfs) do
        primaryCount = primaryCount + 1
    end
    stats.primaryProfs = primaryCount

    local secondaryCount = 0
    for _ in pairs(uniqueSecondaryProfs) do
        secondaryCount = secondaryCount + 1
    end
    stats.secondaryProfs = secondaryCount

    local statBoxes = professionsTab.statBoxes
    if statBoxes then
        if statBoxes[1] then statBoxes[1].value:SetText(tostring(stats.attention)) end
        if statBoxes[2] then statBoxes[2].value:SetText(tostring(stats.characters)) end
        if statBoxes[3] then statBoxes[3].value:SetText(stats.primaryProfs .. "/11") end
        if statBoxes[4] then statBoxes[4].value:SetText(stats.secondaryProfs .. "/3") end
        if statBoxes[5] then statBoxes[5].value:SetText(tostring(stats.maxLevelProfs)) end
        if statBoxes[6] then statBoxes[6].value:SetText(tostring(stats.noProfessions)) end
        if statBoxes[7] then statBoxes[7].value:SetText(tostring(stats.incompleteSecondary)) end
        if statBoxes[8] then statBoxes[8].value:SetText(tostring(stats.missingEquipment)) end
        if statBoxes[9] then statBoxes[9].value:SetText(stats.recipesKnown .. "/" .. stats.recipesTotal) end
        if statBoxes[10] then statBoxes[10].value:SetText(tostring(stats.toolsMissing)) end
    end
end
