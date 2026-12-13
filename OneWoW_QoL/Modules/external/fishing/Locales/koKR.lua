local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — koKR, pending native review.
OneWoW.Locale:Register(M._scope, "koKR", {

    ["FISHING_TITLE"] = "낚시 도구",
    ["FISHING_DESC"] = "안전한 버튼이 가방의 낚싯대를 착용하고, 가방의 미끼를 바르고, 낚시합니다. 낚시하는 동안 음악, 환경음, 대화를 낮추고 멈추면 되돌립니다. 전투 중에는 동작하지 않으며, 낚시를 그만두면 그대로 둡니다.",
    ["FISHING_CAST"] = "낚시 시전",
    ["FISHING_CAST_DESC"] = "클릭할 때마다 다음 단계를 합니다. 가방의 낚싯대를 착용하고, 해당 옵션이 켜져 있으면 미끼를 바른 다음 낚시합니다. 한 번의 클릭으로 미끼 시전을 끝내고 낚시를 시작할 수는 없습니다.",
    ["FISHING_LURE"] = "미끼 바르기",
    ["FISHING_LURE_DESC"] = "낚싯대에 마법이 없으면, 시전 버튼이 낚시를 시작하기 전에 가방의 낚시 미끼를 바릅니다.",
    ["FISHING_REEL"] = "찌 감기",
    ["FISHING_REEL_DESC"] = "애드온 코드는 찌를 안전하게 클릭할 수 없어서, 이 옵션은 찌를 눌러 주지 않습니다.",
    ["FISHING_SOUNDS"] = "다른 소리 낮추기",
    ["FISHING_SOUNDS_DESC"] = "낚시하는 동안 음악, 환경음, 대화를 낮추고 멈추면 되돌립니다. 효과음은 유지되어 찌 소리가 들립니다.",
})
