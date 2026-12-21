local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local tinsert, tremove, wipe = tinsert, tremove, wipe

local L = ns.L
ns.UI = ns.UI or {}

local trackingDialog

local function JoinNames(names)
    if #names == 0 then
        return L["TRACKING_BAR_NOT_SET"]
    end
    return table.concat(names, ", ")
end

local function CurrencyName(id)
    local info = C_CurrencyInfo.GetCurrencyInfo(id)
    if info and info.name and info.name ~= "" then
        return info.name
    end
    return CURRENCY .. " " .. id
end

--- Headers and tracking controls share the same slot and native fallback.
---@param host Frame
---@param currencyID number
---@return Frame|Texture
function ns.UI.PaintTrackedCurrency(host, currencyID)
    local icon = host.currencyTexture
    if not icon then
        icon = host:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("CENTER")
        host.currencyTexture = icon
    end
    local info = C_CurrencyInfo.GetCurrencyInfo(currencyID)
    local fileID = info and info.iconFileID
    icon:SetTexture(fileID and fileID > 0 and fileID or "Interface\\Icons\\INV_Misc_QuestionMark")
    local design = OneWoW_GUI:GetIconSlot("alttracker:currency:" .. currencyID)
    local canvas = OneWoW_GUI:ApplyIconDesign(host, design, 18, nil, false)
    icon:SetShown(not canvas)
    return canvas or icon
end

local function CollectRaidNames()
    local names = {}
    local sd = ns.SeasonData
    for _, raid in ipairs(sd.raids) do
        local journalInstanceID = sd:ResolveRaid(raid)
        local name
        if journalInstanceID then
            name = EJ_GetInstanceInfo(journalInstanceID)
        end
        tinsert(names, name or L[raid.labelKey])
    end
    return names
end

local function CollectDungeonNames()
    local names = {}
    local sd = ns.SeasonData
    for _, dung in ipairs(sd.dungeons) do
        local mapID = sd:ResolveDungeonMapID(dung)
        local name
        if mapID and mapID > 0 then
            name = C_ChallengeMode.GetMapUIInfo(mapID)
        end
        tinsert(names, name or dung.name)
    end
    return names
end

local function CollectWorldBossNames()
    local names = {}
    local ids = ns:GetProgressList("worldBossQuestIDs")
    for i = 1, #ids do
        local questID = ids[i]
        local name = C_QuestLog.GetTitleForQuestID(questID)
        tinsert(names, name or (L["OVERRIDE_ENTER_QUEST_ID"] .. " " .. questID))
    end
    return names
end

local function CollectWeeklyNames()
    local names = {}
    local list = ns:GetProgressList("weeklyActivityQuests")
    for _, entry in ipairs(list) do
        local name
        if entry.localeKey then
            name = L[entry.localeKey]
        elseif entry.name then
            name = entry.name
        else
            local ids = entry.questIDs
            if type(ids) == "table" and ids[1] then
                name = C_QuestLog.GetTitleForQuestID(ids[1])
            elseif entry.questID then
                name = C_QuestLog.GetTitleForQuestID(entry.questID)
            end
        end
        if name then
            tinsert(names, name)
        end
    end
    return names
end

local function CollectCurrencyNames()
    local names = {}
    local ids = ns:GetProgressList("trackedCurrencyIDs")
    for i = 1, #ids do
        tinsert(names, CurrencyName(ids[i]))
    end
    return names
end

--- Name lists Progress is tracking (season data + player overrides).
---@return table lists
function ns.UI.GetProgressTrackingLists()
    return {
        raids = CollectRaidNames(),
        dungeons = CollectDungeonNames(),
        bosses = CollectWorldBossNames(),
        weeklies = CollectWeeklyNames(),
        currencies = CollectCurrencyNames(),
    }
end

--- Season name and client patch for the Progress identity bar.
---@return string title
---@return string version
function ns.UI.GetSeasonIdentity()
    local sd = ns.SeasonData
    local title = sd:GetCurrentSeasonLabel()
    if not title then
        title = OneWoW:GetExpansionName(LE_EXPANSION_LEVEL_CURRENT) or ""
    end
    local patch = sd:GetClientPatchDisplay()
    local version = ""
    if patch ~= "" then
        version = GAME_VERSION_LABEL .. " " .. patch
    end
    return title, version
end

local function NotifyStrip()
    local progressTab = ns.UI.progressTabFrame
    if progressTab then
        ns.UI.RefreshTrackingBar(progressTab)
    end
end

local function NotifyCurrencies()
    if ns.UI.NotifyTrackedCurrenciesChanged then
        ns.UI.NotifyTrackedCurrenciesChanged()
    else
        NotifyStrip()
    end
end

--- The column menu and tracking dialog can both be open during an edit.
---@param currencyID number
function ns.UI.EditTrackedCurrencyIcon(currencyID)
    OneWoW_GUI:ShowIconSlotPicker("alttracker:currency:" .. currencyID, {
        allowClear = true,
        onAccept = function()
            if trackingDialog and trackingDialog.frame:IsShown() then
                trackingDialog.RebuildCurrencies()
            end
            NotifyCurrencies()
        end,
    })
end

local function MakeInfoRow(parent, text)
    local row = OneWoW_GUI:CreateFrame(parent, {
        height = 26,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local fs = OneWoW_GUI:CreateFS(row, 12)
    fs:SetPoint("LEFT", 10, 0)
    fs:SetPoint("RIGHT", -10, 0)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
    row.label = fs
    return row
end

local function MakeEditRow(parent, leftText, nameText)
    local row = OneWoW_GUI:CreateFrame(parent, {
        height = 28,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local left = OneWoW_GUI:CreateFS(row, 10)
    left:SetPoint("LEFT", 10, 0)
    left:SetWidth(70)
    left:SetText(leftText)
    OneWoW_GUI:BindThemeColor(left, "text", "TEXT_MUTED")
    local name = OneWoW_GUI:CreateFS(row, 12)
    name:SetPoint("LEFT", left, "RIGHT", 8, 0)
    name:SetPoint("RIGHT", row, "RIGHT", -88, 0)
    name:SetJustifyH("LEFT")
    name:SetText(nameText)
    OneWoW_GUI:BindThemeColor(name, "text", "TEXT_PRIMARY")
    row.leftText = left
    row.nameText = name
    return row
end

local function MakeTitle(parent, text)
    local host = OneWoW_GUI:CreateLayoutFrame(parent)
    host:SetHeight(22)
    local title = OneWoW_GUI:CreateFS(host, 13)
    title:SetPoint("LEFT", 2, 0)
    title:SetPoint("RIGHT", -2, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    title:SetText(text)
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")
    host.titleText = title
    host.bottomY = -22
    return host
end

local function HideSpare(pool, used)
    for i = used + 1, #pool do
        pool[i]:Hide()
    end
end

local function MakeRemoveButton(row, onClick)
    local btn = OneWoW_GUI:CreateFitTextButton(row, {
        text = REMOVE,
        height = 20,
        danger = true,
        onClick = onClick,
    })
    btn:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    return btn
end

local function SetBlockHeight(block, height)
    block._h = height
    block:SetHeight(height)
end

local function BuildDialog()
    local result = OneWoW_GUI:CreateDialog({
        name = "OneWoWProgressTrackingDialog",
        showBrand = true,
        title = L["STATUS_TITLE"],
        width = 640,
        height = 700,
        titleHeight = 26,
        showScrollFrame = true,
        buttons = {
            {
                text = L["OVERRIDE_RESET_DEFAULTS"],
                onClick = function()
                    local dialog = OneWoW_GUI:CreateConfirmDialog({
                        title = L["OVERRIDE_RESET_DEFAULTS"],
                        message = CONFIRM_RESET_SETTINGS,
                        buttons = {
                            {
                                text = RESET,
                                onClick = function(confirmFrame)
                                    confirmFrame:Hide()
                                    ns:ResetCurrencyTracking()
                                    local progress = ns.db.global.overrides.progress
                                    progress.worldBossQuestIDs = nil
                                    progress.weeklyActivityQuests = nil
                                    if trackingDialog and trackingDialog.Rebuild then
                                        trackingDialog.Rebuild()
                                    end
                                    NotifyCurrencies()
                                end,
                            },
                            { text = CANCEL, onClick = function(confirmFrame) confirmFrame:Hide() end },
                        },
                    })
                    dialog.frame:Show()
                end,
            },
            {
                text = CLOSE,
                onClick = function(frame)
                    frame:Hide()
                end,
            },
        },
        relayout = function()
            if trackingDialog and trackingDialog.Rebuild then
                trackingDialog.Rebuild()
            end
        end,
    })

    local frame = result.frame
    local sc = result.scrollContent
    local pad = OneWoW_GUI:GetSpacing("SM")

    local identityWrap = OneWoW_GUI:CreateFrame(sc, {
        height = 36,
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local identityVersion = OneWoW_GUI:CreateFS(identityWrap, 11)
    identityVersion:SetJustifyH("RIGHT")
    identityVersion:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(identityVersion, "text", "TEXT_MUTED")
    local identityTitle = OneWoW_GUI:CreateFS(identityWrap, 13)
    identityTitle:SetJustifyH("LEFT")
    identityTitle:SetWordWrap(false)
    OneWoW_GUI:BindThemeColor(identityTitle, "text", "TEXT_PRIMARY")

    local function LayoutIdentity()
        local verW = math.max(identityVersion:GetStringWidth() or 0, 1)
        identityVersion:ClearAllPoints()
        identityVersion:SetPoint("RIGHT", identityWrap, "RIGHT", -10, 0)
        identityVersion:SetWidth(verW)
        identityTitle:ClearAllPoints()
        identityTitle:SetPoint("LEFT", identityWrap, "LEFT", 10, 0)
        identityTitle:SetPoint("RIGHT", identityVersion, "LEFT", -8, 0)
    end

    local function RebuildIdentity()
        local title, version = ns.UI.GetSeasonIdentity()
        identityTitle:SetText(title)
        identityVersion:SetText(version)
        LayoutIdentity()
    end
    RebuildIdentity()

    local introInset = OneWoW_GUI:GetSpacing("SM")
    local introWrap = OneWoW_GUI:CreateFrame(sc, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local intro = OneWoW_GUI:CreateFS(introWrap, 12)
    intro:SetPoint("TOPLEFT", introInset, -introInset)
    intro:SetPoint("TOPRIGHT", -introInset, -introInset)
    intro:SetJustifyH("LEFT")
    intro:SetWordWrap(true)
    intro:SetSpacing(3)
    intro:SetText(L["OVERRIDE_SYSTEM_DESC"])
    OneWoW_GUI:BindThemeColor(intro, "text", "TEXT_SECONDARY")
    function introWrap:GetMeasuredHeight()
        local width = self:GetWidth() or 0
        if width > introInset * 2 + 20 then
            intro:SetWidth(width - introInset * 2)
        end
        intro:SetText(intro:GetText() or "")
        return (intro:GetStringHeight() or 12) + introInset * 2
    end

    local seasonBlock = CreateFrame("Frame", nil, sc)
    local bossBlock = CreateFrame("Frame", nil, sc)
    local currencyBlock = CreateFrame("Frame", nil, sc)

    local noteWrap = OneWoW_GUI:CreateFrame(sc, {
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local note = OneWoW_GUI:CreateFS(noteWrap, 10)
    note:SetPoint("TOPLEFT", introInset, -introInset)
    note:SetPoint("TOPRIGHT", -introInset, -introInset)
    note:SetJustifyH("LEFT")
    note:SetWordWrap(true)
    note:SetText(L["OVERRIDE_CURRENCY_LOGIN_NOTE"])
    OneWoW_GUI:BindThemeColor(note, "text", "TEXT_MUTED")
    function noteWrap:GetMeasuredHeight()
        local width = self:GetWidth() or 0
        if width > introInset * 2 + 20 then
            note:SetWidth(width - introInset * 2)
        end
        note:SetText(note:GetText() or "")
        return (note:GetStringHeight() or 10) + introInset * 2
    end

    local seasonRows = {}
    local bossRows = {}
    local currencyRows = {}
    local extraRows = {}

    local seasonHeader = MakeTitle(seasonBlock, RAIDS)
    seasonHeader:SetPoint("TOPLEFT", 0, 0)
    seasonHeader:SetPoint("TOPRIGHT", 0, 0)
    local dungeonLine = OneWoW_GUI:CreateFrame(seasonBlock, {
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local dungeonText = OneWoW_GUI:CreateFS(dungeonLine, 11)
    dungeonText:SetPoint("TOPLEFT", 8, -6)
    dungeonText:SetPoint("TOPRIGHT", -8, -6)
    dungeonText:SetJustifyH("LEFT")
    dungeonText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(dungeonText, "text", "TEXT_SECONDARY")
    local weeklyLine = OneWoW_GUI:CreateFrame(seasonBlock, {
        bgColor = "BG_TERTIARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local weeklyText = OneWoW_GUI:CreateFS(weeklyLine, 11)
    weeklyText:SetPoint("TOPLEFT", 8, -6)
    weeklyText:SetPoint("TOPRIGHT", -8, -6)
    weeklyText:SetJustifyH("LEFT")
    weeklyText:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(weeklyText, "text", "TEXT_SECONDARY")

    local bossHeader = MakeTitle(bossBlock, L["OVERRIDE_WORLD_BOSS_QUEST"])
    bossHeader:SetPoint("TOPLEFT", 0, 0)
    bossHeader:SetPoint("TOPRIGHT", 0, 0)
    local addBossRow = OneWoW_GUI:CreateFrame(bossBlock, {
        height = 28,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local addBossLabel = OneWoW_GUI:CreateFS(addBossRow, 10)
    addBossLabel:SetPoint("LEFT", 8, 0)
    addBossLabel:SetText(L["OVERRIDE_ENTER_QUEST_ID"])
    OneWoW_GUI:BindThemeColor(addBossLabel, "text", "TEXT_SECONDARY")
    local addBossBtn
    local addBossBox = OneWoW_GUI:CreateEditBox(addBossRow, {
        width = 90,
        height = 22,
        onEnterPressed = function() addBossBtn:Click() end,
    })
    addBossBox:SetPoint("LEFT", addBossLabel, "RIGHT", 8, 0)
    addBossBox:SetNumeric(true)
    addBossBox:SetMaxLetters(8)
    local RebuildBosses, RebuildCurrencies

    addBossBtn = OneWoW_GUI:CreateFitTextButton(addBossRow, {
        text = ADD,
        height = 22,
        onClick = function()
            local val = tonumber(addBossBox:GetText()) or 0
            if val <= 0 then return end
            local ids = ns:EnsureProgressList("worldBossQuestIDs")
            for i = 1, #ids do
                if ids[i] == val then return end
            end
            tinsert(ids, val)
            addBossBox:SetText("")
            RebuildBosses()
            NotifyStrip()
        end,
    })
    addBossBtn:SetPoint("LEFT", addBossBox, "RIGHT", 6, 0)

    local currencyHeader = MakeTitle(currencyBlock, L["OVERRIDE_PRESET_CURRENCIES"])
    currencyHeader:SetPoint("TOPLEFT", 0, 0)
    currencyHeader:SetPoint("TOPRIGHT", 0, 0)
    local seasonResetBtn = OneWoW_GUI:CreateFitTextButton(currencyHeader, {
        text = RESET,
        height = 22,
        onClick = function()
            local dialog = OneWoW_GUI:CreateConfirmDialog({
                title = RESET,
                message = CONFIRM_RESET_SETTINGS,
                buttons = {
                    {
                        text = RESET,
                        onClick = function(confirmFrame)
                            confirmFrame:Hide()
                            ns:ResetSeasonCurrencyToggles()
                            RebuildCurrencies()
                            NotifyCurrencies()
                        end,
                    },
                    { text = CANCEL, onClick = function(confirmFrame) confirmFrame:Hide() end },
                },
            })
            dialog.frame:Show()
        end,
    })
    seasonResetBtn:SetPoint("RIGHT", currencyHeader, "RIGHT", -2, 0)
    currencyHeader.titleText:ClearAllPoints()
    currencyHeader.titleText:SetPoint("LEFT", 2, 0)
    currencyHeader.titleText:SetPoint("RIGHT", seasonResetBtn, "LEFT", -8, 0)

    local extrasHeader = MakeTitle(currencyBlock, L["OVERRIDE_ADD_CUSTOM_CURRENCY"])
    local addCurrRow = OneWoW_GUI:CreateFrame(currencyBlock, {
        height = 28,
        bgColor = "BG_SECONDARY",
        borderColor = "BORDER_SUBTLE",
        shadow = true,
    })
    local addCurrLabel = OneWoW_GUI:CreateFS(addCurrRow, 10)
    addCurrLabel:SetPoint("LEFT", 8, 0)
    addCurrLabel:SetText(L["OVERRIDE_ENTER_CURRENCY_ID"])
    OneWoW_GUI:BindThemeColor(addCurrLabel, "text", "TEXT_SECONDARY")
    local addCurrBtn
    local addCurrBox = OneWoW_GUI:CreateEditBox(addCurrRow, {
        width = 90,
        height = 22,
        onEnterPressed = function() addCurrBtn:Click() end,
    })
    addCurrBox:SetPoint("LEFT", addCurrLabel, "RIGHT", 8, 0)
    addCurrBox:SetNumeric(true)
    addCurrBox:SetMaxLetters(8)
    addCurrBtn = OneWoW_GUI:CreateFitTextButton(addCurrRow, {
        text = ADD,
        height = 22,
        onClick = function()
            local val = tonumber(addCurrBox:GetText()) or 0
            local addResult = ns:AddTrackedCurrencyID(val)
            if addResult == "invalid" then return end
            addCurrBox:SetText("")
            RebuildCurrencies()
            NotifyCurrencies()
        end,
    })
    addCurrBtn:SetPoint("LEFT", addCurrBox, "RIGHT", 6, 0)

    local stack

    local function PlaceWrapLine(bubble, textWidget, text, y)
        bubble:ClearAllPoints()
        bubble:SetPoint("TOPLEFT", 0, y)
        bubble:SetPoint("TOPRIGHT", 0, y)
        textWidget:SetText(text)
        local width = sc:GetWidth() or 600
        if width < 200 then width = 600 end
        textWidget:SetWidth(math.max(40, width - 16 - pad * 2))
        local h = (textWidget:GetStringHeight() or 14) + 12
        bubble:SetHeight(h)
        bubble:Show()
        return h
    end

    local function RebuildSeason()
        local y = seasonHeader.bottomY - 6
        local lists = ns.UI.GetProgressTrackingLists()
        for i = 1, #lists.raids do
            local row = seasonRows[i]
            if not row then
                row = MakeInfoRow(seasonBlock, lists.raids[i])
                seasonRows[i] = row
            else
                row.label:SetText(lists.raids[i])
                row:Show()
            end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, y)
            row:SetPoint("TOPRIGHT", 0, y)
            y = y - 30
        end
        HideSpare(seasonRows, #lists.raids)
        local dungeonH = PlaceWrapLine(dungeonLine, dungeonText, L["SUBTAB_MYTHICPLUS"] .. "  " .. JoinNames(lists.dungeons), y - 4)
        y = y - dungeonH - 8
        local weeklyH = PlaceWrapLine(weeklyLine, weeklyText, L["PROGRESS_WEEKLY_ACTIVITIES"] .. "  " .. JoinNames(lists.weeklies), y - 4)
        SetBlockHeight(seasonBlock, math.abs(y) + weeklyH + 12)
        if stack then stack:Refresh() end
    end

    function RebuildBosses()
        local ids = ns:EnsureProgressList("worldBossQuestIDs")
        local y = bossHeader.bottomY - 6
        for i = 1, #ids do
            local questID = ids[i]
            local nm = C_QuestLog.GetTitleForQuestID(questID) or (L["OVERRIDE_ENTER_QUEST_ID"] .. " " .. questID)
            local row = bossRows[i]
            if not row then
                row = MakeEditRow(bossBlock, tostring(questID), nm)
                MakeRemoveButton(row, function()
                    if row._remove then
                        row._remove()
                    end
                end)
                bossRows[i] = row
            else
                row.leftText:SetText(tostring(questID))
                row.nameText:SetText(nm)
                row:Show()
            end
            row._remove = function()
                local list = ns:EnsureProgressList("worldBossQuestIDs")
                for j = #list, 1, -1 do
                    if list[j] == questID then
                        tremove(list, j)
                    end
                end
                RebuildBosses()
                NotifyStrip()
            end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, y)
            row:SetPoint("TOPRIGHT", 0, y)
            y = y - 32
        end
        HideSpare(bossRows, #ids)
        addBossRow:ClearAllPoints()
        addBossRow:SetPoint("TOPLEFT", 0, y)
        addBossRow:SetPoint("TOPRIGHT", 0, y)
        SetBlockHeight(bossBlock, math.abs(y) + 32)
        if stack then stack:Refresh() end
    end

    local function BindCurrencyButton(owner, currencyID)
        local button = owner.currencyButton
        if not button then
            button = OneWoW_GUI:CreateChromeButton(owner, {
                chrome = false,
                onClick = function(myself)
                    ns.UI.EditTrackedCurrencyIcon(myself.currencyID)
                end,
                onEnter = function(myself)
                    GameTooltip:SetOwner(myself, "ANCHOR_RIGHT")
                    GameTooltip:SetText(CurrencyName(myself.currencyID))
                    GameTooltip:AddLine(L["ICON_DESIGNER"], OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
                    GameTooltip:Show()
                end,
                onLeave = GameTooltip_Hide,
            })
            button:SetSize(22, 22)
            owner.currencyButton = button
        end
        button.currencyID = currencyID
        ns.UI.PaintTrackedCurrency(button, currencyID)
        return button
    end

    function RebuildCurrencies()
        local y = currencyHeader.bottomY - 6
        local seasonIDs = ns:GetSeasonCurrencyIDs()
        local innerW = sc:GetWidth() or 600
        if innerW < 200 then innerW = 600 end
        local colW = math.floor((innerW - 8) / 2)
        local rows = math.ceil(#seasonIDs / 2)
        for i = 1, #seasonIDs do
            local currencyID = seasonIDs[i]
            local col = ((i - 1) % 2)
            local rowIndex = math.floor((i - 1) / 2)
            local cb = currencyRows[i]
            if not cb then
                cb = OneWoW_GUI:CreateCheckbox(currencyBlock, {
                    label = CurrencyName(currencyID),
                    checked = ns:IsSeasonCurrencyEnabled(currencyID),
                    labelMaxWidth = colW - 66,
                    onClick = function(myself)
                        if myself._currencyID then
                            ns:SetSeasonCurrencyEnabled(myself._currencyID, myself:GetChecked())
                            NotifyCurrencies()
                        end
                    end,
                })
                currencyRows[i] = cb
            else
                cb.label:SetText(CurrencyName(currencyID))
                cb.label:SetWidth(colW - 66)
                cb:SetChecked(ns:IsSeasonCurrencyEnabled(currencyID))
                cb:Show()
            end
            cb._currencyID = currencyID
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", 30 + col * colW, y - rowIndex * 28)
            local button = BindCurrencyButton(cb, currencyID)
            button:SetPoint("RIGHT", cb, "LEFT", -4, 0)
        end
        HideSpare(currencyRows, #seasonIDs)
        y = y - rows * 28 - 8

        extrasHeader:ClearAllPoints()
        extrasHeader:SetPoint("TOPLEFT", 0, y)
        extrasHeader:SetPoint("TOPRIGHT", 0, y)
        local extrasH = extrasHeader:GetHeight() or 30
        y = y - extrasH - 6

        local extras = ns:GetExtraCurrencyIDs()
        for i = 1, #extras do
            local extraID = extras[i]
            local row = extraRows[i]
            if not row then
                row = MakeEditRow(currencyBlock, tostring(extraID), CurrencyName(extraID))
                MakeRemoveButton(row, function()
                    if row._remove then
                        row._remove()
                    end
                end)
                extraRows[i] = row
            else
                row.leftText:SetText(tostring(extraID))
                row.nameText:SetText(CurrencyName(extraID))
                row:Show()
            end
            local button = BindCurrencyButton(row, extraID)
            button:SetPoint("LEFT", row.leftText, "RIGHT", 4, 0)
            row.nameText:SetPoint("LEFT", button, "RIGHT", 4, 0)
            row._remove = function()
                ns:RemoveExtraCurrencyID(extraID)
                RebuildCurrencies()
                NotifyCurrencies()
            end
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, y)
            row:SetPoint("TOPRIGHT", 0, y)
            y = y - 32
        end
        HideSpare(extraRows, #extras)

        addCurrRow:ClearAllPoints()
        addCurrRow:SetPoint("TOPLEFT", 0, y)
        addCurrRow:SetPoint("TOPRIGHT", 0, y)
        SetBlockHeight(currencyBlock, math.abs(y) + 32)
        if stack then stack:Refresh() end
        OneWoW_GUI:ApplyFontToFrame(frame)
    end

    local function Rebuild()
        RebuildIdentity()
        RebuildSeason()
        RebuildBosses()
        RebuildCurrencies()
    end

    stack = OneWoW_GUI:StackVertically(sc, {
        identityWrap,
        introWrap,
        seasonBlock,
        bossBlock,
        currencyBlock,
        noteWrap,
    }, {
        gap = OneWoW_GUI:GetSpacing("MD"),
        topPadding = pad,
        sidePadding = pad,
        autoHeight = true,
    })

    trackingDialog = {
        frame = frame,
        Rebuild = Rebuild,
        RebuildCurrencies = RebuildCurrencies,
    }

    Rebuild()
    OneWoW_GUI:ApplyFontToFrame(frame)
    return trackingDialog
end

--- Open the Progress tracking dialog (currencies, world bosses, season raids).
function ns.UI.ShowProgressTrackingDialog()
    if not trackingDialog then
        BuildDialog()
    else
        trackingDialog.Rebuild()
        OneWoW_GUI:ApplyFontToFrame(trackingDialog.frame)
    end
    trackingDialog.frame:Show()
    trackingDialog.frame:Raise()
end
