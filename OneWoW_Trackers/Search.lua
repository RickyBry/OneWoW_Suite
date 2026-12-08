-- ============================================================================
-- Tracker search
-- ============================================================================
-- List titles and step labels the player saved.
-- ============================================================================

local _, ns = ...

local tinsert = tinsert

local CAP = 8

OneWoW.SearchRegistry:RegisterProvider({
    id = "trackers",
    always = true,
    rows = function(_, content)
        if #content == 0 or not ns.TrackerData then
            return nil
        end
        local match = OneWoW.SearchRegistry.TextMatches
        local hits = {}
        local lists = ns.TrackerData:GetListsDB()
        for listID, list in pairs(lists) do
            if #hits >= CAP then
                break
            end
            if type(list) == "table" then
                local title = list.title
                local id = listID
                if title and title ~= "" and match(OneWoW.SearchRegistry, title, content) then
                    tinsert(hits, {
                        entry = {
                            id = "tracker:" .. tostring(id),
                            hintKey = "SEARCH_HINT_TRACKER",
                            control = {
                                kind = "press",
                                press = function()
                                    OneWoW_Trackers_API.ShowList(id)
                                end,
                            },
                        },
                        score = 107,
                        installed = true,
                        path = title,
                        title = title,
                        desc = OneWoW.L["SEARCH_LINE_TRACKER"],
                    })
                end
                for _, sec in ipairs(list.sections or {}) do
                    for _, step in ipairs(sec.steps or {}) do
                        if #hits >= CAP then
                            break
                        end
                        local label = step.label
                        if label and label ~= "" and match(OneWoW.SearchRegistry, label, content) then
                            local stepLabel = label
                            tinsert(hits, {
                                entry = {
                                    id = "trackerstep:" .. tostring(id) .. ":" .. tostring(step.key or stepLabel),
                                    hintKey = "SEARCH_HINT_TRACKER",
                                    control = {
                                        kind = "press",
                                        press = function()
                                            OneWoW_Trackers_API.ShowList(id)
                                        end,
                                    },
                                },
                                score = 96,
                                installed = true,
                                path = stepLabel,
                                title = stepLabel,
                                desc = title or OneWoW.L["SEARCH_LINE_TRACKER"],
                            })
                        end
                    end
                end
            end
        end
        if #hits == 0 then
            return nil
        end
        return hits
    end,
})
