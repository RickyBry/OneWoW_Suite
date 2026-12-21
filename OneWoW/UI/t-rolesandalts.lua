local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local UI = ns.UI

local pairs, ipairs = pairs, ipairs
local sort = sort

--- Shared by role creation, rename and their non-writing previews.
---@param titleText string
---@param labelText string
---@param initial string
---@param onAccept fun(name: string)
function UI:ShowRoleNamePrompt(titleText, labelText, initial, onAccept)
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_RoleNamePrompt",
        shortBrand = true,
        width = 380,
        height = 150,
    }, function(built)
        local dialog = built.frame
        local content = built.contentFrame

        local label = OneWoW_GUI:CreateFS(content, 12)
        label:SetPoint("TOPLEFT", content, "TOPLEFT", 14, -14)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_SECONDARY")
        dialog._label = label

        local accept
        local box = OneWoW_GUI:CreateEditBox(content, {
            width = 340,
            height = 26,
            maxLetters = 40,
            onEnterPressed = function() accept() end,
            onEscapePressed = function() dialog:Hide() end,
        })
        box:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -8)
        dialog._box = box

        accept = function()
            local text = (box:GetText() or ""):trim()
            if text ~= "" then
                dialog._onAccept(text)
                dialog:Hide()
            end
        end

        local saveBtn = OneWoW_GUI:CreateFitTextButton(content, {
            text = SAVE,
            height = 28,
            onClick = accept,
        })
        saveBtn:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -14, 12)

        local cancelBtn = OneWoW_GUI:CreateFitTextButton(content, {
            text = CANCEL,
            height = 28,
            onClick = function() dialog:Hide() end,
        })
        cancelBtn:SetPoint("RIGHT", saveBtn, "LEFT", -8, 0)

        OneWoW_GUI:ApplyFontToFrame(dialog)
    end)

    local dialog = result.frame
    result.titleBar._titleText:SetText(titleText)
    dialog._label:SetText(labelText)
    dialog._box:SetText(initial or "")
    dialog._onAccept = onAccept
    dialog:Show()
    dialog._box:SetFocus()
end

function UI:CreateRolesAndAltsTab(parent)
    local L = ns.L
    local _, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_RolesAltsScroll")
    local C = OneWoW_GUI.Constants
    local cards = {}
    local layingOut = false
    local lastW
    local Render
    local Relayout
    local characters, byKey, charEntries, roles, roleEntries

    local function RefreshCharacterRoles()
        for charKey, entry in pairs(charEntries) do
            local names = {}
            for _, role in ipairs(roles) do
                if ns.AltScope:IsCharInRole(role.id, charKey) then
                    names[#names + 1] = role.name
                end
            end
            local text = #names > 0 and table.concat(names, ", ") or L["CHARS_NO_ROLES"]
            entry.roleFS:SetText(L["CHARS_ROLES_LABEL"] .. " " .. text)
        end
    end

    local function LineHeight(fs)
        local h = fs:GetStringHeight() or 0
        if h < 1 then
            local _, size = fs:GetFont()
            h = (size or 12) + 2
        end
        return h
    end

    local function TextWidth(card)
        local w = card and card:GetWidth() or 0
        if w < 80 then
            w = content:GetWidth() or 0
        end
        w = w - 30
        if w < 40 then w = 180 end
        return w
    end

    local function WrapHeight(fs, width)
        if width < 40 then width = TextWidth() end
        fs:SetWidth(width)
        local text = fs:GetText()
        if text then fs:SetText(text) end
        return LineHeight(fs)
    end

    local function MakeCard()
        local card = OneWoW_GUI:CreateFrame(content, {
            backdrop = C.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            shadow = true,
        })
        cards[#cards + 1] = card
        return card
    end

    local function Title(parentFrame, text)
        local fs = OneWoW_GUI:CreateFS(parentFrame, 16)
        fs:SetText(text)
        OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
        return fs
    end

    local function Body(parentFrame, text, key)
        local fs = OneWoW_GUI:CreateFS(parentFrame, 12)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(true)
        fs:SetText(text)
        OneWoW_GUI:BindThemeColor(fs, "text", key or "TEXT_SECONDARY")
        return fs
    end

    local function MeasureTitleDesc(card, title, desc)
        function card:Measure()
            local width = TextWidth(self)
            local y = -14
            title:ClearAllPoints()
            title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(title) - 8
            desc:ClearAllPoints()
            desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(desc, width) - 14
            return math.abs(y)
        end
    end

    local function BuildCharacterListsCard()
        local card = MakeCard()
        local title = Title(card, L["CHAR_LIST_TITLE"])
        local desc = Body(card, L["CHAR_LIST_DESC"])
        local settings = ns.db.global.characterLists
        local sample = OneWoW_GUI:CreateFrame(card, {
            backdrop = C.BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_TERTIARY",
            shadow = true,
        })
        local label = Body(sample, PREVIEW, "TEXT_MUTED")
        label:SetPoint("TOPLEFT", sample, "TOPLEFT", 12, -10)
        local preview = Body(sample, "", "TEXT_PRIMARY")
        preview:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -5)

        local function RefreshPreview()
            local rows = settings.guild and OneWoW_GUI:GetCharacterRows({ includeGuild = true }) or characters
            local text = rows[1] and rows[1].text or L["CHARS_NONE"]
            for i = 2, #rows do
                if rows[i].source == "guild" then
                    text = text .. "\n" .. rows[i].text
                    break
                end
            end
            preview:SetText(text)
        end
        RefreshPreview()

        local listToggles
        local listSpecs = {
            { key = "guild", label = L["CHAR_LIST_GUILD"] },
            { key = "color", label = L["CHAR_LIST_COLOR"] },
            { key = "realm", label = L["CHAR_LIST_REALM"] },
            { key = "level", label = L["CHAR_LIST_LEVEL"] },
            { key = "rank", label = L["CHAR_LIST_RANK"] },
        }
        local function ApplyListToggle(key, on)
            settings[key] = on and true or false
            -- Reformat the same account roster, including duplicate-name realm disambiguation.
            characters = OneWoW_GUI:GetCharacterRows({ characters = characters })
            for _, info in ipairs(characters) do
                byKey[info.key] = info
                charEntries[info.key].nameFS:SetText(info.text)
            end
            for _, entry in pairs(roleEntries) do
                entry.refreshMembers()
            end
            RefreshPreview()
            Relayout()
        end
        local function PlaceListToggle(row, y)
            local refs = row.refs
            refs.label:ClearAllPoints()
            refs.label:SetPoint("TOPLEFT", card, "TOPLEFT", 12, y)
            if row.contentWidth then
                refs.label:SetWidth(row.contentWidth)
            else
                refs.label:SetPoint("RIGHT", refs.button, "LEFT", -8, 0)
            end
            refs.button:ClearAllPoints()
            refs.button:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, y)
            local delta = y - row.y
            row.y = y
            row.nextY = row.nextY + delta
            return row.nextY
        end

        function card:Measure()
            local width = TextWidth(self)
            title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, -14)
            local y = -14 - LineHeight(title) - 8
            desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(desc, width) - 10
            local cardW = self:GetWidth() or 0
            local contentW = cardW >= 80 and cardW or nil
            if not listToggles then
                listToggles = {}
                for i = 1, #listSpecs do
                    local spec = listSpecs[i]
                    local nextY, refresh, refs = OneWoW_GUI:CreateToggleRow(card, {
                        yOffset = y,
                        contentWidth = contentW,
                        label = spec.label,
                        value = settings[spec.key] and true or false,
                        onValueChange = function(on)
                            ApplyListToggle(spec.key, on)
                        end,
                    })
                    local labelW = refs.label:GetWidth()
                    listToggles[i] = {
                        key = spec.key,
                        refresh = refresh,
                        refs = refs,
                        y = y,
                        nextY = nextY,
                        contentWidth = (contentW and labelW > 0) and labelW or nil,
                    }
                    y = nextY
                end
            else
                for i = 1, #listToggles do
                    local row = listToggles[i]
                    row.refresh(true, settings[row.key] and true or false)
                    y = PlaceListToggle(row, y)
                end
            end
            sample:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y - 4)
            sample:SetWidth(width)
            local h = 25 + LineHeight(label) + WrapHeight(preview, width - 24)
            sample:SetHeight(h)
            return -y + h + 18
        end
    end

    local function BuildRolesCard()
        local card = MakeCard()
        local title = Title(card, L["ROLES_SECTION"])
        local desc = Body(card, L["ROLES_SECTION_DESC"] .. "\n" .. L["ROLE_PRIORITY_DESC"])
        local newBtn = OneWoW_GUI:CreateFitTextButton(card, {
            text = L["ROLES_NEW_BTN"],
            height = 28,
            onClick = function()
                UI:ShowRoleNamePrompt(L["ROLES_NEW_TITLE"], L["ROLES_NAME_LABEL"], "", function(name)
                    ns.AltScope:CreateRole(name)
                    Render()
                end)
            end,
        })

        local none = #roles == 0 and Body(card, L["ROLES_NONE"], "TEXT_MUTED")

        local function Move(roleId, direction)
            ns.AltScope:MoveRole(roleId, direction)
            roles = ns.AltScope:GetRolesByPriority()
            RefreshCharacterRoles()
            Relayout()
        end

        for _, role in ipairs(roles) do
            local roleId = role.id
            local row = OneWoW_GUI:CreateFrame(card, {
                backdrop = C.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = true,
            })
            local nameFS = OneWoW_GUI:CreateFS(row, 13)
            nameFS:SetJustifyH("LEFT")
            nameFS:SetWordWrap(true)
            OneWoW_GUI:BindThemeColor(nameFS, "text", "ACCENT_SECONDARY")
            local countFS = OneWoW_GUI:CreateFS(row, 11)
            local membersFS = OneWoW_GUI:CreateFS(row, 12)
            membersFS:SetJustifyH("LEFT")
            membersFS:SetWordWrap(true)
            membersFS:SetSpacing(2)
            local function refreshMembers()
                local keys = {}
                if role.members then
                    for key in pairs(role.members) do keys[#keys + 1] = key end
                end
                sort(keys)
                local parts = {}
                for i, key in ipairs(keys) do
                    parts[i] = byKey[key] and byKey[key].text or key
                end
                countFS:SetText(string.format(L["ROLES_MEMBER_COUNT"], #keys))
                membersFS:SetText(table.concat(parts, ", "))
                membersFS:SetShown(#keys > 0)
            end
            refreshMembers()
            OneWoW_GUI:BindThemeColor(countFS, "text", "TEXT_MUTED")

            local up = OneWoW_GUI:CreateFitTextButton(row, {
                text = L["ROLE_MOVE_UP"],
                height = 22,
                onClick = function() Move(roleId, -1) end,
            })
            local down = OneWoW_GUI:CreateFitTextButton(row, {
                text = L["ROLE_MOVE_DOWN"],
                height = 22,
                onClick = function() Move(roleId, 1) end,
            })
            local deleteBtn = OneWoW_GUI:CreateFitTextButton(row, {
                text = DELETE,
                height = 22,
                onClick = function()
                    local confirm = OneWoW_GUI:CreateConfirmDialog({
                        title = DELETE,
                        message = string.format(L["ROLES_DELETE_CONFIRM"], role.name),
                        buttons = {
                            { text = DELETE, onClick = function(f) ns.AltScope:DeleteRole(roleId); f:Hide(); Render() end },
                            { text = CANCEL, onClick = function(f) f:Hide() end },
                        },
                    })
                    OneWoW_GUI:ApplyFontToFrame(confirm.frame)
                    confirm.frame:Show()
                end,
            })
            local renameBtn = OneWoW_GUI:CreateFitTextButton(row, {
                text = L["RENAME"],
                height = 22,
                onClick = function()
                    UI:ShowRoleNamePrompt(L["ROLES_RENAME_TITLE"], L["ROLES_NAME_LABEL"], role.name, function(name)
                        ns.AltScope:RenameRole(roleId, name)
                        Render()
                    end)
                end,
            })
            local assignBtn, assignText = OneWoW_GUI:CreateDropdown(row, { height = 22, text = L["ROLES_ASSIGN_BTN"] })
            OneWoW_GUI:AttachCharacterPicker(assignBtn, {
                menuWidth = 340,
                characters = function() return characters end,
                makeItem = function(info)
                    local charKey = info.key
                    return {
                        type = "checkbox",
                        text = info.text,
                        filterKey = charKey,
                        checked = ns.AltScope:IsCharInRole(roleId, charKey),
                        onToggle = function(isOn)
                            ns.AltScope:SetCharInRole(roleId, charKey, isOn)
                            refreshMembers()
                            RefreshCharacterRoles()
                            Relayout()
                        end,
                    }
                end,
            })
            roleEntries[roleId] = {
                row = row,
                nameFS = nameFS,
                countFS = countFS,
                membersFS = membersFS,
                refreshMembers = refreshMembers,
                assignText = assignText,
                buttons = { up, down, assignBtn, renameBtn, deleteBtn },
            }
        end

        function card:Measure()
            local width = TextWidth(self)
            local y = -14
            title:ClearAllPoints()
            title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(title) - 8
            desc:ClearAllPoints()
            desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(desc, width) - 10
            if none then
                none:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(none, width) - 10
            end
            newBtn:ClearAllPoints()
            newBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - (newBtn:GetHeight() or 28) - 10
            for index, role in ipairs(roles) do
                local entry = roleEntries[role.id]
                local row = entry.row
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                row:SetWidth(width)
                local rowW = math.max(40, width - 24)
                entry.nameFS:SetText(index .. ". " .. role.name)
                entry.buttons[1]:SetEnabled(index > 1)
                entry.buttons[2]:SetEnabled(index < #roles)
                entry.buttons[3]:SetWidth(math.min(rowW, math.max(100, entry.assignText:GetUnboundedStringWidth() + 38)))
                entry.countFS:ClearAllPoints()
                entry.countFS:SetPoint("TOPRIGHT", row, "TOPRIGHT", -12, -10)
                local countW = entry.countFS:GetStringWidth() or 40
                local nameW = rowW - countW - 8
                if nameW < 40 then nameW = 40 end
                entry.nameFS:ClearAllPoints()
                entry.nameFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -10)
                local nameH = WrapHeight(entry.nameFS, nameW)
                local textH = nameH
                local countH = LineHeight(entry.countFS)
                if countH > textH then textH = countH end
                local by = -10 - textH - 8
                local x, btnH = 0, 0
                for _, button in ipairs(entry.buttons) do
                    local w = button:GetWidth()
                    if x > 0 and x + w > rowW then
                        by = by - btnH - 6
                        x, btnH = 0, 0
                    end
                    button:ClearAllPoints()
                    button:SetPoint("TOPLEFT", row, "TOPLEFT", 12 + x, by)
                    x = x + w + 6
                    btnH = math.max(btnH, button:GetHeight())
                end
                by = by - btnH
                if entry.membersFS:IsShown() then
                    entry.membersFS:ClearAllPoints()
                    entry.membersFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, by - 6)
                    by = by - WrapHeight(entry.membersFS, rowW) - 6
                end
                row:SetHeight(10 - by)
                y = y + by - 18
            end
            return math.abs(y) + 6
        end
    end

    local function BuildCharactersCard()
        local card = MakeCard()
        local title = Title(card, L["CHARS_SECTION"])
        if #characters == 0 then
            local none = Body(card, L["CHARS_NONE"], "TEXT_MUTED")
            MeasureTitleDesc(card, title, none)
            return
        end

        local canPurge = OneWoW_AltTracker_API ~= nil
        local desc = canPurge and Body(card, L["CHARS_SECTION_DESC"])
        local selected = {}
        local count = OneWoW_GUI:CreateFS(card, 11)
        count:SetText(string.format(L["CHARS_COUNT"], #characters))
        OneWoW_GUI:BindThemeColor(count, "text", "TEXT_MUTED")
        local grid = OneWoW_GUI:CreateCardGrid(card, 2)
        for _, info in ipairs(characters) do
            local charKey = info.key
            local row = OneWoW_GUI:CreateFrame(grid, {
                backdrop = C.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = true,
            })
            local cb = canPurge and OneWoW_GUI:CreateCheckbox(row, {
                label = "",
                onClick = function(box)
                    selected[charKey] = box:GetChecked() or nil
                end,
            })
            local nameFS = OneWoW_GUI:CreateFS(row, 12)
            nameFS:SetJustifyH("LEFT")
            nameFS:SetWordWrap(true)
            nameFS:SetText(info.text)
            OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")
            local roleFS = OneWoW_GUI:CreateFS(row, 10)
            roleFS:SetJustifyH("LEFT")
            roleFS:SetWordWrap(true)
            OneWoW_GUI:BindThemeColor(roleFS, "text", "TEXT_SECONDARY")
            charEntries[charKey] = { nameFS = nameFS, roleFS = roleFS }
            if cb then cb:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -8) end
            local inset = cb and cb:GetWidth() + 14 or 12
            nameFS:SetPoint("TOPLEFT", row, "TOPLEFT", inset, -8)
            function row:GetMeasuredHeight()
                local width = self:GetWidth() - 12
                local topH = math.max(cb and cb:GetHeight() or 0, WrapHeight(nameFS, width - inset))
                roleFS:SetPoint("TOPLEFT", self, "TOPLEFT", 12, -12 - topH)
                return 20 + topH + WrapHeight(roleFS, width - 12)
            end
            grid:Add(row)
        end
        RefreshCharacterRoles()

        local removeBtn = canPurge and OneWoW_GUI:CreateFitTextButton(card, {
            text = L["CHARS_REMOVE_BTN"],
            height = 30,
            danger = true,
            onClick = function()
            local keys = {}
            for k in pairs(selected) do keys[#keys + 1] = k end
            if #keys == 0 then
                print(L["ADDON_CHAT_PREFIX"] .. " " .. L["CHARS_REMOVE_NONE_SELECTED"])
                return
            end
            sort(keys)
            local shown = {}
            for idx = 1, math.min(#keys, 5) do shown[#shown + 1] = keys[idx] end
            local names = table.concat(shown, ", ")
            if #keys > 5 then names = names .. " (+" .. (#keys - 5) .. ")" end
            local confirm = OneWoW_GUI:CreateConfirmDialog({
                title = L["CHARS_REMOVE_CONFIRM_TITLE"],
                message = string.format(L["CHARS_REMOVE_CONFIRM"], #keys, names),
                width = 440,
                buttons = {
                    { text = DELETE, onClick = function()
                        for _, k in ipairs(keys) do
                            OneWoW_AltTracker_API.PurgeCharacter(k)
                        end
                        OneWoW_GUI:ReloadUI()
                    end },
                    { text = CANCEL, onClick = function(f) f:Hide() end },
                },
            })
            OneWoW_GUI:ApplyFontToFrame(confirm.frame)
            confirm.frame:Show()
            end,
        })

        function card:Measure()
            local width = TextWidth(self)
            local y = -14
            title:ClearAllPoints()
            title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(title) - 8
            if desc then
                desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(desc, width) - 6
            end
            count:ClearAllPoints()
            count:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(count) - 8
            grid:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            grid:SetWidth(width)
            y = y - grid:GetMeasuredHeight()
            if removeBtn then
                removeBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y - 10)
                y = y - removeBtn:GetHeight() - 10
            end
            return -y + 14
        end
    end

    Relayout = function()
        OneWoW_GUI:LayoutSettingsCards(content, cards)
    end

    Render = function()
        if layingOut then return end
        layingOut = true
        lastW = content:GetWidth() or 0
        OneWoW_GUI:ClearFrame(content)
        cards = {}
        roles = ns.AltScope:GetRolesByPriority()
        roleEntries, charEntries = {}, {}
        characters, byKey = {}, {}
        for _, info in ipairs(OneWoW_GUI:GetCharacterRows({})) do
            if info.source == "alt" then
                characters[#characters + 1] = info
                byKey[info.key] = info
            end
        end

        local intro = MakeCard()
        local title = Title(intro, L["ROLES_ALTS_TITLE"])
        local desc = Body(intro, L["ROLES_ALTS_DESC"], "TEXT_PRIMARY")
        MeasureTitleDesc(intro, title, desc)

        BuildCharacterListsCard()
        BuildRolesCard()
        BuildCharactersCard()
        OneWoW_GUI:ApplyFontToFrame(content)
        Relayout()
        layingOut = false
        C_Timer.After(0, function()
            if layingOut then return end
            layingOut = true
            Relayout()
            layingOut = false
        end)
    end

    content:HookScript("OnSizeChanged", function(_, w)
        if layingOut then return end
        if w and lastW and math.abs(w - lastW) < 1 then return end
        C_Timer.After(0, Render)
    end)

    Render()
    parent.Activate = function() Render() end
end
