local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["FISHING_TITLE"] = "釣魚工具",
    ["FISHING_DESC"] = "安全按鈕會從背包裝備釣竿, 從背包使用魚餌, 然後施放釣魚. 釣魚時降低音樂, 環境音和對話, 停止後恢復. 戰鬥中不會執行, 你停下後也不會再幫你釣.",
    ["FISHING_CAST"] = "施放釣魚",
    ["FISHING_CAST_DESC"] = "每次點擊做下一步: 從背包裝備釣竿, 該選項開啟時使用魚餌, 然後施放. 一次點擊無法先用完魚餌再開始釣魚.",
    ["FISHING_LURE"] = "使用魚餌",
    ["FISHING_LURE_DESC"] = "釣竿沒有附魔時, 施放按鈕會先使用背包裡的釣魚魚餌, 之後才會施放釣魚.",
    ["FISHING_REEL"] = "收線浮標",
    ["FISHING_REEL_DESC"] = "插件程式無法安全地點擊浮標, 所以此項不會替你按下它.",
    ["FISHING_SOUNDS"] = "壓低其他聲音",
    ["FISHING_SOUNDS_DESC"] = "釣魚時降低音樂, 環境音和對話, 停止後恢復. 音效維持原樣, 以便聽見浮標.",
})
