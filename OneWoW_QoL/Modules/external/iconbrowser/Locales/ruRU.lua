local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ruRU, pending native review.
OneWoW.Locale:Register(M._scope, "ruRU", {
    ["ICONBROWSER_TITLE"] = "Кнопка конструктора значков",
    ["ICONBROWSER_DESC"] = "Добавляет кнопку конструктора значков в окно выбора значка для макросов, сейфов банка и гильдейского банка, комплектов экипировки и снаряжения для трансмогрификации. Стандартный выбор значка остаётся доступным. Если загружена модификация IconBrowser, эта функция отключена.",

    ["ICONBROWSER_CULTURE"] = "Культура",

    ["ICONBROWSER_ELVEN"] = "Эльфийский",
    ["ICONBROWSER_DWARVEN"] = "Дворфийский",
    ["ICONBROWSER_GNOMISH"] = "Гномский",
    ["ICONBROWSER_ORCISH"] = "Орочий",
    ["ICONBROWSER_HARANIR"] = "Харанир",
    ["ICONBROWSER_DRACTHYR"] = "Драктир",
    ["ICONBROWSER_DRAENEI"] = "Дреней",
    ["ICONBROWSER_GOBLIN"] = "Гоблин",
    ["ICONBROWSER_HUMAN"] = "Человек",
    ["ICONBROWSER_PANDAREN"] = "Пандарен",
    ["ICONBROWSER_TAUREN"] = "Таурен",
    ["ICONBROWSER_TROLL"] = "Тролль",
    ["ICONBROWSER_UNDEAD"] = "Нежить",
    ["ICONBROWSER_VULPERA"] = "Вульпера",
    ["ICONBROWSER_WORGEN"] = "Ворген",

    ["ICONBROWSER_VOID"] = "Бездна",
    ["ICONBROWSER_JEWELRY"] = "Украшения",
    ["ICONBROWSER_DRINK"] = "Напиток",
    ["ICONBROWSER_POTION"] = "Зелье",

    ["ICONBROWSER_AXE"] = "Топор",
    ["ICONBROWSER_DAGGER"] = "Кинжал",
    ["ICONBROWSER_FIST"] = "Кистевое оружие",
    ["ICONBROWSER_MACE"] = "Дробящее",
    ["ICONBROWSER_POLEARM"] = "Древковое",
    ["ICONBROWSER_STAFF"] = "Посох",
    ["ICONBROWSER_SWORD"] = "Меч",
    ["ICONBROWSER_WAND"] = "Жезл",
    ["ICONBROWSER_WARGLAIVE"] = "Боевые клинки",
    ["ICONBROWSER_BOW"] = "Лук",
    ["ICONBROWSER_CROSSBOW"] = "Арбалет",
    ["ICONBROWSER_GUN"] = "Огнестрельное",
    ["ICONBROWSER_THROWN"] = "Метательное",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Археология",
    ["ICONBROWSER_FIRST_AID"] = "Первая помощь",

    ["ICONBROWSER_CLOTH"] = "Ткань",
    ["ICONBROWSER_LEATHER"] = "Кожа",
    ["ICONBROWSER_MAIL_ARMOR"] = "Кольчужная броня",
    ["ICONBROWSER_PLATE"] = "Латы",
})
