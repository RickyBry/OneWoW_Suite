local _, ns = ...

-- Public, cross-addon read surface for the Trackers hub. ns stays private.
OneWoW_Trackers_API = {}

--- Toggle the Trackers module in the suite hub.
function OneWoW_Trackers_API.Toggle()
    OneWoW.UI:Toggle()
end

--- Show the Trackers module in the suite hub.
function OneWoW_Trackers_API.Show()
    OneWoW.UI:Show("trackers")
end

--- Hide the suite hub window.
function OneWoW_Trackers_API.Hide()
    OneWoW.UI:Hide()
end

--- Incomplete steps whose map matches any of `mapIDs`.
---@param mapIDs number[]
---@return table[]
function OneWoW_Trackers_API.GetIncompleteHitsForMap(mapIDs)
    local hits = {}
    local TD = ns.TrackerData
    if not TD or type(mapIDs) ~= "table" then
        return hits
    end

    local mapSet = {}
    for i = 1, #mapIDs do
        local mapID = tonumber(mapIDs[i])
        if mapID then
            mapSet[mapID] = true
        end
    end
    if not next(mapSet) then
        return hits
    end

    local byList = {}
    local lists = TD:GetListsDB()
    for listID, list in pairs(lists) do
        if type(list) == "table" then
            for _, sec in ipairs(list.sections or {}) do
                for _, step in ipairs(sec.steps or {}) do
                    if not TD:IsStepComplete(listID, sec.key, step.key) then
                        local stepMap = tonumber(step.mapID)
                        local match = stepMap and mapSet[stepMap]
                        if not match then
                            local tp = step.trackParams
                            local tpMap = tp and tonumber(tp.mapID)
                            match = tpMap and mapSet[tpMap]
                        end
                        if match then
                            local row = byList[listID]
                            if not row then
                                row = { listID = listID, title = list.title or "", steps = {} }
                                byList[listID] = row
                                hits[#hits + 1] = row
                            end
                            row.steps[#row.steps + 1] = step.label or ""
                        end
                    end
                end
            end
        end
    end
    return hits
end

--- Show Trackers and select `listID` when the tab is ready.
---@param listID string|nil
function OneWoW_Trackers_API.ShowList(listID)
    ns.pendingListSelect = listID
    OneWoW.UI:Show("trackers")
    local tabFrame = OneWoW.UI:GetContentFrame("trackers", "tracker")
    if tabFrame and tabFrame.SelectList and listID then
        tabFrame.SelectList(listID)
        ns.pendingListSelect = nil
    end
end
-- ---------------------------------------------------------------------------
-- Showcase helpers (used by DevTools /1wshots; always restore state)
-- ---------------------------------------------------------------------------

local previewPinnedListID = nil
local previewPinnedWasPinned = false

local function firstTrackerListID()
    if not ns.TrackerData then return nil end
    local lists = ns.TrackerData:GetListsDB()
    if type(lists) ~= "table" then return nil end
    local best = nil
    for id, list in pairs(lists) do
        if type(list) == "table" and (best == nil or tostring(id) < tostring(best)) then
            best = id
        end
    end
    return best
end

--- Select the first tracker list so the detail pane renders real sections and steps.
function OneWoW_Trackers_API.SelectFirstList()
    local id = firstTrackerListID()
    if not id then return false end
    OneWoW_Trackers_API.ShowList(id)
    return true
end

--- Show a floating pinned tracker HUD preview for the first list without permanently pinning it.
function OneWoW_Trackers_API.ShowPinnedPreview()
    local id = firstTrackerListID()
    if not id or not ns.TrackerPinned then return false end
    local list = ns.TrackerData:GetList(id)
    if not list then return false end
    previewPinnedListID = id
    previewPinnedWasPinned = list.pinned == true
    ns.TrackerPinned:Show(id)
    return true
end

--- Hide the floating pinned tracker HUD preview and restore its original pinned flag.
function OneWoW_Trackers_API.HidePinnedPreview()
    if not previewPinnedListID then return end
    local id = previewPinnedListID
    local wasPinned = previewPinnedWasPinned
    previewPinnedListID = nil
    previewPinnedWasPinned = false
    if not wasPinned and ns.TrackerPinned then
        ns.TrackerPinned:Destroy(id)
        local list = ns.TrackerData and ns.TrackerData:GetList(id)
        if list then
            list.pinned = false
        end
    end
end

--- Open the New Tracker / Presets wizard dialog.
function OneWoW_Trackers_API.ShowNewListPreview()
    if ns.TrackerEditor and ns.TrackerEditor.ShowNewListDialog then
        ns.TrackerEditor:ShowNewListDialog()
        return true
    end
    return false
end

--- Open the Custom Tracker list editor form.
function OneWoW_Trackers_API.ShowCustomEditorPreview()
    if ns.TrackerEditor and ns.TrackerEditor.ShowCustomListForm then
        ns.TrackerEditor:ShowCustomListForm()
        return true
    end
    return false
end

--- Open the Trackers waypoint list dialog for the first list.
function OneWoW_Trackers_API.ShowWaypointListPreview()
    local id = firstTrackerListID()
    if not id or not ns.TrackerMapUI or not ns.TrackerMapUI.ShowWaypointList then
        return false
    end
    ns.TrackerMapUI:ShowWaypointList(id)
    return true
end

--- Close all Trackers showcase preview dialogs and floating HUDs.
function OneWoW_Trackers_API.HideAllPreviews()
    OneWoW_Trackers_API.HidePinnedPreview()
    if ns.TrackerEditor and ns.TrackerEditor.CloseAllDialogs then
        ns.TrackerEditor:CloseAllDialogs()
    end
    if ns.TrackerMapUI and ns.TrackerMapUI.CloseWaypointList then
        ns.TrackerMapUI:CloseWaypointList()
    end
end
