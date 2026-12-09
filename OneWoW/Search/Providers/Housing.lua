-- ============================================================================
-- Housing catalog provider
-- ============================================================================
-- The housing catalog searcher runs on its own. A typed name asks it once,
-- and the rows fill in when it answers.
-- ============================================================================

local _, ns = ...

local tinsert = tinsert
local C_Timer = C_Timer

local CAP = 8
local searcher
local askedText
local readyText
local results = {}

local function EnsureSearcher()
    if searcher then
        return
    end
    searcher = C_HousingCatalog.CreateCatalogSearcher()
    searcher:SetAutoUpdateOnParamChanges(false)
    searcher:SetCollected(true)
    searcher:SetUncollected(true)
    searcher:SetStoredOnly(false)
    searcher:SetResultsUpdatedCallback(function()
        results = searcher:GetCatalogSearchResults() or {}
        readyText = searcher:GetSearchText()
        C_Timer.After(0, function()
            ns.Search:RefreshQuery()
        end)
    end)
end

local function Ask(text)
    EnsureSearcher()
    if askedText == text then
        return
    end
    askedText = text
    readyText = nil
    searcher:SetSearchText(text)
    searcher:RunSearch()
end

ns.SearchRegistry:RegisterProvider({
    id = "housing",
    games = { "retail", "forever" },
    always = true,
    rows = function(query, content)
        if #content == 0 or #query < 2 then
            return nil
        end
        Ask(query)
        if readyText ~= query or #results == 0 then
            return nil
        end
        local hits = {}
        local n = #results
        if n > CAP then
            n = CAP
        end
        for i = 1, n do
            local entryID = results[i]
            local info = C_HousingCatalog.GetCatalogEntryInfo(entryID)
            if info and info.name and info.name ~= "" then
                local name = info.name
                local source = info.sourceText
                local desc = ns.L["SEARCH_LINE_HOUSING"]
                if source and source ~= "" then
                    desc = desc .. "\n" .. source
                end
                tinsert(hits, {
                    entry = {
                        id = "housing:" .. tostring(info.recordID or i),
                        tipKind = info.itemID and "item" or nil,
                        tipID = info.itemID,
                        hintKey = "SEARCH_HINT_HOUSING",
                        control = {
                            kind = "press",
                            press = function()
                                OneWoW.UI:Show("catalog")
                                OneWoW.UI:SelectSubTab("catalog", "housing")
                            end,
                        },
                    },
                    score = 101,
                    installed = true,
                    path = name,
                    title = name,
                    desc = desc,
                    icon = info.iconTexture,
                })
            end
        end
        return hits
    end,
})
