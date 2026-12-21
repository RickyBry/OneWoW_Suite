local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local Constants = ns.Constants
local L = ns.L
local WH = ns.WindowHelpers

local C_Timer = C_Timer

local floor, ceil = math.floor, math.ceil
local format = string.format
local ipairs = ipairs
local max = math.max
local min = math.min
local next = next
local pairs = pairs
local strgsub = string.gsub
local strtrim = strtrim
local tinsert = tinsert
local CreateFrame = CreateFrame
local IsMouseButtonDown = IsMouseButtonDown

local SUITE_ICON = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\pngs\\"

local function CreateSuiteIconButton(parent, file)
    local btn = OneWoW_GUI:CreateIconButton(parent, {
        iconTexture = SUITE_ICON .. file,
        size = 20,
    })
    OneWoW_GUI:BindThemeColor(btn.icon, "vertex", "ACCENT_PRIMARY")
    local pushed = btn:GetPushedTexture()
    if pushed then
        OneWoW_GUI:BindThemeColor(pushed, "vertex", "ACCENT_PRIMARY")
    end
    return btn
end

local function FormatExpacDropdownText(filter)
    local set = WH:NormalizeExpansionFilter(filter)
    if not set then
        return L["EXPANSION"]
    end

    local count = 0
    local onlyID
    for id in pairs(set) do
        count = count + 1
        onlyID = id
    end
    if count == 1 then
        if OneWoW:GetExpansionName(onlyID) then
            return WH:GetExpansionDisplayName(onlyID)
        end
        return L["EXPANSION"]
    end
    return format(L["EXPAC_FILTER_N"], count)
end

ns.InfoBarFactory = {}

local function SaveSearch(name, query)
    local ok, err = OneWoW.SearchExpand:SetSaved(name, query)
    if not ok and err then
        print(L[err] or err)
    end
end

local saveSearchDialog
local overwriteSearchDialog

local function ShowSavedSearchOverwrite(name, query)
    if not overwriteSearchDialog then
        overwriteSearchDialog = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_BagsOverwriteSavedSearch",
            title = L["SAVED_SEARCH_OVERWRITE"],
            message = "",
            buttons = {
                {
                    text = L["SAVED_SEARCH_OVERWRITE"],
                    onClick = function(dialog)
                        dialog:Hide()
                        local data = dialog._overwrite
                        if data and data.name and data.query then
                            SaveSearch(data.name, data.query)
                        end
                    end,
                },
                { text = CANCEL, onClick = function(dialog) dialog:Hide() end },
            },
        })
    end
    overwriteSearchDialog.frame._overwrite = { name = name, query = query }
    overwriteSearchDialog.messageLabel:SetText(string.format(L["SAVED_SEARCH_OVERWRITE_CONFIRM"], name))
    overwriteSearchDialog.frame:Show()
end

local function AcceptSavedSearchName()
    if not saveSearchDialog then return end
    local SE = OneWoW.SearchExpand
    local query = saveSearchDialog.frame._query
    if not query then return end

    local name = saveSearchDialog.editBox:GetSearchText()
    local normalized, err = SE:NormalizeSavedName(name)
    if not normalized then
        if err then print(L[err] or err) end
        saveSearchDialog.editBox:SetText(name or "")
        saveSearchDialog.editBox:SetFocus()
        return
    end

    -- Resolve rather than a name lookup of its own: this has to match on
    -- former names too, or saving under a name some entry retired looks
    -- new here and collides in the catalog.
    local existing = OneWoW.SearchCatalog:Resolve("saved", normalized)
    if existing then
        saveSearchDialog.frame:Hide()
        ShowSavedSearchOverwrite(existing.name, query)
        return
    end

    saveSearchDialog.frame:Hide()
    SaveSearch(normalized, query)
end

local function EnsureSaveSearchDialog()
    if saveSearchDialog then return saveSearchDialog end
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_BagsSaveSearch",
        title = SAVE,
        width = 380,
        height = 156,
        movable = false,
        escClose = true,
        buttons = {
            { text = SAVE, onClick = function() AcceptSavedSearchName() end },
            { text = CANCEL, onClick = function(frame) frame:Hide() end },
        },
    }, function(built)
        built.hint = OneWoW_GUI:CreateFS(built.contentFrame, 12)
        built.hint:SetPoint("TOPLEFT", built.contentFrame, "TOPLEFT", 15, -12)
        built.hint:SetPoint("TOPRIGHT", built.contentFrame, "TOPRIGHT", -15, -12)
        built.hint:SetJustifyH("LEFT")
        built.hint:SetWordWrap(true)
        built.hint:SetText(L["SAVED_SEARCH_NAME_PROMPT"])
        OneWoW_GUI:BindThemeColor(built.hint, "text", "TEXT_SECONDARY")
        built.editBox = OneWoW_GUI:CreateEditBox(built.contentFrame, { height = 24 })
        built.editBox:SetPoint("TOPLEFT", built.contentFrame, "TOPLEFT", 15, -48)
        built.editBox:SetPoint("TOPRIGHT", built.contentFrame, "TOPRIGHT", -15, -48)
        built.editBox:SetScript("OnEnterPressed", function()
            AcceptSavedSearchName()
        end)
        built.editBox:SetScript("OnEscapePressed", function(myself)
            myself:ClearFocus()
            built.frame:Hide()
        end)
    end)
    saveSearchDialog = result
    return result
end

function ns.InfoBarFactory:Create(config)
    local bar = {}
    local infoBarFrame = nil
    local searchHistoryMenu = nil

    local ROW1_H = 28
    local ROW2_H = 28

    local function GetShowHeader(db)
        if config.showHeaderFn then return config.showHeaderFn(db) end
        if not config.showHeaderKey then return true end
        return db.global[config.showHeaderKey] ~= false
    end

    local function GetShowSearch(db)
        if config.showSearchFn then return config.showSearchFn(db) end
        if not config.showSearchKey then return true end
        return db.global[config.showSearchKey] ~= false
    end

    local function GetController()
        if config.controller then
            return config.controller
        end
        if config.controllerKey then
            return ns[config.controllerKey]
        end
        return nil
    end

    local function GetGUI()
        return ns[config.guiTargetKey]
    end

    local function GetSearchHistoryLimit()
        local db = ns:GetDB()
        if not db then return 0 end

        return min(max(floor(db.global.searchHistoryLimit), 0), 50)
    end

    local function NormalizeSearchText(searchBox, text)
        text = strtrim(text or "")
        if text == "" or text == searchBox.placeholderText then return nil end
        return text
    end

    local function ApplySingleLineText(fontString)
        fontString:SetWordWrap(false)
        if fontString.SetNonSpaceWrap then
            fontString:SetNonSpaceWrap(false)
        end
        if fontString.SetMaxLines then
            fontString:SetMaxLines(1)
        end
    end

    local function SingleLinePreview(text)
        return strgsub(text or "", "[\r\n]+", " ")
    end

    local function HideSearchHistoryMenu()
        if not searchHistoryMenu then return end
        searchHistoryMenu:SetScript("OnUpdate", nil)
        searchHistoryMenu:Hide()
    end

    local function AddSearchHistory(searchBox, text)
        local limit = GetSearchHistoryLimit()
        if limit <= 0 then return nil end

        text = NormalizeSearchText(searchBox, text)
        if not text then return nil end

        local db = ns:GetDB()
        local currentHistory = db.global.searchHistory
        local history = { text }
        for _, entry in ipairs(currentHistory) do
            if entry ~= text then
                tinsert(history, entry)
            end
        end

        db.global.searchHistory = history

        while #history > limit do
            history[#history] = nil
        end

        return text
    end

    local function CommitSearchText(searchBox)
        AddSearchHistory(searchBox, searchBox:GetText())
    end

    local function GetRealSearchText(searchBox)
        if not searchBox then return nil end
        local text = searchBox.GetSearchText and searchBox:GetSearchText() or searchBox:GetText()
        return NormalizeSearchText(searchBox, text)
    end

    local function UpdateSaveSearchButton(searchBox)
        if not infoBarFrame or not infoBarFrame.saveSearchBtn then return end

        local canSave = GetRealSearchText(searchBox) ~= nil
        local btn = infoBarFrame.saveSearchBtn
        btn.canSaveSearch = canSave
        btn:SetAlpha(canSave and 1 or 0.35)
        if btn.icon and btn.icon.SetDesaturated then
            btn.icon:SetDesaturated(not canSave)
        end
    end

    local function UpdateSearchTransferButton(searchBox)
        if not infoBarFrame or not infoBarFrame.searchTransferBtn or not config.searchTransfer then return end

        local bankController = ns.BankController
        local canTransfer = bankController
            and bankController.CanTransferSearch
            and bankController:CanTransferSearch(GetRealSearchText(searchBox), config.searchTransfer.direction)

        local explorerActive = false
        if config.guiTargetKey == "BankGUI" or config.guiTargetKey == "GuildBankGUI" then
            explorerActive = ns.Explorer:IsBankActive()
        else
            explorerActive = ns.Explorer:IsBagsActive()
        end
        if explorerActive then
            infoBarFrame.searchTransferBtn:Hide()
            return
        end
        infoBarFrame.searchTransferBtn:Show()

        local btn = infoBarFrame.searchTransferBtn
        btn.canTransfer = canTransfer
        btn:SetAlpha(canTransfer and 1 or 0.35)
        if btn.icon and btn.icon.SetDesaturated then
            btn.icon:SetDesaturated(not canTransfer)
        end
    end

    local function AnchorSearchRowChrome(searchY, leftInset, rightInset, showSearch)
        if not showSearch then return end

        local helpBtn = infoBarFrame.searchHelpBtn
        local saveBtn = infoBarFrame.saveSearchBtn
        local transferBtn = infoBarFrame.searchTransferBtn
        local searchBox = infoBarFrame.searchBox

        if helpBtn then
            helpBtn:ClearAllPoints()
            helpBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, searchY)
        end

        local rightAnchor = helpBtn
        if saveBtn then
            saveBtn:ClearAllPoints()
            if rightAnchor then
                saveBtn:SetPoint("RIGHT", rightAnchor, "LEFT", -3, 0)
            else
                saveBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, searchY)
            end
            rightAnchor = saveBtn
        end

        if transferBtn then
            transferBtn:ClearAllPoints()
            if rightAnchor then
                transferBtn:SetPoint("RIGHT", rightAnchor, "LEFT", -3, 0)
            else
                transferBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, searchY)
            end
            rightAnchor = transferBtn
        end

        if searchBox then
            searchBox:ClearAllPoints()
            searchBox:SetPoint("TOPLEFT", infoBarFrame, "TOPLEFT", leftInset, searchY)
            if rightAnchor then
                searchBox:SetPoint("TOPRIGHT", rightAnchor, "TOPLEFT", -3, 0)
            else
                searchBox:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, searchY)
            end
        end
    end

    local function ShowSavedSearchNamePopup(searchBox)
        local query = GetRealSearchText(searchBox)
        if not query then return end

        local dialog = EnsureSaveSearchDialog()
        dialog.frame._query = query
        dialog.editBox:SetText("")
        dialog.frame:Show()
        dialog.editBox:SetFocus()
    end

    local function IsMouseOverSearchHistory(searchBox)
        return (searchHistoryMenu and searchHistoryMenu:IsShown() and searchHistoryMenu:IsMouseOver()) or searchBox:IsMouseOver()
    end

    local function StartHistoryOutsideClickWatcher(searchBox)
        local mouseWasDown = IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")
        searchHistoryMenu:SetScript("OnUpdate", function()
            local mouseIsDown = IsMouseButtonDown("LeftButton") or IsMouseButtonDown("RightButton")
            if mouseIsDown and not mouseWasDown and not IsMouseOverSearchHistory(searchBox) then
                HideSearchHistoryMenu()
            end
            mouseWasDown = mouseIsDown
        end)
    end

    local function ApplySearchHistorySelection(searchBox, text)
        text = AddSearchHistory(searchBox, text)
        if not text then return end

        searchBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
        searchBox:SetText(text)
        HideSearchHistoryMenu()
    end

    local function ShowSearchHistoryMenu(searchBox)
        local limit = GetSearchHistoryLimit()
        if limit <= 0 then
            HideSearchHistoryMenu()
            return
        end

        local db = ns:GetDB()
        local history = db.global.searchHistory
        if #history == 0 then
            HideSearchHistoryMenu()
            return
        end

        if not searchHistoryMenu then
            searchHistoryMenu = OneWoW_GUI:CreateFrame(UIParent, {
                backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_SECONDARY",
                borderColor = "BORDER_ACCENT",
                shadow = true,
            })
            searchHistoryMenu:SetFrameStrata("DIALOG")
            searchHistoryMenu.rows = {}
        end

        HideSearchHistoryMenu()

        local rowHeight = 22
        local width = searchBox:GetWidth()
        local count = min(#history, limit)

        searchHistoryMenu:SetParent(UIParent)
        searchHistoryMenu:ClearAllPoints()
        searchHistoryMenu:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -2)
        searchHistoryMenu:SetSize(width, (count * rowHeight) + 4)

        for i = 1, count do
            local row = searchHistoryMenu.rows[i]
            if not row then
                row = CreateFrame("Button", nil, searchHistoryMenu)
                row:SetHeight(rowHeight)
                row:SetPoint("LEFT", searchHistoryMenu, "LEFT", 2, 0)
                row:SetPoint("RIGHT", searchHistoryMenu, "RIGHT", -2, 0)

                row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
                row.text:SetPoint("RIGHT", row, "RIGHT", -6, 0)
                row.text:SetJustifyH("LEFT")
                row.text:SetHeight(rowHeight - 4)
                ApplySingleLineText(row.text)

                row:SetScript("OnEnter", function(myself)
                    myself.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_ACCENT"))
                end)
                row:SetScript("OnLeave", function(myself)
                    myself.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
                end)
                row:SetScript("OnMouseDown", function(myself)
                    ApplySearchHistorySelection(searchBox, myself.historyText)
                end)

                searchHistoryMenu.rows[i] = row
            end

            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", searchHistoryMenu, "TOPLEFT", 2, -2 - ((i - 1) * rowHeight))
            row:SetPoint("TOPRIGHT", searchHistoryMenu, "TOPRIGHT", -2, -2 - ((i - 1) * rowHeight))
            row.historyText = history[i]
            row.text:SetText(SingleLinePreview(history[i]))
            row.text:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
            row:Show()
        end

        for i = count + 1, #searchHistoryMenu.rows do
            searchHistoryMenu.rows[i]:Hide()
        end

        searchHistoryMenu:Show()
        StartHistoryOutsideClickWatcher(searchBox)
    end

    local function GetFactoryChromeInsets()
        local db = ns:GetDB()
        local hideScroll = false
        if config.hideScrollBarFn then
            hideScroll = config.hideScrollBarFn(db) and true or false
        elseif config.hideScrollBarKey then
            hideScroll = db.global[config.hideScrollBarKey] and true or false
        else
            hideScroll = db.global.hideScrollBar and true or false
        end
        return WH:GetItemGridChromeInsets(hideScroll)
    end

    local function GetExpacEnabled(db)
        if config.expacFilter then
            if config.expacFilter.settingFn then
                return config.expacFilter.settingFn(db) == true
            end
            return db.global[config.expacFilter.settingKey] == true
        end
        return false
    end

    local function effectiveViewMode(raw)
        if raw then
            for _, vm in ipairs(config.viewModes) do
                if vm.mode == raw then
                    return raw
                end
            end
        end
        return config.viewModes[1].mode
    end

    local function viewModeLabel(mode)
        for _, vm in ipairs(config.viewModes) do
            if vm.mode == mode then
                return L[vm.labelKey]
            end
        end
        return L[config.viewModes[1].labelKey]
    end

    function bar:CreateViewBtn(parent, label)
        local btn = OneWoW_GUI:CreateFitTextButton(parent, { text = label, height = 22, minWidth = 36 })
        btn.isActive = false

        btn._defaultEnter = btn:GetScript("OnEnter")
        btn._defaultLeave = btn:GetScript("OnLeave")

        btn:SetScript("OnEnter", function(myself)
            if not myself.isActive and myself._defaultEnter then myself._defaultEnter(myself) end
        end)
        btn:SetScript("OnLeave", function(myself)
            if not myself.isActive and myself._defaultLeave then myself._defaultLeave(myself) end
        end)

        return btn
    end

    function bar:Create(parent)
        if infoBarFrame then
            infoBarFrame:SetParent(parent)
            infoBarFrame:ClearAllPoints()
            infoBarFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
            infoBarFrame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
            return infoBarFrame
        end

        infoBarFrame = OneWoW_GUI:CreateChromeBar(parent, {
            height = Constants.GUI.INFOBAR_HEIGHT,
        })
        infoBarFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
        infoBarFrame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
        infoBarFrame:HookScript("OnHide", HideSearchHistoryMenu)

        local btnY   = -floor((ROW1_H - 22) / 2)
        local searchY = -(ROW1_H + floor((ROW2_H - 22) / 2))

        local leftInset, rightInset = GetFactoryChromeInsets()

        local dropW = config.viewModeDropdownWidth or 170
        local viewModeDropdown, viewModeText = OneWoW_GUI:CreateDropdown(infoBarFrame, {
            width = dropW,
            height = 22,
            text = viewModeLabel(config.viewModes[1].mode),
        })
        viewModeDropdown:SetPoint("TOPLEFT", infoBarFrame, "TOPLEFT", leftInset, btnY)
        infoBarFrame.viewModeDropdown = viewModeDropdown
        infoBarFrame.viewModeText = viewModeText
        OneWoW_GUI:AttachFilterMenu(viewModeDropdown, {
            searchable = false,
            buildItems = function()
                local items = {}
                for _, vm in ipairs(config.viewModes) do
                    tinsert(items, { text = L[vm.labelKey], value = vm.mode })
                end
                return items
            end,
            getActiveValue = function()
                local controller = GetController()
                local raw = controller and controller.GetViewMode and controller:GetViewMode()
                if raw == nil then
                    local d = ns:GetDB()
                    raw = d and d.global and d.global[config.viewModeDBKey]
                end
                return effectiveViewMode(raw)
            end,
            onSelect = function(value, text)
                local controller = GetController()
                if config.onViewModeChanged then
                    config.onViewModeChanged(value, controller)
                elseif controller and controller.SetViewMode then
                    controller:SetViewMode(value)
                end
                if viewModeText then
                    viewModeText:SetText(text)
                end
                bar:UpdateViewButtons()
            end,
        })

        if config.expacFilter then
            local ef = config.expacFilter
            local expacDropdown, expacText = OneWoW_GUI:CreateDropdown(infoBarFrame, {
                width = 130, height = 22, text = L["EXPANSION"],
            })
            expacDropdown:SetPoint("TOPLEFT", viewModeDropdown, "TOPRIGHT", 8, 0)

            local function CurrentExpacFilter()
                local controller = GetController()
                if controller and controller.GetExpansionFilter then
                    return controller:GetExpansionFilter()
                end
                return ns[ef.filterKey]
            end

            local function RefreshExpacLabel()
                expacText:SetText(FormatExpacDropdownText(CurrentExpacFilter()))
            end

            local function ApplyExpacSelection(value)
                local controller = GetController()
                if config.onExpansionFilterChanged then
                    config.onExpansionFilterChanged(value, nil, controller)
                elseif controller and controller.SetExpansionFilter then
                    controller:SetExpansionFilter(value)
                end
                RefreshExpacLabel()
            end

            OneWoW_GUI:AttachFilterMenu(expacDropdown, {
                searchable = false,
                menuHeight = Constants.GUI.EXPAC_FILTER_MENU_HEIGHT,
                buildItems = function()
                    local selected = WH:NormalizeExpansionFilter(CurrentExpacFilter())
                    local widgets = { exp = {} }
                    local items = {
                        {
                            type = "checkbox",
                            text = L["EXPAC_FILTER_ALL"],
                            checked = selected == nil,
                            onBind = function(cb)
                                widgets.all = cb
                            end,
                            onToggle = function(checked)
                                if checked then
                                    ApplyExpacSelection(nil)
                                    for _, cb in pairs(widgets.exp) do
                                        cb:SetChecked(false)
                                    end
                                elseif widgets.all then
                                    widgets.all:SetChecked(true)
                                end
                            end,
                        },
                    }
                    for _, id in ipairs(WH:GetKnownExpansionIDs()) do
                        if OneWoW:GetExpansionName(id) then
                            tinsert(items, {
                                type = "checkbox",
                                text = WH:GetExpansionDisplayName(id),
                                checked = selected and selected[id] == true,
                                onBind = function(cb)
                                    widgets.exp[id] = cb
                                end,
                                onToggle = function(checked)
                                    local set = WH:NormalizeExpansionFilter(CurrentExpacFilter()) or {}
                                    if checked then
                                        set[id] = true
                                    else
                                        set[id] = nil
                                    end
                                    if next(set) == nil then
                                        ApplyExpacSelection(nil)
                                        if widgets.all then
                                            widgets.all:SetChecked(true)
                                        end
                                    else
                                        ApplyExpacSelection(set)
                                        if widgets.all then
                                            widgets.all:SetChecked(false)
                                        end
                                    end
                                end,
                            })
                        end
                    end
                    return items
                end,
            })
            expacDropdown:HookScript("OnEnter", function(myself)
                local filter = WH:NormalizeExpansionFilter(CurrentExpacFilter())
                if not filter then
                    return
                end
                local names = {}
                for _, id in ipairs(WH:GetKnownExpansionIDs()) do
                    if filter[id] and OneWoW:GetExpansionName(id) then
                        tinsert(names, WH:GetExpansionDisplayName(id))
                    end
                end
                if #names < 2 then
                    return
                end
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(format(L["EXPAC_FILTER_N"], #names), 1, 1, 1)
                for _, expansionName in ipairs(names) do
                    GameTooltip:AddLine(expansionName, 0.85, 0.85, 0.85)
                end
                GameTooltip:Show()
            end)
            expacDropdown:HookScript("OnLeave", function()
                GameTooltip:Hide()
            end)
            infoBarFrame.expacDropdown = expacDropdown
            infoBarFrame.expacText = expacText
        end

        if config.categoryManagerCallback then
            local categoriesBtn = CreateSuiteIconButton(infoBarFrame, "_1wUsed\\manage.png")
            categoriesBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, btnY)
            categoriesBtn:SetScript("OnClick", function()
                config.categoryManagerCallback(GetController())
            end)
            categoriesBtn:HookScript("OnEnter", function(myself)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(CATEGORIES, 1, 1, 1)
                GameTooltip:Show()
            end)
            categoriesBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
            infoBarFrame.categoriesBtn = categoriesBtn
        end

        if config.exploreCallback then
            local exploreBtn = CreateSuiteIconButton(infoBarFrame, "Features\\bags.png")
            exploreBtn:SetScript("OnClick", function()
                config.exploreCallback()
            end)
            exploreBtn:HookScript("OnEnter", function(myself)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                local tip = L["SWITCH_TO_EXPLORER"]
                if config.guiTargetKey == "BankGUI" or config.guiTargetKey == "GuildBankGUI" then
                    if ns.Explorer:IsBankActive() then
                        tip = L["SWITCH_TO_BANK"]
                    end
                elseif ns.Explorer:IsBagsActive() then
                    tip = L["SWITCH_TO_BAGS"]
                end
                GameTooltip:SetText(tip, 1, 1, 1)
                GameTooltip:Show()
            end)
            exploreBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
            infoBarFrame.exploreBtn = exploreBtn
        end

        if config.cleanupCallback then
            local cleanupBtn = CreateSuiteIconButton(infoBarFrame, "_1wUsed\\sort.png")
            if infoBarFrame.categoriesBtn then
                cleanupBtn:SetPoint("RIGHT", infoBarFrame.categoriesBtn, "LEFT", -4, 0)
            elseif infoBarFrame.exploreBtn then
                cleanupBtn:SetPoint("RIGHT", infoBarFrame.exploreBtn, "LEFT", -4, 0)
            else
                cleanupBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, btnY)
            end
            cleanupBtn:SetScript("OnClick", function()
                config.cleanupCallback(GetController())
            end)
            cleanupBtn:HookScript("OnEnter", function(myself)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                GameTooltip:SetText(L["CLEANUP"], 1, 1, 1)
                GameTooltip:Show()
            end)
            cleanupBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
            infoBarFrame.cleanupBtn = cleanupBtn
        end

        local searchBox = OneWoW_GUI:CreateEditBox(infoBarFrame, {
            name = config.searchName,
            height = 22,
            placeholderText = L["SEARCH_ITEMS"],
            onTextChanged = function(text)
                UpdateSaveSearchButton(infoBarFrame and infoBarFrame.searchBox)
                UpdateSearchTransferButton(infoBarFrame and infoBarFrame.searchBox)
                local controller = GetController()
                if config.onSearchChanged then
                    config.onSearchChanged(text, controller)
                elseif controller and controller.OnSearchChanged then
                    controller:OnSearchChanged(text)
                else
                    local gui = GetGUI()
                    if gui then gui:OnSearchChanged(text) end
                end
            end,
        })

        local saveSearchBtn
        if config.savedSearches then
            saveSearchBtn = CreateSuiteIconButton(infoBarFrame, "_1wUsed\\save.png")
            saveSearchBtn:SetScript("OnClick", function(myself)
                if not myself.canSaveSearch then return end
                ShowSavedSearchNamePopup(searchBox)
            end)
            saveSearchBtn:HookScript("OnEnter", function(myself)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                if myself.canSaveSearch then
                    GameTooltip:SetText(L["SAVE_SEARCH_TOOLTIP"], 1, 1, 1)
                else
                    GameTooltip:SetText(L["SAVE_SEARCH_EMPTY_TOOLTIP"], 1, 1, 1)
                end
                GameTooltip:Show()
            end)
            saveSearchBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
            infoBarFrame.saveSearchBtn = saveSearchBtn
        end

        local searchTransferBtn
        local searchTransfer = config.searchTransfer
        if searchTransfer then
            if searchTransfer.icon then
                searchTransferBtn = CreateSuiteIconButton(infoBarFrame, searchTransfer.icon)
            else
                searchTransferBtn = OneWoW_GUI:CreateAtlasIconButton(infoBarFrame, {
                    atlas = searchTransfer.atlas,
                    width = 20,
                    height = 20,
                })
            end
            searchTransferBtn:SetScript("OnClick", function(myself)
                if not myself.canTransfer then return end
                local query = GetRealSearchText(searchBox)
                if not query or not ns.BankController then return end
                if searchTransfer.direction == "toBank" then
                    ns.BankController:TransferSearchToBank(query)
                elseif searchTransfer.direction == "fromBank" then
                    ns.BankController:TransferSearchFromBank(query)
                end
            end)
            searchTransferBtn:HookScript("OnEnter", function(myself)
                GameTooltip:SetOwner(myself, "ANCHOR_TOP")
                if myself.canTransfer and searchTransfer.tooltipKey then
                    GameTooltip:SetText(L[searchTransfer.tooltipKey], 1, 1, 1)
                elseif searchTransfer.disabledTooltipKey
                    and searchTransfer.direction == "toBank"
                    and not ns.bankOpen
                    and not ns.guildBankOpen then
                    GameTooltip:SetText(L[searchTransfer.disabledTooltipKey], 1, 1, 1)
                elseif searchTransfer.emptyTooltipKey then
                    GameTooltip:SetText(L[searchTransfer.emptyTooltipKey], 1, 1, 1)
                end
                GameTooltip:Show()
            end)
            searchTransferBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
            infoBarFrame.searchTransferBtn = searchTransferBtn
        end

        local bagsHelpBtn = OneWoW_GUI:CreateKeywordHelpButton(infoBarFrame, { editBox = searchBox, size = 20 })

        infoBarFrame.searchHelpBtn = bagsHelpBtn
        AnchorSearchRowChrome(searchY, leftInset, rightInset, true)

        OneWoW_GUI:AttachSearchTooltip(searchBox)
        searchBox:HookScript("OnEditFocusGained", function(myself)
            ShowSearchHistoryMenu(myself)
        end)
        searchBox:HookScript("OnEditFocusLost", function(myself)
            CommitSearchText(myself)
            C_Timer.After(0.05, function()
                if not IsMouseOverSearchHistory(myself) then
                    HideSearchHistoryMenu()
                end
            end)
        end)
        searchBox:HookScript("OnEnterPressed", function(myself)
            CommitSearchText(myself)
            myself:ClearFocus()
        end)
        searchBox:HookScript("OnEscapePressed", function()
            HideSearchHistoryMenu()
        end)
        infoBarFrame.searchBox = searchBox
        UpdateSaveSearchButton(searchBox)
        UpdateSearchTransferButton(searchBox)

        infoBarFrame:HookScript("OnSizeChanged", function()
            bar:Reflow()
        end)
        local window = parent and parent:GetParent()
        local titleBar = window and window.titleBar
        if titleBar then
            local host = infoBarFrame
            titleBar._owbInfoBarDocks = titleBar._owbInfoBarDocks or {}
            tinsert(titleBar._owbInfoBarDocks, function(inset)
                host._dockInset = inset
                if host == infoBarFrame then bar:Reflow() end
            end)
            titleBar:SetDockInsetTarget(function(inset)
                for _, applyDock in ipairs(titleBar._owbInfoBarDocks) do
                    applyDock(inset)
                end
            end)
        end
        bar:UpdateVisibility()
        return infoBarFrame
    end

    function bar:UpdateViewButtons()
        if not infoBarFrame then return end
        local db = ns:GetDB()
        local controller = GetController()
        local rawMode = controller and controller.GetViewMode and controller:GetViewMode() or db.global[config.viewModeDBKey] or config.viewModes[1].mode
        local showHeader = GetShowHeader(db)
        local showSearch = GetShowSearch(db)

        if infoBarFrame.viewModeDropdown and infoBarFrame.viewModeText then
            if showHeader then
                infoBarFrame.viewModeDropdown:Show()
                infoBarFrame.viewModeText:SetText(viewModeLabel(effectiveViewMode(rawMode)))
            else
                infoBarFrame.viewModeDropdown:Hide()
            end
        end

        local explorerActive = false
        if config.guiTargetKey == "BankGUI" or config.guiTargetKey == "GuildBankGUI" then
            explorerActive = ns.Explorer:IsBankActive()
        else
            explorerActive = ns.Explorer:IsBagsActive()
        end

        if infoBarFrame.cleanupBtn then
            infoBarFrame.cleanupBtn:SetShown(showHeader and not explorerActive)
        end

        if infoBarFrame.categoriesBtn then
            infoBarFrame.categoriesBtn:SetShown(showHeader)
        end

        if infoBarFrame.exploreBtn then
            infoBarFrame.exploreBtn:SetShown(showHeader)
        end

        if infoBarFrame.searchBox then
            if not showSearch then
                HideSearchHistoryMenu()
            end
            infoBarFrame.searchBox:SetShown(showSearch)
            UpdateSaveSearchButton(infoBarFrame.searchBox)
            UpdateSearchTransferButton(infoBarFrame.searchBox)
        end

        if infoBarFrame.saveSearchBtn then
            infoBarFrame.saveSearchBtn:SetShown(showSearch)
        end

        if infoBarFrame.searchTransferBtn then
            infoBarFrame.searchTransferBtn:SetShown(showSearch)
        end

        if infoBarFrame.searchHelpBtn then
            infoBarFrame.searchHelpBtn:SetShown(showSearch)
        end

        if config.expacFilter and infoBarFrame.expacDropdown then
            local ef = config.expacFilter
            local showExpac = showHeader and GetExpacEnabled(db)
            infoBarFrame.expacDropdown:SetShown(showExpac == true)
            if showExpac and infoBarFrame.expacText then
                local activeFilter = controller and controller.GetExpansionFilter and controller:GetExpansionFilter() or ns[ef.filterKey]
                infoBarFrame.expacText:SetText(FormatExpacDropdownText(activeFilter))
            end
        end

        bar:Reflow()
    end

    local function WidgetHeight(widget, fallback)
        if widget and widget.GetHeight then
            local h = widget:GetHeight()
            if h and h > 1 then return h end
        end
        return fallback
    end

    local function ShownWidth(widget)
        if widget and widget.IsShown and widget:IsShown() and widget.GetWidth then
            local w = widget:GetWidth()
            if w and w > 1 then return w end
        end
        return 0
    end

    local function FitDropdownWidth(dropdown)
        if not dropdown or not dropdown:IsShown() then return 0 end
        if dropdown.FitToFont then dropdown:FitToFont() end
        local text = dropdown._text
        local textW = 0
        if text then
            if text.GetUnboundedStringWidth then
                textW = text:GetUnboundedStringWidth() or 0
            else
                textW = text:GetStringWidth() or 0
            end
        end
        local arrowW = 10
        if dropdown._arrow and dropdown._arrow.GetWidth then
            local aw = dropdown._arrow:GetWidth()
            if aw and aw > 1 then arrowW = aw end
        end
        local width = ceil(textW + 8 + arrowW + 18)
        if width < 64 then width = 64 end
        dropdown:SetWidth(width)
        return width
    end

    --- Grow filter dropdowns to their text. Wrap the expansion dropdown when
    --- the header row cannot hold both labels, and record the width the
    --- window needs so a single label is not clipped.
    function bar:Reflow()
        if not infoBarFrame or infoBarFrame._reflowing then return end
        infoBarFrame._reflowing = true

        local db = ns:GetDB()
        local showHeader = GetShowHeader(db)
        local showSearch = GetShowSearch(db)
        local leftInset, rightInset = GetFactoryChromeInsets()
        local dockInset = infoBarFrame._dockInset or 0
        rightInset = max(rightInset, dockInset)
        local gap = OneWoW_GUI:GetSpacing("SM")

        local view = infoBarFrame.viewModeDropdown
        local expac = infoBarFrame.expacDropdown
        local viewW = (showHeader and view) and FitDropdownWidth(view) or 0
        local expacW = (showHeader and expac) and FitDropdownWidth(expac) or 0

        local rowH = 22
        if viewW > 0 then rowH = max(rowH, WidgetHeight(view, 22)) end
        if expacW > 0 then rowH = max(rowH, WidgetHeight(expac, 22)) end
        if showHeader and infoBarFrame.categoriesBtn and infoBarFrame.categoriesBtn:IsShown() then
            rowH = max(rowH, WidgetHeight(infoBarFrame.categoriesBtn, 20))
        end
        if showHeader and infoBarFrame.cleanupBtn and infoBarFrame.cleanupBtn:IsShown() then
            rowH = max(rowH, WidgetHeight(infoBarFrame.cleanupBtn, 20))
        end
        if showHeader and infoBarFrame.exploreBtn and infoBarFrame.exploreBtn:IsShown() then
            rowH = max(rowH, WidgetHeight(infoBarFrame.exploreBtn, 20))
        end
        local headerRow = rowH + gap

        local rightCluster = 0
        local catW = showHeader and ShownWidth(infoBarFrame.categoriesBtn) or 0
        local cleanW = showHeader and ShownWidth(infoBarFrame.cleanupBtn) or 0
        local exploreW = showHeader and ShownWidth(infoBarFrame.exploreBtn) or 0
        if catW > 0 then rightCluster = rightCluster + catW end
        if cleanW > 0 then
            if rightCluster > 0 then rightCluster = rightCluster + 4 end
            rightCluster = rightCluster + cleanW
        end
        if exploreW > 0 then
            if rightCluster > 0 then rightCluster = rightCluster + 4 end
            rightCluster = rightCluster + exploreW
        end

        local frameW = infoBarFrame:GetWidth() or 0
        local available = frameW - leftInset - rightInset - rightCluster - gap
        local wrapped = false
        if expacW > 0 and viewW > 0 and available > 1 and (viewW + gap + expacW) > available then
            wrapped = true
        end

        local headerH = 0
        if showHeader and (viewW > 0 or expacW > 0 or rightCluster > 0) then
            headerH = wrapped and (headerRow * 2) or headerRow
        end

        local function RowY(rowIndex, controlH)
            local rowTop = (rowIndex - 1) * headerRow
            return -(rowTop + floor((headerRow - controlH) / 2))
        end

        if showHeader and view and viewW > 0 then
            view:ClearAllPoints()
            view:SetPoint("TOPLEFT", infoBarFrame, "TOPLEFT", leftInset, RowY(1, WidgetHeight(view, 22)))
        end
        if showHeader and expac and expacW > 0 then
            expac:ClearAllPoints()
            if wrapped or viewW == 0 then
                expac:SetPoint("TOPLEFT", infoBarFrame, "TOPLEFT", leftInset, RowY(wrapped and 2 or 1, WidgetHeight(expac, 22)))
            else
                expac:SetPoint("TOPLEFT", view, "TOPRIGHT", gap, 0)
            end
        end

        local yRight = RowY(1, WidgetHeight(infoBarFrame.categoriesBtn or infoBarFrame.cleanupBtn or infoBarFrame.exploreBtn, 20))
        if showHeader and infoBarFrame.categoriesBtn and infoBarFrame.categoriesBtn:IsShown() then
            infoBarFrame.categoriesBtn:ClearAllPoints()
            infoBarFrame.categoriesBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, yRight)
        end
        if showHeader and infoBarFrame.cleanupBtn and infoBarFrame.cleanupBtn:IsShown() then
            infoBarFrame.cleanupBtn:ClearAllPoints()
            if infoBarFrame.categoriesBtn and infoBarFrame.categoriesBtn:IsShown() then
                infoBarFrame.cleanupBtn:SetPoint("RIGHT", infoBarFrame.categoriesBtn, "LEFT", -4, 0)
            else
                infoBarFrame.cleanupBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, yRight)
            end
        end
        if showHeader and infoBarFrame.exploreBtn and infoBarFrame.exploreBtn:IsShown() then
            infoBarFrame.exploreBtn:ClearAllPoints()
            if infoBarFrame.cleanupBtn and infoBarFrame.cleanupBtn:IsShown() then
                infoBarFrame.exploreBtn:SetPoint("RIGHT", infoBarFrame.cleanupBtn, "LEFT", -4, 0)
            elseif infoBarFrame.categoriesBtn and infoBarFrame.categoriesBtn:IsShown() then
                infoBarFrame.exploreBtn:SetPoint("RIGHT", infoBarFrame.categoriesBtn, "LEFT", -4, 0)
            else
                infoBarFrame.exploreBtn:SetPoint("TOPRIGHT", infoBarFrame, "TOPRIGHT", -rightInset, yRight)
            end
        end

        local searchH = 0
        if showSearch and infoBarFrame.searchBox then
            local boxH = WidgetHeight(infoBarFrame.searchBox, 22)
            searchH = boxH + gap
            local searchY = -(headerH + floor((searchH - boxH) / 2))
            AnchorSearchRowChrome(searchY, leftInset, rightInset, true)
        end

        -- With both rows disabled, keep the first item slot clear of the dock.
        local newHeight = max(headerH + searchH, dockInset > 0 and headerRow or 0)
        if newHeight == 0 then
            HideSearchHistoryMenu()
            infoBarFrame:Hide()
        else
            infoBarFrame:SetHeight(newHeight)
            infoBarFrame:Show()
        end

        local widest = max(viewW, expacW)
        local window = infoBarFrame:GetParent() and infoBarFrame:GetParent():GetParent()
        if window then
            window._owbChromeMinWidth = leftInset + widest + gap + rightCluster + rightInset
        end

        infoBarFrame._reflowing = false
    end

    function bar:UpdateVisibility()
        if not infoBarFrame then return end
        bar:UpdateViewButtons()
    end

    function bar:GetSearchText()
        if infoBarFrame and infoBarFrame.searchBox then
            if infoBarFrame.searchBox.GetSearchText then
                return infoBarFrame.searchBox:GetSearchText()
            end
            return infoBarFrame.searchBox:GetText() or ""
        end
        return ""
    end

    function bar:ClearSearch()
        if infoBarFrame and infoBarFrame.searchBox then
            HideSearchHistoryMenu()
            infoBarFrame.searchBox:SetText("")
            infoBarFrame.searchBox:ClearFocus()
            if infoBarFrame.searchBox.RestorePlaceholder then
                infoBarFrame.searchBox:RestorePlaceholder()
            elseif infoBarFrame.searchBox.placeholderText and infoBarFrame.searchBox.placeholderText ~= "" then
                infoBarFrame.searchBox:SetText(infoBarFrame.searchBox.placeholderText)
                infoBarFrame.searchBox:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_MUTED"))
            end
        end
    end

    function bar:GetFrame()
        return infoBarFrame
    end

    function bar:Reset()
        if infoBarFrame then
            HideSearchHistoryMenu()
            infoBarFrame:Hide()
            infoBarFrame:SetParent(UIParent)
        end
        infoBarFrame = nil
    end

    return bar
end
