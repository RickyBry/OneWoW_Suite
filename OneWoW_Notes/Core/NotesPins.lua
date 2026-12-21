local _, ns = ...
local L = ns.L

local OneWoW_GUI = OneWoW_GUI
local PinSupport = ns.PinSupport
local C = OneWoW_GUI.Constants

local NotesPins = {}
ns.NotesPins = NotesPins

local todoFramePool = {}

local function NotePinTitle(note)
    return L["CORE_PIN_NOTE_PREFIX"] .. " " .. (note.title or L["CORE_PIN_UNTITLED"])
end

local function AcquireTodoFrame(parent)
    local f = tremove(todoFramePool)
    if f then
        f:SetParent(parent)
        f:ClearAllPoints()
        f:Show()
        return f
    end
    f = CreateFrame("Frame", nil, parent)
    f._checkbox = OneWoW_GUI:CreateCheckbox(f, {
        label = "",
        onClick = function(myself)
            local fn = myself._pinOnClick
            if fn then fn(myself) end
        end,
    })
    f._checkbox:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f._checkbox.label:Hide()
    f._text = OneWoW_GUI:CreateFS(f, 12)
    f._text:SetJustifyH("LEFT")
    f._text:SetWordWrap(true)
    f._text:SetNonSpaceWrap(false)
    return f
end

local function ReleaseTodoFrame(f)
    f:Hide()
    f._checkbox._pinOnClick = nil
    f._checkbox:SetChecked(false)
    tinsert(todoFramePool, f)
end

function NotesPins:Initialize()
    if not ns.notePins then
        ns.notePins = {}
    end

    if ns.NotesData then
        C_Timer.After(0.5, function()
            local allNotes = ns.NotesData:GetAllNotes()
            if allNotes then
                for noteID, note in pairs(allNotes) do
                    if note and type(note) == "table" then
                        local shouldShow = false

                        if note.pinEnabled and not note.manuallyHidden and not note.autoUnpinned then
                            shouldShow = true
                        end

                        if (note.noteType == "daily" or note.noteType == "weekly") and note.alwaysShowOnLogin and not note.manuallyHidden then
                            local hasIncompleteTasks = false
                            if note.todos and #note.todos > 0 then
                                for _, todo in ipairs(note.todos) do
                                    if not todo.completed then
                                        hasIncompleteTasks = true
                                        break
                                    end
                                end
                            end
                            if hasIncompleteTasks then
                                shouldShow = true
                                note.pinEnabled = true
                            end
                        end

                        if shouldShow then
                            self:ShowNotePin(noteID)
                        end
                    end
                end
            end
        end)
    end
end

function NotesPins:ShowNotePin(noteID)
    local NotesData = ns.NotesData
    local note = NotesData:GetAllNotes()[noteID]
    if not note then return end

    return self:CreateNotePin(noteID, note)
end

function NotesPins:HideNotePin(noteID)
    if not ns.notePins or not ns.notePins[noteID] then return end

    local pinFrame = ns.notePins[noteID]
    if pinFrame then
        pinFrame:Hide()
        ns.notePins[noteID] = nil

        if ns.UI and ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
            ns.UI.notesFrame.RefreshNotesList()
        end
    end
end

function NotesPins:HideAllNotePins()
    if not ns.notePins then return end

    for _, pinFrame in pairs(ns.notePins) do
        if pinFrame then
            pinFrame:Hide()
        end
    end

    ns.notePins = {}
end

function NotesPins:CreateNotePin(noteID, note)
    local addon = ns
    if not noteID or not note then return end

    if not addon.notePins then
        addon.notePins = {}
    end

    if addon.notePins[noteID] then
        addon.notePins[noteID]:Show()
        OneWoW_GUI:BringWindowToFront(addon.notePins[noteID])
        addon:BringWindowToFront(addon.notePins[noteID])
        return addon.notePins[noteID]
    end

    local function SavePinGeometry(pinFrame)
        PinSupport.SaveGeometry(pinFrame, ns.db.global.notePinPositions, noteID)
    end

    local pinColor = note.pinColor or "hunter"
    local colorConfig = ns.Config:GetResolvedColorConfig(pinColor)
    local bgColor = colorConfig.background
    local borderColor = colorConfig.border

    local pin = OneWoW_GUI:CreateFrame(UIParent, {
        name = "OneWoW_NotesPin_" .. noteID,
        width = 300,
        height = 400,
        backdrop = C.BACKDROP_SOFT,
        shadow = true,
    })
    pin._cachedWidth = 300
    pin._cachedHeight = 400
    pin:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -50, -50)
    pin:SetResizable(true)
    PinSupport.ApplyPinScale(pin)
    PinSupport.SetPinResizeBounds(pin, 200, 150)
    pin:EnableMouse(true)
    pin:SetScript("OnMouseDown", function(myself)
        OneWoW_GUI:BringWindowToFront(myself)
        if myself.windowInfo then
            addon:BringWindowToFront(myself)
        end
    end)

    local pinAlpha = note.opacity or 0.9
    PinSupport.ApplyOpacityBackdrop(pin, bgColor, pinAlpha, borderColor)
    pin:SetAlpha(1.0)
    pin.noteID = noteID
    pin.collapsed = false
    pin._savedWidth = 300
    pin._savedHeight = 400
    pin._tasksHoverShown = false

    local titleColor = ns.Config:GetResolvedFontColor(note.fontColor or "match", pinColor)

    local titleBarColor = colorConfig.titleBar
    local titleBar = OneWoW_GUI:CreateTitleBar(pin, {
        title = NotePinTitle(note),
        onClose = function()
            note.pinEnabled = false
            note.manuallyHidden = true
            pin:Hide()
            if addon.notePins then
                addon.notePins[noteID] = nil
            end
            if ns.UI and ns.UI.notesFrame and ns.UI.notesFrame.RefreshNotesList then
                ns.UI.notesFrame.RefreshNotesList()
            end
        end,
    })
    pin.titleBar = titleBar
    pin.titleText = titleBar._titleText
    pin.closeBtn = titleBar._closeBtn
    local TogglePinCollapsed
    pin.minimizeBtn = OneWoW_GUI:CreatePinCollapseButton(titleBar, {
        onClick = function()
            TogglePinCollapsed()
        end,
        isCollapsed = function()
            return pin.collapsed
        end,
    })
    PinSupport.CreateEditButton(pin, function()
        OneWoW_Notes_API.OpenJournalNote(noteID)
    end)
    titleBar:SetBackdropColor(titleBarColor[1], titleBarColor[2], titleBarColor[3], 0.8)
    pin.titleText:SetTextColor(titleColor[1], titleColor[2], titleColor[3], 1)

    local timerText = OneWoW_GUI:CreateFS(titleBar, 12)
    timerText:SetPoint("RIGHT", pin.editBtn, "LEFT", -OneWoW_GUI:GetSpacing("SM"), 0)
    timerText:SetJustifyH("RIGHT")
    timerText:SetWordWrap(false)
    timerText:SetTextColor(titleColor[1], titleColor[2], titleColor[3], 1)
    timerText:Hide()
    pin.timerText = timerText

    pin.UpdateTitleHeight = function(myself)
        myself.titleBar:Relayout()
    end
    pin.closeBtn:HookScript("OnShow", function()
        pin:UpdateTitleHeight()
    end)
    pin.closeBtn:HookScript("OnHide", function()
        pin:UpdateTitleHeight()
    end)
    pin:UpdateTitleHeight()

    -- Content area (scrollable text display)
    local contentFrame = CreateFrame("Frame", nil, pin)
    contentFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 5, -5)
    contentFrame:SetPoint("TOPRIGHT", pin, "TOPRIGHT", -5, -5)
    contentFrame:SetHeight(120)

    local scrollFrame, contentText = PinSupport.CreateNoteBody(contentFrame, note, titleColor)
    pin.contentText = contentText
    pin.contentFrame = contentFrame
    pin.scrollFrame = scrollFrame

    pin.UpdateContent = function(myself)
        local allNotes = ns.NotesData:GetAllNotes()
        local currentNote = allNotes[noteID]
        if not currentNote then return end

        if myself.titleBar then
            myself.titleBar:SetTitle(NotePinTitle(currentNote))
        end
        if myself.contentText then
            myself.contentText:SetText(currentNote.content or "")
        end
    end

    -- Todo section
    local todoMainFrame = CreateFrame("Frame", nil, pin)
    todoMainFrame:SetPoint("TOPLEFT", titleBar, "BOTTOMLEFT", 5, -5)
    todoMainFrame:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -5, 15)
    pin.todoMainFrame = todoMainFrame

    local todoScrollFrame, todoContainer = OneWoW_GUI:CreateScrollFrame(todoMainFrame, { edge = 0 })
    pin.todoScrollFrame = todoScrollFrame
    pin.todoContainer = todoContainer
    pin.todoItems = {}

    -- Hover-hide task height management.
    --
    -- Model: the window has a single "full height" = its height with tasks
    -- visible (content + tasks). When "hide tasks until hover" is on and the
    -- pin is not hovered, the task block is subtracted so the window shrinks to
    -- exactly the content; hovering (or turning the feature off) adds it back.
    --
    -- myself._tasksShownState tracks whether tasks were visible in the layout
    -- the *current* window height reflects. We derive full height from the
    -- current height using that flag, so toggling the feature and hovering are
    -- clean +/- taskBlock transitions with no leftover empty space.
    local function ApplyTaskHoverHeight(myself, currentNote, todoCount, hasContent)
        if todoCount == 0 then
            myself._pinFullHeight, myself._tasksShownState = nil, nil
            return
        end
        if not currentNote or myself.collapsed then
            return
        end

        -- Measured height of the full (all todos) task list, plus padding.
        local todoH = 0
        if myself.todoContainer then
            todoH = math.max(PinSupport.GetFrameHeight(myself.todoContainer, myself._cachedTodoHeight or 0), 1)
        end
        if todoH < 20 then
            todoH = math.max(48, todoCount * 25 + 16)
        end
        local taskBlock = todoH + 10

        local titleBarH  = PinSupport.GetFrameHeight(myself.titleBar, C.GUI.TITLEBAR_HEIGHT) + 10
        local margins    = 35
        local contentMin = hasContent and 40 or 14
        local restMin    = titleBarH + margins + contentMin
        local fullMin    = restMin + 40

        local hideUntilHover = currentNote.pinHideTasksUntilHover == true
        local nowVisible = (not hideUntilHover) or (myself._tasksHoverShown and true or false)

        -- What the current window height reflects. First run: assume it already
        -- matches the current visibility so we don't jump on load.
        local wasVisible = myself._tasksShownState
        if wasVisible == nil then wasVisible = nowVisible end

        local curH = PinSupport.GetPinHeight(myself, myself._cachedHeight or 400)

        local fullH = wasVisible and curH or (myself._pinFullHeight or (curH + taskBlock))
        local _, screenHeight = OneWoW_GUI:GetWindowScreenSize(myself)
        fullH = math.min(screenHeight, math.max(fullH, fullMin))
        myself._pinFullHeight = fullH

        local target = nowVisible and fullH or math.max(restMin, fullH - taskBlock)
        if math.abs(curH - target) > 1 then
            myself:SetHeight(target)
            myself._cachedHeight = target
        end

        myself._tasksShownState = nowVisible
    end

    pin.RefreshLayout = function(myself, skipTodoRefresh)
        if not myself.contentFrame or not myself.todoMainFrame then return end

        local allNotes = ns.NotesData:GetAllNotes()
        local currentNote = allNotes[myself.noteID]
        if not currentNote then return end

        myself:UpdateTitleHeight()
        myself.minimizeBtn:SetCollapsed(myself.collapsed)

        if myself.collapsed then
            local ch = PinSupport.CollapsedPinHeight(myself)
            PinSupport.SetPinResizeBounds(myself, 200, ch)
            myself:SetHeight(ch)
            myself._cachedHeight = ch
            myself.contentFrame:Hide()
            myself.todoMainFrame:Hide()
            myself.hoverPanel:ApplyLocks()
            return
        end
        if not skipTodoRefresh then
            myself:RefreshTodos()
            return
        end

        local todoCount = 0
        if currentNote.todos then todoCount = #currentNote.todos end

        local layoutTodoCount = todoCount
        if currentNote.pinHideTasksUntilHover and todoCount > 0 and not myself._tasksHoverShown then
            layoutTodoCount = 0
        end

        local taskHeight = 0
        if layoutTodoCount > 0 then
            taskHeight = PinSupport.GetFrameHeight(myself.todoContainer, myself._cachedTodoHeight or 40)
            if taskHeight <= 10 then
                taskHeight = math.max(40, layoutTodoCount * 25 + 20)
            end
            myself._cachedTodoHeight = taskHeight
        end

        local hasContent = currentNote.content and currentNote.content ~= ""
        local contentMinHeight = hasContent and 40 or 0
        local taskMinHeight = (layoutTodoCount > 0) and 40 or 0
        local titleBarHeight = PinSupport.GetFrameHeight(myself.titleBar, C.GUI.TITLEBAR_HEIGHT) + 10
        local margins = 35
        local minWindowHeight = titleBarHeight + contentMinHeight + taskMinHeight + margins

        PinSupport.SetPinResizeBounds(myself, 200, minWindowHeight)

        ApplyTaskHoverHeight(myself, currentNote, todoCount, hasContent)
        PinSupport.LayoutSections(myself, currentNote.tasksOnTop, hasContent, taskHeight)

        if PinSupport.IsLayoutBlocked() then
            PinSupport.RegisterDeferredPin(myself)
        else
            PinSupport.CachePinSize(myself)
        end
    end

    pin.RefreshTodos = function(myself)
        if not myself.todoContainer or not noteID then return end

        for i = #myself.todoItems, 1, -1 do
            ReleaseTodoFrame(table.remove(myself.todoItems, i))
        end

        local allNotes = ns.NotesData:GetAllNotes()
        local currentNote = allNotes[noteID]
        if not currentNote or not currentNote.todos or #currentNote.todos == 0 then
            myself.todoContainer:SetHeight(0)
            myself:RefreshLayout(true)
            return
        end

        local sortedTodos = {}
        for _, todo in ipairs(currentNote.todos) do
            table.insert(sortedTodos, todo)
        end

        if ns.db.global.sortCompletedTasks == true then
            table.sort(sortedTodos, function(a, b)
                if a.completed ~= b.completed then return not a.completed end
                return (a.created or 0) < (b.created or 0)
            end)
        else
            table.sort(sortedTodos, function(a, b)
                return (a.created or 0) < (b.created or 0)
            end)
        end

        local containerWidth = PinSupport.GetPinWidth(myself, 300) - 10
        if containerWidth < 50 then containerWidth = 280 end

        local context = ns.UI.NoteIconContext("notes", currentNote)
        local width = containerWidth - C.GUI.SCROLLBAR_WIDTH - OneWoW_GUI:GetSpacing("SM")
        local yOffset = 0
        for _, todo in ipairs(sortedTodos) do
            local todoFrame = AcquireTodoFrame(myself.todoContainer)
            todoFrame:SetPoint("TOPLEFT", myself.todoContainer, "TOPLEFT", 0, yOffset)
            todoFrame:SetPoint("RIGHT", myself.todoContainer, "RIGHT", 0, 0)

            myself.hoverPanel:Watch(todoFrame._checkbox)
            todoFrame._checkbox:SetChecked(todo.completed)
            todoFrame._checkbox._pinOnClick = function(checkSelf)
                todo.completed = checkSelf:GetChecked()
                if currentNote then currentNote.modified = GetServerTime() end
                myself:RefreshTodos()

                if currentNote and currentNote.autoPinEnabled and
                   (currentNote.noteType == "daily" or currentNote.noteType == "weekly") then
                    local allCompleted = ns.NotesTodos and ns.NotesTodos:AreAllTodosCompleted(noteID)
                    if allCompleted and myself:IsShown() then
                        currentNote.autoUnpinned = true
                        NotesPins:HideNotePin(noteID)
                    elseif not allCompleted and currentNote.autoUnpinned then
                        currentNote.autoUnpinned = false
                        NotesPins:ShowNotePin(noteID)
                    end
                end
            end

            local fs = currentNote.fontSize or 12
            local todoFontPath = ns.Config:ResolveFontPath(currentNote.fontFamily)
            todoFrame._text:SetFont(todoFontPath, fs, currentNote.fontOutline or "")
            PinSupport.LayoutTask(todoFrame, todo, context, width)
            todoFrame._text:SetText(todo.text or "")

            if todo.completed then
                OneWoW_GUI:BindThemeColor(todoFrame._text, "text", "TEXT_MUTED")
            else
                local todoColor = ns.Config:GetResolvedFontColor(currentNote.fontColor or "match", currentNote.pinColor)
                todoFrame._text:SetTextColor(todoColor[1], todoColor[2], todoColor[3], 1)
            end

            local textH = todoFrame._text:GetStringHeight() or 0
            local boxH = todoFrame._checkbox:GetMeasuredHeight()
            local rowHeight = math.max(boxH, textH)
            todoFrame:SetHeight(rowHeight)

            tinsert(myself.todoItems, todoFrame)
            yOffset = yOffset - (rowHeight + OneWoW_GUI:GetSpacing("XS"))
        end

        local totalHeight = math.abs(yOffset) + OneWoW_GUI:GetSpacing("SM")
        myself.todoContainer:SetHeight(totalHeight)
        myself._cachedTodoHeight = totalHeight
        myself:RefreshLayout(true)
    end

    local resizeBtn = OneWoW_GUI:CreateResizeGrip(pin, {
        onMouseUp = function()
            pin:RefreshLayout()
            SavePinGeometry(pin)
        end,
    })
    pin.resizeBtn = resizeBtn

    TogglePinCollapsed = function()
        if pin.collapsed then
            pin.collapsed = false
            pin:SetSize(pin._savedWidth, pin._savedHeight)
            pin._cachedWidth, pin._cachedHeight = pin._savedWidth, pin._savedHeight
            -- The restored height is the full (tasks-visible) height; tell the
            -- height manager so it can shrink back to resting if hover-hide is on.
            pin._tasksShownState = true
            pin.hoverPanel:ApplyLocks()
        else
            pin._savedWidth = PinSupport.GetPinWidth(pin, 300)
            -- Persist the full (tasks-visible) height so an uncollapse restores
            -- the expanded size, letting the manager derive resting height.
            pin._savedHeight = pin._pinFullHeight or PinSupport.GetPinHeight(pin, 400)
            pin.collapsed = true
            pin._tasksHoverShown = false
            pin.timerText:Hide()
        end
        pin:RefreshLayout()
        SavePinGeometry(pin)
    end

    titleBar:EnableMouse(true)
    titleBar:SetScript("OnEnter", function()
        PinSupport.ShowTooltip(titleBar, "ANCHOR_BOTTOM", L["DOUBLE_CLICK_OR_SHIFT_CLICK_TO_COLLAPSE_OR_EXPAND"])
    end)
    titleBar:SetScript("OnLeave", function()
        PinSupport.HideTooltip()
    end)
    PinSupport.BindPinDrag(pin, { onStop = SavePinGeometry, toggle = TogglePinCollapsed })
    PinSupport.RestoreGeometry(pin, ns.db.global.notePinPositions[noteID])
    local function GetNote()
        return ns.NotesData:GetAllNotes()[noteID]
    end
    local function OnHover(hovered)
        local current = GetNote()
        if not current then return end
        pin.timerText:SetShown(hovered and (current.noteType == "daily" or current.noteType == "weekly"))
        pin:UpdateTitleHeight()
        pin.resetTodosBtn:SetShown(current.todos ~= nil and #current.todos > 0)
        pin._tasksHoverShown = hovered
        if current.pinHideTasksUntilHover and not pin.collapsed then pin:RefreshLayout(true) end
    end
    local panel = PinSupport.CreateControls(pin, GetNote, OnHover)
    pin.hoverTasksCB = panel:AddCheckbox({
        label = L["CORE_PIN_HOVER_TASKS"],
        checked = note.pinHideTasksUntilHover == true,
        tooltipTitle = L["CORE_PIN_HOVER_TASKS"],
        tooltipText = L["NOTE_PIN_HIDE_TASKS_UNTIL_HOVER_DESC"],
        onClick = function(cb)
            local current = GetNote()
            current.pinHideTasksUntilHover = cb:GetChecked()
            current.modified = GetServerTime()
            pin:RefreshLayout()
        end,
    })
    pin.resetTodosBtn = panel:AddControl(OneWoW_GUI:CreateIconButton(panel, {
        iconTexture = C.MEDIA_BASE .. "Icons\\pngs\\symbols\\reset.png",
        tooltipTitle = L["NOTE_RESET_TODOS"],
        tooltipText = L["NOTE_RESET_TODOS_DESC"],
        tooltipAnchor = "ANCHOR_TOP",
        onClick = function()
            for _, todo in ipairs(GetNote().todos or {}) do todo.completed = false end
            pin:RefreshTodos()
        end,
    }))
    if not pin.collapsed and note.pinHideTasksUntilHover and ns.db.global.notePinPositions[noteID] then
        pin._tasksShownState = true
    end

    addon.notePins[noteID] = pin

    if addon.RegisterWindow then
        pin.windowInfo = addon:RegisterWindow(pin, "pinned", function()
            pin:Hide()
        end)
    end

    pin:HookScript("OnHide", function(myself)
        if myself.windowInfo then
            addon:UnregisterWindow(myself)
            myself.windowInfo = nil
        end
    end)

    pin:SetScript("OnShow", function(myself)
        if not myself.windowInfo then
            myself.windowInfo = addon:RegisterWindow(myself, "pinned", function()
                myself:Hide()
            end)
        end
    end)

    OneWoW_GUI:RegisterFontRoot(pin, function()
        local current = ns.NotesData:GetAllNotes()[noteID]
        if current then
            pin.contentText:SetFont(ns.Config:ResolveFontPath(current.fontFamily), current.fontSize or 12, current.fontOutline or "")
        end
        pin:UpdateContent()
        pin:RefreshLayout()
        pin:UpdateTitleHeight()
    end)

    pin:RefreshLayout()

    if note.noteType and (note.noteType == "daily" or note.noteType == "weekly") and pin.timerText then
        if note.noteType == "daily" then
            local secondsUntilReset = GetQuestResetTime()
            if addon.FormatResetTimer then
                pin.timerText:SetText(addon:FormatResetTimer(secondsUntilReset))
            end
        elseif note.noteType == "weekly" then
            local secondsUntilReset = C_DateAndTime.GetSecondsUntilWeeklyReset()
            if addon.FormatResetTimer then
                pin.timerText:SetText(addon:FormatResetTimer(secondsUntilReset))
            end
        end
    end

    pin:Show()

    OneWoW_GUI:BringWindowToFront(pin)
    addon:BringWindowToFront(pin)

    return pin
end

function NotesPins:RefreshNotePinColors(noteID)
    if not ns.notePins or not ns.notePins[noteID] then return end

    local pinFrame = ns.notePins[noteID]
    if not pinFrame or not pinFrame:IsShown() then return end

    local note = ns.NotesData:GetAllNotes()[noteID]
    if not note then return end

    local pinColorKey = note.pinColor or "hunter"
    local colorConfig = ns.Config:GetResolvedColorConfig(pinColorKey)
    local bgColor = colorConfig.background
    local borderColor = colorConfig.border
    local pinAlpha = note.opacity or 0.9

    PinSupport.ApplyOpacityBackdrop(pinFrame, bgColor, pinAlpha, borderColor)
    if pinFrame.hoverPanel and colorConfig.listItem then
        PinSupport.ApplyOpacityBackdrop(pinFrame.hoverPanel, colorConfig.listItem, pinAlpha, borderColor)
    end

    if pinFrame.titleBar then
        local titleColor = colorConfig.titleBar
        pinFrame.titleBar:SetBackdropColor(titleColor[1], titleColor[2], titleColor[3], 0.8)
    end

    local fontSize = note.fontSize or 12
    local textColor = ns.Config:GetResolvedFontColor(note.fontColor or "match", pinColorKey)

    if pinFrame.titleText then
        pinFrame.titleText:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
    end
    if pinFrame.timerText then
        pinFrame.timerText:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
    end
    if pinFrame.contentText then
        pinFrame.contentText:SetTextColor(textColor[1], textColor[2], textColor[3], 1)
        local fontPath = ns.Config:ResolveFontPath(note.fontFamily)
        pinFrame.contentText:SetFont(fontPath, fontSize, note.fontOutline or "")
    end
    if pinFrame.hoverTasksCB then
        pinFrame.hoverTasksCB:SetChecked(note.pinHideTasksUntilHover == true)
    end
    if pinFrame.RefreshTodos then
        pinFrame:RefreshTodos()
    end
end

function NotesPins:RefreshAllPinFonts()
    if not ns.notePins then return end
    for noteID, pinFrame in pairs(ns.notePins) do
        if pinFrame and pinFrame:IsShown() then
            self:RefreshNotePinColors(noteID)
        end
    end
end

function NotesPins:RefreshSyncPins()
    if not ns.notePins then return end

    for noteID, pinFrame in pairs(ns.notePins) do
        if pinFrame and pinFrame:IsShown() then
            local note = ns.NotesData:GetAllNotes()[noteID]
            if note and (note.pinColor == "sync" or note.fontColor == "sync") then
                self:RefreshNotePinColors(noteID)
            end
        end
    end
end
