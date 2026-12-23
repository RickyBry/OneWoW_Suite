local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

OneWoW.Locale:Register(M._scope, "enUS", {

    ["QUESTTOOLS_TITLE"] = "Quest Tools",
    ["QUESTTOOLS_DESC"] = "Automates quest acceptance, turn-in, reward highlight, and gossip. Under the same modifier, the gossip window picks a completed turn-in, then an available quest, then a single gossip option the client marks as the only choice. Skip toggles leave daily, weekly, low level, and gold or currency quests. Zone tracking limits the watch list to the current zone.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Auto Accept Quests",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Automatically accept quests when the quest dialog appears. Skip toggles can leave daily, weekly, low level, or gold or currency quests for you. Quest Automation sets the modifier and whether holding it skips auto-accept or is required first.",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "Skip daily quests",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "When auto-accept is on, do not accept daily quests.",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "Skip weekly quests",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "When auto-accept is on, do not accept weekly quests.",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "Skip quests that cost gold or currency",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "When auto-accept is on, do not accept a quest that requires gold or a currency.",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "Skip low level quests",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "When auto-accept is on, do not accept low level quests.",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "Only track quests in the current zone",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "Untrack quests that are not in the current zone, and track them again when you enter that zone. Right-click a tracked quest to pin it so it stays tracked. Pinned quests are saved.",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "Keep this quest tracked in every zone.",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "Track this quest only while you are in its zone.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Auto Turn In Quests",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Automatically complete and turn in quests when you have met all requirements. If multiple rewards are available, it waits for you to choose.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Highlight Best Reward",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Shows a gold coin icon on the quest reward item with the highest vendor sell value.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Auto Gossip (quest-labeled lines)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Automatically selects gossip options flagged as quest-labeled (QuestLabelPrepend), i.e. the same lines the UI shows with the quest-style label. If more than one qualifies, uses visible line text to decide. Quest Automation sets the modifier and whether holding it skips auto-gossip or is required first. Requires C_GossipInfo and QuestLabelPrepend support (FlagsUtil / Enum.GossipOptionRecFlags) on your client.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Dialog keybinds",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "While a gossip or quest window is open, keys 1-9 pick the matching option or quest and Space accepts, continues or completes the quest. Number labels show on each line. Keys can be changed in Key Bindings under OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Quest Automation",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Require modifier to automate",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "When on, auto-accept, turn-in, and quest gossip run only while the modifier is held. When off, they run unless you hold the modifier.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Modifier",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "The key Quest Automation checks. Shift, Ctrl, or Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Gossip: API name vs. UI button text",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API order %s name %s icon %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (GossipFrame scroll buttons):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (none - is GossipFrame open?)",

})
