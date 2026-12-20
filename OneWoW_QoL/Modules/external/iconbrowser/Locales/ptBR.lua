local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {
    ["ICONBROWSER_TITLE"] = "Botão do Criador de ícones",
    ["ICONBROWSER_DESC"] = "Adiciona o botão do Criador de ícones ao seletor de ícones de macros, abas do banco e do banco da guilda, conjuntos de equipamentos e roupas de transmogrificação. O seletor padrão continua disponível. Esta função fica desativada se o addon IconBrowser estiver carregado.",

    ["ICONBROWSER_CULTURE"] = "Cultura",

    ["ICONBROWSER_ELVEN"] = "Élfico",
    ["ICONBROWSER_DWARVEN"] = "Enânico",
    ["ICONBROWSER_GNOMISH"] = "Gnômico",
    ["ICONBROWSER_ORCISH"] = "Órquico",
    ["ICONBROWSER_HARANIR"] = "Haranir",
    ["ICONBROWSER_DRACTHYR"] = "Dracthyr",
    ["ICONBROWSER_DRAENEI"] = "Draenei",
    ["ICONBROWSER_GOBLIN"] = "Goblin",
    ["ICONBROWSER_HUMAN"] = "Humano",
    ["ICONBROWSER_PANDAREN"] = "Pandaren",
    ["ICONBROWSER_TAUREN"] = "Tauren",
    ["ICONBROWSER_TROLL"] = "Troll",
    ["ICONBROWSER_UNDEAD"] = "Morto-vivo",
    ["ICONBROWSER_VULPERA"] = "Vulpera",
    ["ICONBROWSER_WORGEN"] = "Worgen",

    ["ICONBROWSER_VOID"] = "Caos",
    ["ICONBROWSER_JEWELRY"] = "Joias",
    ["ICONBROWSER_DRINK"] = "Bebida",
    ["ICONBROWSER_POTION"] = "Poção",

    ["ICONBROWSER_AXE"] = "Machado",
    ["ICONBROWSER_DAGGER"] = "Adaga",
    ["ICONBROWSER_FIST"] = "Arma de punho",
    ["ICONBROWSER_MACE"] = "Maça",
    ["ICONBROWSER_POLEARM"] = "Arma de haste",
    ["ICONBROWSER_STAFF"] = "Cajado",
    ["ICONBROWSER_SWORD"] = "Espada",
    ["ICONBROWSER_WAND"] = "Varinha",
    ["ICONBROWSER_WARGLAIVE"] = "Glaive de guerra",
    ["ICONBROWSER_BOW"] = "Arco",
    ["ICONBROWSER_CROSSBOW"] = "Besta",
    ["ICONBROWSER_GUN"] = "Arma de fogo",
    ["ICONBROWSER_THROWN"] = "Arremesso",

    ["ICONBROWSER_ARCHAEOLOGY"] = "Arqueologia",
    ["ICONBROWSER_FIRST_AID"] = "Primeiros Socorros",

    ["ICONBROWSER_CLOTH"] = "Tecido",
    ["ICONBROWSER_LEATHER"] = "Couro",
    ["ICONBROWSER_MAIL_ARMOR"] = "Armadura de malha",
    ["ICONBROWSER_PLATE"] = "Placas",
})
