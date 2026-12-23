local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["QUESTTOOLS_TITLE"] = "任务工具",
    ["QUESTTOOLS_DESC"] = "自动完成任务接受、交付、奖励高亮以及对话。在同一个修饰键下，对话窗口会先选择已完成的交付，然后是可接任务，再然后是客户端标成唯一选择的单条对话。跳过开关会留下日常、每周、低等级以及需要金币或货币的任务。区域追踪把追踪列表限制在当前区域。",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "自动接受任务",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "当任务对话框出现时自动接受任务。跳过开关可以留下日常、每周、低等级或需要金币或货币的任务。任务自动化设定修饰键，以及按住该键是跳过自动接受，还是必须先按住。",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES"] = "跳过日常任务",
    ["QUESTTOOLS_TOGGLE_SKIP_DAILIES_DESC"] = "自动接受开启时，不接受日常任务。",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES"] = "跳过每周任务",
    ["QUESTTOOLS_TOGGLE_SKIP_WEEKLIES_DESC"] = "自动接受开启时，不接受每周任务。",
    ["QUESTTOOLS_TOGGLE_SKIP_COST"] = "跳过需要金币或货币的任务",
    ["QUESTTOOLS_TOGGLE_SKIP_COST_DESC"] = "自动接受开启时，不接受需要金币或货币的任务。",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL"] = "跳过低等级任务",
    ["QUESTTOOLS_TOGGLE_SKIP_TRIVIAL_DESC"] = "自动接受开启时，不接受低等级任务。",
    ["QUESTTOOLS_TOGGLE_ZONE"] = "只追踪当前区域的任务",
    ["QUESTTOOLS_TOGGLE_ZONE_DESC"] = "取消追踪不在当前区域的任务，进入该区域时再重新追踪。右键点击正在追踪的任务可固定它，让它保持追踪。已固定的任务会被保存。",
    ["QUESTTOOLS_PIN_TOOLTIP"] = "在所有区域都保持追踪这个任务。",
    ["QUESTTOOLS_UNPIN_TOOLTIP"] = "只在你处于该任务所在区域时追踪它。",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "自动交付任务",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "当你满足所有要求时自动完成并交付任务。如果有多个奖励可选，则等待你选择。",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "高亮最佳奖励",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "在商人售价最高的任务奖励物品上显示一个金币图标。",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "自动对话（任务标记行）",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "自动选择被标记为任务标签（QuestLabelPrepend）的对话选项，即界面以任务样式标签显示的相同行。如果有多项符合，则根据可见的行文本来决定。任务自动化设定修饰键，以及按住该键是跳过自动对话，还是必须先按住。需要你的客户端支持 C_GossipInfo 和 QuestLabelPrepend（FlagsUtil / Enum.GossipOptionRecFlags）。",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "对话快捷键",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "对话或任务窗口打开时, 按 1-9 选择对应的选项或任务, 按空格键接受, 继续或完成任务. 每一行都会显示编号. 可在按键设置的 OneWoW QoL 分类中修改按键.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "任务自动化",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "需要修饰键才自动化",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "开启后，自动接受、交付和任务对话仅在按住修饰键时执行。关闭后，除非按住修饰键，否则会执行。",
    ["QUESTTOOLS_MODIFIER_KEY"] = "修饰键",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "任务自动化检查的按键。Shift、Ctrl 或 Alt。",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r 对话：API 名称 vs UI 按钮文本",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API 顺序 %s 名称 %s 图标 %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (GossipFrame 滚动按钮)：",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (无 - GossipFrame 是否已打开？)",

})
