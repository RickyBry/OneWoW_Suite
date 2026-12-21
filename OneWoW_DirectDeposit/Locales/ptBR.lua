local ADDON_NAME = ...

-- Machine-drafted — ptBR, pending native review.
OneWoW.Locale:Register(ADDON_NAME, "ptBR", {

    ["CTX_OPEN_DD"] = "Abrir Depósito Direto",
    ["ADDON_TITLE"] = "Depósito Direto",
    ["ADDON_SUBTITLE"] = "Gerenciamento Automático de Ouro do Banco do Bando de Guerra",


    ["TAB_GOLD"] = "Ouro",

    ["DIRECT_DEPOSIT_TITLE"] = "Depósito Direto",
    ["DIRECT_DEPOSIT_DESCRIPTION"] = "Gerencie o ouro automaticamente entre seu personagem e o Banco do Bando de Guerra. Defina um valor-alvo para manter no personagem, e o sistema depositará o ouro excedente ou sacará quando faltar. Perfeito para gerenciar o ouro de vários personagens.",
    ["DIRECT_DEPOSIT_ENABLE"] = "Ativar o depósito direto para todos os personagens",
    ["GOLD_MANAGEMENT"] = "Gerenciamento de ouro",
    ["GOLD_TRANSFERS"] = "Transferências automáticas",
    ["GOLD_ON_OPEN"] = "Ao abrir o banco",
    ["GOLD_OFF"] = "O depósito direto está desativado. O ouro e os itens da lista não serão transferidos automaticamente.",
    ["GOLD_NO_DIRECTION"] = "Nenhum ouro será transferido. Escolha depósito, saque ou ambos.",
    ["GOLD_ZERO_WITHDRAW"] = "Uma meta de 0 nunca gera um saque. Informe um valor maior para sacar ouro.",
    ["GOLD_DEPOSIT_ONLY"] = "Depositar o ouro acima de %s. Nunca sacar.",
    ["GOLD_WITHDRAW_ONLY"] = "Sacar o ouro disponível até atingir %s. Nunca depositar.",
    ["GOLD_BOTH"] = "Manter %s neste personagem. Depositar o excedente ou sacar o que faltar se houver saldo.",
    ["ITEM_RULES_HELP"] = "Para automatizar esta lista, ative também o depósito direto na aba Ouro. Depositar Itens Agora move apenas os itens da lista.",
    ["SWEEP_HELP"] = "Estas duas regras funcionam mesmo com o depósito direto desativado. Elas ignoram os itens das listas de retenção e depósito.",
    ["KEEP_IN_BAGS"] = "Manter nas bolsas",
    ["DIRECT_DEPOSIT_ENABLE_DESC"] = "Deposita ou saca ouro do seu Banco do Bando de Guerra automaticamente para manter um valor-alvo no personagem ao abrir o banco.",

    ["ACCOUNT_SETTINGS"] = "Configurações de Toda a Conta",
    ["ACCOUNT_SETTINGS_DESC"] = "Estas configurações se aplicam a todos os personagens da sua conta.",

    ["CHARACTER_SETTINGS"] = "Substituição Específica do Personagem",
    ["CHARACTER_SETTINGS_DESC"] = "Substitui as configurações de toda a conta por configurações personalizadas para este personagem específico. Útil para personagens-banco ou personagens com necessidades especiais de gerenciamento de ouro.",

    ["USE_CHAR_SETTINGS"] = "Usar Configurações Específicas do Personagem",
    ["USE_CHAR_SETTINGS_DESC"] = "Ative isto para usar configurações diferentes para este personagem em vez das configurações de toda a conta.",

    ["TARGET_GOLD"] = "Valor a Manter no Personagem",
    ["TARGET_GOLD_DESC"] = "Insira a quantidade de ouro (em peças de ouro) que você quer manter no personagem. Deixe em branco para nenhuma movimentação automática de ouro até definir. Insira 0 para não manter ouro no personagem.",
    ["GOLD"] = "ouro",

    ["DEPOSIT_ENABLE"] = "Depositar Ouro no Banco do Bando de Guerra",
    ["DEPOSIT_ENABLE_DESC"] = "Quando você tiver mais que o valor-alvo, deposita o excedente automaticamente no seu Banco do Bando de Guerra.",

    ["WITHDRAW_ENABLE"] = "Sacar Ouro do Banco do Bando de Guerra",
    ["WITHDRAW_ENABLE_DESC"] = "Quando você tiver menos que o valor-alvo, saca do seu Banco do Bando de Guerra automaticamente para atingir o alvo.",

    ["ITEM_DEPOSIT"] = "Depósito Automático de Itens",
    ["ITEM_DEPOSIT_ENABLE"] = "Ativar Depósito Automático de Itens",
    ["ITEM_DEPOSIT_ENABLE_DESC"] = "Deposita itens específicos no banco escolhido automaticamente ao abrir o banco.",
    ["ITEM_DEPOSIT_LIST"] = "Lista de Itens para Depósito Automático",
    ["ITEM_DEPOSIT_ADD_PROMPT"] = "Insira o ID do item ou shift-clique em um item para adicionar:",
    ["ITEM_DEPOSIT_WARBAND"] = "Bando de Guerra",
    ["ITEM_DEPOSIT_PERSONAL"] = "Pessoal",

    ["CLEAR"] = "Limpar",


    ["MINIMAP_TOOLTIP_HINT"] = "Clique para alternar as configurações",

    ["ADDON_CHAT_PREFIX"] = "|cFFFFD100Direct Deposit:|r",
    ["DEPOSIT_NOW"] = "Depositar Agora",

    ["TAB_KEYBINDS"] = "Atalhos",

    ["KEYBIND_SECTION"] = "Atalhos de Adição Rápida",
    ["KEYBIND_DESC"] = "Passe o cursor sobre qualquer item e pressione um atalho para adicioná-lo instantaneamente à lista de depósito. Atribua teclas em Menu do Jogo > Atalhos de Teclado > OneWoW Direct Deposit.",
    ["KEYBIND_ADD_PERSONAL"] = "Adicionar Item Sob o Cursor - Banco Pessoal",
    ["KEYBIND_ADD_WARBAND"] = "Adicionar Item Sob o Cursor - Banco do Bando de Guerra",
    ["KEYBIND_ADD_GUILD"] = "Adicionar Item Sob o Cursor - Banco da Guilda",
    ["KEYBIND_NO_ITEM"] = "Nenhum item encontrado - passe o cursor sobre um item primeiro.",

    ["WARBOUND_SECTION"] = "Depósito Automático do Bando de Guerra",
    ["WARBOUND_ENABLE"] = "Depositar Automaticamente Todos os Itens do Bando de Guerra",
    ["WARBOUND_ENABLE_DESC"] = "Ao abrir qualquer banco, deposita automaticamente todos os itens vinculados ao Bando de Guerra (vinculados à conta) das suas bolsas no Banco do Bando de Guerra. Itens que já estão na sua lista de depósito acima são excluídos.",
    ["WARBOUND_SWEEP_CHAT"] = "|cFF00FF00Depositado automaticamente|r |cFFFFFFFF%d item(ns) do Bando de Guerra|r no |cFF4A90E2Banco do Bando de Guerra|r",

    ["REAGENT_ENABLE"] = "Depositar automaticamente todos os reagentes",
    ["REAGENT_ENABLE_DESC"] = "Ao abrir o Banco do Bando de Guerra, deposita automaticamente os reagentes de profissão das suas bolsas no Banco do Bando de Guerra. Itens da lista de manter, que correspondem às palavras-chave ou que já estão na lista de depósito permanecem nas suas bolsas.",
    ["REAGENT_SWEEP_CHAT"] = "|cFF00FF00Depositado automaticamente|r |cFFFFFFFF%d reagente(s)|r no |cFF4A90E2Banco do Bando de Guerra|r",

    ["WARBOUND_EXCLUDE_KEYWORD_LABEL"] = "Manter por Palavra-Chave",
    ["WARBOUND_EXCLUDE_KEYWORD_DESC"] = "Itens que correspondem a esta expressão de palavra-chave são mantidos nas suas bolsas e nunca depositados automaticamente. Use palavras-chave como #potion, #flask, #elixir, #consumable, separadas por | para \"ou\". Exemplo: #potion | #flask",
    ["WARBOUND_EXCLUDE_KEYWORD_PLACEHOLDER"] = "ex.: #potion | #flask",
    ["WARBOUND_EXCLUDE_ITEMS_LABEL"] = "Manter Itens Específicos",
    ["WARBOUND_EXCLUDE_ITEMS_DESC"] = "Estes itens são sempre mantidos nas suas bolsas, inclusive itens vinculados ao Bando de Guerra e reagentes. Arraste um item aqui ou insira o ID do item.",

    ["TOOLTIP_SECTION"] = "Sobreposição de Dica",
    ["TOOLTIP_ENABLE"] = "Mostrar Status de Depósito nas Dicas",
    ["TOOLTIP_ENABLE_DESC"] = "Itens na fila para depósito mostrarão seu banco de destino na parte inferior da dica.",
    ["TOOLTIP_LABEL"] = "Depositando:",
    ["TOOLTIP_PERSONAL"] = "Pessoal",
    ["TOOLTIP_WARBAND"] = "Bando de Guerra",

    ["BINDING_HEADER_ONEWOW_DIRECTDEPOSIT"] = "|cFF00FF00OneWoW|r Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_TOGGLE"] = "Alternar Janela do Direct Deposit",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_DEPOSIT"] = "Depositar Itens Agora",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_PERSONAL"] = "Adição Rápida: Banco Pessoal",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_WARBAND"] = "Adição Rápida: Banco do Bando de Guerra",
    ["BINDING_NAME_ONEWOW_DIRECTDEPOSIT_ADD_GUILD"] = "Adição Rápida: Banco da Guilda",
    -- machine-drafted locale-ui keys
    ["WARBAND_EXCLUDE_RULE_LABEL"] = "Regra de exclusao do bando de guerra",
    ["MSG_FAILED_ADD_ITEM"] = "Falha ao adicionar item",
    ["MSG_ITEM_ALREADY_EXCLUDED"] = "Item ja excluido",
    ["MSG_ITEM_EXCLUDED"] = "Item excluido",
    ["MSG_INVALID_ITEM_OR_BANK"] = "ID de item ou tipo de banco invalido",
    ["MSG_ITEM_ALREADY_IN_LIST"] = "Item ja esta na lista",
    ["MSG_ITEM_ADDED"] = "Item adicionado",
    ["CHAT_GOLD_DEPOSITED"] = "|cFFE67E22Depositado|r %s em |cFF50C878%s|r",
    ["CHAT_GOLD_WITHDREW"] = "|cFF4A90E2Sacado|r %s de |cFF50C878%s|r",
    ["CHAT_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800Deposito ja em andamento. Use /dddeposit pause para parar.|r",
    ["CHAT_NO_ITEMS"] = "|cFFFF0000Nenhum item na lista de deposito.|r",
    ["CHAT_NO_BANK"] = "|cFFFF0000Nenhum banco esta aberto.|r",
    ["CHAT_START_MANUAL_DEPOSIT"] = "|cFF00FF00Iniciando deposito manual de %d pilha(s)...|r",
    ["CHAT_START_GUILD_DEPOSIT"] = "|cFF00FF00Iniciando deposito manual da guilda...|r",
    ["CHAT_GUILD_DEPOSIT_FAILED"] = "|cFFFF0000Nao foi possivel iniciar o deposito da guilda (fila ocupada ou banco fechado).|r",
    ["CHAT_GUILD_QUEUED"] = "|cFF00FF00%d movimento(s) da guilda na fila...|r",
    ["CHAT_ITEM_DEPOSITED"] = "|cFFE67E22Depositado|r |cFFFFFFFF%dx %s|r em %s",
    ["CHAT_CANNOT_DEPOSIT"] = "|cFFFF0000Nao e possivel depositar|r |cFFFFFFFF%s|r - %s",
    ["CHAT_DELETE_FAILED_NO_ID"] = "|cFFFF0000Falha ao excluir - sem itemID|r",
    ["CHAT_ITEM_NOT_IN_LIST"] = "|cFFFF0000Item nao encontrado na lista: %s|r",
    ["CHAT_DEPOSIT_COMPLETE"] = "|cFF00FF00Deposito concluido!|r",
    ["CHAT_DEPOSIT_SUCCESS_COUNT"] = "|cFFFFFFFFDepositados %d tipo(s) de item|r",
    ["CHAT_DEPOSIT_FAILED_COUNT"] = "|cFFFF0000Falha ao depositar %d tipo(s) de item|r",
    ["CHAT_DEPOSIT_PAUSED"] = "|cFFFF8800Deposito pausado.|r",
    ["CHAT_DEPOSIT_STOPPED"] = "|cFFFF0000Deposito parado.|r",
    ["CHAT_REMOVED_FROM"] = "|cFFFF8800Removido|r %s |cFFFFFFFFde|r %s",
    ["CHAT_MOVED_FROM_TO"] = "|cFF00FF00Movido|r %s |cFFFFFFFFde|r %s |cFFFFFFFFpara|r %s",
    ["CHAT_ADDED_TO"] = "|cFF00FF00Adicionado|r %s |cFFFFFFFFa|r %s",
    ["CHAT_NO_DEPOSIT_IN_PROGRESS"] = "|cFFFF8800Nenhum deposito em andamento.|r",
    ["CHAT_USAGE"] = "|cFFFF8800Uso: /1wdd | /1wdd deposit | /1wdd pause|stop|r",

})
