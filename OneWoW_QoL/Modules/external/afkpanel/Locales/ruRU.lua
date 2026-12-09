local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["AFKPANEL_TITLE"] = "Панель отошёл",
    ["AFKPANEL_DESC"] = "Полноэкранное наложение AFK с теми же карточкой персонажа и карточкой зоны, что и меню ESC, плюс карточка Инфо для оповещений, таймеров сброса, профессий и прочего. Фон панели по желанию.",
    ["AFKPANEL_CAMERA_SPIN"] = "Вращение камеры",
    ["AFKPANEL_SHOW_DOCK"] = "Показывать фон панели",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "Показывать золотую полосу за карточками AFK. Выключите, чтобы карточки парили над персонажем.",
    ["AFKPANEL_SHOW_MODEL"] = "Показывать персонажа",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "Показывать персонажа между карточками AFK. Выключите, чтобы оставить только карточки и вращение камеры.",
    ["AFKPANEL_ACTION"] = "Действие персонажа",
    ["AFKPANEL_ACTION_DESC"] = "Что делает персонаж на экране AFK. По умолчанию машет рукой, затем танцует.",
    ["AFKPANEL_ACTION_DANCE"] = "Танец",
    ["AFKPANEL_ACTION_SIT"] = "Сесть",
    ["AFKPANEL_ACTION_STAND"] = "Встать",
    ["AFKPANEL_ACTION_WAVE"] = "Помахать",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - Режим отошёл",
})
