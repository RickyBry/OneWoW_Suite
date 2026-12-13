local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["COMPANION_TITLE"] = "同伴小宠",
    ["COMPANION_DESC"] = "在游戏移除你召唤的小伙伴几秒后，再次召唤一只随机偏好宠物。死亡、载入画面、飞行路线和载具都算。如果你自己解散了宠物，它会一直离开，直到你再次召唤。在战斗、地下城、团队副本、PvP、潜行或骑乘状态下不会召唤。",
    ["COMPANION_TOGGLE_RESUMMON"] = "重新召唤偏好宠物",
    ["COMPANION_TOGGLE_RESUMMON_DESC"] = "在游戏移除你的小伙伴后，带回一只随机偏好宠物。",
})
