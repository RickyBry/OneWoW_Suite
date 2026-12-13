local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["FISHING_TITLE"] = "钓鱼工具",
    ["FISHING_DESC"] = "安全按钮会从背包装备鱼竿, 从背包使用鱼饵, 然后施放钓鱼. 钓鱼时降低音乐, 环境音和对话, 停止后恢复. 战斗中不会运行, 你停下后也不会再帮你钓.",
    ["FISHING_CAST"] = "施放钓鱼",
    ["FISHING_CAST_DESC"] = "每次点击做下一步: 从背包装备鱼竿, 该选项开启时使用鱼饵, 然后施放. 一次点击无法先用完鱼饵再开始钓鱼.",
    ["FISHING_LURE"] = "使用鱼饵",
    ["FISHING_LURE_DESC"] = "鱼竿没有附魔时, 施放按钮会先使用背包里的钓鱼鱼饵, 之后才会施放钓鱼.",
    ["FISHING_REEL"] = "收线浮标",
    ["FISHING_REEL_DESC"] = "插件代码无法安全地点击浮标, 所以此项不会替你按下它.",
    ["FISHING_SOUNDS"] = "压低其他声音",
    ["FISHING_SOUNDS_DESC"] = "钓鱼时降低音乐, 环境音和对话, 停止后恢复. 音效保持原样, 以便听见浮标.",
})
