local ADDON_NAME, ns = ...

OneWoW.Locale:Register(ADDON_NAME, "enUS", {

    ["CTX_OPEN_DD"] = "Open Direct Deposit",
    ["ADDON_TITLE"] = "Direct Deposit",
    ["ADDON_SUBTITLE"] = "Automatic Warband Bank Gold Management",


    ["TAB_GOLD"] = "Gold",

    ["DIRECT_DEPOSIT_TITLE"] = "Direct Deposit",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "Automatically manage gold between your character and Warband Bank. Set a target amount to keep on your character, and the system will deposit excess gold or withdraw when you're short. Perfect for managing gold across multiple characters.",
    ["DIRECT_DEPOSIT_ENABLE"] = "Enable Direct Deposit for all characters",
    ["GOLD_MANAGEMENT"] = "Gold management",
    ["GOLD_TRANSFERS"] = "Automatic transfers",
    ["GOLD_ON_OPEN"] = "When you open the bank",
    ["GOLD_OFF"] = "Direct Deposit is off. Gold and listed items will not move automatically.",
    ["GOLD_NO_DIRECTION"] = "No gold will move. Choose deposit, withdrawal, or both.",
    ["GOLD_ZERO_WITHDRAW"] = "A target of 0 never triggers a withdrawal. Enter a higher amount to withdraw gold.",
    ["GOLD_DEPOSIT_ONLY"] = "Deposit gold above %s. Never withdraw.",
    ["GOLD_WITHDRAW_ONLY"] = "Withdraw available gold to reach %s. Never deposit.",
    ["GOLD_BOTH"] = "Keep %s on this character. Deposit any excess or withdraw what's needed if funds are available.",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "Automatically deposit or withdraw gold from your Warband Bank to maintain a target amount on your character when you open the bank.",

    ["ACCOUNT_SETTINGS"] = "Account-Wide Settings",
    ["ACCOUNT_SETTINGS_DESC"] = "These settings apply to all characters on your account.",

    ["CHARACTER_SETTINGS"] = "Character-Specific Override",
    ["CHARACTER_SETTINGS_DESC"] = "Override account-wide settings with custom settings for this specific character. Useful for bank alts or characters with special gold management needs.",

    ["USE_CHAR_SETTINGS"] = "Use Character-Specific Settings",
    ["USE_CHAR_SETTINGS_DESC"] = "Enable this to use different settings for this character instead of the account-wide settings.",

    ["TARGET_GOLD"] = "Amount to Keep on Character",
    ["TARGET_GOLD_DESC"] = "Enter the amount of gold (in gold pieces) you want to maintain on your character. Leave blank for no automatic gold moves until set. Enter 0 to keep no gold on the character.",
    ["GOLD"] = "gold",

    ["DEPOSIT_ENABLE"] = "Deposit Gold to Warband Bank",
    ["DEPOSIT_ENABLE_DESC"] = "When you have more than the target amount, automatically deposit the excess to your Warband Bank.",

    ["WITHDRAW_ENABLE"] = "Withdraw Gold from Warband Bank",
    ["WITHDRAW_ENABLE_DESC"] = "When you have less than the target amount, automatically withdraw from your Warband Bank to reach the target.",

    ["ITEM_DEPOSIT"] = "Item Auto-Deposit",
    ["ITEM_DEPOSIT_ENABLE"] = "Enable Item Auto-Deposit",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "Automatically deposit specific items to your chosen bank when opening the bank.",
    ["ITEM_DEPOSIT_LIST"] = "Auto-Deposit Item List",
    ["ITEM_RULES_HELP"] = "Automatic deposits for this list also require Direct Deposit on the Gold tab. Deposit Items Now only moves listed items.",
    ["SWEEP_HELP"] = "These two rules work even when Direct Deposit is off. They skip items on your keep and deposit lists.",
    ["KEEP_IN_BAGS"] = "Keep in bags",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "Enter Item ID or shift-click an item to add:",
    ["ITEM_DEPOSIT_WARBAND"] = "Warband",
    ["ITEM_DEPOSIT_PERSONAL"] = "Personal",

    ["CLEAR"] = "Clear",


    ["MINIMAP_TOOLTIP_HINT"] = "Click to toggle settings",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "Deposit Now",

    ["TAB_KEYBINDS"] = "Keybinds",

    ["KEYBIND_SECTION"] = "Quick Add Keybinds",
    ["KEYBIND_DESC"] = "Hover over any item and press a keybind to instantly add it to the deposit list. Assign keys in Game Menu > Key Bindings > OneWoW Direct Deposit.",
    ["KEYBIND_ADD_PERSONAL"] = "Add Hovered Item - Personal Bank",
    ["KEYBIND_ADD_WARBAND"] = "Add Hovered Item - Warband Bank",
    ["KEYBIND_ADD_GUILD"] = "Add Hovered Item - Guild Bank",
    ["KEYBIND_NO_ITEM"] = "No item found - hover over an item first.",

    ["WARBOUND_SECTION"] = "Warband Auto-Deposit",
    ["WARBOUND_ENABLE"] = "Auto-Deposit All Warbound Items",
    ["WARBOUND_ENABLE_DESC"] = "When opening any bank, automatically deposit all warbound (account-bound) items from your bags into the Warband Bank. Items already in your deposit list above are excluded.",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00Auto-deposited|r |cFFFFFFFF%d warbound item(s)|r to |cFF4A90E2Warband Bank|r",

    ["REAGENT_ENABLE"] = "Auto-Deposit All Reagents",
    ["REAGENT_ENABLE_DESC"] = "When opening the Warband Bank, automatically deposit crafting reagents from your bags into the Warband Bank. Items on your keep list, matching your keep keywords, or already on your deposit list stay in your bags.",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00Auto-deposited|r |cFFFFFFFF%d reagent(s)|r to |cFF4A90E2Warband Bank|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "Keep by Keyword",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "Items matching this keyword expression are kept in your bags and never auto-deposited. Use keywords like #potion, #flask, #elixir, #consumable, separated by | for \"or\". Example: #potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "e.g. #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "Keep Specific Items",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "These items are always kept in your bags, including warbound items and reagents. Drag an item here or enter its Item ID.",

    ["TOOLTIP_SECTION"] = "Tooltip Overlay",
    ["TOOLTIP_ENABLE"] = "Show Deposit Status in Tooltips",
    ["TOOLTIP_ENABLE_DESC"] = "Items queued for deposit will show their destination bank at the bottom of their tooltip.",
    ["TOOLTIP_LABEL"] = "DirectDepositing:",
    ["TOOLTIP_PERSONAL"] = "Personal",
    ["TOOLTIP_WARBAND"] = "Warband",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "Toggle Direct Deposit Window",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "Deposit Items Now",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "Quick Add: Personal Bank",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "Quick Add: Warband Bank",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "Quick Add: Guild Bank",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "Warband exclude rule",
    ["MSG_FAILED_ADD_ITEM"] = "Failed to add item",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "Item already excluded",
    ["MSG_ITEM_EXCLUDED"] = "Item excluded",
    ["MSG_INVALID_ITEM_OR_BANK"] = "Invalid item ID or bank type",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "Item already in list",
    ["MSG_ITEM_ADDED"] = "Item added successfully",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22Deposited|r %s to |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2Withdrew|r %s from |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800Deposit already in progress. Use /dddeposit pause to stop.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000No items in deposit list.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000No bank is currently open.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00Starting manual deposit of %d stack(s)...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00Starting manual guild deposit...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000Could not start guild deposit (queue busy or guild bank closed).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00Queued %d guild move(s)...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22Deposited|r |cFFFFFFFF%dx %s|r to %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000Cannot deposit|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000Delete failed - no itemID|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000Item not found in list: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00Deposit Complete!|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFFSuccessfully deposited %d item type(s)|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000Failed to deposit %d item type(s)|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800Deposit paused.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000Deposit stopped.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800Removed|r %s |cFFFFFFFFfrom|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00Moved|r %s |cFFFFFFFFfrom|r %s |cFFFFFFFFto|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00Added|r %s |cFFFFFFFFto|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800No deposit in progress.|r",
    ["CHAT_USAGE"] = "|cFFFF8800Usage: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})

ns.L = OneWoW.Locale:GetTable(ADDON_NAME)
