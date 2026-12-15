-- Catalog settings: Database Manager via shared OneWoW_GUI row helper.
local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
ns.UI = ns.UI or {}

function ns.UI.CreateSettingsTab(parent)
    local scrollFrame, scrollContent = OneWoW_GUI:CreateScrollFrame(parent, { width = parent:GetWidth(), height = parent:GetHeight() })
    scrollFrame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    scrollFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)

    local sharedL = OneWoW.Locale:GetTable("shared")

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
