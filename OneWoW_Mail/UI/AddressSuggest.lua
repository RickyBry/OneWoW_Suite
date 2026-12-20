local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

-- ============================================================================
-- AddressSuggest — To-box autocomplete shared by Compose / Shipments.
-- ============================================================================

ns.AddressSuggest = {}
local AddressSuggest = ns.AddressSuggest

local MAX_SUGGESTIONS = 16
local SUGGEST_ROW_H = 22
local CHEVRON_W = 24

local recipientDialog, pendingConfirm

function AddressSuggest:DismissConfirmation()
    pendingConfirm = nil
    if recipientDialog then recipientDialog.frame:Hide() end
end

function AddressSuggest:ConfirmRecipient(recipient, onConfirm)
    self:DismissConfirmation()
    if not ns.db.global.mail.safeMode or ns.AddressBook:IsKnownRecipient(recipient) then
        onConfirm()
        return
    end
    if not recipientDialog then
        recipientDialog = OneWoW_GUI:CreateConfirmDialog({
            name = "OneWoW_MailConfirmRecipient",
            title = L["SAFE_MODE"],
            buttons = {
                { text = CANCEL, onClick = function(frame) frame:Hide() end },
                { text = SEND_LABEL, onClick = function(frame)
                    local confirm = pendingConfirm
                    frame:Hide()
                    if confirm and ns.Shell:IsMailboxOpen() then confirm() end
                end },
            },
        })
        recipientDialog.frame:HookScript("OnHide", function() pendingConfirm = nil end)
    end
    pendingConfirm = onConfirm
    recipientDialog.messageLabel:SetText(string.format(L["CONFIRM_RECIPIENT"], recipient))
    recipientDialog.frame:Show()
    recipientDialog.frame:Raise()
end

local function GetBoxText(box)
    if box.GetSearchText then
        return box:GetSearchText() or ""
    end
    return box:GetText() or ""
end

local function SetBoxText(box, text)
    text = text or ""
    box:SetText(text)
    if text ~= "" then
        box:SetTextColor(OneWoW_GUI:GetThemeColor("TEXT_PRIMARY"))
    elseif box.RestorePlaceholder then
        box:RestorePlaceholder()
    end
    if box.UpdateClearButton then
        box:UpdateClearButton()
    end
end

function AddressSuggest:CreateBrowseButton(parent, height)
    local button = OneWoW_GUI:CreateDropdown(parent, { width = CHEVRON_W, height = height })
    OneWoW_GUI:AttachPlatedTooltip(button, { tooltipTitle = L["TT_ADDRESS_BROWSE"] })
    return button
end

--- Attach autocomplete + arrow/enter selection to a OneWoW CreateEditBox (or EditBox).
--- Browse-on-focus: empty text shows alts-first AddressBook list. Optional chevron opens the same list.
---@param box EditBox
---@param options table|nil { onCommit?: fun(text: string), onAdvance?: fun(), width?: number, showChevron?: boolean }
---@return table handle { SetText, GetText, Hide, Show, box, chevron? }
function AddressSuggest:Attach(box, options)
    options = options or {}
    local parent = box:GetParent()
    local state = {
        acIndex = 0,
        acList = {},
        box = box,
        onCommit = options.onCommit,
        onAdvance = options.onAdvance,
        suppressFocusShow = false,
    }

    local suggestionFrame = OneWoW_GUI:CreateFrame(parent, {
        width = options.width or box:GetWidth(), shadow = true, borderColor = "BORDER_DEFAULT",
    })
    suggestionFrame:SetFrameStrata("DIALOG")
    suggestionFrame:SetFrameLevel(parent:GetFrameLevel() + 20)
    suggestionFrame:SetClampedToScreen(true)
    suggestionFrame:Hide()
    suggestionFrame.buttons = {}
    state.frame = suggestionFrame

    local function Hide()
        suggestionFrame:Hide()
        state.acIndex = 0
        state.suggestions = nil
        wipe(state.acList)
    end

    local function Highlight(index)
        if index < 1 or index > #state.acList then
            state.acIndex = 0
        else
            state.acIndex = index
        end
        for i, btn in ipairs(suggestionFrame.buttons) do
            if btn:IsShown() then
                btn.hover:SetShown(i == state.acIndex)
            end
        end
    end

    local function Apply(entry)
        local address = entry.address
        state.suppressFocusShow = true
        SetBoxText(box, address)
        box:SetCursorPosition(#address)
        box:SetFocus()
        Hide()
        state.suppressFocusShow = false
        if state.onCommit then
            state.onCommit(ns.AddressBook:NormalizeRecipient(address))
        end
    end

    local function Show(prefix)
        prefix = strtrim(prefix or "")
        -- Reuse the roster while typing instead of walking all guild members
        -- and account stores for every character entered.
        state.suggestions = state.suggestions or ns.AddressBook:GetSuggestions()
        local matches = ns.AddressBook:Autocomplete(prefix, state.suggestions)
        wipe(state.acList)
        for i = 1, math.min(#matches, MAX_SUGGESTIONS) do
            state.acList[i] = matches[i]
        end
        if #state.acList == 0 then
            Hide()
            return
        end

        local anchorRight = state.chevron or box
        suggestionFrame:ClearAllPoints()
        suggestionFrame:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -2)
        suggestionFrame:SetPoint("TOPRIGHT", anchorRight, "BOTTOMRIGHT", 0, -2)
        for _, btn in ipairs(suggestionFrame.buttons) do
            btn:Hide()
        end

        local offset = 3
        for i, entry in ipairs(state.acList) do
            local btn = suggestionFrame.buttons[i]
            if not btn then
                btn = OneWoW_GUI:CreateMenuRow(suggestionFrame, { height = SUGGEST_ROW_H - 2 })
                btn.text:SetPoint("RIGHT", -6, 0)
                btn.text:SetWordWrap(false)
                suggestionFrame.buttons[i] = btn
                btn:HookScript("OnEnter", function(myself)
                    Highlight(myself.suggestIndex)
                end)
                btn:HookScript("OnLeave", function(myself)
                    myself.hover:SetShown(state.acIndex == myself.suggestIndex)
                end)
            end
            btn.suggestIndex = i
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", suggestionFrame, "TOPLEFT", 4, -offset)
            btn:SetPoint("TOPRIGHT", suggestionFrame, "TOPRIGHT", -4, -offset)
            local design = OneWoW_GUI:GetIconSlot("mail:source:" .. entry.source)
            local canvas = OneWoW_GUI:ApplyIconDesign(btn, design, SUGGEST_ROW_H - 6)
            if canvas then
                canvas:ClearAllPoints()
                canvas:SetPoint("LEFT", btn, "LEFT", 4, 0)
            end
            btn.text:SetPoint("LEFT", btn, "LEFT", canvas and SUGGEST_ROW_H + 2 or 6, 0)
            local src = L["SRC_" .. strupper(entry.source)]
            btn.text:SetText(entry.text .. " (" .. src .. ")")
            local height = math.max(SUGGEST_ROW_H, btn.text:GetStringHeight() + 4)
            btn:SetHeight(height - 2)
            offset = offset + height
            btn.action = function() Apply(entry) end
            btn:Show()
        end
        suggestionFrame:SetHeight(offset + 3)
        suggestionFrame:Show()
        Highlight(0)
    end

    local chevron
    if options.showChevron ~= false then
        chevron = self:CreateBrowseButton(parent, box:GetHeight())
        chevron:SetPoint("LEFT", box, "RIGHT", 2, 0)
        OneWoW_GUI:AttachCharacterPicker(chevron, {
            includeGuild = true,
            menuWidth = 360,
            buildItems = function(rows)
                Hide()
                local items = {}
                for _, entry in ipairs(ns.AddressBook:GetSuggestions(rows)) do
                    tinsert(items, {
                        value = entry.address,
                        text = entry.text,
                        filterKey = entry.address,
                        rightText = L["SRC_" .. strupper(entry.source)],
                    })
                end
                return items
            end,
            onSelect = function(address) Apply({ address = address }) end,
        })
        chevron:HookScript("OnHide", function(myself)
            if myself._menu then OneWoW_GUI:CloseAttachFilterMenu() end
        end)
        state.chevron = chevron
    end

    box:HookScript("OnHide", function()
        Hide()
        AddressSuggest:DismissConfirmation()
    end)
    box:HookScript("OnTextChanged", function(myself, userInput)
        if not userInput then
            return
        end
        AddressSuggest:DismissConfirmation()
        Show(GetBoxText(myself))
    end)
    box:HookScript("OnEditFocusGained", function()
        if state.suppressFocusShow then
            return
        end
        -- User focus opens browse list; programmatic autofill must not call SetFocus.
        Show(GetBoxText(box))
    end)
    box:HookScript("OnArrowPressed", function(_, key)
        if not suggestionFrame:IsShown() or #state.acList == 0 then
            return
        end
        if key == "DOWN" then
            local next = state.acIndex + 1
            if next > #state.acList then
                next = 1
            end
            Highlight(next)
        elseif key == "UP" then
            if state.acIndex <= 1 then
                Highlight(0)
            else
                Highlight(state.acIndex - 1)
            end
        end
    end)
    local function CommitAndAdvance()
        local text = ns.AddressBook:NormalizeRecipient(GetBoxText(box))
        SetBoxText(box, text)
        Hide()
        if state.onCommit then
            state.onCommit(text)
        end
        if state.onAdvance then
            state.onAdvance()
        else
            box:ClearFocus()
        end
    end

    local function AcceptOrAdvance()
        local entry = state.acList[state.acIndex]
        if suggestionFrame:IsShown() and entry then
            Apply(entry)
            return
        end
        CommitAndAdvance()
    end
    box:HookScript("OnEnterPressed", AcceptOrAdvance)
    box:HookScript("OnTabPressed", AcceptOrAdvance)
    box:HookScript("OnEscapePressed", function()
        Hide()
    end)
    box:HookScript("OnEditFocusLost", function()
        C_Timer.After(0.15, function()
            if box:HasFocus() or not box:IsVisible() then return end
            Hide()
            if chevron and chevron._menu then return end
            local text = ns.AddressBook:NormalizeRecipient(GetBoxText(box))
            SetBoxText(box, text)
            if state.onCommit then
                state.onCommit(text)
            end
        end)
    end)

    if box.clearButton then
        box.clearButton:HookScript("OnClick", function()
            Hide()
            if state.onCommit then
                state.onCommit("")
            end
        end)
    end

    return {
        SetText = function(_, text)
            SetBoxText(box, text)
        end,
        GetText = function()
            return ns.AddressBook:NormalizeRecipient(GetBoxText(box))
        end,
        Hide = Hide,
        Show = function(_, prefix)
            Show(prefix or GetBoxText(box))
        end,
        box = box,
        chevron = chevron,
    }
end
