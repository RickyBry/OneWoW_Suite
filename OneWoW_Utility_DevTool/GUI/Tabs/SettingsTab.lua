local _, ns = ...

local OneWoW_GUI = OneWoW_GUI
local L = ns.L

local BACKDROP_INNER_NO_INSETS = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS
local tinsert = tinsert

local function attachUnloadTooltip(widget, tooltipTitle, tooltipBody)
    if not tooltipBody or tooltipBody == "" then
        return
    end
    local function showTip(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        if tooltipTitle and tooltipTitle ~= "" then
            local r, g, b = OneWoW_GUI:GetThemeColor("TEXT_PRIMARY")
            GameTooltip:AddLine(tooltipTitle, r, g, b)
            GameTooltip:AddLine(" ")
        end
        local bodyR, bodyG, bodyB = OneWoW_GUI:GetThemeColor("TEXT_SECONDARY")
        GameTooltip:AddLine(tooltipBody, bodyR, bodyG, bodyB, true)
        GameTooltip:Show()
    end
    local function hideTip()
        GameTooltip:Hide()
    end
    widget:SetScript("OnEnter", showTip)
    widget:SetScript("OnLeave", hideTip)
    widget.label:SetScript("OnEnter", function()
        showTip(widget)
    end)
    widget.label:SetScript("OnLeave", hideTip)
end

function ns.UI:CreateSettingsTab(parent)
    local pad = OneWoW_GUI:GetSpacing("SM")
    local xs = OneWoW_GUI:GetSpacing("XS")
    local scroll, content = OneWoW_GUI:CreateSettingsPage(parent, "OneWoW_DevToolSettingsScroll")

    self.settingsUnloadCheckboxes = {}

    local card = OneWoW_GUI:CreateFrame(content, {
        backdrop = BACKDROP_INNER_NO_INSETS,
        bgColor = "BG_SECONDARY",
        shadow = true,
    })

    local title = OneWoW_GUI:CreateFS(card, 16)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(title, "text", "ACCENT_PRIMARY")

    local description = OneWoW_GUI:CreateFS(card, 12)
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)
    OneWoW_GUI:BindThemeColor(description, "text", "TEXT_SECONDARY")

    local rows = {}

    local function SetLabelActive(cb, active)
        cb._labelActive = active and true or false
        OneWoW_GUI:BindThemeColor(cb.label, "text", cb._labelActive and "TEXT_PRIMARY" or "TEXT_MUTED")
    end

    local function SyncUnloadLabel(tabKey)
        local cb = self.settingsUnloadCheckboxes[tabKey]
        if not cb then
            return
        end
        SetLabelActive(cb, not self:IsTabEnabled(tabKey))
    end

    local function MakeSwitch(label, checked, onClick)
        local options = {
            label = label,
            checked = checked and true or false,
        }
        if onClick then
            options.onClick = onClick
        end
        return OneWoW_GUI:CreateCheckbox(card, options)
    end

    local function BuildSingle(tabKey)
        local definition = self:GetTabDefinition(tabKey)
        local locked = definition and definition.alwaysEnabled
        local onClick
        if not locked then
            onClick = function(myself)
                local enabled = myself:GetChecked() and true or false
                self:SetTabEnabled(tabKey, enabled)
                myself:SetChecked(self:IsTabEnabled(tabKey))
                self:RefreshTabs("settings")
            end
        end
        local cb = MakeSwitch(self:GetTabLabel(tabKey), self:IsTabEnabled(tabKey), onClick)
        if locked then
            cb:Disable()
        end
        SetLabelActive(cb, not locked)
        return cb
    end

    local function BuildAssetRow(tabKey)
        local definition = self:GetTabDefinition(tabKey)
        local locked = definition and definition.alwaysEnabled
        local onClick
        if not locked then
            onClick = function(myself)
                local enabled = myself:GetChecked() and true or false
                if enabled then
                    self:ApplyUnloadAssetSetting(tabKey, false)
                end
                self:SetTabEnabled(tabKey, enabled)
                myself:SetChecked(self:IsTabEnabled(tabKey))
                self:UpdateUnloadCheckboxEnableState(tabKey)
                SyncUnloadLabel(tabKey)
                self:RefreshTabs("settings")
            end
        end
        local parentCb = MakeSwitch(self:GetTabLabel(tabKey), self:IsTabEnabled(tabKey), onClick)
        if locked then
            parentCb:Disable()
        end
        SetLabelActive(parentCb, not locked)

        local unloadClick
        if not locked then
            unloadClick = function(myself)
                local want = myself:GetChecked() and true or false
                self:ApplyUnloadAssetSetting(tabKey, want)
                myself:SetChecked(self:GetUnloadOnDisable(tabKey))
                SyncUnloadLabel(tabKey)
            end
        end
        local unloadCb = MakeSwitch(L["SETTINGS_TAB_UNLOAD_ASSETS"], self:GetUnloadOnDisable(tabKey), unloadClick)
        if locked then
            unloadCb:Disable()
        end
        self.settingsUnloadCheckboxes[tabKey] = unloadCb
        attachUnloadTooltip(unloadCb, L["SETTINGS_TAB_UNLOAD_ASSETS"], L["SETTINGS_TAB_UNLOAD_ASSETS_TOOLTIP"])
        if locked then
            SetLabelActive(unloadCb, false)
        else
            self:UpdateUnloadCheckboxEnableState(tabKey)
            SyncUnloadLabel(tabKey)
        end
        tinsert(rows, { parentCb, unloadCb })
    end

    local entries = {}
    for _, tabKey in ipairs(self:GetOrderedTabKeys()) do
        if tabKey == "textures" or tabKey == "sounds" then
            tinsert(entries, { kind = "assetPair", key = tabKey })
        else
            tinsert(entries, { kind = "single", key = tabKey })
        end
    end

    local i = 1
    while i <= #entries do
        local e = entries[i]
        if e.kind == "assetPair" then
            BuildAssetRow(e.key)
            i = i + 1
        else
            local eRight = entries[i + 1]
            if eRight and eRight.kind == "single" then
                tinsert(rows, { BuildSingle(e.key), BuildSingle(eRight.key) })
                i = i + 2
            else
                tinsert(rows, { BuildSingle(e.key) })
                i = i + 1
            end
        end
    end

    for _, assetKey in ipairs({ "textures", "sounds" }) do
        if self:IsTabEnabled(assetKey) and self:GetUnloadOnDisable(assetKey) then
            self:ApplyUnloadAssetSetting(assetKey, false)
        end
        SyncUnloadLabel(assetKey)
    end

    local function MeasuredTextHeight(fs, text, width)
        fs:SetWidth(width)
        fs:SetText(text)
        local h = fs:GetStringHeight() or 0
        if h < 1 then
            local _, size = fs:GetFont()
            h = size or pad
        end
        return h
    end

    local function PlaceSwitch(cb, x, y, labelW)
        cb:ClearAllPoints()
        cb:SetPoint("TOPLEFT", card, "TOPLEFT", x, -y)
        if labelW < pad then
            labelW = pad
        end
        cb.label:SetWidth(labelW)
        cb.label:SetWordWrap(true)
        cb.label:SetNonSpaceWrap(false)
        local labelText = cb.label:GetText()
        if labelText then
            cb.label:SetText(labelText)
        end
        local active = cb._labelActive
        if active == nil then
            active = true
        end
        OneWoW_GUI:BindThemeColor(cb.label, "text", active and "TEXT_PRIMARY" or "TEXT_MUTED")
        local h = cb:GetMeasuredHeight()
        if not h or h < 1 then
            h = cb:GetHeight() or pad
        end
        return h
    end

    function card:Measure()
        local width = content:GetWidth()
        local inner = width - pad * 2
        if inner < 1 then
            return pad
        end

        title:ClearAllPoints()
        title:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -pad)
        local titleH = MeasuredTextHeight(title, L["SETTINGS_DEVTOOL_TABS_SECTION"], inner)

        local descY = pad + titleH + xs
        description:ClearAllPoints()
        description:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -descY)
        local descH = MeasuredTextHeight(description, L["SETTINGS_DEVTOOL_TABS_DESC"], inner)

        local y = descY + descH + pad
        local rowCount = #rows
        for index = 1, rowCount do
            local row = rows[index]
            local count = #row
            local colW = inner
            if count > 1 then
                colW = math.floor((inner - pad * (count - 1)) / count)
            end
            local rowH = 0
            for c = 1, count do
                local cb = row[c]
                local x = pad + (c - 1) * (colW + pad)
                local labelW = colW - (cb:GetWidth() or 0) - (cb._labelGap or xs)
                local h = PlaceSwitch(cb, x, y, labelW)
                if h > rowH then
                    rowH = h
                end
            end
            y = y + rowH
            if index < rowCount then
                y = y + pad
            end
        end
        return y + pad
    end

    local laying = false
    function scroll:Reflow()
        if laying then
            return
        end
        local hostW = content:GetWidth() or 0
        if hostW < 1 then
            if not scroll._waitWidth then
                scroll._waitWidth = true
                C_Timer.After(0, function()
                    scroll._waitWidth = false
                    if (content:GetWidth() or 0) >= 1 then
                        scroll:Reflow()
                    end
                end)
            end
            return
        end
        laying = true
        local cards = { card }
        if self.settingsCoreDebugCard then
            tinsert(cards, self.settingsCoreDebugCard)
        end
        OneWoW_GUI:LayoutSettingsCards(content, cards)
        laying = false
    end

    scroll:HookScript("OnSizeChanged", function()
        scroll:Reflow()
    end)
    scroll:HookScript("OnShow", function()
        scroll:Reflow()
    end)
    local slash = SlashCmdList["ONEWOW_DEBUG"]
    if slash then
        local debugCard = OneWoW_GUI:CreateFrame(content, {
            backdrop = BACKDROP_INNER_NO_INSETS,
            bgColor = "BG_SECONDARY",
            shadow = true,
        })
        self.settingsCoreDebugCard = debugCard

        local debugTitle = OneWoW_GUI:CreateFS(debugCard, 16)
        debugTitle:SetJustifyH("LEFT")
        debugTitle:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(debugTitle, "text", "ACCENT_PRIMARY")

        local debugDesc = OneWoW_GUI:CreateFS(debugCard, 12)
        debugDesc:SetJustifyH("LEFT")
        debugDesc:SetWordWrap(true)
        OneWoW_GUI:BindThemeColor(debugDesc, "text", "TEXT_SECONDARY")

        local openBtn = OneWoW_GUI:CreateFitTextButton(debugCard, {
            text = L["SETTINGS_CORE_DEBUG_OPEN"],
            onClick = function()
                slash("")
            end,
        })

        local loginCb = OneWoW_GUI:CreateCheckbox(debugCard, {
            label = L["SETTINGS_CORE_DEBUG_LOGIN"],
            checked = ns.db.global.openCoreDebug == true,
            onClick = function(myself)
                ns.db.global.openCoreDebug = myself:GetChecked() and true or false
            end,
        })

        function debugCard:Measure()
            local width = content:GetWidth()
            local inner = width - pad * 2
            if inner < 1 then
                return pad
            end
            debugTitle:ClearAllPoints()
            debugTitle:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -pad)
            debugTitle:SetWidth(inner)
            debugTitle:SetText(L["SETTINGS_CORE_DEBUG_SECTION"])
            local titleH = debugTitle:GetStringHeight() or 16

            local descY = pad + titleH + xs
            debugDesc:ClearAllPoints()
            debugDesc:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -descY)
            debugDesc:SetWidth(inner)
            debugDesc:SetText(L["SETTINGS_CORE_DEBUG_DESC"])
            local descH = debugDesc:GetStringHeight() or 12

            local btnY = descY + descH + pad
            openBtn:ClearAllPoints()
            openBtn:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -btnY)
            local btnH = openBtn:GetHeight() or OneWoW_GUI.Constants.GUI.BUTTON_HEIGHT

            local checkY = btnY + btnH + pad
            loginCb:ClearAllPoints()
            loginCb:SetPoint("TOPLEFT", self, "TOPLEFT", pad, -checkY)
            loginCb.label:SetWidth(math.max(pad, inner - (loginCb:GetWidth() or 0) - xs))
            local checkH = loginCb:GetMeasuredHeight() or loginCb:GetHeight() or 26
            return checkY + checkH + pad
        end
    end

    scroll:Reflow()

    return scroll
end
