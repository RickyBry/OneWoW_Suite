local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["KEYSTONE_TITLE"] = "Pedra-chave Mítica",
    ["KEYSTONE_DESC"] = "Quando a janela da Pedra-chave Mítica abre, insere sua pedra-chave se o encaixe estiver vazio e ela estiver nas bolsas.",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "Inserir automaticamente",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "Insere sua Pedra-chave Mítica quando a janela abre e o encaixe está vazio.",
})
