local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["WAYGUIDE_TITLE"] = "Путеводитель",
    ["WAYGUIDE_DESC"] = "Показывает расстояние и метку, сквозь которую проходят щелчки, для отслеживаемого задания или своей точки. Стрелка стоит у края экрана, когда цель за экраном, и метка скрывается по прибытии.",
    ["WAYGUIDE_GUIDE"] = "Указатель направления",
    ["WAYGUIDE_GUIDE_DESC"] = "Ведет к отслеживаемому заданию или своей точке с расстоянием и меткой, которая не блокирует щелчки.",
    ["WAYGUIDE_DISTANCE"] = "%d м",
})
