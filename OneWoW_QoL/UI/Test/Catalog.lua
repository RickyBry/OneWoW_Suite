local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local function L()
    return ns.L
end

local function Row(id, file, category, label, open)
    ns.UITest(id, category, label, { file = file, open = open })
end

local function Button(id, file, label, options)
    local spec = OneWoW_GUI:UITestButtonSpec(label, options)
    spec.file = file
    ns.UITest(id, "buttons", label, spec)
end

local function Check(id, file, label, options)
    local spec = OneWoW_GUI:UITestCheckSpec(label, options)
    spec.file = file
    ns.UITest(id, "controls", label, spec)
end

local function Dropdown(id, file, label, options)
    local spec = OneWoW_GUI:UITestDropdownSpec(label, options)
    spec.file = file
    ns.UITest(id, "controls", label, spec)
end

local function Hub(tab)
    if tab == "waypoints" then
        OneWoW.UI:Show("settings")
        OneWoW.UI:SelectSubTab("settings", "waypoints")
        return
    end
    OneWoW.UI:Show("qol")
    OneWoW.UI:SelectSubTab("qol", tab)
end

local screens = {
    { "features", "UI/t-features.lua", function() return L()["TAB_FEATURES"] end },
    { "toggles", "UI/t-toggles.lua", function() return L()["TAB_TOGGLES"] end },
    { "toastalerts", "UI/t-toastalerts.lua", function() return L()["TOAST_ALERTS_SUBTAB"] end },
    { "tooltips", "UI/t-tooltips.lua", function() return L()["TOOLTIPS_SUBTAB"] end },
    { "waypoints", "UI/t-waypoints.lua", function() return L()["OVR_ICON_CAT_WAYPOINTS"] end },
    { "portals", "UI/t-portals.lua", function() return L()["PORTALS_SUBTAB"] end },
    { "overlays", "UI/t-overlays.lua", function() return L()["OVERLAYS_SUBTAB"] end },
}
for i = 1, #screens do
    local tabId, file, label = screens[i][1], screens[i][2], screens[i][3]
    Row("QOL-" .. tabId .. "-M01", file, "main", label, function()
        Hub(tabId)
    end)
end

local PORTALS_FILE = "UI/t-portals.lua"

local function PortalToggle(id, label)
    ns.UITest(id, "controls", label, {
        file = PORTALS_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
                onLabel = L()["FEATURES_ON"],
                offLabel = L()["FEATURES_OFF"],
                value = true,
                isEnabled = true,
                onValueChange = function() end,
            })
        end,
    })
end

local function PortalSlider(id, label, minVal, maxVal, step, currentVal, fmt)
    ns.UITest(id, "controls", label, {
        file = PORTALS_FILE,
        show = function(parent)
            local formatText = fmt
            if type(fmt) == "function" then
                formatText = fmt()
            end
            return OneWoW_GUI:CreateSlider(parent, {
                width = 220,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = formatText,
                onChange = function() end,
            })
        end,
    })
end

PortalToggle("QOL-portals-K01", function() return L()["Show Portals on ESC"] end)
PortalToggle("QOL-portals-K02", function() return L()["PORTAL_ESC_SHOW_ICON_TEXT"] end)
PortalToggle("QOL-portals-K03", function() return L()["PORTAL_SEASONAL_ONLY"] end)
PortalToggle("QOL-portals-K04", function() return L()["PORTAL_LIVE_PATH_FLYOUTS"] end)
PortalToggle("QOL-portals-K05", function() return L()["PORTAL_LFG_PROMPT"] end)
PortalToggle("QOL-portals-K06", function() return L()["PORTAL_SHOW_SEASON1"] end)
PortalToggle("QOL-portals-K07", function() return L()["PORTAL_SHOW_SEASON2"] end)
PortalToggle("QOL-portals-K08", function() return L()["PORTAL_SHOW_MAGE_TELEPORTS"] end)
PortalToggle("QOL-portals-K09", function() return L()["PORTAL_SHOW_MAGE_PORTALS"] end)
PortalToggle("QOL-portals-K10", function() return L()["PORTAL_ESC_SHOW_UNKNOWN"] end)
PortalToggle("QOL-portals-K11", function() return L()["PORTAL_FAVORITES_ALWAYS_EXPANDED"] end)
PortalToggle("QOL-portals-K12", function() return L()["PORTAL_SHOW_ESC_TOP_ROW"] end)
PortalToggle("QOL-portals-K13", function() return L()["PORTAL_DALARAN_HEARTH"] end)
PortalToggle("QOL-portals-K14", function() return L()["PORTAL_GARRISON_HEARTH"] end)
PortalToggle("QOL-portals-K15", function() return L()["PORTAL_FLIGHT_WHISTLE"] end)
PortalToggle("QOL-portals-K16", function() return L()["PORTAL_HOUSING_PORTAL"] end)
PortalSlider("QOL-portals-K17", function() return L()["PORTAL_ESC_ICON_SIZE"] end, 20, 64, 2, 40, function()
    return L()["PORTAL_SIZE_FMT"]
end)
PortalSlider("QOL-portals-K18", function() return L()["PORTAL_ESC_ICON_FONT_SIZE"] end, 8, 18, 1, 12, "%d")
Dropdown("QOL-portals-K19", PORTALS_FILE, function()
    return L()["PORTAL_HEARTHSTONE_CHOICE"]
end, { text = function() return L()["PORTAL_RANDOM_HEARTHSTONE"] end, width = 260 })
ns.UITest("QOL-portals-K20", "controls", function()
    return L()["ITEM_ID"]
end, {
    file = PORTALS_FILE,
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, {
            width = 120,
            height = 24,
            maxLetters = 10,
        })
        box:SetNumeric(true)
        return box
    end,
})
ns.UITest("QOL-portals-K21", "controls", function()
    return L()["SEARCH_HINT"]
end, {
    file = PORTALS_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 24,
            placeholderText = L()["SEARCH_HINT"],
        })
    end,
})
Button("QOL-portals-W01", PORTALS_FILE, function() return ADD end, { text = ADD, height = 22 })
ns.UITest("QOL-portals-W02", "buttons", function()
    return REMOVE
end, {
    file = PORTALS_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\Buttons\\UI-GroupLoot-Pass-Up",
            size = 16,
            tooltipTitle = REMOVE,
            tooltipAnchor = "ANCHOR_RIGHT",
            onClick = function() end,
        })
    end,
})

Row("QOL-t-overlays-D01", "UI/t-overlays.lua", "dialogs", function()
    return L()["OVR_ADD_OVERLAY_BTN"]
end, function()
    ns.UI.ShowAddOverlayDialog()
end)

local INSPECT_FILE = "Modules/external/inspectmog/inspectpanel.lua"

local function InspectL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.inspectmog")
end

Row("QOL-inspectpanel-D01", INSPECT_FILE, "dialogs", function()
    return InspectL()["INSPECTMOG_TITLE"]
end, function()
    ns.InspectMogUI:Show()
end)

Button("QOL-inspectpanel-W01", INSPECT_FILE, function()
    return InspectL()["INSPECTMOG_ADD_ALL"]
end, { height = 22, minWidth = 72 })

ns.UITest("QOL-inspectpanel-W02", "buttons", function()
    return EMPTY
end, {
    file = INSPECT_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = EMPTY,
            fontSize = 11,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-inspectpanel-W03", "buttons", function()
    return InspectL()["INSPECTMOG_NATIVE_APPEARANCE"]
end, {
    file = INSPECT_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = InspectL()["INSPECTMOG_NATIVE_APPEARANCE"],
            fontSize = 11,
            onClick = function() end,
        })
    end,
})

local AM_FILE = "Modules/external/automount/automount.lua"

local function AutoL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.automount")
end

Row("QOL-automount-M01", AM_FILE, "main", function()
    return AutoL()["AUTOMOUNT_FLIGHT_ETA"]
end, function()
    ns.ModuleRegistry:GetById("automount"):ShowFlightEta()
end)

Row("QOL-automount-D01", AM_FILE, "dialogs", function()
    return string.format(AutoL()["AUTOMOUNT_SELECT_TITLE"], AutoL()["AUTOMOUNT_TYPE_GROUND"])
end, function()
    ns.ModuleRegistry:GetById("automount"):ShowMountPicker("ground", function() end)
end)

local function AutoMountButton(id, label)
    Button(id, AM_FILE, label, {
        text = function() return AutoL()["AUTOMOUNT_RANDOM_FAVORITE"] end,
        height = 30,
        minWidth = 220,
    })
end

AutoMountButton("QOL-automount-W01", function() return AutoL()["AUTOMOUNT_GROUND_LABEL"] end)
AutoMountButton("QOL-automount-W02", function() return AutoL()["AUTOMOUNT_FLYING_LABEL"] end)
AutoMountButton("QOL-automount-W03", function() return AutoL()["AUTOMOUNT_AQUATIC_LABEL"] end)
Button("QOL-automount-W04", AM_FILE, function() return CLOSE end, { height = 28 })
AutoMountButton("QOL-automount-W05", function() return AutoL()["AUTOMOUNT_SELECT_TOOLTIP"] end)

local function AutoToggle(id, label)
    ns.UITest(id, "controls", label, {
        file = AM_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
                onLabel = AutoL()["AUTOMOUNT_CAT_ON"],
                offLabel = AutoL()["AUTOMOUNT_CAT_OFF"],
                value = true,
                isEnabled = true,
                onValueChange = function() end,
            })
        end,
    })
end

AutoToggle("QOL-automount-K01", function() return AutoL()["AUTOMOUNT_GROUND_LABEL"] end)
AutoToggle("QOL-automount-K02", function() return AutoL()["AUTOMOUNT_FLYING_LABEL"] end)
AutoToggle("QOL-automount-K03", function() return AutoL()["AUTOMOUNT_AQUATIC_LABEL"] end)
AutoToggle("QOL-automount-K04", function() return AutoL()["AUTOMOUNT_DRUID_MODE_LABEL"] end)
AutoToggle("QOL-automount-K05", function() return AutoL()["AUTOMOUNT_DRUID_CANCEL_LABEL"] end)

local function AutoSlider(id, label, current)
    ns.UITest(id, "controls", label, {
        file = AM_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 200,
                minVal = 0,
                maxVal = 30,
                step = 0.5,
                currentVal = current,
                ---@diagnostic disable-next-line: undefined-global
                fmt = SECONDS_FLOAT_ABBR,
                onChange = function() end,
            })
        end,
    })
end

AutoSlider("QOL-automount-K06", function() return AutoL()["AUTOMOUNT_DISMOUNT_DELAY"] end, 15)
AutoSlider("QOL-automount-K07", function() return AutoL()["AUTOMOUNT_FISHING_DELAY"] end, 15)
AutoSlider("QOL-automount-K08", function() return AutoL()["AUTOMOUNT_GATHER_DELAY"] end, 0.5)

local function AutoDisable(id, label)
    Check(id, AM_FILE, label, { label = function() return DISABLE end })
end

AutoDisable("QOL-automount-K09", function() return AutoL()["AUTOMOUNT_DISMOUNT_DELAY"] end)
AutoDisable("QOL-automount-K10", function() return AutoL()["AUTOMOUNT_FISHING_DELAY"] end)
AutoDisable("QOL-automount-K11", function() return AutoL()["AUTOMOUNT_GATHER_DELAY"] end)

ns.UITest("QOL-automount-K12", "controls", function()
    return AutoL()["SEARCH"]
end, {
    file = AM_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 220,
            height = 24,
            placeholderText = AutoL()["SEARCH"],
            maxLetters = 50,
        })
    end,
})

ns.UITest("QOL-AltScopeSection-W05", "buttons", function()
    return L()["TIPS_SCOPE_MANAGE_LINK"]
end, {
    file = "UI/AltScopeSection.lua",
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = L()["TIPS_SCOPE_MANAGE_LINK"],
            fontSize = 12,
            nav = true,
        })
    end,
})
Button("QOL-t-overlays-W01", "UI/t-overlays.lua", function() return RESET end, { text = RESET, height = 20 })
Button("QOL-t-overlays-W02", "UI/t-overlays.lua", function() return RESET end, { text = RESET, height = 20 })
Button("QOL-t-overlays-W03", "UI/t-overlays.lua", function() return L()["OVR_ICON_USE_BTN"] end, { text = L()["OVR_ICON_USE_BTN"], height = 22 })
Button("QOL-t-overlays-W04", "UI/t-overlays.lua", function() return L()["OVR_ICON_USE_BTN"] end, { text = L()["OVR_ICON_USE_BTN"], height = 22 })
Button("QOL-t-overlays-W05", "UI/t-overlays.lua", function() return L()["OVR_ADD_OVERLAY_BTN"] end, { text = L()["OVR_ADD_OVERLAY_BTN"], height = 26 })
Button("QOL-t-overlays-W06", "UI/t-overlays.lua", function() return L()["OVR_RESET_ALL_DEFAULTS_BTN"] end, { text = L()["OVR_RESET_ALL_DEFAULTS_BTN"], height = 26, danger = true })
Check("QOL-t-overlays-W07", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_PAWN_ENFORCE_REQ_LEVEL"] end, { label = L()["OVR_UPGRADE_PAWN_ENFORCE_REQ_LEVEL"] })
Check("QOL-t-overlays-W08", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_SELF_SPEC_MATCH"] end, { label = L()["OVR_UPGRADE_SELF_SPEC_MATCH"] })
Check("QOL-t-overlays-W09", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_TOOLTIP_LABEL"] end, { label = L()["OVR_UPGRADE_TOOLTIP_LABEL"] })
Check("QOL-t-overlays-W10", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_TOOLTIP_ONLY_UPGRADE"] end, { label = L()["OVR_UPGRADE_TOOLTIP_ONLY_UPGRADE"] })
Check("QOL-t-overlays-W11", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_TOOLTIP_SHOW_SKIP"] end, { label = L()["OVR_UPGRADE_TOOLTIP_SHOW_SKIP"] })
Check("QOL-t-overlays-W12", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_TOOLTIP_SHOW_ALTS"] end, { label = L()["OVR_UPGRADE_TOOLTIP_SHOW_ALTS"] })
Check("QOL-t-overlays-W13", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_ALT_SPEC_MATCH"] end, { label = L()["OVR_UPGRADE_ALT_SPEC_MATCH"] })
Check("QOL-t-overlays-W14", "UI/t-overlays.lua", function() return L()["OVR_UPGRADE_TOOLTIP_IGNORE_SOULBOUND"] end, { label = L()["OVR_UPGRADE_TOOLTIP_IGNORE_SOULBOUND"] })
Button("QOL-t-overlays-W15", "UI/t-overlays.lua", function() return L()["OVR_RESET_DEFAULTS_BTN"] end, { text = L()["OVR_RESET_DEFAULTS_BTN"], height = 26 })
Button("QOL-t-overlays-W16", "UI/t-overlays.lua", function() return L()["OVR_RULE_SAVE_BTN"] end, { text = L()["OVR_RULE_SAVE_BTN"], height = 22 })
Button("QOL-t-overlays-W17", "UI/t-overlays.lua", function() return L()["OVR_DELETE_BTN"] end, { text = L()["OVR_DELETE_BTN"], height = 26, danger = true })
Dropdown("QOL-t-overlays-W18", "UI/t-overlays.lua", function() return L()["OVR_ADD_DIALOG_CUSTOM"] end, { text = L()["OVR_ADD_DIALOG_CUSTOM"] })
Button("QOL-t-overlays-W19", "UI/t-overlays.lua", function() return L()["CREATE"] end, { text = L()["CREATE"], height = 26 })

local OVR_FILE = "UI/t-overlays.lua"

Row("QOL-t-overlays-F01", OVR_FILE, "confirmations", function()
    return L()["OVR_RESET_ALL_DEFAULTS_BTN"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["OVR_RESET_ALL_DEFAULTS_BTN"],
        message = L()["OVR_RESET_ALL_CONFIRM_MSG"],
        buttons = {
            { text = L()["OVR_RESET_ALL_DEFAULTS_BTN"], danger = true },
            { text = CANCEL },
        },
    })
end)

Row("QOL-t-overlays-F02", OVR_FILE, "confirmations", function()
    return L()["OVR_DELETE_BTN"]
end, function()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L()["OVR_DELETE_BTN"],
        message = string.format(L()["OVR_DELETE_CONFIRM_MSG"], L()["OVR_CUSTOM_DEFAULT_NAME"]),
        buttons = {
            { text = DELETE, danger = true },
            { text = CANCEL },
        },
    })
end)

ns.UITest("QOL-t-overlays-W20", "buttons", function()
    return L()["OVR_RULE_HELP_TITLE"]
end, {
    file = OVR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateKeywordHelpButton(parent, {
            size = 22,
            tooltipTitle = L()["OVR_RULE_HELP_TITLE"],
            tooltipDesc = L()["OVR_RULE_HELP_DESC"],
        })
    end,
})

ns.UITest("QOL-t-overlays-W21", "buttons", function()
    return L()["OVR_CUSTOM_DEFAULT_NAME"]
end, {
    file = OVR_FILE,
    show = function(parent)
        local row = OneWoW_GUI:CreateListRowBasic(parent, {
            height = 30,
            label = L()["OVR_CUSTOM_DEFAULT_NAME"],
            showDot = true,
            dotEnabled = true,
            onClick = function() end,
        })
        local icon = row:CreateTexture(nil, "ARTWORK")
        row.icon = icon
        OneWoW.OverlayIcons:ApplyToTexture(icon, "VignetteEvent-SuperTracked")
        local gap = OneWoW_GUI:GetSpacing("SM")
        OneWoW_GUI:SkinIconLabelRow(row, { preset = "clean", iconSize = 18, gap = gap })
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row._iconLabelHost, "RIGHT", gap, 0)
        row.label:SetPoint("RIGHT", row, "RIGHT", -46, 0)
        row.label:SetJustifyH("LEFT")
        row.label:SetWordWrap(false)
        row:SetWidth(220)
        return row
    end,
})

local function OverlaySwatch(id, label)
    ns.UITest(id, "controls", label, {
        file = OVR_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateColorSwatch(parent, {
                size = 22,
                getColor = function()
                    return 1, 1, 1
                end,
                onColorChanged = function() end,
            })
        end,
    })
end

OverlaySwatch("QOL-t-overlays-K01", function() return L()["OVR_ICON_COLOR_LABEL"] end)
OverlaySwatch("QOL-t-overlays-K02", function() return L()["OVR_BG_COLOR_LABEL"] end)
OverlaySwatch("QOL-t-overlays-K03", function() return L()["OVR_ILVL_COLOR_CUSTOM"] end)

local function OverlaySlider(id, label, minVal, maxVal, step, current, fmt)
    ns.UITest(id, "controls", label, {
        file = OVR_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 220,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = current,
                fmt = fmt,
                onChange = function() end,
            })
        end,
    })
end

OverlaySlider("QOL-t-overlays-K04", function() return L()["OVR_SCALE_LABEL"] end, 0.5, 2.0, 0.1, 1.0, "%.1f")
OverlaySlider("QOL-t-overlays-K05", function() return L()["OVR_ALPHA_LABEL"] end, 0.1, 1.0, 0.1, 1.0, "%.1f")
OverlaySlider("QOL-t-overlays-K06", function() return L()["OVR_BG_SCALE_LABEL"] end, 0.1, 3.0, 0.1, 1.0, "%.1f")
OverlaySlider("QOL-t-overlays-K07", function() return L()["OVR_FONTSIZE_LABEL"] end, 7, 20, 1, 10, "%d")
OverlaySlider("QOL-t-overlays-K08", function() return L()["OVR_SCALE_LABEL"] end, 1, 6, 1, 2, "%d")
OverlaySlider("QOL-t-overlays-K09", function() return L()["OVR_ALPHA_LABEL"] end, 0.1, 1.0, 0.1, 1.0, "%.1f")
OverlaySlider("QOL-t-overlays-K10", function() return L()["OVR_UPGRADE_TOOLTIP_ALT_LIMIT"] end, 1, 11, 1, 7, "%d")

local function OverlayEdit(id, label, placeholder, maxLetters)
    ns.UITest(id, "controls", label, {
        file = OVR_FILE,
        show = function(parent)
            local hint = placeholder
            if type(placeholder) == "function" then
                hint = placeholder()
            end
            return OneWoW_GUI:CreateEditBox(parent, {
                width = 220,
                height = 22,
                placeholderText = hint,
                maxLetters = maxLetters,
            })
        end,
    })
end

OverlayEdit("QOL-t-overlays-K11", function() return L()["OVR_CUSTOM_DEFAULT_NAME"] end, function() return L()["OVR_CUSTOM_DEFAULT_NAME"] end, 40)
OverlayEdit("QOL-t-overlays-K23", function() return L()["OVR_ICON_ATLAS_LABEL"] end, function() return L()["OVR_ICON_ATLAS_PLACEHOLDER"] end)
OverlayEdit("QOL-t-overlays-K24", function() return L()["OVR_ICON_FILE_LABEL"] end, function() return L()["OVR_ICON_FILE_PLACEHOLDER"] end)
OverlayEdit("QOL-t-overlays-K25", function() return NAME end, nil, 40)
OverlayEdit("QOL-t-overlays-K26", function() return L()["OVR_RULE_LABEL"] end, function() return L()["OVR_RULE_PLACEHOLDER"] end)

ns.UITest("QOL-t-overlays-K12", "controls", function()
    return L()["OVR_ICON_LABEL"]
end, {
    file = OVR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconGrid(parent, {
            categories = {
                { name = L()["OVR_ICON_CAT_SHAPES"], icons = { "WhiteCircle-RaidBlips", "Gamepad_Shp_Circle_64" } },
            },
            width = 220,
            applyIcon = function(tex, iconName)
                OneWoW.OverlayIcons:ApplyToTexture(tex, iconName)
            end,
            getDisplayName = function(iconName)
                return OneWoW.OverlayIcons:GetDisplayName(iconName)
            end,
            searchPlaceholder = L()["SEARCH_HINT"],
            onSelect = function() end,
        })
    end,
})

ns.UITest("QOL-t-overlays-K13", "controls", function()
    return L()["OVR_BG_STYLE_LABEL"]
end, {
    file = OVR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconGrid(parent, {
            categories = {
                { name = L()["OVR_BG_STYLE_LABEL"], icons = { "Solid-Circle", "Solid-Square" } },
            },
            width = 220,
            applyIcon = function(tex, style)
                tex:SetVertexColor(1, 1, 1)
                if C_Texture.GetAtlasInfo(style) then
                    tex:SetTexture(nil)
                    tex:SetAtlas(style, false)
                else
                    tex:SetAtlas("")
                    tex:SetTexture("Interface\\Buttons\\WHITE8x8")
                end
            end,
            getDisplayName = function(style)
                return OneWoW.OverlayIcons:GetDisplayName(style)
            end,
            searchPlaceholder = L()["SEARCH_HINT"],
            onSelect = function() end,
        })
    end,
})

ns.UITest("QOL-t-overlays-K14", "controls", function()
    return L()["OVR_POSITION_LABEL"]
end, {
    file = OVR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreatePositionGrid(parent, {
            value = "TOPRIGHT",
            onChange = function() end,
        })
    end,
})

Dropdown("QOL-t-overlays-K15", OVR_FILE, function() return L()["OVR_ICON_TYPE_SYSTEM"] end, { text = L()["OVR_ICON_TYPE_SYSTEM"], width = 220 })
Dropdown("QOL-t-overlays-K16", OVR_FILE, function() return L()["OVR_ILVL_COLOR_CUSTOM"] end, { text = L()["OVR_ILVL_COLOR_CUSTOM"], width = 220 })
Dropdown("QOL-t-overlays-K17", OVR_FILE, function() return L()["OVR_FONT_LABEL"] end, { text = L()["OVR_FONT_WOW_DEFAULT"], width = 240 })
Dropdown("QOL-t-overlays-K18", OVR_FILE, function() return L()["OVR_FONT_OUTLINE_LABEL"] end, { text = L()["OVR_FONT_STYLE_OUTLINE"], width = 240 })
Dropdown("QOL-t-overlays-K19", OVR_FILE, function() return L()["OVR_UPGRADE_MODE_ILVL"] end, { text = L()["OVR_UPGRADE_MODE_ILVL"], width = 220 })
Dropdown("QOL-t-overlays-K20", OVR_FILE, function() return L()["OVR_TOOLTIP_DETAIL_FULL"] end, { text = L()["OVR_TOOLTIP_DETAIL_FULL"], width = 110 })
Dropdown("QOL-t-overlays-K21", OVR_FILE, function() return L()["OVR_UPGRADE_ALT_SORT_UPGRADE_DESC"] end, { text = L()["OVR_UPGRADE_ALT_SORT_UPGRADE_DESC"], width = 220 })
Dropdown("QOL-t-overlays-K22", OVR_FILE, function() return L()["OVR_EFFECT_NONE"] end, { text = L()["OVR_EFFECT_NONE"], width = 160 })

Check("QOL-t-overlays-K27", OVR_FILE, function() return L()["OVR_BG_ENABLE_LABEL"] end, { label = L()["OVR_BG_ENABLE_LABEL"] })
Check("QOL-t-overlays-K28", OVR_FILE, function() return L()["OVR_BG_RARITY_LABEL"] end, { label = L()["OVR_BG_RARITY_LABEL"] })
Check("QOL-t-overlays-K29", OVR_FILE, function() return L()["OVR_VENDOR_LABEL"] end, { label = L()["OVR_VENDOR_LABEL"] })
Check("QOL-t-overlays-K30", OVR_FILE, function() return L()["OVR_AH_LABEL"] end, { label = L()["OVR_AH_LABEL"] })
Check("QOL-t-overlays-K31", OVR_FILE, function() return L()["OVR_ILVL_PET_LEVEL"] end, { label = L()["OVR_ILVL_PET_LEVEL"] })
Check("QOL-t-overlays-K32", OVR_FILE, function() return L()["OVR_ILVL_CONTAINER_SLOTS"] end, { label = L()["OVR_ILVL_CONTAINER_SLOTS"] })
Check("QOL-t-overlays-K33", OVR_FILE, function() return L()["OVR_WARBOUND_INCLUDE_WUE_LABEL"] end, { label = L()["OVR_WARBOUND_INCLUDE_WUE_LABEL"] })
Check("QOL-t-overlays-K34", OVR_FILE, function() return L()["OVR_JUNK_GREY_LABEL"] end, { label = L()["OVR_JUNK_GREY_LABEL"] })
Check("QOL-t-overlays-K35", OVR_FILE, function() return L()["OVR_SHOPPINGLIST_NEEDED_LABEL"] end, { label = L()["OVR_SHOPPINGLIST_NEEDED_LABEL"] })
Check("QOL-t-overlays-K36", OVR_FILE, function() return L()["OVR_TOOLTIP_LABEL"] end, { label = L()["OVR_TOOLTIP_LABEL"] })

ns.UITest("QOL-t-overlays-K37", "controls", function()
    return L()["FEATURE_ENABLED"]
end, {
    file = OVR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateFeatureHeaderToggle(parent, {
            isEnabled = function() return true end,
            onToggle = function() end,
        })
    end,
})

ns.UITest("QOL-t-overlays-K38", "controls", function()
    return L()["OVR_INTEGRATIONS_HEADER"]
end, {
    file = OVR_FILE,
    show = function(parent)
        local row = OneWoW_GUI:CreateIntegrationRow(parent, {
            addonName = "OneWoW_Bags",
            displayName = "OneWoW Bags",
            detectedText = L()["OVR_INT_DETECTED"],
            notDetectedText = L()["OVR_INT_NOT_DETECTED"],
            enabledText = L()["FEATURE_ENABLED"],
            disabledText = L()["FEATURE_DISABLED"],
            isEnabled = function() return true end,
            onToggle = function() end,
        })
        row:SetWidth(280)
        return row
    end,
})

Button("QOL-t-toastalerts-W01", "UI/t-toastalerts.lua", function() return L()["TOAST_SOUND_PLAY_BTN"] end, { text = L()["TOAST_SOUND_PLAY_BTN"], height = 26 })
Button("QOL-t-toastalerts-W02", "UI/t-toastalerts.lua", function() return L()["TOAST_ANCHOR_SHOW_BTN"] end, { text = L()["TOAST_ANCHOR_SHOW_BTN"], height = 28 })
Check("QOL-t-toastalerts-W03", "UI/t-toastalerts.lua", function() return L()["TOAST_LOOT_RECIPES_ONLY_MY_PROFESSIONS"] end, { label = L()["TOAST_LOOT_RECIPES_ONLY_MY_PROFESSIONS"] })
Check("QOL-t-toastalerts-W04", "UI/t-toastalerts.lua", function() return L()["TOAST_LOOT_SUPPRESS_BLIZZARD"] end, { label = L()["TOAST_LOOT_SUPPRESS_BLIZZARD"] })
Check("QOL-AltScopeSection-W01", "UI/AltScopeSection.lua", function() return L()["TIPS_SCOPE_ALL"] end, { label = L()["TIPS_SCOPE_ALL"] })
Check("QOL-AltScopeSection-W02", "UI/AltScopeSection.lua", function() return L()["TIPS_SCOPE_SELECTED"] end, { label = L()["TIPS_SCOPE_SELECTED"] })
Dropdown("QOL-AltScopeSection-W03", "UI/AltScopeSection.lua", function() return L()["TIPS_SCOPE_ADD_ALT"] end, { text = L()["TIPS_SCOPE_ADD_ALT"], width = 130, height = 22 })
Dropdown("QOL-AltScopeSection-W04", "UI/AltScopeSection.lua", function() return L()["TIPS_SCOPE_ADD_ROLE"] end, { text = L()["TIPS_SCOPE_ADD_ROLE"], width = 130, height = 22 })

local function ToggleFace(id, file, label)
    ns.UITest(id, "controls", label, {
        file = file,
        show = function(parent)
            local text = label()
            return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
                onLabel = text,
                offLabel = text,
                value = true,
                isEnabled = true,
                onValueChange = function() end,
            })
        end,
    })
end

local modules = ns.ModuleRegistry:GetAll()
for i = 1, #modules do
    local mod = modules[i]
    local mid = mod.id
    local file = "Modules/external/" .. mid .. "/module.lua"
    local view = mod._view
    local titleKey = mod.title
    Row("QOL-mod-" .. mid, file, "main", function()
        return view[titleKey]
    end, function()
        ns.UI.SelectFeature(mid)
    end)
    local toggles = mod.toggles or {}
    for t = 1, #toggles do
        local tog = toggles[t]
        if ns.ModuleRegistry:RunsOn(tog.games) then
            local labelKey = tog.label
            local tid = tog.id or tostring(t)
            ToggleFace("QOL-mod-" .. mid .. "-" .. tid, file, function()
                return view[labelKey]
            end)
        end
    end
end

local function AddFeaturePanes(tab, file, openOne)
    local list = OneWoW.SettingsFeatureRegistry:GetByTab(tab)
    for i = 1, #list do
        local feature = list[i]
        local fid = feature.id
        local titleKey = feature.title
        Row("QOL-" .. tab .. "-" .. fid, file, "main", function()
            return L()[titleKey]
        end, function()
            openOne(fid)
        end)
    end
end

AddFeaturePanes("tooltips", "UI/t-tooltips.lua", function(fid)
    ns.UI.SelectTooltipFeature(fid)
end)
AddFeaturePanes("toastalerts", "UI/t-toastalerts.lua", function()
    Hub("toastalerts")
end)
AddFeaturePanes("overlays", "UI/t-overlays.lua", function()
    Hub("overlays")
end)

local CO_FILE = "Modules/external/craftingorders/overlay.lua"

local function CraftL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.craftingorders")
end

Row("QOL-craftingorders-overlay-M01", CO_FILE, "main", function()
    return CraftL()["CRAFTORDERS_TITLE"]
end, function()
    local orders = ns.ModuleRegistry:GetById("craftingorders")
    if orders then
        orders:ShowOverlay()
    end
end)

Button("QOL-craftingorders-overlay-W01", CO_FILE, function()
    return CraftL()["CRAFTORDERS_USE_WOWUI"]
end, { height = 22, minWidth = 48, paddingX = 16 })
Button("QOL-craftingorders-overlay-W02", CO_FILE, function()
    return CraftL()["CRAFTORDERS_USE_ONEUI"]
end, { height = 22, minWidth = 48, paddingX = 16 })

ns.UITest("QOL-craftingorders-overlay-W03", "buttons", function()
    return CraftL()["OPEN_SETTINGS"]
end, {
    file = CO_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = OneWoW_GUI.Constants.ICON_TGA_32 .. "icon-gears.tga",
            size = 22,
            tooltipTitle = CraftL()["OPEN_SETTINGS"],
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-craftingorders-overlay-W04", "buttons", function()
    return CraftL()["CRAFTORDERS_COL_CART"]
end, {
    file = CO_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "Perks-ShoppingCart",
            size = 20,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-craftingorders-overlay-W05", "buttons", function()
    return PROFESSIONS_CRAFTER_RELEASE_ORDER
end, {
    file = CO_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "common-icon-redx",
            size = 18,
            onClick = function() end,
        })
    end,
})

Button("QOL-craftingorders-overlay-W06", CO_FILE, function()
    return PROFESSIONS_START_ORDER
end, { height = 22, minWidth = 18, paddingX = 8 })
Button("QOL-craftingorders-overlay-W07", CO_FILE, function()
    return PROFESSIONS_COMPLETE_ORDER
end, { height = 22, minWidth = 18, paddingX = 8 })
Button("QOL-craftingorders-overlay-W08", CO_FILE, function()
    return CREATE_PROFESSION
end, { height = 22, minWidth = 18, paddingX = 8 })
Button("QOL-craftingorders-overlay-W09", CO_FILE, function()
    return PROFESSIONS_CRAFTING_STAT_CONCENTRATION
end, { height = 22, minWidth = 18, paddingX = 8 })

local MAGIC_FILE = "Modules/external/craftingorders/magicbutton.lua"

Button("QOL-craftingorders-magic-W01", MAGIC_FILE, function()
    return PROFESSIONS_START_ORDER
end, { height = 24, minWidth = 160, paddingX = 16 })

ns.UITest("QOL-craftingorders-magic-W02", "buttons", function()
    return PROFESSIONS_CRAFTING_STAT_CONCENTRATION
end, {
    file = MAGIC_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\ICONS\\UI_Concentration",
            size = 24,
            onClick = function() end,
        })
    end,
})

local CO_SETTINGS_FILE = "Modules/external/craftingorders/overlay-settings.lua"

local function CraftSettingsSlider(id, label, minVal, maxVal, currentVal)
    ns.UITest(id, "controls", label, {
        file = CO_SETTINGS_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 240,
                minVal = minVal,
                maxVal = maxVal,
                step = 1,
                currentVal = currentVal,
                fmt = "%.0f",
                onChange = function() end,
            })
        end,
    })
end

Check("QOL-craftingorders-settings-K01", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_YOU"]
end, { checked = true })
Check("QOL-craftingorders-settings-K02", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_CART"]
end, { checked = true })
Check("QOL-craftingorders-settings-K03", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_PROFIT"]
end, { checked = true })
Check("QOL-craftingorders-settings-K04", CO_SETTINGS_FILE, function()
    return CLOSES_IN
end, { checked = true })
Check("QOL-craftingorders-settings-K05", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_ACTION"]
end, { checked = true })
Check("QOL-craftingorders-settings-K06", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_GOLD"]
end)
Check("QOL-craftingorders-settings-K07", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_CUSTOMER"]
end)
Check("QOL-craftingorders-settings-K08", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_COL_REWARD"]
end)
Check("QOL-craftingorders-settings-K09", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_GOLD_ONLY"]
end)
Button("QOL-craftingorders-settings-W01", CO_SETTINGS_FILE, function()
    return RESET
end, { height = 22 })
Check("QOL-craftingorders-settings-K10", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_TIGHT"]
end, { checked = true })
Check("QOL-craftingorders-settings-K11", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_HIDE_SCROLLBAR"]
end)
CraftSettingsSlider("QOL-craftingorders-settings-S01", function()
    return CraftL()["CRAFTORDERS_SIZE_ITEM"]
end, 16, 48, 27)
CraftSettingsSlider("QOL-craftingorders-settings-S02", function()
    return CraftL()["CRAFTORDERS_SIZE_YOU"]
end, 16, 48, 27)
CraftSettingsSlider("QOL-craftingorders-settings-S03", function()
    return CraftL()["CRAFTORDERS_SIZE_CUSTOMER"]
end, 16, 48, 27)
CraftSettingsSlider("QOL-craftingorders-settings-S04", function()
    return CraftL()["CRAFTORDERS_SIZE_REWARD"]
end, 16, 48, 27)
CraftSettingsSlider("QOL-craftingorders-settings-S05", function()
    return CraftL()["CRAFTORDERS_COL_YOU"]
end, 32, 200, 50)
CraftSettingsSlider("QOL-craftingorders-settings-S06", function()
    return CraftL()["CRAFTORDERS_COL_CART"]
end, 24, 64, 40)
CraftSettingsSlider("QOL-craftingorders-settings-S07", function()
    return CraftL()["CRAFTORDERS_COL_PROFIT"]
end, 56, 160, 100)
CraftSettingsSlider("QOL-craftingorders-settings-S08", function()
    return CLOSES_IN
end, 52, 140, 108)
CraftSettingsSlider("QOL-craftingorders-settings-S09", function()
    return CraftL()["CRAFTORDERS_COL_ACTION"]
end, 72, 200, 140)
CraftSettingsSlider("QOL-craftingorders-settings-S10", function()
    return CraftL()["CRAFTORDERS_COL_GOLD"]
end, 56, 160, 100)
CraftSettingsSlider("QOL-craftingorders-settings-S11", function()
    return CraftL()["CRAFTORDERS_COL_CUSTOMER"]
end, 32, 200, 50)
CraftSettingsSlider("QOL-craftingorders-settings-S12", function()
    return CraftL()["CRAFTORDERS_COL_REWARD"]
end, 32, 200, 50)
Check("QOL-craftingorders-settings-K12", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_HIDE_HAVE"]
end)
Dropdown("QOL-craftingorders-settings-D01", CO_SETTINGS_FILE, function()
    return CraftL()["CRAFTORDERS_PROFIT_SOURCE"]
end, {
    text = function()
        return OneWoW.Locale:GetTable("shared")["SHARED_AH_SOURCE_ONEWOW"]
    end,
    width = 220,
    height = 26,
})

local VP_FILE = "Modules/external/vendorpanel/vendorpanel-ui.lua"

local function VendorL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.vendorpanel")
end

local function VendorPanel()
    return ns.VendorPanel
end

Row("QOL-vendorpanel-ui-M01", VP_FILE, "main", function()
    return VendorL()["VENDOR_TOOLS_TITLE"]
end, function()
    local vp = VendorPanel()
    vp:CreatePanelToggleButton()
    vp:CreatePreviewPanel()
    local panel = ns.VPState.junkPreviewPanel
    panel.manuallyHidden = false
    panel:Show()
    vp:SetVendorTab("sell")
end)

Row("QOL-vendorpanel-ui-D01", VP_FILE, "dialogs", function()
    return VendorL()["VENDOR_SAVE_FILTER_TITLE"]
end, function()
    local vp = VendorPanel()
    vp:CreatePreviewPanel()
    vp:CreateAddTabContent()
    ns.VPState.saveFilterDialog:Show()
end)

Row("QOL-vendorpanel-ui-D02", VP_FILE, "dialogs", function()
    return VendorL()["VENDOR_BUY_TITLE"]
end, function()
    local vp = VendorPanel()
    vp:CreateBuyDialog()
    ns.VPState.buyDialog:Show()
end)

Row("QOL-vendorpanel-ui-D03", VP_FILE, "dialogs", function()
    return VendorL()["VENDOR_PROTECTED_ITEMS"]
end, function()
    local vp = VendorPanel()
    vp:CreateNeverSellDialog()
    vp:UpdateNeverSellDialog()
    ns.VPState.neverSellDialog:Show()
end)

Row("QOL-vendorpanel-ui-F01", VP_FILE, "confirmations", function()
    return VendorL()["VENDOR_FILTER_REPLACE"]
end, function()
    local L = VendorL()
    OneWoW_GUI:ShowPreviewConfirm({
        title = L["VENDOR_SAVE_FILTER_TITLE"],
        message = string.format(L["VENDOR_FILTER_REPLACE"], L["VENDOR_SAVE_FILTER"]),
        buttons = {
            { text = YES },
            { text = NO },
        },
    })
end)

Button("QOL-vendorpanel-ui-W01", VP_FILE, function()
    return string.format(VendorL()["VENDOR_SELL_COUNTS"], 0, 0)
end, { height = 22, minWidth = 100, paddingX = 8 })

ns.UITest("QOL-vendorpanel-ui-W02", "buttons", function()
    return VendorL()["VENDOR_SELL_JUNK"]
end, {
    file = VP_FILE,
    show = function(parent)
        local theme = OneWoW_GUI:GetSetting("minimap.theme") or "horde"
        return OneWoW_GUI:CreateTextureIconButton(parent, {
            iconTexture = OneWoW_GUI:GetBrandIcon(theme),
            width = 32,
            height = 32,
            iconInset = 3,
            onClick = function() end,
        })
    end,
})

Button("QOL-vendorpanel-ui-W03", VP_FILE, function()
    return VendorL()["VENDOR_TAB_SELL"]
end, { height = 24, minWidth = 56 })
Button("QOL-vendorpanel-ui-W04", VP_FILE, function()
    return VendorL()["VENDOR_TAB_ADD"]
end, { height = 24, minWidth = 56 })
Button("QOL-vendorpanel-ui-W05", VP_FILE, function()
    return OPTIONS
end, { height = 24, minWidth = 56 })
Button("QOL-vendorpanel-ui-W06", VP_FILE, function()
    return CLOSE
end, { height = 28 })
Button("QOL-vendorpanel-ui-W07", VP_FILE, function()
    return string.format(VendorL()["VENDOR_DESTROY_COUNT"], 0)
end, { height = 28 })
Button("QOL-vendorpanel-ui-W08", VP_FILE, function()
    return string.format(VendorL()["VENDOR_SELL_COUNT"], 0)
end, { height = 28 })
Button("QOL-vendorpanel-ui-W09", VP_FILE, function()
    return string.format(VendorL()["VENDOR_PROTECTED_ITEMS_COUNT"], 0)
end, { height = 26, minWidth = 176 })
Button("QOL-vendorpanel-ui-W10", VP_FILE, function()
    return string.format(VendorL()["VENDOR_CUSTOM_SLOT"], 1)
end, { height = 22 })
Button("QOL-vendorpanel-ui-W11", VP_FILE, function()
    return VendorL()["VENDOR_SLOT_CLEAR"]
end, { height = 22, minWidth = 22, paddingX = 4 })
Button("QOL-vendorpanel-ui-W12", VP_FILE, function()
    return string.format(VendorL()["VENDOR_GEAR_BUTTON"], "-")
end, { height = 22 })
Button("QOL-vendorpanel-ui-W13", VP_FILE, function()
    return "?"
end, { height = 22, minWidth = 22, paddingX = 8 })
Button("QOL-vendorpanel-ui-W14", VP_FILE, function()
    return VendorL()["UI_VENDOR_CLEAR_TITLE"]
end, { height = 22 })
Button("QOL-vendorpanel-ui-W15", VP_FILE, function()
    return VendorL()["VENDOR_ADD_ITEMS"]
end, { height = 22 })
Button("QOL-vendorpanel-ui-W16", VP_FILE, function()
    return VendorL()["VENDOR_SAVE_FILTER"]
end, { height = 22 })

ns.UITest("QOL-vendorpanel-ui-W17", "buttons", function()
    return VendorL()["VENDOR_SEARCH_FILTER"]
end, {
    file = VP_FILE,
    show = function(parent)
        local L = VendorL()
        return OneWoW_GUI:CreateKeywordHelpButton(parent, {
            tooltipTitle = L["VENDOR_SEARCH_FILTER"],
            tooltipDesc = L["VENDOR_SEARCH_HINT"],
        })
    end,
})

Button("QOL-vendorpanel-ui-W18", VP_FILE, function()
    return string.format(VendorL()["VENDOR_CUSTOM_SLOT"], 1)
end, { height = 24, toggleable = true })
Button("QOL-vendorpanel-ui-W19", VP_FILE, function()
    return SAVE
end, { height = 24 })
Button("QOL-vendorpanel-ui-W20", VP_FILE, function()
    return CANCEL
end, { height = 24 })
Button("QOL-vendorpanel-ui-W21", VP_FILE, function()
    return VendorL()["VENDOR_CLEAR_ALL"]
end, { height = 20 })
Button("QOL-vendorpanel-ui-W22", VP_FILE, function()
    return DELETE
end, { height = 20, minWidth = 55, danger = true })
Button("QOL-vendorpanel-ui-W23", VP_FILE, function()
    return DELETE
end, { height = 20, minWidth = 44, danger = true })
Button("QOL-vendorpanel-ui-W24", VP_FILE, function()
    return string.format(VendorL()["VENDOR_BUY_STACK"], 0)
end, { height = 24 })
Button("QOL-vendorpanel-ui-W25", VP_FILE, function()
    return string.format(VendorL()["VENDOR_BUY_MAX"], 0)
end, { height = 24 })

Check("QOL-vendorpanel-ui-K01", VP_FILE, function()
    return VendorL()["VENDOR_DIM_KNOWN"]
end, { label = function() return VendorL()["VENDOR_DIM_KNOWN"] end })
Check("QOL-vendorpanel-ui-K02", VP_FILE, function()
    return VendorL()["VENDOR_HIDE_KNOWN"]
end, { label = function() return VendorL()["VENDOR_HIDE_KNOWN"] end })
Check("QOL-vendorpanel-ui-K03", VP_FILE, function()
    return ALL
end, { label = ALL })
Check("QOL-vendorpanel-ui-K04", VP_FILE, function()
    return SPECIALIZATION
end, { label = SPECIALIZATION })
Check("QOL-vendorpanel-ui-K05", VP_FILE, function()
    return VendorL()["VENDOR_ALL_SPECS_TYPES"]
end, { label = function() return VendorL()["VENDOR_ALL_SPECS_TYPES"] end })
Check("QOL-vendorpanel-ui-K06", VP_FILE, function()
    return VendorL()["VENDORPANEL_SHOW_PANEL"]
end, { label = function() return VendorL()["VENDORPANEL_SHOW_PANEL"] end })
Check("QOL-vendorpanel-ui-K07", VP_FILE, function()
    return VendorL()["VENDOR_SHOW_BLIZZ_JUNK"]
end, { label = function() return VendorL()["VENDOR_SHOW_BLIZZ_JUNK"] end })
Check("QOL-vendorpanel-ui-K08", VP_FILE, function()
    return VendorL()["VENDORPANEL_SHIFT_BUY"]
end, { label = function() return VendorL()["VENDORPANEL_SHIFT_BUY"] end })
Check("QOL-vendorpanel-ui-K09", VP_FILE, function()
    return VendorL()["VENDORPANEL_REFILL_AMMO"]
end, { label = function() return VendorL()["VENDORPANEL_REFILL_AMMO"] end })
Check("QOL-vendorpanel-ui-K10", VP_FILE, function()
    return VendorL()["VENDOR_SKIP_ILVL1"]
end, { label = function() return VendorL()["VENDOR_SKIP_ILVL1"] end })
Dropdown("QOL-vendorpanel-ui-K11", VP_FILE, function()
    return VendorL()["FILTER"]
end, { text = function() return VendorL()["FILTER"] end })

ns.UITest("QOL-vendorpanel-ui-K12", "controls", function()
    return VendorL()["VENDOR_SEARCH_PLACEHOLDER"]
end, {
    file = VP_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 24,
            placeholderText = VendorL()["VENDOR_SEARCH_PLACEHOLDER"],
        })
    end,
})
ns.UITest("QOL-vendorpanel-ui-K13", "controls", function()
    return VendorL()["VENDOR_GEAR_ILVL_LABEL"]
end, {
    file = VP_FILE,
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, {
            width = 60,
            height = 22,
            maxLetters = 4,
        })
        box:SetNumeric(true)
        return box
    end,
})
ns.UITest("QOL-vendorpanel-ui-K14", "controls", function()
    return VendorL()["VENDOR_AMMO_RESERVE"]
end, {
    file = VP_FILE,
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, {
            width = 80,
            height = 22,
            maxLetters = 6,
        })
        box:SetNumeric(true)
        return box
    end,
})
ns.UITest("QOL-vendorpanel-ui-K15", "controls", function()
    return VendorL()["VENDOR_FILTER_NAME_LABEL"]
end, {
    file = VP_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 24,
            maxLetters = 32,
        })
    end,
})

local MM_FILE = "Modules/external/map_mini_tools/map_mini_tools-engine.lua"

local function MiniL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.map_mini_tools")
end

local function MiniMod()
    return ns.ModuleRegistry:GetById("map_mini_tools")
end

Row("QOL-mapminitools-engine-M01", MM_FILE, "main", function()
    return MiniL()["MMSKIN_ZONE_TEXT"]
end, function()
    local mod = MiniMod()
    if mod and mod.ShowZoneText then
        mod.ShowZoneText()
    end
end)

Row("QOL-mapminitools-engine-M02", MM_FILE, "main", function()
    return MiniL()["MMSKIN_CLOCK"]
end, function()
    local mod = MiniMod()
    if mod and mod.ShowClock then
        mod.ShowClock()
    end
end)

Row("QOL-mapminitools-engine-M03", MM_FILE, "main", function()
    return MiniL()["MMSKIN_DIFF_TEXT"]
end, function()
    local mod = MiniMod()
    if mod and mod.ShowDifficultyText then
        mod.ShowDifficultyText()
    end
end)

Row("QOL-mapminitools-engine-M04", MM_FILE, "main", function()
    return MiniL()["MMSKIN_PERF"]
end, function()
    local mod = MiniMod()
    if mod and mod.ShowPerf then
        mod.ShowPerf()
    end
end)

Row("QOL-mapminitools-engine-M05", MM_FILE, "main", function()
    return MiniL()["MMSKIN_DEBUG_SHOW"]
end, function()
    local mod = MiniMod()
    if mod and mod.ShowDebugIcons then
        mod.ShowDebugIcons()
    end
end)

Row("QOL-mapminitools-engine-M06", MM_FILE, "main", function()
    return MiniL()["MMSKIN_BORDER"]
end, function()
    local mod = MiniMod()
    if mod and mod.RefreshBorder then
        mod.RefreshBorder()
    end
end)

Row("QOL-mapminitools-engine-F01", MM_FILE, "confirmations", function()
    return (MiniL()["MMSKIN_RELOAD_PROMPT"]:gsub("\n", " - "))
end, function()
    local mod = MiniMod()
    if mod and mod.ShowReloadPrompt then
        mod.ShowReloadPrompt()
    end
end)

ns.UITest("QOL-mapminitools-engine-W01", "buttons", function()
    return WORLDMAP_BUTTON
end, {
    file = MM_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\Minimap\\UI-WorldMap-Icon",
            size = 20,
            tooltipTitle = WORLDMAP_BUTTON,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-mapminitools-engine-W02", "buttons", function()
    return DELVES_GREAT_VAULT_LABEL
end, {
    file = MM_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            atlas = "greatvault-32x32",
            size = 20,
            tooltipTitle = DELVES_GREAT_VAULT_LABEL,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-mapminitools-engine-W03", "buttons", function()
    return MiniL()["MMSKIN_ZONE_TEXT"]
end, {
    file = MM_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            height = 18,
        })
        local fs = OneWoW_GUI:CreateFixedFS(btn, OneWoW_GUI:GetFont(), 12, "OUTLINE")
        fs:SetPoint("LEFT", btn, "LEFT", 0, 0)
        fs:SetText(MiniL()["MMSKIN_ZONE_TEXT"])
        OneWoW_GUI:BindThemeColor(fs, "text", "ACCENT_PRIMARY")
        btn:SetWidth(math.max((fs:GetStringWidth() or 0) + 8, 40))
        return btn
    end,
})

ns.UITest("QOL-mapminitools-engine-W04", "buttons", function()
    return MiniL()["MMSKIN_CLOCK"]
end, {
    file = MM_FILE,
    show = function(parent)
        local btn = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            height = 18,
        })
        local fs = OneWoW_GUI:CreateFixedFS(btn, OneWoW_GUI:GetFont(), 12, "OUTLINE")
        fs:SetPoint("CENTER", btn, "CENTER", 0, 0)
        fs:SetText(MiniL()["MMSKIN_CLOCK"])
        OneWoW_GUI:BindThemeColor(fs, "text", "TEXT_PRIMARY")
        btn:SetWidth(math.max((fs:GetStringWidth() or 0) + 8, 40))
        return btn
    end,
})

local WORLD_ENGINE_FILE = "Modules/external/map_world_tools/map_world_tools-engine.lua"

local function WorldToolsL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.map_world_tools")
end

Row("QOL-mapworld-engine-M01", WORLD_ENGINE_FILE, "main", function()
    return WorldToolsL()["MAPWORLD_SHOW_COORDS"]
end, function()
    local mod = ns.ModuleRegistry:GetById("map_world_tools")
    if not mod or not mod.RefreshCoordsVisibility then
        return
    end
    OneWoW:EnsureLoaded("Blizzard_WorldMap")
    if WorldMapFrame and not WorldMapFrame:IsShown() then
        ShowUIPanel(WorldMapFrame)
    end
    mod.RefreshCoordsVisibility()
end)

local WORLD_FOREVER_FILE = "Modules/external/map_world_tools/map_world_tools-forever.lua"

Row("QOL-mapworld-forever-M01", WORLD_FOREVER_FILE, "main", function()
    return WorldToolsL()["MAPWORLD_ZONE_LEVELS"]
end, function()
    local mod = ns.ModuleRegistry:GetById("map_world_tools")
    if not mod or not mod.StartForeverMap then
        return
    end
    OneWoW:EnsureLoaded("Blizzard_WorldMap")
    if WorldMapFrame and not WorldMapFrame:IsShown() then
        ShowUIPanel(WorldMapFrame)
    end
    mod:StartForeverMap()
    mod:UpdateZoneLevel()
end)

local WORLD_UI_FILE = "Modules/external/map_world_tools/map_world_tools-ui.lua"

local function WorldSlider(id, label, minVal, maxVal, step, currentVal, fmt)
    ns.UITest(id, "controls", label, {
        file = WORLD_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 240,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = fmt,
                onChange = function() end,
            })
        end,
    })
end

ns.UITest("QOL-mapworld-ui-M01", "main", function()
    return WorldToolsL()["MAPWORLD_TITLE"]
end, {
    file = WORLD_UI_FILE,
    open = function()
        ns.UI.SelectFeature("map_world_tools")
    end,
    show = function(parent)
        local host = OneWoW_GUI:CreateLayoutFrame(parent, {
            width = 420,
            height = 40,
        })
        local mod = ns.ModuleRegistry:GetById("map_world_tools")
        local y = mod:CreateCustomDetail(host, 0)
        local h = math.abs(y or 0)
        if h < 1 then
            h = 40
        end
        host:SetHeight(h)
        return host
    end,
})

Check("QOL-mapworld-ui-K01", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_REVEAL_MAP"]
end)
Check("QOL-mapworld-ui-K02", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_TINT_UNEXPLORED"]
end)
WorldSlider("QOL-mapworld-ui-S01", function()
    return WorldToolsL()["MAPWORLD_UNEX_R"]
end, 0, 255, 1, 255, "%d")
WorldSlider("QOL-mapworld-ui-S02", function()
    return WorldToolsL()["MAPWORLD_UNEX_G"]
end, 0, 255, 1, 255, "%d")
WorldSlider("QOL-mapworld-ui-S03", function()
    return WorldToolsL()["MAPWORLD_UNEX_B"]
end, 0, 255, 1, 255, "%d")
WorldSlider("QOL-mapworld-ui-S04", function()
    return WorldToolsL()["MAPWORLD_UNEX_A"]
end, 10, 100, 5, 100, "%d%%")
Check("QOL-mapworld-ui-K03", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_REMOVE_FOG"]
end)
Check("QOL-mapworld-ui-K04", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_FOG_TINT"]
end)
WorldSlider("QOL-mapworld-ui-S05", function()
    return WorldToolsL()["MAPWORLD_RED"]
end, 0, 255, 1, 0, "%d")
WorldSlider("QOL-mapworld-ui-S06", function()
    return WorldToolsL()["MAPWORLD_GREEN"]
end, 0, 255, 1, 0, "%d")
WorldSlider("QOL-mapworld-ui-S07", function()
    return WorldToolsL()["MAPWORLD_BLUE"]
end, 0, 255, 1, 0, "%d")
Check("QOL-mapworld-ui-K05", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_CLEAR_BLACKOUT"]
end)
Check("QOL-mapworld-ui-K06", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_NO_MAP_FADE"]
end)
Check("QOL-mapworld-ui-K07", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_NO_MAP_EMOTE"]
end)
Check("QOL-mapworld-ui-K08", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_HIDE_FILTER_RESET"]
end)
Check("QOL-mapworld-ui-K09", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_HIDE_MAP_TUTORIAL"]
end)
Check("QOL-mapworld-ui-K10", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_SHOW_COORDS"]
end)
Check("QOL-mapworld-ui-K11", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_COORDS_LARGE"]
end)
Check("QOL-mapworld-ui-K12", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_COORDS_BG"]
end)
Check("QOL-mapworld-ui-K13", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_HIDE_CONTINENT_POI"]
end)
Check("QOL-mapworld-ui-K14", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_TRAVEL_PINS"]
end)
Check("QOL-mapworld-ui-K15", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_ZONE_LEVELS"]
end)
Check("QOL-mapworld-ui-K16", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_ENHANCE_BATTLE_MAP"]
end)
Check("QOL-mapworld-ui-K17", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_UNLOCK_BATTLEFIELD"]
end)
Check("QOL-mapworld-ui-K18", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_BATTLE_CENTER"]
end)
WorldSlider("QOL-mapworld-ui-S08", function()
    return WorldToolsL()["MAPWORLD_BATTLE_OPACITY"]
end, 10, 100, 5, 100, "%d%%")
WorldSlider("QOL-mapworld-ui-S09", function()
    return WorldToolsL()["MAPWORLD_BATTLE_GROUP"]
end, 8, 32, 1, 8, "%d")
WorldSlider("QOL-mapworld-ui-S10", function()
    return WorldToolsL()["MAPWORLD_BATTLE_PLAYER"]
end, 12, 48, 1, 12, "%d")
Check("QOL-mapworld-ui-K19", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_TINT_MENU"]
end)
Check("QOL-mapworld-ui-K20", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_CANVAS_TINT"]
end)
WorldSlider("QOL-mapworld-ui-S11", function()
    return WorldToolsL()["MAPWORLD_RED"]
end, 0, 255, 1, 0, "%d")
WorldSlider("QOL-mapworld-ui-S12", function()
    return WorldToolsL()["MAPWORLD_GREEN"]
end, 0, 255, 1, 0, "%d")
WorldSlider("QOL-mapworld-ui-S13", function()
    return WorldToolsL()["MAPWORLD_BLUE"]
end, 0, 255, 1, 0, "%d")
WorldSlider("QOL-mapworld-ui-S14", function()
    return OPACITY
end, 0, 100, 5, 40, "%d%%")
Check("QOL-mapworld-ui-K21", WORLD_UI_FILE, function()
    return WorldToolsL()["MAPWORLD_MAP_ALPHA"]
end)
WorldSlider("QOL-mapworld-ui-S15", function()
    return WorldToolsL()["MAPWORLD_MAP_ALPHA_SLIDER"]
end, 10, 100, 5, 100, "%d%%")

local AFK_FILE = "Modules/external/afkpanel/afkpanel.lua"

local function AfkL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.afkpanel")
end

local function AfkDropdownHeight()
    local offset = OneWoW_GUI:GetFontSizeOffset() or 0
    if offset < 0 then
        offset = 0
    end
    return 30 + offset
end

Row("QOL-afkpanel-M01", AFK_FILE, "main", function()
    return AfkL()["AFKPANEL_MODE_TITLE"]
end, function()
    local mod = ns.ModuleRegistry:GetById("afkpanel")
    if mod then
        mod:SetupFrames()
        mod:SetAFK(true)
    end
end)

ns.UITest("QOL-afkpanel-K01", "controls", function()
    return AfkL()["AFKPANEL_ACTION"]
end, {
    file = AFK_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateDropdown(parent, {
            text = DEFAULT,
            width = 160,
            height = AfkDropdownHeight(),
        })
    end,
})

local QIB_FILE = "Modules/external/questitembar/questitembar-ui.lua"

local function QibL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.questitembar")
end

local function QibSlider(id, label, minVal, maxVal, step, currentVal)
    ns.UITest(id, "controls", label, {
        file = QIB_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 170,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = "%d",
                onChange = function() end,
            })
        end,
    })
end

Row("QOL-questitembar-ui-M01", QIB_FILE, "main", function()
    return QibL()["QUESTITEMBAR_TITLE"]
end, function()
    ns.UI.SelectFeature("questitembar")
end)

Button("QOL-questitembar-ui-W01", QIB_FILE, function()
    return QibL()["SHOW_BAR"]
end, { height = 26 })
Button("QOL-questitembar-ui-W02", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_LOCK_BAR"]
end, {
    text = function()
        return QibL()["QUESTITEMBAR_LOCK_BAR"] .. QibL()["QUESTITEMBAR_LOCK_OFF"]
    end,
    height = 26,
})
Button("QOL-questitembar-ui-W03", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_SORT_QUEST"]
end, { height = 26 })
ns.UITest("QOL-questitembar-ui-W04", "buttons", function()
    return QibL()["QUESTITEMBAR_DEBUG_COL_QUEST"]
end, {
    file = QIB_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = QibL()["QUESTITEMBAR_DEBUG_COL_QUEST"],
            fontSize = 12,
            tooltipTitle = QibL()["QUESTITEMBAR_DEBUG_CLICK_QUEST"],
            onClick = function() end,
        })
    end,
})

Check("QOL-questitembar-ui-K01", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_HIDE_IF_EMPTY"]
end)
Check("QOL-questitembar-ui-K02", QIB_FILE, function()
    return QibL()["HIDE_ANCHOR_SHOW_ON_HOVER"]
end)
Dropdown("QOL-questitembar-ui-K03", QIB_FILE, function()
    return QibL()["GROW_DIRECTION"]
end, {
    text = function()
        return QibL()["QUESTITEMBAR_GROW_RIGHT"]
    end,
    width = 120,
    height = 26,
})
Check("QOL-questitembar-ui-K04", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_FILTER_SUPERTRACKED"]
end)
Check("QOL-questitembar-ui-K05", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_FILTER_CURRENT_ZONE"]
end)
Check("QOL-questitembar-ui-K06", QIB_FILE, function()
    return QibL()["QUESTITEMBAR_FILTER_TRACKED"]
end)
QibSlider("QOL-questitembar-ui-K07", function()
    return QibL()["BUTTON_SIZE"]
end, 24, 48, 2, 36)
QibSlider("QOL-questitembar-ui-K08", function()
    return QibL()["QUESTITEMBAR_COLUMNS"]
end, 1, 12, 1, 12)
QibSlider("QOL-questitembar-ui-K09", function()
    return QibL()["ICON_SPACING"]
end, 0, 12, 1, 4)
ns.UITest("QOL-questitembar-ui-K10", "controls", function()
    return QibL()["QUESTITEMBAR_DYNAMIC_ORDER"]
end, {
    file = QIB_FILE,
    show = function(parent)
        local chip = OneWoW_GUI:CreateFrame(parent, {
            height = 26,
            bgColor = "BG_TERTIARY",
            borderColor = "BORDER_SUBTLE",
            backdrop = OneWoW_GUI.Constants.BACKDROP_INNER_NO_INSETS,
            shadow = true,
        })
        local labelText = OneWoW_GUI:CreateFS(chip, 11)
        labelText:SetPoint("LEFT", chip, "LEFT", 10, 0)
        labelText:SetWordWrap(false)
        labelText:SetText(QibL()["QUESTITEMBAR_TIER_SUPERTRACKED"])
        OneWoW_GUI:BindThemeColor(labelText, "text", "TEXT_PRIMARY")
        local textW = labelText:GetStringWidth() or 1
        if textW < 1 then
            textW = 1
        end
        labelText:SetWidth(textW)
        labelText:SetText(QibL()["QUESTITEMBAR_TIER_SUPERTRACKED"])
        local textH = labelText:GetStringHeight() or 14
        chip:SetSize(math.max(48, textW + 20), math.max(26, textH + 8))
        return chip
    end,
})

local QIB_ENGINE_FILE = "Modules/external/questitembar/questitembar.lua"

Row("QOL-questitembar-M01", QIB_ENGINE_FILE, "main", function()
    return QibL()["QUESTITEMBAR_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("questitembar"):ShowPreview()
end)

ns.UITest("QOL-questitembar-W01", "buttons", function()
    return QibL()["LEFT_CLICK_TO_USE"]
end, {
    file = QIB_ENGINE_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSkinnedIcon(parent, {
            size = 36,
            preset = "clean",
            iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
            quality = Enum.ItemQuality.Rare,
            showCount = true,
            count = 2,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-questitembar-W02", "buttons", function()
    return QibL()["CLICK_AND_DRAG_TO_MOVE"]
end, {
    file = QIB_ENGINE_FILE,
    show = function(parent)
        local handle = OneWoW_GUI:CreateFrame(parent, {
            width = 20,
            height = 36,
            backdrop = OneWoW_GUI.Constants.BACKDROP_SIMPLE,
            bgColor = "BG_TERTIARY",
            shadow = true,
        })
        local line = handle:CreateTexture(nil, "ARTWORK")
        line:SetSize(3, 20)
        line:SetPoint("CENTER")
        OneWoW_GUI:BindThemeColor(line, "texture", "BORDER_DEFAULT")
        return handle
    end,
})

Button("QOL-questitembar-W03", QIB_ENGINE_FILE, function()
    return QibL()["QUESTITEMBAR_CONTEXT_LOCK"]
end, { height = 22, minWidth = 40, paddingX = 12 })

Button("QOL-questitembar-W04", QIB_ENGINE_FILE, function()
    return QibL()["OPEN_SETTINGS"]
end, { height = 22, minWidth = 40, paddingX = 12 })

local FLYOUT_FILE = "Portals/portalhub-flyouts.lua"

ns.UITest("QOL-portalhub-flyouts-W01", "buttons", function()
    return L()["SETTINGS_PORTALHUB_HOVER_TO_EXPAND"]
end, {
    file = FLYOUT_FILE,
    show = function(parent)
        return ns.PortalHubFlyouts:CreateFlyoutParentButton(
            parent,
            "Interface\\Icons\\INV_Misc_Bag_10",
            36,
            0,
            0,
            { { type = "spell", id = 131204, available = false } },
            "RIGHT",
            L()["PORTAL_ESC_MAGE_TELEPORT"],
            false,
            false
        )
    end,
})

ns.UITest("QOL-portalhub-flyouts-W02", "buttons", function()
    return L()["PORTALS_SUBTAB"]
end, {
    file = FLYOUT_FILE,
    show = function(parent)
        return ns.PortalHubFlyouts:CreateFlyoutButton(parent, {
            type = "spell",
            id = 131204,
            available = false,
        }, 0, 0, 36)
    end,
})

local NESTED_FILE = "Portals/portalhub-flyouts-nested.lua"

ns.UITest("QOL-portalhub-nested-W01", "buttons", function()
    return L()["PORTAL_ESC_DUN"]
end, {
    file = NESTED_FILE,
    show = function(parent)
        return ns.NestedFlyouts:CreateDungeonsButton(parent, 36, 0, {
            {
                icon = "Interface\\Icons\\Achievement_Boss_Archaedas",
                label = L()["PORTAL_ESC_EXP_TWW"],
                portals = { { type = "spell", id = 131204, available = false } },
            },
        }, false)
    end,
})

ns.UITest("QOL-portalhub-nested-W02", "buttons", function()
    return RAID
end, {
    file = NESTED_FILE,
    show = function(parent)
        return ns.NestedFlyouts:CreateRaidsButton(parent, 36, 0, {
            {
                icon = 4062765,
                label = L()["PORTAL_ESC_EXP_TWW"],
                portals = { { type = "spell", id = 131204, available = false } },
            },
        }, false)
    end,
})

local LFG_FILE = "Portals/portalhub-lfg.lua"

Row("QOL-portalhub-lfg-D01", LFG_FILE, "dialogs", function()
    return L()["PORTAL_LFG_PROMPT_TITLE"]
end, function()
    ns.PortalHubLFG:ShowPreview()
end)

ns.UITest("QOL-portalhub-lfg-W01", "buttons", function()
    return L()["PORTAL_LFG_PROMPT_TELEPORT"]
end, {
    file = LFG_FILE,
    show = function(parent)
        local labelText = L()["PORTAL_LFG_PROMPT_TELEPORT"]
        local gap = OneWoW_GUI:GetSpacing("SM")
        local textW = OneWoW_GUI:MeasureStringWidth(labelText, 12)
        if textW < 1 then
            textW = 1
        end
        local button = OneWoW_GUI:CreateChromeButton(parent, {
            chrome = false,
            width = 36 + gap * 3 + textW,
            height = 52,
        })
        local label = OneWoW_GUI:CreateFS(button, 12)
        label:SetJustifyH("LEFT")
        label:SetText(labelText)
        OneWoW_GUI:BindThemeColor(label, "text", "TEXT_PRIMARY")
        button.label = label
        OneWoW_GUI:SkinIconLabelRow(button, {
            preset = "clean",
            iconSize = 36,
            iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
        })
        return button
    end,
})

Button("QOL-portalhub-lfg-W02", LFG_FILE, function()
    return L()["PORTAL_LFG_PROMPT_TURN_OFF"]
end, { height = 22 })

local QT_FILE = "Modules/external/questtools/questtools.lua"

local function QtL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.questtools")
end

Row("QOL-questtools-M01", QT_FILE, "main", function()
    return QtL()["QUESTTOOLS_TITLE"]
end, function()
    ns.UI.SelectFeature("questtools")
end)

Button("QOL-questtools-W01", QT_FILE, function()
    return RECENT_ALLIES_MENU_BUTTON_LABEL_PIN
end, { height = 26 })
Button("QOL-questtools-W02", QT_FILE, function()
    return RECENT_ALLIES_MENU_BUTTON_LABEL_UNPIN
end, { height = 26 })
ns.UITest("QOL-questtools-W03", "buttons", function()
    return QtL()["QUESTTOOLS_TOGGLE_REWARDS"]
end, {
    file = QT_FILE,
    show = function(parent)
        local icon = OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\MoneyFrame\\UI-GoldIcon",
            size = 20,
        })
        icon:EnableMouse(false)
        return icon
    end,
})

Check("QOL-questtools-K01", QT_FILE, function()
    return QtL()["QUESTTOOLS_REQUIRE_MODIFIER"]
end)
Dropdown("QOL-questtools-K02", QT_FILE, function()
    return QtL()["QUESTTOOLS_MODIFIER_KEY"]
end, {
    text = function()
        return SHIFT_KEY_TEXT
    end,
    width = 220,
    height = 30,
})

local CE_FILE = "Modules/external/cursorenhancer/cursorenhancer-ui.lua"

local function CeL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.cursorenhancer")
end

local function CeSlider(id, label, minVal, maxVal, step, currentVal, fmt)
    ns.UITest(id, "controls", label, {
        file = CE_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 240,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = fmt,
                onChange = function() end,
            })
        end,
    })
end

Row("QOL-cursorenhancer-ui-M01", CE_FILE, "main", function()
    return CeL()["CURSORENHANCER_TITLE"]
end, function()
    ns.UI.SelectFeature("cursorenhancer")
end)

Button("QOL-cursorenhancer-ui-W01", CE_FILE, function()
    return CeL()["CURSORENHANCER_ADD_SITUATION"]
end)
Button("QOL-cursorenhancer-ui-W02", CE_FILE, function()
    return DELETE
end)
Button("QOL-cursorenhancer-ui-W03", CE_FILE, function()
    return CeL()["CURSORENHANCER_EXPAND"]
end)
Button("QOL-cursorenhancer-ui-W04", CE_FILE, function()
    return CeL()["CURSORENHANCER_COLLAPSE"]
end)

Check("QOL-cursorenhancer-ui-K01", CE_FILE, function()
    return CeL()["CURSORENHANCER_ONLY_MOUSELOOK"]
end)
Check("QOL-cursorenhancer-ui-K02", CE_FILE, function()
    return CeL()["CURSORENHANCER_USE_CLASS_COLOR"]
end)
Check("QOL-cursorenhancer-ui-K03", CE_FILE, function()
    return CeL()["CURSORENHANCER_GCD_MIDDLE"]
end)
Check("QOL-cursorenhancer-ui-K04", CE_FILE, function()
    return CeL()["CURSORENHANCER_SWIPE_FILL"]
end)
Check("QOL-cursorenhancer-ui-K05", CE_FILE, function()
    return CeL()["CURSORENHANCER_CAST_OUTER"]
end)
Check("QOL-cursorenhancer-ui-K06", CE_FILE, function()
    return CeL()["CURSORENHANCER_PIPS_ENABLE"]
end)
Check("QOL-cursorenhancer-ui-K07", CE_FILE, function()
    return CeL()["CURSORENHANCER_PIP_FILL_LTR"]
end)
Check("QOL-cursorenhancer-ui-K08", CE_FILE, function()
    return CeL()["CURSORENHANCER_ENABLE_GCD"]
end)
Check("QOL-cursorenhancer-ui-K09", CE_FILE, function()
    return CeL()["CURSORENHANCER_ENABLE_CAST"]
end)
Check("QOL-cursorenhancer-ui-K10", CE_FILE, function()
    return CeL()["CURSORENHANCER_ATTACH"]
end)
Check("QOL-cursorenhancer-ui-K11", CE_FILE, function()
    return CeL()["CURSORENHANCER_SHOW_SPARK"]
end)
Check("QOL-cursorenhancer-ui-K12", CE_FILE, function()
    return CeL()["CURSORENHANCER_ENABLED"]
end)
Check("QOL-cursorenhancer-ui-K13", CE_FILE, function()
    return CeL()["CURSORENHANCER_DISABLED"]
end)

Dropdown("QOL-cursorenhancer-ui-K14", CE_FILE, function()
    return CeL()["CURSORENHANCER_CENTER_MARKER_STYLE"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_MARKER_DOT"]
    end,
    width = 200,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K15", CE_FILE, function()
    return CeL()["CURSORENHANCER_TRAIL_STYLE"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_TRAIL_STYLE_RING"]
    end,
    width = 200,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K16", CE_FILE, function()
    return CeL()["CURSORENHANCER_RING_TEXTURE"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_TEX_C1"]
    end,
    width = 200,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K17", CE_FILE, function()
    return CeL()["CURSORENHANCER_PLACE"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_PLACE_EVERYWHERE"]
    end,
    width = 180,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K18", CE_FILE, function()
    return COMBAT
end, {
    text = function()
        return CeL()["CURSORENHANCER_COMBAT_EITHER"]
    end,
    width = 180,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K19", CE_FILE, function()
    return CeL()["CURSORENHANCER_MODE_USE_GLOBAL"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_MODE_USE_GLOBAL"]
    end,
    width = 160,
    height = 22,
})
Dropdown("QOL-cursorenhancer-ui-K20", CE_FILE, function()
    return CeL()["CURSORENHANCER_MODE_OFF"]
end, {
    text = function()
        return CeL()["CURSORENHANCER_MODE_OFF"]
    end,
    width = 160,
    height = 22,
})

CeSlider("QOL-cursorenhancer-ui-K21", function()
    return CeL()["CURSORENHANCER_RING_SIZE"]
end, 40, 200, 1, 90, "%d")
CeSlider("QOL-cursorenhancer-ui-K22", function()
    return CeL()["CURSORENHANCER_OFFSET_X"]
end, -200, 200, 1, 0, "%d")
CeSlider("QOL-cursorenhancer-ui-K23", function()
    return CeL()["CURSORENHANCER_OFFSET_Y"]
end, -200, 200, 1, 0, "%d")
CeSlider("QOL-cursorenhancer-ui-K24", function()
    return CeL()["CURSORENHANCER_BASE_ALPHA"]
end, 0, 100, 5, 100, "%d%%")
CeSlider("QOL-cursorenhancer-ui-K25", function()
    return CeL()["CURSORENHANCER_TRAIL_SIZE"]
end, 8, 96, 1, 36, "%d")
CeSlider("QOL-cursorenhancer-ui-K26", function()
    return CeL()["CURSORENHANCER_TRAIL_FADE"]
end, 0.2, 2.0, 0.1, 0.6, "%.1f")
CeSlider("QOL-cursorenhancer-ui-K27", function()
    return CeL()["CURSORENHANCER_PIP_SIZE"]
end, 12, 64, 1, 28, "%d")
CeSlider("QOL-cursorenhancer-ui-K28", function()
    return CeL()["CURSORENHANCER_PIP_OFFSET_X"]
end, -80, 80, 1, 0, "%d")
CeSlider("QOL-cursorenhancer-ui-K29", function()
    return CeL()["CURSORENHANCER_PIP_OFFSET_Y"]
end, -80, 80, 1, 0, "%d")
CeSlider("QOL-cursorenhancer-ui-K30", function()
    return CeL()["CURSORENHANCER_RADIUS"]
end, 8, 80, 1, 21, "%d")
CeSlider("QOL-cursorenhancer-ui-K31", function()
    return OPACITY
end, 0, 100, 5, 80, "%d%%")

ns.UITest("QOL-cursorenhancer-ui-K32", "controls", function()
    return COLOR
end, {
    file = CE_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateColorSwatch(parent, {
            size = 22,
            getColor = function()
                return 1, 1, 1
            end,
            onColorChanged = function() end,
        })
    end,
})

local IB_FILE = "Modules/external/iconbrowser/browser.lua"

local function IbL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.iconbrowser")
end

Row("QOL-iconbrowser-browser-M01", IB_FILE, "main", function()
    return IbL()["ICONBROWSER_TITLE"]
end, function()
    local result = OneWoW_GUI:GetOrCreateDialog({
        name = "OneWoWQoLIconBrowserUITest",
        title = IbL()["ICONBROWSER_TITLE"],
        width = 560,
        height = 480,
    }, function(dialog)
        local browser = OneWoW_QoL_API.CreateIconBrowser(dialog.contentFrame)
        browser:SetAllPoints(dialog.contentFrame)
    end)
    result.frame:Show()
    result.frame:Raise()
end)

ns.UITest("QOL-iconbrowser-browser-W01", "buttons", function()
    return IbL()["ICONBROWSER_TITLE"]
end, {
    file = IB_FILE,
    show = function(parent)
        local icon = OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = 134400,
            size = 42,
            onClick = function() end,
        })
        local ring = OneWoW_GUI:CreateSquareEdgeRing(icon, { thickness = 2 })
        ring:SetAllPoints(icon)
        ring:EnableMouse(false)
        OneWoW_GUI:BindThemePainter(ring, function(region)
            local r, g, b = OneWoW_GUI:GetThemeColor("ACCENT_PRIMARY")
            region:SetEdgeColor(r, g, b, 1)
        end)
        return icon
    end,
})

Dropdown("QOL-iconbrowser-browser-K01", IB_FILE, function()
    return FILTER
end, {
    text = function()
        return FILTER
    end,
    width = 110,
    height = 22,
})

ns.UITest("QOL-iconbrowser-browser-K02", "controls", function()
    return SEARCH
end, {
    file = IB_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 22,
            placeholderText = SEARCH,
            showClear = true,
        })
    end,
})

local MB_FILE = "Modules/external/minimapbuttons/minimapbuttons.lua"
local MB_UI_FILE = "Modules/external/minimapbuttons/minimapbuttons-ui.lua"

local function MbL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.minimapbuttons")
end

local function MinimapButtons()
    return ns.ModuleRegistry:GetById("minimapbuttons")
end

Row("QOL-minimapbuttons-M01", MB_FILE, "main", function()
    return MbL()["MMBTNS_TITLE"]
end, function()
    MinimapButtons():ShowPanel()
end)

Row("QOL-minimapbuttons-D01", MB_FILE, "dialogs", function()
    return MbL()["MMBTNS_PROMPT_TITLE"]
end, function()
    MinimapButtons():ShowCollectPrompt({}, false)
end)

Row("QOL-minimapbuttons-F01", MB_FILE, "confirmations", function()
    return MbL()["MMBTNS_TITLE"]
end, function()
    MinimapButtons():ShowDisableReloadDialog()
end)

ns.UITest("QOL-minimapbuttons-W01", "buttons", function()
    return MbL()["MMBTNS_TITLE"]
end, {
    file = MB_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateRoundIcon(parent, {
            size = 36,
            texture = OneWoW_GUI:GetBrandIcon(OneWoW_GUI:GetSetting("minimap.theme")),
            onClick = function() end,
        })
    end,
})

Button("QOL-minimapbuttons-W02", MB_FILE, function()
    return MbL()["MMBTNS_PROMPT_COLLECT"]
end, { height = 24, minWidth = 72, paddingX = 16 })

Button("QOL-minimapbuttons-W03", MB_FILE, function()
    return MbL()["MMBTNS_PROMPT_LATER"]
end, { height = 24, minWidth = 72, paddingX = 16 })

Button("QOL-minimapbuttons-W04", MB_FILE, function()
    return MbL()["MMBTNS_PROMPT_NEVER"]
end, { height = 24, minWidth = 40, paddingX = 12 })

ns.UITest("QOL-minimapbuttons-K01", "controls", function()
    return SEARCH
end, {
    file = MB_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 180,
            height = 26,
            maxLetters = 30,
            placeholderText = SEARCH,
        })
    end,
})

local function MbUiSlider(id, label, minVal, maxVal, step, currentVal, fmt)
    ns.UITest(id, "controls", label, {
        file = MB_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 260,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = fmt,
                onChange = function() end,
            })
        end,
    })
end

local function MbTileLabel(tileId)
    return function()
        local tiles = MinimapButtons():GetEnhancedTileCatalog()
        for i = 1, #tiles do
            if tiles[i].id == tileId then
                return tiles[i].label
            end
        end
        return tileId
    end
end

Row("QOL-minimapbuttons-ui-M01", MB_UI_FILE, "main", function()
    return MbL()["MMBTNS_TITLE"]
end, function()
    ns.UI.SelectFeature("minimapbuttons")
end)

ns.UITest("QOL-minimapbuttons-ui-W01", "buttons", function()
    return MbL()["MMBTNS_ICONS_REMOVE_TT"]
end, {
    file = MB_UI_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\Buttons\\UI-GroupLoot-Pass-Up",
            size = 14,
            onClick = function() end,
        })
    end,
})

Check("QOL-minimapbuttons-ui-K01", MB_UI_FILE, function()
    return MbL()["MMBTNS_COLLECT"]
end)
Check("QOL-minimapbuttons-ui-K02", MB_UI_FILE, function()
    return MbL()["MMBTNS_SHOW_DISABLED"]
end)
Check("QOL-minimapbuttons-ui-K03", MB_UI_FILE, function()
    return MbL()["MMBTNS_SHOW_PANEL"]
end, { checked = true })
Check("QOL-minimapbuttons-ui-K04", MB_UI_FILE, function()
    return MbL()["MMBTNS_ENHANCED_MENU"]
end)
Check("QOL-minimapbuttons-ui-K05", MB_UI_FILE, function()
    return MbL()["MMBTNS_LOCK_POSITION"]
end)
Check("QOL-minimapbuttons-ui-K06", MB_UI_FILE, function()
    return MbL()["MMBTNS_ALSO_SHOW_ON_MINIMAP"]
end)
Check("QOL-minimapbuttons-ui-K07", MB_UI_FILE, function()
    return MbL()["MMBTNS_SHOW_TOOLTIPS"]
end, { checked = true })

Check("QOL-minimapbuttons-ui-K08", MB_UI_FILE, MbTileLabel("OneWoW"), { checked = true })
Check("QOL-minimapbuttons-ui-K09", MB_UI_FILE, MbTileLabel("OneWoW_Notes"), { checked = true })
Check("QOL-minimapbuttons-ui-K10", MB_UI_FILE, MbTileLabel("OneWoW_AltTracker"), { checked = true })
Check("QOL-minimapbuttons-ui-K11", MB_UI_FILE, MbTileLabel("OneWoW_Catalog"), { checked = true })
Check("QOL-minimapbuttons-ui-K12", MB_UI_FILE, MbTileLabel("OneWoW_Trackers"), { checked = true })
Check("QOL-minimapbuttons-ui-K13", MB_UI_FILE, MbTileLabel("OneWoW_QoL"), { checked = true })
Check("QOL-minimapbuttons-ui-K14", MB_UI_FILE, MbTileLabel("OneWoW_DirectDeposit"), { checked = true })
Check("QOL-minimapbuttons-ui-K15", MB_UI_FILE, MbTileLabel("OneWoW_ShoppingList"), { checked = true })
Check("QOL-minimapbuttons-ui-K16", MB_UI_FILE, MbTileLabel("OneWoW_Mail"), { checked = true })
Check("QOL-minimapbuttons-ui-K17", MB_UI_FILE, MbTileLabel("OneWoW_Bags"), { checked = true })
Check("QOL-minimapbuttons-ui-K18", MB_UI_FILE, MbTileLabel("OneWoW_Utility_DevTool"), { checked = true })
Check("QOL-minimapbuttons-ui-K19", MB_UI_FILE, MbTileLabel("settings"), { checked = true })
Check("QOL-minimapbuttons-ui-K20", MB_UI_FILE, MbTileLabel("portals"), { checked = true })

Dropdown("QOL-minimapbuttons-ui-K21", MB_UI_FILE, function()
    return MbL()["MMBTNS_ICONS_HEADER"]
end, {
    text = function()
        return MbL()["MMBTNS_ICONS_MINI"]
    end,
    width = 110,
    height = 22,
})
Dropdown("QOL-minimapbuttons-ui-K22", MB_UI_FILE, function()
    return MbL()["MMBTNS_CLOSE_MODE"]
end, {
    text = function()
        return MbL()["MMBTNS_AUTO_CLOSE"]
    end,
    width = 140,
    height = 26,
})
Dropdown("QOL-minimapbuttons-ui-K23", MB_UI_FILE, function()
    return MbL()["MMBTNS_FEATURE_ICON_STYLE"]
end, {
    text = function()
        return MbL()["MMBTNS_FEATURE_ICON_RING"]
    end,
    width = 140,
    height = 26,
})
Dropdown("QOL-minimapbuttons-ui-K24", MB_UI_FILE, function()
    return MbL()["GROW_DIRECTION"]
end, {
    text = function()
        return MbL()["DOWN"]
    end,
    width = 120,
    height = 26,
})

MbUiSlider("QOL-minimapbuttons-ui-K25", function()
    return MbL()["MMBTNS_AUTO_CLOSE_DELAY"]
end, 1, 10, 1, 3, "%d")
MbUiSlider("QOL-minimapbuttons-ui-K26", function()
    return MbL()["MMBTNS_MAX_COLUMNS"]
end, 1, 20, 1, 6, "%d")
MbUiSlider("QOL-minimapbuttons-ui-K27", function()
    return MbL()["MMBTNS_MAX_ROWS"]
end, 0, 10, 1, 0, "%d")
MbUiSlider("QOL-minimapbuttons-ui-K28", function()
    return MbL()["BUTTON_SIZE"]
end, 24, 48, 2, 34, "%d")
MbUiSlider("QOL-minimapbuttons-ui-K29", function()
    return MbL()["MMBTNS_BUTTON_SCALE"]
end, 1, 50, 1, 10, "%d")
MbUiSlider("QOL-minimapbuttons-ui-K30", function()
    return MbL()["MMBTNS_BUTTON_SPACING"]
end, 0, 8, 1, 2, "%d")

local PP_FILE = "Modules/external/professionspanel/professionspanel-ui.lua"

local function ProfL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.professionspanel")
end

Row("QOL-professionspanel-ui-M01", PP_FILE, "main", function()
    return ProfL()["PROFPANEL_STATS_TITLE"]
end, function()
    local mod = ns.ModuleRegistry:GetById("professionspanel")
    if not mod._panel then
        mod._panel = ns.ProfPanelUI:CreatePanel()
    end
    local panel = mod._panel
    panel.manuallyHidden = false
    local L = ProfL()
    ns.ProfPanelUI:UpdatePanel(panel, L["PROFPANEL_STATS_TITLE"], {
        {
            name = L["PROFPANEL_STATS_TITLE"],
            firstCraft = 2,
            learned = 12,
            total = 40,
            currentSkill = 50,
            maxSkill = 100,
        },
    }, {
        {
            name = "Alt",
            realm = "Realm",
            class = "MAGE",
            skillLevel = 25,
            maxSkill = 100,
            bestSkill = 25,
            bestExpansion = L["PROFPANEL_STATS_TITLE"],
            lastScan = time() - 120,
            expansions = {
                {
                    label = L["PROFPANEL_STATS_TITLE"],
                    skillLevel = 25,
                    maxSkill = 100,
                    order = 1,
                },
            },
        },
    }, true, 8)
    local host = ProfessionsFrame or TradeSkillFrame
    if not host or not host:IsShown() then
        panel:SetParent(UIParent)
        panel:ClearAllPoints()
        panel:SetPoint("CENTER")
        panel:SetSize(340, 480)
        ns.ProfPanelUI:Relayout(panel)
    end
    panel:Show()
end)

ns.UITest("QOL-professionspanel-ui-W01", "buttons", function()
    return string.format("%s: %d", ProfL()["PROFPANEL_FC"], 1)
end, {
    file = PP_FILE,
    show = function(parent)
        local row = ns.ProfPanelUI:CreateExpansionRow(parent)
        row:SetWidth(280)
        ns.ProfPanelUI:ApplyExpansionRow(row, {
            name = ProfL()["PROFPANEL_STATS_TITLE"],
            firstCraft = 1,
            learned = 4,
            total = 10,
            currentSkill = 25,
            maxSkill = 100,
        })
        return row
    end,
})

ns.UITest("QOL-professionspanel-ui-K01", "controls", function()
    return string.format(ProfL()["PROFPANEL_SKILL"], 50, 100)
end, {
    file = PP_FILE,
    show = function(parent)
        local bar = OneWoW_GUI:CreateProgressBar(parent, {
            min = 0,
            max = 100,
            value = 50,
            height = 12,
        })
        bar:SetWidth(200)
        bar:UpdateProgress(50, 100)
        return bar
    end,
})

local CHARINFO_FILE = "Modules/external/charinfo/charinfo.lua"

local function CharL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.charinfo")
end

Row("QOL-charinfo-M01", CHARINFO_FILE, "main", function()
    return CharL()["CHARINFO_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("charinfo"):ShowOnCharacter()
end)

ns.UITest("QOL-charinfo-W01", "buttons", function()
    return CharL()["CHARINFO_ENCHANTED"]
end, {
    file = CHARINFO_FILE,
    show = function(parent)
        return ns.ModuleRegistry:GetById("charinfo"):CreateEnchantStatusButton(parent)
    end,
})

ns.UITest("QOL-charinfo-W02", "buttons", function()
    return CharL()["CHARINFO_ALL_SOCKETS_FILLED"]
end, {
    file = CHARINFO_FILE,
    show = function(parent)
        return ns.ModuleRegistry:GetById("charinfo"):CreateGemStatusButton(parent)
    end,
})

local charinfoSlots = {
    "CHARINFO_SLOT_HEAD",
    "CHARINFO_SLOT_NECK",
    "CHARINFO_SLOT_SHOULDER",
    "CHARINFO_SLOT_BACK",
    "CHARINFO_SLOT_CHEST",
    "CHARINFO_SLOT_WRIST",
    "CHARINFO_SLOT_MAINHAND",
    "CHARINFO_SLOT_HANDS",
    "CHARINFO_SLOT_WAIST",
    "CHARINFO_SLOT_LEGS",
    "CHARINFO_SLOT_FEET",
    "CHARINFO_SLOT_RING1",
    "CHARINFO_SLOT_RING2",
    "CHARINFO_SLOT_OFFHAND",
}
for i = 1, #charinfoSlots do
    local key = charinfoSlots[i]
    ns.UITest(string.format("QOL-charinfo-K%02d", i), "controls", function()
        return CharL()[key]
    end, {
        file = CHARINFO_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
                onLabel = CharL()["FEATURES_ON"],
                offLabel = CharL()["FEATURES_OFF"],
                value = true,
                isEnabled = true,
                onValueChange = function() end,
            })
        end,
    })
end

local BAGBAR_FILE = "Modules/external/bagbar/bagbar.lua"

local function BagL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.bagbar")
end

Row("QOL-bagbar-M01", BAGBAR_FILE, "main", function()
    return BagL()["BAGBAR_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("bagbar"):ShowPreview()
end)

ns.UITest("QOL-bagbar-W01", "buttons", function()
    return BagL()["LEFT_CLICK_TO_USE"]
end, {
    file = BAGBAR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSkinnedIcon(parent, {
            size = 36,
            preset = "clean",
            iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
            quality = Enum.ItemQuality.Rare,
            showCount = true,
            count = 2,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-bagbar-W02", "buttons", function()
    return BagL()["CLICK_AND_DRAG_TO_MOVE"]
end, {
    file = BAGBAR_FILE,
    show = function(parent)
        local handle = OneWoW_GUI:CreateFrame(parent, {
            width = 20,
            height = 36,
            backdrop = OneWoW_GUI.Constants.BACKDROP_SIMPLE,
            bgColor = "BG_TERTIARY",
            shadow = true,
        })
        local line = handle:CreateTexture(nil, "ARTWORK")
        line:SetSize(3, 20)
        line:SetPoint("CENTER")
        OneWoW_GUI:BindThemeColor(line, "texture", "BORDER_DEFAULT")
        return handle
    end,
})

Button("QOL-bagbar-W03", BAGBAR_FILE, function()
    return BagL()["BAGBAR_CONTEXT_LOCK"]
end, { height = 22, minWidth = 40, paddingX = 12 })

Button("QOL-bagbar-W04", BAGBAR_FILE, function()
    return BagL()["OPEN_SETTINGS"]
end, { height = 22, minWidth = 40, paddingX = 12 })

local LFG_FILE = "Modules/external/lfgpanel/lfgpanel-ui.lua"

local function LfgL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.lfgpanel")
end

Row("QOL-lfgpanel-ui-M01", LFG_FILE, "main", function()
    return LfgL()["LOCKOUTS"]
end, function()
    if not PVEFrame then
        OneWoW:EnsureLoaded("Blizzard_GroupFinder")
    end
    local ui = ns.LFGPanelUI
    local panel = ui:CreateDialog()
    if not panel then return end
    ui:CreateToggleButton()
    if PVEFrame and PVEFrame:IsShown() then
        panel:SetParent(PVEFrame)
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", PVEFrame, "TOPRIGHT", 0, 0)
        panel:SetPoint("BOTTOMLEFT", PVEFrame, "BOTTOMRIGHT", 0, 0)
    else
        panel:SetParent(UIParent)
        panel:ClearAllPoints()
        panel:SetPoint("CENTER")
        panel:SetSize(300, 480)
    end
    panel:Show()
end)

Button("QOL-lfgpanel-ui-W01", LFG_FILE, function()
    return REFRESH
end, { height = 22, minWidth = 80 })

ns.UITest("QOL-lfgpanel-ui-W02", "buttons", function()
    return LfgL()["LFGPANEL_TITLE"]
end, {
    file = LFG_FILE,
    show = function(parent)
        local theme = OneWoW_GUI:GetSetting("minimap.theme") or "horde"
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = OneWoW_GUI:GetBrandIcon(theme),
            size = 32,
            tooltipTitle = LfgL()["LFGPANEL_TITLE"],
            onClick = function() end,
        })
    end,
})

Check("QOL-lfgpanel-ui-K01", LFG_FILE, function()
    return LfgL()["LFGPANEL_OPT_FILTER_LFG"]
end, { checked = true })

Dropdown("QOL-lfgpanel-ui-K02", LFG_FILE, function()
    return LfgL()["ALL_DIFFICULTIES"]
end, { width = 180, height = 22 })

ns.UITest("QOL-lfgpanel-ui-K03", "controls", function()
    return LfgL()["LFGPANEL_TT_LOCKOUT"]
end, {
    file = LFG_FILE,
    show = function(parent)
        local row = ns.LFGPanelUI:BuildLockoutRow(parent)
        row:SetWidth(280)
        ns.LFGPanelUI:ApplyLockoutRow(row, {
            name = LfgL()["LOCKOUTS"],
            difficultyId = 16,
            isRaid = true,
            numEncounters = 8,
            encounterProgress = 3,
            timeLeft = 90000,
            extended = true,
            index = 1,
        })
        return row
    end,
})

local ESC_PANELS_FILE = "Portals/portalhub-esc-panels.lua"

local function EscPanelL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.escpanel")
end

local function OpenEscPanels()
    ShowUIPanel(GameMenuFrame)
    ns.EscPanels:Build()
end

Row("QOL-portalhub-esc-panels-M01", ESC_PANELS_FILE, "main", function()
    return EscPanelL()["ESCPANEL_TOGGLE_SHOW_CHARACTER"]
end, OpenEscPanels)

Row("QOL-portalhub-esc-panels-M02", ESC_PANELS_FILE, "main", function()
    return EscPanelL()["ESCPANEL_TOGGLE_SHOW_HERE"]
end, OpenEscPanels)

local ESC_FILE = "Portals/portalhub-esc.lua"

local function OpenEscPortals()
    ShowUIPanel(GameMenuFrame)
    ns.PortalHubEsc:ShowPortalFrames()
end

Row("QOL-portalhub-esc-M01", ESC_FILE, "main", function()
    return L()["Show Portals on ESC"]
end, OpenEscPortals)

Row("QOL-portalhub-esc-D01", ESC_FILE, "dialogs", function()
    return L()["SETTINGS_PORTALHUB_INSTANCE_STATISTICS"]
end, function()
    ns.PortalHubEsc:CreateOrUpdateInstanceStatsFrame(L()["SETTINGS_PORTALHUB_DUNGEON"], "party", nil, 5)
end)

ns.UITest("QOL-portalhub-esc-W01", "buttons", function()
    return L()["Open Portal Hub"]
end, {
    file = ESC_FILE,
    show = function(parent)
        return ns.PortalHubEsc:CreateOpenHubButton(parent, 0, 0, 40, false)
    end,
})

Button("QOL-portalhub-esc-W02", ESC_FILE, function()
    return L()["SETTINGS_PORTALHUB_UPDATE_DATA"]
end, { height = 24 })

ns.UITest("QOL-portalhub-esc-W03", "buttons", function()
    return L()["SETTINGS_PORTALHUB_HEARTHSTONE"]
end, {
    file = ESC_FILE,
    show = function(parent)
        return ns.PortalHubEsc:CreatePortalButton(parent, { type = "item", id = 6948 }, 0, 0, 40, false)
    end,
})

ns.UITest("QOL-portalhub-esc-K01", "controls", function()
    return L()["PORTAL_ESC_ICON_SIZE"]
end, {
    file = ESC_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            width = 120,
            minVal = 20,
            maxVal = 64,
            step = 2,
            currentVal = 40,
            fmt = L()["PORTAL_SIZE_FMT"],
            onChange = function() end,
        })
    end,
})

ns.UITest("QOL-portalhub-esc-K02", "controls", function()
    return L()["PORTAL_ESC_ICON_FONT_SIZE"]
end, {
    file = ESC_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            width = 120,
            minVal = 8,
            maxVal = 18,
            step = 1,
            currentVal = 12,
            fmt = "%d",
            onChange = function() end,
        })
    end,
})

local PREYBAR_FILE = "Modules/external/preybar/preybar-ui.lua"

local function PreyL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.preybar")
end

Row("QOL-preybar-ui-M01", PREYBAR_FILE, "main", function()
    return PreyL()["PREYBAR_TITLE"]
end, function()
    local M = ns.ModuleRegistry:GetById("preybar")
    if not M._frame then
        M:CreateFrame()
    end
    ns.UI.SelectFeature("preybar")
end)

ns.UITest("QOL-preybar-ui-W01", "buttons", function()
    return PreyL()["PREYBAR_AFFIX_TORMENT"]
end, {
    file = PREYBAR_FILE,
    show = function(parent)
        local icon = ns.ModuleRegistry:GetById("preybar"):CreateAffixIcon(parent, 1035037)
        icon._affixLabel = PreyL()["PREYBAR_AFFIX_TORMENT"]
        icon._affixSpellID = 1245570
        icon._stackText:SetText("3")
        icon._stackText:Show()
        return icon
    end,
})

ns.UITest("QOL-preybar-ui-K01", "controls", function()
    return string.format(PreyL()["PREYBAR_OPACITY_FMT"], 100)
end, {
    file = PREYBAR_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            width = 220,
            minVal = 10,
            maxVal = 100,
            step = 5,
            currentVal = 100,
            fmt = "%d%%",
            onChange = function() end,
        })
    end,
})

local COORDS_FILE = "Modules/external/coords/coords.lua"

local function CoordsL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.coords")
end

Row("QOL-coords-M01", COORDS_FILE, "main", function()
    return CoordsL()["COORDS_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("coords"):ShowReadout()
end)

local CONSUMABLES_FILE = "Modules/external/consumables/consumables.lua"

local function ConsumablesL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.consumables")
end

Row("QOL-consumables-M01", CONSUMABLES_FILE, "main", function()
    return ConsumablesL()["CONSUMABLES_TITLE"]
end, function()
    local mod = ns.ModuleRegistry:GetById("consumables")
    if mod then
        mod:RefreshButtons()
    end
end)

ns.UITest("QOL-consumables-W01", "buttons", function()
    return ConsumablesL()["CONSUMABLES_FOOD"]
end, {
    file = CONSUMABLES_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSkinnedIcon(parent, {
            size = OneWoW_GUI.Constants.GUI.SELECTABLE_CARD_ICON_SIZE,
            preset = "clean",
            iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
            quality = Enum.ItemQuality.Rare,
            showCount = true,
            count = 2,
            onClick = function() end,
        })
    end,
})

local FM_UI_FILE = "Modules/external/framemover/framemover-ui.lua"

local function FrameL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.framemover")
end

Row("QOL-framemover-ui-D01", FM_UI_FILE, "dialogs", function()
    return FrameL()["FRAMEMOVER_TOGGLE_MODIFY_HUD"]
end, function()
    ns.FrameMoverUI:ShowPreview()
end)

Button("QOL-framemover-ui-W01", FM_UI_FILE, function()
    return FrameL()["FRAMEMOVER_RESET_POSITIONS"]
end, { height = 22, minWidth = 120, paddingX = 16 })

Button("QOL-framemover-ui-W02", FM_UI_FILE, function()
    return FrameL()["FRAMEMOVER_RESET_SCALES"]
end, { height = 22, minWidth = 120, paddingX = 16 })

Button("QOL-framemover-ui-W03", FM_UI_FILE, function()
    return RESET
end, { height = 22, minWidth = 40, paddingX = 14 })

ns.UITest("QOL-framemover-ui-W04", "buttons", function()
    return RESET
end, {
    file = FM_UI_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = RESET,
            fontSize = 10,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-framemover-ui-K01", "controls", function()
    return FrameL()["SEARCH"]
end, {
    file = FM_UI_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 220,
            height = 24,
            placeholderText = FrameL()["SEARCH"],
        })
    end,
})

local function RegisterFrameToggle(frameName)
    ns.UITest("QOL-framemover-ui-K-" .. frameName, "controls", function()
        return ns.FrameMoverFrames:PrettyName(frameName)
    end, {
        file = FM_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
                onLabel = FrameL()["FEATURES_ON"],
                offLabel = FrameL()["FEATURES_OFF"],
                value = true,
                isEnabled = true,
                width = 50,
                onValueChange = function() end,
            })
        end,
    })
end

local seenFrameToggle = {}
for _, cat in ipairs(ns.FrameMoverFrames.CATEGORIES) do
    local frames = ns.FrameMoverFrames:GetFramesByCategory(cat.id)
    for i = 1, #frames do
        local frameName = frames[i].name
        if not seenFrameToggle[frameName] then
            seenFrameToggle[frameName] = true
            RegisterFrameToggle(frameName)
        end
    end
end

local WAYGUIDE_FILE = "Modules/external/wayguide/wayguide.lua"

local function WayguideL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.wayguide")
end

ns.UITest("QOL-wayguide-M01", "controls", function()
    return WayguideL()["WAYGUIDE_TITLE"]
end, {
    file = WAYGUIDE_FILE,
    show = function(parent)
        return ns.ModuleRegistry:GetById("wayguide"):CreateReadoutSample(parent)
    end,
})

local AO_FILE = "Modules/external/autoopen/autoopen.lua"

local function AutoOpenL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.autoopen")
end

Row("QOL-autoopen-M01", AO_FILE, "main", function()
    return AutoOpenL()["BLACKLIST"]
end, function()
    ns.UI.SelectFeature("autoopen")
end)

ns.UITest("QOL-autoopen-K01", "controls", function()
    return AutoOpenL()["ITEM_ID"]
end, {
    file = AO_FILE,
    show = function(parent)
        local gui = OneWoW_GUI.Constants.GUI
        local box = OneWoW_GUI:CreateEditBox(parent, {
            width = gui.VALUE_ADD_INPUT_WIDTH,
            height = gui.VALUE_ADD_ROW_HEIGHT,
            maxLetters = 10,
        })
        box:SetNumeric(true)
        box:SetText("")
        OneWoW_GUI:BindThemeColor(box, "bg", "BG_SECONDARY")
        OneWoW_GUI:BindThemeColor(box, "text", "TEXT_PRIMARY")
        return box
    end,
})

local FISHING_FILE = "Modules/external/fishing/fishing.lua"

local function FishingL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.fishing")
end

ns.UITest("QOL-fishing-W01", "buttons", function()
    return FishingL()["FISHING_CAST"]
end, {
    file = FISHING_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSkinnedIcon(parent, {
            size = OneWoW_GUI.Constants.GUI.SELECTABLE_CARD_ICON_SIZE,
            preset = "clean",
            iconTexture = "Interface\\Icons\\INV_Misc_QuestionMark",
            onClick = function() end,
        })
    end,
})

local GEM_FILE = "Modules/external/gemhelper/gemhelper.lua"

local function GemL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.gemhelper")
end

Row("QOL-gemhelper-M01", GEM_FILE, "main", function()
    return GemL()["GEMHELPER_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("gemhelper"):OpenPanel()
end)

ns.UITest("QOL-gemhelper-W01", "buttons", function()
    return GemL()["GEMHELPER_TITLE"]
end, {
    file = GEM_FILE,
    show = function(parent)
        return ns.ModuleRegistry:GetById("gemhelper"):CreateSampleRow(parent)
    end,
})

local PLAYMOUNTS_FILE = "Modules/external/playmounts/playmounts.lua"

local function PlayMountsL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.playmounts")
end

Row("QOL-playmounts-M01", PLAYMOUNTS_FILE, "main", function()
    return PlayMountsL()["PLAYMOUNTS_TITLE"]
end, function()
    ns.UI.SelectFeature("playmounts")
end)

ns.UITest("QOL-playmounts-W01", "buttons", function()
    return PlayMountsL()["PLAYMOUNTS_TOOLTIP_VIEW_BTN"]
end, {
    file = PLAYMOUNTS_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateTextLink(parent, {
            text = PlayMountsL()["PLAYMOUNTS_TOOLTIP_VIEW_BTN"],
            fontSize = 11,
            nav = true,
            onClick = function() end,
        })
    end,
})

ns.UITest("QOL-playmounts-K01", "controls", function()
    return DISPLAY_MODE
end, {
    file = PLAYMOUNTS_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateDropdown(parent, {
            width = 160,
            height = 26,
            text = PlayMountsL()["PLAYMOUNTS_MODE_ALL"],
        })
    end,
})

local QUESTPLATES_FILE = "Modules/external/questplates/questplates.lua"

ns.UITest("QOL-questplates-M01", "main", function()
    return "2/5"
end, {
    file = QUESTPLATES_FILE,
    show = function(parent)
        local widget = OneWoW_GUI:CreateLayoutFrame(parent, {
            width = 16,
            height = 16,
        })
        local icon = widget:CreateTexture(nil, "OVERLAY")
        icon:SetAtlas("ui-questtracker-objective-nub", false)
        icon:SetSize(16, 16)
        icon:SetPoint("CENTER")
        local text = OneWoW_GUI:CreateFS(widget, 12, "OVERLAY")
        OneWoW_GUI:BindThemeColor(text, "text", "TEXT_PRIMARY")
        text:SetJustifyH("LEFT")
        text:SetPoint("LEFT", icon, "RIGHT", 4, 0)
        text:SetText("2/5")
        local textW = text:GetStringWidth() or 1
        if textW < 1 then
            textW = 1
        end
        widget:SetWidth(16 + 4 + textW)
        return widget
    end,
})

local TOAST_LOOT_FILE = "Features/toast-loot.lua"

ns.UITest("QOL-toast-loot-M01", "main", function()
    return L()["TOAST_DETECTIONTYPES_TITLE"]
end, {
    file = TOAST_LOOT_FILE,
    show = function()
        ns.ToastLoot.ShowPreview()
    end,
    open = function()
        ns.ToastLoot.ShowPreview()
    end,
})

local AD_FILE = "Modules/external/autodelete/logic.lua"

local function AutoDeleteL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.autodelete")
end

ns.UITest("QOL-autodelete-K01", "controls", function()
    return AutoDeleteL()["AUTODELETE_TOGGLE_LINK"]
end, {
    file = AD_FILE,
    show = function(parent)
        return ns.ModuleRegistry:GetById("autodelete"):CreateLinkSample(parent)
    end,
})

local BAGBAR_UI_FILE = "Modules/external/bagbar/bagbar-ui.lua"

local function BagbarSlider(id, label, minVal, maxVal, step, currentVal)
    ns.UITest(id, "controls", label, {
        file = BAGBAR_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = 170,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = "%d",
                onChange = function() end,
            })
        end,
    })
end

local function BagbarAddRow(id, label, rowLabel, kind, dropText, chipWidth, cursorTypes)
    ns.UITest(id, "controls", label, {
        file = BAGBAR_UI_FILE,
        show = function(parent)
            local input = { kind = kind }
            if kind == "text" then
                input.width = 120
                input.maxLetters = 64
            end
            local drop = {
                mode = "chip",
                text = dropText(),
            }
            if chipWidth then
                drop.width = chipWidth
            end
            if cursorTypes then
                drop.cursorTypes = cursorTypes
            end
            local row = OneWoW_GUI:CreateValueAddRow(parent, {
                label = rowLabel(),
                addText = ADD,
                input = input,
                drop = drop,
                onAdd = function() end,
            })
            row.frame:SetWidth(460)
            return row.frame
        end,
    })
end

local function BagbarList(id, label, emptyText, sortKey, sampleLabel)
    ns.UITest(id, "controls", label, {
        file = BAGBAR_UI_FILE,
        show = function(parent)
            local list = OneWoW_GUI:CreateEntryList(parent, {
                grow = true,
                emptyText = emptyText(),
                sortKey = sortKey,
                getEntries = function()
                    return {
                        {
                            id = 1,
                            label = sampleLabel(),
                            icon = "Interface\\Icons\\INV_Misc_QuestionMark",
                        },
                    }
                end,
                onRemove = function() end,
            })
            list.frame:SetWidth(460)
            return list.frame
        end,
    })
end

Row("QOL-bagbar-ui-M01", BAGBAR_UI_FILE, "main", function()
    return BagL()["BAGBAR_TITLE"]
end, function()
    ns.UI.SelectFeature("bagbar")
end)

Button("QOL-bagbar-ui-W01", BAGBAR_UI_FILE, function()
    return BagL()["SHOW_BAR"]
end, { height = 26 })

Button("QOL-bagbar-ui-W02", BAGBAR_UI_FILE, function()
    return BagL()["BAGBAR_LOCK_POSITION"]
end, {
    text = function()
        return BagL()["BAGBAR_LOCK_POSITION"] .. BagL()["BAGBAR_LOCK_OFF"]
    end,
    height = 26,
})

ns.UITest("QOL-bagbar-ui-W03", "buttons", function()
    return BagL()["BAGBAR_SEARCH_HELP_TITLE"]
end, {
    file = BAGBAR_UI_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateKeywordHelpButton(parent, {
            tooltipTitle = BagL()["BAGBAR_SEARCH_HELP_TITLE"],
            tooltipDesc = BagL()["BAGBAR_SEARCH_HELP_DESC"],
        })
    end,
})

Check("QOL-bagbar-ui-K01", BAGBAR_UI_FILE, function()
    return BagL()["HIDE_ANCHOR_SHOW_ON_HOVER"]
end)

Dropdown("QOL-bagbar-ui-K02", BAGBAR_UI_FILE, function()
    return BagL()["GROW_DIRECTION"]
end, {
    text = function()
        return BagL()["BAGBAR_GROW_RIGHT"]
    end,
    width = 120,
    height = 26,
})

BagbarSlider("QOL-bagbar-ui-K03", function()
    return BagL()["BAGBAR_MAX_BUTTONS"]
end, 1, 24, 1, 12)
BagbarSlider("QOL-bagbar-ui-K04", function()
    return BagL()["BAGBAR_COLUMNS"]
end, 1, 24, 1, 12)
BagbarSlider("QOL-bagbar-ui-K05", function()
    return BagL()["BUTTON_SIZE"]
end, 24, 48, 2, 36)
BagbarSlider("QOL-bagbar-ui-K06", function()
    return BagL()["ICON_SPACING"]
end, 0, 12, 1, 4)

ns.UITest("QOL-bagbar-ui-K07", "controls", function()
    return BagL()["BAGBAR_EXPRESSION_FILTER_HEADER"]
end, {
    file = BAGBAR_UI_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateEditBox(parent, {
            width = 260,
            height = 24,
            placeholderText = BagL()["BAGBAR_EXPRESSION_FILTER_PLACEHOLDER"],
        })
    end,
})

BagbarAddRow("QOL-bagbar-ui-K08", function()
    return BagL()["BAGBAR_MANUAL_ITEMS_HEADER"]
end, function()
    return BagL()["ITEM_ID"]
end, "itemId", function()
    return BagL()["DRAG_ITEM_HERE"]
end)

BagbarList("QOL-bagbar-ui-K09", function()
    return BagL()["NO_ITEMS"]
end, function()
    return BagL()["NO_ITEMS"]
end, "bagbar:manual", function()
    return BagL()["ITEM"]
end)

BagbarAddRow("QOL-bagbar-ui-K10", function()
    return BagL()["BAGBAR_MACROS_HEADER"]
end, function()
    return BagL()["BAGBAR_MACRO_NAME_LABEL"]
end, "text", function()
    return BagL()["BAGBAR_DRAG_MACRO_HERE"]
end, 120, { "macro" })

BagbarList("QOL-bagbar-ui-K11", function()
    return BagL()["NO_MACROS"]
end, function()
    return BagL()["NO_MACROS"]
end, nil, function()
    return BagL()["BAGBAR_MACRO_NAME_LABEL"]
end)

BagbarAddRow("QOL-bagbar-ui-K12", function()
    return BagL()["BLACKLIST"]
end, function()
    return BagL()["ITEM_ID"]
end, "itemId", function()
    return BagL()["DRAG_ITEM_HERE"]
end)

BagbarList("QOL-bagbar-ui-K13", function()
    return BagL()["BLACKLIST"]
end, function()
    return BagL()["NO_ITEMS"]
end, "bagbar:blacklist", function()
    return BagL()["ITEM"]
end)

local CO_CORE_FILE = "Modules/external/craftingorders/craftingorders.lua"

Row("QOL-craftingorders-F01", CO_CORE_FILE, "confirmations", function()
    return CraftL()["CRAFTORDERS_INCOMPATIBLE_TITLE"]
end, function()
    local L = CraftL()
    OneWoW_GUI:ShowPreviewConfirm({
        addonTitle = L["CRAFTORDERS_TITLE"],
        title = L["CRAFTORDERS_INCOMPATIBLE_TITLE"],
        message = L["CRAFTORDERS_INCOMPATIBLE_BODY"]:format("PatronOffers, PublicOrdersReagentsColumn"),
        width = 480,
        showBrand = true,
        buttons = {
            { text = CLOSE },
        },
    })
end)

Button("QOL-craftingorders-W01", CO_CORE_FILE, function()
    return CLOSE
end, { height = 28, minWidth = 80 })

local SHOP_FILE = "Modules/external/craftingorders/shopping.lua"

Button("QOL-craftingorders-shop-W01", SHOP_FILE, function()
    return CraftL()["CRAFTORDERS_ADD_ACTIVE"]:format(NAME)
end, { height = 22 })
Button("QOL-craftingorders-shop-W02", SHOP_FILE, function()
    return CraftL()["CRAFTORDERS_MAKE_LIST"]
end, { height = 22 })

local ESCPANEL_FILE = "Modules/external/escpanel/escpanel.lua"

local function EscModuleL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.escpanel")
end

ns.UITest("QOL-escpanel-M01", "main", function()
    return EscModuleL()["ESCPANEL_TITLE"]
end, {
    file = ESCPANEL_FILE,
    open = function()
        ns.UI.SelectFeature("escpanel")
    end,
    show = function(parent)
        local host = OneWoW_GUI:CreateLayoutFrame(parent, {
            width = 420,
            height = 40,
        })
        ns.ModuleRegistry:GetById("escpanel"):CreateCustomDetail(host, 0)
        local h = host:GetHeight() or 0
        if h < 1 then
            h = 40
        end
        host:SetHeight(h)
        return host
    end,
})

Check("QOL-escpanel-K01", ESCPANEL_FILE, function()
    return EscModuleL()["ESCPANEL_GOLD_ONLY"]
end, { checked = false })

ns.UITest("QOL-escpanel-K02", "controls", function()
    return EscModuleL()["ESCPANEL_ICON_SIZE_LABEL"]
end, {
    file = ESCPANEL_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            width = 220,
            minVal = 20,
            maxVal = 64,
            step = 2,
            currentVal = 40,
            fmt = EscModuleL()["ESCPANEL_ICON_SIZE_FMT"],
            onChange = function() end,
        })
    end,
})

Dropdown("QOL-escpanel-K03", ESCPANEL_FILE, function()
    return EscModuleL()["ESCPANEL_PANELS_SIDE_LABEL"]
end, {
    text = function()
        return EscModuleL()["ESCPANEL_SIDE_LEFT"]
    end,
    width = 220,
})

Dropdown("QOL-escpanel-K04", ESCPANEL_FILE, function()
    return EscModuleL()["ESCPANEL_PORTALS_SIDE_LABEL"]
end, {
    text = function()
        return EscModuleL()["ESCPANEL_SIDE_RIGHT"]
    end,
    width = 220,
})

local MMSKIN_UI_FILE = "Modules/external/map_mini_tools/map_mini_tools-ui.lua"

local function MiniSlider(id, label, minVal, maxVal, step, currentVal, fmt, width)
    ns.UITest(id, "controls", label, {
        file = MMSKIN_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateSlider(parent, {
                width = width or 240,
                minVal = minVal,
                maxVal = maxVal,
                step = step,
                currentVal = currentVal,
                fmt = fmt,
                onChange = function() end,
            })
        end,
    })
end

local function MiniSwatch(id, label)
    ns.UITest(id, "controls", label, {
        file = MMSKIN_UI_FILE,
        show = function(parent)
            return OneWoW_GUI:CreateColorSwatch(parent, {
                size = 22,
                hasOpacity = true,
                getColor = function()
                    return 1, 1, 1
                end,
                onColorChanged = function() end,
                getOpacity = function()
                    return 1
                end,
                onOpacityChanged = function() end,
            })
        end,
    })
end

ns.UITest("QOL-mapminitools-ui-M01", "main", function()
    return MiniL()["MMSKIN_TITLE"]
end, {
    file = MMSKIN_UI_FILE,
    open = function()
        ns.UI.SelectFeature("map_mini_tools")
    end,
    show = function(parent)
        local host = OneWoW_GUI:CreateLayoutFrame(parent, {
            width = 420,
            height = 40,
        })
        MiniMod():CreateCustomDetail(host, 0)
        local h = host:GetHeight() or 0
        if h < 1 then
            h = 40
        end
        host:SetHeight(h)
        return host
    end,
})

Button("QOL-mapminitools-ui-W01", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_DEBUG_SHOW"]
end, { height = 24 })
Button("QOL-mapminitools-ui-W02", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_DEBUG_HIDE"]
end, { height = 24 })
Button("QOL-mapminitools-ui-W03", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_DEBUG_RESET"]
end, { height = 24 })

MiniSlider("QOL-mapminitools-ui-K01", function()
    return MiniL()["MMSKIN_SCALE_LABEL"]
end, 0.5, 2.0, 0.1, 1.0, "%.1f", 260)
MiniSlider("QOL-mapminitools-ui-K02", function()
    return MiniL()["MMSKIN_OPACITY"]
end, 10, 100, 5, 100, "%d%%", 260)
MiniSlider("QOL-mapminitools-ui-K03", function()
    return MiniL()["MMSKIN_BORDER_SIZE"]
end, 1, 15, 1, 2, "%d", 260)
Check("QOL-mapminitools-ui-K04", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_USE_THEME_COLOR"]
end)
MiniSlider("QOL-mapminitools-ui-K05", function()
    return MiniL()["MMSKIN_BORDER_RED"]
end, 0, 255, 1, 0, "%d", 260)
MiniSlider("QOL-mapminitools-ui-K06", function()
    return MiniL()["MMSKIN_BORDER_GREEN"]
end, 0, 255, 1, 0, "%d", 260)
MiniSlider("QOL-mapminitools-ui-K07", function()
    return MiniL()["MMSKIN_BORDER_BLUE"]
end, 0, 255, 1, 0, "%d", 260)
Check("QOL-mapminitools-ui-K08", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_CLOCK_INSIDE"]
end)
Check("QOL-mapminitools-ui-K09", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_CLOCK_DRAG"]
end)
Check("QOL-mapminitools-ui-K10", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_CLOCK_ANCHOR_MM"]
end)
Check("QOL-mapminitools-ui-K11", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_TEXT"]
end)
Check("QOL-mapminitools-ui-K12", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_SUBZONE"]
end)
Dropdown("QOL-mapminitools-ui-K13", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_FONT_LABEL"]
end, {
    text = function()
        return MiniL()["MMSKIN_FONT_GLOBAL"]
    end,
    width = 200,
})
MiniSlider("QOL-mapminitools-ui-K14", function()
    return FONT_SIZE
end, 8, 24, 1, 12, "%d", 240)
Dropdown("QOL-mapminitools-ui-K15", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_ALIGN_LABEL"]
end, {
    text = function()
        return MiniL()["MMSKIN_ALIGN_CENTER"]
    end,
    width = 200,
})
Check("QOL-mapminitools-ui-K16", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_ZONE_BG"]
end)
MiniSwatch("QOL-mapminitools-ui-K17", function()
    return MiniL()["MMSKIN_ZONE_BG"]
end)
Check("QOL-mapminitools-ui-K18", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLOCK"]
end)
Dropdown("QOL-mapminitools-ui-K19", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLOCK_FONT_LABEL"]
end, {
    text = function()
        return MiniL()["MMSKIN_FONT_GLOBAL"]
    end,
    width = 200,
})
MiniSlider("QOL-mapminitools-ui-K20", function()
    return FONT_SIZE
end, 8, 24, 1, 12, "%d", 240)
Check("QOL-mapminitools-ui-K21", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLASS_CLOCK_COLOR"]
end)
Dropdown("QOL-mapminitools-ui-K22", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLOCK_ALIGN_LABEL"]
end, {
    text = function()
        return MiniL()["MMSKIN_ALIGN_CENTER"]
    end,
    width = 200,
})
Check("QOL-mapminitools-ui-K23", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLOCK_BG"]
end)
MiniSwatch("QOL-mapminitools-ui-K24", function()
    return MiniL()["MMSKIN_CLOCK_BG"]
end)
Check("QOL-mapminitools-ui-K25", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_AUTO_ZOOM"]
end)
MiniSlider("QOL-mapminitools-ui-K26", function()
    return MiniL()["MMSKIN_AUTO_ZOOM_DELAY"]
end, 3, 30, 1, 10, "%d", 240)
Check("QOL-mapminitools-ui-K27", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_SHOW_ZOOM_BTNS"]
end)
Check("QOL-mapminitools-ui-K28", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_SHOW_COMPARTMENT"]
end)
Check("QOL-mapminitools-ui-K29", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_UNCLAMP"]
end)
Check("QOL-mapminitools-ui-K30", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_HIDE_WM_BTN"]
end)
Check("QOL-mapminitools-ui-K31", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_COMBAT_FADE"]
end)
MiniSlider("QOL-mapminitools-ui-K32", function()
    return MiniL()["MMSKIN_COMBAT_ALPHA"]
end, 10, 90, 5, 50, "%d%%", 240)
Check("QOL-mapminitools-ui-K33", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLICK_ACTIONS"]
end)
Dropdown("QOL-mapminitools-ui-K34", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLICK_RIGHT"]
end, {
    text = function()
        return MiniL()["MMSKIN_ACTION_NONE"]
    end,
    width = 140,
})
Dropdown("QOL-mapminitools-ui-K35", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLICK_MIDDLE"]
end, {
    text = function()
        return MiniL()["MMSKIN_ACTION_NONE"]
    end,
    width = 140,
})
Dropdown("QOL-mapminitools-ui-K36", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLICK_BTN4"]
end, {
    text = function()
        return MiniL()["MMSKIN_ACTION_NONE"]
    end,
    width = 140,
})
Dropdown("QOL-mapminitools-ui-K37", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_CLICK_BTN5"]
end, {
    text = function()
        return MiniL()["MMSKIN_ACTION_NONE"]
    end,
    width = 140,
})
Check("QOL-mapminitools-ui-K38", MMSKIN_UI_FILE, function()
    return MiniL()["MMSKIN_PLUMBER_HIDE_BLIZZARD"]
end)

local COPY_FILE = "Modules/external/copytext/copytext.lua"

local function CopyL()
    return OneWoW.Locale:GetTable("OneWoW_QoL.copytext")
end

Row("QOL-copytext-D01", COPY_FILE, "dialogs", function()
    return CopyL()["COPYTEXT_CHAT_TITLE"]
end, function()
    ns.ModuleRegistry:GetById("copytext"):ShowCopyDialog(
        CopyL()["COPYTEXT_CHAT_TITLE"],
        CopyL()["COPYTEXT_TOGGLE_CHAT_DESC"]
    )
end)

ns.UITest("QOL-copytext-W01", "buttons", function()
    return CopyL()["COPYTEXT_TOGGLE_CHAT"]
end, {
    file = COPY_FILE,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = "Interface\\ChatFrame\\UI-ChatConversationIcon",
            size = OneWoW_GUI.Constants.GUI.ICON_BUTTON_SIZE,
            onClick = function() end,
        })
    end,
})
