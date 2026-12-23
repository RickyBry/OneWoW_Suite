local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(M._scope, "ptBR", {

    ["COPYTEXT_TITLE"] = "Copiar texto",
    ["COPYTEXT_DESC"] = "Copia o texto visível de dicas, da interface ou de uma janela de bate-papo. Endereços de sites e discord.gg no bate-papo podem ser clicados para copiar. Vínculos de item no bate-papo mostram o nível do item. Use /1wcopytext (ou /1wct) para copiar o que está sob o seu cursor.",
    ["COPYTEXT_TOGGLE_TOOLTIPS"] = "Modo dica",
    ["COPYTEXT_TOGGLE_TOOLTIPS_DESC"] = "Ao copiar, captura o texto de quaisquer dicas visíveis sob o seu cursor.",
    ["COPYTEXT_TOGGLE_ANYTHING"] = "Modo tudo",
    ["COPYTEXT_TOGGLE_ANYTHING_DESC"] = "Ao copiar, captura o texto de qualquer elemento da interface visível sob o seu cursor, não apenas dicas.",
    ["COPYTEXT_TOGGLE_FAST"] = "Cópia rápida",
    ["COPYTEXT_TOGGLE_FAST_DESC"] = "Seleciona automaticamente todo o texto na janela de cópia para que você possa copiá-lo instantaneamente sem precisar clicar.",
    ["COPYTEXT_NO_TEXT"] = "Nenhum texto encontrado sob o cursor.",
    ["COPYTEXT_TOOLTIP_CONTENT"] = "Conteúdo da dica",
    ["COPYTEXT_UI_CONTENT"] = "Texto da interface",
    ["COPYTEXT_TOGGLE_CHAT"] = "Botão de copiar o bate-papo",
    ["COPYTEXT_TOGGLE_CHAT_DESC"] = "Enquanto o cursor estiver sobre uma janela de bate-papo, mostra um botão que copia o texto visível dessa janela.",
    ["COPYTEXT_TOGGLE_LINKS"] = "Copiar links da web",
    ["COPYTEXT_TOGGLE_LINKS_DESC"] = "Endereços de sites e discord.gg no bate-papo abrem a janela de cópia ao serem clicados, com o endereço selecionado.",
    ["COPYTEXT_TOGGLE_ITEMLEVEL"] = "Nível do item no bate-papo",
    ["COPYTEXT_TOGGLE_ITEMLEVEL_DESC"] = "Mostra o nível do item ao lado dos vínculos de item no bate-papo.",
    ["COPYTEXT_CHAT_TITLE"] = "Janela de bate-papo",
    ["COPYTEXT_LINK_TITLE"] = "Endereço web",
    ["COPYTEXT_CHAT_EMPTY"] = "Não há texto visível nessa janela de bate-papo.",
})
