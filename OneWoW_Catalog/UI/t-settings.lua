-- Catalog settings: Database Manager via shared OneWoW_GUI row helper.
local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
ns.UI = ns.UI or {}

local function CreateIconChoices(parent)
    local groups = {
        { label = L["QUESTS_DATA_FAVORITES"],
            { "favorite:journal", L["TAB_JOURNAL"] },
            { "favorite:vendors", L["TAB_VENDORS"] },
            { "favorite:quests", L["TAB_QUESTS"] },
            { "favorite:itemSearch", L["TAB_ITEMSEARCH"] },
        },
        { label = L["JOURNAL_COLLECTIONS"],
            { "group:TMog", L["JOURNAL_CARD_TMOG"] },
            { "group:Mount", L["JOURNAL_CARD_MOUNT"] },
            { "group:Pet", L["JOURNAL_CARD_PET"] },
            { "group:Toy", L["JOURNAL_CARD_TOY"] },
            { "group:Housing", L["JOURNAL_CARD_HOUSING"] },
            { "group:Recipe", L["JOURNAL_CARD_RECIPE"] },
            { "group:Quest", L["JOURNAL_CARD_QUEST"] },
            { "collected", COLLECTED },
            { "missing", NOT_COLLECTED },
        },
        { label = L["QUESTS_STATUS_LEGEND_TITLE"],
            { "quest:completed_current", L["QUESTS_STATUS_LEGEND_COMPLETED_CURRENT"] },
            { "quest:completed_warband", L["QUESTS_STATUS_LEGEND_COMPLETED_WARBAND"] },
            { "quest:completed_account", L["QUESTS_STATUS_LEGEND_COMPLETED_ACCOUNT"] },
            { "quest:pending", L["QUESTS_STATUS_LEGEND_PENDING"] },
        },
    }
    for _, group in ipairs(groups) do
        group.header = OneWoW_GUI:CreateSectionHeader(parent, {
            title = L["ICON_DESIGNER"] .. " - " .. group.label, yOffset = 0,
        })
        for _, choice in ipairs(group) do
            local slot = choice[1]
            local preview = OneWoW_GUI:CreateLayoutFrame(parent)
            preview:SetSize(18, 18)
            local function Refresh()
                ns.CardChrome.PaintSlot(preview, slot, 18)
            end
            choice.button = OneWoW_GUI:CreateFitTextButton(parent, {
                text = choice[2],
                height = OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT,
                onClick = function()
                    OneWoW_GUI:ShowIconSlotPicker("catalog:" .. slot, { allowClear = true, onAccept = Refresh })
                end,
            })
            preview:SetPoint("RIGHT", choice.button, "LEFT", -4, 0)
            Refresh()
        end
    end
    return groups
end

function ns.UI.CreateSettingsTab(parent)
    local scrollFrame, scrollContent = OneWoW_GUI:CreateScrollFrame(parent, { width = parent:GetWidth(), height = parent:GetHeight() })
    scrollFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    local sharedL = OneWoW.Locale:GetTable("shared")
    local choices = CreateIconChoices(scrollContent)

    local dbSection = OneWoW_GUI:CreateSectionHeader(scrollContent, { title = sharedL["DATABASE_MANAGER_TITLE"], yOffset = -10 })

    local dbDesc = OneWoW_GUI:CreateFS(scrollContent, 12)
    dbDesc:SetJustifyH("LEFT")
    dbDesc:SetWordWrap(true)
    dbDesc:SetText(sharedL["DATABASE_MANAGER_DESC"])
    dbDesc:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_SECONDARY"))
    dbDesc:SetSpacing(3)

    local coreL = OneWoW.Locale:GetTable("OneWoW")
    -- Reset CatDB learned SavedVariables (runtime overlay) plus TradeSkill.
    local databases = {
        { key = "OneWoW_Catalog",              name = L["SETTINGS_DB_NAME_CATALOG"], desc = L["SETTINGS_DB_DESC_CATALOG"] },
        { key = "OneWoW_CatDB_ZoneDB",         name = coreL["CAT_MOD_TOPIC_ZONE"], desc = coreL["WIZARD_CAT_DATA_ERA_DESC"] },
        { key = "OneWoW_CatDB_NPCDB",          name = coreL["CAT_MOD_TOPIC_NPC"], desc = coreL["WIZARD_CAT_DATA_ERA_DESC"] },
        { key = "OneWoW_CatDB_ItemDB",         name = ITEMS, desc = coreL["WIZARD_CAT_DATA_ERA_DESC"] },
        { key = "OneWoW_CatDB_QuestDBCurrent", name = coreL["CAT_MOD_TOPIC_QUEST"], desc = coreL["WIZARD_CAT_DATA_ERA_DESC"] },
        { key = "OneWoW_CatDB_TradeSkillDB",   name = coreL["CAT_MOD_TRADESKILLDB"], desc = coreL["WIZARD_CAT_DATA_TRADESKILLS_DESC"] },
    }

    local function GetEntryCount(dbKey)
        local svGlobal = _G[dbKey .. "_DB"]
        if not svGlobal then return nil end
        local size = 0
        for _ in pairs(svGlobal) do size = size + 1 end
        return math.max(0, size - 5)
    end

    local rows = {}
    for _, dbData in ipairs(databases) do
        local key = dbData.key
        rows[#rows + 1] = OneWoW_GUI:CreateDatabaseManagerRow(scrollContent, {
            name = dbData.name,
            description = dbData.desc,
            addonKey = key,
            yOffset = 0,
            getEntryCount = function()
                return GetEntryCount(key)
            end,
        })
    end

    local laying = false
    local function Relayout()
        if laying then return end
        laying = true
        local y = -10
        local right = scrollContent:GetWidth() - 15
        for _, group in ipairs(choices) do
            local header = group.header
            header:ClearAllPoints()
            header:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
            header:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, y)
            header:SetHeight(header:GetMeasuredHeight())
            y = y - header:GetHeight() - 8
            local x, height = 15, 0
            for _, choice in ipairs(group) do
                local button = choice.button
                local w = button:GetWidth() + 22
                if x > 15 and x + w > right then
                    x, y = 15, y - height - 6
                    height = 0
                end
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", x + 22, y)
                x = x + w + 10
                height = math.max(height, button:GetHeight())
            end
            y = y - height - 12
        end
        dbSection:ClearAllPoints()
        dbSection:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 0, y)
        dbSection:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", 0, y)
        local sectionH = dbSection:GetMeasuredHeight() or 30
        dbSection:SetHeight(sectionH)
        y = y - sectionH - 8
        local width = (scrollContent:GetWidth() or 0) - 30
        if width < 40 then width = 200 end
        dbDesc:ClearAllPoints()
        dbDesc:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 15, y)
        dbDesc:SetWidth(width)
        local shown = dbDesc:GetText()
        if shown then dbDesc:SetText(shown) end
        local descH = dbDesc:GetStringHeight() or 14
        if descH < 14 then descH = 14 end
        y = y - descH - 10
        for i = 1, #rows do
            local row = rows[i]
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", scrollContent, "TOPLEFT", 15, y)
            row:SetPoint("TOPRIGHT", scrollContent, "TOPRIGHT", -15, y)
            local h = row:GetMeasuredHeight() or row:GetHeight() or 60
            y = y - h - 8
        end
        scrollContent:SetHeight(math.abs(y) + 20)
        laying = false
    end

    OneWoW_GUI:AddFontReflow(scrollContent, Relayout)
    scrollContent:HookScript("OnSizeChanged", Relayout)
    Relayout()
end
