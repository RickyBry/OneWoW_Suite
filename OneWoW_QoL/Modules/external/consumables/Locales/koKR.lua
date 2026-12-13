local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["CONSUMABLES_TITLE"] = "레벨 소모품",
    ["CONSUMABLES_DESC"] = "안전한 버튼이 자신의 레벨에 맞는 가방 속 음식, 음료, 붕대, 마나 물약 중 가장 알맞은 것을 사용합니다. 키는 지정하지 않습니다.",
    ["CONSUMABLES_FOOD"] = "음식 버튼",
    ["CONSUMABLES_FOOD_DESC"] = "요구 레벨을 만족하는 가방 속 음식 중 요구 레벨이 가장 높은 것을 사용합니다.",
    ["CONSUMABLES_DRINK"] = "음료 버튼",
    ["CONSUMABLES_DRINK_DESC"] = "요구 레벨을 만족하는 가방 속 음료 중 요구 레벨이 가장 높은 것을 사용합니다.",
    ["CONSUMABLES_BANDAGE"] = "붕대 버튼",
    ["CONSUMABLES_BANDAGE_DESC"] = "요구 레벨을 만족하는 가방 속 붕대 중 요구 레벨이 가장 높은 것을 사용합니다.",
    ["CONSUMABLES_MANA"] = "마나 버튼",
    ["CONSUMABLES_MANA_DESC"] = "요구 레벨을 만족하는 가방 속 마나 물약 중 요구 레벨이 가장 높은 것을 사용합니다.",
})
