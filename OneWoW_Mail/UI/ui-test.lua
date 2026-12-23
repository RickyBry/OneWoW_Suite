local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local L = ns.L
local GUI = ns.Constants.GUI
local Register = OneWoW_GUI:DefineUITest("mail", 6, function() return L["ADDON_TITLE"] end)
local SHELL = "UI/Shell.lua"
local INBOX_FILE = "UI/Inbox.lua"
local COMPOSE = "UI/Compose.lua"
local SHIPMENTS = "UI/Shipments.lua"
local QUICK = "UI/QuickShipment.lua"
local ITEMS_FILE = "UI/ShipmentItems.lua"
local ADDRESS = "UI/AddressSuggest.lua"
local ACTIVITY = "UI/Activity.lua"

local function Tab(id, file, label)
    Register("MAIL-" .. id, "main", label, {
        file = file,
        open = function()
            ns.Shell:Show()
            ns.Shell.SelectTab(id)
        end,
    })
    local spec = OneWoW_GUI:UITestButtonSpec(label, { height = GUI.TAB_BUTTON_HEIGHT, toggleable = true })
    spec.file = SHELL
    Register("MAIL-tab-" .. id, "buttons", label, spec)
end

Tab("inbox", INBOX_FILE, function() return INBOX end)
Tab("compose", COMPOSE, function() return L["TAB_COMPOSE"] end)
Tab("shipments", SHIPMENTS, function() return L["TAB_SHIPMENTS"] end)
Tab("activity", ACTIVITY, function() return L["TAB_ACTIVITY"] end)

Register("MAIL-settings", "main", function() return SETTINGS end, {
    file = SHELL,
    open = function()
        ns.Shell:Show()
        local shell = ns.Shell:Ensure()
        if shell:IsShown() and not shell.settingsPopover:IsShown() then
            shell.settingsBtn:Click()
        end
    end,
})
Register("MAIL-gear", "buttons", function() return SETTINGS end, {
    file = SHELL,
    show = function(parent)
        return ns.Shell:CreateSettingsButton(parent)
    end,
})
Register("MAIL-browse", "controls", function() return L["TT_ADDRESS_BROWSE"] end, {
    file = ADDRESS,
    show = function(parent) return ns.AddressSuggest:CreateBrowseButton(parent, GUI.BUTTON_HEIGHT) end,
})
Register("MAIL-attachment", "controls", function() return ATTACHMENT_TEXT end, {
    file = COMPOSE,
    show = function(parent)
        local slot = OneWoW_GUI:CreateSkinnedIcon(parent, { preset = "clean", size = 37, showCount = true })
        slot._skinnedIcon:Hide()
        return slot
    end,
})
Register("MAIL-recipient", "confirmations", function() return L["SAFE_MODE"] end, {
    file = ADDRESS,
    open = function()
        OneWoW_GUI:ShowPreviewConfirm({
            title = L["SAFE_MODE"],
            message = string.format(L["CONFIRM_RECIPIENT"], UnitName("player")),
            buttons = { { text = CANCEL }, { text = SEND_LABEL } },
        })
    end,
})
Register("MAIL-shipment-create", "dialogs", function() return L["SHIPMENT_CREATE_ENTER"] end, {
    file = SHIPMENTS, open = function() ns.ShipmentsUI:ShowNameDialog(false, true) end,
})
Register("MAIL-shipment-rename", "dialogs", function() return L["SHIPMENT_RENAME_ENTER"] end, {
    file = SHIPMENTS, open = function() ns.ShipmentsUI:ShowNameDialog(true, true) end,
})
Register("MAIL-shipment-delete", "confirmations", function() return L["TAB_SHIPMENTS"] .. " - " .. DELETE end, {
    file = SHIPMENTS, open = function() ns.ShipmentsUI:ShowDeleteDialog(true) end,
})
Register("MAIL-quick", "dialogs", function() return L["SHIPMENT_QUICK"] end, {
    file = QUICK, open = function() ns.QuickShipment:Open() end,
})
Register("MAIL-quick-edit-dialog", "dialogs", function() return L["FARM_MAIL_EDIT"] end, {
    file = QUICK,
    open = function()
        ns.QuickShipment:Open(nil, nil, nil, {
            sender = OneWoW_GUI:GetCharacterKey(), restock = true, repeatUntilStopped = true,
            quick = true, mode = "auto_preview", matchMode = "specific",
            items = { { itemID = 2589, quantity = 20, sent = 5 }, { itemID = 2592, quantity = 10, sent = 0 } },
        })
    end,
})
Register("MAIL-close-pending", "confirmations", function() return L["CLOSE_PENDING_TITLE"] end, {
    file = "Engine/AutoRun.lua",
    open = function()
        OneWoW_GUI:ShowPreviewConfirm({
            title = L["CLOSE_PENDING_TITLE"], message = L["CLOSE_PENDING_BODY"],
            buttons = {
                { text = L["CLOSE_PENDING_BACK"] }, { text = L["CLOSE_PENDING_EXIT"] }, { text = L["BTN_PROCESS"] },
            },
        })
    end,
})
Register("MAIL-switch-pending", "confirmations", function() return L["CLOSE_PENDING_TITLE"] end, {
    file = SHELL,
    open = function()
        OneWoW_GUI:ShowPreviewConfirm({
            title = L["CLOSE_PENDING_TITLE"],
            message = L["SWITCH_PENDING_BODY"],
            buttons = { { text = L["CLOSE_PENDING_BACK"] }, { text = SWITCH } },
        })
    end,
})
Register("MAIL-ack", "controls", function() return L["SETTINGS_SEND_ACK_TIMEOUT"] end, {
    file = SHELL,
    show = function(parent)
        return OneWoW_GUI:CreateSlider(parent, {
            minVal = ns.Constants.SEND_ACK_TIMEOUT_MIN,
            maxVal = ns.Constants.SEND_ACK_TIMEOUT_MAX,
            step = 1,
            currentVal = ns.Constants.SEND_ACK_TIMEOUT_DEFAULT,
            getLabel = function(pos) return string.format("%ds", pos) end,
        })
    end,
})

local function Button(id, file, label, options)
    local spec = OneWoW_GUI:UITestButtonSpec(label, options or { height = GUI.BUTTON_HEIGHT })
    spec.file = file
    Register("MAIL-" .. id, "buttons", label, spec)
end

Button("one-ui", SHELL, function() return L["USE_ONEUI"] end, { height = 22, minWidth = 48, paddingX = 16 })
Button("all", INBOX_FILE, function() return ALL end)
Button("gold", INBOX_FILE, function() return L["FILTER_GOLD"] end)
Button("items", INBOX_FILE, function() return L["FILTER_ITEMS"] end)
Button("selected", INBOX_FILE, function() return L["FILTER_SELECTED"] end)
Button("return", INBOX_FILE, function() return L["BTN_RETURN"] end)
Button("delete", INBOX_FILE, function() return DELETE end, { height = GUI.BUTTON_HEIGHT, danger = true })
Button("cancel", INBOX_FILE, function() return CANCEL end)
Button("send", COMPOSE, function()
    return SEND_LABEL .. " (" .. SEND_MAIL_COST .. " " .. OneWoW.Format.FormatGold(30) .. ")"
end, { height = 28 })
Button("clear", COMPOSE, function() return CLEAR_ALL end, { height = 28 })
Button("money", COMPOSE, function() return SEND_MONEY end, { height = 22, toggleable = true })
Button("cod", COMPOSE, function() return COD end, { height = 22, toggleable = true })
Register("MAIL-new-quick", "buttons", function() return L["SHIPMENT_QUICK"] end, {
    file = SHIPMENTS, show = function(parent) return ns.ShipmentsUI:CreateNewButton(parent, true) end,
})
Register("MAIL-new-advanced", "buttons", function() return L["SHIPMENT_ADVANCED"] end, {
    file = SHIPMENTS, show = function(parent) return ns.ShipmentsUI:CreateNewButton(parent, false) end,
})
Button("rename-shipment", SHIPMENTS, function() return L["RENAME"] end, { height = GUI.BUTTON_HEIGHT, paddingX = 16 })
Register("MAIL-delete-shipment", "buttons", function() return DELETE end, {
    file = SHIPMENTS,
    show = function(parent)
        return OneWoW_GUI:CreateIconButton(parent, {
            iconTexture = OneWoW_GUI.Constants.MEDIA_BASE .. "Icons\\_1wUsed\\trash.png",
            tint = true, size = 18, tooltipTitle = DELETE,
        })
    end,
})
Button("preview-shipment", SHIPMENTS, function() return PREVIEW end, { height = 26 })
Button("send-shipment", SHIPMENTS, function() return L["BTN_SEND_SHIPMENT"] end, { height = 26 })
Button("shipment-designer", SHIPMENTS, function() return L["ICON_DESIGNER"] end)
Button("quick-edit", SHIPMENTS, function() return EDIT end)
Button("quick-convert", SHIPMENTS, function() return L["SHIPMENT_CONVERT"] end)
Button("quick-save", QUICK, function() return SAVE end, { height = 28, minWidth = 80 })
Button("quick-cancel", QUICK, function() return CANCEL end, { height = 28, minWidth = 80 })
Button("shipment-add-item", ITEMS_FILE, function() return ADD end)
Button("shipment-remove-item", ITEMS_FILE, function() return REMOVE end, { height = GUI.BUTTON_HEIGHT, danger = true })

local function Check(id, file, label)
    local spec = OneWoW_GUI:UITestCheckSpec(label)
    spec.file = file
    Register("MAIL-" .. id, "controls", label, spec)
end

Check("wow-ui", SHELL, function() return L["SETTINGS_USE_WOWUI"] end)
Check("auto-gold", SHELL, function() return L["FILTER_GOLD"] end)
Check("auto-items", SHELL, function() return L["FILTER_ITEMS"] end)
local function ExpiryLabel() return L["SORT_BY_EXPIRY"] end
Register("MAIL-expiry", "controls", ExpiryLabel, {
    file = INBOX_FILE,
    show = function(parent)
        local hubL = OneWoW.Locale:GetTable("OneWoW")
        return OneWoW_GUI:CreateOnOffToggleButtons(parent, {
            onLabel = hubL["GUI_TOGGLE_ON"],
            offLabel = hubL["GUI_TOGGLE_OFF"],
            value = true,
            isEnabled = true,
            onValueChange = function() end,
        })
    end,
})
Check("safe-mode", COMPOSE, function() return L["SAFE_MODE"] end)
Check("quick-restock", QUICK, function() return L["FARM_MAIL_RESTOCK"] end)
Check("quick-review", QUICK, function() return L["SHIPMENT_REVIEW"] end)
local function QuickRecipient() return L["FARM_MAIL_PICK"] end
local quickRecipient = OneWoW_GUI:UITestDropdownSpec(QuickRecipient)
quickRecipient.file = QUICK
Register("MAIL-quick-recipient", "controls", QuickRecipient, quickRecipient)
local function QuickMode() return L["SHIPMENT_FREQUENCY"] end
local quickMode = OneWoW_GUI:UITestDropdownSpec(QuickMode, { text = function() return L["FARM_MAIL_FILLED"] end })
quickMode.file = QUICK
Register("MAIL-quick-mode", "controls", QuickMode, quickMode)
Register("MAIL-shipment-item-id", "controls", function() return L["ITEM_ID"] end, {
    file = ITEMS_FILE,
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, { width = 120, showClear = false })
        box:SetText("2589")
        return box
    end,
})
Register("MAIL-shipment-quantity", "controls", function() return AMOUNT_TO_SEND end, {
    file = ITEMS_FILE,
    show = function(parent)
        local box = OneWoW_GUI:CreateEditBox(parent, { width = 120, showClear = false })
        box:SetNumeric(true)
        box:SetText("20")
        return box
    end,
})

local function ShipmentDropdown(id, labelKey, valueKey)
    local function Label() return L[labelKey] end
    local spec = OneWoW_GUI:UITestDropdownSpec(Label, {
        text = function() return L[valueKey] end, height = GUI.BUTTON_HEIGHT,
    })
    spec.file = SHIPMENTS
    Register("MAIL-shipment-" .. id, "controls", Label, spec)
end
ShipmentDropdown("mode", "SHIPMENT_MODE", "MODE_MANUAL")
ShipmentDropdown("frequency", "SHIPMENT_FREQUENCY", "FREQ_SESSION")
ShipmentDropdown("cross-realm", "CROSS_REALM", "CROSS_REALM_SEND")
ShipmentDropdown("distribution", "ROLE_DISTRIBUTE", "ROLE_DIST_FILL")
Check("shipment-character", SHIPMENTS, function() return CHARACTER end)
Check("shipment-role", SHIPMENTS, function() return ROLE end)
Check("shipment-items", SHIPMENTS, function() return L["KIND_ITEMS"] end)
Check("shipment-gold", SHIPMENTS, function() return L["KIND_GOLD"] end)
Check("shipment-specific", SHIPMENTS, function() return L["SHIPMENT_SPECIFIC"] end)
Check("shipment-search", SHIPMENTS, function() return L["SHIPMENT_SEARCH"] end)
Check("shipment-filled", SHIPMENTS, function() return L["FARM_MAIL_FILLED"] end)
Check("shipment-cap", SHIPMENTS, function() return L["SHIPMENT_MAX"] end)
Check("shipment-restock", SHIPMENTS, function() return L["SHIPMENT_RESTOCK"] end)
Check("shipment-gold-cap", SHIPMENTS, function() return L["SHIPMENT_GOLD_MAX"] end)
Check("shipment-gold-restock", SHIPMENTS, function() return L["SHIPMENT_GOLD_RESTOCK"] end)

local function CollectByLabel() return L["COLLECT_BY"] end
local collectBy = OneWoW_GUI:UITestDropdownSpec(CollectByLabel, { height = GUI.BUTTON_HEIGHT })
collectBy.file = INBOX_FILE
Register("MAIL-collect-by", "controls", CollectByLabel, collectBy)
