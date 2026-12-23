-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "ptBR", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "Sobreposições do OneWoW",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "Seletor de ícones",
    ["PICKER_BACKGROUNDS"] = "Planos de fundo",
    ["PICKER_FRAMES"] = "Molduras",
    ["PICKER_ICONS"] = "Ícones",
    ["PICKER_ADVANCED"] = "Controles avançados",
    ["PICKER_SPECIAL"] = "Opções especiais",
    ["PICKER_PRESETS"] = "Modelos predefinidos",
    ["PICKER_LINK"] = "Vincular ao modelo",
    ["PICKER_COPY"] = "Usar uma cópia",
    ["PICKER_LINK_HINT"] = "As alterações neste modelo se aplicam aos ícones vinculados. Ao editar o ícone, você cria uma cópia.",
    ["PICKER_SAVE_AS"] = "Salvar como",
    ["PICKER_DELETE_PROMPT"] = "Excluir este modelo salvo?",
    ["PICKER_DELETED_HINT"] = "Os ícones vinculados manterão a última aparência.",
    ["PICKER_NAME"] = "Nome do modelo",
    ["PICKER_FAVORITE_NAME"] = "Dê um nome ao favorito e pressione Enter ou clique em Salvar como.",
    ["PICKER_BAD_NAME"] = "Digite um nome que ainda não esteja em uso.",
    ["PICKER_BAD_IMPORT"] = "Código de modelo inválido.",
    ["PICKER_CODE"] = "Cole um código de modelo aqui.",
    ["PICKER_RESET_LAYER"] = "Redefinir camada",
    ["PICKER_RESET_ALL"] = "Redefinir tudo",
    ["PICKER_RESTORE"] = "Usar padrão",
    ["PICKER_NO_ICON"] = "Sem ícone",
    ["PICKER_NO_CUSTOM_ICON"] = "Sem ícone personalizado",
    ["PICKER_ORIGINAL"] = "Original",
    ["PICKER_TRANSPARENT"] = "Transparente",
    ["PICKER_CONTEXT"] = "Visualizar em",
    ["PICKER_NOTES"] = "Lista de notas",
    ["PICKER_ITEM"] = "Item na bolsa",
    ["PICKER_VISIBLE"] = "Visível",
    ["PICKER_THEME"] = "Tema",
    ["PICKER_QUALITY"] = "Qualidade do item",
    ["PICKER_NOTE_COLOR"] = "Cor da nota",
    ["PICKER_TIP_ORIGINAL"] = "Mantém as cores originais desta camada.",
    ["PICKER_TIP_CUSTOM"] = "Escolha uma tonalidade para esta camada. Clique na amostra de cor para alterá-la depois.",
    ["PICKER_TIP_THEME"] = "Usa a cor de destaque principal do tema. A cor muda junto com o tema.",
    ["PICKER_TIP_THEME2"] = "Usa a cor de destaque secundária do tema. A cor muda junto com o tema.",
    ["PICKER_TIP_CLASS"] = "Usa a cor da classe do personagem.",
    ["PICKER_TIP_QUALITY"] = "Usa a cor da qualidade do item.",
    ["PICKER_TIP_NOTE"] = "Usa a cor atribuída à nota.",
    ["PICKER_TIP_RARITY"] = "Usa a cor da raridade atual.",
    ["PICKER_TIP_FACTION"] = "Usa a cor da facção.",
    ["PICKER_ANGLE"] = "Rotação",
    ["PICKER_THICKNESS"] = "Espessura",
    ["PICKER_FLIP_X"] = "Inverter na horizontal",
    ["PICKER_FLIP_Y"] = "Inverter na vertical",
    ["PICKER_SHAPE"] = "Forma",
    ["PICKER_ADDITIVE"] = "Mesclagem aditiva",
    ["PICKER_PULSE"] = "Pulsação",
    ["PICKER_FADE"] = "Esmaecimento",
    ["PICKER_BOUNCE"] = "Salto",
    ["PICKER_SHAKE"] = "Tremor",
    ["PICKER_FLOAT"] = "Flutuação",
    ["PICKER_BREATHE"] = "Brilho pulsante",
    ["PICKER_ORBIT"] = "Órbita",
    ["PICKER_SPARKLE"] = "Faíscas",
    ["PICKER_SHIMMER"] = "Cintilação",
    ["PICKER_INTENSITY"] = "Intensidade",
    ["PICKER_REVERSE"] = "Inverter direção",
    ["PICKER_DELAY"] = "Intervalo de repetição (s)",
    ["PICKER_RECENT"] = "Usados recentemente",
    ["PICKER_ATLASES"] = "Atlas da Blizzard",
    ["PICKER_GAME"] = "Ícones do jogo",
    ["PICKER_GAME_ONLY"] = "Apenas ícones da Blizzard. Escolha um ícone do jogo ou digite o ID do arquivo correspondente.",
    ["PICKER_CREST_ONLY"] = "Escolha um brasão do OneWoW.",
    ["PICKER_INPUT"] = "Atlas, ID, caminho ou nome do arquivo",
    ["PICKER_CUSTOM_HELP"] = "Imagens personalizadas",
    ["PICKER_CUSTOM_STEPS"] = "Coloque uma imagem estática PNG, TGA ou BLP diretamente nesta pasta:\n%s\n\nNo campo inferior, digite o nome do arquivo com a extensão (por exemplo, MyIcon.png) e clique em %s.",
    ["PICKER_CUSTOM_SIZE"] = "Evite imagens animadas. Use arquivos pequenos e experimente 128x128 pixels. Imagens maiores ocupam mais memória ao serem carregadas.",
    ["PICKER_INVALID"] = "Imagem indisponível.",
    ["PICKER_EMPTY"] = "Nenhuma imagem correspondente.",
    ["PICKER_PRESET_GOLD"] = "Ouro lendário",
    ["PICKER_PRESET_RARE"] = "Inimigo raro",
    ["PICKER_PRESET_DANGER"] = "PNJ perigoso",
    ["PICKER_PRESET_QUEST"] = "Marcador de missão",
    ["PICKER_PRESET_TREASURE"] = "Baú do tesouro",
    ["PICKER_PRESET_NOTE"] = "Nota importante",
    ["PICKER_PRESET_COLLECT"] = "Colecionável faltando",
    ["PICKER_PRESET_UPGRADE"] = "Melhoria de equipamento",
    ["PICKER_ARTWORK"] = "Imagem",
    ["PICKER_LAYERS"] = "Camadas",
    ["PICKER_LAYER"] = "Camada",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "Teste de interface",
    ["DEBUG_PANEL_TITLE"] = "Depuração",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "Ícone sob o cursor",
    ["DEBUG_ICON_WATCH_TIP"] = "Passe o cursor sobre um ícone do OneWoW. Um clique copia o caminho da mídia. Clique direito ou Escape encerra.",
    ["DEBUG_ICON_NONE"] = "Nenhum ícone do OneWoW",
    ["DEBUG_ICON_MISSING"] = "Ausente: %s",
    ["DEBUG_MISSING_PINK"] = "Midia OneWoW ausente em rosa",
    ["DEBUG_MISSING_PINK_TIP"] = "Pinta de rosa um arquivo de midia OneWoW ausente. Os outros addons ficam como estao. Desligado ate voce ligar.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Revisao do designer de icones",
    ["DEBUG_IDR_HINT"] = "Clique em uma linha para abrir essa tela.",
    ["DEBUG_IDR_UNMARKED"] = "Sem marca",
    ["DEBUG_IDR_COUNTS"] = "%d manter, %d excluir, %d sem marca",
    ["DEBUG_IDR_FILTER_ALL"] = "Todos os locais",
    ["DEBUG_IDR_LOC_TODO"] = "Linha da lista",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Propriedades da nota",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Menu do cabecalho da secao",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Menu da linha do passo",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Sobreposicao do usuario",
    ["DEBUG_IDR_LOC_SECTION"] = "Secao",
    ["DEBUG_IDR_LOC_GROUP"] = "Icone de grupo",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Define o icone do atalho de busca selecionado",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Abre um designer de icones avulso sem alvo",
    ["DEBUG_IDR_DOES_NOTE"] = "Define o icone dessa nota",
    ["DEBUG_IDR_DOES_TODO"] = "Define o icone de um item da lista",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Define o icone de uma categoria",
    ["DEBUG_IDR_DOES_PIN"] = "Define a aparencia desse pin",
    ["DEBUG_IDR_DOES_PACK"] = "Define a aparencia compartilhada de um pacote de pins",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Define o icone dessa lista",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Define o icone dessa secao",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Define o icone desse passo",
    ["DEBUG_IDR_DOES_CURSOR"] = "Define essa aparencia do cursor",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Define esse icone de sobreposicao",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Abre o seletor de um unico icone nas janelas de icone da Blizzard",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Define esse icone de secao",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Define esse icone de categoria",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Define esse icone de grupo",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Escolhe o icone da aba do banco",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Define esse icone de envio",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Define esse icone de lista",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Define o icone desse grupo de farm",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Selecione um atalho e use o link Designer de icones.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Clique em Adicionar nota para ver o botao Designer de icones.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Abra as propriedades da nota para ver o botao Designer de icones.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Clique em Gerenciar categorias para ver os icones de categoria.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins esta desligado. Ligue para revisar este local.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Abra um pacote de pins e depois Aparencia do pacote.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Clique com o botao direito na linha ou celula desta entrada.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Clique em Editar na lista selecionada.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Clique em Editar numa secao.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Clique em Editar num passo.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Selecione Sobreposicao de melhoria de equipamento.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Selecione uma sobreposicao do usuario.",
    ["DEBUG_IDR_HINT_MACROS"] = "Abra um seletor de icone de macro para ver o botao Designer de icones.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Selecione uma categoria e defina Agrupar por como algo diferente de nenhum.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Clique com o botao direito numa aba do banco e depois clique no icone da aba.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Selecione um envio.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Clique com o botao direito em uma lista, depois Icone da lista.",
    ["DEBUG_IDR_HINT_FARM"] = "Clique com o botao direito no cabecalho de um grupo de farm.",
    ["UITEST_CORE"] = "Núcleo",
    ["UITEST_SCREENS"] = "Telas",
    ["UITEST_POPUPS"] = "Janelas",
    ["UITEST_CONFIRMS"] = "Confirmações",
    ["UITEST_CAT_MAIN"] = "Principal",
    ["UITEST_CAT_DIALOGS"] = "Diálogos",
    ["UITEST_CAT_CONFIRMATIONS"] = "Confirmações",
    ["UITEST_CAT_BUTTONS"] = "Botões",
    ["UITEST_CAT_CONTROLS"] = "Controles",
    ["UITEST_BUTTON_VIEW"] = "Visual do botão",
    ["UITEST_CONTROL_VIEW"] = "Visual do controle",
    ["UITEST_PREVIEW_LANG"] = "Idioma do teste",
    ["UITEST_HINT"] = "Diálogos e confirmações abrem a janela real. Os botões delas só fecham. As linhas de botão e controle mostram o controle do addon. Elas não aceitam um clique.",
    ["UITEST_COPY_LINK"] = "Copiar link",
    ["UITEST_COPY_TEXT"] = "Copiar texto",
    ["UITEST_PASTE"] = "Colar",
    ["UITEST_AUCTIONATOR"] = "Aviso do Auctionator",
    ["UITEST_TSM"] = "Aviso do TSM",
    ["UITEST_CATALOG_REPORT"] = "Relatório do catálogo",
    ["UITEST_DELETE_ROLE"] = "Excluir função",
    ["UITEST_DELETE_SHORTCUT"] = "Excluir atalho",
    ["UITEST_SAMPLE"] = "Exemplo",
    ["UITEST_TOAST"] = "Alerta",
    ["UITEST_TOAST_INSTANCE"] = "Alerta de instancia",
    ["POPUP_TRIM"] = "Borda de destaque nos pop-ups",
    ["DROP_SHADOW"] = "Sombras",
    ["TITLE_BAR_FILL"] = "Preenchimento da barra de título",
    ["TITLE_BAR"] = "Barra de título",
    ["TITLE_BAR_NORMAL"] = "Normal",
    ["TITLE_BAR_THIN"] = "Fina",
    ["HUB_NAV"] = "Navegação",
    ["HUB_NAV_DESC"] = "Menus ou abas no topo da janela.",
    ["HUB_NAV_DROPDOWNS"] = "Menus",
    ["HUB_NAV_TABS"] = "Abas",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "Não é possível carregar esse addon durante o combate - tente novamente após o combate terminar.",
    ["LOAD_FAIL_OPTED_OUT"] = "Esse addon está desativado de forma suave para este personagem - ative-o primeiro em Gerenciar funcionalidades.",
    ["LOAD_FAIL_UNKNOWN"] = "Não foi possível carregar esse addon.",

    ["HOME_TAB"] = "Início",
    ["SEARCH_NO_RESULTS"] = "Nenhum ajuste ou recurso correspondente.",
    ["PROFILES_SUBTAB"] = "Perfis",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "Ajustes de interface e addons",
    ["PROFILES_SETTINGS_DESC"] = "Salva o tema, o idioma, as sobreposicoes, o portal e todos os interruptores de QoL do OneWoW. Exporte para compartilhar ou importe de outro jogador.",
    ["PROFILES_NAME"] = "Nome do perfil",
    ["PROFILES_SAVE"] = "Salvar perfil",
    ["PROFILES_IMPORT_PROFILE"] = "Importar perfil",
    ["PROFILES_IMPORT"] = "Importar",
    ["PROFILES_EMPTY"] = "Nenhum perfil ainda. Salve um acima.",
    ["PROFILES_DEFAULT_BADGE"] = "Padrao da conta - atualiza sozinho",
    ["PROFILES_ACTIVE"] = "Ativo",
    ["PROFILES_UPDATED"] = "Atualizado: %s",
    ["PROFILES_SAVED_AT"] = "Salvo: %s",
    ["PROFILES_CORE"] = "Nucleo",
    ["PROFILES_CORE_DETAIL"] = "Nucleo (%s)",
    ["PROFILES_QOL"] = "QoL (%d modulos)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Exportar",
    ["PROFILES_LOAD"] = "Carregar",
    ["PROFILES_RESTORE_NOW"] = "Restaurar agora",
    ["PROFILES_SELECT_ALL"] = "Selecionar tudo",
    ["PROFILES_DELETE_TITLE"] = "Excluir perfil",
    ["PROFILES_DELETE_MSG"] = "Excluir o perfil de ajustes %s? Isso nao pode ser desfeito.",
    ["PROFILES_NAME_EMPTY"] = "O nome do perfil nao pode ficar vazio.",
    ["PROFILES_NAME_RESERVED"] = "O nome %s e reservado.",
    ["PROFILES_SAVED_OK"] = "Perfil de ajustes salvo: %s",
    ["PROFILES_IMPORTED_OK"] = "Perfil de ajustes importado: %s",
    ["PROFILES_IMPORT_FAIL"] = "Falha ao importar: %s",
    ["PROFILES_EXPORT_TITLE"] = "Exportar perfil: %s",
    ["PROFILES_EXPORT_HINT"] = "Selecione tudo e copie (Ctrl+A, Ctrl+C) para compartilhar este perfil:",
    ["PROFILES_EXPORT_FILE"] = "-- Perfil de ajustes do OneWoW\n-- Versão: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "Importar perfil de ajustes de interface e addons",
    ["PROFILES_IMPORT_HINT"] = "Cole os dados exportados abaixo e clique em Importar:",
    ["PROFILES_ERR_EMPTY"] = "Entrada vazia",
    ["PROFILES_ERR_PARSE"] = "Erro de leitura",
    ["PROFILES_ERR_EXEC"] = "Erro de execucao",
    ["PROFILES_ERR_FORMAT"] = "Formato invalido",
    ["PROFILES_ERR_UNKNOWN"] = "Erro desconhecido",
    ["PROFILES_IMPORTED_NAME"] = "Importado",
    ["PROFILES_IMPORTED_DEFAULT"] = "Padrao importado",
    ["PROFILES_CHAR_TITLE"] = "Backup do personagem",
    ["PROFILES_CHAR_DESC"] = "Guarda a configuracao completa do personagem: teclas, macros, ajustes do jogo, addons ativos e dados do OneWoW. Exporte para restaurar em um alt ou compartilhar.",
    ["PROFILES_CHAR_KEYBINDS"] = "Teclas",
    ["PROFILES_CHAR_ACC_MACROS"] = "Macros da conta",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Macros do personagem",
    ["PROFILES_CHAR_GAME"] = "Ajustes do jogo",
    ["PROFILES_CHAR_ADDON_SET"] = "Conjunto de addons",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Ajustes de addons",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Nenhum perfil de personagem ainda.",
    ["PROFILES_CHAR_SAVED_BY"] = "Salvo por %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Teclas (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Macros da conta (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Macros do personagem (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Addons (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Ajustes de addons (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Restaurar",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Excluir perfil de personagem",
    ["PROFILES_CHAR_DELETE_MSG"] = "Excluir o perfil de personagem %s? Isso nao pode ser desfeito.",
    ["PROFILES_CHAR_SAVED_OK"] = "Perfil de personagem salvo: %s",
    ["PROFILES_CHAR_DELETED"] = "Perfil de personagem excluido: %s",
    ["PROFILES_CHAR_RESTORED"] = "Perfil de personagem restaurado: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "E preciso recarregar a interface para aplicar as mudancas.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Recarga necessaria",
    ["PROFILES_CHAR_RELOAD_MSG"] = "E preciso recarregar a interface para aplicar os ajustes restaurados. Recarregar agora?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Recarregar agora",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Restaurar perfil: %s",
    ["PROFILES_CHAR_SELECT"] = "Escolha o que restaurar:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Selecione tudo e copie (Ctrl+A, Ctrl+C) para compartilhar este perfil:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- Perfil de personagem do OneWoW\n-- Versão: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Importar perfil de personagem",
    ["PROFILES_CHAR_IMPORTED"] = "Perfil de personagem importado: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Limite de macros atingido, ignorado: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Falta o nome do perfil",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d teclas",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d macros da conta",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d macros do personagem",
    ["PROFILES_CHAR_N_GAME"] = "%d ajustes do jogo",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d mudancas no conjunto de addons",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d ajustes de addons",
    ["MANAGE_FEATURES_SUBTAB"] = "Gerenciar funcionalidades",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Funções e alts",
    ["ROLES_ALTS_TITLE"] = "Funções e alts",
    ["ROLES_ALTS_DESC"] = "Crie funções (como Artesãos ou Mains), atribua personagens e gerencie quais o OneWoW acompanha. As funções permitem que as dicas mostrem informações de alt apenas dos personagens que você quer.",
    ["ROLES_ALTS_NEED_AT"] = "Funções e alts exigem OneWoW AltTracker.",
    ["ROLES_ALTS_INSTALL"] = "Instalar",
    ["ROLES_SECTION"] = "Funções",
    ["ROLES_SECTION_DESC"] = "Agrupe seus personagens em funções nomeadas. Um personagem pode pertencer a várias funções. Dicas com escopo de alt podem usar essas funções.",
    ["ROLE_PRIORITY_DESC"] = "Em \"Gerenciar funcionalidades\", vale a primeira função que definir cada funcionalidade. As escolhas do personagem têm prioridade sobre as funções.",
    ["ROLE_MOVE_UP"] = "Mover função para cima",
    ["ROLE_MOVE_DOWN"] = "Mover função para baixo",
    ["ROLES_NEW_BTN"] = "+ Nova função",
    ["ROLES_NONE"] = "Nenhuma função ainda. Crie uma para começar.",
    ["ROLES_MEMBER_COUNT"] = "%d personagem(ns)",
    ["ROLES_ASSIGN_BTN"] = "Atribuir",
    ["ROLES_NEW_TITLE"] = "Nova função",
    ["ROLES_RENAME_TITLE"] = "Renomear função",
    ["ROLES_NAME_LABEL"] = "Nome da função",
    ["ROLES_DELETE_CONFIRM"] = "Excluir a função \"%s\"? Os personagens mantêm os dados; apenas o agrupamento por função é removido.",
    ["ROLES_ASSIGN_NONE"] = "Nenhum personagem encontrado.",
    ["CHAR_LIST_TITLE"] = "Listas de personagens",
    ["CHAR_LIST_DESC"] = "Escolha o que exibir ao selecionar personagens no OneWoW. Os nomes sempre aparecem. Para nomes iguais, o reino também aparece. Membros da guilda só aparecem onde você pode selecionar outros jogadores.",
    ["CHAR_LIST_GUILD"] = "Incluir membros da guilda",
    ["CHAR_LIST_COLOR"] = "Usar cores de classes nas listas",
    ["CHAR_LIST_REALM"] = "Mostrar reino",
    ["CHAR_LIST_LEVEL"] = "Mostrar nível",
    ["CHAR_LIST_RANK"] = "Mostrar posto na guilda",
    ["CHARS_SECTION"] = "Personagens",
    ["CHARS_SECTION_DESC"] = "Cada personagem do qual o OneWoW tem dados. Selecione personagens excluídos ou renomeados no jogo e remova-os de todos os bancos de dados do OneWoW. A interface será recarregada após a remoção.",
    ["CHARS_NEED_ALTTRACKER"] = "Carregue o AltTracker para ver e gerenciar seus personagens.",
    ["CHARS_REMOVE_BTN"] = "Remover selecionados",
    ["CHARS_COUNT"] = "%d personagens encontrados em todos os bancos",
    ["CHARS_NONE"] = "Nenhum personagem encontrado em nenhum banco.",
    ["CHARS_ROLES_LABEL"] = "Funções:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Confirmar remoção",
    ["CHARS_REMOVE_CONFIRM"] = "Excluir permanentemente %d personagem(ns) de TODOS os bancos do OneWoW?\n\n|cFFFF6666%s|r\n\nIsso não pode ser desfeito. A interface será recarregada.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Nenhum personagem selecionado.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Funções de personagem, filtro de alt nas dicas e remoção de personagens excluídos dos bancos do OneWoW são gerenciados em Configurações / %s.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Abrir Funções e alts",
    ["HOME_STANDALONE_ADDONS"] = "Addons independentes",
    ["HOME_STATUS_NOT_FOUND"] = "Não encontrado",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Ativar em",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Esta visão combina dados de vários complementos. Ative qualquer uma das fontes abaixo em Gerenciar funcionalidades para ver itens.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "Em breve",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Clique para alternar o OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "%d módulos carregados",
    ["MINIMAP_RIGHT_CLICK"] = "Clique direito para opções",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Pressione Ctrl+C para copiar",
    ["COPYPASTE_HINT_COPY_MAC"] = "Pressione Cmd+C para copiar",

    ["WIZARD_TITLE"] = "Bem-vindo ao OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Aplicar a:",
    ["MANAGE_SCOPE_ALL"] = "Todos os personagens",
    ["MANAGE_INHERIT"] = "Restaurar ajustes herdados",
    ["MANAGE_CUSTOMIZED"] = "Personalizado",
    ["MANAGE_ROLE_PREFIX"] = "Função: %s",
    ["MANAGE_OFFLINE_HINT"] = "As escolhas salvas entram em vigor no próximo login. Os AddOns desativados no WoW precisam ser ativados na lista de AddOns.",
    ["MANAGE_SCOPE_HELP"] = "Os personagens herdam os ajustes primeiro das funções e depois de \"Todos os personagens\". Se escolher \"Restaurar ajustes herdados\", você recuperará esses ajustes ao aplicar as alterações.",
    ["MANAGE_RESET_PENDING"] = "Os ajustes herdados serão restaurados quando você aplicar as alterações.",
    ["MANAGE_ROLE_MISSING"] = "Esta função foi excluída. Selecione outro alvo.",
    ["MANAGE_CURRENT"] = "%s (atual)",
    ["MANAGE_KEEP_EDITS"] = "Transferir apenas as alterações não salvas para a nova seleção ou descartá-las?",
    ["MANAGE_ROLE_HINT"] = "Esta função tem prioridade sobre \"Todos os personagens\". As funções de prioridade mais alta e as escolhas individuais ainda prevalecem. As alterações entram em vigor no próximo login.",
    ["MANAGE_ACCOUNT_HINT"] = "Estes são os ajustes padrão para todos os personagens. Os ajustes específicos de cada função e personagem são mantidos.",
    ["WIZARD_HERO_TITLE"] = "Monte sua configuração do OneWoW",
    ["WIZARD_HERO_SUBTITLE"] = "Escolha os addons que você realmente usa. O OneWoW gerencia os módulos de dados de apoio.",
    ["WIZARD_HERO_DESC"] = "Comece com uma predefinição e depois ajuste cada cartão de funcionalidade. Os addons desmarcados ficam totalmente desativados após recarregar, então não usam memória, CPU nem SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Assistente de configuração inteligente",
    ["WIZARD_PRESET_MINIMAL"] = "Mínimo",
    ["WIZARD_PRESET_MANUAL"] = "Manual",
    ["WIZARD_APPLY_TOOLTIP"] = "Aplicar sem recarregar. Reativar uma funcionalidade desativada de forma suave a carrega agora. As funcionalidades desmarcadas param de carregar na sua próxima recarga ou login.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Use Aplicar e recarregar: reativar um addon desativado na lista de addons do WoW requer uma recarga.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "Nenhuma alteração pendente para aplicar.",
    ["WIZARD_APPLY_RELOAD"] = "Aplicar e recarregar",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Grava as alterações na lista de addons do WoW e recarrega agora. Use isto para desativar completamente uma funcionalidade na lista do WoW, ou para reativar uma que esteja desativada lá.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "Não é preciso recarregar. Use Aplicar ou o botão Carregar addon de cada linha para ativar/desativar de forma suave.",
    ["WIZARD_LOAD_ADDON"] = "Carregar addon",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Carregar esta funcionalidade agora, sem recarregar.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Carregar addons de dados",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Carregar esta funcionalidade e seus addons de dados selecionados agora, sem recarregar.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "Não mostrar novamente",
    ["WIZARD_GROUP_FEATURES"] = "Funcionalidades principais",
    ["WIZARD_SUMMARY_SELECTED"] = "Addons selecionados",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Módulos de dados",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "Banco de missões e acompanhamento de conclusão para esta expansão e a anterior.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Dados de missões de Classic a Dragonflight. Carrega ao consultar expansões antigas, buscar todas as missões ou ver recompensas.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "PNJs, lojas, encontros e detalhes de venda na busca de itens.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Nomes e identidade de itens para busca de itens, saque do diario, vendedores e receitas.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Lugares, PNJs, missoes, itens e pinos do mapa desta expansao. Abrir uma aba do Catalog carrega esses dados. Desmarque um topico para pular.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Linhas do Catalog sem expansao. Elas vao para uma expansao quando soubermos qual e.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Desativar o arquivo de missões",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "No Catalog:\n• Missões de Classic a Dragonflight faltam na aba de missões, na busca e nas recompensas do Item Search\n\nEsta expansão e a anterior continuam no pacote de missões.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Desativar Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "O proprio Catalog:\n• Todas as abas do Catalog vazias\n• Nenhum dado de expansao, Outros ou profissoes e carregado\n\nEm outros lugares:\n• Os cards de zona de ESC e AFK nao tem dados de zona ou masmorra\n• Tooltips de item nao mostram drop, vendedor, missao ou receita\n• O painel de profissoes do QoL nao tem receitas do Catalog\n• Deteccao de craft, pedidos e seletor de receitas da ShoppingList ficam vazios\n• Locais de profissao e receitas do AltTracker ficam limitados\n\nUse Aplicar e recarregar para tirar o Catalog da memoria se ele ja carregou nesta sessao.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Desativar o banco de itens",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "No Catalog:\n• Nomes e linhas da busca de itens ficam mais vazios\n• Saque do diario, estoque de vendedores e receitas perdem os nomes de item incluidos ate o preenchimento ao vivo\n\nEm outros lugares:\n• O rastreador de itens do QoL e outras telas que juntam a identidade do item esperam os nomes ao vivo",
    ["WIZARD_SUMMARY_RELOAD"] = "Estado de recarga",
    ["WIZARD_SUMMARY_PENDING"] = "Alterações pendentes",
    ["WIZARD_RELOAD_TEXT"] = "Seleção de funcionalidades salva. Recarregar a interface para aplicar?",
    ["WIZARD_RELOAD_NOW"] = "Recarregar agora",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Painel multipersonagem para progresso, ouro, profissões, banco, leilões e bloqueios.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Enciclopedia da suite: diarios, PNJs, profissoes, missoes, origens de itens, colecionaveis e moradia. Outras janelas do OneWoW tambem usam estes dados.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Faça anotações sobre personagens, jogadores, PNJs, zonas, itens e OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Marcos no mapa-mundi e no minimapa. Desativa a aba, os icones e os menus de adicionar. Os alfinetes salvos permanecem.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Crie listas de acompanhamento personalizadas, guias, diárias, semanais e tarefas.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Pacote de funcionalidades para saque automático, conserto automático, coordenadas, montarias, painéis e ajustes de interface.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Interface unificada de bolsas, banco e banco de guilda com categorias, ordenação e importações.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Listas de compras e materiais de criação que levam em conta profissões e o inventário dos alts.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Automatiza a movimentação de ouro e itens entre seu personagem e o banco do Bando de Guerra.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Substitui a caixa de correio com coleta seletiva, catálogo de endereços e remessas logísticas para alts.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Utilitários de desenvolvimento para inspeção de quadros, eventos, erros, variáveis globais e navegação no atlas.",

    ["HOME_COMMAND_OPTIONS"] = "Opções de comandos",
    ["HOME_SUMMARY_FORMAT"] = "%d addons carregados | %d precisam de atenção",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d addons carregados | %d precisa de atenção",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s está ativado, mas não carregado. Carregue em Gerenciar recursos.",
    ["HOME_ATTENTION_RELOAD"] = "%s está ativado. Você tem alterações e precisa recarregar a interface para aplicá-las.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s está em execução sem %s. Alguns recursos são limitados - veja Gerenciar recursos.",
    ["HOME_ATTENTION_BROKEN"] = "%s não pode ser carregado: %s",
    ["HOME_ATTENTION_DISMISS"] = "Dispensar",
    ["HOME_NOT_INSTALLED"] = "Não instalado",
    ["FEATURE_GET_MISSING"] = "%s não está instalado. Copie o link do CurseForge, instale e recarregue a interface.",
    ["FEATURE_GET_PACK_MISSING"] = "%s não está instalado. Ele vem com %s. Copie o link do CurseForge, instale e recarregue a interface.",
    ["FEATURE_GET_DISABLED"] = "%s está instalado, mas desligado. Ative para usar.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s está desativado na lista de addons. Ative e recarregue a interface. Você também pode copiar o link do CurseForge para reinstalar.",
    ["FEATURE_GET_NOT_LOADED"] = "%s está ativado, mas não carregado. Carregue agora.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s não pode ser carregado: %s",
    ["FEATURE_GET_LINKS"] = "Links",
    ["FEATURE_GET_COPY"] = "Copiar",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Ainda sem link",
    ["FEATURE_GET_RELOAD_HINT"] = "Copie um link abaixo, instale o addon e recarregue a interface.",
    ["HOME_WHATS_NEW"] = "Novidades",
    ["WHATS_NEW_TITLE"] = "Novidades - %s",
    ["WHATS_NEW_DONT_SHOW"] = "Não mostrar de novo até que um addon seja atualizado",
    ["WHATS_NEW_NO_NOTES"] = "Nenhuma nota para esta versão.",
    ["WHATS_NEW_UPDATED"] = "Atualizado",
    ["WHATS_NEW_FOOTER"] = "A lista acima traz cada alteração deste addon. O botão Notas de lançamento abre a cópia na wiki.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Notas de lançamento",
    ["WHATS_NEW_H_HOME_BODY"] = "\"Precisa de atenção\" no Início lista só problemas reais (versão diferente, falhas de carga, pacotes de dados ausentes) - não recursos que você desativou de propósito. Você pode dispensar os não críticos.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Comandos de barra",
    ["WHATS_NEW_H_SLASH_BODY"] = "Alguns comandos mudaram. Se você usava os nomes antigos em macros, atualize-os. Barra de bolsas: /1wbb. Copiar texto: /1wcopytext ou /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Busca do hub",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Digite na caixa de busca da barra de título do OneWoW para ir a um ajuste, recurso ou janela. Perguntas curtas funcionam: tente popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Configurações",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "Controles Ligado/Desligado são um único botão que mostra o estado (verde suave Ligado, Desligado atenuado com texto vermelho). As linhas colocam título e descrição à esquerda e Ligado/Desligado à direita - em Bags, recursos QoL, tooltips e mais.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Portais",
    ["WHATS_NEW_H_PORTALS_BODY"] = "Os Portais ESC mantêm o menu da temporada 1 e adicionam uma fileira da temporada 2 que você pode mostrar ou ocultar. Os teletransportes de masmorra da Temporada 2 de Midnight estão incluídos. Portais desconhecidos podem aparecer esmaecidos, e você pode redimensionar os ícones ESC nas Configurações ou com o menu aberto.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Dicas",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "O Rastreador de itens não lista mais missões ocultas ou internas em Onde conseguir, e não mostra mais IDs de missão ou conquista nessas linhas. Se o Catalog está ativo mas esses dados não estão na memória, aparece Dados do catalogo nao carregados.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "As receitas de profissao estao atuais do Classico ate Midnight (patch 12.1), com materiais, graus de pericia e onde aprender uma receita quando sabemos. Os nomes seguem o idioma do jogo. Quantidades tenho/preciso, Em maos e Tenho materiais ainda valem quando Storage esta disponivel.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "As missoes carregam com cada expansao que voce liga. As listas de Classico ate Midnight (patch 12.1) tem os pinos e o texto que temos. Abrir uma missao, mudar expansao ou filtros de conclusao, falar com dadores de missao e entregar recompensas nao trava mais. Clique o nome de quem inicia ou entrega para abrir essa pessoa nos PNJs do Catalog. Uma missao que voce pega e que nao enviamos e salva.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "A aba Vendors lista as lojas de Classic ate Midnight antes de voce visita-las. Nomes, zonas e nomes de itens preenchem enquanto voce olha, e o preco em ouro aparece nos itens de loja normais. Lojas de moradia, intendente, JxJ, guilda e imersoes vem com um tipo. Abrir um mercador ainda preenche o resto. Filtre por expansao, zona, moeda ou tipo.",
    ["WHATS_NEW_H_MAIL_BODY"] = "Na caixa de correio, WoW UI / One UI alterna para a caixa de correio WoW padrão e volta sem desativar Correio. WoW UI ignora a coleta automática e o envio automático de remessas. /1wmail ou o minimapa volta para One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Montaria automática",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Montaria automática pausa em combate e em outras situações com auras restritas, detecta furtividade sem varrer bônus secretos e não dá mais erro quando os dados de aura estão restritos. As dicas de Montarias dos jogadores usam a mesma proteção.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "O saque do Journal coincide com o Guia da aventura. Cartoes de Mundo listam chefes mundiais e raros mundiais, cada um com o proprio saque, mais as conquistas Explorar e Aventureiro da expansao. O tipo de instancia tambem lista Zonas e Cidades. O hub de Mundo continua a lista completa; um pino em um raro, chefe ou conquista abre o cartao do local quando a zona e conhecida. Cidades e zonas externas de todas as expansoes vêm com o Journal. Os cartoes mostram chefes, raros, itens e conquistas. Um item que cai de varios raros aparece em cada um. Extras com chefe ou raro conhecido vao para esse encontro; o resto fica em Saque geral. Icones de fonte marcam Guia ou dados OneWoW. Quando o AllTheThings esta carregado, o Journal mostra ATT detectado e pode adicionar o que ele tiver ao vivo. Imersoes continuam em The War Within e Midnight, com Imersoes Abundantes. Abrir o Journal e os cartoes nao trava mais.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "Em Configurações de Bolsas >> Geral, você pode substituir independentemente Bolsas, Banco (pessoal e Bando de Guerra juntos) e Banco da guilda. Pesquise #disenchantable (#de) para itens que podem ser desencantados, e #midnights1 / #midnights2 para equipamento da Temporada 1 e 2 de Midnight.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Pedidos de criacao",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Voce fornece mostra os reagentes que você já tem. Marque Mostrar so os materiais que ainda preciso para ocultá-los. A coluna Ouro pode mostrar somente ouro. Passe o mouse sobre uma linha para ver prata e cobre. A opção fica em Colunas.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Navegador de ícones",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "Os Recursos de QoL incluem o Navegador de ícones. Pesquise e filtre ícones ao escolher o de uma macro, aba do banco, aba do banco da guilda, conjunto de equipamento ou traje de transmogrificação.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Raides de Progresso contam chefes pelos vinculos de raide e pelo Guia da aventura. A Gruta Marejante inclui o abate Mundo semanal. As colunas Mitica+ usam os mapas desta temporada, entao as melhores runs aparecem sem bater nomes em ingles.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Começar uma luta contra um chefe em uma masmorra ou raide antiga não gera mais erro.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "A seta de rota no QoL escolhe para onde um clique envia uma coordenada: o pino do mapa da Blizzard, ou o TomTom quando esse addon está ativo. TomTom mostra Não detectado até estar carregado. A mesma escolha cobre passos de rastreadores, OneWay Pins, vendedores, NPCs e a pedra de regresso.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Novo recurso - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Salve bancos, mesas de profissao, vendedores e qualquer outro marco. Os alfinetes ficam no mapa-mundi e no minimapa com seus icones. Abra Notes >> OneWay Pins, ou o botao de alfinete OneWoW no mapa-mundi. Clique com o botao direito no seu proprio quadro de unidade para soltar um alfinete aos seus pes, ou no quadro de qualquer PNJ para prende-lo. Encontrar local busca PNJs numa zona. Mostrar lista de alfinetes na zona (ligada por padrao) abre uma lista dos alfinetes com Mostrar na janela fixada. Sem alfinetes, sem lista. A lista funciona sem uma nota. Arraste a lista para salvar sua posição ou passe o mouse sobre ela e escolha Encaixar nas notas da zona para acompanhar uma nota fixada. As animacoes de alfinetes no minimapa vem desativadas por padrao. Ligue ou desligue OneWay Pins em Gerenciar funcionalidades em Notes. Mapa, clique e tamanho ficam no painel de configuracoes de OneWay Pins. Desligue o menu de clique no mapa nesse painel se nao quiser clique no mapa. Ligado, adicionar usa Ctrl-Direito por padrao.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Pacotes de pins",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Agrupe OneWay Pins em um pacote. Uma linha na aba Pins representa o grupo inteiro. Pacotes importados se editam como os que você criou: adicione, exclua, renomeie e reordene. Clique com o botão direito em um pin ou pacote para mais ações. Desative um pacote para esconder todos os pins dele no mapa. Defina o visual do pacote, ou dê a um pin o próprio ícone, fundo e efeito. Importe ou exporte uma string, ou envie um pin para um pacote.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Banco de dados atualizado",
    ["WHATS_NEW_H_DATABASE_BODY"] = "Home e Gerenciar recursos listam os dados do Catalog por expansao, mais Outros e Profissoes. Ative uma expansao para usa-la em todas as abas do Catalog. Abrir Zonas, PNJs, Missoes ou Busca de itens carrega esses dados. Desmarque um topico sob uma expansao se essa aba deve pular.",
    ["WHATS_NEW_H_ESC_TITLE"] = "Menu ESC",
    ["WHATS_NEW_H_ESC_BODY"] = "O ESC agora mostra Cartao de personagem, Cartao de zona e Portais. Correio, durabilidade e avisos de leilao ficam no cartao de personagem: passe o mouse para detalhes, clique para abrir. O cartao de zona mantem os icones de Alerta de item; passe o mouse em Notas para a nota da zona. Se o Catalogo de zonas nao estiver carregado, o cartao avisa: clique esquerdo ainda abre essa zona, clique direito carrega o pacote e atualiza o cartao. AFK e os alertas de instancia usam a mesma nota. Alertas e o bloco extra de notas da zona sairam.",
    ["WHATS_NEW_H_AFK_TITLE"] = "Painel AFK",
    ["WHATS_NEW_H_AFK_BODY"] = "Seu personagem na tela AFK fica no vão do meio e não cobre mais os cartões de Personagem, Zona ou Info. As semanais de Encantamento, Mineração, Herborismo e Esfolamento aparecem como concluídas depois que você as entrega.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Colecionaveis e moradia",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "O Catalog tem as abas Colecionaveis e Moradia ao lado da Busca de itens. Colecionaveis lista transmog., montarias, mascotes e brinquedos com o status de colecao. Moradia lista decoracao e quantidades possuidas. Clique num vendedor, drop ou missao para abrir essa aba do Catalog.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Catalogo - PNJs",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "A aba PNJs do Catalogo lista lojas, instrutores, doadores de missao, raros e chefes. Os cards de encontro mostram tipo, missao de abate, missoes relacionadas, saque e local. Clique numa missao, Ver saque ou um local para abrir Missoes, Zonas ou o mapa.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Lista de compras - Farm",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "A lista de compras agora tem uma aba de Farm: uma lista da conta agrupada por onde conseguir o item. Um aviso de vendedor e a busca na Casa de Leiloes mostram quando voce pode comprar em vez de farmar. A intencao Farm em Colecionaveis das Notes adiciona o item quando conseguimos resolver o ID.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "O Correio e a Lista de compras mostram a mesma lista de remessas rápidas e avançadas. Você pode criar e editar os dois tipos em ambos os lugares. Por padrão, as novas remessas rápidas aguardam sua revisão na caixa de correio do OneWoW. Selecione Atividade >> Processar para enviá-las.",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Coletor de botoes do minimapa",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "A fileira do minimapa OneWoW pode adicionar botoes de Mail, Settings e Portals. Ligue ou desligue cada um nas configuracoes do coletor. Clique com o botao direito no icone OneWoW tambem oferece Abrir Mail quando Mail esta carregado.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Aviso de atualizacao",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Se alguem perto de voce tiver uma OneWoW mais recente, uma linha no chat, uma janela e Inicio > Precisa de atencao avisam. Baixe no CurseForge ou onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Voltar e avancar",
    ["WHATS_NEW_H_NAV_BODY"] = "A barra de titulo do OneWoW agora tem Voltar e Avancar. Elas lembram as ultimas secoes e abas desta sessao, e a missao, o PNJ ou o vendedor que voce estava vendo. Fechar a janela apaga o rastro.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Leilões",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Os alertas de leilões expirados contam so os anúncios que ainda esperam na casa de leilões ou no correio, não cada anúncio expirado do historico. As varreduras completas começam quando os preços estão prontos, em vez de ficarem em Waiting for auction data.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - Preços do leilão",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "Os preços de leilão salvos de uma varredura que terminou cedo demais foram apagados, inclusive as linhas que mostravam o mesmo ouro. Abra a casa de leilões e faça a varredura de novo. Ela espera a lista completa. Você pode iniciar outra depois de 5 minutos. Antes de 15 minutos, um aviso aparece, porque a casa de leilões pode ignorá-la.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Itens",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Clique um local de bolsas, banco, bando ou guilda em Itens para abrir esse inventario no Explorador de Bags. A aba Banco saiu.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Explorador",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Bolsas, banco e Explorador usam os mesmos paineis arredondados do OneWoW. As configuracoes de cromo incluem interruptores do Explorador para busca, cabecalho e lista de personagens. O Explorador ainda abre um inventario salvo somente leitura.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Recompensas de missão que você aprende num diálogo passam a aparecer como fontes do item. Linhas de fonte vazias mostram Dados do catalogo nao carregados quando o Catalog está ativo, mas esses dados não estão na memória. Abrir a janela de profissão não gera mais erro quando os dados de Tradeskills ainda não carregaram.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Texto das janelas",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "O texto de botões e rótulos aparece na primeira vez que uma janela abre, inclusive Novidades e pedidos de cliente, em vez de ficar em branco até essa fonte ter sido usada uma vez.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Cartao de personagem",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "A carta de personagem pode mostrar somente ouro, sem prata nem cobre. A opção fica sob Cartao de personagem nas configurações de Painel do menu ESC.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Automação de missões",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "A automação de missões pode exigir SHIFT, CTRL ou ALT antes da aceitação automática, da entrega ou do diálogo de missão. Se ficar desligada, segurar essa tecla ignora essas ações, inclusive a entrega.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "Cada envio tem a opção Outros reinos sob o destino. Enviar não muda. Cancelar o envio não envia nada quando alguém fora deste grupo de reinos não pode receber a carta inteira, e Atividade diz quem. So itens do Bando de Guerra continua enviando a carta inteira a este grupo de reinos e itens do Bando de Guerra aos seus personagens em outros reinos.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "A lista de missões inclui as missões adicionadas na última atualização.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Status da missão",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "O ícone da lista de missões mostra o status mais forte: concluída para o Bando de Guerra, concluída neste personagem, ativa neste personagem, concluída em um alt rastreado, ativa em um alt rastreado ou não iniciada. Uma marca vermelha significa que outro status também se aplica. Passe o mouse sobre o ícone para ver quais. A estrela de favorito fica no centro à direita.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Diálogos de missão",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Os diálogos de missão não mostram mais um erro quando Catalog está desligado.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "O Catalog no Forever agora lista zonas, missões, itens, PNJs e receitas deste jogo. O Alt Tracker registra seus personagens no Forever. Mítica+, Grande Cofre e as outras colunas do Retail ficam no Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Expansão atual",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "O Catalog carrega só a expansão em que você está, então as abas abrem mais rápido e usam menos memória. Escolha uma expansão ou Todas em um filtro, ou digite duas ou mais letras na Busca de itens, para carregar o resto. Nesta zona continua listando todas as masmorras, raides e Imersões do seu mapa.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Marcadores do mapa",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins coloca os tesouros, raros, vendedores, glifos, feriados, portais e os outros tipos de pin de cada expansão no próprio pacote. Ligue ou desligue um pacote na aba Pins. Pacotes de expansões que você ainda não usava começam desligados. Os pins que você salvou não mudam. Arraste a lista de alfinetes para soltá-la e salvar sua posição. Passe o mouse sobre a lista para reativar Encaixar nas notas da zona.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Pacotes de pins de Midnight",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins agora lista só os pacotes de Midnight. As listas de expansões anteriores não estão incluídas. Importe uma string de pacote se ainda quiser esses pins. Os pins que você salvou não mudam.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Configure outros personagens sem sair do jogo. Nas configurações, escolha uma função ou um personagem em Aplicar a. Você também pode definir a prioridade das funções e visualizar as listas de personagens.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Crie ícones para notas, marcadores do mapa, sobreposições e muito mais. Arredonde, anime e pinte o fundo, a moldura e o ícone separadamente. Vincule vários ícones a um modelo para atualizar todos de uma vez ou use uma cópia que você possa editar à parte. A lista de artes agora inclui as pastas de ícones organizadas.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Procurar",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Atribua Busca nos atalhos do OneWoW para abrir a busca de qualquer lugar. Os resultados mostram o nome primeiro, depois o que e e onde fica, em grupos. Um item mostra se foi coletado e onde ha uma copia, incluindo alts, bancos e correio. Um item fabricado pode dizer quem pode faze-lo. A busca tambem encontra mascotes, brinquedos e transmogrificacao, inclusive os que voce nao tem. Clique um resultado para ler a descricao. Clique o interruptor, o controle ou o valor para alterar. Alt-clique ainda abre a pagina. Digite o nome de uma configuracao, como Mostrar addons desativados, para encontrar e alterar essa opcao. Digite mount para listar suas montarias, ou digite um nome para encontrar itens, PNJs, missoes e configuracoes. A faixa abaixo da lista mostra o resultado selecionado.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Brasão sazonal",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Tema - Ícone pode usar Sazonal. Escolha um conjunto de feriados de US, EU ou Ásia, ligue ou desligue o calendário do jogo e escolha um brasão reserva para dias calmos. O Véu de Inverno pode aparecer em dezembro, e o Natal fica com 25 de dezembro.",
    ["CMD_TOGGLE_ONEWOW"] = "Alternar OneWoW",
    ["CMD_KEYWORD_HELP"] = "Abrir a ajuda de palavras-chave de busca",
    ["CMD_OPEN_ALTTRACKER"] = "Abrir AltTracker",
    ["CMD_OPEN_NOTES"] = "Abrir Notes",
    ["CMD_OPEN_CATALOG"] = "Abrir Catalog",
    ["CMD_OPEN_TRACKERS"] = "Abrir Trackers",
    ["CMD_OPEN_BAGS"] = "Abrir Bags",
    ["CMD_BAGS_EXPORT"] = "Exportar configurações do Bags",
    ["CMD_OPEN_MAIL"] = "Abrir Mail",
    ["CMD_OPEN_DD"] = "Abrir Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "Depósito manual",
    ["CMD_DEPOSIT_PAUSE"] = "Pausar depósito",
    ["CMD_OPEN_QOL"] = "Abrir QoL",
    ["CMD_OPEN_SL"] = "Abrir Shopping List",
    ["CMD_SL_ADD"] = "Adicionar item à lista ativa",
    ["CMD_OPEN_DEVTOOLS"] = "Abrir DevTools",
    ["CMD_BAG_BAR"] = "Mostrar ou ocultar a barra de bolsas",
    ["CMD_COPY_TEXT"] = "Copiar o texto sob o cursor",

    ["RESET_UI_SECTION"] = "Janela - Redefinir layout",
    ["RESET_UI_DESC"] = "Redefine a janela do OneWoW para seu tamanho e posição padrão.",
    ["RESET_UI_BTN"] = "Redefinir janela",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "O Auctionator é agora a fonte dos preços da casa de leilões nas dicas do OneWoW. O OneWoW desativou as linhas de dica do Auctionator que se sobrepunham. Varra a CL com o Auctionator para atualizar os preços. Os botões do scanner completo de CL do OneWoW ficam ocultos enquanto esta opção está ativada.",
    ["VALUE_TSM_POPUP_TEXT"] = "O OneWoW mostrará uma linha de preço do TSM nas dicas. Para evitar informações duplicadas, abra TSM > Settings > Tooltip Settings e desative \"Enable TSM tooltips\", ou limpe as linhas de dica do TSM individuais que você não precisa.",

    ["HOME_STATUS_ALL"] = "Ativado para todos os personagens",
    ["HOME_STATUS_SOME"] = "Ativado para alguns personagens",
    ["HOME_STATUS_NOTLOADED"] = "Ativado, mas não carregado. Carregue-o em Gerenciar funcionalidades.",
    ["HOME_STATUS_PENDING_DISABLE"] = "Ativado e carregado, mas não carregará na próxima recarga.",
    ["HOME_STATUS_NONE"] = "Desativado para este personagem",
    ["HOME_MANAGE_POINTER"] = "Ative ou desative funcionalidades em",
    ["HOME_MANAGE_LINK"] = "Gerenciar funcionalidades",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Alguns addons do OneWoW estão desatualizados e não correspondem à versão %s do núcleo. Baixe novamente a suíte completa do OneWoW para que todos os addons fiquem na mesma versão.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Desatualizado: %s. Reinstale a suíte para colocar todos os addons em %s.",
    ["HOME_REMOTE_UPDATE"] = "Ha uma OneWoW mais recente (%s). Voce tem %s. Baixe em onewow.net.",
    ["VERSION_CHECK_CHAT"] = "Ha uma versao mais recente de OneWoW (%s). Baixe em onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "Atualizacao do OneWoW disponivel",
    ["VERSION_CHECK_POPUP_BODY"] = "Ha uma versao mais recente de OneWoW.\n\nVoce tem: %s\nMais recente: %s\n\nBaixe a suite em onewow.net (CurseForge ou o zip do site).",
    ["VERSION_CHECK_DONT_SHOW"] = "Nao mostrar de novo para esta versao",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Baixar",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "Banco de zonas",
    ["CAT_MOD_NPCDB"] = "Banco de PNJs",
    ["CAT_MOD_ITEMDB"] = "Banco de itens",
    ["CAT_MOD_QUESTDB_CURRENT"] = "Banco de missoes",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Arquivo de missoes (CatDB)",
    ["CAT_MOD_TRADESKILLDB"] = "Banco de profissoes",
    ["CAT_MOD_CATDB"] = "Dados do catalogo",
    ["CAT_MOD_ERA_CLASSIC"] = "Clássico",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "The Burning Crusade",
    ["CAT_MOD_ERA_WOTLK"] = "Wrath of the Lich King",
    ["CAT_MOD_ERA_CATACLYSM"] = "Cataclysm",
    ["CAT_MOD_ERA_MOP"] = "Mists of Pandaria",
    ["CAT_MOD_ERA_WOD"] = "Warlords of Draenor",
    ["CAT_MOD_ERA_LEGION"] = "Legion",
    ["CAT_MOD_ERA_BFA"] = "Battle for Azeroth",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "Shadowlands",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "Dragonflight",
    ["CAT_MOD_ERA_TWW"] = "The War Within",
    ["CAT_MOD_ERA_MIDNIGHT"] = "Midnight",
    ["CAT_MOD_ERA_OTHER"] = "Outros",
    ["CAT_MOD_TOPIC_HUBS"] = "Cidades e centros",
    ["CAT_MOD_TOPIC_ZONE"] = "Zonas e masmorras",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Encontros restantes",
    ["CAT_MOD_TOPIC_NPC"] = "PNJs",
    ["CAT_MOD_TOPIC_QUEST"] = "Missoes",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Pinos do mapa",

    ["HOME_UTILITIES"] = "Utilitários",
    ["HOME_SPECIAL_THANKS"] = "Agradecimentos especiais",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla, e todos os testadores Beta",
    ["HUB_NAV_FAVS"] = "Favs",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Escolha um favorito",
    ["SUBNAV_FAVORITE_TIP"] = "Clique para adicionar esta página aos Favoritos ou removê-la. No modo de abas, arraste as páginas em Favs para mudar a ordem.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Adicionar nota",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Adicionar info de montaria",
    ["UNIT_CTX_MATCH_MOUNT"] = "Igualar montaria",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Adicionar nota",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Editar nota",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Atualizar localização",
    ["UNIT_CTX_ADD_WAYPIN"] = "Adicionar OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "Adicionar OneWay Pin aqui",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "Abrir PNJ no Catalogo",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes não está carregado.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts não está carregado.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "O alvo não é um jogador.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Já existe uma nota de jogador: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Localização atualizada para %s (%.1f, %.1f) em %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "Não foi possível determinar a localização atual.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s não está em uma montaria.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "Você não tem %s na sua coleção.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "Não é possível igualar %s (forma de movimento).",
    ["UNIT_CTX_CANNOT_FLYING"] = "Não é possível trocar de montaria durante o voo.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Igualando montaria: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Info de montaria adicionada à nota de %s.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Info de montaria já registrada para %s.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Nota criada com info de montaria para %s.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Forma de movimento: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Montaria: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Fonte: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Status: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "Não foi possível identificar a montaria de %s.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "Alternar a janela do OneWoW",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "Recarregar a interface",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Marcar item como lixo",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Marcar item como protegido",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Procurar",
    ["SEARCH_HINT_CHECK"] = "Clique o interruptor para alterar. Alt-clique: mostrar esta opcao.",
    ["SEARCH_HINT_OPEN"] = "Clique: abrir.",
    ["SEARCH_HINT_MOUNT"] = "Clique: invocar.",
    ["SEARCH_HINT_CATALOG"] = "Clique: Catalog.",
    ["SEARCH_HINT_QUEST"] = "Clique: missão.",
    ["SEARCH_HINT_NPC"] = "Clique: PNJ.",
    ["SEARCH_HINT_ZONE"] = "Clique: zona.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Clique: conquista.",
    ["SEARCH_HINT_USE"] = "Clique: usar.",
    ["SEARCH_HINT_TOYBOX"] = "Clique: brinquedos.",
    ["SEARCH_HINT_SPELL"] = "Clique: grimório.",
    ["SEARCH_HINT_TITLE"] = "Clique: titulo.",
    ["SEARCH_HINT_BAGS"] = "Clique: bolsas.",
    ["SEARCH_HINT_MAIL"] = "Clique: correio.",
    ["SEARCH_HINT_NOTE"] = "Clique: nota.",
    ["SEARCH_HINT_PIN"] = "Clique: marcador.",
    ["SEARCH_HINT_TRACKER"] = "Clique: rastreador.",
    ["SEARCH_HINT_LIST"] = "Clique: lista de compras.",
    ["SEARCH_HINT_CHARACTER"] = "Clique: personagem.",
    ["SEARCH_HINT_HOUSING"] = "Clique: moradia.",
    ["SEARCH_HINT_MOUNTS"] = "Clique: montarias.",
    ["SEARCH_HINT_PETS"] = "Clique: mascote.",
    ["SEARCH_HINT_TRANSMOG"] = "Clique: aparências.",
    ["SEARCH_HINT_STORAGE"] = "Clique: Itens.",
    ["SEARCH_HINT_SLIDER"] = "Use - e + para alterar. Alt-clique: mostrar esta opcao.",
    ["SEARCH_HINT_DROPDOWN"] = "Clique no valor para alterar. Alt-clique: mostrar esta opcao.",
    ["SEARCH_KNOWN"] = "Conhecido",
    ["SEARCH_NOT_KNOWN"] = "Não conhecido",
    ["SEARCH_ALT_COLLECTED"] = "Coletado no alt",
    ["SEARCH_DRAG"] = "Arraste para mover.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Clique com o botão direito para escolher quando a barra fica visível.",
    ["SEARCH_IDLE_SHOW"] = "Sempre mostrar",
    ["SEARCH_IDLE_DIM"] = "Inativo - Esmaecer",
    ["SEARCH_IDLE_HIDE"] = "Inativo - Ocultar",
    ["SEARCH_IDLE_PRESS"] = "Pressione %s para mostrar",
    ["SEARCH_IDLE_PRESS_TWO"] = "Pressione %s ou %s para mostrar",
    ["SEARCH_IDLE_UNBOUND"] = "Defina uma tecla em %s para mostrar",
    ["SEARCH_LINE_PLACE"] = "Lugar",
    ["SEARCH_LINE_BOSS"] = "Chefe",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Conquista",
    ["SEARCH_LINE_TOY"] = "Brinquedo",
    ["SEARCH_LINE_PET"] = "Mascote",
    ["SEARCH_LINE_SPELL"] = "Feitico",
    ["SEARCH_LINE_TITLE"] = "Titulo",
    ["SEARCH_LINE_BAG"] = "Bolsas: %d",
    ["SEARCH_LINE_BANK"] = "Banco: %d",
    ["SEARCH_LINE_WARBAND"] = "Banco do bando de guerra: %d",
    ["SEARCH_LINE_NOTE"] = "Nota",
    ["SEARCH_LINE_PIN"] = "Marcador",
    ["SEARCH_LINE_TRACKER"] = "Rastreador",
    ["SEARCH_LINE_LIST"] = "Lista de compras",
    ["SEARCH_LINE_CHARACTER"] = "Personagem",
    ["SEARCH_LINE_RECIPE"] = "Receita",
    ["SEARCH_LINE_HOUSING"] = "Moradia",
    ["SEARCH_LINE_MAIL"] = "Correio",
    ["SEARCH_LINE_GOLD"] = "Ouro",
    ["SEARCH_LINE_VENDOR"] = "Vendedor: %s",
    ["SEARCH_LINE_ZONE"] = "Zona: %s",
    ["SEARCH_LINE_COST"] = "Custo: %s",
    ["SEARCH_LINE_ILVL"] = "Nivel do item %d",
    ["SEARCH_LINE_COUNT"] = "Voce tem %d",
    ["SEARCH_LINE_NPC"] = "PNJ",
    ["SEARCH_LINE_QUEST"] = "Missão",
    ["SEARCH_LINE_TRANSMOG"] = "Aparências",
    ["SEARCH_LINE_STORAGE"] = "Armazem",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Pode ser feito por %s",
    ["SEARCH_STATE_ON"] = "Sim",
    ["SEARCH_STATE_OFF"] = "Não",
    ["SEARCH_FILTER"] = "Filtro",
    ["SEARCH_FILTER_SHOW"] = "Mostrar resultados de",
    ["SEARCH_FILTER_OPTIONS"] = "Opcoes do OneWoW",
    ["SEARCH_FILTER_NPC"] = "PNJs",
    ["SEARCH_FILTER_LOCATION"] = "Locais",
    ["SEARCH_FILTER_ITEM"] = "Itens",
    ["SEARCH_FILTER_QUEST"] = "Missoes",
    ["SEARCH_FILTER_MOUNT"] = "Montarias",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Colecionaveis",
    ["SEARCH_FILTER_SPELL"] = "Feiticos",
    ["SEARCH_FILTER_SAVED"] = "Notas e listas",
    ["SEARCH_FILTER_ONLY"] = "Mostrar apenas",
    ["SEARCH_FILTER_ALL"] = "Tudo",
    ["SEARCH_FILTER_OWNED"] = "O que eu tenho",
    ["SEARCH_FILTER_MISSING"] = "O que eu nao tenho",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Um atalho é um nome curto para uma pesquisa. Digite #name para uma palavra-chave própria, ou SAVED(Name) para uma expressão salva, em qualquer pesquisa do OneWoW. As categorias de bolsas aparecem aqui para ver os nomes. Edite-as em Bolsas.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "Excluir a palavra-chave personalizada #%s?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "Excluir a expressão salva %s?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Todos os tipos",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Filtrar por nome ou expressão",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Palavra-chave personalizada",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Expressão salva",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Verificar referências quebradas",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Palavra-chave personalizada",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Expressão salva",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Categoria das bolsas",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Selecione um atalho para editar",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Expressão",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Inserir palavra-chave...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Escolha uma palavra-chave integrada para inserir na posição do cursor na expressão. Os aliases servem para buscar; o nome principal é sempre inserido.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Letras, números, sublinhado",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Usado por",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Nada referencia isto ainda.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "+%d mais",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d referência(s):",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "Abrir nas Bolsas",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Bolsas não está disponível. Ative em Gerenciar recursos.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Nenhum atalho corresponde a este filtro.",
    ["CATALOG_WRITE_PROCEED"] = "Salvar mesmo assim",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Excluir mesmo assim",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Renomear mesmo assim",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Usar este nome",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Excluir \"%1$s\" quebrará %2$d referência(s):",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "O nome \"%1$s\" ainda é usado como nome anterior. Retomá-lo muda silenciosamente o sentido de %2$d referência(s):",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Renomear descarta o nome anterior mais antigo \"%1$s\" para abrir espaço, e %2$d referência(s) ainda o usam:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Excluir \"%s\" não quebra nada no momento.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Retomar o nome \"%s\" não muda nada no momento.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Descartar o nome anterior \"%s\" não quebra nada no momento.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Se a nova entrada for excluída depois, este nome não resolverá para nada - o redirecionamento antigo não volta.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "Não está quebrado agora, mas está salvo em estados aos quais você pode voltar:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Nada muda até que um deles seja carregado - então o texto acima volta sem nada por trás.",
    ["CATALOG_WRITE_MORE"] = "... e mais %d",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d outro(s) addon(s) não carregado(s), então esta lista pode estar incompleta: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Palavras-chave",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Expressões",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Categorias das bolsas",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "Também responde a %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Verificar referências",
    ["CATALOG_LINT_TITLE"] = "Verificação de referências",
    ["CATALOG_LINT_CLEAN"] = "Todas as referências resolvem e nada mais parece errado.",
    ["CATALOG_LINT_HEADER"] = "%d referência(s) que merecem atenção:",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Outros problemas encontrados:",
    ["CATALOG_LINT_INCOMPLETE"] = "%1$d addon(s) não carregado(s), então isto está incompleto: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "entrada inexistente - erro de digitação, ou foi excluída",
    ["CATALOG_LINT_STATUS_FORMER"] = "resolve por meio de um nome anterior",
    ["CATALOG_LINT_STATUS_EMPTY"] = "a entrada existe mas não tem regra",
    ["CATALOG_PRUNE_BUTTON"] = "Limpar nomes anteriores",
    ["CATALOG_PRUNE_TITLE"] = "Limpar nomes anteriores",
    ["CATALOG_PRUNE_NONE"] = "Todos os nomes anteriores ainda são referenciados por algo. Nada a limpar.",
    ["CATALOG_PRUNE_BLOCKED"] = "Não é possível verificar com segurança: estes têm expressões próprias mas não estão carregados - %s. Carregue-os, ou use /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "%d nome(s) anterior(es) não são referenciados por nada e podem ser descartados:",
    ["CATALOG_PRUNE_TAIL"] = "Um nome anterior existe apenas para que textos antigos continuem resolvendo. Descartar um libera um espaço na entrada; o que for escrito depois com esse nome deixa de corresponder.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - nome anterior de %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Limpar",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Alerta de item",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Todos!",
    ["STATUSCARD_NOTES_HERE"] = "Notas aqui",
    ["STATUSCARD_SOURCE_EMPTY"] = "Nada aqui",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Clique para abrir %s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d itens a mais",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Baú disponível",
    ["STATUSCARD_NO_GUILD"] = "Sem guilda",
    ["STATUSCARD_NO_COLLECTIONS"] = "Nenhum coletável listado neste lugar",
    ["STATUSCARD_RARES_FORMAT"] = "%d raros",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d coletados",
    ["STATUSCARD_MISSING_FORMAT"] = "%d faltando",
    ["STATUSCARD_TMOGS_FORMAT"] = "Transmogrificação: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Montarias: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Mascotes: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Brinquedos: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Receitas: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Moradia: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Missões: %d/%d",
    ["STATUSCARD_CITY"] = "Cidade",
    ["STATUSCARD_INSTANCE"] = "INSTÂNCIA",
    ["STATUSCARD_CLICK_CHARACTER"] = "Clique para abrir a janela do personagem",
    ["STATUSCARD_CLICK_CATALOG"] = "Clique para abrir esta zona no Catálogo",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Catalogo de zonas nao carregado",
    ["CATALOG_NOT_ENABLED"] = "Catalogo nao ativado",
    ["CATALOG_NOT_LOADED"] = "Dados do catalogo nao carregados",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Clique com o botao direito para carregar agora",
    ["STATUSCARD_ZONE_NOTES"] = "NOTAS DA ZONA",
    ["STATUSCARD_ZONE_TODOS"] = "Tarefas:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Adicionar nota",
    ["STATUSCARD_NO_ZONE_NOTES"] = "Nenhuma nota de zona para esta área",
    ["STATUSCARD_NO_NOTES"] = "Nenhuma nota",
    ["STATUSCARD_AFK_TIME"] = "AFK: %s",
    ["STATUSCARD_ALERTS"] = "ALERTAS",
    ["STATUSCARD_NO_ALERTS"] = "Nenhum alerta no momento",
    ["STATUSCARD_MAIL_WAITING"] = "Correio aguardando",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d leilões expirando em breve",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d leilões expirados",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Ouro de leilão aguardando: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Correio aguardando em %d alts",
    ["STATUSCARD_NO_MAIL"] = "Nenhum correio nao lido",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Durabilidade equipada: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "A durabilidade esta baixa (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Reinicio semanal",
    ["STATUSCARD_DAILY_RESET"] = "Reinicio diario",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Ainda nao aceita",
    ["STATUSCARD_RESTED"] = "XP descansado",
    ["STATUSCARD_FULLY_RESTED"] = "Totalmente descansado",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "Vendedores reparam, nao so vendem.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Vincule sua Pedra de Lar a uma estalagem que voce usa com frequencia.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "O correio fica na caixa por 30 dias.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "As bolsas enchem - coloque o equipamento sem uso no banco.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "Padrão do WoW",
    ["GUI_EDIT_BOX"] = "Caixa de texto",
    ["GUI_TOGGLE_ON"] = "Ligado",
    ["GUI_TOGGLE_OFF"] = "Desligado",
    ["KW_CAT_GRAMMAR"] = "Sintaxe e operadores",
    ["KW_CAT_BIND"] = "Vinculação",
    ["KW_CAT_GEAR"] = "Equipamento",
    ["KW_CAT_WEAPON"] = "Armas",
    ["KW_CAT_SLOT"] = "Espaço de equipamento",
    ["KW_CAT_CLASS"] = "Classe / especialização",
    ["KW_CAT_STAT"] = "Atributos",
    ["KW_CAT_SOCKET"] = "Engastes / gemas",
    ["KW_CAT_CONSUM"] = "Consumíveis",
    ["KW_CAT_PROF"] = "Profissões / receitas",
    ["KW_CAT_COLLECT"] = "Colecionáveis (brinquedos / montarias / mascotes)",
    ["KW_CAT_TRANSMOG"] = "Transmogrificação / Catalisador",
    ["KW_CAT_UPGRADE"] = "Melhorias",
    ["KW_CAT_STATE"] = "Estado do item",
    ["KW_CAT_CONTEXT"] = "Contexto do item",
    ["KW_HELP_WINDOW_TITLE"] = "Palavras-chave e sintaxe de busca",
    ["KW_HELP_FOOTER"] = "Clique em uma palavra-chave para inseri-la na caixa de busca. Combine com & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Filtrar palavras-chave (ex.: mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Ajuda de busca",
    ["KW_HELP_BUTTON_DESC"] = "Busca pelo nome do item ou #keywords. Combine com & | ! (or and / or / not). id= é o ID do item; um número sozinho corresponde ao ilvl. Clique para as fichas de palavras-chave.",
    ["KW_HELP_SEARCH_DESC"] = "Busca pelo nome do item ou #keywords. Combine com & | ! (or and / or / not). id= é o ID do item; um número sozinho corresponde ao ilvl. O botão ? abre as fichas de palavras-chave.",
    ["KW_GRAMMAR_AND"] = "As duas condições devem corresponder (padrão).",
    ["KW_GRAMMAR_OR"] = "Qualquer uma das condições pode corresponder.",
    ["KW_GRAMMAR_NOT"] = "Nega uma condição.",
    ["KW_GRAMMAR_GROUP"] = "Use parênteses para agrupar termos.",
    ["KW_GRAMMAR_RARE"] = "Corresponde a todos os itens de qualidade rara.",
    ["KW_GRAMMAR_BOUND"] = "Corresponde a itens vinculados OU vinculados ao Bando.",
    ["KW_GRAMMAR_MIX"] = "Exemplo que mistura OR e AND.",
    ["KW_GRAMMAR_ILVL"] = "Comparações e intervalos de propriedades numéricas.",
    ["KW_GRAMMAR_PRICE"] = "Valores em ouro, prata e cobre: 50g, 10s 5c ou cobre bruto.",
    ["KW_GRAMMAR_NAME"] = "Correspondência 'contém' no nome do item (texto solto faz o mesmo).",
    ["KW_GRAMMAR_COMPLEX"] = "Exemplo complexo: itens épicos de ilvl 600 ou mais que não são vinculados.",
    ["VERSION_NEARBY_LINE"] = "Por perto: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "grupo",
    ["VERSION_NEARBY_RAID"] = "raide",
    ["VERSION_NEARBY_INSTANCE"] = "instância",
    ["VERSION_NEARBY_GUILD"] = "guilda",
    ["VERSION_NEARBY_YELL"] = "alcance do grito",
    ["VERSION_NEARBY_WHISPER"] = "sussurro",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn detectado - a detecção de melhorias usa o modo %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn não encontrado - a detecção de melhorias mudou para o nível de item.",
    ["LOCALE_REPORT_TITLE"] = "Idioma do OneWoW",
    ["LOCALE_REPORT_NONE"] = "(nenhum)",
    ["LOCALE_REPORT_ACTIVE"] = "idioma ativo: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "com suporte: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d chaves [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "Nenhuma colisão shared/scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d colisões shared/scope:",
    ["LOCALE_REPORT_DEFINES"] = "%s define a chave shared %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Idiomas desconhecidos (ausentes de SUPPORTED): ",
    ["FONT_FACE_ACTIONMAN"] = "Action Man",
    ["FONT_FACE_ADVENTURE"] = "Adventure",
    ["FONT_FACE_ATKINSON"] = "Atkinson Hyperlegible",
    ["FONT_FACE_BAZOOKA"] = "Bazooka",
    ["FONT_FACE_BLACKCHANCERY"] = "Black Chancery",
    ["FONT_FACE_CELESTIA"] = "Celestia Medium Redux",
    ["FONT_FACE_CONTINUUM"] = "Continuum Medium",
    ["FONT_FACE_DEJAVUSANS"] = "DejaVu Sans",
    ["FONT_FACE_DEJAVUSERIF"] = "DejaVu Serif",
    ["FONT_FACE_DIABLOHEAVY"] = "Diablo Heavy",
    ["FONT_FACE_DIEDIDIE"] = "DieDieDie",
    ["FONT_FACE_DORISPP"] = "DorisPP",
    ["FONT_FACE_EXPRESSWAY"] = "Expressway",
    ["FONT_FACE_FITZGERALD"] = "Fitzgerald",
    ["FONT_FACE_GENTIUMPLUS"] = "Gentium Plus",
    ["FONT_FACE_HACK"] = "Hack",
    ["FONT_FACE_HOMESPUN"] = "Homespun",
    ["FONT_FACE_HOOKEDUP"] = "All Hooked Up",
    ["FONT_FACE_LATO"] = "Lato",
    ["FONT_FACE_LIBERATIONMONO"] = "Liberation Mono",
    ["FONT_FACE_LIBERATIONSANS"] = "Liberation Sans",
    ["FONT_FACE_LIBERATIONSERIF"] = "Liberation Serif",
    ["FONT_FACE_POPPINSSEMIBOLD"] = "Poppins SemiBold",
    ["FONT_FACE_PTSANS"] = "PT Sans Narrow",
    ["FONT_FACE_ROBOTOCONDENSED"] = "Roboto Condensed Bold",
    ["FONT_FACE_SFATARIAN"] = "SF Atarian System",
    ["FONT_FACE_SFCOVINGTON"] = "SF Covington",
    ["FONT_FACE_SFMOVIEPOSTER"] = "SF Movie Poster",
    ["FONT_FACE_SFWONDERCOMIC"] = "SF Wonder Comic",
    ["FONT_FACE_SWFIT"] = "SWF!T",
    ["FONT_FACE_TEXGYRE"] = "TeX Gyre Adventor",
    ["FONT_FACE_TEXGYREBOLD"] = "TeX Gyre Adventor Bold",
    ["FONT_FACE_WENQUANYI"] = "WenQuanYi Zen Hei",
    ["FONT_FACE_YELLOWJACKET"] = "Yellowjacket",
    -- Locale-ui: keyword help, load banner, and debug slash chat.
    -- Machine-drafted.
    ["KW_HELP_ALIASES"] = "Apelidos: %s",
    ["KW_HELP_CLICK_INSERT"] = "Clique para inserir na caixa de busca.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00carregado|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " dump - gravação %s, %d evento(s)",
    ["TRACE_DUMP_EMPTY"] = "  (sem eventos - /1wtrace on, depois /reload para capturar a inicialização)",
    ["TRACE_ENABLED"] = ": |cFF00FF00ativado|r. /reload para capturar a inicialização, depois /1wtrace dump",
    ["TRACE_DISABLED"] = ": desativado. /1wtrace dump ainda funciona.",
    ["TRACE_CLEARED"] = ": anel limpo.",
    ["TRACE_USAGE"] = ": uso: /1wtrace on | off | clear | dump  (gravação %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (sem dados de tooltip)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d linhas",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Depuração de tooltip ===",
    ["PE_DEBUG_ITEM"] = ": itemID=%s bag=%s slot=%s",
    ["PE_DEBUG_HYPERLINK"] = ": hyperlink=%s",
    ["PE_DEBUG_SEASON_LABEL"] = ": currentSeasonLabel=%q",
    ["PE_DEBUG_MPLUS"] = ": M+ display=%s milestone=%s reward=%s uiDisplay=%s global=%s expansionOrdinal=%s",
    ["PE_DEBUG_SEASONINFO"] = ": SeasonInfo displayUID=%s displayExp=%s LE_CURRENT=%s itemExpansion=%s",
    ["PE_DEBUG_TT_TEXT"] = ": GetTooltipText len=%d text=%q",
    ["PE_DEBUG_TT_HYPERLINK"] = ": GetTooltipTextByHyperlink len=%d text=%q",
    ["PE_DEBUG_PROPS_EXP"] = ": props.expansionID=%s isEquipment=%s",
    ["PE_DEBUG_USABLE"] = ": IsUsableItem=%s props.isUsable=%s",
    ["PE_DEBUG_USABILITY"] = ": needsFallback=%s directUse=%s combine=%s combineReady=%s teachable=%s learnable=%s isRecipe=%s unmetReqs=%s canClassEquip=%s",
    ["PE_DEBUG_REAGENT"] = ":   reagent %d: %s=%s owned=%d required=%d",
    ["PE_DEBUG_SEASON_PROPS"] = ": props.isCurrentSeason=%s resolved=%s tooltipMissing=%s",
    ["PE_DEBUG_MIDNIGHT_PROPS"] = ": props.isMidnightS1=%s isMidnightS2=%s namedResolved=%s",
    ["PE_DEBUG_MIDNIGHT_LABELS"] = ": midnightS1Label=%q mention=%s midnightS2Label=%q mention=%s",
    ["PE_DEBUG_SEASON_MENTION"] = ": CheckSeasonTooltipMention=%s",
    ["PE_DEBUG_CLASSES"] = ": eligibleClasses={%s} isGearToken=%s playerClass=%s #myclass=%s",
    ["PE_DEBUG_NEED_TARGET"] = ": passe o mouse sobre um espaco da bolsa / item do tooltip, pegue um item ou passe itemID / link do item",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (novo)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (cache)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (novo)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (cache)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d fonte(s), %d expressão(ões) visível(is):",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00não carregados, então as fontes deles estão ausentes:|r %s",
    ["SC_PRUNE_DONE"] = "%d nome(s) anterior(es) removido(s):",
    ["SC_PRUNE_DRY"] = "%d nome(s) anterior(es) seriam removido(s):",
    ["SC_PRUNE_APPLY_HINT"] = "execute |cFFFFFFFF/1wsc prune apply|r para remove-los.",
    ["SC_USAGE"] = "uso:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - listar referências quebradas, antigas e sem regra",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - listar depositos registrados e quantas expressoes cada um ve",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - mostrar quais nomes anteriores não são mais referenciados",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - remove-los de fato",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - ignorar a proteção de addons não carregados",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333Painel de depuração do OneWoW:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "passe o mouse sobre o tooltip de um bau/caixa, ou passe itemID (ex.: /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Depuração da lista punch ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "não há CACHE_ENTRIES para este itemID",
    ["PUNCH_DEBUG_GROUP"] = "group=%s mode=%s",
    ["PUNCH_DEBUG_MISSING_GROUP"] = "missing CONTENT_GROUPS.%s",
    ["PUNCH_DEBUG_RAW"] = "rawContents=%d - per-item:",
    ["PUNCH_DEBUG_STATUS_COLLECTED"] = "status collected=%s",
    ["PUNCH_DEBUG_STATUS_NA"] = "status=notApplicable",
    ["PUNCH_DEBUG_STATUS_NIL"] = "status=nil",
    ["PUNCH_DEBUG_ROW"] = "  [%d] %d %q flag=%s allowed=%s %s",
    ["PUNCH_DEBUG_FILTER"] = "filter: allowed=%d denied=%d filtered=%s",
    ["PUNCH_DEBUG_COLLECTION"] = "collection among raw: collected=%d missing=%d noStatus=%d",
    ["PUNCH_DEBUG_NO_SUMMARY"] = "GetPunchListSummary result=nil",
    ["PUNCH_DEBUG_SUMMARY"] = "summary cacheName=%q missingCount=%d",
    ["PUNCH_DEBUG_MISSING_ROW"] = "  missing[%d] %d %q quality=%s",
    ["PUNCH_DEBUG_EMPTY"] = "(nada faltando >> o tooltip mostra Tudo coletado)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Todas as alterações",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "Esta é uma atualização grande. Cada janela foi reescrita, o código foi otimizado, cada addon roda só com o Core e cada addon carrega no Retail e no WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "A busca encontra itens, PNJs, missões, montarias, mascotes, aparências e configurações. Os resultados de item mostram se você tem o item e onde há uma cópia. Clique um resultado de configuração para alterá-la.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Crie ícones para notas, pins, bolsas, correio e o resto da suíte. Salve um desenho e reutilize.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "No personagem que você está jogando, aplique as escolhas de funcionalidade a todos os personagens, a uma função ou a um alt.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Reescrita",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "O QoL foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates e minimapa",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates voltou. Clique um ícone coletado no minimapa para abrir aquele addon e clique de novo para fechá-lo.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "O Dev Tools foi reescrito e otimizado. Ele carrega no Retail e no Forever e pode rodar com o OneWoW desligado.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "O AltTracker foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Itens, correio e leilões",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Bolsas e bancos salvos abrem no Bags Explorer. Correio para um alt mostra Em trânsito. As varreduras de leilão esperam a lista completa.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "O Catalog foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "O Bags foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "O Explorer abre as bolsas ou o banco de um alt salvo. Banco pessoal, do Bando de Guerra e da guilda compartilham uma janela de Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "O Mail foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Remessas",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail e Shopping List compartilham as mesmas remessas rápidas e avançadas.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "O Shopping List foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Fabricação e bancos",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Fabricar mostra quanto você tem, precisa e ainda falta. O banco pessoal conta no que você tem.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "O Direct Deposit foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Ouro e itens",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "As regras de ouro podem depositar, retirar ou ambos, com uma prévia. As listas de itens separam vinculados ao Bando, manter e depositar.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "O Trackers foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Filtros e pins",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Um rastreador pode ocultar seções por facção, profissão ou calendário. Fixe, edite ou favorite a partir da linha.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "O Notes foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Pins e notas",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Busque OneWay Pins, encaixe a lista de pins numa nota de zona e edite uma nota fixada a partir do pin.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "Esta é uma atualização grande.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Cada janela do OneWoW foi reescrita.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Cada addon roda só com o Core. Você não precisa mais da suíte completa.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "O código de cada addon foi otimizado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Cada addon carrega no Retail e no WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "Muitas funcionalidades novas chegaram nesta versão. As notas abaixo listam cada alteração.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Janelas, linhas de lista e barras dos addons usam os painéis arredondados compartilhados do OneWoW. As caixas quadradas do visual próprio saíram.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "As páginas do hub compartilham a mesma margem da borda da janela. Resumo, Configurações e as páginas divididas começam no mesmo lugar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "O brasão grande do Início é o escolhido em Tema - Ícone. Mudar essa escolha atualiza o Início.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Os cartões de addon no Início usam as imagens das funcionalidades. O botão de limpar a busca usa a imagem de limpar da janela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Novidades lista cada addon instalado à esquerda. Esse addon mostra as notas do R7 e cada alteração desta versão. Atualizar um addon abre Novidades de novo, nesse addon. Cada addon mostra a própria versão.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "O Início mostra a versão própria de cada addon. Os addons não precisam mais coincidir, e uma versão diferente não aparece em Precisa de atenção.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Cada cartão de addon no Início lista os comandos daquele addon. A descrição, os comandos e a versão não ficam mais uns sobre os outros.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Fechar, Configurações, Favorito e as outras imagens da janela voltam a aparecer depois que as pastas de ícones foram reorganizadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Os ícones de sobreposição, da coleção do Início e de alerta de item que ainda usavam as imagens redondas douradas antigas agora usam o conjunto substituto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "A busca encontra mais configurações, inclusive Mostrar addons desativados no Coletor de botões do minimapa. Digite o nome da opção e altere-a a partir do resultado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "A busca do hub encontra PNJs, itens, missões, receitas, mascotes, brinquedos, montarias e aparências do Catalog, inclusive os que você não tem. Os resultados de item mostram o status de coleção e onde há uma cópia neste personagem, num alt, num banco, no correio ou no Banco do Bando de Guerra. Um item fabricado ou uma receita pode dizer quem pode fazê-lo, como Valmark - Alfaiate.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "A busca do hub e a barra de busca flutuante mostram o nome do resultado primeiro, depois o que é e onde fica. Os resultados ficam agrupados, com uma faixa de detalhes abaixo da lista.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Clique um resultado da busca para ler a descrição. Clique o interruptor, o controle deslizante ou o valor nessa linha para alterá-lo. Alt-clique ainda abre essa página.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "A busca encontra opções de Exibição, funcionalidades de dica e sobreposição, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List e mais configurações do QoL, e muitas delas podem ser alteradas a partir do resultado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "A barra de busca flutuante começa visível no centro superior da tela. Arraste para movê-la, ou clique com o botão direito no brasão para esmaecê-la ou ocultá-la.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "Os resultados de configurações usam a imagem substituta de engrenagens redondas douradas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "Os Favoritos não ocupam mais uma linha separada. Escolha Favoritos no primeiro menu e depois uma página no segundo. No modo de abas, abra Favs depois de Configurações. Arraste as páginas para reordená-las.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "O menu de clique direito do botão do minimapa do OneWoW fica na tela, mesmo perto de um canto. Os menus de cabeçalho de tabela e os submenus também.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "A Navegação do hub em Exibição troca o topo da janela entre menus e abas. As abas compartilham a largura de cada linha. A escolha é lembrada.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "O menu de seções lista só os addons carregados. Os Favoritos de um addon não carregado continuam salvos e voltam quando ele carrega.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "Os menus de clique direito usam a mesma janela temática do resto do OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "As configurações que ligam ou desligam algo agora usam o mesmo interruptor Ligado / Desligado. Filtros e escolhas de lista continuam como caixas de seleção.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "Em Gerenciar funcionalidades, use Aplicar a a partir de qualquer personagem para definir padrões para todos os personagens, uma função ou um alt. Alterações offline entram em vigor no login. Restaurar ajustes herdados devolve um personagem ou uma função às escolhas herdadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "Em Funções e alts, coloque as funções em ordem de prioridade e visualize as Listas de personagens. Escolha cores de classe, reino, nível e posto na guilda. Membros da guilda podem aparecer no Mail sem virar alvos das suas configurações.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "Os controles deslizantes agora seguem o arrasto para a esquerda e para a direita e encaixam nos próprios incrementos. Mover o mouse para cima ou para baixo não faz mais o valor saltar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Configurações lista as páginas à esquerda. A página escolhida abre à direita. Notes, AltTracker, Catalog e Trackers aparecem lá quando estão instalados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "A lista de configurações à esquerda ficou um quarto mais estreita, então a página ao lado tem mais espaço.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "O tamanho da fonte agora vai nos dois sentidos. Botões, menus, interruptores, campos de busca, quantias de ouro, cabeçalhos e linhas de lista crescem e diminuem com ele, e o rótulo Busca fica dentro do campo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "As listas de Catalog, Notes, Configurações e QoL compartilham uma linha. O ícone fica no mesmo lugar. Busca de itens, Notes e a maior parte dessas listas têm duas linhas. Missões têm três. As opções de ponto de rota ficam em Configurações.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "As linhas de progresso de raides e do Grande Cofre abrem de novo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "Painéis, cartões, alertas e a busca não têm mais uma barra de cor à esquerda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "O tamanho da fonte arrasta sem reconstruir a página. O novo tamanho entra quando você solta o controle, e vai de -10 a +32. O zero continua marcado na trilha.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "Em Exibição, Idioma, Navegação do hub e Botão do minimapa ficam empilhados ao lado de Tema. Fonte e Moeda ficam lado a lado, com Redefinir janela na parte de baixo. Títulos e descrições alinham à esquerda, e os menus mostram a seleção sem um segundo rótulo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Os interruptores de exibição de valores se movem quando você clica neles.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Coreano, chinês e russo mostram os próprios nomes na lista de idiomas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Trocar o idioma mostra as letras desse idioma em painéis, menus, botões e busca. Uma fonte que não inclui essas letras recorre a uma que inclui.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "As sombras suaves acompanham os cantos arredondados de janelas, menus e painéis quando eles mudam de tamanho.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "Exibição tem um interruptor Sombras sob Tema - Cor. Desligá-lo remove a sombra de janelas, menus, painéis e controles deslizantes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "Os menus usam a mesma seta de Voltar e Avançar, menor e apontando para baixo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "O filtro da busca do hub usa essa mesma seta, e a lista de filtro abre no menu compartilhado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "Os painéis de Funções e alts crescem com o texto, e esse texto usa a largura inteira de cada painel.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Funções e alts pede para instalar ou ativar o AltTracker. Ativar também liga os addons de dados do AltTracker. Funções e Personagens ficam desligados até ele estar em execução.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Personagens e funções são listados cada um em duas colunas. Uma função mostra os personagens atribuídos a ela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "A alça de redimensionar a janela acompanha o canto arredondado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "As abas de favoritos usam os mesmos botões do resto do hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts explica o que digitar, e a lista e o editor usam os painéis compartilhados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "As páginas de Configurações começam no mesmo lugar. Perfis usa esses mesmos painéis para perfis de configuração e backup do personagem.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Gerenciar funcionalidades usa esses mesmos painéis. Cada funcionalidade mantém o ícone, o nome, a descrição e o interruptor. Os subaddons ficam em bolhas pequenas, três por linha, em colunas iguais. Addons independentes ficam dois por linha. Enquanto uma expansão está ligada, o cartão tem uma seta que abre os interruptores de tópico. Passar o mouse sobre uma funcionalidade ou um subaddon mostra o que ela faz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Abrir Gerenciar funcionalidades não trava mais o jogo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Aplicar e recarregar usa a recarga atual. Recarregar agora, e a tecla Recarregar a interface, recarregam a interface.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "A caixa de busca do hub, o menu do minimapa, os cartões de status e os alertas usam os painéis compartilhados. O painel Teste de interface pode mostrar um alerta e um alerta de instância.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "As janelas mostram 1W em vez de OneWoW quando o tamanho da fonte é +4 ou maior.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Os diálogos de confirmação colocam o título na barra de título, e Excluir usa o botão de perigo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "As janelas podem ser arrastadas pela barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "A barra de rolagem fica ao lado dos painéis, e não na borda da janela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "As barras de título mostram o ícone e o nome do OneWoW à esquerda, o nome da página no centro e Fechar à direita. Janelas estreitas encurtam o nome para 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "O brasão da barra de título ficou um pouco maior. Uma barra de título fina mantém o brasão menor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Fechar nessas barras de título usa um X. O ícone preto do OneWoW usa o brasão.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Tema - Ícone é um menu: Neutro, Horda 1 e 2, Aliança 1 e 2, Prata 1 e 2, Preto 1 e 2 e Sazonal.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "Sazonal deixa você escolher feriados de US, EU ou Ásia, ligar ou desligar o calendário do jogo e escolher um brasão reserva nessa mesma lista. O Véu de Inverno pode aparecer em dezembro, e o Natal fica com 25 de dezembro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "O botão de filtro da busca usa a imagem de filtro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Um favorito ligado usa a estrela preenchida, colorida com o destaque do tema. Um desligado usa a estrela vazia e fica esmaecido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "As barras de título ficam no topo da janela, na janela principal e nos diálogos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "As páginas mantêm a mesma largura quando uma barra de rolagem aparece. A barra fica na borda direita, e a página chega mais perto da parte de baixo da janela. Listas longas fazem o mesmo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "Os painéis de configurações agora deixam o mesmo espaço dos dois lados, inclusive nas três abas do Direct Deposit. As configurações de Catalog e Trackers cabem na janela enquanto você a redimensiona.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Uma seta pequena para baixo salta na parte de baixo da barra de rolagem quando ainda há mais para ver. Ela fica no mesmo lugar se você ocultar a barra e some quando você chega ao fim.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "A busca do hub fica na barra de título da janela principal, à esquerda de Voltar e Avançar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Voltar e Avançar usam as setas novas. Elas seguem o tema do mesmo jeito que Fechar, e um botão que você não pode usar fica esmaecido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Uma barra de título fina reduz Voltar, Avançar e o botão de recolher de uma nota fixada junto com Fechar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "No modo Fina, o fundo da barra de título agora acompanha os cantos arredondados da janela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Defina a barra de título como Nenhum e use o menu ao lado do brasão para os botões ocultos. Clique com o botão direito no brasão para mudar a barra de título ou fechar a janela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "Os resultados da busca abrem na barra em que você digitou. A barra flutuante leva a própria lista, e a barra do hub leva a dela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Clicar fora de uma barra de busca a limpa. Fechar o hub também limpa a busca do hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "Os resultados de colecionáveis mostram Coletado ou Não coletado à direita. Uma receita que um alt conhece mostra Coletado no alt. Títulos mostram Conhecido ou Não conhecido.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "A linha sob um resultado da busca diz o que é, depois de onde vem. Uma montaria do Posto Comercial aparece como Montaria - Posto Comercial. Decoração de moradia faz o mesmo. Linhas extras de origem ficam na dica ao passar o mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "A ajuda da busca usa o ícone de interrogação.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Adicionar aos Favoritos salva o desenho inteiro, inclusive camadas, cores e efeitos. Dê um nome e pressione Enter. Encontre de novo em Modelos predefinidos na lista de Favoritos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Escolha Personalizado para instruções de imagem. A interrogação abre o guia mesmo depois de você adicionar imagens. Passe o mouse sobre uma escolha de cor para ver o que ela faz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "O Icon Designer abre no desenho atual. Se você ainda não escolheu um, abrir o seletor e clicar em OK não adiciona mais um ícone. Usar padrão restaura a arte original, ou escolha Sem ícone para uma lista que começa sem um.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Personalize icones de notas, pinos de mapa, overlays e atalhos de busca. O Icon Designer permanece nessas listas criadas pelo jogador, alem de rotulos de bolsas, rastreadores, listas de compras, envios de correio e abas do banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Navegação do hub, Favoritos, cartões de addon no Início e notificações usam os ícones padrão. A Navegação do hub em Exibição agora só troca entre abas e menus.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Arredonde, anime e pinte o fundo, a moldura e o ícone separadamente. Escolha uma cor personalizada para cada camada ou use Tema 1 ou Tema 2 para seguir o tema.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Escolha Vincular ao modelo para atualizar cada ícone vinculado quando você mudar o modelo. Escolha Usar uma cópia para manter este ícone independente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Abra Opções especiais para mudar o tamanho dos pins ou mover uma sobreposição num item.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Edite ícones de sobreposição, indicadores de melhoria de equipamento e marcadores do cursor no Icon Designer. A arte que você já tem fica no lugar até você alterá-la.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "Em Configurações, escolha um brasão do OneWoW. Nas janelas da Blizzard com suporte, inclusive macros, use o Icon Designer para buscar e filtrar ícones do jogo. A Blizzard salva um único ícone, não um desenho em camadas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "A lista de artes inclui as pastas de ícones organizadas, como Letras, Números e Brasões. Brasões mostra cada brasão, inclusive as imagens de US, EU, Ásia, feriados de WoW e outros brasões. Bags & Items, Marcadores do mapa, Ícones de missão e as outras listas correspondentes mostram as imagens originais e as imagens das pastas novas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Tudo mostra cada imagem, inclusive os ícones do jogo. O menu de categorias começa com Tudo, Usados recentemente, Personalizado e OneWoW, depois as outras listas em ordem de nome.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "Desenhos salvos que usavam as pastas de ícones antigas mantêm as imagens.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "Desenhos salvos que ainda nomeavam as imagens redondas douradas antigas da raiz de Media agora carregam o conjunto substituto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "A interrogação ao lado de Busca abre a Ajuda de palavras-chave com a barra de título usual e o botão Fechar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Pré-visualize cores com o seletor de cor do OneWoW. Use a roda, digite valores RGB ou hex, ou escolha uma cor do tema. Marque cores com estrela para reutilizá-las junto das escolhas recentes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "As janelas usam uma borda na cor de destaque. Desligue em Configurações, Tema - Cor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Arraste janelas flutuantes, inclusive Novidades, pelas barras de título em todo o OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "O pedido do Pawn, e os avisos do Auctionator e do TSM, usam o mesmo diálogo de confirmação do resto do OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Novidades e o aviso de versão fecham com o botão Fechar normal.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Os diálogos de copiar dizem como copiar no seu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "Os resultados da busca abrem no painel compartilhado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Os alertas usam o painel compartilhado. A âncora de alertas está traduzida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Clicar na alça de redimensionar não faz mais a janela saltar. Arrastar mantém o canto superior esquerdo no lugar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Arraste o canto inferior direito de Mail, Direct Deposit ou Shopping List para redimensionar. Cada janela lembra o próprio tamanho.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "O hub, o Shopping List, o Direct Deposit, o Bags e as janelas de banco só diminuem se fossem sair da tela. Elas voltam ao tamanho preferido quando há espaço de novo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Os ícones da lista de addons mostram o brasão dourado do OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "O espaço de um recurso desligado no hub usa o brasão neutro grande.",
    ["WHATS_NEW_C_CORE_111"] = "Em Início e Gerenciar recursos, clique em um addon que não está instalado para copiar o link do CurseForge. Clique em um instalado, mas desligado, para ativá-lo.",
    ["WHATS_NEW_C_CORE_112"] = "A janela para obter o addon mostra o ícone, a descrição, o status e os links para copiar.",
    ["WHATS_NEW_C_CORE_113"] = "Ativar um recurso que o WoW não consegue carregar até recarregar agora pede para recarregar a IU e oferece um botão Recarregar IU.",
    ["WHATS_NEW_C_CORE_114"] = "Os icones de outros addons nao ficam mais rosas. Uma midia OneWoW ausente fica sem marca ate voce ligar o marcador rosa no painel de depuracao.",
    ["WHATS_NEW_C_CORE_115"] = "O Icon Designer permanece em notas, pinos, rastreadores, rotulos de bolsas, listas de compras, overlays, o marcador do cursor, atalhos de busca, envios de correio e abas do banco. Os botoes extras em Catalogo, AltTracker, Direct Deposit e na maioria dos blocos de QoL foram removidos.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Obter addons pelo Início",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Se você instalou só o OneWoW, o Início ainda lista os outros addons. Clique em um que não está instalado para copiar o link do CurseForge. Clique em um instalado, mas desligado, para ativá-lo. Gerenciar recursos faz o mesmo.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Menos botoes do Icon Designer",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "O Icon Designer permanece onde voce cria notas, listas, pinos, overlays e atalhos. Catalogo, AltTracker, Direct Deposit e a maioria dos blocos de QoL mantem os icones originais.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "O QoL foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "Funcionalidades do QoL lista os módulos mais juntos à esquerda. Cada bolha mantém o nome e a descrição, com o mesmo espaço das outras listas do QoL.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "O Ajudante de gemas, o pedido de coleta do botão do minimapa e as estatísticas de instância usam a barra de título padrão e o botão Fechar. A tela AFK usa o mesmo cabeçalho e mantém os controles de saída de sempre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "Abrir QoL no menu do minimapa e o ícone de QoL do Coletor levam ambos às Funcionalidades do QoL. O ícone de Portais vai direto para Portais.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Clique um ícone aprimorado no Coletor de botões do minimapa para abrir a página ou a janela. Clique de novo para fechá-la. O ícone do OneWoW vai para o Início, e um ícone vermelho do Dev Tools vai para Erros.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates voltou em Funcionalidades, Combate. Uma criatura que ainda conta para uma missão que você tem mostra um ícone de missão na placa de identificação, com a porcentagem ou a contagem de abates.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Mascote de companhia, Ajudante de gemas e Pedra-chave Mítica+ carregam no Retail. Mascote de companhia, Consumíveis de nível, Ferramentas de pesca, Graus de feitiço e Guia de rota carregam no Forever. Eles estavam presentes, mas não na lista de carga.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Desligar Tipos de item agora oculta o tipo do item nas dicas mesmo com Coleções ligado. O status de coleção continua aparecendo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "O botão de restaurar Masmorras e Raides mostra o ícone de Masmorras e Raides.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "Os detalhes do recurso não procuram mais uma imagem de prévia que nunca foi incluída.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "A aba Portais não gera mais erro ao desenhar os ícones de portal.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Quest Tools",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Quest Tools can skip daily, weekly, low level, and paid quests, take a quest from gossip, and track only the current zone. Right-click a tracked quest to pin it.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Ferramentas do minimapa",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "As ferramentas do minimapa podem girar com a direcao, mostrar a subzona e ocultar rastreamento, correio e calendario ate passar o cursor. O coletor tem uma disposicao em leque opcional.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Compra no mercador e copiar texto",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Shift-clique em um item do mercador para comprar uma pilha ou o maximo que voce pode carregar. Copiar texto pode copiar uma janela de chat, copiar enderecos da web e do Discord e mostrar o nivel do item nos links do chat.",
    ["WHATS_NEW_C_QOL_012"] = "Quest Tools can skip daily, weekly, low level, and gold or currency quests, take a quest from the gossip window, close a quest the game already gave you, and track only quests for the current zone. Right-click a tracked quest to pin it.",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "Minimap Button Collector has an optional fan layout.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "Technical IDs can show on one wrapping line.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "As dicas de IDs tecnicos nao geram mais erro ao passar o cursor sobre um feitico, item ou outra fonte de ID.",
    ["WHATS_NEW_C_QOL_024"] = "Ferramentas do minimapa: girar com a direcao diz que fica melhor em um mapa redondo. Os icones de depuracao mantem o lugar depois de ocultar, podem ficar um pouco fora do mapa, ocultam o nome da zona e o relogio ao posicionar, e Redefinir posicoes os devolve.",
    ["WHATS_NEW_C_QOL_025"] = "O Icon Designer permanece no marcador central do cursor, nos overlays e no seletor de icones de macro. Blocos do coletor, ferramentas de mapa, barra de bolsas, barras de missao, portais e as outras pecas do cursor mantem a arte original.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "O Dev Tools foi reescrito e otimizado. Ele carrega no Retail e no Forever e pode rodar com o OneWoW desligado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "O Teste de interface lista telas do Core, janelas e caixas de confirmação. Abra com /1wdt test, ou a aba Teste de interface. As prévias de confirmação só fecham. Bem-vindo é a janela real.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "A janela usa a mesma barra de título da janela principal do OneWoW. As abas ficam sob essa barra, e a alça de redimensionar acompanha o canto arredondado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "As abas do DevTool usam os mesmos botões da largura do texto das páginas favoritas do hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "A aba Eventos, o seletor de eventos e a janela de importar usam os painéis, botões e a barra de rolagem compartilhados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Erros, Monitor, Globais, Texturas e Fontes usam os painéis, botões e a barra de rolagem compartilhados. As listas e os rótulos seguem o tamanho da fonte.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "A aba Erros mantém um espaço igual entre as opções, a lista de erros, os detalhes e a análise.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Reproduzir no Monitor fica aceso enquanto está em execução, e Parar encerra. A lista mostra ícones de addon, inclui addons desligados, e a dica lista o que o addon faz.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "Os nomes de addon param antes dos números. Os gráficos de memória vão do valor baixo ao valor alto. Mostrar ativados, ligado por padrão, oculta addons desligados. O perfil de CPU pergunta com a confirmação compartilhada.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Monitorar este addon abre numa janela compartilhada, com um gráfico de memória ao vivo. A aba Monitor mostra o mesmo tipo de gráfico da sessão inteira.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Essa janela coloca a memória, a participação e a mudança desde que você a abriu numa bolha. Ao vivo e o gráfico de memória ficam na seguinte. CPU agora, média e pico têm a própria bolha e o gráfico. A pontuação de pico tem um gráfico sob os outros números.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "O Inspetor de frames usa os painéis e botões compartilhados. A hierarquia e os detalhes do frame seguem o tamanho da fonte e o idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "O Teste de interface adiciona uma aba DevTool ao lado de Core. Cada botão abre aquela tela do DevTool, ou a janela que essa tela usa, para você conferir o layout real.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "A aba Teste de interface lista essas seções na própria aba.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "O DevTool roda com o OneWoW desligado. Ele guarda uma cópia das janelas compartilhadas, e refresh_bundled_gui.py atualiza essa cópia antes de uma versão.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "Com o OneWoW desligado, o DevTool carrega quando está ativado e coloca o próprio botão no minimapa. Abra com /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "Com o OneWoW desligado, o botão do minimapa usa o brasão neutro.",
    ["WHATS_NEW_C_DEV_018"] = "As configuracoes podem abrir o painel de depuracao do OneWoW, e abri-lo no login, sem editar a flag do nucleo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "O AltTracker foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "Em Finanças, Receita, Despesas, Lucro e Carteira usam os mesmos painéis arredondados e sombras dos cartões abaixo. Sombras em Exibição ainda desliga essas sombras.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Clique uma linha de Finanças em qualquer ponto da linha para expandir ou recolher os detalhes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "A aba Banco saiu. Abra um inventário salvo de bolsas, banco, Bando de Guerra ou guilda no Bags Explorer, ou clique um local em Itens.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Itens abre com a barra de busca, os filtros e a lista completa de itens. Você não precisa redimensionar a janela primeiro. A aba não tem mais uma segunda barra de rolagem em volta da lista de itens. Busca e ordenação reutilizam a lista enquanto os preços de leilão carregam.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Leilões abre com a barra de busca, os filtros e a lista de leilões. Você não precisa redimensionar a janela primeiro.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Quando você envia correio a um alt rastreado, vê o remetente e o conteúdo marcados Em trânsito assim que o envio dá certo, mesmo antes de entrar naquele alt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Expandir um personagem em Profissões lista perícias, equipamento e receitas num bloco curto. Cada linha tem só a altura do texto, e os rótulos ficam no seu idioma. Quando a lista de receitas não está carregada, essa profissão mostra quantas receitas estão salvas, e o total de receitas no topo faz o mesmo em vez de terminar em /0.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Linhas expandidas em Progresso e Bloqueios colorem essas linhas em vez de imprimir o nome da cor depois das palavras.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "As listas de personagens dão a cada coluna espaço para o texto completo antes de dividir qualquer largura extra. Em Equipamento, Força e os outros atributos alargam com a janela até o número caber. Quando a janela fica larga o bastante, cada coluna permanece na linha.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "Em Equipamento, expandir um personagem nomeia cada espaço acima do equipamento.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Editar uma quantia de ouro usa os mesmos ícones de moeda ou letras, agrupamento e cores de dígito de Exibição - Moeda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "O painel de preços da casa de leilões usa a mesma janela, fonte e cores do resto do OneWoW, e o texto segue o seu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "A aba de preços volta a aparecer na casa de leilões quando você a abre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Varrer a casa de leilões inicia a varredura e avisa quando ela ainda está em recarga. O painel se divide em varredura, varredura automática e fonte de preço.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "Os preços da casa de leilões de uma varredura que parou cedo demais foram apagados, inclusive itens que mostravam todos o mesmo preço em ouro. Varra de novo na casa de leilões. A leitura começa assim que a casa envia a lista. O painel de preços mostra este reino, quando a última varredura terminou, quantos leilões leu, quantos preços salvou e quando você pode varrer de novo. Clique em Próxima varredura para iniciar uma. Você pode varrer de novo depois de 5 minutos. Dentro de 15 minutos ele avisa primeiro, porque a casa de leilões pode não enviar uma lista nova.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "Dados de preço da CL é um menu no painel da casa de leilões e nas configurações de valor das dicas. Ele lista OneWoW, Auctionator e TradeSkillMaster, e cada linha mostra se aquela fonte está instalada. Uma que não está instalada permanece na lista e não pode ser selecionada. Passe o mouse para ver o motivo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "O painel de preços da casa de leilões rola quando a fonte é maior. Varrer a casa de leilões tem a largura do rótulo. Última varredura, próxima varredura, leilões e preços usam a cor de texto normal, e Próxima varredura mostra uma marca de mouse porque clicar nela inicia uma varredura.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "As entradas de ouro de consertos, correio, vendedores e as outras fontes rastreadas seguem o seu idioma, inclusive as já salvas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "O AltTracker e os cartões de AFK e ESC agora contam o correio lido que ainda está na caixa de entrada, pulam correio expirado e mostram quando você coletou tudo. Os detalhes do correio quebram a linha e listam cada mensagem carregada, não só as primeiras 20.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "As mensagens de salvar e restaurar a barra de ações seguem o seu idioma.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "As configurações do AltTracker podem manter o personagem que você está jogando no topo das listas de personagens. Fixar o personagem atual vem ligado por padrão, depois dos favoritos. Desligue para ordenar só pela coluna escolhida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Essas configurações listam cada banco de dados salvo em duas colunas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Os avisos de tempo do leilão, a marca de EXP desativada e os ícones reserva de masmorra aparecem de novo.",
    ["WHATS_NEW_C_AT_025"] = "O AltTracker nao abre mais o Icon Designer a partir de nomes de personagem, linhas de classe, moedas, profissoes, concentracao ou o tempo de recarga da varredura do leilao. Essas linhas mantem os icones do jogo.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "O Catalog foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Janelas, listas e configurações do Catalog usam o layout compartilhado do OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "A busca do Catalog encontra entradas na janela do Catalog. A busca do hub também encontra itens, PNJs, missões, receitas e colecionáveis do Catalog.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "As listas do Catalog usam as linhas compartilhadas. Busca de itens e a maior parte das listas têm duas linhas. Missões têm três.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Cartões, listas e entradas de diário do Catalog podem usar a arte do Icon Designer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "As linhas de missão usam o status mais forte como ícone: concluída para o seu Bando de Guerra, concluída neste personagem, ativa neste personagem, concluída num alt rastreado, ativa num alt rastreado ou não iniciada. Uma marca vermelha significa que outro status também se aplica. Passe o mouse sobre o ícone para ver quais. A estrela de favorito fica no meio do lado direito.",
    ["WHATS_NEW_C_CAT_007"] = "As configuracoes do Catalogo nao oferecem mais o Icon Designer para favoritos, marcas de colecao ou icones de status de missao. Essas marcas mantem a arte original.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "O Bags foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "O armazenamento do Banco do Bando de Guerra agora lê cada aba do Bando de Guerra. Abra o Banco do Bando de Guerra uma vez para o Explorer mostrar os itens de cada aba.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "As visões Bolsa e Aba do Explorer mantêm cada espaço dentro da seção da bolsa ou da aba, e mostram cada aba salva do Bando de Guerra mais a bolsa de reagentes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "O Bags Explorer e o Bank Explorer usam a mesma lista. Banco do Bando de Guerra e Banco da guilda ficam no topo, depois o personagem atual, depois os Alts. Abra um personagem para escolher Bags, Banco ou o banco da guilda daquele personagem.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Desligar Borda de qualidade no Explorer remove as bordas na hora.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Os espaços vazios do Explorer usam o mesmo preenchimento escuro dos espaços do banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "O botão do Explorer diz Mudar para Explorer, ou Mudar para Bags / Mudar para Banco enquanto o Explorer está aberto.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Espaçamento vertical das categorias também muda o espaço na visão Categoria compacta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "Sobreposições de itens, Borda de qualidade e Mostrar espaços vazios têm um interruptor do Explorer. Inutilizável, esmaecer lixo, sobreposição de lixo e as outras opções de Tudo também atualizam o Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Configurações que valem para cada janela mostram Tudo acima do interruptor.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "O Histórico de busca pode guardar até 50 buscas. O padrão continua 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, Banco e Explorer usam os mesmos painéis arredondados do OneWoW que o resto da suíte. Grupos de categoria, busca e as barras de bolsa e banco não desenham mais caixas quadradas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "As configurações de Barras têm um interruptor do Explorer ao lado de Bags e Banco para a barra de busca, a barra de cabeçalho e o filtro de expansão. Mostrar lista do Explorer oculta a lista de personagens à esquerda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Os interruptores de barras de bolsa, banco e Explorer atualizam a janela aberta do mesmo jeito.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Os espaços de bolsa e banco usam um preenchimento mais escuro e uma borda mais grossa. O Explorer não acende mais cada espaço com o brilho de item novo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Os espaços do Explorer não usam mais a moldura azul de espaço de bolsa da Blizzard. Espaços vazios são o mesmo espaço escuro do OneWoW do resto do Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "O Explorer mostra as mesmas sobreposições, bordas de qualidade, esmaecimento de lixo e véu de inutilizável das bolsas e bancos ao vivo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "As configurações do Bags dão aos interruptores de Bags e Banco o próprio espaço de linha, então rótulos e interruptores não se sobrepõem mais.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Mover itens no banco atualiza a janela do banco do mesmo jeito que as bolsas se atualizam.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Clicar numa aba do banco e depois mudar para Categoria ou Lista não deixa mais as outras seções de aba na tela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Os itens do Explorer ficam dentro da janela de Bags ou Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "As configurações de Exibição se dividem em Exibição de itens e Posição das categorias. Os rótulos alinham à esquerda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "O Banco da guilda mostra de novo o menu de visão, a busca, o botão de categorias, os ícones de aba, o ouro e os controles de depósito.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "As configurações do Bags agrupam as opções compartilhadas. Sobreposições e Borda de qualidade têm cada uma um interruptor de Bags e um de Banco. Desligar as sobreposições deixa as bordas de qualidade no lugar.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Banco, Banco do Bando de Guerra e Banco da guilda abrem na visão Aba, então os itens ficam nos espaços e você pode deixar vãos. A visão Lista ainda ordena. Espaço entre categorias compactas vale para bolsas e bancos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Fechar automaticamente fecha as bolsas e o banco quando você sai de um vendedor, banco ou banco da guilda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "As listas dos menus abrem largas o bastante para os nomes completos dos itens, inclusive Expansão.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags e Banco compartilham uma exibição de inventário. Banco pessoal, Banco do Bando de Guerra e Banco da guilda abrem na mesma janela de Banco.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "O Explorer abre as bolsas de um personagem salvo, ou um banco pessoal, do Bando de Guerra ou da guilda salvo, como uma visão somente leitura dessas janelas. Escolha um personagem ou guilda na lista lateral. /1wbags explore também abre.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "As configurações do Bags começam com Uso. Substituição completa mantém as bolsas e bancos do OneWoW. Somente Explorer deixa as bolsas ao vivo com a Blizzard ou outro addon, e as teclas de bolsa, o botão do minimapa e /1wbags abrem o Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Exibição, barras, categorias e sobreposições ficam agrupadas. A visão de aba do banco é rotulada Aba. O banco da guilda tem visão Categoria.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Com a barra de título oculta, abra Configurações, Shopping List e Direct Deposit pelo menu ao lado do brasão em Bags, Banco e Banco da guilda.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Bolsa, banco, banco da guilda e o registro do banco da guilda seguem a barra de título. Fina, normal e nenhum devolvem esse espaço aos itens. Arraste a barra de título para mover a janela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Categorias, configurações, limpeza, o Shopping List, o Direct Deposit, salvar busca e depositar itens correspondentes usam os ícones novos.",
    ["WHATS_NEW_C_BAGS_035"] = "As marcas de origem no gerenciador de categorias mantem os pontos originais. Os icones de grupo ainda mudam no gerenciador. Clicar com o botao direito no cabecalho de grupo da visao de bolsas nao abre mais o Icon Designer. Os icones de aba do banco ainda usam o seletor de um icone.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "O Mail foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail e Shopping List mostram as mesmas Remessas. Crie ou edite qualquer remessa em qualquer das duas janelas. Excluir avisa que remove a remessa das duas, sem remover itens de Farm nem recuperar o correio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Escolha Remessa rápida (caixa) para enviar vários itens a um alt rastreado. Solte itens ou digite os IDs e defina cada quantidade. Até completar retoma envios parciais. Até você parar repete em cada visita à caixa de correio.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Remessas rápidas novas esperam Atividade > Processar na caixa de correio do remetente. Desligue Revisar antes de enviar para enviar automaticamente. Pedidos de Farm existentes continuam enviando automaticamente.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Escolha Remessa avançada (envelope) para funções, ouro, agendas e regras de busca ou uma lista de itens específicos. Configurações avançadas converte uma remessa rápida sem perder o remetente nem o progresso.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "A caixa de correio diminui para manter cada aba e botão na tela, inclusive em portáteis e em escalas maiores da interface. Você ainda pode arrastá-la.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "Os botões da caixa de entrada quebram a linha quando a janela fica estreita. Use Coletar por para correio de leilão e outras categorias. Marque uma carta para ver Coletar seleção, Retornar e Excluir. Cancelar aparece enquanto coleta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Abra as configurações do Mail pela engrenagem ao lado de Fechar, ou ao lado das abas se você ocultar a barra de título. Defina a coleta automática de ouro e itens lá ou mude para a caixa de correio do WoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Ligue o Modo seguro ao lado de Para para confirmar destinatários desconhecidos antes de enviar. Cancelar mantém o rascunho. O Modo seguro começa desligado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "O Mail impede você de enviar para si mesmo. Atividade mostra o motivo quando o WoW recusa um envio, em vez de relatar um tempo esgotado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "A barra Coletar da caixa de entrada agrupa Tudo, Ouro, Itens e Coletar por, com Ordenar por expiração à direita. Uma caixa de entrada vazia mostra uma mensagem e linhas esmaecidas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Escrever dá mais espaço para redigir. Os anexos usam os mesmos espaços do Bags, e o botão Enviar mostra o custo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Passar o mouse sobre uma remessa não causa mais um erro.",
    ["WHATS_NEW_C_MAIL_014"] = "As configuracoes de correio nao abrem mais o Icon Designer para fontes de endereco ou marcas de atividade. Os icones de envio permanecem. Os icones de funcao mantem so o nome da funcao.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "O Shopping List foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Abra Configurações pela engrenagem ao lado de Fechar. Se você ocultar a barra de título, a engrenagem vai para o lado das abas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Voltar de Configurações traz os itens de volta à vista.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Favoritos, contagens e controles da lista alinham à direita. Compras e Farm usam o mesmo destaque de seleção das outras listas do OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "As ordens de fabricação na barra lateral mostram o ícone Fabricar seguido do item que você está fazendo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Fabricar mostra as receitas ao lado dos materiais, inclusive quanto você tem, precisa e ainda falta. Receitas conhecidas aparecem primeiro. As colunas se empilham em janelas estreitas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "O banco pessoal agora conta junto com as bolsas e o Banco do Bando de Guerra mesmo com Buscar outros personagens desligado. Ligue para incluir bolsas e bancos de outros personagens e todos os bancos de guilda rastreados.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Bordas curvas mais suaves mostram quanto você tem de cada lista, ordem de fabricação ou item. Clique um item de compras para ver onde você tem cópias.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "Os nomes dos itens de compras alinham à esquerda e ficam numa linha. As contagens aparecem assim que você abre a lista, abaixo dos nomes mais longos.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Farm mostra a descrição acima das duas colunas e agrupa itens por origem. Selecione um item para locais e origens. Criar remessa preenche o item e a quantidade de uma remessa rápida.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Quantidades e ações ficam nas mesmas colunas. O ícone Fabricar esmaece quando não há receita. A estrela e a lixeira combinam com Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Passe o mouse sobre um item de Compras ou Farm para atalhos abaixo da dica. Farm explica como itens de todo o OneWoW são agrupados por origem.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Clique com o botao direito em uma lista e escolha Icone da lista para altera-lo. Escolha Sem icone para remove-lo.",
    ["WHATS_NEW_C_SL_014"] = "As listas de compras mantem um icone de lista. Os icones de lembrete e conclusao foram removidos. Os grupos de farm ainda tem um icone de grupo.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "O Direct Deposit foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "Em Ouro, escolha a regra da conta ou uma substituição do personagem, defina a quantia a manter e escolha depósito, saque ou ambos. Uma prévia mostra o que vai acontecer no banco e avisa se nenhum estiver selecionado.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Itens separa itens e reagentes vinculados ao Bando, itens a manter e a lista de depósito. Depositar Itens Agora só move os itens listados.",
    ["WHATS_NEW_C_DD_004"] = "O Direct Deposit nao oferece mais o Icon Designer em ouro, bando, guardar ou linhas da lista de itens. As mensagens de deposito usam o visto padrao, e as linhas de item mantem o icone do item.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "O Trackers foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Edite, fixe, exclua ou favorite um rastreador a partir da linha. Você também pode fixá-lo pela barra de detalhes. Escolha Editar para mudar o ícone.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "Cada rastreador tem linhas separadas para o título, os detalhes da categoria e o progresso. Excluir um rastreador pede confirmação.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "Em Novo, os modelos mostram ícones em cores completas e crescem para caber as descrições.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Passe o mouse sobre um rastreador fixado para ajustar a opacidade, travar o movimento ou o redimensionamento, ou ocultar a barra de rolagem. Cada rastreador mostra a barra quando precisa, por padrão. A roda do mouse ainda funciona com a barra oculta.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "Um rastreador fixado tem o mesmo botão de minimizar e o X das outras janelas fixadas. Clique duplo ou Shift-clique na barra de título para minimizar ou restaurar. Minimizado, ele mostra só a barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Um rastreador fixado vem para a frente quando você o abre. Clique uma janela fixada para trazê-la à frente do hub.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Editar num rastreador agora inclui Facção, profissão e evento do calendário. Esses filtros ocultam seções sem correspondência no rastreador fixado. Uma seção definida como Aliança ou Horda mostra isso no cabeçalho.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Se nada num rastreador fixado se aplica a este personagem, o pin diz isso em vez de ficar em branco.",
    ["WHATS_NEW_C_TR_010"] = "Criar lista personalizada nao pede mais um icone. Defina o icone depois em Editar lista.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "O Notes foi reescrito e otimizado. Ele roda só com o Core, no Retail e no Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes, Jogadores, PNJs, Zonas, OneWay Pins, Itens e Colecionáveis não rolam mais a página inteira. A lista ainda rola quando tem mais entradas do que cabem.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "As sete abas do Notes alinham o painel de controles, a caixa de busca, a lista e as barras de status. Quando os botões precisam de mais espaço, abra Adicionar para encontrá-los.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "Os painéis do editor usam o seu tema. As cores dos pins ainda aparecem nas entradas da lista e nas notas flutuantes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Busque acima da lista de OneWay Pins para filtrar pins e pacotes. Se só pins dentro de um pacote coincidem, abrir o pacote mostra esses pins. Mostrar pacotes desativados fica no painel de controles.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Configurações na aba OneWay Pins abre de novo.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Janela de zona fixada fica no painel de controles de Zonas. Passe o mouse para ver que ela mostra ou oculta cada janela flutuante de zona. O mesmo interruptor ainda está nas configurações do Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Desafixar uma nota de subzona deixa a nota da zona pai e a lista de OneWay Pins na tela.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Clique Editar numa nota fixada ou numa nota de zona para editá-la, ou na lista de pins para abrir OneWay Pins. Se a barra de título estiver oculta, escolha Editar no menu ao lado do brasão.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Passe o mouse sobre uma nota fixada ou uma nota de zona para o próprio controle de opacidade, Travar movimento, Travar redimensionamento e Ocultar barra de rolagem. O texto da nota e a lista de tarefas ocultam as barras de rolagem por padrão. Você ainda pode rolar as duas com a roda do mouse.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "A lista de OneWay Pins tem os mesmos controles ao passar o mouse na cor do diálogo de Pins. Ela mantém as próprias configurações e funciona sem uma nota de zona.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "Com Encaixar nas notas da zona ligado por padrão, a lista muda para o lado com mais espaço enquanto você arrasta a nota. Arraste a própria lista para soltá-la e salvar uma posição separada.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Clique duplo ou Shift-clique na barra de título de OneWay Pins para minimizar ou restaurar a lista. Ela permanece encaixada na mesma nota de zona quando você minimiza ou restaura qualquer das duas janelas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Mostrar notas de zona na lista agora usa o mesmo interruptor de Janela de zona fixada em Configurações. Ele mostra ou oculta todas as janelas de zona sem mudar quais notas você fixou.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Os ícones da lista brilham na cor da nota ou da classe, ou combinam com a qualidade do item quando disponível. O brilho agora cabe nos membros menores de conjunto em Colecionáveis. Os ícones de bandeira, bússola, pin, alerta e estrela voltam a aparecer para PNJs e Zonas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Os ícones de bandeira e bússola da nota usam as imagens redondas douradas substitutas.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "Os botões de recolher e abrir de uma nota fixada combinam com Fechar: mesmo tamanho, e seguem o tema em vez de ficarem claros.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Notas fixadas, notas de zona, a lista de OneWay Pins e rastreadores fixados compartilham o mesmo botão de minimizar, o X e o clique duplo. Minimizada, cada janela mostra só a barra de título.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Excluir numa nota usa a imagem da lixeira. Fixar usa a imagem do pin, propriedades da nota usa a imagem de configurações, e alerta usa a imagem de alerta. Criar ponto de rota num PNJ usa a imagem do caminho. Redefinir, adicionar e excluir numa tarefa usam essas imagens. Gerenciar categorias usa a imagem de gerenciar, ajuda usa a imagem de ajuda, e ordenar usa a imagem de ordenar.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins agora lista só os pacotes de Midnight. De Classic até The War Within, e Other, não estão mais incluídos. Importe uma string de pacote se ainda quiser esses pins. Os pins que você salvou não mudam.",
    ["WHATS_NEW_C_NOTES_021"] = "Os icones de alerta em Jogadores, NPCs, Zonas e Itens mantem a imagem de alerta padrao. O Icon Designer permanece em notas, jogadores, NPCs, zonas, suas categorias, listas e pinos.",
    ["WHATS_NEW_C_NOTES_022"] = "As linhas da lista e as linhas de categoria usam a imagem do designer para o Icon Designer. Depois de escolher um icone, a linha ainda mostra o icone escolhido.",
    ["WHATS_NEW_C_NOTES_023"] = "Itens e colecionaveis mantem o icone do item ou do colecionavel. Adicionar item e Propriedades do item mostram esse icone e nao abrem o Icon Designer.",

})
