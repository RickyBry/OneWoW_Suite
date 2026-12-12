local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local UI = ns.UI

local pairs, ipairs = pairs, ipairs
local sort = sort

local function GetClassColoredName(name, class)
    name = name or "?"
    if class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
        local c = RAID_CLASS_COLORS[class]
        return string.format("|cFF%02x%02x%02x%s|r", c.r * 255, c.g * 255, c.b * 255, name)
    end
    return name
end

-- Small modal: a single text field + Save/Cancel. Used for New Role / Rename.
local function ShowNamePrompt(titleText, labelText, initial, onAccept)
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoW_RoleNamePrompt",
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

-- Sorted (name) list of every known character, or empty when AltTracker is
-- absent. Shape mirrors OneWoW_AltTracker_API.CollectAllCharacters.
local function GetKnownCharacters()
    if OneWoW_AltTracker_API and OneWoW_AltTracker_API.CollectAllCharacters then
        return OneWoW_AltTracker_API.CollectAllCharacters()
    end
    return nil
end

local ALT_ADDON = "OneWoW_AltTracker"
local ALT_URL = "https://www.curseforge.com/wow/addons/onewow-alttracker"
local loadNote

local function AltInstalled()
    return C_AddOns.DoesAddOnExist(ALT_ADDON)
end

local function AltReady()
    return C_AddOns.IsAddOnLoaded(ALT_ADDON)
        and OneWoW_AltTracker_API
        and OneWoW_AltTracker_API.CollectAllCharacters
end

local function EnableAltTracker()
    local names = { ALT_ADDON }
    local entry = ns:GetManifestByAddon(ALT_ADDON)
    if entry and entry.stores then
        for _, store in ipairs(entry.stores) do
            names[#names + 1] = store
        end
    end
    for _, name in ipairs(names) do
        if C_AddOns.DoesAddOnExist(name) then
            if not ns:IsAddonEnabled(name) then
                ns:SetAddonEnabled(name, true)
            end
            ns:SetFeatureOptOut(name, false, false)
            ns:SetFeatureOptOut(name, false, true)
        end
    end
    ns:BringUp(ALT_ADDON)
    if AltReady() then
        loadNote = nil
    else
        local _, reason = ns:EnsureLoaded(ALT_ADDON)
        loadNote = ns:GetLoadFailureText(reason)
    end
end

local function RoleNamesForChar(charKey)
    local names = {}
    for _, role in ipairs(ns.AltScope:GetRolesSorted()) do
        if role.members and role.members[charKey] then
            names[#names + 1] = role.name
        end
    end
    return names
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
    local charEntries = {}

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
            w = (content:GetWidth() or 0) - 20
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

    local function BuildRolesCard()
        local card = MakeCard()
        local title = Title(card, L["ROLES_SECTION"])
        local desc = Body(card, L["ROLES_SECTION_DESC"])
        if not AltReady() then
            card:SetAlpha(0.4)
            MeasureTitleDesc(card, title, desc)
            return
        end
        local newBtn = OneWoW_GUI:CreateFitTextButton(card, {
            text = L["ROLES_NEW_BTN"],
            height = 28,
            onClick = function()
                ShowNamePrompt(L["ROLES_NEW_TITLE"], L["ROLES_NAME_LABEL"], "", function(name)
                    ns.AltScope:CreateRole(name)
                    Render()
                end)
            end,
        })

        local rows = {}
        local roles = ns.AltScope:GetRolesSorted()
        local characters = GetKnownCharacters()
        if #roles == 0 then
            local none = Body(card, L["ROLES_NONE"], "TEXT_MUTED")
            function card:Measure()
                local width = TextWidth(self)
                local y = -14
                title:ClearAllPoints()
                title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - LineHeight(title) - 8
                desc:ClearAllPoints()
                desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(desc, width) - 10
                none:ClearAllPoints()
                none:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(none, width) - 10
                newBtn:ClearAllPoints()
                newBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - (newBtn:GetHeight() or 28) - 14
                return math.abs(y)
            end
            return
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
            nameFS:SetText(role.name)
            OneWoW_GUI:BindThemeColor(nameFS, "text", "ACCENT_SECONDARY")
            local countFS = OneWoW_GUI:CreateFS(row, 11)
            local membersFS = OneWoW_GUI:CreateFS(row, 12)
            membersFS:SetJustifyH("LEFT")
            membersFS:SetWordWrap(true)
            membersFS:SetSpacing(2)
            local function refreshCount()
                countFS:SetText(string.format(L["ROLES_MEMBER_COUNT"], ns.AltScope:GetRoleMemberCount(roleId)))
            end
            local function refreshMembers()
                local roleData = ns.AltScope:GetRole(roleId)
                local named = {}
                local lookup = {}
                if characters then
                    for _, info in ipairs(characters) do
                        lookup[info.key] = info
                    end
                end
                if roleData and roleData.members then
                    for charKey in pairs(roleData.members) do
                        local info = lookup[charKey]
                        local plain = info and info.name or charKey
                        named[#named + 1] = {
                            plain = plain,
                            text = info and GetClassColoredName(info.name or charKey, info.class) or charKey,
                        }
                    end
                end
                sort(named, function(a, b) return a.plain < b.plain end)
                local parts = {}
                for i = 1, #named do
                    parts[#parts + 1] = named[i].text
                end
                if #parts == 0 then
                    membersFS:SetText("")
                    membersFS:Hide()
                else
                    membersFS:SetText(table.concat(parts, ", "))
                    membersFS:Show()
                end
                for i = 1, #charEntries do
                    local entry = charEntries[i]
                    local roleNames = RoleNamesForChar(entry.charKey)
                    local roleStr = (#roleNames > 0) and (L["CHARS_ROLES_LABEL"] .. " " .. table.concat(roleNames, ", ")) or (L["CHARS_ROLES_LABEL"] .. " " .. L["CHARS_NO_ROLES"])
                    entry.roleFS:SetText(roleStr)
                end
            end
            refreshCount()
            refreshMembers()
            OneWoW_GUI:BindThemeColor(countFS, "text", "TEXT_MUTED")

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
                    ShowNamePrompt(L["ROLES_RENAME_TITLE"], L["ROLES_NAME_LABEL"], role.name, function(name)
                        ns.AltScope:RenameRole(roleId, name)
                        Render()
                    end)
                end,
            })
            local assignBtn = OneWoW_GUI:CreateDropdown(row, { width = 130, height = 22, text = L["ROLES_ASSIGN_BTN"] })
            OneWoW_GUI:AttachFilterMenu(assignBtn, {
                searchable = (characters ~= nil and #characters > 8),
                buildItems = function()
                    local items = {}
                    if not characters or #characters == 0 then
                        items[#items + 1] = { type = "header", text = L["ROLES_ASSIGN_NONE"] }
                        return items
                    end
                    for _, info in ipairs(characters) do
                        local charKey = info.key
                        items[#items + 1] = {
                            type = "checkbox",
                            text = GetClassColoredName(info.name, info.class),
                            filterKey = info.name,
                            checked = ns.AltScope:IsCharInRole(roleId, charKey),
                            onToggle = function(isOn)
                                ns.AltScope:SetCharInRole(roleId, charKey, isOn)
                                refreshCount()
                                refreshMembers()
                                if Relayout then Relayout() end
                            end,
                        }
                    end
                    return items
                end,
            })
            rows[#rows + 1] = {
                row = row,
                nameFS = nameFS,
                countFS = countFS,
                membersFS = membersFS,
                deleteBtn = deleteBtn,
                renameBtn = renameBtn,
                assignBtn = assignBtn,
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
            newBtn:ClearAllPoints()
            newBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - (newBtn:GetHeight() or 28) - 10
            local colGap = 8
            local colW = math.floor((width - colGap) / 2)
            if colW < 260 then colW = width end
            local function PlaceRole(entry, x)
                local row = entry.row
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", self, "TOPLEFT", x, y)
                row:SetWidth(colW)
                local rowW = colW - 24
                if rowW < 40 then rowW = 40 end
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
                entry.deleteBtn:ClearAllPoints()
                entry.deleteBtn:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, by)
                entry.renameBtn:ClearAllPoints()
                entry.renameBtn:SetPoint("TOPRIGHT", entry.deleteBtn, "TOPLEFT", -6, 0)
                entry.assignBtn:ClearAllPoints()
                entry.assignBtn:SetPoint("TOPRIGHT", entry.renameBtn, "TOPLEFT", -6, 0)
                local btnH = entry.deleteBtn:GetHeight() or 22
                local membersH = 0
                if entry.membersFS:IsShown() then
                    entry.membersFS:ClearAllPoints()
                    entry.membersFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, by - btnH - 6)
                    membersH = WrapHeight(entry.membersFS, rowW) + 6
                end
                local h = 10 + textH + 8 + btnH + membersH + 10
                row:SetHeight(h)
                return h
            end
            local i = 1
            while i <= #rows do
                local leftH = PlaceRole(rows[i], 15)
                local rightH = 0
                if colW < width and rows[i + 1] then
                    rightH = PlaceRole(rows[i + 1], 15 + colW + colGap)
                    i = i + 2
                else
                    i = i + 1
                end
                local h = leftH
                if rightH > h then h = rightH end
                y = y - h - 8
            end
            return math.abs(y) + 6
        end
    end

    local function BuildCharactersCard()
        local card = MakeCard()
        local title = Title(card, L["CHARS_SECTION"])
        local desc = Body(card, L["CHARS_SECTION_DESC"])
        if not AltReady() then
            card:SetAlpha(0.4)
            MeasureTitleDesc(card, title, desc)
            return
        end
        local characters = GetKnownCharacters() or {}
        if #characters == 0 then
            local none = Body(card, L["CHARS_NONE"], "TEXT_MUTED")
            function card:Measure()
                local width = TextWidth(self)
                local y = -14
                title:ClearAllPoints()
                title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - LineHeight(title) - 8
                desc:ClearAllPoints()
                desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(desc, width) - 8
                none:ClearAllPoints()
                none:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(none, width) - 14
                return math.abs(y)
            end
            return
        end

        local selected = {}
        charEntries = {}
        local count = OneWoW_GUI:CreateFS(card, 11)
        count:SetText(string.format(L["CHARS_COUNT"], #characters))
        OneWoW_GUI:BindThemeColor(count, "text", "TEXT_MUTED")
        local charRows = {}
        for _, info in ipairs(characters) do
            local charKey = info.key
            local row = OneWoW_GUI:CreateFrame(card, {
                backdrop = C.BACKDROP_INNER_NO_INSETS,
                bgColor = "BG_TERTIARY",
                shadow = true,
            })
            local cb = OneWoW_GUI:CreateCheckbox(row, {
                label = "",
                onClick = function(box)
                    selected[charKey] = box:GetChecked() or nil
                end,
            })
            local nameFS = OneWoW_GUI:CreateFS(row, 12)
            nameFS:SetJustifyH("LEFT")
            nameFS:SetWordWrap(true)
            local nameStr = info.name or charKey
            if info.realm and info.realm ~= "" then nameStr = nameStr .. "-" .. info.realm end
            nameFS:SetText(nameStr)
            local classColor = info.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[info.class]
            if classColor then
                nameFS:SetTextColor(classColor.r, classColor.g, classColor.b)
            else
                OneWoW_GUI:BindThemeColor(nameFS, "text", "TEXT_PRIMARY")
            end
            local roleNames = RoleNamesForChar(charKey)
            local roleStr = (#roleNames > 0) and (L["CHARS_ROLES_LABEL"] .. " " .. table.concat(roleNames, ", ")) or (L["CHARS_ROLES_LABEL"] .. " " .. L["CHARS_NO_ROLES"])
            local roleFS = OneWoW_GUI:CreateFS(row, 10)
            roleFS:SetJustifyH("LEFT")
            roleFS:SetWordWrap(true)
            roleFS:SetText(roleStr)
            OneWoW_GUI:BindThemeColor(roleFS, "text", "TEXT_SECONDARY")
            local entry = { row = row, cb = cb, nameFS = nameFS, roleFS = roleFS, charKey = charKey }
            charRows[#charRows + 1] = entry
            charEntries[#charEntries + 1] = entry
        end

        local removeBtn = OneWoW_GUI:CreateFitTextButton(card, {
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
            desc:ClearAllPoints()
            desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(desc, width) - 6
            count:ClearAllPoints()
            count:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(count) - 8
            local colGap = 8
            local colW = math.floor((width - colGap) / 2)
            if colW < 120 then colW = width end
            local function PlaceChar(entry, x)
                local row = entry.row
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", self, "TOPLEFT", x, y)
                row:SetWidth(colW)
                local rowW = colW - 24
                if rowW < 40 then rowW = 40 end
                entry.cb:ClearAllPoints()
                entry.cb:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -8)
                local nameW = rowW - 46
                if nameW < 40 then nameW = 40 end
                entry.nameFS:ClearAllPoints()
                entry.nameFS:SetPoint("TOPLEFT", entry.cb, "TOPRIGHT", 6, 0)
                local nameH = WrapHeight(entry.nameFS, nameW)
                local topH = nameH
                if topH < 19 then topH = 19 end
                entry.roleFS:ClearAllPoints()
                entry.roleFS:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -(8 + topH + 4))
                local roleH = WrapHeight(entry.roleFS, rowW)
                local h = 8 + topH + 4 + roleH + 8
                row:SetHeight(h)
                return h
            end
            local i = 1
            while i <= #charRows do
                local leftH = PlaceChar(charRows[i], 15)
                local rightH = 0
                if colW < width and charRows[i + 1] then
                    rightH = PlaceChar(charRows[i + 1], 15 + colW + colGap)
                    i = i + 2
                else
                    i = i + 1
                end
                local h = leftH
                if rightH > h then h = rightH end
                y = y - h - 6
            end
            y = y - 4
            removeBtn:ClearAllPoints()
            removeBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - (removeBtn:GetHeight() or 30) - 14
            return math.abs(y)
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

        local intro = MakeCard()
        local title = Title(intro, L["ROLES_ALTS_TITLE"])
        local desc = Body(intro, L["ROLES_ALTS_DESC"], "TEXT_PRIMARY")
        local warn, actionBtn
        if not AltReady() then
            warn = Body(intro, loadNote or L["ROLES_ALTS_NEED_AT"], "TEXT_WARNING")
            if AltInstalled() then
                actionBtn = OneWoW_GUI:CreateFitTextButton(intro, {
                    text = ENABLE,
                    height = 28,
                    onClick = function()
                        EnableAltTracker()
                        Render()
                    end,
                })
            else
                actionBtn = OneWoW_GUI:CreateFitTextButton(intro, {
                    text = L["ROLES_ALTS_INSTALL"],
                    height = 28,
                    onClick = function()
                        OneWoW_GUI:ShowCopyURLDialog(L["MODULE_ALTTRACKER"], ALT_URL)
                    end,
                })
            end
        end
        function intro:Measure()
            local width = TextWidth(self)
            local y = -14
            title:ClearAllPoints()
            title:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - LineHeight(title) - 8
            desc:ClearAllPoints()
            desc:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
            y = y - WrapHeight(desc, width) - 8
            if warn then
                warn:ClearAllPoints()
                warn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - WrapHeight(warn, width) - 10
            end
            if actionBtn then
                actionBtn:ClearAllPoints()
                actionBtn:SetPoint("TOPLEFT", self, "TOPLEFT", 15, y)
                y = y - (actionBtn:GetHeight() or 28) - 14
            else
                y = y - 6
            end
            return math.abs(y)
        end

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
