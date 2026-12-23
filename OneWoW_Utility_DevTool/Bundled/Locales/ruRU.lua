-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "ruRU", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "Наложения OneWoW",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "Выбор значка",
    ["PICKER_BACKGROUNDS"] = "Фоны",
    ["PICKER_FRAMES"] = "Рамки",
    ["PICKER_ICONS"] = "Значки",
    ["PICKER_ADVANCED"] = "Доп. настройки",
    ["PICKER_SPECIAL"] = "Особые параметры",
    ["PICKER_PRESETS"] = "Шаблоны оформления",
    ["PICKER_LINK"] = "Связать с шаблоном",
    ["PICKER_COPY"] = "Использовать копию",
    ["PICKER_LINK_HINT"] = "Изменения этого шаблона применяются ко всем связанным значкам. При редактировании значка создается его копия.",
    ["PICKER_SAVE_AS"] = "Сохранить как",
    ["PICKER_DELETE_PROMPT"] = "Удалить сохраненное оформление?",
    ["PICKER_DELETED_HINT"] = "Связанные значки сохранят свой последний вид.",
    ["PICKER_NAME"] = "Название оформления",
    ["PICKER_FAVORITE_NAME"] = "Введите название для избранного и нажмите Enter или кнопку \"Сохранить как\".",
    ["PICKER_BAD_NAME"] = "Введите новое, еще не занятое имя.",
    ["PICKER_BAD_IMPORT"] = "Неверный код оформления.",
    ["PICKER_CODE"] = "Вставьте сюда код оформления.",
    ["PICKER_RESET_LAYER"] = "Сбросить слой",
    ["PICKER_RESET_ALL"] = "Сбросить все",
    ["PICKER_RESTORE"] = "Использовать стандартный",
    ["PICKER_NO_ICON"] = "Без значка",
    ["PICKER_NO_CUSTOM_ICON"] = "Нет своего значка",
    ["PICKER_ORIGINAL"] = "Оригинал",
    ["PICKER_TRANSPARENT"] = "Прозрачный",
    ["PICKER_CONTEXT"] = "Предпросмотр на",
    ["PICKER_NOTES"] = "Список заметок",
    ["PICKER_ITEM"] = "Предмет в сумке",
    ["PICKER_VISIBLE"] = "Видимый",
    ["PICKER_THEME"] = "Тема",
    ["PICKER_QUALITY"] = "Качество предмета",
    ["PICKER_NOTE_COLOR"] = "Цвет заметки",
    ["PICKER_TIP_ORIGINAL"] = "Сохранить исходные цвета этого слоя.",
    ["PICKER_TIP_CUSTOM"] = "Выберите оттенок для этого слоя. Чтобы изменить его позже, нажмите на образец цвета.",
    ["PICKER_TIP_THEME"] = "Использовать основной акцентный цвет темы. Он меняется вместе с темой.",
    ["PICKER_TIP_THEME2"] = "Использовать дополнительный акцентный цвет темы. Он меняется вместе с темой.",
    ["PICKER_TIP_CLASS"] = "Использовать цвет класса персонажа.",
    ["PICKER_TIP_QUALITY"] = "Использовать цвет качества предмета.",
    ["PICKER_TIP_NOTE"] = "Использовать цвет, заданный для заметки.",
    ["PICKER_TIP_RARITY"] = "Использовать цвет текущего уровня редкости.",
    ["PICKER_TIP_FACTION"] = "Использовать цвет фракции.",
    ["PICKER_ANGLE"] = "Поворот",
    ["PICKER_THICKNESS"] = "Толщина",
    ["PICKER_FLIP_X"] = "Отразить по горизонтали",
    ["PICKER_FLIP_Y"] = "Отразить по вертикали",
    ["PICKER_SHAPE"] = "Форма",
    ["PICKER_ADDITIVE"] = "Аддитивное смешивание",
    ["PICKER_PULSE"] = "Пульсация",
    ["PICKER_FADE"] = "Затухание",
    ["PICKER_BOUNCE"] = "Подскок",
    ["PICKER_SHAKE"] = "Тряска",
    ["PICKER_FLOAT"] = "Парение",
    ["PICKER_BREATHE"] = "Пульсирующее свечение",
    ["PICKER_ORBIT"] = "По орбите",
    ["PICKER_SPARKLE"] = "Искры",
    ["PICKER_SHIMMER"] = "Переливы",
    ["PICKER_INTENSITY"] = "Интенсивность",
    ["PICKER_REVERSE"] = "Сменить направление",
    ["PICKER_DELAY"] = "Пауза между повторами (с)",
    ["PICKER_RECENT"] = "Недавно использованные",
    ["PICKER_ATLASES"] = "Атласы Blizzard",
    ["PICKER_GAME"] = "Значки игры",
    ["PICKER_GAME_ONLY"] = "Только значки Blizzard. Выберите значок из игры или введите ID его файла.",
    ["PICKER_CREST_ONLY"] = "Выберите герб OneWoW.",
    ["PICKER_INPUT"] = "Атлас, ID файла, путь или имя файла",
    ["PICKER_CUSTOM_HELP"] = "Свои изображения",
    ["PICKER_CUSTOM_STEPS"] = "Поместите статичное изображение PNG, TGA или BLP прямо в эту папку:\n%s\n\nВ нижнем поле введите имя файла с расширением (например, MyIcon.png) и нажмите %s.",
    ["PICKER_CUSTOM_SIZE"] = "Избегайте анимации. Выбирайте небольшие файлы, например 128x128 пикселей. Крупные изображения после загрузки занимают больше памяти.",
    ["PICKER_INVALID"] = "Изображение недоступно.",
    ["PICKER_EMPTY"] = "Подходящих изображений нет.",
    ["PICKER_PRESET_GOLD"] = "Легендарное золото",
    ["PICKER_PRESET_RARE"] = "Редкий противник",
    ["PICKER_PRESET_DANGER"] = "Опасный NPC",
    ["PICKER_PRESET_QUEST"] = "Метка задания",
    ["PICKER_PRESET_TREASURE"] = "Сундук с сокровищами",
    ["PICKER_PRESET_NOTE"] = "Важная заметка",
    ["PICKER_PRESET_COLLECT"] = "Не хватает в коллекции",
    ["PICKER_PRESET_UPGRADE"] = "Улучшение экипировки",
    ["PICKER_ARTWORK"] = "Изображение",
    ["PICKER_LAYERS"] = "Слои",
    ["PICKER_LAYER"] = "Слой",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "Проверка интерфейса",
    ["DEBUG_PANEL_TITLE"] = "Отладка",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "Иконка под курсором",
    ["DEBUG_ICON_WATCH_TIP"] = "Наведите курсор на иконку OneWoW. Щелчок копирует путь к файлу. Правый щелчок или Escape выключает.",
    ["DEBUG_ICON_NONE"] = "Нет иконки OneWoW",
    ["DEBUG_ICON_MISSING"] = "Нет файла: %s",
    ["DEBUG_MISSING_PINK"] = "Розовый для отсутствующих файлов OneWoW",
    ["DEBUG_MISSING_PINK_TIP"] = "Красит отсутствующий файл OneWoW в розовый. Другие аддоны не затрагиваются. Выключено, пока вы это не включите.",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "Проверка конструктора значков",
    ["DEBUG_IDR_HINT"] = "Нажмите строку, чтобы открыть этот экран.",
    ["DEBUG_IDR_UNMARKED"] = "Не отмечено",
    ["DEBUG_IDR_COUNTS"] = "%d оставить, %d удалить, %d не отмечено",
    ["DEBUG_IDR_FILTER_ALL"] = "Все места",
    ["DEBUG_IDR_LOC_TODO"] = "Строка списка",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "Свойства заметки",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "Меню заголовка раздела",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "Меню строки шага",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "Пользовательский оверлей",
    ["DEBUG_IDR_LOC_SECTION"] = "Раздел",
    ["DEBUG_IDR_LOC_GROUP"] = "Значок группы",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "Задает значок выбранного поискового ярлыка",
    ["DEBUG_IDR_DOES_STANDALONE"] = "Открывает отдельный конструктор значков без цели",
    ["DEBUG_IDR_DOES_NOTE"] = "Задает значок этой заметки",
    ["DEBUG_IDR_DOES_TODO"] = "Задает значок пункта списка",
    ["DEBUG_IDR_DOES_CATEGORY"] = "Задает значок категории",
    ["DEBUG_IDR_DOES_PIN"] = "Задает вид этой метки",
    ["DEBUG_IDR_DOES_PACK"] = "Задает общий вид набора меток",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "Задает значок этого списка",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "Задает значок этого раздела",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "Задает значок этого шага",
    ["DEBUG_IDR_DOES_CURSOR"] = "Задает этот вид курсора",
    ["DEBUG_IDR_DOES_OVERLAY"] = "Задает этот значок оверлея",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "Открывает выбор одной иконки в окнах иконок Blizzard",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "Задает этот значок раздела",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "Задает этот значок категории",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "Задает этот значок группы",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "Выбирает значок вкладки банка",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "Задает этот значок отправления",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "Задает этот значок списка",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "Задает значок этой группы фарма",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "Выберите ярлык, затем используйте ссылку Конструктор значков.",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "Нажмите Добавить заметку, чтобы увидеть кнопку Конструктор значков.",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "Откройте свойства заметки, чтобы увидеть кнопку Конструктор значков.",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "Нажмите Управление категориями, чтобы увидеть значки категорий.",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins выключены. Включите их, чтобы проверить это место.",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "Откройте набор меток, затем Вид набора.",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "Щелкните правой кнопкой строку или ячейку из этой записи.",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "Нажмите Изменить у выбранного списка.",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "Нажмите Изменить у раздела.",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "Нажмите Изменить у шага.",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "Выберите Оверлей улучшения экипировки.",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "Выберите пользовательский оверлей.",
    ["DEBUG_IDR_HINT_MACROS"] = "Откройте выбор значка макроса, чтобы увидеть кнопку Конструктор значков.",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "Выберите категорию и поставьте Группировать по на что-то кроме нет.",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "Щелкните правой кнопкой вкладку банка, затем значок вкладки.",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "Выберите отправление.",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "Щелкните список правой кнопкой, затем Значок списка.",
    ["DEBUG_IDR_HINT_FARM"] = "Щелкните правой кнопкой заголовок группы фарма.",
    ["UITEST_CORE"] = "Ядро",
    ["UITEST_SCREENS"] = "Экраны",
    ["UITEST_POPUPS"] = "Окна",
    ["UITEST_CONFIRMS"] = "Подтверждения",
    ["UITEST_CAT_MAIN"] = "Основное",
    ["UITEST_CAT_DIALOGS"] = "Диалоги",
    ["UITEST_CAT_CONFIRMATIONS"] = "Подтверждения",
    ["UITEST_CAT_BUTTONS"] = "Кнопки",
    ["UITEST_CAT_CONTROLS"] = "Элементы",
    ["UITEST_BUTTON_VIEW"] = "Вид кнопки",
    ["UITEST_CONTROL_VIEW"] = "Вид элемента",
    ["UITEST_PREVIEW_LANG"] = "Язык проверки",
    ["UITEST_HINT"] = "Диалоги и подтверждения открывают настоящее окно. Их кнопки только закрывают. Строки кнопок и элементов показывают элемент аддона. Они не принимают щелчок.",
    ["UITEST_COPY_LINK"] = "Копировать ссылку",
    ["UITEST_COPY_TEXT"] = "Копировать текст",
    ["UITEST_PASTE"] = "Вставить",
    ["UITEST_AUCTIONATOR"] = "Уведомление Auctionator",
    ["UITEST_TSM"] = "Уведомление TSM",
    ["UITEST_CATALOG_REPORT"] = "Отчет каталога",
    ["UITEST_DELETE_ROLE"] = "Удалить роль",
    ["UITEST_DELETE_SHORTCUT"] = "Удалить ярлык",
    ["UITEST_SAMPLE"] = "Пример",
    ["UITEST_TOAST"] = "Оповещение",
    ["UITEST_TOAST_INSTANCE"] = "Оповещение подземелья",
    ["POPUP_TRIM"] = "Цветная кромка на всплывающих окнах",
    ["DROP_SHADOW"] = "Тени",
    ["TITLE_BAR_FILL"] = "Заливка заголовка",
    ["TITLE_BAR"] = "Заголовок",
    ["TITLE_BAR_NORMAL"] = "Обычный",
    ["TITLE_BAR_THIN"] = "Тонкий",
    ["HUB_NAV"] = "Навигация",
    ["HUB_NAV_DESC"] = "Списки или вкладки вверху окна.",
    ["HUB_NAV_DROPDOWNS"] = "Списки",
    ["HUB_NAV_TABS"] = "Вкладки",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "Невозможно загрузить этот аддон в бою - попробуйте снова после окончания боя.",
    ["LOAD_FAIL_OPTED_OUT"] = "Этот аддон мягко отключён для данного персонажа - сначала включите его в \"Управлении функциями\".",
    ["LOAD_FAIL_UNKNOWN"] = "Не удалось загрузить этот аддон.",

    ["HOME_TAB"] = "Главная",
    ["SEARCH_NO_RESULTS"] = "Нет подходящих настроек или функций.",
    ["PROFILES_SUBTAB"] = "Профили",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "Настройки интерфейса и аддонов",
    ["PROFILES_SETTINGS_DESC"] = "Сохраняет тему, язык, оверлеи, портал и все переключатели QoL OneWoW. Экспортируйте, чтобы поделиться, или импортируйте от другого игрока.",
    ["PROFILES_NAME"] = "Имя профиля",
    ["PROFILES_SAVE"] = "Сохранить профиль",
    ["PROFILES_IMPORT_PROFILE"] = "Импортировать профиль",
    ["PROFILES_IMPORT"] = "Импорт",
    ["PROFILES_EMPTY"] = "Профилей пока нет. Сохраните один выше.",
    ["PROFILES_DEFAULT_BADGE"] = "Стандарт учетной записи - обновляется сам",
    ["PROFILES_ACTIVE"] = "Активен",
    ["PROFILES_UPDATED"] = "Обновлено: %s",
    ["PROFILES_SAVED_AT"] = "Сохранено: %s",
    ["PROFILES_CORE"] = "Ядро",
    ["PROFILES_CORE_DETAIL"] = "Ядро (%s)",
    ["PROFILES_QOL"] = "QoL (%d modules)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "Экспорт",
    ["PROFILES_LOAD"] = "Загрузить",
    ["PROFILES_RESTORE_NOW"] = "Восстановить сейчас",
    ["PROFILES_SELECT_ALL"] = "Выбрать все",
    ["PROFILES_DELETE_TITLE"] = "Удалить профиль",
    ["PROFILES_DELETE_MSG"] = "Удалить профиль настроек %s? Это нельзя отменить.",
    ["PROFILES_NAME_EMPTY"] = "Имя профиля не может быть пустым.",
    ["PROFILES_NAME_RESERVED"] = "Имя %s зарезервировано.",
    ["PROFILES_SAVED_OK"] = "Профиль настроек сохранен: %s",
    ["PROFILES_IMPORTED_OK"] = "Профиль настроек импортирован: %s",
    ["PROFILES_IMPORT_FAIL"] = "Импорт не удался: %s",
    ["PROFILES_EXPORT_TITLE"] = "Экспорт профиля: %s",
    ["PROFILES_EXPORT_HINT"] = "Выделите все и скопируйте (Ctrl+A, Ctrl+C), чтобы поделиться профилем:",
    ["PROFILES_EXPORT_FILE"] = "-- Профиль настроек OneWoW\n-- Версия: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "Импорт профиля настроек интерфейса и аддонов",
    ["PROFILES_IMPORT_HINT"] = "Вставьте экспортированные данные ниже и нажмите Импорт:",
    ["PROFILES_ERR_EMPTY"] = "Пустой ввод",
    ["PROFILES_ERR_PARSE"] = "Ошибка чтения",
    ["PROFILES_ERR_EXEC"] = "Ошибка выполнения",
    ["PROFILES_ERR_FORMAT"] = "Неверный формат",
    ["PROFILES_ERR_UNKNOWN"] = "Неизвестная ошибка",
    ["PROFILES_IMPORTED_NAME"] = "Импортирован",
    ["PROFILES_IMPORTED_DEFAULT"] = "Импортированный стандарт",
    ["PROFILES_CHAR_TITLE"] = "Резервная копия персонажа",
    ["PROFILES_CHAR_DESC"] = "Сохраняет полную настройку персонажа: клавиши, макросы, настройки игры, включенные аддоны и данные OneWoW. Экспортируйте, чтобы восстановить на альте или поделиться.",
    ["PROFILES_CHAR_KEYBINDS"] = "Клавиши",
    ["PROFILES_CHAR_ACC_MACROS"] = "Макросы учетной записи",
    ["PROFILES_CHAR_CHAR_MACROS"] = "Макросы персонажа",
    ["PROFILES_CHAR_GAME"] = "Настройки игры",
    ["PROFILES_CHAR_ADDON_SET"] = "Набор аддонов",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "Настройки аддонов",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "Профилей персонажа пока нет.",
    ["PROFILES_CHAR_SAVED_BY"] = "Сохранил %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "Клавиши (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "Макросы учетной записи (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "Макросы персонажа (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "Аддоны (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "Настройки аддонов (%d)",
    ["PROFILES_CHAR_RESTORE"] = "Восстановить",
    ["PROFILES_CHAR_DELETE_TITLE"] = "Удалить профиль персонажа",
    ["PROFILES_CHAR_DELETE_MSG"] = "Удалить профиль персонажа %s? Это нельзя отменить.",
    ["PROFILES_CHAR_SAVED_OK"] = "Профиль персонажа сохранен: %s",
    ["PROFILES_CHAR_DELETED"] = "Профиль персонажа удален: %s",
    ["PROFILES_CHAR_RESTORED"] = "Профиль персонажа восстановлен: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "Нужна перезагрузка интерфейса, чтобы применить изменения.",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "Нужна перезагрузка",
    ["PROFILES_CHAR_RELOAD_MSG"] = "Нужна перезагрузка интерфейса, чтобы применить восстановленные настройки. Перезагрузить сейчас?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "Перезагрузить сейчас",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "Восстановить профиль: %s",
    ["PROFILES_CHAR_SELECT"] = "Что восстановить:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "Выделите все и скопируйте (Ctrl+A, Ctrl+C), чтобы поделиться профилем:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- Профиль персонажа OneWoW\n-- Версия: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "Импортировать профиль персонажа",
    ["PROFILES_CHAR_IMPORTED"] = "Профиль персонажа импортирован: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "Достигнут предел макросов, пропущено: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "Нет имени профиля",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d клавиш",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d макросов учетной записи",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d макросов персонажа",
    ["PROFILES_CHAR_N_GAME"] = "%d настроек игры",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d изменений набора аддонов",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d настроек аддонов",
    ["MANAGE_FEATURES_SUBTAB"] = "Управление функциями",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "Роли и твинки",
    ["ROLES_ALTS_TITLE"] = "Роли и твинки",
    ["ROLES_ALTS_DESC"] = "Создавайте роли (например, Ремесленники или Мейны), назначайте персонажей и управляйте тем, кого отслеживает OneWoW. Роли позволяют подсказкам показывать информацию о твинках только для нужных персонажей.",
    ["ROLES_ALTS_NEED_AT"] = "Роли и альты требуют OneWoW AltTracker.",
    ["ROLES_ALTS_INSTALL"] = "Установить",
    ["ROLES_SECTION"] = "Роли",
    ["ROLES_SECTION_DESC"] = "Группируйте персонажей в именованные роли. Персонаж может входить в любое число ролей. Подсказки с ограничением по твинкам могут использовать эти роли.",
    ["ROLE_PRIORITY_DESC"] = "В разделе \"Управление функциями\" для каждой функции действует настройка первой роли, в которой она задана. Настройки персонажа важнее настроек ролей.",
    ["ROLE_MOVE_UP"] = "Переместить роль вверх",
    ["ROLE_MOVE_DOWN"] = "Переместить роль вниз",
    ["ROLES_NEW_BTN"] = "+ Новая роль",
    ["ROLES_NONE"] = "Ролей пока нет. Создайте первую.",
    ["ROLES_MEMBER_COUNT"] = "%d персонаж(ей)",
    ["ROLES_ASSIGN_BTN"] = "Назначить",
    ["ROLES_NEW_TITLE"] = "Новая роль",
    ["ROLES_RENAME_TITLE"] = "Переименовать роль",
    ["ROLES_NAME_LABEL"] = "Название роли",
    ["ROLES_DELETE_CONFIRM"] = "Удалить роль \"%s\"? Данные персонажей сохранятся; удалится только группировка по роли.",
    ["ROLES_ASSIGN_NONE"] = "Персонажи не найдены.",
    ["CHAR_LIST_TITLE"] = "Списки персонажей",
    ["CHAR_LIST_DESC"] = "Выберите, что показывать при выборе персонажа в OneWoW. Имя видно всегда. Если имена совпадают, рядом указан игровой мир. Члены гильдии появляются только там, где можно выбрать других игроков.",
    ["CHAR_LIST_GUILD"] = "Включать членов гильдии",
    ["CHAR_LIST_COLOR"] = "Использовать цвета классов в списках",
    ["CHAR_LIST_REALM"] = "Показывать игровой мир",
    ["CHAR_LIST_LEVEL"] = "Показывать уровень",
    ["CHAR_LIST_RANK"] = "Показывать звание в гильдии",
    ["CHARS_SECTION"] = "Персонажи",
    ["CHARS_SECTION_DESC"] = "Все персонажи, по которым есть данные в OneWoW. Выберите удалённых или переименованных в игре персонажей и удалите их из всех баз OneWoW. После удаления интерфейс перезагрузится.",
    ["CHARS_NEED_ALTTRACKER"] = "Загрузите AltTracker, чтобы просматривать и управлять персонажами.",
    ["CHARS_REMOVE_BTN"] = "Удалить выбранных",
    ["CHARS_COUNT"] = "Найдено персонажей во всех базах: %d",
    ["CHARS_NONE"] = "Персонажи ни в одной базе не найдены.",
    ["CHARS_ROLES_LABEL"] = "Роли:",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "Подтвердить удаление",
    ["CHARS_REMOVE_CONFIRM"] = "Безвозвратно удалить %d персонаж(ей) из ВСЕХ баз OneWoW?\n\n|cFFFF6666%s|r\n\nОтменить нельзя. Интерфейс будет перезагружен.",
    ["CHARS_REMOVE_NONE_SELECTED"] = "Персонажи не выбраны.",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "Роли персонажей, фильтр твинков в подсказках и удаление персонажей из баз OneWoW - в Настройки / %s.",
    ["SETTINGS_ROLES_ALTS_BTN"] = "Открыть Роли и твинки",
    ["HOME_STANDALONE_ADDONS"] = "Отдельные аддоны",
    ["HOME_STATUS_NOT_FOUND"] = "Не найдено",
    ["PLACEHOLDER_ENABLE_POINTER"] = "Включить из",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "Это представление объединяет данные из нескольких аддонов. Включите любой из источников ниже в разделе \"Управление функциями\", чтобы видеть предметы.",
    ["HOME_MINIMAP_PLACEHOLDER"] = "Скоро",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "Нажмите, чтобы переключить OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "Загружено модулей: %d",
    ["MINIMAP_RIGHT_CLICK"] = "Правый клик для настроек",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "Нажмите Ctrl+C для копирования",
    ["COPYPASTE_HINT_COPY_MAC"] = "Нажмите Cmd+C для копирования",

    ["WIZARD_TITLE"] = "Добро пожаловать в OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "Применить к:",
    ["MANAGE_SCOPE_ALL"] = "Все персонажи",
    ["MANAGE_INHERIT"] = "Сбросить исключения",
    ["MANAGE_CUSTOMIZED"] = "Настроено",
    ["MANAGE_ROLE_PREFIX"] = "Роль: %s",
    ["MANAGE_OFFLINE_HINT"] = "Сохранённые настройки вступят в силу при следующем входе в игру. Отключённые в WoW модификации нужно включить в списке модификаций.",
    ["MANAGE_SCOPE_HELP"] = "Персонажи наследуют настройки сначала от ролей, затем из раздела \"Все персонажи\". Если выбрать \"Сбросить исключения\", при применении изменений восстановятся унаследованные настройки.",
    ["MANAGE_RESET_PENDING"] = "При применении изменений исключения будут сброшены.",
    ["MANAGE_ROLE_MISSING"] = "Эта роль удалена. Выберите другую цель.",
    ["MANAGE_CURRENT"] = "%s (текущий)",
    ["MANAGE_KEEP_EDITS"] = "Перенести только несохранённые изменения на новый выбранный объект или отменить их?",
    ["MANAGE_ROLE_HINT"] = "Настройки этой роли важнее настроек раздела \"Все персонажи\". Роли с более высоким приоритетом и личные настройки персонажа по-прежнему имеют преимущество. Изменения вступят в силу при следующем входе в игру.",
    ["MANAGE_ACCOUNT_HINT"] = "Это настройки по умолчанию для всех персонажей. Индивидуальные настройки ролей и персонажей сохраняются.",
    ["WIZARD_HERO_TITLE"] = "Создайте свою конфигурацию OneWoW",
    ["WIZARD_HERO_SUBTITLE"] = "Выберите аддоны, которыми вы действительно пользуетесь. OneWoW управляет вспомогательными модулями данных.",
    ["WIZARD_HERO_DESC"] = "Начните с предустановки, затем настройте каждую карточку функции. Неотмеченные аддоны полностью отключаются после перезагрузки, поэтому не используют память, ЦП или SavedVariables.",
    ["WIZARD_HERO_CALLOUT"] = "Умный мастер настройки",
    ["WIZARD_PRESET_MINIMAL"] = "Минимальная",
    ["WIZARD_PRESET_MANUAL"] = "Ручная",
    ["WIZARD_APPLY_TOOLTIP"] = "Применить без перезагрузки. Повторное включение мягко отключённой функции загружает её сейчас. Неотмеченные функции перестают загружаться при следующей перезагрузке или входе.",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "Используйте \"Применить и перезагрузить\": повторное включение аддона, отключённого в списке аддонов WoW, требует перезагрузки.",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "Нет ожидающих изменений для применения.",
    ["WIZARD_APPLY_RELOAD"] = "Применить и перезагрузить",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "Записать изменения в список аддонов WoW и перезагрузить сейчас. Используйте это, чтобы полностью отключить функцию в списке WoW или снова включить отключённую там.",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "Перезагрузка не нужна. Используйте \"Применить\" или кнопку \"Загрузить аддон\" в каждой строке для мягкого включения/отключения.",
    ["WIZARD_LOAD_ADDON"] = "Загрузить аддон",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "Загрузить эту функцию сейчас, без перезагрузки.",
    ["WIZARD_LOAD_DATA_ADDONS"] = "Загрузить аддоны данных",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "Загрузить эту функцию и выбранные аддоны данных сейчас, без перезагрузки.",
    ["WIZARD_DONT_SHOW_AGAIN"] = "Больше не показывать",
    ["WIZARD_GROUP_FEATURES"] = "Основные функции",
    ["WIZARD_SUMMARY_SELECTED"] = "Выбранные аддоны",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "Модули данных",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "База заданий и отслеживание выполнения для этого дополнения и предыдущего.",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "Данные заданий от Classic до Dragonflight. Загружаются при просмотре старых дополнений, поиске всех заданий или наград.",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "НИП, торговцы, сражения и сведения о продаже в поиске предметов.",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "Названия и идентификаторы предметов для поиска предметов, добычи журнала, торговцев и рецептов.",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "Места, НИП, задания, предметы и метки этого дополнения. Открытие вкладки Catalog загружает эти данные. Снимите тему, чтобы пропустить её.",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "Строки Catalog без дополнения. Они переходят в дополнение, когда мы его знаем.",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "Отключение архива заданий",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "В Catalog:\n• Задания от Classic до Dragonflight пропадут со вкладки заданий, из поиска и из наград Item Search\n\nТекущее и предыдущее дополнения по-прежнему берутся из пакета заданий.",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "Отключение Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Сам Catalog:\n• Все вкладки Catalog пусты\n• Данные дополнений, Other и профессий не загружаются\n\nВ других местах:\n• Карточки зоны ESC и AFK без данных о зоне или подземелье\n• Подсказки предметов без источников добычи, торговцев, заданий и рецептов\n• Панель профессий QoL без рецептов Catalog\n• Обнаружение крафта, заказы и выбор рецептов ShoppingList пусты\n• Места профессий и знание рецептов AltTracker ограничены\n\nИспользуйте Применить и перезагрузить, чтобы убрать Catalog из памяти, если он уже загружен в этой сессии.",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "Отключение базы предметов",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "В Catalog:\n• Имена и строки поиска предметов редеют\n• Добыча журнала, ассортимент торговцев и рецепты теряют встроенные имена предметов до живого заполнения\n\nВ других местах:\n• Трекер предметов QoL и другие экраны, которые связывают идентичность предмета, ждут живые имена",
    ["WIZARD_SUMMARY_RELOAD"] = "Состояние перезагрузки",
    ["WIZARD_SUMMARY_PENDING"] = "Ожидающие изменения",
    ["WIZARD_RELOAD_TEXT"] = "Выбор функций сохранён. Перезагрузить интерфейс для применения?",
    ["WIZARD_RELOAD_NOW"] = "Перезагрузить сейчас",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "Межперсонажная панель для прогресса, золота, профессий, банка, аукционов и блокировок.",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "Энциклопедия набора: журналы, NPC, профессии, задания, источники предметов, коллекции и жилище. Другие окна OneWoW тоже используют эти данные.",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "Делайте заметки о персонажах, игроках, НИП, зонах, предметах и OneWay Pins.",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "Свои метки на карте мира и миникарте. Отключает вкладку, значки и меню добавления. Сохраненные метки остаются.",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "Создавайте свои списки отслеживания, руководства, ежедневные, еженедельные и задачи.",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "Пакет функций для автосбора, авторемонта, координат, средств передвижения, панелей и переключателей интерфейса.",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "Единый интерфейс сумок, банка и банка гильдии с категориями, сортировкой и импортом.",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "Списки покупок и материалов для создания с учётом профессий и инвентаря твинков.",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "Автоматизирует перемещение золота и предметов между вашим персонажем и банком отряда.",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "Замена почтового ящика с выборочным сбором, адресной книгой и логистическими отправлениями твинкам.",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "Инструменты разработчика для инспекции рамок, событий, ошибок, глобальных переменных и просмотра атласа.",

    ["HOME_COMMAND_OPTIONS"] = "Параметры команд",
    ["HOME_SUMMARY_FORMAT"] = "%d аддонов загружено | %d требуют внимания",
    ["HOME_SUMMARY_FORMAT_ONE"] = "%d аддонов загружено | %d требует внимания",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s включён, но не загружен. Загрузите его в \"Управление функциями\".",
    ["HOME_ATTENTION_RELOAD"] = "%s включён. Есть изменения, для их применения нужно перезагрузить интерфейс.",
    ["HOME_ATTENTION_DIMINISHED"] = "%s работает без %s. Некоторые функции ограничены - см. \"Управление функциями\".",
    ["HOME_ATTENTION_BROKEN"] = "%s не удаётся загрузить: %s",
    ["HOME_ATTENTION_DISMISS"] = "Скрыть",
    ["HOME_NOT_INSTALLED"] = "Не установлено",
    ["FEATURE_GET_MISSING"] = "%s не установлено. Скопируйте ссылку CurseForge, установите его и перезагрузите интерфейс.",
    ["FEATURE_GET_PACK_MISSING"] = "%s не установлено. Оно входит в %s. Скопируйте ссылку CurseForge, установите его и перезагрузите интерфейс.",
    ["FEATURE_GET_DISABLED"] = "%s установлено, но выключено. Включите его, чтобы пользоваться.",
    ["FEATURE_GET_HARD_DISABLED"] = "%s отключено в списке модификаций. Включите его и перезагрузите интерфейс. Можно также скопировать ссылку CurseForge и установить заново.",
    ["FEATURE_GET_NOT_LOADED"] = "%s включено, но не загружено. Загрузите его сейчас.",
    ["FEATURE_GET_LOAD_FAILED"] = "%s не удалось загрузить: %s",
    ["FEATURE_GET_LINKS"] = "Ссылки",
    ["FEATURE_GET_COPY"] = "Копировать",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "Ссылки пока нет",
    ["FEATURE_GET_RELOAD_HINT"] = "Скопируйте ссылку ниже, установите модификацию и перезагрузите интерфейс.",
    ["HOME_WHATS_NEW"] = "Что нового",
    ["WHATS_NEW_TITLE"] = "Что нового - %s",
    ["WHATS_NEW_DONT_SHOW"] = "Не показывать снова, пока аддон не обновится",
    ["WHATS_NEW_NO_NOTES"] = "Нет заметок для этой версии.",
    ["WHATS_NEW_UPDATED"] = "Обновлено",
    ["WHATS_NEW_FOOTER"] = "Список выше - все изменения этого аддона. Кнопка Заметки о выпуске открывает копию на вики.",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "Заметки о выпуске",
    ["WHATS_NEW_H_HOME_BODY"] = "\"Требует внимания\" на главной показывает только реальные проблемы (несовпадение версии, сбои загрузки, отсутствующие пакеты данных) - не функции, которые вы отключили. Некритичные можно отклонить.",
    ["WHATS_NEW_H_SLASH_TITLE"] = "Слэш-команды",
    ["WHATS_NEW_H_SLASH_BODY"] = "Некоторые команды чата изменились. Если старые имена стоят в макросах, обновите их. Панель сумок: /1wbb. Копирование текста: /1wcopytext или /1wct.",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "Поиск в хабе",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "Введите запрос в поле поиска на заголовке OneWoW, чтобы открыть настройку, функцию или окно. Короткие вопросы работают: попробуйте popup pins.",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "Параметры",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "Переключатели Вкл/Выкл - одна кнопка с текущим состоянием (мягкий зелёный Вкл, приглушённый Выкл с красным текстом). В строках заголовок и описание слева, Вкл/Выкл справа - в Bags, функциях QoL, подсказках и др.",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - Порталы",
    ["WHATS_NEW_H_PORTALS_BODY"] = "Порталы ESC сохраняют всплывающее меню 1-го сезона и добавляют ряд 2-го сезона, который можно показать или скрыть. Телепорты подземелий 2-го сезона Midnight включены. Неизвестные порталы могут отображаться затемнёнными, а размер значков ESC можно менять в настройках или при открытом меню.",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - Подсказки",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "Трекер предметов больше не показывает скрытые или служебные задания в блоке Откуда взять и не показывает ID заданий или достижений в этих строках. Если Catalog включен, но эти данные не в памяти, там написано Данные каталога не загружены.",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "Рецепты профессий актуальны от Classic до Midnight (патч 12.1): материалы, ранги навыка и где изучить рецепт, если мы знаем. Названия следуют языку игры. Количества есть/нужно, Под рукой и Есть материалы работают, когда доступен Storage.",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "Задания загружаются с каждым включенным дополнением. Списки Classic до Midnight (патч 12.1) уже с метками и текстом, которые у нас есть. Открытие задания, смена дополнения или фильтров выполнения, разговор с квестодателями и сдача наград больше не подвисают. Нажмите имя начала или сдачи, чтобы открыть этого человека в NPC Catalog. Задание, которое вы берете, а мы не приложили, сохраняется.",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "Вкладка Vendors показывает торговцев от Classic до Midnight до визита. Имена, зоны и названия предметов заполняются, пока вы смотрите, а у обычных товаров магазина показывается цена в золоте. Торговцы жилья, интенданты, PvP, гильдии и вылазок поставляются с типом. Открытие торговца по-прежнему заполняет остальное. Фильтр по дополнению, зоне, валюте или типу.",
    ["WHATS_NEW_H_MAIL_BODY"] = "У почтового ящика WoW UI / One UI переключает на стандартный почтовый ящик WoW и обратно, не отключая Почту. WoW UI пропускает автосбор и автозапуск отправлений. /1wmail или мини-карта возвращают к One UI.",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "Авто-средство передвижения",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "Авто-средство передвижения приостанавливается в бою и в других ситуациях с ограничением аур, определяет незаметность без сканирования скрытых эффектов и больше не выдаёт ошибку, когда данные аур ограничены. Подсказки средств передвижения игроков используют ту же защиту.",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Добыча Journal совпадает с путеводителем. Карточки мира показывают мировых боссов и редких, у каждого своя добыча, плюс достижения Исследовать и Искатель приключений этого дополнения. Тип подземелья также показывает зоны и города. Хаб мира остается полным списком; булавка на редком, боссе или достижении открывает карточку места, если зона известна. Города и открытые зоны каждого дополнения идут с Journal. На карточках боссы, редкие, предметы и достижения. Добыча с нескольких редких указана у каждого. Дополнительная добыча с известным боссом или редким идет в эту встречу; остальное остается в Общая добыча. Значки источника отмечают путеводитель или данные OneWoW. Если AllTheThings загружен, Journal показывает ATT обнаружен и может добавить то, что есть вживую. Вылазки по-прежнему в The War Within и Midnight. Открытие Journal и карточек больше не подвисает.",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "В настройках сумок >> Общие можно независимо заменять сумки, банк (личный и отряд вместе) и гильдейский банк. Ищите #disenchantable (#de) для предметов, которые можно распылить, и #midnights1 / #midnights2 для экипировки 1-го и 2-го сезона Midnight.",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - Заказы на предметы",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "Вы даете показывает реагенты, которые у вас уже есть. Включите Показывать только недостающие материалы, чтобы скрыть их. Столбец Золото может показывать только золото. Наведите курсор на строку, чтобы увидеть серебро и медь. Параметр находится в разделе Столбцы.",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - Браузер значков",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "В функциях QoL есть модуль \"Браузер значков\". Ищите и фильтруйте значки макросов, вкладок банка, вкладок банка гильдии, комплектов экипировки и нарядов трансмогрификации.",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "Рейды Прогресса считают боссов по сохранениям рейда и Путеводителю по приключениям. Приливный грот включает еженедельное убийство в режиме Мир. Столбцы эпохальный+ используют карты этого сезона, поэтому лучшие забеги видны без английских названий.",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "Начало боя с боссом в старом подземелье или рейде больше не вызывает ошибку.",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "Стрелка маршрута в QoL выбирает, куда щелчок отправляет координату: метку карты Blizzard или TomTom, если этот аддон включен. TomTom показывает Не обнаружено, пока он не загружен. Тот же выбор охватывает шаги трекеров, OneWay Pins, торговцев, НИП и камень возвращения.",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "Новая функция - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "Сохраняйте банки, верстаки, торговцев и любые другие места. Метки остаются на карте мира и миникарте с вашими значками. Откройте Notes >> OneWay Pins или кнопку метки OneWoW на карте мира. Щелчок правой кнопкой по своему фрейму юнита ставит метку у ног, по фрейму любого НИП - закрепляет этого НИП. Найти место ищет НИП в зоне. Показывать список меток в зоне (включено по умолчанию) открывает список меток с Показывать в закрепленном окне. Нет меток - нет списка. Список работает и без заметки. Перетащите его, чтобы сохранить отдельное положение, или наведите на него курсор и выберите Прикрепить к заметкам о зоне, чтобы список перемещался вместе с закрепленной заметкой. Анимация меток на миникарте по умолчанию выключена. OneWay Pins включается и выключается в управлении функциями в разделе Notes. Карта, клик и размер - в панели настроек OneWay Pins. Меню клика по карте можно выключить в этой панели. Если включено, добавление с карты мира по умолчанию через Ctrl-ПКМ.",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - Наборы меток",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "Группируйте OneWay Pins в набор. Одна строка на вкладке меток означает всю группу. Импортированные наборы редактируются как свои: добавляйте, удаляйте, переименовывайте и меняйте порядок. Правый щелчок по метке или набору открывает дополнительные действия. Отключите набор, чтобы скрыть все его метки на карте. Задайте оформление набора или свой значок, фон и эффект для одной метки. Импортируйте или экспортируйте строку либо отправьте метку в набор.",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "Обновленная база данных",
    ["WHATS_NEW_H_DATABASE_BODY"] = "На главной и в Управлении функциями данные Catalog по дополнениям, плюс Прочее и профессии. Включите дополнение, чтобы оно работало на каждой вкладке Catalog. Открытие Зон, НИП, заданий или поиска предметов загружает эти данные. Снимите тему под дополнением, если эта вкладка должна её пропустить.",
    ["WHATS_NEW_H_ESC_TITLE"] = "Меню ESC",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC теперь показывает карточку персонажа, карточку зоны и Порталы. Почта, прочность и уведомления об аукционе на карточке персонажа: наведите для подробностей, нажмите, чтобы открыть. Карточка зоны сохраняет значки оповещения о предметах; наведите на Заметки, чтобы увидеть заметку зоны. Если каталог зон не загружен, карточка об этом пишет: левый щелчок все равно открывает эту зону, правый загружает пакет и обновляет карточку. AFK и оповещения о подземельях используют ту же пометку. Оповещения и отдельный блок заметок зоны убраны.",
    ["WHATS_NEW_H_AFK_TITLE"] = "Панель отошёл",
    ["WHATS_NEW_H_AFK_BODY"] = "Ваш персонаж на экране AFK остается в среднем промежутке и больше не закрывает карточки персонажа, зоны и сведений. Еженедельные задания наложения чар, горного дела, травничества и снятия шкур отмечаются выполненными после сдачи.",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - Коллекционные предметы и жилище",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "В Catalog рядом с поиском предметов появились вкладки коллекционных предметов и жилища. Коллекционные предметы показывают трансмог., транспорт, питомцев и игрушки с актуальным статусом. Жилище показывает декор и количество в наличии. Нажмите торговца, добычу или задание, чтобы открыть эту вкладку Catalog.",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "Каталог - НИП",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "Вкладка НИП в Каталоге показывает торговцев, наставников, квестодателей, редких и боссов. Карточки сражений показывают тип, задание на убийство, связанные задания, добычу и место. Нажмите задание, Показать добычу или место, чтобы открыть Задания, Зоны или карту.",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "Список покупок - Фарм",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "В списке покупок появилась вкладка Фарм: один список на аккаунт, сгруппированный по месту добычи. Подсказка торговца и поиск на аукционе показывают, когда можно купить вместо фарма. Намерение Фарм у коллекций в Notes добавляет предмет, когда мы можем определить его ID.",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "В разделах \"Почта\" и \"Список покупок\" отображается один и тот же список быстрых и расширенных отправлений. В обоих разделах можно создавать и изменять отправления обоих типов. По умолчанию новые быстрые отправления ждут проверки у почтового ящика OneWoW. Для отправки выберите \"Активность >> Обработать\".",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - Сборщик кнопок мини-карты",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "Ряд мини-карты OneWoW может добавить кнопки Mail, Settings и Portals. Каждую можно включить или выключить в настройках сборщика. Щелчок правой кнопкой по значку OneWoW также предлагает Открыть Mail, если Mail загружен.",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "Уведомление об обновлении",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "Если у кого-то рядом более новая OneWoW, строка в чате, окно и Главная > Требует внимания сообщат об этом. Скачайте с CurseForge или onewow.net.",
    ["WHATS_NEW_H_NAV_TITLE"] = "Назад и вперед",
    ["WHATS_NEW_H_NAV_BODY"] = "В заголовке OneWoW теперь есть Назад и Вперед. Они помнят последние разделы и вкладки этой сессии, а также задание, НИП или торговца, которых вы смотрели. Закрытие окна очищает историю.",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - Лоты",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "Оповещения об истекших лотах считают только те, что еще ждут в аукционном доме или на почте, а не каждый истекший лот в истории. Полное сканирование начинается, когда цены готовы, и не остается на Waiting for auction data.",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - Цены аукциона",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "Сохраненные цены с слишком раннего сканирования удалены, в том числе строки с одной и той же ценой. Откройте аукцион и просканируйте снова. Сканирование ждет полный список. Следующее можно начать через 5 минут. В первые 15 минут появится предупреждение: аукцион может его проигнорировать.",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - Предметы",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "Нажмите место в сумках, банке, отряде или гильдии на вкладке Предметы, чтобы открыть это хранилище в обзоре Bags. Вкладки Банк больше нет.",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - Обзор",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "Сумки, банк и обзор используют одни скругленные панели OneWoW. В настройках оформления есть переключатели обзора для поиска, верхней панели и списка персонажей. Обзор по-прежнему открывает сохраненное хранилище только для чтения.",
    ["WHATS_NEW_H_CATALOG_BODY"] = "Награды заданий, которые вы изучаете в диалоге, после этого появляются как источники предмета. Пустые строки источника говорят Данные каталога не загружены, если Catalog включен, но эти данные не в памяти. Окно профессии больше не вызывает ошибку, если данные Tradeskills еще не загружены.",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "Текст окон",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "Текст кнопок и подписей появляется при первом открытии окна, включая Что нового и заказы клиента, а не остается пустым, пока этот шрифт не использовали хотя бы раз.",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - Карточка персонажа",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "Карточка персонажа может показывать только золото, без серебра и меди. Параметр находится в разделе Карточка персонажа в настройках панели меню ESC.",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - Автоматизация заданий",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "Автоматизация заданий может требовать SHIFT, CTRL или ALT, прежде чем сработают автопринятие, сдача или диалог задания. Если выключить, удержание этой клавиши пропускает эти действия, включая сдачу.",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "У каждой отправки под целью есть выбор Другие миры. Отправка без изменений. Отменить отправку ничего не отправляет, если кто-то вне этой группы миров не может получить письмо целиком, и Активность называет их. Только предметы отряда по-прежнему отправляет письмо целиком этой группе миров и предметы отряда вашим персонажам в других мирах.",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "Список заданий включает задания из последнего обновления.",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "Статус задания",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "Значок в списке заданий показывает самый сильный статус: выполнено для Отряда, выполнено этим персонажем, активно у этого персонажа, выполнено отслеживаемым персонажем, активно у отслеживаемого персонажа или ещё не начато. Красная метка значит, что есть и другой статус. Наведите на значок, чтобы увидеть, какие. Звезда избранного стоит справа по центру.",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "Диалоги заданий",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "Диалоги заданий больше не сообщают об ошибке, когда Catalog выключен.",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Каталог на Forever теперь показывает зоны, задания, предметы, НИП и рецепты этой игры. Alt Tracker записывает персонажей на Forever. Эпохальный+, Великое хранилище и остальные колонки Retail остаются на Retail.",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - Текущее дополнение",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog загружает только дополнение, в котором вы находитесь, поэтому вкладки открываются быстрее и занимают меньше памяти. Чтобы загрузить остальное, выберите дополнение или Все в фильтре либо введите в поиске предметов две буквы или больше. В этой зоне по-прежнему показывает все подземелья, рейды и вылазки на вашей карте.",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - Метки на карте",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins раскладывает сокровища, редких, торговцев, символы, праздники, порталы и остальные виды меток каждого дополнения по своим наборам. Включайте и выключайте набор на вкладке Pins. Наборы дополнений, которыми вы еще не пользовались, выключены. Ваши собственные метки не меняются. Перетащите список меток, чтобы отсоединить его и сохранить положение. Наведите курсор на список, чтобы снова включить настройку Прикрепить к заметкам о зоне.",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - Наборы меток Midnight",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins теперь показывает только наборы Midnight. Списки старых дополнений не включены. Импортируйте строку набора, если эти метки вам еще нужны. Ваши собственные метки не меняются.",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "Настраивайте других персонажей, не выходя из игры. В настройках выберите роль или персонажа в поле Применить к. Там же можно задать приоритет ролей и посмотреть, как будут выглядеть списки персонажей.",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "Создавайте значки для заметок, меток на карте, наложений и не только. Для фона, рамки и самого значка можно отдельно настроить скругление, анимацию и цвет. Свяжите несколько значков с шаблоном, чтобы менять их вместе, или используйте независимую копию. В списке изображений теперь есть упорядоченные папки значков.",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "Поиск",
    ["WHATS_NEW_H_SEARCH_BODY"] = "Назначьте Поиск в назначениях клавиш OneWoW, чтобы открыть поиск откуда угодно. Сначала видно имя, затем что это и где находится, по группам. У предмета видно, собран ли он и где лежит копия, включая других персонажей, банки и почту. У создаваемого предмета может быть указано, кто может его сделать. Поиск также находит питомцев, игрушки и трансмогрификацию, включая то, чего у вас нет. Щелчок по результату показывает описание. Щелчок по переключателю, ползунку или значению меняет его. Alt-щелчок по-прежнему открывает страницу. Введите имя настройки, например Показывать отключенные аддоны, чтобы найти и изменить этот параметр. Введите mount для списка своего транспорта или имя, чтобы найти предметы, НИП, задания и настройки. Полоса под списком показывает выбранный результат.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "Сезонный герб",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "Тема - Значок может использовать Сезонный. Выберите набор праздников США, Европы или Азии, включите или выключите игровой календарь и запасной герб на спокойные дни. В декабре может быть Зимний Покров, а 25 декабря показывается Рождество.",
    ["CMD_TOGGLE_ONEWOW"] = "Переключить OneWoW",
    ["CMD_KEYWORD_HELP"] = "Открыть справку по ключевым словам поиска",
    ["CMD_OPEN_ALTTRACKER"] = "Открыть AltTracker",
    ["CMD_OPEN_NOTES"] = "Открыть Notes",
    ["CMD_OPEN_CATALOG"] = "Открыть Catalog",
    ["CMD_OPEN_TRACKERS"] = "Открыть Trackers",
    ["CMD_OPEN_BAGS"] = "Открыть Bags",
    ["CMD_BAGS_EXPORT"] = "Экспортировать настройки Bags",
    ["CMD_OPEN_MAIL"] = "Открыть Mail",
    ["CMD_OPEN_DD"] = "Открыть Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "Ручное внесение",
    ["CMD_DEPOSIT_PAUSE"] = "Приостановить внесение",
    ["CMD_OPEN_QOL"] = "Открыть QoL",
    ["CMD_OPEN_SL"] = "Открыть Shopping List",
    ["CMD_SL_ADD"] = "Добавить предмет в активный список",
    ["CMD_OPEN_DEVTOOLS"] = "Открыть DevTools",
    ["CMD_BAG_BAR"] = "Показать или скрыть панель сумок",
    ["CMD_COPY_TEXT"] = "Копировать текст под курсором",

    ["RESET_UI_SECTION"] = "Окно - Сбросить макет",
    ["RESET_UI_DESC"] = "Сбрасывает окно OneWoW к размеру и положению по умолчанию.",
    ["RESET_UI_BTN"] = "Сбросить окно",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator теперь является источником цен аукциона в подсказках OneWoW. OneWoW отключил перекрывающиеся строки подсказок Auctionator. Сканируйте аукцион через Auctionator, чтобы обновить цены. Кнопки полного сканера аукциона OneWoW скрыты, пока эта опция включена.",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW будет показывать строку цены TSM в подсказках. Чтобы избежать дублирования информации, откройте TSM > Settings > Tooltip Settings и отключите \"Enable TSM tooltips\", или очистите ненужные вам отдельные строки подсказок TSM.",

    ["HOME_STATUS_ALL"] = "Включено для всех персонажей",
    ["HOME_STATUS_SOME"] = "Включено для некоторых персонажей",
    ["HOME_STATUS_NOTLOADED"] = "Включено, но не загружено. Загрузите в \"Управлении функциями\".",
    ["HOME_STATUS_PENDING_DISABLE"] = "Включено и загружено, но не загрузится при следующей перезагрузке.",
    ["HOME_STATUS_NONE"] = "Отключено для этого персонажа",
    ["HOME_MANAGE_POINTER"] = "Включайте или отключайте функции в",
    ["HOME_MANAGE_LINK"] = "Управление функциями",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "Некоторые аддоны OneWoW устарели и не соответствуют версии ядра %s. Пожалуйста, повторно загрузите полный набор OneWoW, чтобы все аддоны были одной версии.",
    ["HOME_VERSION_MISMATCH_NAMED"] = "Устарело: %s. Переустановите набор, чтобы все аддоны были на версии %s.",
    ["HOME_REMOTE_UPDATE"] = "Доступна более новая OneWoW (%s). У вас %s. Скачайте с onewow.net.",
    ["VERSION_CHECK_CHAT"] = "Доступна более новая версия OneWoW (%s). Скачайте с onewow.net.",
    ["VERSION_CHECK_POPUP_TITLE"] = "Доступно обновление OneWoW",
    ["VERSION_CHECK_POPUP_BODY"] = "Доступна более новая версия OneWoW.\n\nУ вас: %s\nНовее: %s\n\nСкачайте набор с onewow.net (CurseForge или zip с сайта).",
    ["VERSION_CHECK_DONT_SHOW"] = "Больше не показывать для этой версии",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "Скачать",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "База игровых зон",
    ["CAT_MOD_NPCDB"] = "База НИП",
    ["CAT_MOD_ITEMDB"] = "База предметов",
    ["CAT_MOD_QUESTDB_CURRENT"] = "База заданий",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "Архив заданий (CatDB)",
    ["CAT_MOD_TRADESKILLDB"] = "База профессий",
    ["CAT_MOD_CATDB"] = "Данные каталога",
    ["CAT_MOD_ERA_CLASSIC"] = "World of Warcraft",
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
    ["CAT_MOD_ERA_OTHER"] = "Прочее",
    ["CAT_MOD_TOPIC_HUBS"] = "Города и хабы",
    ["CAT_MOD_TOPIC_ZONE"] = "Зоны и подземелья",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "Оставшиеся встречи",
    ["CAT_MOD_TOPIC_NPC"] = "НИП",
    ["CAT_MOD_TOPIC_QUEST"] = "Задания",
    ["CAT_MOD_TOPIC_MAPPIN"] = "Метки на карте",

    ["HOME_UTILITIES"] = "Утилиты",
    ["HOME_SPECIAL_THANKS"] = "Особая благодарность",
    ["HOME_THANKS_NAMES"] = "MacMode, SnerkDevil, tiradox, kellzilla и всем бета-тестерам",
    ["HUB_NAV_FAVS"] = "Избр.",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "Выберите страницу",
    ["SUBNAV_FAVORITE_TIP"] = "Нажмите, чтобы добавить эту страницу в избранное или удалить из него. На вкладке Избр. можно менять порядок страниц перетаскиванием.",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "Добавить заметку",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "Добавить инфо о средстве передвижения",
    ["UNIT_CTX_MATCH_MOUNT"] = "Сопоставить средство передвижения",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "Добавить заметку",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "Редактировать заметку",
    ["UNIT_CTX_UPDATE_LOCATION"] = "Обновить местоположение",
    ["UNIT_CTX_ADD_WAYPIN"] = "Добавить OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "Добавить OneWay Pin здесь",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "Открыть НИП в Каталоге",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes не загружен.",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts не загружен.",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "Цель не является игроком.",
    ["UNIT_CTX_PLAYER_EXISTS"] = "Заметка об игроке уже существует: %s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "Местоположение обновлено для %s (%.1f, %.1f) в %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "Не удалось определить текущее местоположение.",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s не на средстве передвижения.",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "У вас нет %s в коллекции.",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "Невозможно сопоставить %s (форма передвижения).",
    ["UNIT_CTX_CANNOT_FLYING"] = "Невозможно сменить средство передвижения в полёте.",
    ["UNIT_CTX_MATCHING_MOUNT"] = "Сопоставление средства передвижения: %s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "Инфо о средстве передвижения добавлено в заметку для %s.",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "Инфо о средстве передвижения для %s уже записано.",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "Создана заметка с инфо о средстве передвижения для %s.",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "Форма передвижения: %s",
    ["UNIT_CTX_MOUNT_LABEL"] = "Средство передвижения: %s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "Источник: %s",
    ["UNIT_CTX_MOUNT_STATUS"] = "Статус: %s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "Не удалось определить ездовое животное %s.",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "Переключить окно OneWoW",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "Перезагрузить интерфейс",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "Отметить предмет как хлам",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "Отметить предмет как защищённый",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "Поиск",
    ["SEARCH_HINT_CHECK"] = "Щелкните переключатель, чтобы изменить. Alt-щелчок: показать этот параметр.",
    ["SEARCH_HINT_OPEN"] = "Щелчок: открыть.",
    ["SEARCH_HINT_MOUNT"] = "Щелчок: призвать.",
    ["SEARCH_HINT_CATALOG"] = "Щелчок: Catalog.",
    ["SEARCH_HINT_QUEST"] = "Щелчок: задание.",
    ["SEARCH_HINT_NPC"] = "Щелчок: НИП.",
    ["SEARCH_HINT_ZONE"] = "Щелчок: зона.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "Щелчок: достижение.",
    ["SEARCH_HINT_USE"] = "Щелчок: использовать.",
    ["SEARCH_HINT_TOYBOX"] = "Щелчок: игрушки.",
    ["SEARCH_HINT_SPELL"] = "Щелчок: способности.",
    ["SEARCH_HINT_TITLE"] = "Щелчок: звание.",
    ["SEARCH_HINT_BAGS"] = "Щелчок: сумки.",
    ["SEARCH_HINT_MAIL"] = "Щелчок: почта.",
    ["SEARCH_HINT_NOTE"] = "Щелчок: заметка.",
    ["SEARCH_HINT_PIN"] = "Щелчок: метка.",
    ["SEARCH_HINT_TRACKER"] = "Щелчок: трекер.",
    ["SEARCH_HINT_LIST"] = "Щелчок: список покупок.",
    ["SEARCH_HINT_CHARACTER"] = "Щелчок: персонаж.",
    ["SEARCH_HINT_HOUSING"] = "Щелчок: жилье.",
    ["SEARCH_HINT_MOUNTS"] = "Щелчок: транспорт.",
    ["SEARCH_HINT_PETS"] = "Щелчок: питомец.",
    ["SEARCH_HINT_TRANSMOG"] = "Щелчок: модели.",
    ["SEARCH_HINT_STORAGE"] = "Щелчок: предметы.",
    ["SEARCH_HINT_SLIDER"] = "Меняйте кнопками - и +. Alt-щелчок: показать этот параметр.",
    ["SEARCH_HINT_DROPDOWN"] = "Нажмите значение, чтобы изменить. Alt-щелчок: показать этот параметр.",
    ["SEARCH_KNOWN"] = "Известно",
    ["SEARCH_NOT_KNOWN"] = "Неизвестно",
    ["SEARCH_ALT_COLLECTED"] = "Собрано на альте",
    ["SEARCH_DRAG"] = "Перетащите, чтобы переместить.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "Правый щелчок: когда панель остается на экране.",
    ["SEARCH_IDLE_SHOW"] = "Всегда показывать",
    ["SEARCH_IDLE_DIM"] = "Неактивно - Затемнить",
    ["SEARCH_IDLE_HIDE"] = "Неактивно - Скрыть",
    ["SEARCH_IDLE_PRESS"] = "Нажмите %s, чтобы показать",
    ["SEARCH_IDLE_PRESS_TWO"] = "Нажмите %s или %s, чтобы показать",
    ["SEARCH_IDLE_UNBOUND"] = "Назначьте клавишу в %s, чтобы показать",
    ["SEARCH_LINE_PLACE"] = "Место",
    ["SEARCH_LINE_BOSS"] = "Босс",
    ["SEARCH_LINE_ACHIEVEMENT"] = "Достижение",
    ["SEARCH_LINE_TOY"] = "Игрушка",
    ["SEARCH_LINE_PET"] = "Питомец",
    ["SEARCH_LINE_SPELL"] = "Заклинание",
    ["SEARCH_LINE_TITLE"] = "Звание",
    ["SEARCH_LINE_BAG"] = "Сумки: %d",
    ["SEARCH_LINE_BANK"] = "Банк: %d",
    ["SEARCH_LINE_WARBAND"] = "Банк отряда: %d",
    ["SEARCH_LINE_NOTE"] = "Заметка",
    ["SEARCH_LINE_PIN"] = "Метка",
    ["SEARCH_LINE_TRACKER"] = "Трекер",
    ["SEARCH_LINE_LIST"] = "Список покупок",
    ["SEARCH_LINE_CHARACTER"] = "Персонаж",
    ["SEARCH_LINE_RECIPE"] = "Рецепт",
    ["SEARCH_LINE_HOUSING"] = "Жилье",
    ["SEARCH_LINE_MAIL"] = "Почта",
    ["SEARCH_LINE_GOLD"] = "Золото",
    ["SEARCH_LINE_VENDOR"] = "Торговец: %s",
    ["SEARCH_LINE_ZONE"] = "Зона: %s",
    ["SEARCH_LINE_COST"] = "Цена: %s",
    ["SEARCH_LINE_ILVL"] = "Уровень предмета %d",
    ["SEARCH_LINE_COUNT"] = "У вас %d",
    ["SEARCH_LINE_NPC"] = "НИП",
    ["SEARCH_LINE_QUEST"] = "Задание",
    ["SEARCH_LINE_TRANSMOG"] = "Модели",
    ["SEARCH_LINE_STORAGE"] = "Хранение",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "Может изготовить %s",
    ["SEARCH_STATE_ON"] = "Вкл",
    ["SEARCH_STATE_OFF"] = "Выкл",
    ["SEARCH_FILTER"] = "Фильтр",
    ["SEARCH_FILTER_SHOW"] = "Показывать результаты",
    ["SEARCH_FILTER_OPTIONS"] = "Параметры OneWoW",
    ["SEARCH_FILTER_NPC"] = "НИП",
    ["SEARCH_FILTER_LOCATION"] = "Места",
    ["SEARCH_FILTER_ITEM"] = "Предметы",
    ["SEARCH_FILTER_QUEST"] = "Задания",
    ["SEARCH_FILTER_MOUNT"] = "Транспорт",
    ["SEARCH_FILTER_COLLECTIBLE"] = "Коллекционные",
    ["SEARCH_FILTER_SPELL"] = "Заклинания",
    ["SEARCH_FILTER_SAVED"] = "Заметки и списки",
    ["SEARCH_FILTER_ONLY"] = "Показывать только",
    ["SEARCH_FILTER_ALL"] = "Все",
    ["SEARCH_FILTER_OWNED"] = "Что у меня есть",
    ["SEARCH_FILTER_MISSING"] = "Чего у меня нет",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "Ярлык - это короткое имя для поиска. Введите #name для своего ключевого слова или SAVED(Name) для сохраненного выражения в любом поиске OneWoW. Категории сумок показаны здесь, чтобы видеть их имена. Правьте их в Сумках.",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "Удалить пользовательское ключевое слово #%s?",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "Удалить сохранённое выражение %s?",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "Все типы",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "Фильтр по имени или выражению",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "Пользовательское ключевое слово",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "Сохранённое выражение",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "Проверить битые ссылки",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "Пользовательское ключевое слово",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "Сохранённое выражение",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "Категория сумок",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "Выберите ярлык для правки",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "Выражение",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "Вставить ключевое слово...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "Выберите встроенное ключевое слово для вставки в позицию курсора в выражении. Псевдонимы нужны для поиска; всегда вставляется основное имя.",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "Буквы, цифры, подчёркивание",
    ["SEARCH_SHORTCUTS_USED_BY"] = "Используется в",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "Пока никто не ссылается.",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "ещё +%d",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "Ссылок: %d",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "Открыть в Сумках",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "Сумки недоступны. Включите их в управлении функциями.",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "Нет ярлыков по этому фильтру.",
    ["CATALOG_WRITE_PROCEED"] = "Всё равно сохранить",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "Всё равно удалить",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "Всё равно переименовать",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "Использовать это имя",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "Удаление \"%1$s\" нарушит %2$d ссылк(и):",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "Имя \"%1$s\" ещё используется как прежнее. Забрав его, вы незаметно измените смысл %2$d ссыл(ок):",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "Переименование удалит самое старое прежнее имя \"%1$s\", а %2$d ссыл(ок) всё ещё используют его:",
    ["CATALOG_WRITE_SAFE_DELETE"] = "Удаление \"%s\" сейчас ничего не нарушает.",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "Возврат имени \"%s\" сейчас ничего не меняет.",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "Удаление прежнего имени \"%s\" сейчас ничего не нарушает.",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "Если новую запись позже удалить, это имя перестанет указывать на что-либо - прежнее перенаправление не вернётся.",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "Сейчас не нарушено, но сохранено в состояниях, к которым можно вернуться:",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "Ничего не изменится, пока одно из них не будет загружено - тогда текст выше вернётся без содержимого.",
    ["CATALOG_WRITE_MORE"] = "... и ещё %d",
    ["CATALOG_WRITE_INCOMPLETE"] = "%1$d других аддон(ов) не загружено, поэтому список может быть неполным: %2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "Ключевые слова",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "Выражения",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "Категории сумок",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "Также отвечает на %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "Проверить ссылки",
    ["CATALOG_LINT_TITLE"] = "Проверка ссылок",
    ["CATALOG_LINT_CLEAN"] = "Все ссылки разрешаются, и больше ничего подозрительного нет.",
    ["CATALOG_LINT_HEADER"] = "Стоит проверить ссылок: %d",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "Другие найденные проблемы:",
    ["CATALOG_LINT_INCOMPLETE"] = "Не загружено аддонов: %1$d, поэтому результат неполный: %2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "такой записи нет - опечатка или она была удалена",
    ["CATALOG_LINT_STATUS_FORMER"] = "разрешается через прежнее имя",
    ["CATALOG_LINT_STATUS_EMPTY"] = "запись существует, но не содержит правила",
    ["CATALOG_PRUNE_BUTTON"] = "Очистить прежние имена",
    ["CATALOG_PRUNE_TITLE"] = "Очистка прежних имён",
    ["CATALOG_PRUNE_NONE"] = "На каждое прежнее имя что-то ссылается. Очищать нечего.",
    ["CATALOG_PRUNE_BLOCKED"] = "Безопасная проверка невозможна: у этих аддонов есть свои выражения, но они не загружены - %s. Загрузите их или используйте /1wsc prune apply force.",
    ["CATALOG_PRUNE_HEADER"] = "Прежних имён без единой ссылки, можно удалить: %d",
    ["CATALOG_PRUNE_TAIL"] = "Прежнее имя существует только для того, чтобы старый текст продолжал разрешаться. Его удаление освобождает слот в записи; всё, что будет написано с этим именем позже, перестанет срабатывать.",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - прежнее имя %2$s",
    ["CATALOG_PRUNE_CONFIRM"] = "Очистить",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "Предметы",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "Все!",
    ["STATUSCARD_NOTES_HERE"] = "Заметки здесь",
    ["STATUSCARD_SOURCE_EMPTY"] = "Здесь ничего",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "Нажмите, чтобы открыть %s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "+%d предметов ещё",
    ["STATUSCARD_CACHE_AVAILABLE"] = "Сундук доступен",
    ["STATUSCARD_NO_GUILD"] = "Нет гильдии",
    ["STATUSCARD_NO_COLLECTIONS"] = "Нет коллекционных предметов для этого места",
    ["STATUSCARD_RARES_FORMAT"] = "%d редких",
    ["STATUSCARD_COLLECTED_FORMAT"] = "%d/%d собрано",
    ["STATUSCARD_MISSING_FORMAT"] = "%d не хватает",
    ["STATUSCARD_TMOGS_FORMAT"] = "Трансмог: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "Маунты: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "Питомцы: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "Игрушки: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "Рецепты: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "Жилье: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "Задания: %d/%d",
    ["STATUSCARD_CITY"] = "Город",
    ["STATUSCARD_INSTANCE"] = "ПОДЗЕМЕЛЬЕ",
    ["STATUSCARD_CLICK_CHARACTER"] = "Нажмите, чтобы открыть окно персонажа",
    ["STATUSCARD_CLICK_CATALOG"] = "Нажмите, чтобы открыть эту зону в Каталоге",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "Каталог зон не загружен",
    ["CATALOG_NOT_ENABLED"] = "Каталог не включен",
    ["CATALOG_NOT_LOADED"] = "Данные каталога не загружены",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "Щелкните правой кнопкой, чтобы загрузить сейчас",
    ["STATUSCARD_ZONE_NOTES"] = "ЗАМЕТКИ ЗОНЫ",
    ["STATUSCARD_ZONE_TODOS"] = "Задачи:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "Добавить заметку",
    ["STATUSCARD_NO_ZONE_NOTES"] = "Нет заметок для этой зоны",
    ["STATUSCARD_NO_NOTES"] = "Нет заметок",
    ["STATUSCARD_AFK_TIME"] = "Отошёл: %s",
    ["STATUSCARD_ALERTS"] = "ОПОВЕЩЕНИЯ",
    ["STATUSCARD_NO_ALERTS"] = "Сейчас нет оповещений",
    ["STATUSCARD_MAIL_WAITING"] = "Письмо ожидает",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d аукционов скоро истекают",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d истекших аукционов",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "Золото с аукциона ожидает: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "Письма ожидают на %d альтах",
    ["STATUSCARD_NO_MAIL"] = "Нет непрочитанной почты",
    ["STATUSCARD_DURABILITY_FORMAT"] = "Прочность экипировки: %d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "Прочность низкая (%d%%)",
    ["STATUSCARD_WEEKLY_RESET"] = "Еженедельный сброс",
    ["STATUSCARD_DAILY_RESET"] = "Ежедневный сброс",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "Еще не принято",
    ["STATUSCARD_RESTED"] = "Отдохнувший опыт",
    ["STATUSCARD_FULLY_RESTED"] = "Полностью",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "Торговцы чинят, а не только продают.",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "Привяжите камень возвращения к таверне, которой часто пользуетесь.",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "Почта хранится в ящике 30 дней.",
    ["STATUSCARD_TIP_BANK_GEAR"] = "Сумки заполняются - уберите неиспользуемую экипировку в банк.",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "Стандарт WoW",
    ["GUI_EDIT_BOX"] = "Поле ввода",
    ["GUI_TOGGLE_ON"] = "Вкл",
    ["GUI_TOGGLE_OFF"] = "Выкл",
    ["KW_CAT_GRAMMAR"] = "Синтаксис и операторы",
    ["KW_CAT_BIND"] = "Привязка",
    ["KW_CAT_GEAR"] = "Снаряжение",
    ["KW_CAT_WEAPON"] = "Оружие",
    ["KW_CAT_SLOT"] = "Ячейка экипировки",
    ["KW_CAT_CLASS"] = "Класс / специализация",
    ["KW_CAT_STAT"] = "Характеристики",
    ["KW_CAT_SOCKET"] = "Гнезда / камни",
    ["KW_CAT_CONSUM"] = "Расходники",
    ["KW_CAT_PROF"] = "Профессии / рецепты",
    ["KW_CAT_COLLECT"] = "Коллекции (игрушки / транспорт / питомцы)",
    ["KW_CAT_TRANSMOG"] = "Трансмогрификация / Катализатор",
    ["KW_CAT_UPGRADE"] = "Улучшения",
    ["KW_CAT_STATE"] = "Состояние предмета",
    ["KW_CAT_CONTEXT"] = "Контекст предмета",
    ["KW_HELP_WINDOW_TITLE"] = "Ключевые слова и синтаксис поиска",
    ["KW_HELP_FOOTER"] = "Щелкните ключевое слово, чтобы вставить его в поле поиска. Сочетайте с & | ! (or and / or / not).",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "Фильтр ключевых слов (напр. mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "Справка по поиску",
    ["KW_HELP_BUTTON_DESC"] = "Поиск по имени предмета или #keywords. Сочетайте с & | ! (or and / or / not). id= - это ID предмета; голое число совпадает с ilvl. Щелкните, чтобы открыть фишки ключевых слов.",
    ["KW_HELP_SEARCH_DESC"] = "Поиск по имени предмета или #keywords. Сочетайте с & | ! (or and / or / not). id= - это ID предмета; голое число совпадает с ilvl. Кнопка ? открывает фишки ключевых слов.",
    ["KW_GRAMMAR_AND"] = "Должны совпасть оба условия (по умолчанию).",
    ["KW_GRAMMAR_OR"] = "Может совпасть любое из условий.",
    ["KW_GRAMMAR_NOT"] = "Отрицает условие.",
    ["KW_GRAMMAR_GROUP"] = "Скобки группируют условия.",
    ["KW_GRAMMAR_RARE"] = "Совпадает со всеми предметами редкого качества.",
    ["KW_GRAMMAR_BOUND"] = "Совпадает с персональными предметами ИЛИ предметами, привязанными к отряду.",
    ["KW_GRAMMAR_MIX"] = "Пример, в котором смешаны OR и AND.",
    ["KW_GRAMMAR_ILVL"] = "Сравнения и диапазоны числовых свойств.",
    ["KW_GRAMMAR_PRICE"] = "Золото, серебро и медь: 50g, 10s 5c или медь числом.",
    ["KW_GRAMMAR_NAME"] = "Совпадение 'содержит' по имени предмета (просто текст делает то же самое).",
    ["KW_GRAMMAR_COMPLEX"] = "Сложный пример: эпические предметы с ilvl 600 и выше, не являющиеся персональными.",
    ["VERSION_NEARBY_LINE"] = "Рядом: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "группа",
    ["VERSION_NEARBY_RAID"] = "рейд",
    ["VERSION_NEARBY_INSTANCE"] = "подземелье",
    ["VERSION_NEARBY_GUILD"] = "гильдия",
    ["VERSION_NEARBY_YELL"] = "дальность крика",
    ["VERSION_NEARBY_WHISPER"] = "шепот",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "Pawn обнаружен - поиск улучшений использует режим %s.",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "Pawn не найден - поиск улучшений переключен на уровень предмета.",
    ["LOCALE_REPORT_TITLE"] = "Язык OneWoW",
    ["LOCALE_REPORT_NONE"] = "(нет)",
    ["LOCALE_REPORT_ACTIVE"] = "активный язык: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "поддерживаются: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d ключей [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "Нет конфликтов shared/scope.",
    ["LOCALE_REPORT_COLLISIONS"] = "%d конфликтов shared/scope:",
    ["LOCALE_REPORT_DEFINES"] = "%s задает общий ключ %s",
    ["LOCALE_REPORT_UNKNOWN"] = "Неизвестные языки (нет в SUPPORTED): ",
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
    ["KW_HELP_ALIASES"] = "Псевдонимы: %s",
    ["KW_HELP_CLICK_INSERT"] = "Щелкните, чтобы вставить в поле поиска.",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00загружен|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " дамп - запись %s, событий: %d",
    ["TRACE_DUMP_EMPTY"] = "  (нет событий - /1wtrace on, затем /reload чтобы записать запуск)",
    ["TRACE_ENABLED"] = ": |cFF00FF00включено|r. /reload чтобы записать запуск, затем /1wtrace dump",
    ["TRACE_DISABLED"] = ": выключено. /1wtrace dump по-прежнему работает.",
    ["TRACE_CLEARED"] = ": кольцо очищено.",
    ["TRACE_USAGE"] = ": использование: /1wtrace on | off | clear | dump  (запись %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (нет данных подсказки)",
    ["PE_DEBUG_LINE_COUNT"] = ":   строк: %d",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === Отладка подсказки ===",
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
    ["PE_DEBUG_NEED_TARGET"] = ": наведите курсор на ячейку сумки / предмет подсказки, возьмите предмет или укажите itemID / ссылку на предмет",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (свежие)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (кэш)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (свежие)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (кэш)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "источников: %d, видимых выражений: %d:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00не загружены, поэтому их источники отсутствуют:|r %s",
    ["SC_PRUNE_DONE"] = "удалено прежних имен: %d:",
    ["SC_PRUNE_DRY"] = "будет удалено прежних имен: %d:",
    ["SC_PRUNE_APPLY_HINT"] = "выполните |cFFFFFFFF/1wsc prune apply|r чтобы удалить их.",
    ["SC_USAGE"] = "использование:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - список сломанных, устаревших ссылок и ссылок без правила",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - список зарегистрированных хранилищ и сколько выражений видит каждое",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - показать прежние имена, на которые больше нет ссылок",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - действительно удалить их",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - игнорировать защиту незагруженных аддонов",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333Панель отладки OneWoW:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "наведите курсор на подсказку тайника/сундука или укажите itemID (например /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== Отладка списка punch ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "нет CACHE_ENTRIES для этого itemID",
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
    ["PUNCH_DEBUG_EMPTY"] = "(ничего не отсутствует >> подсказка показывает Все собрано)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "Все изменения",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "Это крупное обновление. Каждое окно переписано, код оптимизирован, каждый аддон работает только с Core, и каждый аддон загружается на Retail и WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "Поиск находит предметы, НИП, задания, транспорт, питомцев, модели и параметры. Результаты предметов показывают, есть ли он у вас и где хранится копия. Нажмите результат параметра, чтобы изменить его.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "Создавайте значки для заметок, меток, Bags, Mail и остального набора. Сохраните оформление и используйте его снова.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "С персонажа, которым вы играете, примените выбор функций ко всем персонажам, роли или одному альту.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "Переработка",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates и мини-карта",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates снова здесь. Нажмите собранный значок на мини-карте, чтобы открыть этот аддон, и нажмите снова, чтобы закрыть его.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools переписан и оптимизирован. Он загружается на Retail и Forever и может работать при выключенном OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "Предметы, почта и лоты",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "Сохраненные сумки и банки открываются в Bags Explorer. Mail альту показывает В пути. Сканирование аукциона ждет полный список.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer открывает сумки или банк сохраненного альта. Личный банк, банк отряда и гильдейский банк делят одно окно Банк.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "Отправления",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail и Shopping List показывают одни и те же быстрые и расширенные отправления.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "Ремесло и банки",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "Ремесло показывает, сколько у вас есть, сколько нужно и чего еще не хватает. Личный банк учитывается в том, что у вас есть.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "Золото и предметы",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "Правила золота могут вносить, снимать или делать и то и другое, с просмотром. Списки предметов разделены на привязанные к отряду, оставляемые и вносимые.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "Фильтры и закрепления",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "Трекер может скрывать разделы по фракции, профессии или календарю. Закрепите, измените или отметьте избранным из строки.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "Метки и заметки",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "Ищите OneWay Pins, прикрепите список меток к заметке зоны и правьте закрепленную заметку с метки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "Это крупное обновление.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "Каждое окно OneWoW переписано.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "Каждый аддон работает только с Core. Полный набор больше не нужен.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "Код в каждом аддоне оптимизирован.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "Каждый аддон загружается на Retail и на WoW Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "В этом выпуске много новых функций. Заметки ниже перечисляют каждое изменение.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "Окна аддонов, строки списков и панели используют общие скругленные панели OneWoW. Квадратные рамки своего оформления убраны.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "Страницы хаба делят один отступ от края окна. Сводка, Параметры и разделенные страницы начинаются в одном месте.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "Большой герб на Главной - тот, что выбран в Тема - Значок. Смена этого выбора обновляет Главную.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "Карточки аддонов на Главной используют картинки функций. Кнопка очистки поиска использует картинку очистки окна.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "Что нового показывает каждый установленный аддон слева. Этот аддон показывает свои заметки R7 и каждое изменение этого выпуска. Обновление одного аддона снова открывает Что нового на этом аддоне. Каждый аддон показывает свою версию.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "Главная показывает собственную версию каждого аддона. Аддонам больше не нужно совпадать друг с другом, и другая версия не попадает в Требует внимания.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "Каждая карточка аддона на Главной перечисляет команды этого аддона. Описание, команды и версия больше не накладываются друг на друга.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "Закрыть, Параметры, Избранное и другие картинки окна снова видны после перестановки папок значков.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "Значки оверлеев, коллекции на Главной и оповещений о предметах, которые еще использовали старые золотые круглые картинки, теперь берут набор замены.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "Поиск находит больше параметров, включая Показывать отключенные аддоны в Сборщике кнопок мини-карты. Введите имя параметра и измените его из результата.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "Поиск хаба находит НИП Catalog, предметы, задания, рецепты, питомцев, игрушки, транспорт и модели, включая те, которых у вас нет. Результаты предметов показывают статус коллекции и где хранится копия: на этом персонаже, альте, в банке, почте или банке отряда. Созданный предмет или рецепт может назвать, кто его делает, например Valmark - Портной.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "Поиск хаба и плавающая панель поиска сначала показывают имя результата, затем что это и где оно находится. Результаты сгруппированы, под списком есть полоса подробностей.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "Нажмите результат поиска, чтобы прочитать описание. Нажмите переключатель, ползунок или значение в этой строке, чтобы изменить его. Alt-щелчок по-прежнему открывает эту страницу.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "Поиск находит параметры Отображения, функции подсказок и оверлеев, Bags, Mail, Direct Deposit, Notes, Trackers, Shopping List и другие параметры QoL, и многие из них можно изменить из результата.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "Плавающая панель поиска сначала показана вверху по центру экрана. Перетащите ее, чтобы сдвинуть, или щелкните герб правой кнопкой, чтобы затемнить или скрыть ее.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "Результаты параметров используют картинку замены золотых круглых шестеренок.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "Избранное больше не занимает отдельную строку. Выберите Избранное в первом списке, затем страницу во втором. В режиме вкладок откройте Избр. после Параметров. Перетащите страницы туда, чтобы изменить порядок.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "Меню правого щелчка кнопки мини-карты OneWoW остается на экране, даже у угла. Меню заголовков таблиц и подменю тоже.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "Навигация на Отображении переключает верх окна между списками и вкладками. Вкладки делят ширину каждой строки. Выбор запоминается.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "Меню разделов показывает только загруженные аддоны. Избранное незагруженного аддона остается сохраненным и появляется снова, когда он загрузится.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "Меню правого щелчка используют то же оформленное всплывающее окно, что и остальной OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "Параметры, которые что-то включают или выключают, теперь используют один переключатель Вкл / Выкл. Фильтры и выбор в списках остаются флажками.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "В Управлении функциями используйте Применить к с любого персонажа, чтобы задать значения по умолчанию для всех персонажей, роли или одного альта. Изменения вне игры вступают в силу при входе. Сбросить исключения возвращает персонажа или роль к унаследованному выбору.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "В Роли и твинки расставьте роли по приоритету и просмотрите Списки персонажей. Выберите цвета классов, игровой мир, уровень и звание в гильдии. Члены гильдии могут появляться в Mail, не становясь целями ваших параметров.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "Ползунки теперь следуют перетаскиванию влево и вправо и встают на свои шаги. Движение мыши вверх или вниз больше не сбивает значение.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "Параметры показывают свои страницы слева. Выбранная страница открывается справа. Notes, AltTracker, Catalog и Trackers появляются там, когда они установлены.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "Список параметров слева на четверть уже, поэтому у страницы рядом больше места.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "Размер шрифта теперь меняется в обе стороны. Кнопки, списки, переключатели, поля поиска, суммы золота, заголовки и строки списков растут и уменьшаются вместе с ним, а подпись Поиск остается внутри поля.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Списки Catalog, Notes, Параметров и QoL делят одну строку. Значок стоит на том же месте. Поиск предметов, Notes и большинство этих списков занимают две строки. Задания - три. Параметры маршрута находятся в Параметрах.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "Строки прогресса рейдов и Великого хранилища снова открываются.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "У панелей, карточек, оповещений и поиска больше нет цветной полосы слева.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "Размер шрифта тянется без пересборки страницы. Новый размер применяется, когда вы отпускаете ползунок, и идет от -10 до +32. Ноль остается отмеченным на дорожке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "На Отображении Язык, Навигация и Кнопка мини-карты стоят рядом с Темой. Шрифт и Валюта стоят рядом, а Сбросить окно идет по низу. Заголовки и описания выровнены слева, и списки показывают ваш выбор без второй подписи.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "Переключатели отображения значений сдвигаются, когда вы их нажимаете.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "Корейский, китайский и русский показывают свои имена в списке языков.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "Смена языка показывает буквы этого языка на панелях, в меню, на кнопках и в поиске. Шрифт без этих букв заменяется тем, в котором они есть.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "Мягкие тени следуют скругленным углам окон, меню и панелей при изменении размера.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "На Отображении есть переключатель Тени под Тема - Цвет. Выключение убирает тень с окон, меню, панелей и ползунков.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "Списки используют ту же стрелку, что Назад и Вперед, меньше и направленную вниз.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "Фильтр поиска хаба использует ту же стрелку, и его список фильтра открывается в общем меню.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "Панели Роли и твинки растут вместе с текстом, и этот текст занимает всю ширину каждой панели.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "Роли и твинки просят установить или включить AltTracker. Включение также включает аддоны данных AltTracker. Роли и Персонажи остаются выключенными, пока он не запущен.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "Персонажи и роли показаны каждый в двух столбцах. Роль показывает назначенных ей персонажей.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "Ручка изменения размера окна следует скругленному углу.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "Вкладки избранного используют те же кнопки, что и остальной хаб.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Ярлыки поиска объясняют, что вводить, а список и редактор используют общие панели.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "Страницы параметров начинаются в одном месте. Профили используют те же панели для профилей параметров и резервной копии персонажа.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "Управление функциями использует те же панели. У каждой функции остаются значок, имя, описание и переключатель. Ее подаддоны стоят в маленьких пузырях, по три в ряд, ровными столбцами. Отдельные аддоны стоят по два в ряд. Пока дополнение включено, на его карточке есть стрелка, которая открывает переключатели тем. Наведение на функцию или подаддон показывает, что она делает.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "Открытие Управления функциями больше не замораживает игру.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "Применить и перезагрузить использует текущую перезагрузку. Перезагрузить сейчас и клавиша Перезагрузка перезагружают интерфейс.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "Поле поиска хаба, меню мини-карты, карточки статуса и оповещения используют общие панели. Панель Проверка интерфейса может показать оповещение и оповещение подземелья.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "Всплывающие окна показывают 1W вместо OneWoW, когда размер шрифта +4 или выше.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "Диалоги подтверждения ставят заголовок в полосу заголовка, а Удалить использует кнопку опасности.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "Всплывающие окна можно перетаскивать за полосу заголовка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "Полоса прокрутки стоит рядом с панелями, а не на краю окна.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "Полосы заголовка окна показывают значок и имя OneWoW слева, имя страницы по центру и Закрыть справа. Узкие окна сокращают имя до 1W.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "Герб на полосе заголовка чуть больше. Тонкая полоса заголовка оставляет меньший герб.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "Закрыть на этих полосах заголовка использует X. Черный значок OneWoW использует герб.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "Тема - Значок - это список: Нейтральный, Орда 1 и 2, Альянс 1 и 2, Серебро 1 и 2, Черный 1 и 2 и Сезонный.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "Сезонный позволяет выбрать праздники США, Европы или Азии, включить или выключить игровой календарь и выбрать запасной герб из того же списка. Зимний Покров может показываться весь декабрь, а 25 декабря занимает Рождество.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "Кнопка фильтра поиска использует картинку фильтра.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "Включенное избранное использует заполненную звезду цвета акцента темы. Выключенное использует пустую звезду и остается приглушенным.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "Полосы заголовка стоят вверху окна, на главном окне и на диалогах.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "Страницы сохраняют ту же ширину, когда видна полоса прокрутки. Полоса стоит у правого края, и страница подходит ближе к низу окна. Длинные списки делают то же самое.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "Панели параметров теперь оставляют равное место с обеих сторон, включая все три вкладки Direct Deposit. Параметры Catalog и Trackers подстраиваются под окно при изменении размера.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "Маленькая стрелка вниз подпрыгивает внизу полосы прокрутки, когда есть что еще увидеть. Она остается на том же месте, если скрыть полосу, и исчезает, когда вы доходите до низа.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "Поиск хаба стоит в полосе заголовка главного окна, слева от Назад и Вперед.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "Назад и Вперед используют новые стрелки. Они следуют теме так же, как Закрыть, а кнопка, которой нельзя пользоваться, остается тусклой.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "Тонкая полоса заголовка уменьшает Назад, Вперед и кнопку свертывания закрепленной заметки вместе с Закрыть.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "В тонком режиме фон полосы заголовка теперь следует скругленным углам окна.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "Поставьте полосу заголовка на Нет и пользуйтесь меню рядом с гербом для скрытых кнопок. Щелкните герб правой кнопкой, чтобы сменить полосу заголовка или закрыть окно.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "Результаты поиска открываются на той панели, в которой вы печатали. Плавающая панель держит свой список при себе, а панель хаба держит свой.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "Щелчок мимо панели поиска очищает ее. Закрытие хаба тоже очищает поиск хаба.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "Результаты поиска коллекционных предметов показывают Собрано или Не собрано справа. Рецепт, который знает альт, показывает Собрано на альте. Звания показывают Изучено или Не изучено.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "Строка под результатом поиска - это что это, затем откуда оно. Транспорт из Торговой лавки читается как Транспорт - Торговая лавка. Декор жилья делает то же самое. Дополнительные строки источника остаются на подсказке при наведении.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "Справка поиска использует значок вопроса.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "Добавить в избранное сохраняет все оформление, включая слои, цвета и эффекты. Назовите его и нажмите Enter. Найдите его снова в Шаблоны оформления в списке Избранное.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "Выберите Свой для инструкций по изображениям. Знак вопроса открывает руководство даже после добавления изображений. Наведите курсор на выбор цвета, чтобы увидеть, что он делает.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer открывается на текущем оформлении. Если вы его не выбирали, открытие выбора и нажатие ОК больше не добавляют значок. Использовать стандартный возвращает исходную картинку, или выберите Без значка для списка, который начинается без него.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "Настраивайте значки заметок, меток карты, оверлеев и ярлыков поиска. Конструктор значков остается на этих списках игрока, а также на подписях сумок, трекерах, списках покупок, почтовых отправлениях и вкладках банка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "Навигация, Избранное, карточки аддонов на Главной и уведомления используют свои обычные значки. Навигация на Отображении теперь только переключает вкладки и списки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "Скругляйте, анимируйте и окрашивайте фон, рамку и значок по отдельности. Выберите свой цвет для каждого слоя или Тема 1 либо Тема 2, чтобы следовать теме.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "Выберите Связать с шаблоном, чтобы обновить каждый связанный значок при изменении шаблона. Выберите Использовать копию, чтобы этот значок оставался независимым.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "Откройте Особые параметры, чтобы изменить размер меток или сдвинуть оверлей на предмете.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "Правьте значки оверлеев, индикаторы улучшения экипировки и метки курсора в Icon Designer. Ваши текущие картинки остаются на месте, пока вы их не измените.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "В Параметрах выберите герб OneWoW. В поддерживаемых окнах Blizzard, включая макросы, используйте Icon Designer, чтобы искать и фильтровать значки игры. Blizzard сохраняет один значок, а не многослойное оформление.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "Список картинок включает упорядоченные папки значков, например Буквы, Цифры и Гербы. Гербы показывают каждый герб, включая картинки США, Европы, Азии, праздников WoW и другие гербы. Bags и предметы, Метки карты, Значки заданий и другие подходящие списки показывают и исходные картинки, и картинки новых папок.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "Все показывает каждую картинку, включая значки игры. Меню категорий начинается с Все, Недавно использованные, Свой и OneWoW, затем остальные списки по имени.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "Сохраненные оформления, которые использовали старые папки значков, сохраняют свои картинки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "Сохраненные оформления, которые еще называли старые золотые круглые картинки из корня Media, теперь загружают набор замены.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "Знак вопроса рядом с Поиском открывает Справку по ключевым словам с обычной полосой заголовка и кнопкой Закрыть.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "Просматривайте цвета в выборе цвета OneWoW. Используйте колесо, введите значения RGB или hex либо выберите цвет темы. Отметьте цвета звездой, чтобы использовать их снова рядом с недавним выбором.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "Всплывающие окна используют кромку цвета акцента. Выключите ее в Параметры, Цветовая тема.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "Перетаскивайте плавающие окна, включая Что нового, за полосы заголовка по всему OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Запрос Pawn и уведомления Auctionator и TSM используют тот же диалог подтверждения, что и остальной OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "Что нового и уведомление о версии закрываются обычной кнопкой Закрыть.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "Диалоги копирования говорят, как копировать на вашем языке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "Результаты поиска открываются на общей панели.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "Всплывающие оповещения используют общую панель. Якорь оповещения переведен.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "Щелчок по ручке изменения размера больше не сдвигает окно. Перетаскивание держит верхний левый угол на месте.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "Перетащите нижний правый угол Mail, Direct Deposit или Shopping List, чтобы изменить размер. Каждое окно помнит свой размер.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "Хаб, Shopping List, Direct Deposit, Bags и окна банка уменьшаются только если иначе вышли бы за экран. Они возвращаются к выбранному размеру, когда снова есть место.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "Значки в списке модификаций показывают золотой герб OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "Заглушка выключенной функции в хабе использует большой нейтральный герб.",
    ["WHATS_NEW_C_CORE_111"] = "На главной и в управлении функциями нажмите модификацию, которая не установлена, чтобы скопировать ссылку CurseForge. Нажмите установленную, но выключенную, чтобы включить ее.",
    ["WHATS_NEW_C_CORE_112"] = "Окно получения модификации показывает значок, описание, статус и ссылки для копирования.",
    ["WHATS_NEW_C_CORE_113"] = "Включение функции, которую WoW не может загрузить до перезагрузки, теперь просит выполнить перезагрузку и даёт кнопку «Перезагрузка».",
    ["WHATS_NEW_C_CORE_114"] = "Иконки других аддонов больше не становятся розовыми. Отсутствующий файл OneWoW остается без метки, пока вы не включите розовую метку на панели отладки.",
    ["WHATS_NEW_C_CORE_115"] = "Конструктор значков остается на заметках, метках, трекерах, подписях сумок, списках покупок, оверлеях, метке курсора, ярлыках поиска, почтовых отправлениях и вкладках банка. Лишние кнопки в Каталоге, AltTracker, Direct Deposit и большинстве плиток QoL убраны.",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "Получить модификации с главной",
    ["WHATS_NEW_H_GETADDON_BODY"] = "Если установлен только OneWoW, главная все равно показывает остальные модификации. Нажмите ту, что не установлена, чтобы скопировать ссылку CurseForge. Нажмите установленную, но выключенную, чтобы включить ее. Управление функциями делает то же самое.",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "Меньше кнопок Конструктора значков",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "Конструктор значков остается там, где вы создаете свои заметки, списки, метки, оверлеи и ярлыки. Каталог, AltTracker, Direct Deposit и большинство плиток QoL сохраняют исходные значки.",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "Функции QoL показывают модули ближе друг к другу слева. Каждый пузырь сохраняет имя и описание, с тем же промежутком, что и другие списки QoL.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "Помощник самоцветов, запрос сбора кнопок мини-карты и статистика подземелий используют обычную полосу заголовка и кнопку Закрыть. Экран AFK использует тот же заголовок и сохраняет обычные элементы выхода.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "Открыть QoL в меню мини-карты и значок QoL сборщика оба ведут в Функции QoL. Значок Порталы ведет сразу в Порталы.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "Нажмите улучшенный значок в Сборщике кнопок мини-карты, чтобы открыть его страницу или окно. Нажмите снова, чтобы закрыть. Значок OneWoW ведет на Главную, а красный значок Dev Tools ведет в Ошибки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates снова в Функции, Бой. Существо, которое еще учитывается в принятом задании, показывает значок задания на индикаторе здоровья, с процентом или числом убийств.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "Питомец-спутник, Помощник самоцветов и Эпохальный ключ загружаются на Retail. Питомец-спутник, Расходники по уровню, Рыболовные инструменты, Ранги заклинаний и Путеводитель загружаются на Forever. Они были на месте, но не в списке загрузки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "Выключение Типов предметов теперь скрывает тип предмета в подсказках, даже когда Коллекции включены. Статус коллекции по-прежнему виден.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "Кнопка возврата окна Подземелья и рейды показывает значок Подземелья и рейды.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "Сведения о функции больше не ищут картинку предпросмотра, которой никогда не было.",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "Вкладка Порталы больше не вызывает ошибку при отрисовке значков порталов.",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "Инструменты заданий",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "Инструменты заданий могут пропускать ежедневные, еженедельные, низкоуровневые и платные задания, брать задание из окна диалога и отслеживать только текущую зону. Щёлкните задание правой кнопкой, чтобы закрепить его.",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "Инструменты миникарты",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "Инструменты миникарты могут вращаться по направлению взгляда, показывать подзону и скрывать отслеживание, почту и календарь до наведения. У сборщика есть необязательная веерная раскладка.",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "Покупка у торговца и копирование текста",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Shift-клик по товару торговца покупает стопку или максимум, который вы можете нести. Копирование текста может скопировать окно чата, скопировать веб-адреса и Discord и показать уровень предмета на ссылках в чате.",
    ["WHATS_NEW_C_QOL_012"] = "Инструменты заданий могут пропускать ежедневные, еженедельные, низкоуровневые задания и задания за золото или валюту, брать задание из окна диалога, закрывать уже выданное задание и отслеживать только задания текущей зоны. Щёлкните отслеживаемое задание правой кнопкой, чтобы закрепить его.",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "Сборщик кнопок миникарты получил необязательную веерную раскладку.",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "Технические ID можно показывать одной переносимой строкой.",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "Подсказки технических ID больше не выдают ошибку при наведении на заклинание, предмет или другой источник ID.",
    ["WHATS_NEW_C_QOL_024"] = "Инструменты миникарты: поворот по направлению взгляда отмечает, что так лучше на круглой карте. Значки отладки сохраняют места после скрытия, могут стоять чуть за краем карты, прячут название зоны и часы при расстановке, а сброс позиций возвращает их.",
    ["WHATS_NEW_C_QOL_025"] = "Конструктор значков остается на центральной метке курсора, оверлеях и выборе значка макроса. Плитки сборщика, инструменты карты, панель сумок, панели заданий, порталы и остальные части курсора сохраняют исходную графику.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools переписан и оптимизирован. Он загружается на Retail и Forever и может работать при выключенном OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "Проверка интерфейса показывает экраны Core, всплывающие окна и окна подтверждения. Откройте ее командой /1wdt test или вкладкой Проверка интерфейса. Предпросмотры подтверждения только закрываются. Приветствие - настоящее окно.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "Окно использует ту же полосу заголовка, что и главное окно OneWoW. Вкладки стоят под этой полосой, а ручка изменения размера следует скругленному углу.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "Вкладки DevTool используют те же кнопки по ширине текста, что и страницы избранного хаба.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "Вкладка События, выбор события и окно импорта используют общие панели, кнопки и полосу прокрутки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "Ошибки, Монитор, Globals, Текстуры и Шрифты используют общие панели, кнопки и полосу прокрутки. Их списки и подписи следуют размеру шрифта.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "Вкладка Ошибки держит ровный промежуток между параметрами, списком ошибок, подробностями и разбором.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "Пуск на Мониторе остается подсвеченным, пока он работает, а Стоп его завершает. Список показывает значки аддонов, включает выключенные аддоны, а подсказка перечисляет, что аддон делает.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "Имена аддонов останавливаются перед числами. Графики памяти масштабируются от низкого значения к высокому. Только включенные, включено по умолчанию, скрывает выключенные аддоны. Профилирование ЦП спрашивает общим подтверждением.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "Следить за этим аддоном открывается в общем окне с живым графиком памяти. Вкладка Монитор показывает такой же график за весь сеанс.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "Это окно кладет память, ее долю и изменение с момента открытия в один пузырь. Живой режим и график памяти стоят в следующем. ЦП сейчас, среднее и пик имеют свой пузырь и график. Оценка всплеска имеет график под остальными числами.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "Инспектор фреймов использует общие панели и кнопки. Иерархия и подробности фрейма следуют размеру шрифта и языку.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "Проверка интерфейса добавляет вкладку DevTool рядом с Core. Каждая кнопка открывает этот экран DevTool или окно, которое этот экран использует, чтобы можно было проверить настоящую раскладку.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "Вкладка Проверка интерфейса перечисляет эти разделы на самой вкладке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool работает при выключенном OneWoW. Он хранит копию общих окон, а refresh_bundled_gui.py обновляет эту копию перед выпуском.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "При выключенном OneWoW DevTool загружается, когда он включен, и ставит свою кнопку на мини-карту. Откройте его командой /1wdt.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "При выключенном OneWoW кнопка мини-карты использует нейтральный герб.",
    ["WHATS_NEW_C_DEV_018"] = "В настройках можно открыть панель отладки OneWoW и открывать её при входе, не правя флаг ядра.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "На Финансах Доход, Расход, Прибыль и Кошелек используют те же скругленные панели и тени, что и карточки под ними. Тени на Отображении по-прежнему выключают эти тени.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "Нажмите строку Финансов в любом месте, чтобы развернуть или свернуть подробности.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "Вкладки Банк больше нет. Откройте сохраненные сумки, банк, отряд или гильдию из Bags Explorer или нажмите место на Предметах.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "Предметы открываются с панелью поиска, фильтрами и полным списком предметов. Сначала менять размер окна не нужно. У вкладки больше нет второй полосы прокрутки вокруг списка предметов. Поиск и сортировка используют список, пока загружаются цены аукциона.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "Лоты открываются с панелью поиска, фильтрами и списком лотов. Сначала менять размер окна не нужно.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "Когда вы отправляете почту отслеживаемому альту, отправитель и содержимое сразу помечаются В пути после успешной отправки, даже до входа на этого альта.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "Разворот персонажа на Профессиях показывает навыки, экипировку и рецепты коротким блоком. Каждая строка высотой только по тексту, а подписи остаются на вашем языке. Когда список рецептов не загружен, эта профессия показывает, сколько рецептов сохранено, и итог рецептов сверху делает то же самое, а не заканчивается на /0.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "Развернутые строки на Прогрессе и Сохранениях окрашивают эти строки, а не печатают имя цвета после слов.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "Списки персонажей дают каждому столбцу место под полный текст, прежде чем делить лишнюю ширину. На Экипировке Сила и другие характеристики расширяются вместе с окном, пока число не поместится. Когда окно достаточно широкое, каждый столбец остается в строке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "На Экипировке разворот персонажа называет каждый слот над его предметом.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "Правка суммы золота использует те же значки монет или буквы, группировку и цвета цифр, что и Отображение - Валюта.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "Панель цен аукционного дома использует то же окно, шрифт и цвета, что и остальной OneWoW, а ее текст следует вашему языку.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "Вкладка цен снова видна на аукционном доме, когда вы его открываете.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "Сканировать аукционный дом запускает сканирование и сообщает, если оно еще на восстановлении. Панель разделена на сканирование, автосканирование и источник цен.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "Цены аукционного дома со сканирования, которое остановилось слишком рано, очищены, включая предметы, у которых всем показывалась одна цена в золоте. Сканируйте снова в аукционном доме. Чтение начинается, как только дом присылает список. Панель цен показывает этот игровой мир, когда закончилось последнее сканирование, сколько лотов оно прочитало, сколько цен сохранило и когда можно сканировать снова. Нажмите Следующее сканирование, чтобы начать одно. Снова сканировать можно через 5 минут. В первые 15 минут сначала будет предупреждение, потому что аукционный дом может не прислать новый список.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "Данные цен АД - это список на панели аукционного дома и в параметрах стоимости подсказок. Он перечисляет OneWoW, Auctionator и TradeSkillMaster, и каждая строка показывает, установлен ли этот источник. Неустановленный остается в списке и его нельзя выбрать. Наведите курсор, чтобы увидеть почему.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "Панель цен аукционного дома прокручивается, когда шрифт крупнее. Сканировать аукционный дом шириной со свою подпись. Последнее сканирование, следующее сканирование, лоты и цены используют обычный цвет текста, а Следующее сканирование показывает метку мыши, потому что щелчок по нему запускает сканирование.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "Записи золота за ремонт, почту, торговцев и другие отслеживаемые источники следуют вашему языку, включая уже сохраненные.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker и карточки AFK и Esc теперь считают прочитанную почту, которая еще во входящих, пропускают истекшую почту и показывают, когда вы все забрали. Подробности Mail переносятся и перечисляют каждое загруженное письмо, а не только первые 20.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "Сообщения сохранения и восстановления панелей команд следуют вашему языку.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "Параметры AltTracker могут держать персонажа, которым вы играете, вверху списков персонажей. Закрепить текущего персонажа включено по умолчанию, после избранного. Выключите, чтобы сортировать только по выбранному столбцу.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "Эти параметры показывают каждую сохраненную базу в двух столбцах.",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "Предупреждения о времени аукциона, метка отключенного опыта и запасные значки подземелий снова отображаются.",
    ["WHATS_NEW_C_AT_025"] = "AltTracker больше не открывает Конструктор значков с имен персонажей, строк класса, валют, профессий, концентрации или перезарядки сканирования аукциона. Эти строки сохраняют игровые значки.",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Окна, списки и параметры Catalog используют общую раскладку OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "Поиск Catalog находит записи в окне Catalog. Поиск хаба также находит предметы, НИП, задания, рецепты и коллекционные предметы Catalog.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Списки Catalog используют общие строки. Поиск предметов и большинство списков занимают две строки. Задания - три.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Карточки, списки и записи журнала Catalog могут использовать картинки Icon Designer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "Строки заданий используют самый сильный статус как значок: выполнено для вашего Отряда, выполнено этим персонажем, активно у этого персонажа, выполнено отслеживаемым альтом, активно у отслеживаемого альта или еще не начато. Красная метка значит, что действует и другой статус. Наведите на значок, чтобы увидеть какой. Звезда избранного стоит справа по центру.",
    ["WHATS_NEW_C_CAT_007"] = "В настройках Каталога больше нет Конструктора значков для избранного, меток коллекции и значков статуса заданий. Эти метки сохраняют исходную графику.",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "Хранилище банка отряда теперь читает каждую вкладку отряда. Откройте банк отряда один раз, чтобы Explorer мог показать предметы на каждой вкладке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Виды Сумка и Вкладка в Explorer держат каждую ячейку внутри раздела сумки или вкладки и показывают каждую сохраненную вкладку отряда плюс сумку материалов.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer и Bank Explorer используют один список. Банк отряда и гильдейский банк остаются сверху, затем текущий персонаж, затем альты. Откройте персонажа, чтобы выбрать Bags, Банк или гильдейский банк этого персонажа.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "Выключение Рамки качества в Explorer сразу убирает рамки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Пустые ячейки Explorer используют ту же темную заливку, что и ячейки банка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Кнопка Explorer говорит Перейти к Explorer или Перейти к Bags / Перейти к банку, пока Explorer открыт.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "Вертикальный интервал категорий также меняет промежуток в виде Компактные категории.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "У Оверлеев предметов, Рамки качества и Показывать пустые ячейки есть переключатель Explorer. Непригодные, затемнение хлама, оверлей хлама и другие параметры Все тоже обновляют Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "Параметры, которые действуют на каждое окно, показывают Все над переключателем.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "История поиска может хранить до 50 поисков. По умолчанию остается 10.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags, Банк и Explorer используют те же скругленные панели OneWoW, что и остальной набор. Группы категорий, поиск и панели сумок и банка больше не рисуют квадратные рамки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "У параметров панелей есть переключатель Explorer рядом с Bags и Банком для панели поиска, верхней панели и фильтра дополнения. Показывать список Explorer скрывает список персонажей слева.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "Переключатели панелей сумок, банка и Explorer обновляют открытое окно одинаково.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "Ячейки сумок и банка используют более темную заливку и более толстый край. Explorer больше не подсвечивает каждую ячейку свечением нового предмета.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Ячейки Explorer больше не используют синюю рамку ячейки сумки Blizzard. Пустые ячейки - та же темная ячейка OneWoW, что и в остальном Bags.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer показывает те же оверлеи, рамки качества, затемнение хлама и заливку непригодных, что и живые сумки и банки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Параметры Bags дают переключателям Bags и Банка свою строку, поэтому подписи и переключатели больше не перекрываются.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "Перемещение предметов в банке обновляет окно банка так же, как обновляются сумки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "Щелчок по вкладке банка, затем переход к Категории или Списку больше не оставляет на экране разделы другой вкладки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Предметы Explorer остаются внутри окна Bags или Банка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "Параметры отображения разделены на Отображение предметов и Размещение категорий. Подписи выровнены слева.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "Гильдейский банк снова показывает меню вида, поиск, кнопку категорий, значки вкладок, золото и элементы внесения.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Параметры Bags группируют общие параметры вместе. У Оверлеев и Рамки качества есть переключатель Bags и переключатель Банка. Выключение оверлеев оставляет рамки качества на месте.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "Банк, банк отряда и гильдейский банк открываются в виде Вкладка, поэтому предметы остаются в своих ячейках и можно оставлять промежутки. Вид Список по-прежнему сортирует. Интервал компактных категорий действует на сумки и банки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "Автозакрытие закрывает сумки и банк, когда вы уходите от торговца, банка или гильдейского банка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "Списки открываются достаточно широко для полных имен предметов, включая Дополнение.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags и Банк делят одно отображение инвентаря. Личный банк, банк отряда и гильдейский банк открываются в том же окне Банк.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer открывает сумки сохраненного персонажа или сохраненный личный банк, банк отряда или гильдейский банк как вид только для чтения этих окон. Выберите персонажа или гильдию в боковом списке. /1wbags explore тоже открывает его.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Параметры Bags начинаются с Режима. Полная замена оставляет сумки и банки OneWoW. Только Explorer оставляет живые сумки Blizzard или другому аддону, а клавиши сумок, кнопка мини-карты и /1wbags открывают Explorer.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "Отображение, панели, категории и оверлеи сгруппированы вместе. Вид вкладок банка подписан Вкладка. У гильдейского банка есть вид Категория.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "Когда полоса заголовка скрыта, открывайте Параметры, Shopping List и Direct Deposit из меню рядом с гербом в Bags, Банке и гильдейском банке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "Сумки, банк, гильдейский банк и журнал гильдейского банка следуют полосе заголовка. Тонкий, обычный и нет возвращают это место предметам. Перетащите полосу заголовка, чтобы сдвинуть окно.",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "Категории, параметры, очистка, Shopping List, Direct Deposit, сохранение поиска и внесение подходящих предметов используют новые значки.",
    ["WHATS_NEW_C_BAGS_035"] = "Метки происхождения в менеджере категорий сохраняют исходные точки. Значки групп по-прежнему меняются в менеджере. Правый щелчок по заголовку группы в сумках больше не открывает Конструктор значков. Значки вкладок банка по-прежнему выбираются одиночным выбором.",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail и Shopping List показывают одни и те же Отправления. Создайте или измените любое отправление в любом окне. Удаление предупреждает, что убирает отправление из обоих, не удаляя предметы Фарма и не отзывая почту.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "Выберите Быстрое отправление (ящик), чтобы отправить несколько предметов отслеживаемому альту. Положите предметы или введите их ID и задайте количество каждого. До выполнения продолжает частичные отправки. До остановки повторяется при каждом визите к почтовому ящику.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "Новые быстрые отправления ждут Активность >> Обработать у почтового ящика отправителя. Выключите Проверять перед отправкой, чтобы отправлять автоматически. Существующие заказы Фарма продолжают отправляться автоматически.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "Выберите Расширенное отправление (конверт) для ролей, золота, расписаний и либо правил поиска, либо списка конкретных предметов. Расширенные настройки превращают быстрое отправление без потери отправителя или прогресса.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "Почтовый ящик уменьшается, чтобы каждая вкладка и кнопка оставались на экране, включая портативные устройства и больший масштаб интерфейса. Его по-прежнему можно перетаскивать.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "Кнопки входящих переносятся, когда окно становится узким. Используйте Забрать по типу для почты аукциона и других категорий. Отметьте письмо, чтобы увидеть Забрать выбранное, Вернуть и Удалить. Отмена появляется во время сбора.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "Откройте параметры Mail шестеренкой рядом с Закрыть или рядом с вкладками, если полоса заголовка скрыта. Задайте там автосбор золота и предметов или переключитесь на почтовый ящик WoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "Включите Безопасный режим рядом с Имя, чтобы подтверждать незнакомых получателей перед отправкой. Отмена сохраняет черновик. Безопасный режим сначала выключен.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail не дает отправить письмо себе. Активность показывает причину, когда WoW отклоняет отправку, а не сообщает о тайм-ауте.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "Панель Забрать во входящих группирует Все, Золото, Предметы и Забрать по типу, а сортировка по сроку стоит справа. Пустые входящие показывают сообщение и бледные строки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "Написать дает больше места для текста. Вложения используют те же ячейки, что и Bags, а кнопка Отправить показывает почтовый сбор.",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "Наведение на отправление больше не вызывает ошибку.",
    ["WHATS_NEW_C_MAIL_014"] = "Настройки почты больше не открывают Конструктор значков для источников адресов и меток активности. Значки отправлений остаются. Значки ролей показывают только имя роли.",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "Откройте Параметры шестеренкой рядом с Закрыть. Если полоса заголовка скрыта, шестеренка переходит рядом с вкладками.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "Назад из Параметров возвращает ваши предметы на вид.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "Избранное, количества и элементы списка выровнены справа. Покупки и Фарм используют ту же подсветку выбора, что и другие списки OneWoW.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "Заказы на изготовление на боковой панели показывают значок Ремесло, затем предмет, который вы делаете.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "Ремесло показывает рецепты рядом с материалами, включая сколько у вас есть, сколько нужно и чего еще не хватает. Известные рецепты идут первыми. В узких окнах столбцы встают друг под другом.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "Личный банк теперь учитывается вместе с сумками и банком отряда даже при выключенном Искать альтов. Включите его, чтобы учитывать сумки и банки других персонажей и все отслеживаемые гильдейские банки.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "Более мягкие скругленные края показывают, сколько у вас есть для каждого списка, заказа на изготовление или предмета. Нажмите предмет покупок, чтобы увидеть, где у вас есть копии.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "Имена предметов покупок выровнены слева и остаются в одной строке. Количества появляются сразу при открытии списка, под более длинными именами.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "Фарм показывает описание над обоими столбцами и группирует предметы по источнику. Выберите предмет для мест и источников. Создать отправление заполняет предмет и количество для быстрого отправления.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "Количества и действия остаются в тех же столбцах. Значок Ремесло тускнеет, когда рецепта нет. Звезда и корзина совпадают с Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "Наведите курсор на предмет Покупок или Фарма, чтобы увидеть ярлыки под его подсказкой. Фарм объясняет, как предметы со всего OneWoW группируются по источнику.",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "Щелкните список правой кнопкой и выберите Значок списка, чтобы изменить его. Выберите Без значка, чтобы убрать его.",
    ["WHATS_NEW_C_SL_014"] = "Списки покупок сохраняют значок списка. Значки напоминания и завершения убраны. Группы фарма по-прежнему имеют значок группы.",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "На Золоте выберите правило учетной записи или исключение персонажа, задайте сумму, которую оставить, и выберите внесение, снятие или оба. Просмотр показывает, что произойдет в банке, и предупреждает, если не выбрано ни то ни другое.",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "Предметы разделяют привязанные к отряду предметы и материалы, предметы которые оставить, и список внесения. Внести предметы сейчас перемещает только перечисленные предметы.",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit больше не предлагает Конструктор значков на золоте, отряде, хранении и строках списка предметов. Сообщения о сдаче используют стандартную галочку, а строки предметов сохраняют значок предмета.",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "Измените, закрепите, удалите или отметьте трекер избранным из его строки. Его также можно закрепить с панели подробностей. Выберите Изменить, чтобы сменить значок.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "У каждого трекера отдельные строки для названия, сведений категории и прогресса. Удаление трекера спрашивает подтверждение.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "В Новом шаблоны показывают полноцветные значки и растут, чтобы вместить описания.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "Наведите курсор на закрепленный трекер, чтобы изменить видимость, заблокировать перемещение или изменение размера либо скрыть полосу прокрутки. Каждый трекер по умолчанию показывает полосу, когда она нужна. Колесо мыши по-прежнему работает при скрытой полосе.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "У закрепленного трекера та же кнопка свертывания и X, что и у других закрепленных окон. Двойной щелчок или Shift-щелчок по полосе заголовка свертывает или восстанавливает его. В свернутом виде видна только полоса заголовка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "Закрепленный трекер выходит вперед, когда вы его открываете. Нажмите закрепленное окно, чтобы вывести его перед хабом.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "Изменить у трекера теперь включает Фракцию, профессию и событие календаря. Они скрывают несовпадающие разделы на закрепленном трекере. Раздел, заданный как Альянс или Орда, показывает это на своем заголовке.",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "Если на закрепленном трекере ничего не относится к этому персонажу, закрепление так и говорит, а не остается пустым.",
    ["WHATS_NEW_C_TR_010"] = "Создание своего списка больше не спрашивает значок. Значок списка задается позже в Изменить список.",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes переписан и оптимизирован. Он работает только с Core, на Retail и Forever.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes, Игроки, НИП, Зоны, OneWay Pins, Предметы и Коллекционные предметы больше не прокручивают всю страницу. Список по-прежнему прокручивается, когда записей больше, чем помещается.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "Все семь вкладок Notes выравнивают панель управления, поле поиска, список и полосы статуса. Когда кнопкам нужно больше места, откройте Добавить, чтобы их найти.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "Панели редактора используют вашу тему. Цвета меток по-прежнему видны на записях списка и плавающих заметках.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "Ищите над списком OneWay Pins, чтобы фильтровать метки и наборы. Если совпадают только метки внутри набора, открытие набора показывает эти метки. Показывать отключенные наборы находится на панели управления.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "Параметры на вкладке OneWay Pins снова открываются.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "Закрепленное окно зоны остается на панели управления Зон. Наведите на него, чтобы увидеть, что оно показывает или скрывает каждое плавающее окно зоны. Тот же переключатель по-прежнему есть в параметрах Notes.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "Открепление заметки подзоны оставляет на экране заметку родительской зоны и список OneWay Pins.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "Нажмите Изменить на закрепленной заметке или заметке зоны, чтобы править ее, или на списке меток, чтобы открыть OneWay Pins. Если полоса заголовка скрыта, выберите Изменить в меню рядом с гербом.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "Наведите курсор на закрепленную заметку или заметку зоны, чтобы увидеть свой ползунок видимости, Заблокировать перемещение, Заблокировать изменение размера и Скрыть полосу прокрутки. Текст заметки и список дел по умолчанию скрывают полосы прокрутки. Оба по-прежнему можно прокручивать колесом мыши.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "У списка OneWay Pins те же элементы при наведении в цвете диалога Меток. Он хранит свои параметры и работает без заметки зоны.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "При включенном по умолчанию Прикрепить к Zone Notes список переходит на сторону, где больше места, пока вы перетаскиваете заметку. Перетащите сам список, чтобы отделить его и сохранить отдельное положение.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "Двойной щелчок или Shift-щелчок по полосе заголовка OneWay Pins свертывает или восстанавливает список. Он остается прикрепленным к той же заметке зоны, когда вы свертываете или восстанавливаете любое из окон.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "Показывать Zone Notes на списке теперь использует тот же переключатель, что и Закрепленное окно зоны в Параметрах. Он показывает или скрывает все окна зоны, не меняя, какие заметки вы закрепили.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "Значки списка светятся цветом заметки или класса либо совпадают с качеством предмета, когда оно есть. Свечение теперь подходит меньшим членам набора в Коллекционных предметах. Значки флага, компаса, метки, оповещения и звезды снова видны для НИП и Зон.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "Значки флага и компаса заметки используют картинки замены золотых круглых.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "Кнопки свертывания и открытия наружу закрепленной заметки совпадают с Закрыть: тот же размер, и они следуют теме, а не остаются яркими.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "Закрепленные заметки, заметки зоны, список OneWay Pins и закрепленные трекеры делят одну кнопку свертывания, X и двойной щелчок. В свернутом виде каждое окно показывает только полосу заголовка.",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "Удалить на заметке использует картинку корзины. Закрепить использует картинку метки, свойства заметки используют картинку параметров, а оповещение использует картинку оповещения. Создать маршрут на НИП использует картинку пути. Сброс, добавить и удалить в списке дел используют эти картинки. Управление категориями использует картинку управления, справка использует картинку справки, а сортировка использует картинку сортировки.",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins теперь показывает только наборы Midnight. Classic - The War Within и Other больше не включены. Импортируйте строку набора, если эти метки вам еще нужны. Ваши собственные метки не меняются.",
    ["WHATS_NEW_C_NOTES_021"] = "Значки оповещений у игроков, НИП, зон и предметов сохраняют стандартную картинку. Конструктор значков остается на заметках, игроках, НИП, зонах, их категориях, списках и метках.",
    ["WHATS_NEW_C_NOTES_022"] = "Строки списка и строки категорий используют картинку конструктора для конструктора значков. После выбора значка строка по-прежнему показывает выбранный значок.",
    ["WHATS_NEW_C_NOTES_023"] = "Предметы и коллекции сохраняют значок предмета или коллекции. Добавление предмета и свойства предмета показывают этот значок и не открывают конструктор значков.",

})
