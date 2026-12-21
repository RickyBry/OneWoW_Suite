local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["QUESTTOOLS_TITLE"] = "Инструменты заданий",
    ["QUESTTOOLS_DESC"] = "Автоматизирует принятие заданий, сдачу, выделение награды и необязательный диалог с пометкой задания. Автоматизация заданий задаёт модификатор и то, пропускает ли его удержание эти действия или оно требуется до их выполнения.",
    ["QUESTTOOLS_TOGGLE_ACCEPT"] = "Автоматически принимать задания",
    ["QUESTTOOLS_TOGGLE_ACCEPT_DESC"] = "Автоматически принимает задания при появлении окна задания. Автоматизация заданий задаёт модификатор и то, пропускает ли его удержание автопринятие или оно требуется сначала.",
    ["QUESTTOOLS_TOGGLE_TURNIN"] = "Автоматически сдавать задания",
    ["QUESTTOOLS_TOGGLE_TURNIN_DESC"] = "Автоматически завершает и сдаёт задания, когда вы выполнили все требования. Если доступно несколько наград, ждёт вашего выбора.",
    ["QUESTTOOLS_TOGGLE_REWARDS"] = "Выделять лучшую награду",
    ["QUESTTOOLS_TOGGLE_REWARDS_DESC"] = "Показывает значок золотой монеты на предмете-награде задания с наибольшей ценой продажи торговцу.",
    ["QUESTTOOLS_TOGGLE_GOSSIP"] = "Автодиалог (строки с пометкой задания)",
    ["QUESTTOOLS_TOGGLE_GOSSIP_DESC"] = "Автоматически выбирает варианты диалога, помеченные как относящиеся к заданию (QuestLabelPrepend), то есть те же строки, которые интерфейс показывает с меткой в стиле задания. Если подходит более одной, решение принимается по видимому тексту строки. Автоматизация заданий задаёт модификатор и то, пропускает ли его удержание автодиалог или оно требуется сначала. Требуется поддержка C_GossipInfo и QuestLabelPrepend (FlagsUtil / Enum.GossipOptionRecFlags) на вашем клиенте.",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS"] = "Клавиши диалога",
    ["QUESTTOOLS_TOGGLE_DIALOGKEYS_DESC"] = "Пока открыто окно диалога или задания, клавиши 1-9 выбирают соответствующий вариант или задание, а пробел принимает, продолжает или завершает задание. На каждой строке показан номер. Клавиши можно изменить в Назначении клавиш, раздел OneWoW QoL.",
    ["QUESTTOOLS_AUTOMATION_HEADER"] = "Автоматизация заданий",
    ["QUESTTOOLS_REQUIRE_MODIFIER"] = "Требовать модификатор для автоматизации",
    ["QUESTTOOLS_REQUIRE_MODIFIER_DESC"] = "Если включено, автопринятие, сдача и диалог задания выполняются только пока удерживается модификатор. Если выключено, они выполняются, пока вы не удерживаете модификатор.",
    ["QUESTTOOLS_MODIFIER_KEY"] = "Модификатор",
    ["QUESTTOOLS_MODIFIER_KEY_DESC"] = "Клавиша, которую проверяет автоматизация заданий. Shift, Ctrl или Alt.",

    ["QUESTTOOLS_DEBUG_HEADER"] = "|cff00ff00[OneWoW_QoL QuestTools]|r Диалог: имя API и текст кнопки UI",
    ["QUESTTOOLS_DEBUG_API_LINE"] = "  API порядок %s имя %s значок %s",
    ["QUESTTOOLS_DEBUG_API_NIL"] = "  API: (nil)",
    ["QUESTTOOLS_DEBUG_UI_HEADER"] = "  UI (кнопки прокрутки GossipFrame):",
    ["QUESTTOOLS_DEBUG_UI_NONE"] = "    (нет - открыт ли GossipFrame?)",

})
