local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW (Taiwan terms), pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["COMPANION_TITLE"] = "同伴寵物",
    ["COMPANION_DESC"] = "在遊戲移除你召喚的夥伴幾秒後，再次召喚一隻隨機最喜愛的寵物。死亡、載入畫面、飛行路線和載具都算。如果你自己解散了寵物，它會一直離開，直到你再次召喚。在戰鬥、地城、團隊、PvP、潛行或坐騎上不會召喚。",
    ["COMPANION_TOGGLE_RESUMMON"] = "重新召喚最愛寵物",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "在遊戲移除你的夥伴後，帶回一隻隨機最喜愛的寵物。",
})
