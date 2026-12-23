local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {

    ["COPYTEXT_TITLE"] = "Копировать текст",
    ["COPYTEXT_DESC"] = "Копирует видимый текст из подсказок, интерфейса или окна чата. Адреса сайтов и discord.gg в чате можно нажать, чтобы скопировать их. Ссылки на предметы в чате показывают уровень предмета. Используйте /1wcopytext (или /1wct), чтобы скопировать то, что находится под курсором.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Режим подсказок",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "При копировании захватывает текст из всех видимых подсказок под курсором.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Режим «всё»",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "При копировании захватывает текст из любого видимого элемента интерфейса под курсором, а не только из подсказок.",
    ["COPYTEXT_TOGGLE_FAST"] = "Быстрое копирование",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Автоматически выделяет весь текст в окне копирования, чтобы вы могли скопировать его мгновенно, не нажимая.",
    ["COPYTEXT_NO_TEXT"] = "Под курсором текст не найден.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Содержимое подсказки",
    ["COPYTEXT_UI_CONTENT"] = "Текст интерфейса",
    ["COPYTEXT_TOGGLE_CHAT"] = "Кнопка копирования чата",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Пока курсор над окном чата, показывает кнопку, которая копирует видимый текст этого окна.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Копировать веб-ссылки",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Адреса сайтов и discord.gg в чате открывают окно копирования по нажатию, и адрес выделен.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Уровень предмета в чате",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Показывает уровень предмета рядом со ссылками на предметы в чате.",
    ["COPYTEXT_CHAT_TITLE"] = "Окно чата",
    ["COPYTEXT_LINK_TITLE"] = "Веб-адрес",
    ["COPYTEXT_CHAT_EMPTY"] = "В этом окне чата нет видимого текста.",
})
