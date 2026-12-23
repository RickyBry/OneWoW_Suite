-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

local ADDON_NAME, ns = ...

OneWoW.Locale:Register("OneWoW", "zhCN", {
    ["ADDON_TITLE"] = "OneWoW",
    -- Name shown on Baganator's corner-widget list.
    ["BAGANATOR_WIDGET_LABEL"] = "OneWoW 覆盖层",
    -- Machine-drafted.
    ["PICKER_TITLE"] = "图标选择器",
    ["PICKER_BACKGROUNDS"] = "背景",
    ["PICKER_FRAMES"] = "边框",
    ["PICKER_ICONS"] = "图标",
    ["PICKER_ADVANCED"] = "高级控件",
    ["PICKER_SPECIAL"] = "特殊选项",
    ["PICKER_PRESETS"] = "设计预设",
    ["PICKER_LINK"] = "关联到预设",
    ["PICKER_COPY"] = "使用副本",
    ["PICKER_LINK_HINT"] = "修改此预设时，关联的图标会同步更新。编辑图标时会创建副本。",
    ["PICKER_SAVE_AS"] = "另存为",
    ["PICKER_DELETE_PROMPT"] = "删除此已保存的设计？",
    ["PICKER_DELETED_HINT"] = "关联的图标将保留删除前的外观。",
    ["PICKER_NAME"] = "设计名称",
    ["PICKER_FAVORITE_NAME"] = "为收藏的设计命名，然后按回车键或点击另存为。",
    ["PICKER_BAD_NAME"] = "请输入尚未使用的新名称。",
    ["PICKER_BAD_IMPORT"] = "设计代码无效。",
    ["PICKER_CODE"] = "在此粘贴设计代码。",
    ["PICKER_RESET_LAYER"] = "重置图层",
    ["PICKER_RESET_ALL"] = "全部重置",
    ["PICKER_RESTORE"] = "使用默认值",
    ["PICKER_NO_ICON"] = "无图标",
    ["PICKER_NO_CUSTOM_ICON"] = "无自定义图标",
    ["PICKER_ORIGINAL"] = "原始效果",
    ["PICKER_TRANSPARENT"] = "透明",
    ["PICKER_CONTEXT"] = "预览位置",
    ["PICKER_NOTES"] = "笔记列表",
    ["PICKER_ITEM"] = "背包物品",
    ["PICKER_VISIBLE"] = "可见",
    ["PICKER_THEME"] = "主题",
    ["PICKER_QUALITY"] = "物品品质",
    ["PICKER_NOTE_COLOR"] = "笔记颜色",
    ["PICKER_TIP_ORIGINAL"] = "保留此图层的原始颜色。",
    ["PICKER_TIP_CUSTOM"] = "为此图层选择颜色。之后可点击色块更改颜色。",
    ["PICKER_TIP_THEME"] = "使用主题的第一种强调色。切换主题时颜色会随之改变。",
    ["PICKER_TIP_THEME2"] = "使用主题的第二种强调色。切换主题时颜色会随之改变。",
    ["PICKER_TIP_CLASS"] = "使用角色的职业颜色。",
    ["PICKER_TIP_QUALITY"] = "使用物品品质对应的颜色。",
    ["PICKER_TIP_NOTE"] = "使用为笔记设置的颜色。",
    ["PICKER_TIP_RARITY"] = "使用当前稀有度对应的颜色。",
    ["PICKER_TIP_FACTION"] = "使用阵营颜色。",
    ["PICKER_ANGLE"] = "旋转",
    ["PICKER_THICKNESS"] = "粗细",
    ["PICKER_FLIP_X"] = "水平翻转",
    ["PICKER_FLIP_Y"] = "垂直翻转",
    ["PICKER_SHAPE"] = "形状",
    ["PICKER_ADDITIVE"] = "加法混合",
    ["PICKER_PULSE"] = "脉冲",
    ["PICKER_FADE"] = "淡入淡出",
    ["PICKER_BOUNCE"] = "弹跳",
    ["PICKER_SHAKE"] = "抖动",
    ["PICKER_FLOAT"] = "漂浮",
    ["PICKER_BREATHE"] = "呼吸光效",
    ["PICKER_ORBIT"] = "环绕",
    ["PICKER_SPARKLE"] = "星光闪烁",
    ["PICKER_SHIMMER"] = "微光",
    ["PICKER_INTENSITY"] = "强度",
    ["PICKER_REVERSE"] = "反转方向",
    ["PICKER_DELAY"] = "重复间隔 (秒)",
    ["PICKER_RECENT"] = "最近使用",
    ["PICKER_ATLASES"] = "暴雪图集",
    ["PICKER_GAME"] = "游戏图标",
    ["PICKER_GAME_ONLY"] = "仅支持暴雪图标。请选择游戏图标或输入其文件ID。",
    ["PICKER_CREST_ONLY"] = "请选择一个OneWoW徽章。",
    ["PICKER_INPUT"] = "图集、文件ID、路径或文件名",
    ["PICKER_CUSTOM_HELP"] = "自定义图片",
    ["PICKER_CUSTOM_STEPS"] = "将静态 PNG、TGA 或 BLP 图片直接放入以下文件夹：\n%s\n\n在底部输入框中输入带扩展名的文件名（例如 MyIcon.png），然后点击%s。",
    ["PICKER_CUSTOM_SIZE"] = "请勿使用动图。尽量减小文件大小，建议使用 128x128 像素的图片。尺寸越大的图片在加载后占用的内存越多。",
    ["PICKER_INVALID"] = "图像不可用。",
    ["PICKER_EMPTY"] = "没有匹配的图像。",
    ["PICKER_PRESET_GOLD"] = "传说金色",
    ["PICKER_PRESET_RARE"] = "稀有怪物",
    ["PICKER_PRESET_DANGER"] = "危险NPC",
    ["PICKER_PRESET_QUEST"] = "任务标记",
    ["PICKER_PRESET_TREASURE"] = "宝箱",
    ["PICKER_PRESET_NOTE"] = "重要笔记",
    ["PICKER_PRESET_COLLECT"] = "尚未收集",
    ["PICKER_PRESET_UPGRADE"] = "装备升级",
    ["PICKER_ARTWORK"] = "图像",
    ["PICKER_LAYERS"] = "图层列表",
    ["PICKER_LAYER"] = "图层",
    -- UI Test window (DevTool)
    ["UITEST_TITLE"] = "界面测试",
    ["DEBUG_PANEL_TITLE"] = "调试",
    -- Machine-drafted.
    ["DEBUG_ICON_WATCH"] = "光标下的图标",
    ["DEBUG_ICON_WATCH_TIP"] = "指向一个 OneWoW 图标. 点击会复制它正在加载的媒体路径. 右键或 Esc 停止.",
    ["DEBUG_ICON_NONE"] = "没有 OneWoW 图标",
    ["DEBUG_ICON_MISSING"] = "缺失: %s",
    ["DEBUG_MISSING_PINK"] = "缺失的 OneWoW 媒体显示为粉色",
    ["DEBUG_MISSING_PINK_TIP"] = "将缺失的 OneWoW 媒体文件标成粉色。其他插件不受影响。在你打开之前保持关闭。",
    -- Machine-drafted.
    ["DEBUG_IDR_TITLE"] = "图标设计器检查",
    ["DEBUG_IDR_HINT"] = "点击一行即可打开该界面。",
    ["DEBUG_IDR_UNMARKED"] = "未标记",
    ["DEBUG_IDR_COUNTS"] = "保留 %d，删除 %d，未标记 %d",
    ["DEBUG_IDR_FILTER_ALL"] = "全部位置",
    ["DEBUG_IDR_LOC_TODO"] = "清单行",
    ["DEBUG_IDR_LOC_NOTE_PROPS"] = "笔记属性",
    ["DEBUG_IDR_LOC_SECTION_MENU"] = "分区标题菜单",
    ["DEBUG_IDR_LOC_STEP_MENU"] = "步骤行菜单",
    ["DEBUG_IDR_LOC_USER_OVERLAY"] = "用户覆盖层",
    ["DEBUG_IDR_LOC_SECTION"] = "分区",
    ["DEBUG_IDR_LOC_GROUP"] = "分组图标",
    ["DEBUG_IDR_DOES_SHORTCUT"] = "设置所选搜索快捷方式的图标",
    ["DEBUG_IDR_DOES_STANDALONE"] = "打开没有目标的独立图标设计器",
    ["DEBUG_IDR_DOES_NOTE"] = "设置该笔记的图标",
    ["DEBUG_IDR_DOES_TODO"] = "设置清单项目的图标",
    ["DEBUG_IDR_DOES_CATEGORY"] = "设置分类的图标",
    ["DEBUG_IDR_DOES_PIN"] = "设置该图钉的外观",
    ["DEBUG_IDR_DOES_PACK"] = "设置图钉包的共享外观",
    ["DEBUG_IDR_DOES_TRACKER_LIST"] = "设置该列表的图标",
    ["DEBUG_IDR_DOES_TRACKER_SECTION"] = "设置该分区的图标",
    ["DEBUG_IDR_DOES_TRACKER_STEP"] = "设置该步骤的图标",
    ["DEBUG_IDR_DOES_CURSOR"] = "设置该光标外观",
    ["DEBUG_IDR_DOES_OVERLAY"] = "设置该覆盖层图标",
    ["DEBUG_IDR_DOES_BLIZZARD"] = "在暴雪图标窗口打开单图标选择器",
    ["DEBUG_IDR_DOES_BAG_SECTION"] = "设置该分区图标",
    ["DEBUG_IDR_DOES_BAG_CATEGORY"] = "设置该分类图标",
    ["DEBUG_IDR_DOES_BAG_GROUP"] = "设置该分组图标",
    ["DEBUG_IDR_DOES_BANK_TAB"] = "选择银行标签图标",
    ["DEBUG_IDR_DOES_SHIPMENT"] = "设置该运送图标",
    ["DEBUG_IDR_DOES_SHOP_LIST"] = "设置该列表图标",
    ["DEBUG_IDR_DOES_FARM_GROUP"] = "设置该采集分组图标",
    ["DEBUG_IDR_HINT_SHORTCUT"] = "选择一个快捷方式，然后使用图标设计器链接。",
    ["DEBUG_IDR_HINT_ADD_NOTE"] = "点击添加笔记以查看图标设计器按钮。",
    ["DEBUG_IDR_HINT_NOTE_PROPS"] = "打开笔记属性以查看图标设计器按钮。",
    ["DEBUG_IDR_HINT_NOTE_CAT"] = "点击管理分类以查看分类图标。",
    ["DEBUG_IDR_HINT_WAYPINS_OFF"] = "OneWay Pins 已关闭。打开后才能检查此位置。",
    ["DEBUG_IDR_HINT_PACK_LOOK"] = "打开一个图钉包，然后打开包外观。",
    ["DEBUG_IDR_HINT_RIGHT_CLICK"] = "右键点击此条目中写明的行或单元格。",
    ["DEBUG_IDR_HINT_EDIT_LIST"] = "在所选列表上点击编辑。",
    ["DEBUG_IDR_HINT_EDIT_SECTION"] = "在分区上点击编辑。",
    ["DEBUG_IDR_HINT_EDIT_STEP"] = "在步骤上点击编辑。",
    ["DEBUG_IDR_HINT_OVERLAY_UPGRADE"] = "选择装备升级覆盖层。",
    ["DEBUG_IDR_HINT_OVERLAY_USER"] = "选择一个用户覆盖层。",
    ["DEBUG_IDR_HINT_MACROS"] = "打开宏图标选择器以查看图标设计器按钮。",
    ["DEBUG_IDR_HINT_GROUP_BY"] = "选择一个分类，并将分组方式设为无以外的选项。",
    ["DEBUG_IDR_HINT_BANK_TAB"] = "右键点击银行标签，然后点击标签图标。",
    ["DEBUG_IDR_HINT_SHIPMENT"] = "选择一个运送。",
    ["DEBUG_IDR_HINT_SHOP_LIST"] = "右键点击清单，然后选择清单图标。",
    ["DEBUG_IDR_HINT_FARM"] = "右键点击采集分组标题。",
    ["UITEST_CORE"] = "核心",
    ["UITEST_SCREENS"] = "页面",
    ["UITEST_POPUPS"] = "弹窗",
    ["UITEST_CONFIRMS"] = "确认框",
    ["UITEST_CAT_MAIN"] = "主界面",
    ["UITEST_CAT_DIALOGS"] = "对话框",
    ["UITEST_CAT_CONFIRMATIONS"] = "确认",
    ["UITEST_CAT_BUTTONS"] = "按钮",
    ["UITEST_CAT_CONTROLS"] = "控件",
    ["UITEST_BUTTON_VIEW"] = "按钮外观",
    ["UITEST_CONTROL_VIEW"] = "控件外观",
    ["UITEST_PREVIEW_LANG"] = "测试语言",
    ["UITEST_HINT"] = "对话框和确认框会打开真正的窗口。它们的按钮只会关闭。按钮和控件行显示插件自己的控件。它们不接受点击。",
    ["UITEST_COPY_LINK"] = "复制链接",
    ["UITEST_COPY_TEXT"] = "复制文本",
    ["UITEST_PASTE"] = "粘贴",
    ["UITEST_AUCTIONATOR"] = "Auctionator 提示",
    ["UITEST_TSM"] = "TSM 提示",
    ["UITEST_CATALOG_REPORT"] = "目录报告",
    ["UITEST_DELETE_ROLE"] = "删除职责",
    ["UITEST_DELETE_SHORTCUT"] = "删除快捷搜索",
    ["UITEST_SAMPLE"] = "示例",
    ["UITEST_TOAST"] = "提示",
    ["UITEST_TOAST_INSTANCE"] = "副本提示",
    ["POPUP_TRIM"] = "弹出窗口强调色描边",
    ["DROP_SHADOW"] = "投影",
    ["TITLE_BAR_FILL"] = "标题栏填充",
    ["TITLE_BAR"] = "标题栏",
    ["TITLE_BAR_NORMAL"] = "标准",
    ["TITLE_BAR_THIN"] = "细",
    ["HUB_NAV"] = "导航方式",
    ["HUB_NAV_DESC"] = "在窗口顶部使用下拉菜单或标签。",
    ["HUB_NAV_DROPDOWNS"] = "下拉菜单",
    ["HUB_NAV_TABS"] = "标签",

    -- Addon loader (ns:GetLoadFailureText); other tokens use Blizzard ADDON_* constants
    ["LOAD_FAIL_COMBAT"] = "战斗中无法加载该插件 - 请在战斗结束后重试。",
    ["LOAD_FAIL_OPTED_OUT"] = "该插件已对此角色软禁用 - 请先在\"管理功能\"中启用它。",
    ["LOAD_FAIL_UNKNOWN"] = "无法加载该插件。",

    ["HOME_TAB"] = "首页",
    ["SEARCH_NO_RESULTS"] = "没有匹配的设置或功能。",
    ["PROFILES_SUBTAB"] = "配置文件",

    -- Profiles
    ["PROFILES_SETTINGS_TITLE"] = "界面与插件设置",
    ["PROFILES_SETTINGS_DESC"] = "保存 OneWoW 的主题、语言、覆盖层、传送门设置和全部 QoL 开关。导出即可分享，也可以从其他玩家导入。",
    ["PROFILES_NAME"] = "配置名称",
    ["PROFILES_SAVE"] = "保存配置",
    ["PROFILES_IMPORT_PROFILE"] = "导入配置",
    ["PROFILES_IMPORT"] = "导入",
    ["PROFILES_EMPTY"] = "还没有配置。请在上方保存一个。",
    ["PROFILES_DEFAULT_BADGE"] = "账号默认 - 自动更新",
    ["PROFILES_ACTIVE"] = "当前",
    ["PROFILES_UPDATED"] = "更新于: %s",
    ["PROFILES_SAVED_AT"] = "保存于: %s",
    ["PROFILES_CORE"] = "核心",
    ["PROFILES_CORE_DETAIL"] = "核心 (%s)",
    ["PROFILES_QOL"] = "QoL (%d modules)",
    ["PROFILES_CVARS"] = "%d CVars",
    ["PROFILES_EXPORT"] = "导出",
    ["PROFILES_LOAD"] = "加载",
    ["PROFILES_RESTORE_NOW"] = "立即恢复",
    ["PROFILES_SELECT_ALL"] = "全选",
    ["PROFILES_DELETE_TITLE"] = "删除配置",
    ["PROFILES_DELETE_MSG"] = "删除设置配置 %s? 此操作无法撤销。",
    ["PROFILES_NAME_EMPTY"] = "配置名称不能为空。",
    ["PROFILES_NAME_RESERVED"] = "名称 %s 已被保留。",
    ["PROFILES_SAVED_OK"] = "已保存设置配置: %s",
    ["PROFILES_IMPORTED_OK"] = "已导入设置配置: %s",
    ["PROFILES_IMPORT_FAIL"] = "导入失败: %s",
    ["PROFILES_EXPORT_TITLE"] = "导出配置: %s",
    ["PROFILES_EXPORT_HINT"] = "全选并复制 (Ctrl+A, Ctrl+C) 以分享此配置:",
    ["PROFILES_EXPORT_FILE"] = "-- OneWoW 设置配置\n-- 版本: 1\n",
    ["PROFILES_IMPORT_TITLE"] = "导入界面与插件设置配置",
    ["PROFILES_IMPORT_HINT"] = "将导出的配置数据粘贴到下方, 然后点击导入:",
    ["PROFILES_ERR_EMPTY"] = "输入为空",
    ["PROFILES_ERR_PARSE"] = "读取错误",
    ["PROFILES_ERR_EXEC"] = "执行错误",
    ["PROFILES_ERR_FORMAT"] = "格式无效",
    ["PROFILES_ERR_UNKNOWN"] = "未知错误",
    ["PROFILES_IMPORTED_NAME"] = "已导入",
    ["PROFILES_IMPORTED_DEFAULT"] = "导入的默认配置",
    ["PROFILES_CHAR_TITLE"] = "角色备份",
    ["PROFILES_CHAR_DESC"] = "备份角色的完整设置: 按键、宏、游戏设置、已启用插件和全部 OneWoW 数据。导出后可在小号上恢复或分享给他人。",
    ["PROFILES_CHAR_KEYBINDS"] = "按键",
    ["PROFILES_CHAR_ACC_MACROS"] = "账号宏",
    ["PROFILES_CHAR_CHAR_MACROS"] = "角色宏",
    ["PROFILES_CHAR_GAME"] = "游戏设置",
    ["PROFILES_CHAR_ADDON_SET"] = "插件组合",
    ["PROFILES_CHAR_ADDON_SETTINGS"] = "插件设置",
    ["PROFILES_CHAR_WITH_COUNT"] = "%s (%d)",
    ["PROFILES_CHAR_EMPTY"] = "还没有角色配置。",
    ["PROFILES_CHAR_SAVED_BY"] = "保存者 %s",
    ["PROFILES_CHAR_KEYBINDS_N"] = "按键 (%d)",
    ["PROFILES_CHAR_ACC_MACROS_N"] = "账号宏 (%d)",
    ["PROFILES_CHAR_CHAR_MACROS_N"] = "角色宏 (%d)",
    ["PROFILES_CHAR_CVARS_N"] = "CVars (%d)",
    ["PROFILES_CHAR_ADDONS_N"] = "插件 (%d)",
    ["PROFILES_CHAR_SETTINGS_N"] = "插件设置 (%d)",
    ["PROFILES_CHAR_RESTORE"] = "恢复",
    ["PROFILES_CHAR_DELETE_TITLE"] = "删除角色配置",
    ["PROFILES_CHAR_DELETE_MSG"] = "删除角色配置 %s? 此操作无法撤销。",
    ["PROFILES_CHAR_SAVED_OK"] = "已保存角色配置: %s",
    ["PROFILES_CHAR_DELETED"] = "已删除角色配置: %s",
    ["PROFILES_CHAR_RESTORED"] = "已恢复角色配置: %s",
    ["PROFILES_CHAR_RESULT"] = "- %s",
    ["PROFILES_CHAR_RELOAD"] = "需要重新加载界面才能应用更改。",
    ["PROFILES_CHAR_RELOAD_TITLE"] = "需要重新加载",
    ["PROFILES_CHAR_RELOAD_MSG"] = "需要重新加载界面才能应用恢复的设置。现在重新加载?",
    ["PROFILES_CHAR_RELOAD_NOW"] = "立即重新加载",
    ["PROFILES_CHAR_RESTORE_TITLE"] = "恢复配置: %s",
    ["PROFILES_CHAR_SELECT"] = "选择要恢复的内容:",
    ["PROFILES_CHAR_EXPORT_HINT"] = "全选并复制 (Ctrl+A, Ctrl+C) 以分享此配置:",
    ["PROFILES_CHAR_EXPORT_FILE"] = "-- OneWoW 角色配置\n-- 版本: 1\n",
    ["PROFILES_CHAR_IMPORT_TITLE"] = "导入角色配置",
    ["PROFILES_CHAR_IMPORTED"] = "已导入角色配置: %s",
    ["PROFILES_CHAR_MACRO_SKIP"] = "已达宏上限, 已跳过: %s",
    ["PROFILES_CHAR_ERR_NAME"] = "缺少配置名称",
    ["PROFILES_CHAR_N_KEYBINDS"] = "%d 个按键",
    ["PROFILES_CHAR_N_ACC_MACROS"] = "%d 个账号宏",
    ["PROFILES_CHAR_N_CHAR_MACROS"] = "%d 个角色宏",
    ["PROFILES_CHAR_N_GAME"] = "%d 项游戏设置",
    ["PROFILES_CHAR_N_ADDON_SET"] = "%d 项插件组合更改",
    ["PROFILES_CHAR_N_SETTINGS"] = "%d 项插件设置",
    ["MANAGE_FEATURES_SUBTAB"] = "管理功能",

    -- Roles & Alts settings tab
    ["ROLES_ALTS_SUBTAB"] = "角色与小号",
    ["ROLES_ALTS_TITLE"] = "角色与小号",
    ["ROLES_ALTS_DESC"] = "创建角色分组（如工匠或主力），分配角色并管理 OneWoW 跟踪的角色。分组可让提示信息仅显示你关心的小号数据。",
    ["ROLES_ALTS_NEED_AT"] = "角色与小号需要 OneWoW AltTracker。",
    ["ROLES_ALTS_INSTALL"] = "安装",
    ["ROLES_SECTION"] = "分组",
    ["ROLES_SECTION_DESC"] = "将角色归入命名分组。一个角色可属于多个分组。支持小号范围的提示可使用这些分组。",
    ["ROLE_PRIORITY_DESC"] = "在「管理功能」中，每项功能都以列表中最先设置了该功能的分组为准。角色的单独设置优先于分组设置。",
    ["ROLE_MOVE_UP"] = "上移分组",
    ["ROLE_MOVE_DOWN"] = "下移分组",
    ["ROLES_NEW_BTN"] = "+ 新建分组",
    ["ROLES_NONE"] = "尚无分组。创建一个开始吧。",
    ["ROLES_MEMBER_COUNT"] = "%d 个角色",
    ["ROLES_ASSIGN_BTN"] = "分配",
    ["ROLES_NEW_TITLE"] = "新建分组",
    ["ROLES_RENAME_TITLE"] = "重命名分组",
    ["ROLES_NAME_LABEL"] = "分组名称",
    ["ROLES_DELETE_CONFIRM"] = "删除分组\"%s\"？角色数据保留，仅移除分组归类。",
    ["ROLES_ASSIGN_NONE"] = "未找到角色。",
    ["CHAR_LIST_TITLE"] = "角色列表",
    ["CHAR_LIST_DESC"] = "选择在 OneWoW 各处的角色选择列表中显示哪些信息。始终显示角色名，遇到同名角色时还会显示服务器。只有在可以选择其他玩家的列表中才会显示公会成员。",
    ["CHAR_LIST_GUILD"] = "包含公会成员",
    ["CHAR_LIST_COLOR"] = "在列表中使用职业颜色",
    ["CHAR_LIST_REALM"] = "显示服务器",
    ["CHAR_LIST_LEVEL"] = "显示等级",
    ["CHAR_LIST_RANK"] = "显示公会级别",
    ["CHARS_SECTION"] = "角色",
    ["CHARS_SECTION_DESC"] = "OneWoW 有数据的所有角色。选择已在游戏中删除或重命名的角色，从所有 OneWoW 数据库中移除。移除后将重新加载界面。",
    ["CHARS_NEED_ALTTRACKER"] = "加载 AltTracker 以查看和管理角色。",
    ["CHARS_REMOVE_BTN"] = "移除所选",
    ["CHARS_COUNT"] = "在所有数据库中找到 %d 个角色",
    ["CHARS_NONE"] = "任何数据库中均未找到角色。",
    ["CHARS_ROLES_LABEL"] = "分组：",
    ["CHARS_NO_ROLES"] = "-",
    ["CHARS_REMOVE_CONFIRM_TITLE"] = "确认移除",
    ["CHARS_REMOVE_CONFIRM"] = "从所有 OneWoW 数据库中永久删除 %d 个角色？\n\n|cFFFF6666%s|r\n\n此操作无法撤销。将重新加载界面。",
    ["CHARS_REMOVE_NONE_SELECTED"] = "未选择角色。",
    ["SETTINGS_ROLES_ALTS_POINTER"] = "角色分组、提示信息小号筛选以及从 OneWoW 数据库移除已删角色，均在设置 / %s 中管理。",
    ["SETTINGS_ROLES_ALTS_BTN"] = "打开角色与小号",
    ["HOME_STANDALONE_ADDONS"] = "独立插件",
    ["HOME_STATUS_NOT_FOUND"] = "未找到",
    ["PLACEHOLDER_ENABLE_POINTER"] = "启用位置",
    ["AGGREGATOR_PLACEHOLDER_DESC"] = "此视图整合了来自多个插件的数据。在管理功能中启用下方任一数据来源即可查看物品。",
    ["HOME_MINIMAP_PLACEHOLDER"] = "即将推出",

    ["MODULE_ALTTRACKER"] = "AltTracker",
    ["MODULE_CATALOG"] = "Catalog",
    ["MODULE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["MODULE_NOTES"] = "Notes",
    ["MODULE_QOL"] = "QoL",
    ["MODULE_SHOPPINGLIST"] = "Shopping List",
    ["MODULE_TRACKERS"] = "Trackers",

    ["MODULE_BAGS"] = "Bags",
    ["MODULE_DEVTOOLS"] = "DevTools",

    ["MINIMAP_TOOLTIP_HINT"] = "点击切换 OneWoW",
    ["MINIMAP_MODULES_LOADED"] = "已加载 %d 个模块",
    ["MINIMAP_RIGHT_CLICK"] = "右键点击查看选项",

    -- CopyPaste dialog (ns.CopyPaste)
    ["COPYPASTE_HINT_COPY"] = "按 Ctrl+C 复制",
    ["COPYPASTE_HINT_COPY_MAC"] = "按 Cmd+C 复制",

    ["WIZARD_TITLE"] = "欢迎使用 OneWoW",
    ["MANAGE_SCOPE_LABEL"] = "应用于：",
    ["MANAGE_SCOPE_ALL"] = "所有角色",
    ["MANAGE_INHERIT"] = "重置单独设置",
    ["MANAGE_CUSTOMIZED"] = "已自定义",
    ["MANAGE_ROLE_PREFIX"] = "分组：%s",
    ["MANAGE_OFFLINE_HINT"] = "保存的设置将在下次登录时生效。在 WoW 中禁用的插件必须在插件列表中启用。",
    ["MANAGE_SCOPE_HELP"] = "角色优先继承分组设置，其次继承「所有角色」的设置。选择「重置单独设置」后，应用更改时将恢复继承的设置。",
    ["MANAGE_RESET_PENDING"] = "应用更改时将重置单独设置。",
    ["MANAGE_ROLE_MISSING"] = "此分组已被删除。请选择其他目标。",
    ["MANAGE_CURRENT"] = "%s（当前）",
    ["MANAGE_KEEP_EDITS"] = "要仅将尚未保存的更改转到新选择的目标，还是放弃这些更改？",
    ["MANAGE_ROLE_HINT"] = "此分组的设置优先于「所有角色」的设置，但更高优先级的分组和角色的单独设置仍然优先。更改将在下次登录时生效。",
    ["MANAGE_ACCOUNT_HINT"] = "这些是所有角色的默认设置。分组和角色的单独设置将保留。",
    ["WIZARD_HERO_TITLE"] = "构建你的 OneWoW 配置",
    ["WIZARD_HERO_SUBTITLE"] = "选择你真正使用的插件。OneWoW 会管理配套的数据模块。",
    ["WIZARD_HERO_DESC"] = "从预设开始，然后微调每张功能卡片。未勾选的插件在重载后会完全禁用，因此不会占用内存、CPU 或 SavedVariables。",
    ["WIZARD_HERO_CALLOUT"] = "智能配置向导",
    ["WIZARD_PRESET_MINIMAL"] = "精简",
    ["WIZARD_PRESET_MANUAL"] = "手动",
    ["WIZARD_APPLY_TOOLTIP"] = "应用而不重载。重新启用一个软禁用的功能会立即加载它。未勾选的功能将在你下次重载或登录时停止加载。",
    ["WIZARD_APPLY_BLOCKED_TOOLTIP"] = "请使用\"应用并重载\"：重新启用在 WoW 插件列表中被禁用的插件需要重载。",
    ["WIZARD_APPLY_NO_CHANGES_TOOLTIP"] = "没有待应用的更改。",
    ["WIZARD_APPLY_RELOAD"] = "应用并重载",
    ["WIZARD_APPLY_RELOAD_TOOLTIP"] = "将更改写入 WoW 的插件列表并立即重载。用它来在 WoW 列表中完全禁用某功能，或重新启用在那里被禁用的功能。",
    ["WIZARD_APPLY_RELOAD_SOFT_ONLY_TOOLTIP"] = "无需重载。使用\"应用\"或每行的\"加载插件\"按钮进行软启用/禁用。",
    ["WIZARD_LOAD_ADDON"] = "加载插件",
    ["WIZARD_LOAD_ADDON_TOOLTIP"] = "立即加载此功能，无需重载。",
    ["WIZARD_LOAD_DATA_ADDONS"] = "加载数据插件",
    ["WIZARD_LOAD_DATA_ADDONS_TOOLTIP"] = "立即加载此功能及其选定的数据插件，无需重载。",
    ["WIZARD_DONT_SHOW_AGAIN"] = "不再显示",
    ["WIZARD_GROUP_FEATURES"] = "核心功能",
    ["WIZARD_SUMMARY_SELECTED"] = "已选插件",
    ["WIZARD_SUMMARY_SELECTED_FORMAT"] = "%d / %d",
    ["WIZARD_SUMMARY_DATA"] = "数据模块",
    ["WIZARD_SUMMARY_DATA_FORMAT"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_CATALOG"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALTTRACKER"] = "%d / %d",
    ["WIZARD_DATA_TOOLTIP_ALSO_REQUIRED"] = "Also required: %s",
    ["WIZARD_STORE_BUNDLED"] = "Bundled",
    ["WIZARD_STORE_REQUIRED_BY"] = "Required by %s",
    ["WIZARD_WHATS_AFFECTED"] = "What's affected?",
    ["WIZARD_CAT_DATA_JOURNAL_DESC"] = "Instance and encounter data for the Journal tab and item search.",
    ["WIZARD_CAT_DATA_QUESTS_DESC"] = "当前资料片与上一资料片的任务数据库与完成追踪。",
    ["WIZARD_CAT_DATA_QUESTS_ARCHIVE_DESC"] = "经典旧世到巨龙时代的任务数据。浏览旧资料片、搜索全部任务或查找任务奖励时才会加载。",
    ["WIZARD_CAT_DATA_VENDORS_DESC"] = "NPC、商店、遭遇以及物品搜索中的出售信息。",
    ["WIZARD_CAT_DATA_TRADESKILLS_DESC"] = "Recipe database; required by Shopping List craft features.",
    ["WIZARD_CAT_DATA_ITEMDB_DESC"] = "物品搜索、日志掉落、商人和配方所用的物品名称与识别信息。",
    ["WIZARD_CAT_DATA_ERA_DESC"] = "此资料片的地点、NPC、任务、物品和地图钉。打开 Catalog 标签会加载这些数据。取消主题可跳过。",
    ["WIZARD_CAT_DATA_OTHER_DESC"] = "尚未归入资料片的 Catalog 条目。知道所属资料片后会移过去。",
    ["WIZARD_AFFECTED_JOURNAL_TITLE"] = "Disabling Journal Data",
    ["WIZARD_AFFECTED_JOURNAL_BODY"] = "In Catalog:\n• Journal tab empty\n• Item Search drop filter and drop details\n• Collection status on journal loot\n• Navigate-to-instance from toasts\n\nElsewhere:\n• QoL Item Tracker - no instance/encounter lines on item tooltips\n• QoL - no collection grid on instance-entry toasts or ESC instance panel",
    ["WIZARD_AFFECTED_QUESTS_TITLE"] = "Disabling Quests Data",
    ["WIZARD_AFFECTED_QUESTS_BODY"] = "In Catalog:\n• Quests tab empty (including active-quest views)\n• Item Search quest-reward filter and details\n• Open-to-quest navigation\n\nElsewhere:\n• Notes - no associated-quest list on NPCs\n• Journal - no View Quest or quest completion on journal loot (also needs Quests)\n• AltTracker settings - quest completion not listed for character purge\n• QoL Item Tracker - no quest reward lines on item tooltips",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_TITLE"] = "关闭任务归档",
    ["WIZARD_AFFECTED_QUESTS_ARCHIVE_BODY"] = "在 Catalog 中:\n• 任务分页、搜索和物品搜索奖励中将缺少经典旧世到巨龙时代的任务\n\n当前资料片与上一资料片仍由任务数据包提供。",
    ["WIZARD_AFFECTED_VENDORS_TITLE"] = "Disabling NPC Database",
    ["WIZARD_AFFECTED_VENDORS_BODY"] = "In Catalog:\n• NPCs tab empty\n• Item Search vendor filter and sold-by details\n• Open-to-NPC navigation\n\nElsewhere:\n• Core - no Open NPC in Catalog on NPC context menus\n• QoL Item Tracker - no vendor lines on item tooltips",
    ["WIZARD_AFFECTED_TRADESKILLS_TITLE"] = "Disabling Tradeskills Data",
    ["WIZARD_AFFECTED_TRADESKILLS_BODY"] = "In Catalog:\n• Tradeskills tab empty\n• Item Search crafted filter and recipe details (including known-by alts)\n\nElsewhere:\n• ShoppingList - no craft detection, craft orders, recipe picker, or crafting-quality inventory rollup\n• QoL Professions Panel - no supplemental alt recipe data from tradeskill scans\n• QoL Item Tracker - no profession lines on item tooltips",
    ["WIZARD_AFFECTED_CATALOG_TITLE"] = "关闭 Catalog",
    ["WIZARD_AFFECTED_CATALOG_BODY"] = "Catalog 本身：\n• 所有 Catalog 标签页为空\n• 不会加载任何资料片、其他或专业数据\n\n其他位置：\n• ESC 和 AFK 区域卡片没有区域或地下城数据\n• 物品鼠标提示不再显示掉落、商人、任务或配方来源\n• QoL 专业面板没有 Catalog 配方数据\n• 购物清单的制作检测、制造订单和配方选择为空\n• AltTracker 的专业地点和配方知识受限\n\n如果本会话已经加载 Catalog，请使用应用并重新加载以从内存中卸下。",
    ["WIZARD_AFFECTED_ITEMDB_TITLE"] = "关闭物品数据库",
    ["WIZARD_AFFECTED_ITEMDB_BODY"] = "在 Catalog 中:\n• 物品搜索名称和物品行会变少\n• 日志掉落、商人库存和配方行在实时填充前没有附带的物品名称\n\n其他位置:\n• QoL 物品追踪以及其他用物品识别的界面会等待实时物品名称",
    ["WIZARD_SUMMARY_RELOAD"] = "重载状态",
    ["WIZARD_SUMMARY_PENDING"] = "待处理更改",
    ["WIZARD_RELOAD_TEXT"] = "功能选择已保存。重载界面以应用？",
    ["WIZARD_RELOAD_NOW"] = "立即重载",
    ["WIZARD_FEATURE_ALTTRACKER"] = "AltTracker",
    ["WIZARD_FEATURE_ALTTRACKER_DESC"] = "跨角色仪表盘，用于进度、金币、专业、银行、拍卖和副本锁定。",
    ["WIZARD_FEATURE_CATALOG"] = "Catalog",
    ["WIZARD_FEATURE_CATALOG_DESC"] = "整个套件的资料库：地下城手册、NPC、专业、任务、物品来源、收藏品和住宅。其他 OneWoW 窗口也会使用这些数据。",
    ["WIZARD_FEATURE_NOTES"] = "Notes",
    ["WIZARD_FEATURE_NOTES_DESC"] = "为角色、玩家、NPC、区域、物品和 OneWay Pins 记笔记。",
    ["WIZARD_FEATURE_WAYPINS"] = "OneWay Pins",
    ["WIZARD_FEATURE_WAYPINS_DESC"] = "世界地图和微缩地图上的自定义地标。关闭后隐藏标签、图标和添加菜单。已保存的图钉仍在。",
    ["WIZARD_FEATURE_TRACKERS"] = "Trackers",
    ["WIZARD_FEATURE_TRACKERS_DESC"] = "创建自定义追踪列表、攻略、日常、周常和待办事项。",
    ["WIZARD_FEATURE_QOL"] = "QoL",
    ["WIZARD_FEATURE_QOL_DESC"] = "功能包：自动拾取、自动修理、坐标、坐骑、面板和界面开关。",
    ["WIZARD_FEATURE_BAGS"] = "Bags",
    ["WIZARD_FEATURE_BAGS_DESC"] = "统一的背包、银行和公会银行界面，带分类、排序和导入。",
    ["WIZARD_FEATURE_SHOPPINGLIST"] = "Shopping List",
    ["WIZARD_FEATURE_SHOPPINGLIST_DESC"] = "购物和制作材料清单，可感知专业和小号库存。",
    ["WIZARD_FEATURE_DIRECTDEPOSIT"] = "Direct Deposit",
    ["WIZARD_FEATURE_DIRECTDEPOSIT_DESC"] = "自动在你的角色与战团银行之间转移金币和物品。",
    ["WIZARD_FEATURE_MAIL"] = "Mail",
    ["WIZARD_FEATURE_MAIL_DESC"] = "带选择性收取、通讯录与小号货运的邮箱替换。",
    ["WIZARD_FEATURE_DEVTOOL"] = "DevTool",
    ["WIZARD_FEATURE_DEVTOOL_DESC"] = "开发者工具，用于框体检查、事件、错误、全局变量和图集浏览。",

    ["HOME_COMMAND_OPTIONS"] = "命令选项",
    ["HOME_SUMMARY_FORMAT"] = "已加载 %d 个插件 | %d 个需要注意",
    ["HOME_SUMMARY_FORMAT_ONE"] = "已加载 %d 个插件 | %d 个需要注意",
    ["HOME_ATTENTION_LOAD_PENDING"] = "%s 已启用但未加载。请在\"管理功能\"中加载。",
    ["HOME_ATTENTION_RELOAD"] = "%s 已启用。你有尚未应用的更改，需要重新加载界面。",
    ["HOME_ATTENTION_DIMINISHED"] = "%s 在缺少 %s 的情况下运行。部分功能受限 - 请查看\"管理功能\"。",
    ["HOME_ATTENTION_BROKEN"] = "%s 无法加载：%s",
    ["HOME_ATTENTION_DISMISS"] = "忽略",
    ["HOME_NOT_INSTALLED"] = "未安装",
    ["FEATURE_GET_MISSING"] = "%s 尚未安装。复制 CurseForge 链接，安装后重新加载界面。",
    ["FEATURE_GET_PACK_MISSING"] = "%s 尚未安装。它随 %s 一起提供。复制 CurseForge 链接，安装后重新加载界面。",
    ["FEATURE_GET_DISABLED"] = "%s 已安装但已关闭。启用后即可使用。",
    ["FEATURE_GET_HARD_DISABLED"] = "%s 在插件列表中已禁用。启用后重新加载界面。也可以复制 CurseForge 链接重新安装。",
    ["FEATURE_GET_NOT_LOADED"] = "%s 已启用但未加载。立即加载。",
    ["FEATURE_GET_LOAD_FAILED"] = "%s 无法加载：%s",
    ["FEATURE_GET_LINKS"] = "链接",
    ["FEATURE_GET_COPY"] = "复制",
    ["FEATURE_GET_SITE_CURSEFORGE"] = "CurseForge",
    ["FEATURE_GET_SITE_WAGO"] = "Wago",
    ["FEATURE_GET_SITE_WOWINTERFACE"] = "WoW Interface",
    ["FEATURE_GET_NO_LINK"] = "暂无链接",
    ["FEATURE_GET_RELOAD_HINT"] = "复制下面的链接，安装插件，然后重新加载界面。",
    ["HOME_WHATS_NEW"] = "更新内容",
    ["WHATS_NEW_TITLE"] = "更新内容 - %s",
    ["WHATS_NEW_DONT_SHOW"] = "有插件更新前不再显示",
    ["WHATS_NEW_NO_NOTES"] = "此版本没有更新说明。",
    ["WHATS_NEW_UPDATED"] = "已更新",
    ["WHATS_NEW_FOOTER"] = "上方列表是此插件的全部更改。发行说明按钮会打开维基上的副本。",
    ["WHATS_NEW_URL"] = "https://github.com/RickyBry/OneWoW_Suite/wiki/Release-Notes",
    ["WHATS_NEW_RELEASE_NOTES_BTN"] = "发行说明",
    ["WHATS_NEW_H_HOME_BODY"] = "首页的\"需要注意\"只列出真正的问题（版本不匹配、加载失败、缺少数据包），不会把你主动关闭的功能算进去。非关键项可以忽略。",
    ["WHATS_NEW_H_SLASH_TITLE"] = "斜杠命令",
    ["WHATS_NEW_H_SLASH_BODY"] = "部分聊天命令已更改。如果宏里还在用旧命令，请改掉。背包栏为 /1wbb。复制文本为 /1wcopytext 或 /1wct。",
    ["WHATS_NEW_H_HUBSEARCH_TITLE"] = "主界面搜索",
    ["WHATS_NEW_H_HUBSEARCH_BODY"] = "在 OneWoW 标题栏搜索框里输入，即可跳到对应设置、功能或窗口。简短问句也可以，试试 popup pins。",
    ["WHATS_NEW_H_SETTINGS_TITLE"] = "设置",
    ["WHATS_NEW_H_SETTINGS_BODY"] = "开/关控件改为显示当前状态的单个按钮（柔和绿色开，暗淡关并带红色文字）。行布局为左侧标题与说明、右侧开/关 - 用于背包、QoL 功能、鼠标提示等。",
    ["WHATS_NEW_H_PORTALS_TITLE"] = "QoL - 传送门",
    ["WHATS_NEW_H_PORTALS_BODY"] = "ESC 传送门保留第1赛季弹出菜单，并新增可显示或隐藏的第2赛季行。包含至暗之夜第2赛季地下城传送。未学会的传送门可以变暗显示，可在设置中或菜单打开时调整 ESC 图标大小。",
    ["WHATS_NEW_H_TOOLTIPS_TITLE"] = "QoL - 鼠标提示",
    ["WHATS_NEW_H_TOOLTIPS_BODY"] = "物品追踪的如何获得不再列出隐藏或内部任务，这些行上也不再显示任务或成就ID。如果目录已开启但该数据不在内存中，会显示目录数据未加载。",
    ["WHATS_NEW_H_TRADESKILLS_TITLE"] = "Catalog - Tradeskills",
    ["WHATS_NEW_H_TRADESKILLS_BODY"] = "商业技能配方已更新到经典旧世至至暗之夜（补丁 12.1），包含材料、技能等级，以及我们知道时的学习来源。名称跟随游戏语言。有 Storage 时，拥有/需要数量、手头和已有材料仍然可用。",
    ["WHATS_NEW_H_QUESTS_TITLE"] = "Catalog - Quests",
    ["WHATS_NEW_H_QUESTS_BODY"] = "任务随你打开的资料片一起加载。从经典旧世到至暗之夜（补丁 12.1）已填入我们现有的坐标和文本。打开任务、切换资料片或完成筛选、与任务给予者对话以及交任务领奖不再卡顿。点击给予者或交还者姓名，可在 Catalog NPC 中打开该人物。你接取而我们未随附的任务会被保存。",
    ["WHATS_NEW_H_VENDORS_TITLE"] = "Catalog - Vendors",
    ["WHATS_NEW_H_VENDORS_BODY"] = "商人标签会在你拜访之前列出从经典旧世到至暗之夜的商店。名称、区域和物品名会在你查看时填入，普通商店物品会显示金币价格。住宅、军需官、PvP、公会和地下堡商店会带有类型。打开商人仍会补全其余信息。可按资料片、区域、货币或类型筛选。",
    ["WHATS_NEW_H_MAIL_BODY"] = "在邮箱处，WoW UI / One UI 可切换到默认魔兽邮箱再切回来，无需关闭邮件。WoW UI 下不会自动收取，也不会自动运行发件计划。/1wmail 或微缩地图可回到 One UI。",
    ["WHATS_NEW_H_AUTOMOUNT_TITLE"] = "自动坐骑",
    ["WHATS_NEW_H_AUTOMOUNT_BODY"] = "自动坐骑会在战斗及其他光环受限情况下暂停，无需扫描保密增益即可检测潜行，并在光环数据受限时不再报错。玩家坐骑的鼠标提示使用同样的保护。",
    ["WHATS_NEW_H_JOURNAL_TITLE"] = "Catalog - Journal",
    ["WHATS_NEW_H_JOURNAL_BODY"] = "Journal 掉落与冒险指南一致。世界卡片分别列出世界首领和世界稀有及其掉落，并包含该资料片的探索与冒险者成就。实例类型还列出地区和主城。世界总览仍是完整列表；稀有、首领或成就上的图钉在知道地区时会打开该地的卡片。各资料片的主城和户外地区都随 Journal 提供。卡片显示首领、稀有、物品和成就数量。多个稀有都会掉落的物品会分别列在每个稀有下。已对应首领或稀有的额外掉落会归到该条目，其余仍在普通战利品。来源图标标出冒险指南或 OneWoW 数据。已加载 AllTheThings 时，Journal 会显示已检测到 ATT，并可加入其实时数据。地下堡仍在地心之战与至暗之夜，并保留丰裕筛选。打开 Journal 和卡片不再卡住。",
    ["WHATS_NEW_H_BAGS_UI_BODY"] = "在背包设置 >> 常规中，可以分别替换背包、银行（个人与战团一起）和公会银行。用 #disenchantable (#de) 查找可分解物品，用 #midnights1 / #midnights2 查找至暗之夜第1赛季和第2赛季装备。",
    ["WHATS_NEW_H_CRAFTORDERS_TITLE"] = "QoL - 制造订单",
    ["WHATS_NEW_H_CRAFTORDERS_BODY"] = "你提供会显示你已经有的材料。勾选只显示我还缺的材料即可隐藏它们。金币列可以仅显示金币。将鼠标悬停在一行上可查看银币和铜币。该选项在列下面。",
    ["WHATS_NEW_H_ICONBROWSER_TITLE"] = "QoL - 图标浏览器",
    ["WHATS_NEW_H_ICONBROWSER_BODY"] = "QoL 功能现已包含图标浏览器。选择宏、银行标签、公会银行标签、装备方案或幻化套装图标时可搜索并筛选。",
    ["WHATS_NEW_H_ALTTRACKER_BODY"] = "进度团队按团队副本锁定和冒险指南统计首领。潮缚石窟包含每周世界击杀。史诗钥石列使用本赛季地图，因此无需对照英文名称也能显示最佳纪录。",
    ["WHATS_NEW_H_TRACKERS_BODY"] = "在旧的地下城或团队副本中开始首领战斗不会再报错。",
    ["WHATS_NEW_H_WAYPOINTS_BODY"] = "QoL 的路径点箭头会选择点击把坐标发到哪里：暴雪地图标记，或在该插件已启用时发到 TomTom。TomTom 在加载之前一直显示未检测到。同一选择也用于追踪器步骤、OneWay Pins、商人、NPC 和炉石。",
    ["WHATS_NEW_H_WAYPINS_TITLE"] = "新功能 - OneWay Pins",
    ["WHATS_NEW_H_WAYPINS_BODY"] = "保存银行、制作台、商人以及任何你还会再去的地点。图钉用你自己的图标留在世界地图和微缩地图上。打开 Notes >> OneWay Pins，或世界地图上的 OneWoW 图钉按钮。右键自己的单位框体可在脚下插针，右键任意 NPC 的目标框体可钉住该 NPC。查找地点可搜索区域内的 NPC。在区域中显示标记列表（默认开启）会打开已勾选在固定窗口中显示的图钉列表。没有勾选就没有列表。没有笔记也能使用列表。拖动列表可单独保存位置，或将鼠标移到列表上，开启「停靠到区域笔记」，让列表随固定的区域笔记移动。微缩地图图钉动画默认关闭。在管理功能的 Notes 下开关 OneWay Pins。地图、点击和大小选项在 OneWay Pins 设置面板中。可在该面板关闭地图点击菜单。开启时，从世界地图添加默认使用 Ctrl-右键。",
    ["WHATS_NEW_H_PINPACKS_TITLE"] = "Notes - 图钉包",
    ["WHATS_NEW_H_PINPACKS_BODY"] = "把 OneWay Pins 收进一个包。图钉标签上的一行代表整组。导入的包可像自己创建的一样编辑：添加、删除、重命名和调整顺序。右键图钉或包可看到更多操作。关掉包后，其中图钉会从地图上全部隐藏。可设置包外观，也可给单枚图钉单独图标、背景和效果。可导入或导出包字符串，也可把图钉送进包。",
    ["WHATS_NEW_H_DATABASE_TITLE"] = "数据库已更新",
    ["WHATS_NEW_H_DATABASE_BODY"] = "主页和功能管理按资料片列出 Catalog 数据，另有其他和专业。打开资料片即可在每个 Catalog 标签使用。打开区域、NPC、任务或物品搜索会加载已开启资料片的数据。若该标签要跳过，取消资料片下的主题。",
    ["WHATS_NEW_H_ESC_TITLE"] = "ESC 菜单",
    ["WHATS_NEW_H_ESC_BODY"] = "ESC 现在只显示角色卡片、地区卡片和传送门。邮件、耐久度和拍卖提醒在角色卡片上：悬停查看详情，点击即可打开。地区卡片保留物品提醒图标；将鼠标悬停在笔记上可查看区域笔记。如果地区目录未加载，卡片会说明：左键仍会打开该区域，右键加载数据包并刷新卡片。暂离和副本提示使用同一说明。提醒栏和额外的区域笔记块已去掉。",
    ["WHATS_NEW_H_AFK_TITLE"] = "暂离面板",
    ["WHATS_NEW_H_AFK_BODY"] = "暂离画面上的角色留在中间空隙，不再挡住角色、地区或信息卡片。附魔、采矿、草药学和剥皮周常在上交后显示为已完成。",
    ["WHATS_NEW_H_CATALOG_TABS_TITLE"] = "Catalog - 收藏品和家园",
    ["WHATS_NEW_H_CATALOG_TABS_BODY"] = "Catalog 在物品搜索旁边新增收藏品和家园标签。收藏品列出幻化、坐骑、宠物和玩具及收集状态。家园列出装饰和拥有数量。点击商人、掉落或任务来源即可打开对应的 Catalog 标签。",
    ["WHATS_NEW_H_CATALOG_NPCS_TITLE"] = "目录 - NPC",
    ["WHATS_NEW_H_CATALOG_NPCS_BODY"] = "目录的NPC标签列出商店、训练师、任务给予者、稀有和首领。遭遇卡片显示类型、击杀任务、相关任务、掉落和位置。点击任务、查看掉落或位置可跳到任务、地区或地图。",
    ["WHATS_NEW_H_FARMING_LIST_TITLE"] = "购物清单 - 刷取",
    ["WHATS_NEW_H_FARMING_LIST_BODY"] = "购物清单现在有刷取标签：一份账号通用清单，按获取地点分组。商人提示和拍卖行搜索会告诉你何时可以改买不刷。笔记收藏品里的刷取意图会在能解析物品时加入刷取清单。",
    ["WHATS_NEW_H_FARM_MAIL_BODY"] = "「邮件」和「购物清单」显示同一份货运列表。你可以在任一处创建或编辑快捷货运和高级货运。默认情况下，新建的快捷货运会等待你在 OneWoW 邮箱中检查。选择「活动 >> 处理」即可寄出。",
    ["WHATS_NEW_H_COLLECTOR_TITLE"] = "QoL - 小地图按钮收集器",
    ["WHATS_NEW_H_COLLECTOR_BODY"] = "OneWoW 小地图行可添加 Mail、Settings 和 Portals 按钮。在收集器设置中分别开关。已加载 Mail 时，右键 OneWoW 图标也可打开 Mail。",
    ["WHATS_NEW_H_VERSIONCHECK_TITLE"] = "更新提示",
    ["WHATS_NEW_H_VERSIONCHECK_BODY"] = "附近有人使用更新的 OneWoW 时，聊天、弹出窗口和主页\"需要注意\"会提醒你更新。请从 CurseForge 或 onewow.net 下载。",
    ["WHATS_NEW_H_NAV_TITLE"] = "后退和前进",
    ["WHATS_NEW_H_NAV_BODY"] = "OneWoW 标题栏现在有后退和前进。它们会记住你本次打开的几个分区和标签，以及你正在查看的任务、NPC 或商人。关闭窗口后记录会清空。",
    ["WHATS_NEW_H_AUCTIONS_TITLE"] = "AltTracker - 拍卖",
    ["WHATS_NEW_H_AUCTIONS_BODY"] = "过期拍卖提醒只计算仍在拍卖行或信件中等待的物品，不会把历史上每个过期拍卖都算进去。完整扫描会在价格数据就绪后开始，而不再停在 Waiting for auction data。",
    ["WHATS_NEW_H_AHPRICES_TITLE"] = "AltTracker - 拍卖行价格",
    ["WHATS_NEW_H_AHPRICES_BODY"] = "过早结束的扫描所保存的拍卖价格已清除，包括很多物品显示同一金币价格的那些。打开拍卖行再扫描一次。扫描会等到完整列表。5 分钟后可以再开始一次。15 分钟内会先警告你，因为拍卖行可能会忽略这次扫描。",
    ["WHATS_NEW_H_ATITEMS_TITLE"] = "AltTracker - 物品",
    ["WHATS_NEW_H_ATITEMS_BODY"] = "在物品中点击背包、银行、战团或公会位置，即可在 Bags 浏览器中打开该库存。银行标签已移除。",
    ["WHATS_NEW_H_BAGSEXPLORER_TITLE"] = "Bags - 浏览器",
    ["WHATS_NEW_H_BAGSEXPLORER_BODY"] = "背包、银行和浏览器使用相同的圆角 OneWoW 面板。窗口外观设置包含浏览器的搜索、顶栏和角色列表开关。浏览器仍以只读方式打开已保存的库存。",
    ["WHATS_NEW_H_CATALOG_BODY"] = "你在对话框里学到的任务奖励之后会显示为物品来源。来源行为空时，如果目录已开启但该数据不在内存中，会显示目录数据未加载。专业窗口在 Tradeskills 数据尚未加载时不会再报错。",
    ["WHATS_NEW_H_FIRSTOPEN_TITLE"] = "窗口文字",
    ["WHATS_NEW_H_FIRSTOPEN_BODY"] = "按钮和标签文字在窗口第一次打开时就会显示，包括更新内容和客人订单，而不会在该字体用过一次之前一直空白。",
    ["WHATS_NEW_H_ESCGOLD_TITLE"] = "QoL - 角色卡片",
    ["WHATS_NEW_H_ESCGOLD_BODY"] = "角色卡片可以只显示金币，不显示银币和铜币。选项在 ESC 菜单面板设置的角色卡片下。",
    ["WHATS_NEW_H_QUESTAUTO_TITLE"] = "QoL - 任务自动化",
    ["WHATS_NEW_H_QUESTAUTO_BODY"] = "任务自动化可以在自动接受、交付或任务对话执行前要求 SHIFT、CTRL 或 ALT。关闭后，按住该键会跳过这些操作，包括交付。",
    ["WHATS_NEW_H_SHIPMENTS_BODY"] = "每笔发货的目标下方都有其他服务器选项。发送不变。如果此服务器组之外有人无法收下整封信，取消发货就不会寄出任何东西，活动会写出是谁。仅战团物品仍会把整封信寄给此服务器组，并把战团物品寄给你在其他服务器上的角色。",
    -- machine-drafted
    ["WHATS_NEW_H_RETAILQUESTS_BODY"] = "任务列表包含最新正式服更新加入的任务。",
    ["WHATS_NEW_H_QUESTSTATUS_TITLE"] = "任务状态",
    ["WHATS_NEW_H_QUESTSTATUS_BODY"] = "任务列表图标只显示最优先的一种状态：战团已完成、当前角色已完成、当前角色进行中、已追踪角色已完成、已追踪角色进行中，或尚未开始。红色标记表示还有其他状态。将鼠标悬停在图标上可查看具体状态。收藏星在右侧居中。",
    ["WHATS_NEW_H_QUESTDIALOG_TITLE"] = "任务对话",
    ["WHATS_NEW_H_QUESTDIALOG_BODY"] = "关闭 Catalog 后，任务对话不再报错。",
    ["WHATS_NEW_H_FOREVER_BODY"] = "Forever 的 Catalog 现在列出这个游戏的区域、任务、物品、NPC 和配方。Alt Tracker 会在 Forever 上记录角色。史诗钥石、宏伟宝库等 Retail 专用列仍只在 Retail 显示。",
    ["WHATS_NEW_H_CATALOG_ERA_TITLE"] = "Catalog - 当前资料片",
    ["WHATS_NEW_H_CATALOG_ERA_BODY"] = "Catalog 只加载你所在的资料片，因此标签打开更快、占用内存更少。在筛选中选择资料片或全部，或在物品搜索中输入两个及以上字母，即可加载其余资料片。本区域仍会列出地图上的所有地下城、团队副本和地下堡。",
    ["WHATS_NEW_H_MAPPINS_TITLE"] = "Notes - 地图标记",
    ["WHATS_NEW_H_MAPPINS_BODY"] = "OneWay Pins 把每个资料片的宝藏、稀有、商人、雕文、节日、传送门和其他种类的地图钉各自做成一个包。在 Pins 标签里打开或关闭一个包。你还没用过的资料片包默认是关的。你自己保存的钉不会变。拖动标记列表即可取消停靠并保存位置。将鼠标移到列表上即可重新开启「停靠到区域笔记」。",
    ["WHATS_NEW_H_MIDNIGHTPACKS_TITLE"] = "Notes - 至暗之夜地图钉包",
    ["WHATS_NEW_H_MIDNIGHTPACKS_BODY"] = "OneWay Pins 现在只列出至暗之夜包。旧资料片列表不再包含。如果还需要那些钉，请导入包字符串。你自己保存的钉不会变。",
    ["WHATS_NEW_H_CHARACTER_LISTS_BODY"] = "无需切换角色即可设置其他角色。在设置的应用对象中选择分组或角色。你还可以调整分组优先级并预览角色列表。",
    ["WHATS_NEW_H_ICONDESIGN_BODY"] = "为笔记、地图标记、叠加层等设计图标。你可以分别设置背景、边框和图标的圆角、动画和颜色。将多个图标关联到同一预设即可一起更新，也可以使用副本单独编辑。图案列表现在包含整理后的图标文件夹。",
    ["WHATS_NEW_H_SEARCH_TITLE"] = "搜索",
    ["WHATS_NEW_H_SEARCH_BODY"] = "在 OneWoW 按键设置里绑定搜索, 即可随时打开搜索. 结果先显示名称, 再显示它是什么、在哪里, 并分组列出. 物品结果会显示收集状态, 以及小号、银行和邮件中的存放位置. 制造物品可以显示谁能制作. 搜索也会找到尚未拥有的宠物、玩具和幻化. 点击结果可阅读说明. 点击开关、滑条或数值即可更改. Alt-点击仍会打开该页面. 输入设置名称, 例如显示已禁用的插件, 即可找到并更改该选项. 输入 mount 会列出你拥有的坐骑, 输入名称可找到物品、NPC、任务和设置. 列表下方会显示当前选中的结果.",
    ["WHATS_NEW_H_SEASONAL_TITLE"] = "节日纹章",
    ["WHATS_NEW_H_SEASONAL_BODY"] = "主题 - 图标可以使用节日。选择美服、欧服或亚服假日套组，打开或关闭游戏日历，并为平常日子选择备用纹章。十二月可以显示冬幕节，12月25日改用圣诞。",
    ["CMD_TOGGLE_ONEWOW"] = "切换 OneWoW",
    ["CMD_KEYWORD_HELP"] = "打开搜索关键词帮助",
    ["CMD_OPEN_ALTTRACKER"] = "打开 AltTracker",
    ["CMD_OPEN_NOTES"] = "打开 Notes",
    ["CMD_OPEN_CATALOG"] = "打开 Catalog",
    ["CMD_OPEN_TRACKERS"] = "打开 Trackers",
    ["CMD_OPEN_BAGS"] = "打开 Bags",
    ["CMD_BAGS_EXPORT"] = "导出 Bags 设置",
    ["CMD_OPEN_MAIL"] = "打开 Mail",
    ["CMD_OPEN_DD"] = "打开 Direct Deposit",
    ["CMD_MANUAL_DEPOSIT"] = "手动存入",
    ["CMD_DEPOSIT_PAUSE"] = "暂停存入",
    ["CMD_OPEN_QOL"] = "打开 QoL",
    ["CMD_OPEN_SL"] = "打开 Shopping List",
    ["CMD_SL_ADD"] = "将物品添加到活动列表",
    ["CMD_OPEN_DEVTOOLS"] = "打开 DevTools",
    ["CMD_BAG_BAR"] = "切换背包栏",
    ["CMD_COPY_TEXT"] = "复制光标下的文本",

    ["RESET_UI_SECTION"] = "窗口 - 重置布局",
    ["RESET_UI_DESC"] = "将 OneWoW 窗口重置为默认大小和位置。",
    ["RESET_UI_BTN"] = "重置窗口",

    ["VALUE_AUCTIONATOR_POPUP_TEXT"] = "Auctionator 现在是 OneWoW 鼠标提示中拍卖行价格的来源。OneWoW 已关闭重叠的 Auctionator 鼠标提示行。用 Auctionator 扫描拍卖行以刷新价格。此选项开启期间，OneWoW 的完整拍卖行扫描按钮将被隐藏。",
    ["VALUE_TSM_POPUP_TEXT"] = "OneWoW 将在鼠标提示中显示一条 TSM 价格行。为避免信息重复，请打开 TSM > Settings > Tooltip Settings 并关闭\"Enable TSM tooltips\"，或清除你不需要的单条 TSM 鼠标提示行。",

    ["HOME_STATUS_ALL"] = "对所有角色启用",
    ["HOME_STATUS_SOME"] = "对部分角色启用",
    ["HOME_STATUS_NOTLOADED"] = "已启用，但未加载。请在\"管理功能\"中加载它。",
    ["HOME_STATUS_PENDING_DISABLE"] = "已启用并加载，但下次重载时将不会加载。",
    ["HOME_STATUS_NONE"] = "对此角色禁用",
    ["HOME_MANAGE_POINTER"] = "在此处启用或禁用功能",
    ["HOME_MANAGE_LINK"] = "管理功能",
    ["HOME_VERSION_MISMATCH_NOTICE"] = "部分 OneWoW 插件已过期，与核心版本 %s 不一致。请重新下载完整的 OneWoW 套件，使所有插件保持相同版本。",
    ["HOME_VERSION_MISMATCH_NAMED"] = "已过期：%s。请重新安装套件，使所有插件达到 %s。",
    ["HOME_REMOTE_UPDATE"] = "有更新的 OneWoW（%s）。你当前为 %s。请从 onewow.net 下载。",
    ["VERSION_CHECK_CHAT"] = "有更新的 OneWoW（%s）。请从 onewow.net 下载。",
    ["VERSION_CHECK_POPUP_TITLE"] = "OneWoW 有更新",
    ["VERSION_CHECK_POPUP_BODY"] = "有更新的 OneWoW。\n\n你当前：%s\n较新：%s\n\n请从 onewow.net 下载套件（CurseForge 或网站压缩包）。",
    ["VERSION_CHECK_DONT_SHOW"] = "此版本不再显示",
    ["VERSION_CHECK_DOWNLOAD_BTN"] = "下载",

    ["DATA_MOD_ACCOUNTING"] = "Accounting",
    ["DATA_MOD_AUCTIONS"] = "Auctions",
    ["DATA_MOD_CHARACTER"] = "Character",
    ["DATA_MOD_COLLECTIONS"] = "Collections",
    ["DATA_MOD_ENDGAME"] = "EndGame",
    ["DATA_MOD_PROFESSIONS"] = "Professions",
    ["DATA_MOD_STORAGE"] = "Storage",

    ["CAT_MOD_ZONEDB"] = "地区数据库",
    ["CAT_MOD_NPCDB"] = "NPC数据库",
    ["CAT_MOD_ITEMDB"] = "物品数据库",
    ["CAT_MOD_QUESTDB_CURRENT"] = "任务数据库",
    ["CAT_MOD_QUESTDB_ARCHIVE"] = "任务归档数据库",
    ["CAT_MOD_TRADESKILLDB"] = "专业技能数据库",
    ["CAT_MOD_CATDB"] = "目录数据",
    ["CAT_MOD_ERA_CLASSIC"] = "经典旧世",
    ["CAT_MOD_ERA_FOREVER"] = "Forever",
    ["CAT_MOD_ERA_BURNINGCRUSADE"] = "燃烧的远征",
    ["CAT_MOD_ERA_WOTLK"] = "巫妖王之怒",
    ["CAT_MOD_ERA_CATACLYSM"] = "大地的裂变",
    ["CAT_MOD_ERA_MOP"] = "熊猫人之谜",
    ["CAT_MOD_ERA_WOD"] = "德拉诺之王",
    ["CAT_MOD_ERA_LEGION"] = "军团再临",
    ["CAT_MOD_ERA_BFA"] = "争霸艾泽拉斯",
    ["CAT_MOD_ERA_SHADOWLANDS"] = "暗影国度",
    ["CAT_MOD_ERA_DRAGONFLIGHT"] = "巨龙时代",
    ["CAT_MOD_ERA_TWW"] = "地心之战",
    ["CAT_MOD_ERA_MIDNIGHT"] = "至暗之夜",
    ["CAT_MOD_ERA_OTHER"] = "其他",
    ["CAT_MOD_TOPIC_HUBS"] = "城市与枢纽",
    ["CAT_MOD_TOPIC_ZONE"] = "地区与地下城",
    ["CAT_MOD_TOPIC_ZONE_EXTRA"] = "剩余遭遇",
    ["CAT_MOD_TOPIC_NPC"] = "NPC",
    ["CAT_MOD_TOPIC_QUEST"] = "任务",
    ["CAT_MOD_TOPIC_MAPPIN"] = "地图钉",

    ["HOME_UTILITIES"] = "实用工具",
    ["HOME_SPECIAL_THANKS"] = "特别鸣谢",
    ["HOME_THANKS_NAMES"] = "MacMode、SnerkDevil、tiradox、kellzilla，以及所有的 Beta 测试者",
    ["HUB_NAV_FAVS"] = "收藏",
    ["HUB_NAV_CHOOSE_FAVORITE"] = "选择收藏的页面",
    ["SUBNAV_FAVORITE_TIP"] = "点击将此页面加入收藏或从收藏中移除。在标签模式下，可在收藏标签中拖动页面来调整顺序。",

    ["MODULE_ONEWOW"] = "OneWoW",

    ["UNIT_CTX_HEADER"] = "OneWoW",
    ["UNIT_CTX_ADD_PLAYER_NOTE"] = "添加笔记",
    ["UNIT_CTX_ADD_MOUNT_INFO"] = "添加坐骑信息",
    ["UNIT_CTX_MATCH_MOUNT"] = "匹配坐骑",
    ["UNIT_CTX_ADD_NPC_NOTE"] = "添加笔记",
    ["UNIT_CTX_EDIT_NPC_NOTE"] = "编辑笔记",
    ["UNIT_CTX_UPDATE_LOCATION"] = "更新位置",
    ["UNIT_CTX_ADD_WAYPIN"] = "添加 OneWay Pin",
    ["UNIT_CTX_ADD_WAYPIN_HERE"] = "在此处添加 OneWay Pin",
    ["UNIT_CTX_OPEN_VENDOR_DETAILS"] = "在目录中打开NPC",
    ["UNIT_CTX_NOTES_NOT_LOADED"] = "OneWoW Notes 未加载。",
    ["UNIT_CTX_PLAYMOUNTS_NOT_LOADED"] = "QoL Play Mounts 未加载。",
    ["UNIT_CTX_TARGET_NOT_PLAYER"] = "目标不是玩家。",
    ["UNIT_CTX_PLAYER_EXISTS"] = "玩家笔记已存在：%s",
    ["UNIT_CTX_NPC_LOC_UPDATED"] = "已更新 %s 的位置 (%.1f, %.1f)，位于 %s",
    ["UNIT_CTX_NPC_LOC_FAILED"] = "无法确定当前位置。",
    ["UNIT_CTX_PLAYER_NOT_MOUNTED"] = "%s 未骑乘坐骑。",
    ["UNIT_CTX_MOUNT_NOT_COLLECTED"] = "你的收藏中没有 %s。",
    ["UNIT_CTX_CANNOT_MATCH_FORM"] = "无法匹配 %s（移动形态）。",
    ["UNIT_CTX_CANNOT_FLYING"] = "飞行时无法切换坐骑。",
    ["UNIT_CTX_MATCHING_MOUNT"] = "正在匹配坐骑：%s",
    ["UNIT_CTX_MOUNT_INFO_APPENDED"] = "坐骑信息已添加到 %s 的笔记。",
    ["UNIT_CTX_MOUNT_INFO_ALREADY_RECORDED"] = "%s 的笔记中已记录坐骑信息。",
    ["UNIT_CTX_MOUNT_INFO_CREATED"] = "已为 %s 创建带坐骑信息的笔记。",
    ["UNIT_CTX_MOUNT_MOVEMENT_FORM"] = "移动形态：%s",
    ["UNIT_CTX_MOUNT_LABEL"] = "坐骑：%s",
    ["UNIT_CTX_MOUNT_SOURCE"] = "来源：%s",
    ["UNIT_CTX_MOUNT_STATUS"] = "状态：%s",
    ["UNIT_CTX_MOUNT_UNIDENTIFIED"] = "无法识别%s的坐骑。",

    ["BINDING_HEADER_ONEWOW"] = "|cFF00FF00OneWoW|r",
    ["BINDING_NAME_ONEWOW_TOGGLE"] = "切换 OneWoW 窗口",
    ["BINDING_NAME_ONEWOW_RELOAD_UI"] = "重载界面",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_JUNK"] = "将物品标记为垃圾",
    ["BINDING_NAME_ONEWOW_MARK_ITEM_PROTECTED"] = "将物品标记为受保护",
    ["BINDING_NAME_ONEWOW_SEARCH"] = "搜索",
    ["SEARCH_HINT_CHECK"] = "点击开关即可更改. Alt-点击: 显示此选项.",
    ["SEARCH_HINT_OPEN"] = "点击: 打开.",
    ["SEARCH_HINT_MOUNT"] = "点击: 召唤.",
    ["SEARCH_HINT_CATALOG"] = "点击: Catalog.",
    ["SEARCH_HINT_QUEST"] = "点击: 任务.",
    ["SEARCH_HINT_NPC"] = "点击: NPC.",
    ["SEARCH_HINT_ZONE"] = "点击: 区域.",
    ["SEARCH_HINT_ACHIEVEMENT"] = "点击: 成就.",
    ["SEARCH_HINT_USE"] = "点击: 使用.",
    ["SEARCH_HINT_TOYBOX"] = "点击: 玩具箱.",
    ["SEARCH_HINT_SPELL"] = "点击: 法术书.",
    ["SEARCH_HINT_TITLE"] = "点击: 头衔.",
    ["SEARCH_HINT_BAGS"] = "点击: 背包.",
    ["SEARCH_HINT_MAIL"] = "点击: 邮件.",
    ["SEARCH_HINT_NOTE"] = "点击: 笔记.",
    ["SEARCH_HINT_PIN"] = "点击: 地图标记.",
    ["SEARCH_HINT_TRACKER"] = "点击: 追踪.",
    ["SEARCH_HINT_LIST"] = "点击: 购物清单.",
    ["SEARCH_HINT_CHARACTER"] = "点击: 角色.",
    ["SEARCH_HINT_HOUSING"] = "点击: 住宅.",
    ["SEARCH_HINT_MOUNTS"] = "点击: 坐骑.",
    ["SEARCH_HINT_PETS"] = "点击: 宠物.",
    ["SEARCH_HINT_TRANSMOG"] = "点击: 外观.",
    ["SEARCH_HINT_STORAGE"] = "点击: 物品.",
    ["SEARCH_HINT_SLIDER"] = "用 - 和 + 更改。Alt-点击: 显示此选项。",
    ["SEARCH_HINT_DROPDOWN"] = "点击数值进行更改。Alt-点击: 显示此选项。",
    ["SEARCH_KNOWN"] = "已知",
    ["SEARCH_NOT_KNOWN"] = "未知",
    ["SEARCH_ALT_COLLECTED"] = "小号已收集",
    ["SEARCH_DRAG"] = "拖动即可移动.",
    -- machine-drafted
    ["SEARCH_GRIP_MENU"] = "右键选择搜索条保持显示, 变淡或隐藏.",
    ["SEARCH_IDLE_SHOW"] = "始终显示",
    ["SEARCH_IDLE_DIM"] = "未使用 - 变淡",
    ["SEARCH_IDLE_HIDE"] = "未使用 - 隐藏",
    ["SEARCH_IDLE_PRESS"] = "按 %s 显示",
    ["SEARCH_IDLE_PRESS_TWO"] = "按 %s 或 %s 显示",
    ["SEARCH_IDLE_UNBOUND"] = "在%s中设置按键以显示",
    ["SEARCH_LINE_PLACE"] = "地点",
    ["SEARCH_LINE_BOSS"] = "首领",
    ["SEARCH_LINE_ACHIEVEMENT"] = "成就",
    ["SEARCH_LINE_TOY"] = "玩具",
    ["SEARCH_LINE_PET"] = "宠物",
    ["SEARCH_LINE_SPELL"] = "法术",
    ["SEARCH_LINE_TITLE"] = "头衔",
    ["SEARCH_LINE_BAG"] = "背包: %d",
    ["SEARCH_LINE_BANK"] = "银行: %d",
    ["SEARCH_LINE_WARBAND"] = "战团银行: %d",
    ["SEARCH_LINE_NOTE"] = "笔记",
    ["SEARCH_LINE_PIN"] = "地图标记",
    ["SEARCH_LINE_TRACKER"] = "追踪",
    ["SEARCH_LINE_LIST"] = "购物清单",
    ["SEARCH_LINE_CHARACTER"] = "角色",
    ["SEARCH_LINE_RECIPE"] = "配方",
    ["SEARCH_LINE_HOUSING"] = "住宅",
    ["SEARCH_LINE_MAIL"] = "邮件",
    ["SEARCH_LINE_GOLD"] = "金币",
    ["SEARCH_LINE_VENDOR"] = "商人: %s",
    ["SEARCH_LINE_ZONE"] = "区域: %s",
    ["SEARCH_LINE_COST"] = "价格: %s",
    ["SEARCH_LINE_ILVL"] = "物品等级 %d",
    ["SEARCH_LINE_COUNT"] = "拥有 %d",
    ["SEARCH_LINE_NPC"] = "NPC",
    ["SEARCH_LINE_QUEST"] = "任务",
    ["SEARCH_LINE_TRANSMOG"] = "外观",
    ["SEARCH_LINE_STORAGE"] = "存放",
    ["SEARCH_LINE_CRAFTER"] = "%s - %s",
    ["SEARCH_LINE_MADE_BY"] = "可由 %s 制作",
    ["SEARCH_STATE_ON"] = "开",
    ["SEARCH_STATE_OFF"] = "关",
    ["SEARCH_FILTER"] = "筛选",
    ["SEARCH_FILTER_SHOW"] = "显示这些结果",
    ["SEARCH_FILTER_OPTIONS"] = "OneWoW 选项",
    ["SEARCH_FILTER_NPC"] = "NPC",
    ["SEARCH_FILTER_LOCATION"] = "地点",
    ["SEARCH_FILTER_ITEM"] = "物品",
    ["SEARCH_FILTER_QUEST"] = "任务",
    ["SEARCH_FILTER_MOUNT"] = "坐骑",
    ["SEARCH_FILTER_COLLECTIBLE"] = "收藏",
    ["SEARCH_FILTER_SPELL"] = "法术",
    ["SEARCH_FILTER_SAVED"] = "笔记和列表",
    ["SEARCH_FILTER_ONLY"] = "只显示",
    ["SEARCH_FILTER_ALL"] = "全部",
    ["SEARCH_FILTER_OWNED"] = "我已拥有",
    ["SEARCH_FILTER_MISSING"] = "我还没有",

    ["SEARCH_SHORTCUTS_SUBTAB"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_TITLE"] = "Search Shortcuts",
    ["SEARCH_SHORTCUTS_DESC"] = "快捷方式是搜索的短名称。在任意 OneWoW 搜索框中，自定义关键词输入 #name，已保存的表达式输入 SAVED(Name)。背包分类列在这里，方便查看名称。分类请在背包中修改。",
    ["SEARCH_SHORTCUT_ALIAS_DELETE"] = "删除自定义关键词 #%s？",
    ["SEARCH_SHORTCUT_SAVED_DELETE"] = "删除已保存表达式 %s？",
    ["SEARCH_SHORTCUTS_FILTER_ALL_TYPES"] = "全部类型",
    ["SEARCH_SHORTCUTS_FILTER_PLACEHOLDER"] = "按名称或表达式筛选",
    ["SEARCH_SHORTCUTS_NEW_TOKEN"] = "自定义关键词",
    ["SEARCH_SHORTCUTS_NEW_SAVED"] = "已保存表达式",
    ["SEARCH_SHORTCUTS_LINT_LINK"] = "检查失效引用",
    ["SEARCH_SHORTCUTS_TYPE_TOKEN"] = "自定义关键词",
    ["SEARCH_SHORTCUTS_TYPE_SAVED"] = "已保存表达式",
    ["SEARCH_SHORTCUTS_TYPE_CATEGORY"] = "背包分类",
    ["SEARCH_SHORTCUTS_SELECT_PLACEHOLDER"] = "选择要编辑的快捷方式",
    ["SEARCH_SHORTCUTS_EXPRESSION_LABEL"] = "表达式",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD"] = "插入关键词...",
    ["SEARCH_SHORTCUTS_INSERT_KEYWORD_TIP"] = "选择一个内置关键词，插入到表达式中的光标位置。别名用于搜索；始终插入主名称。",
    ["SEARCH_SHORTCUTS_TOKEN_HINT"] = "字母、数字、下划线",
    ["SEARCH_SHORTCUTS_USED_BY"] = "被用于",
    ["SEARCH_SHORTCUTS_USED_BY_NONE"] = "尚无引用。",
    ["SEARCH_SHORTCUTS_MORE_REFS"] = "还有 +%d 个",
    ["SEARCH_SHORTCUTS_REFS_HEADER"] = "%d 个引用：",
    ["SEARCH_SHORTCUTS_OPEN_IN_BAGS"] = "在背包中打开",
    ["SEARCH_SHORTCUTS_BAGS_UNAVAILABLE"] = "背包不可用。请在功能管理中启用。",
    ["SEARCH_SHORTCUTS_EMPTY_SEARCH"] = "没有符合此筛选的快捷方式。",
    ["CATALOG_WRITE_PROCEED"] = "仍然保存",
    ["CATALOG_WRITE_PROCEED_DELETE"] = "仍然删除",
    ["CATALOG_WRITE_PROCEED_RENAME"] = "仍然重命名",
    ["CATALOG_WRITE_PROCEED_CLAIM"] = "使用此名称",
    ["CATALOG_WRITE_BREAKS_DELETE"] = "删除\"%1$s\"将破坏 %2$d 处引用：",
    ["CATALOG_WRITE_BREAKS_RECLAIM"] = "名称\"%1$s\"仍作为旧名称在使用。收回它会悄然改变 %2$d 处引用的含义：",
    ["CATALOG_WRITE_BREAKS_CAPPED"] = "重命名会腾出空间并丢弃最旧的旧名称\"%1$s\"，而 %2$d 处引用仍在使用它：",
    ["CATALOG_WRITE_SAFE_DELETE"] = "目前删除\"%s\"不会破坏任何内容。",
    ["CATALOG_WRITE_SAFE_RECLAIM"] = "目前收回名称\"%s\"不会改变任何内容。",
    ["CATALOG_WRITE_SAFE_CAPPED"] = "目前丢弃旧名称\"%s\"不会破坏任何内容。",
    ["CATALOG_WRITE_RECLAIM_TAIL"] = "若之后删除新条目，此名称将不再指向任何内容 - 旧的重定向不会恢复。",
    ["CATALOG_WRITE_RESTORABLE_HEADER"] = "目前未受影响，但保存在你可以恢复的状态中：",
    ["CATALOG_WRITE_RESTORABLE_TAIL"] = "在加载其中之一前不会有任何变化 - 加载后，上述文本会回来，但其指向的内容已不存在。",
    ["CATALOG_WRITE_MORE"] = "......以及另外 %d 项",
    ["CATALOG_WRITE_INCOMPLETE"] = "另有 %1$d 个插件未加载，因此此列表可能不完整：%2$s",
    ["SEARCH_SHORTCUTS_EMPTY"] = "Nothing here yet.",
    ["SEARCH_SHORTCUTS_EMPTY_FILTERED"] = "Nothing of this kind yet.",
    ["SEARCH_SHORTCUTS_FILTER_TOKEN"] = "关键词",
    ["SEARCH_SHORTCUTS_FILTER_SAVED"] = "表达式",
    ["SEARCH_SHORTCUTS_FILTER_CATEGORY"] = "背包分类",
    ["SEARCH_SHORTCUTS_USAGE"] = "%d use(s)",
    ["SEARCH_SHORTCUTS_FORMER_NAMES"] = "也响应 %s",
    ["SEARCH_SHORTCUTS_DUPLICATE_TITLE"] = "%s already holds this exact expression.",
    ["SEARCH_SHORTCUTS_DUPLICATE_BODY"] = "Two copies of one rule drift apart the moment you edit one of them. Point this at %s instead?",
    ["SEARCH_SHORTCUTS_DUPLICATE_ACCEPT"] = "Use a reference",
    ["SEARCH_SHORTCUTS_DUPLICATE_KEEP"] = "Keep both",
    ["SEARCH_SHORTCUTS_SHADOWED_TIP"] = "A built-in keyword of this name was registered later and wins, so this entry never matches. Rename it to get it back - the expression is kept either way.",
    ["CATALOG_LINT_BUTTON"] = "检查引用",
    ["CATALOG_LINT_TITLE"] = "引用检查",
    ["CATALOG_LINT_CLEAN"] = "所有引用均可解析，也未发现其他问题。",
    ["CATALOG_LINT_HEADER"] = "有 %d 处引用值得检查：",
    ["CATALOG_LINT_EXTRAS_HEADER"] = "发现的其他问题：",
    ["CATALOG_LINT_INCOMPLETE"] = "有 %1$d 个插件未加载，因此结果不完整：%2$s",
    ["CATALOG_LINT_STATUS_MISSING"] = "无此条目 - 拼写错误，或已被删除",
    ["CATALOG_LINT_STATUS_FORMER"] = "通过旧名称解析",
    ["CATALOG_LINT_STATUS_EMPTY"] = "条目存在但没有规则",
    ["CATALOG_PRUNE_BUTTON"] = "清理旧名称",
    ["CATALOG_PRUNE_TITLE"] = "清理旧名称",
    ["CATALOG_PRUNE_NONE"] = "每个旧名称仍被引用。无需清理。",
    ["CATALOG_PRUNE_BLOCKED"] = "无法安全检查：以下插件拥有自己的表达式但未加载 - %s。请加载它们，或使用 /1wsc prune apply force。",
    ["CATALOG_PRUNE_HEADER"] = "有 %d 个旧名称未被任何内容引用，可以删除：",
    ["CATALOG_PRUNE_TAIL"] = "旧名称的存在只是为了让较早的文本仍能解析。删除一个会释放该条目的一个槽位；此后使用该名称编写的内容将不再匹配。",
    ["CATALOG_PRUNE_ITEM"] = "%1$s - %2$s 的旧名称",
    ["CATALOG_PRUNE_CONFIRM"] = "清理",
    ["SAVED_SEARCH_INVALID_NAME"] = "Names can only use letters, numbers, spaces, -, _, and +.",
    ["SAVED_SEARCH_DUPLICATE_NAME"] = "A named expression with that name already exists.",
    ["SAVED_SEARCH_EMPTY_QUERY"] = "Enter an expression before saving.",
    ["SAVED_SEARCH_NOT_FOUND"] = "Named expression not found.",
    ["ALIAS_INVALID"] = "Invalid alias.",
    ["ALIAS_INVALID_NAME"] = "Alias names can only use letters, numbers, and underscores.",
    ["ALIAS_COLLIDES_BUILTIN"] = "That name is already a built-in keyword and cannot be used as an alias.",
    ["ALIAS_DUPLICATE"] = "An alias with that name already exists.",

    -- Status cards (You / Here / Alerts)
    ["STATUSCARD_ITEM_ALERT"] = "物品提醒",
    ["STATUSCARD_ITEM_ALERT_MANY"] = "全部!",
    ["STATUSCARD_NOTES_HERE"] = "此处笔记",
    ["STATUSCARD_SOURCE_EMPTY"] = "此处没有",
    ["STATUSCARD_CLICK_OPEN_FORMAT"] = "点击打开%s",
    ["STATUSCARD_LISTS_MORE_FORMAT"] = "还有 %d 件",
    ["STATUSCARD_CACHE_AVAILABLE"] = "宝箱可领取",
    ["STATUSCARD_NO_GUILD"] = "无公会",
    ["STATUSCARD_NO_COLLECTIONS"] = "此地没有收藏品",
    ["STATUSCARD_RARES_FORMAT"] = "%d 个稀有",
    ["STATUSCARD_COLLECTED_FORMAT"] = "已收集 %d/%d",
    ["STATUSCARD_MISSING_FORMAT"] = "缺少 %d",
    ["STATUSCARD_TMOGS_FORMAT"] = "幻化: %d/%d",
    ["STATUSCARD_MOUNTS_FORMAT"] = "坐骑: %d/%d",
    ["STATUSCARD_PETS_FORMAT"] = "宠物: %d/%d",
    ["STATUSCARD_TOYS_FORMAT"] = "玩具: %d/%d",
    ["STATUSCARD_RECIPES_FORMAT"] = "配方: %d/%d",
    ["STATUSCARD_HOUSING_FORMAT"] = "住宅: %d/%d",
    ["STATUSCARD_QUESTS_FORMAT"] = "任务: %d/%d",
    ["STATUSCARD_CITY"] = "城市",
    ["STATUSCARD_INSTANCE"] = "副本",
    ["STATUSCARD_CLICK_CHARACTER"] = "点击打开角色界面",
    ["STATUSCARD_CLICK_CATALOG"] = "点击在目录中打开此区域",
    ["STATUSCARD_ZONES_NOT_LOADED"] = "地区目录未加载",
    ["CATALOG_NOT_ENABLED"] = "目录未启用",
    ["CATALOG_NOT_LOADED"] = "目录数据未加载",
    ["STATUSCARD_CLICK_LOAD_ZONES"] = "右键立即加载",
    ["STATUSCARD_ZONE_NOTES"] = "区域笔记",
    ["STATUSCARD_ZONE_TODOS"] = "任务:",
    ["STATUSCARD_WAYPINS"] = "ONEWAY PINS",
    ["STATUSCARD_ADD_ZONE_NOTE"] = "添加笔记",
    ["STATUSCARD_NO_ZONE_NOTES"] = "此区域没有笔记",
    ["STATUSCARD_NO_NOTES"] = "没有笔记",
    ["STATUSCARD_AFK_TIME"] = "暂离: %s",
    ["STATUSCARD_ALERTS"] = "提醒",
    ["STATUSCARD_NO_ALERTS"] = "目前没有提示",
    ["STATUSCARD_MAIL_WAITING"] = "有邮件待取",
    ["STATUSCARD_AUCTIONS_EXPIRING_FORMAT"] = "%d 个拍卖即将到期",
    ["STATUSCARD_AUCTIONS_EXPIRED_FORMAT"] = "%d 个已过期拍卖",
    ["STATUSCARD_AUCTIONS_GOLD_FORMAT"] = "拍卖金币待取: %s",
    ["STATUSCARD_ALTS_MAIL_FORMAT"] = "%d 个小号有邮件",
    ["STATUSCARD_NO_MAIL"] = "没有未读邮件",
    ["STATUSCARD_DURABILITY_FORMAT"] = "已装备耐久度：%d%%",
    ["STATUSCARD_DURABILITY_LOW"] = "耐久度偏低（%d%%）",
    ["STATUSCARD_WEEKLY_RESET"] = "每周重置",
    ["STATUSCARD_DAILY_RESET"] = "每日重置",
    ["STATUSCARD_LABELED_VALUE"] = "%s: %s",
    ["STATUSCARD_NOT_YET_ACCEPTED"] = "尚未接受",
    ["STATUSCARD_RESTED"] = "休息经验值",
    ["STATUSCARD_FULLY_RESTED"] = "已满",
    ["STATUSCARD_TIP_VENDOR_REPAIR"] = "商人不只卖东西，还能修理。",
    ["STATUSCARD_TIP_HEARTH_BIND"] = "把炉石绑在你常去的旅店。",
    ["STATUSCARD_TIP_MAIL_WAIT"] = "邮件会在邮箱里留 30 天。",
    ["STATUSCARD_TIP_BANK_GEAR"] = "背包会装满 - 把不用的装备存进银行。",
    -- Search help, font faces, and chat lines.
    -- Machine-drafted.
    ["FONT_FACE_DEFAULT"] = "WoW 默认",
    ["GUI_EDIT_BOX"] = "编辑框",
    ["GUI_TOGGLE_ON"] = "开",
    ["GUI_TOGGLE_OFF"] = "关",
    ["KW_CAT_GRAMMAR"] = "语法与运算符",
    ["KW_CAT_BIND"] = "绑定",
    ["KW_CAT_GEAR"] = "装备",
    ["KW_CAT_WEAPON"] = "武器",
    ["KW_CAT_SLOT"] = "装备栏",
    ["KW_CAT_CLASS"] = "职业 / 专精",
    ["KW_CAT_STAT"] = "属性",
    ["KW_CAT_SOCKET"] = "插槽 / 宝石",
    ["KW_CAT_CONSUM"] = "消耗品",
    ["KW_CAT_PROF"] = "专业 / 配方",
    ["KW_CAT_COLLECT"] = "收藏品 (玩具 / 坐骑 / 宠物)",
    ["KW_CAT_TRANSMOG"] = "幻化 / 化生台",
    ["KW_CAT_UPGRADE"] = "升级",
    ["KW_CAT_STATE"] = "物品状态",
    ["KW_CAT_CONTEXT"] = "物品来源",
    ["KW_HELP_WINDOW_TITLE"] = "搜索关键字与语法",
    ["KW_HELP_FOOTER"] = "点击任意关键字即可插入搜索框。用 & | ! (or and / or / not) 组合。",
    ["KW_HELP_FILTER_PLACEHOLDER"] = "筛选关键字 (例如 mount, boe, rare)...",
    ["KW_HELP_BUTTON_TITLE"] = "搜索帮助",
    ["KW_HELP_BUTTON_DESC"] = "按物品名或 #keywords 搜索。用 & | ! (or and / or / not) 组合。id= 是物品 ID; 纯数字匹配 ilvl。点击可打开关键字标签。",
    ["KW_HELP_SEARCH_DESC"] = "按物品名或 #keywords 搜索。用 & | ! (or and / or / not) 组合。id= 是物品 ID; 纯数字匹配 ilvl。用 ? 按钮打开关键字标签。",
    ["KW_GRAMMAR_AND"] = "两个条件都必须匹配 (默认)。",
    ["KW_GRAMMAR_OR"] = "任一条件匹配即可。",
    ["KW_GRAMMAR_NOT"] = "否定一个条件。",
    ["KW_GRAMMAR_GROUP"] = "用括号把词分组。",
    ["KW_GRAMMAR_RARE"] = "匹配所有精良品质物品。",
    ["KW_GRAMMAR_BOUND"] = "匹配灵魂绑定或战团绑定的物品。",
    ["KW_GRAMMAR_MIX"] = "混用 OR 和 AND 的示例。",
    ["KW_GRAMMAR_ILVL"] = "数值属性比较与范围。",
    ["KW_GRAMMAR_PRICE"] = "金/银/铜数值: 50g, 10s 5c, 或原始铜币。",
    ["KW_GRAMMAR_NAME"] = "按物品名做'包含'匹配 (直接输入文字也一样)。",
    ["KW_GRAMMAR_COMPLEX"] = "复杂示例: 物品等级 600 及以上且非灵魂绑定的史诗物品。",
    ["VERSION_NEARBY_LINE"] = "附近: %s (%d)",
    ["VERSION_NEARBY_PARTY"] = "小队",
    ["VERSION_NEARBY_RAID"] = "团队",
    ["VERSION_NEARBY_INSTANCE"] = "副本",
    ["VERSION_NEARBY_GUILD"] = "公会",
    ["VERSION_NEARBY_YELL"] = "大喊范围",
    ["VERSION_NEARBY_WHISPER"] = "密语",
    ["VERSION_NEARBY_BN"] = "Battle.net",
    ["UPGRADE_PAWN_DETECTED_CHAT"] = "已检测到 Pawn - 升级检测使用 %s 模式。",
    ["UPGRADE_PAWN_MISSING_CHAT"] = "未找到 Pawn - 升级检测已改为物品等级模式。",
    ["LOCALE_REPORT_TITLE"] = "OneWoW 语言",
    ["LOCALE_REPORT_NONE"] = "(无)",
    ["LOCALE_REPORT_ACTIVE"] = "当前语言: %s",
    ["LOCALE_REPORT_SUPPORTED"] = "支持: %s",
    ["LOCALE_REPORT_SCOPE"] = "%s: %d 个键 [%s]",
    ["LOCALE_REPORT_NO_COLLISIONS"] = "没有 shared/scope 冲突。",
    ["LOCALE_REPORT_COLLISIONS"] = "%d 个 shared/scope 冲突:",
    ["LOCALE_REPORT_DEFINES"] = "%s 定义了 shared 键 %s",
    ["LOCALE_REPORT_UNKNOWN"] = "未知语言 (不在 SUPPORTED 中): ",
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
    ["KW_HELP_ALIASES"] = "别名: %s",
    ["KW_HELP_CLICK_INSERT"] = "点击即可插入搜索框。",
    ["CHAT_LOADED_BANNER"] = "|cFF00FF00OneWoW|r |cFF888888v.%s|r: %s |cFF00FF00已加载|r - /1w",
    ["COMPARTMENT_TITLE"] = "|cFFFFD1001WoW|r",
    ["TRACE_DUMP_HEADER"] = " 导出 - 记录 %s, %d 个事件",
    ["TRACE_DUMP_EMPTY"] = "  (没有事件 - 先 /1wtrace on, 再 /reload 以记录启动过程)",
    ["TRACE_ENABLED"] = ": |cFF00FF00已启用|r. /reload 以记录启动过程, 然后 /1wtrace dump",
    ["TRACE_DISABLED"] = ": 已禁用. /1wtrace dump 仍可使用.",
    ["TRACE_CLEARED"] = ": 环形记录已清空.",
    ["TRACE_USAGE"] = ": 用法: /1wtrace on | off | clear | dump  (记录 %s)",
    ["PE_DEBUG_NO_DATA"] = ":   (没有鼠标提示数据)",
    ["PE_DEBUG_LINE_COUNT"] = ":   %d 行",
    ["PE_DEBUG_LINE"] = ":   [%d] type=%s gray=%s season=%s",
    ["PE_DEBUG_LEFT"] = ":        left=%q",
    ["PE_DEBUG_RIGHT"] = ":       right=%q",
    ["PE_DEBUG_STRIPPED"] = ":     stripped=%q",
    ["PE_DEBUG_LEFTCOLOR"] = ":        leftColor=%s",
    ["PE_DEBUG_HEADER"] = ": === 鼠标提示调试 ===",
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
    ["PE_DEBUG_NEED_TARGET"] = ": 将鼠标悬停在背包栏/提示物品上, 拿起一个物品, 或传入 itemID / 物品链接",
    ["PE_DEBUG_BAG_FRESH"] = "C_TooltipInfo.GetBagItem (即时)",
    ["PE_DEBUG_BAG_CACHED"] = "GetTooltipData (缓存)",
    ["PE_DEBUG_LINK_FRESH"] = "C_TooltipInfo.GetHyperlink (即时)",
    ["PE_DEBUG_LINK_CACHED"] = "GetTooltipDataByHyperlink (缓存)",
    ["SC_LINT_ROW"] = "  [%s] %s(%s) - %s  |cFF888888(%s: %s)|r",
    ["SC_SOURCES_HEADER"] = "%d 个来源, 可见表达式 %d 个:",
    ["SC_SOURCES_ERROR"] = "  |cFFFF5555%s|r - %s |cFFFF5555(Enumerate errored)|r",
    ["SC_SOURCES_ROW"] = "  %s - %s |cFF888888(%d)|r",
    ["SC_SOURCES_ABSENT"] = "|cFFFFAA00未加载, 因此缺少其来源:|r %s",
    ["SC_PRUNE_DONE"] = "已清理 %d 个旧名称:",
    ["SC_PRUNE_DRY"] = "将清理 %d 个旧名称:",
    ["SC_PRUNE_APPLY_HINT"] = "运行 |cFFFFFFFF/1wsc prune apply|r 以删除它们.",
    ["SC_USAGE"] = "用法:",
    ["SC_USAGE_LINT"] = "  |cFFFFFFFF/1wsc lint|r - 列出损坏、过期和没有规则的引用",
    ["SC_USAGE_SOURCES"] = "  |cFFFFFFFF/1wsc sources|r - 列出已注册的存储及各自看到的表达式数量",
    ["SC_USAGE_PRUNE"] = "  |cFFFFFFFF/1wsc prune|r - 显示哪些旧名称已不再被引用",
    ["SC_USAGE_PRUNE_APPLY"] = "  |cFFFFFFFF/1wsc prune apply|r - 实际删除它们",
    ["SC_USAGE_PRUNE_FORCE"] = "  |cFFFFFFFF/1wsc prune apply force|r - 忽略未加载插件的安全检查",
    ["TT_ACHIEVEMENT_ID"] = "  |cFFFFDD00AchievementID|r |cFFFFFFFF%d|r",
    ["DEBUG_PANEL_ERROR"] = "|cffff3333OneWoW 调试面板:|r %s",
    ["PUNCH_DEBUG_NEED_TARGET"] = "将鼠标悬停在宝箱/箱子提示上, 或传入 itemID (例如 /1wpunch 257026)",
    ["PUNCH_DEBUG_HEADER"] = "=== 收集清单调试 ===",
    ["PUNCH_DEBUG_CACHE"] = "cacheItemID=%d name=%q class=%s classID=%s",
    ["PUNCH_DEBUG_NO_ENTRY"] = "此 itemID 没有 CACHE_ENTRIES",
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
    ["PUNCH_DEBUG_EMPTY"] = "(没有缺失 >> 提示显示已全部收集)",
    -- Machine-drafted.
    ["WHATS_NEW_ALL_CHANGES"] = "全部更改",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TITLE"] = "OneWoW R7",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CORE_BODY"] = "这是一次重大更新。每个窗口都已重写，代码已优化，每个插件只需 Core 即可运行，并且每个插件都能在 Retail 和 WoW Forever 上加载。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SEARCH_BODY"] = "搜索可找到物品、NPC、任务、坐骑、宠物、外观和设置。物品结果会显示你是否拥有，以及副本存放在哪里。点击设置结果即可更改。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ICONDESIGN_BODY"] = "为笔记、图钉、背包、邮件以及套件其余部分制作图标。保存设计后可重复使用。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTS_BODY"] = "在当前游玩的角色上，把功能选择应用到所有角色、某个分组，或某一个小号。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_REWRITE_TITLE"] = "重写",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOL_BODY"] = "QoL 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_TITLE"] = "Quest Plates 与微缩地图",
    -- Machine-drafted.
    ["WHATS_NEW_R7_QOLFEAT_BODY"] = "Quest Plates 回来了。点击已收集的微缩地图图标可打开该插件，再点一次即可关闭。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DEVTOOL_BODY"] = "Dev Tools 已重写并优化。它可在 Retail 和 Forever 上加载，并且可以在关闭 OneWoW 时运行。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ALTTRACKER_BODY"] = "AltTracker 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_TITLE"] = "物品、邮件与拍卖",
    -- Machine-drafted.
    ["WHATS_NEW_R7_ATFEAT_BODY"] = "已保存的背包和银行会在 Bags Explorer 中打开。Mail 寄给小号会显示运送中。拍卖扫描会等待完整列表。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_CATALOG_BODY"] = "Catalog 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGS_BODY"] = "Bags 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_BAGSFEAT_BODY"] = "Explorer 可打开已保存小号的背包或银行。个人银行、战团银行和公会银行共用同一个银行窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAIL_BODY"] = "Mail 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_TITLE"] = "货运",
    -- Machine-drafted.
    ["WHATS_NEW_R7_MAILFEAT_BODY"] = "Mail 和 Shopping List 共用同一套快捷货运和高级货运。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SL_BODY"] = "Shopping List 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_TITLE"] = "制作与银行",
    -- Machine-drafted.
    ["WHATS_NEW_R7_SLFEAT_BODY"] = "制作会显示你拥有多少、需要多少，以及还缺多少。个人银行会计入你已拥有的数量。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DD_BODY"] = "Direct Deposit 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_TITLE"] = "金币与物品",
    -- Machine-drafted.
    ["WHATS_NEW_R7_DDFEAT_BODY"] = "金币规则可以存入、取出或两者都做，并带有预览。物品列表分为战团绑定、保留和存入。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRACKERS_BODY"] = "Trackers 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_TITLE"] = "筛选与固定",
    -- Machine-drafted.
    ["WHATS_NEW_R7_TRFEAT_BODY"] = "追踪器可按阵营、专业或日历隐藏分区。可从该行固定、编辑或收藏。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTES_BODY"] = "Notes 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_TITLE"] = "图钉与笔记",
    -- Machine-drafted.
    ["WHATS_NEW_R7_NOTESFEAT_BODY"] = "搜索 OneWay Pins，把图钉列表停靠到区域笔记，并从图钉编辑已固定的笔记。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_001"] = "这是一次重大更新。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_002"] = "每个 OneWoW 窗口都已重写。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_003"] = "每个插件只需 Core 即可运行。你不再需要完整套件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_004"] = "每个插件的代码都已优化。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_005"] = "每个插件都能在 Retail 和 WoW Forever 上加载。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_006"] = "此版本加入了许多新功能。下方说明列出了每一项更改。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_007"] = "插件窗口、列表行和栏使用共用的圆角 OneWoW 面板。私有外观的方形框已去掉。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_008"] = "主界面页面与窗口边缘共用同一边距。总览、设置和分栏页面从同一位置开始。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_009"] = "首页的大纹章就是主题 - 图标中所选的那一枚。更改该选择会更新首页。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_010"] = "首页插件卡片使用功能图片。搜索清除按钮使用窗口清除图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_011"] = "更新内容在左侧列出每个已安装插件。该插件会显示其 R7 说明和此版本的全部更改。更新某一个插件会再次打开更新内容，并停在该插件上。每个插件显示自己的版本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_012"] = "首页显示每个插件自己的版本。插件不再需要彼此匹配，版本不同也不会列在需要注意下。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_013"] = "首页上的每张插件卡片会列出该插件的命令。说明、命令和版本不再叠在一起。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_014"] = "图标文件夹重新整理后，关闭、设置、收藏以及其他窗口图片会再次显示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_015"] = "仍在使用旧金色圆形图片的覆盖层、首页收藏和物品提醒图标，现在改用替换图集。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_016"] = "搜索能找到更多设置，包括小地图按钮收集器上的显示已禁用的插件。输入选项名称即可从结果中更改。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_017"] = "主界面搜索能找到 Catalog 的 NPC、物品、任务、配方、宠物、玩具、坐骑和外观，包括你尚未拥有的。物品结果会显示收集状态，以及副本存放在此角色、小号、银行、邮件或战团银行的哪里。制作物品或配方可以写出谁能制作，例如 Valmark - 裁缝。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_018"] = "主界面搜索和浮动搜索栏先显示结果名称，再显示它是什么、在哪里。结果会分组，列表下方有详情条。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_019"] = "点击搜索结果可阅读其说明。点击该行上的开关、滑条或数值即可更改。Alt-点击仍会打开该页面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_020"] = "搜索能找到显示选项、鼠标提示和覆盖层功能、Bags、Mail、Direct Deposit、Notes、Trackers、Shopping List，以及更多 QoL 设置，其中许多可从结果中更改。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_021"] = "浮动搜索栏默认显示在屏幕顶部中央。拖动即可移动，或右键点击纹章使其变淡或隐藏。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_022"] = "设置结果使用替换后的金色圆形齿轮图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_023"] = "收藏不再单独占一行。在第一个下拉菜单中选择收藏，再在第二个中选择页面。标签模式下，在设置之后打开收藏。把页面拖到那里即可调整顺序。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_024"] = "OneWoW 微缩地图按钮的右键菜单会留在屏幕内，即使靠近角落也一样。表格标题菜单和子菜单也是如此。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_025"] = "显示中的导航方式会在窗口顶部的下拉菜单和标签之间切换。标签会均分每一行的宽度。该选择会被记住。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_026"] = "分区菜单只列出已加载的插件。来自未加载插件的收藏仍会保存，并在该插件加载后重新出现。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_027"] = "右键菜单使用与 OneWoW 其余部分相同的主题弹出窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_028"] = "用于开关某项内容的设置现在使用同一个开 / 关开关。筛选和列表选择仍使用复选框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_029"] = "在管理功能中，可从任意角色使用应用于，为所有角色、某个分组或某一个小号设置默认值。离线更改会在登录时生效。重置单独设置会让角色或分组回到继承的选择。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_030"] = "在角色与小号中，按优先级排列分组并预览角色列表。可选择职业颜色、服务器、等级和公会会阶。公会成员可以出现在 Mail 中，而不会成为你设置的目标。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_031"] = "滑条现在跟随左右拖动，并按自身增量对齐。上下移动鼠标不再让数值跳动。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_032"] = "设置在左侧列出其页面。你选中的页面在右侧打开。Notes、AltTracker、Catalog 和 Trackers 在已安装时会出现在那里。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_033"] = "左侧设置列表窄了四分之一，旁边的页面因此有更多空间。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_034"] = "字体大小现在可以双向调整。按钮、下拉菜单、开关、搜索框、金币数量、标题和列表行会随之变大或变小，搜索标签也会留在框内。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_035"] = "Catalog、Notes、设置和 QoL 列表共用同一种行。图标位于同一位置。物品搜索、Notes 以及其中大多数列表是两行。任务是三行。路径点选项在设置中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_036"] = "团队副本和宏伟宝库的进度行会再次打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_037"] = "面板、卡片、提示和搜索左侧不再有色条。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_038"] = "拖动字体大小时不会重建页面。松开滑条后才会应用新大小，范围从 -10 到 +32。零仍会标在轨道上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_039"] = "在显示中，语言、导航方式和微缩地图按钮叠在主题旁边。字体和货币并排，重置窗口横跨底部。标题和说明在左侧对齐，下拉菜单会显示你的选择，不再另加第二个标签。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_040"] = "数值显示开关在你点击时会移动。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_041"] = "韩语、中文和俄语在语言列表中显示各自的本名。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_042"] = "切换语言后，面板、菜单、按钮和搜索会显示该语言的文字。不含这些文字的字体会回退到包含它们的字体。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_043"] = "柔和投影会跟随窗口、菜单和面板在调整大小时的圆角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_044"] = "显示在主题 - 颜色下有投影开关。关闭后会去掉窗口、菜单、面板和滑条的投影。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_045"] = "下拉菜单使用与后退和前进相同的箭头，只是更小并指向下方。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_046"] = "主界面搜索筛选使用同一箭头，其筛选列表会在共用菜单中打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_047"] = "分组和小号面板会随文字增高，文字也会用满每个面板的宽度。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_048"] = "角色与小号会请你安装或启用 AltTracker。启用也会打开 AltTracker 的数据插件。在它运行之前，分组和角色保持关闭。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_049"] = "角色和分组各自以两列列出。分组会显示分配给它的角色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_050"] = "窗口缩放握把跟随圆角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_051"] = "收藏标签使用与主界面其余部分相同的按钮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_052"] = "Search Shortcuts 会说明该输入什么，其列表和编辑器使用共用面板。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_053"] = "设置页面从同一位置开始。配置文件对设置配置和角色备份使用同样的面板。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_054"] = "管理功能使用同样的面板。每项功能保留其图标、名称、说明和开关。其子插件放在小气泡中，每行三个，列宽均匀。独立插件每行两个。资料片开启时，其卡片有一个箭头可打开主题开关。将鼠标悬停在功能或子插件上会显示它的作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_055"] = "打开管理功能不再卡住游戏。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_056"] = "应用并重载使用当前的重载。立即重载，以及重新加载UI 按键，都会重载界面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_057"] = "主界面搜索框、微缩地图菜单、状态卡片和提示使用共用面板。界面测试面板可以显示一条提示和一条副本提示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_058"] = "当字体大小为 +4 或更高时，弹出窗口显示 1W 而不是 OneWoW。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_059"] = "确认对话框把标题放在标题栏中，删除使用危险按钮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_060"] = "弹出窗口可以拖动标题栏来移动。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_061"] = "滚动条位于面板旁边，而不是贴在窗口边缘。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_062"] = "窗口标题栏左侧显示 OneWoW 图标和名称，中间显示页面名称，右侧显示关闭。窄窗口会把名称缩短为 1W。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_063"] = "标题栏纹章稍大一些。细标题栏仍使用较小的纹章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_064"] = "这些标题栏上的关闭使用 X。黑色 OneWoW 图标使用纹章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_065"] = "主题 - 图标是一个下拉菜单：中立、部落 1 和 2、联盟 1 和 2、银色 1 和 2、黑色 1 和 2，以及节日。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_066"] = "节日可让你选择美服、欧服或亚服假日，打开或关闭游戏日历，并从同一下拉列表中选择备用纹章。冬幕节可以显示到整个十二月，12月25日改用圣诞。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_067"] = "搜索筛选按钮使用筛选图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_068"] = "你打开的收藏使用实心星，颜色为主题强调色。关闭的收藏使用空心星，并保持暗淡。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_069"] = "标题栏位于窗口顶部，主窗口和对话框都是如此。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_070"] = "显示滚动条时，页面保持相同宽度。滚动条位于右边缘，页面更靠近窗口底部。长列表也一样。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_071"] = "设置面板现在两侧留出相等空间，包括 Direct Deposit 的三个标签。Catalog 和 Trackers 设置会随窗口调整大小而适配。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_072"] = "滚动条底部在还有内容可看时，会有一个小的向下箭头弹跳。隐藏滚动条后它仍停在同一位置，到达底部后消失。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_073"] = "主界面搜索位于主窗口标题栏中，在后退和前进的左侧。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_074"] = "后退和前进使用新箭头。它们像关闭一样跟随主题，无法使用的按钮保持暗淡。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_075"] = "细标题栏会把后退、前进以及固定笔记的折叠按钮与关闭一起缩小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_076"] = "在细模式下，标题栏背景现在跟随窗口的圆角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_077"] = "把标题栏设为无，并用纹章旁的菜单使用被隐藏的按钮。右键点击纹章可更改标题栏或关闭窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_078"] = "搜索结果会在你输入的那条搜索栏上打开。浮动栏带着自己的列表，主界面栏也带着自己的列表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_079"] = "点击搜索栏以外的地方会清空它。关闭主界面也会清空主界面搜索。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_080"] = "收藏品的搜索结果在右侧显示已收集或未收集。小号已知的配方显示小号已收集。头衔显示已知或未知。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_081"] = "搜索结果下方一行先写它是什么，再写它从哪里来。来自商栈的坐骑会显示坐骑 - 商栈。住宅装饰也一样。额外的来源行仍留在悬停提示中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_082"] = "搜索帮助使用问号图标。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_083"] = "加入收藏会保存整个设计，包括图层、颜色和效果。为它命名并按回车。之后可在收藏列表的设计预设下再次找到它。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_084"] = "图片说明请选择自定义。即使已经添加图片，问号仍会打开指南。将鼠标悬停在颜色选项上可查看它的作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_085"] = "Icon Designer 会打开当前设计。如果你尚未选择，打开选择器并点击确定不再添加图标。使用默认值会恢复原始图案，或选择无图标，让列表一开始没有图标。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_086"] = "可以自定义笔记、地图标记、叠加层和搜索快捷方式的图标。图标设计器保留在这些玩家自建列表，以及背包标签、追踪器、购物清单、邮件运送和银行分页上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_087"] = "导航方式、收藏、首页插件卡片和通知使用各自的标准图标。显示中的导航方式现在只在标签和下拉菜单之间切换。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_088"] = "可分别对背景、边框和图标设置圆角、动画和颜色。可为每一层选择自定义颜色，或使用主题 1 或主题 2 跟随你的主题。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_089"] = "选择关联到预设后，更改预设会更新每个已关联的图标。选择使用副本可让此图标保持独立。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_090"] = "打开特殊选项可更改图钉大小，或移动物品上的覆盖层。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_091"] = "可在 Icon Designer 中编辑覆盖层图标、装备升级指示和光标标记。在你更改之前，现有图案会保持原样。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_092"] = "在设置中选择一枚 OneWoW 纹章。在支持的暴雪窗口中，包括宏，可用 Icon Designer 搜索并筛选游戏图标。暴雪只保存单个图标，不保存分层设计。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_093"] = "图案列表包含整理后的图标文件夹，例如字母、数字和纹章。纹章会显示每一枚纹章，包括美服、欧服、亚服、WoW 节日以及其他纹章图片。Bags 与物品、地图标记、任务图标以及其他对应列表会同时显示原始图片和新文件夹图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_094"] = "全部会显示每一张图片，包括游戏图标。分类菜单以全部、最近使用、自定义和 OneWoW 开头，然后按名称顺序列出其余列表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_095"] = "使用旧图标文件夹的已保存设计会保留其图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_096"] = "仍指向旧 Media-root 金色圆形图片的已保存设计，现在会加载替换图集。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_097"] = "搜索旁的问号会打开关键词帮助，并带有通常的标题栏和关闭按钮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_098"] = "用 OneWoW 颜色选择器预览颜色。可使用色轮、输入 RGB 或十六进制值，或选择主题颜色。给颜色加星后，可与最近选择一起再次使用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_099"] = "弹出窗口使用强调色描边。可在设置、颜色主题下关闭。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_100"] = "可在 OneWoW 各处拖动浮动窗口的标题栏，包括更新内容。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_101"] = "Pawn 提示，以及 Auctionator 和 TSM 通知，使用与 OneWoW 其余部分相同的确认对话框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_102"] = "更新内容和版本提示用普通关闭按钮关闭。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_103"] = "复制对话框会用你的语言说明如何复制。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_104"] = "搜索结果在共用面板中打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_105"] = "提示使用共用面板。提示锚点已翻译。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_106"] = "点击缩放握把不再让窗口跳动。拖动时左上角保持不动。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_107"] = "拖动 Mail、Direct Deposit 或 Shopping List 的右下角即可调整大小。每个窗口会记住自己的大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_108"] = "主界面、Shopping List、Direct Deposit、Bags 和银行窗口只会在即将超出屏幕时缩小。有空间后会回到你偏好的大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_109"] = "插件列表图标显示金色 OneWoW 纹章。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CORE_110"] = "主界面里已关闭功能的占位图使用大型中立纹章。",
    ["WHATS_NEW_C_CORE_111"] = "在主页和管理功能中，点击未安装的插件可复制其 CurseForge 链接。点击已安装但关闭的插件可将其启用。",
    ["WHATS_NEW_C_CORE_112"] = "获取插件窗口会显示图标、说明、状态和可复制链接。",
    ["WHATS_NEW_C_CORE_113"] = "启用一个必须重新加载UI后才能载入的功能时，现在会提示重新加载UI，并提供重新加载UI按钮。",
    ["WHATS_NEW_C_CORE_114"] = "其他插件的图标不再变成粉色。缺失的 OneWoW 媒体在你于调试面板打开粉色标记之前不会被标出。",
    ["WHATS_NEW_C_CORE_115"] = "图标设计器保留在笔记、标记、追踪器、背包标签、购物清单、叠加层、光标标记、搜索快捷方式、邮件运送和银行分页上。目录、AltTracker、Direct Deposit 和大多数 QoL 方块上多余的按钮已去掉。",

    ["WHATS_NEW_H_GETADDON_TITLE"] = "从主页获取插件",
    ["WHATS_NEW_H_GETADDON_BODY"] = "如果只安装了 OneWoW，主页仍会列出其他插件。点击未安装的插件可复制其 CurseForge 链接。点击已安装但关闭的插件可将其启用。管理功能也一样。",
    ["WHATS_NEW_H_ICONTRIM_TITLE"] = "更少的图标设计器按钮",

    ["WHATS_NEW_H_ICONTRIM_BODY"] = "图标设计器保留在你自建的笔记、清单、标记、叠加层和快捷方式上。目录、AltTracker、Direct Deposit 和大多数 QoL 方块保持原来的图标。",

    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_001"] = "QoL 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_002"] = "QoL 功能在左侧把模块排得更紧。每个气泡保留名称和说明，间距与其他 QoL 列表相同。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_003"] = "宝石助手、微缩地图按钮收集提示和副本统计使用标准标题栏和关闭按钮。暂离画面使用同一标题，并保留通常的退出控件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_004"] = "在微缩地图菜单中打开 QoL，以及收集器的 QoL 图标，都会前往 QoL 功能。传送门图标会直接前往传送门。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_005"] = "在小地图按钮收集器中点击增强图标，可打开其页面或窗口。再点一次即可关闭。OneWoW 图标前往首页，红色 Dev Tools 图标前往错误。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_006"] = "Quest Plates 回到功能、战斗下。仍计入你已接任务的怪物会在姓名板上显示任务图标，并带有百分比或击杀数量。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_007"] = "同伴小宠、宝石助手和史诗钥石会在 Retail 上加载。同伴小宠、等级消耗品、钓鱼工具、法术等级和路线指引会在 Forever 上加载。它们原本存在，但不在加载列表中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_008"] = "关闭物品类型后，即使收藏开启，鼠标提示中的物品类型也会隐藏。收集状态仍会显示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_009"] = "地下城和团队副本的还原按钮显示地下城和团队副本图标。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_010"] = "功能详情不再查找从未附带的预览图。",
    -- Machine-drafted.
    ["WHATS_NEW_C_QOL_011"] = "传送门标签在绘制传送门图标时不再报错。",
    ["WHATS_NEW_H_QOL_QUEST_TITLE"] = "任务工具",
    ["WHATS_NEW_H_QOL_QUEST_BODY"] = "任务工具可以跳过日常、周常、低等级和需要付费的任务，从对话窗口接取任务，并且只追踪当前区域。右键点击已追踪任务即可固定。",
    ["WHATS_NEW_H_QOL_MINIMAP_TITLE"] = "小地图工具",
    ["WHATS_NEW_H_QOL_MINIMAP_BODY"] = "小地图工具可以随朝向旋转、显示子区域，并在悬停前隐藏追踪、邮件和日历。收集器提供可选的扇形布局。",
    ["WHATS_NEW_H_QOL_VENDOR_TITLE"] = "商人购买与复制文本",
    ["WHATS_NEW_H_QOL_VENDOR_BODY"] = "Shift-点击商人物品可购买一组或你能携带的最大数量。复制文本可以复制聊天窗口、复制网站和 Discord 地址，并在聊天物品链接上显示物品等级。",
    ["WHATS_NEW_C_QOL_012"] = "任务工具可以跳过日常、周常、低等级以及需要金币或货币的任务，从对话窗口接取任务，关闭游戏已经给予的任务，并且只追踪当前区域的任务。右键点击已追踪任务即可固定。",
    ["WHATS_NEW_C_QOL_013"] = "Fast Loot finishes a corpse by spacing the slot clicks, and can confirm bind-on-pickup loot while you are solo.",
    ["WHATS_NEW_C_QOL_014"] = "Auto Repair can try your gold or the guild bank when the first purse cannot pay.",
    ["WHATS_NEW_C_QOL_015"] = "Copy Text can copy a chat window, turn website and Discord addresses into copy links, and show item level on chat item links.",
    ["WHATS_NEW_C_QOL_016"] = "Fast Forward can hide or mute the talking head on Retail.",
    ["WHATS_NEW_C_QOL_017"] = "Map (Mini) Tools can rotate with facing, show the subzone, hide tracking mail and calendar until hover, show difficulty as text, show framerate and latency, add a Great Vault button, open the micro menu from a click, and hide the minimap while mounted or in housing.",
    ["WHATS_NEW_C_QOL_018"] = "小地图按钮收集器提供可选的扇形布局。",
    ["WHATS_NEW_C_QOL_019"] = "Vendor Panel can Shift-click a merchant item to buy a stack or the max you can carry. Forever can refill equipped ammunition.",
    ["WHATS_NEW_C_QOL_020"] = "技术 ID 可以显示在一行可换行的文字上。",
    ["WHATS_NEW_C_QOL_021"] = "Forever Map (World) Tools can show travel pins and zone levels.",
    ["WHATS_NEW_C_QOL_022"] = "Auto Mount on Forever can show flight-path ETA.",
    ["WHATS_NEW_C_QOL_023"] = "将鼠标悬停在法术、物品或其他 ID 来源上时，技术 ID 提示不再报错。",
    ["WHATS_NEW_C_QOL_024"] = "小地图工具：随面向旋转会注明圆形地图看起来更好。调试图标在隐藏后仍保留位置，可稍放到地图外，摆放时隐藏区域名和时钟，重置按钮位置可还原。",
    ["WHATS_NEW_C_QOL_025"] = "图标设计器保留在光标中心标记、叠加层和宏图标选择上。收集器方块、地图工具、背包条、任务条、传送门和其他光标部件保持原来的图案。",

    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_001"] = "Dev Tools 已重写并优化。它可在 Retail 和 Forever 上加载，并且可以在关闭 OneWoW 时运行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_002"] = "界面测试列出 Core 页面、弹出窗口和确认框。可用 /1wdt test 或界面测试标签打开。确认预览只会关闭。欢迎是真正的窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_003"] = "该窗口使用与 OneWoW 主窗口相同的标题栏。标签位于该栏下方，缩放握把跟随圆角。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_004"] = "DevTool 标签使用与主界面收藏页面相同的按文字宽度按钮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_005"] = "事件标签、事件选择器和导入窗口使用共用面板、按钮和滚动条。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_006"] = "错误、监视器、全局变量、材质和字体使用共用面板、按钮和滚动条。其列表和标签跟随字体大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_007"] = "错误标签在选项、错误列表、详情和分析之间保持均匀间距。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_008"] = "监视器的开始在运行期间保持点亮，停止会结束它。列表显示插件图标，包含已关闭的插件，鼠标提示会列出该插件的作用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_009"] = "插件名称在数字之前结束。内存图从低值缩放到高值。只显示已启用默认开启，会隐藏已关闭的插件。CPU 分析会用共用确认来询问。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_010"] = "监视此插件会在共用窗口中打开，并带有实时内存图。监视器标签为整个会话显示同类图。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_011"] = "该窗口把内存、占比以及自打开以来的变化放在一个气泡中。实时和内存图在下一个气泡。当前 CPU、平均和峰值有自己的气泡和图。峰值分数在其他数字下方有一张图。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_012"] = "框架检查器使用共用面板和按钮。层级和框架详情跟随字体大小和语言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_013"] = "界面测试在 Core 旁新增 DevTool 标签。每个按钮会打开对应的 DevTool 页面，或该页面所用的窗口，方便你检查真实布局。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_014"] = "界面测试标签会在标签本身上列出这些分区。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_015"] = "DevTool 可在关闭 OneWoW 时运行。它保留一份共用窗口的副本，refresh_bundled_gui.py 会在发布前更新该副本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_016"] = "关闭 OneWoW 时，DevTool 在启用后加载，并把自己的按钮放到微缩地图上。可用 /1wdt 打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DEV_017"] = "关闭 OneWoW 时，微缩地图按钮使用中立纹章。",
    ["WHATS_NEW_C_DEV_018"] = "设置可以打开 OneWoW 调试面板，也可以在登录时打开，无需修改核心标记。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_001"] = "AltTracker 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_002"] = "在财务中，收入、支出、利润和钱包使用与下方卡片相同的圆角面板和投影。显示中的投影仍会关闭这些投影。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_003"] = "点击财务列表行上的任意位置即可展开或折叠其详情。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_004"] = "银行标签已去掉。可从 Bags Explorer 打开已保存的背包、银行、战团或公会库存，或在物品中点击某个位置。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_005"] = "物品会带着搜索栏、筛选和完整物品列表打开。你不必先调整窗口大小。该标签不再在物品列表外再套一层滚动条。拍卖价格加载期间，搜索和排序会复用该列表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_006"] = "拍卖会带着搜索栏、筛选和拍卖列表打开。你不必先调整窗口大小。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_007"] = "当你给已追踪的小号寄邮件时，发送成功后即可看到发件人和内容标为运送中，即使你还没有登录该小号。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_008"] = "在专业中展开角色时，会在一小块区域列出技能、装备和配方。每一行只与文字一样高，标签保持你的语言。配方列表尚未加载时，该专业会显示已保存的配方数量，顶部的配方总数也一样，而不会以 /0 结束。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_009"] = "进度和锁定上展开的行会给这些文字上色，而不是在文字后打印颜色名称。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_010"] = "角色列表会先给每一列留出完整文字的空间，再分配多余宽度。在装备中，力量和其他属性会随窗口变宽，直到数字能放下。窗口足够宽后，每一列都会留在该行上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_011"] = "在装备中展开角色时，会在每件装备上方写出对应栏位。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_012"] = "编辑金币数量时，使用与显示 - 货币相同的硬币图标或字母、分组和数字颜色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_013"] = "拍卖行价格面板使用与 OneWoW 其余部分相同的窗口、字体和颜色，文字跟随你的语言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_014"] = "打开拍卖行时，价格标签会再次显示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_015"] = "扫描拍卖行会开始扫描，并在仍处于冷却时告诉你。面板分为扫描、自动扫描和价格来源。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_016"] = "过早结束的扫描所保存的拍卖行价格已清除，包括全部显示同一金币价格的物品。请在拍卖行再次扫描。拍卖行发出列表后就会开始读取。价格面板会显示此服务器、上次扫描完成时间、读取了多少拍卖、保存了多少价格，以及何时可以再次扫描。点击下次扫描即可开始一次。5 分钟后可以再次扫描。15 分钟内会先警告你，因为拍卖行可能不会发出新列表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_017"] = "拍卖行价格数据是拍卖行面板和鼠标提示价值设置中的下拉菜单。它列出 OneWoW、Auctionator 和 TradeSkillMaster，每一行会显示该来源是否已安装。未安装的来源仍留在列表中，但不能选择。将鼠标悬停即可查看原因。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_018"] = "字体较大时，拍卖行价格面板会滚动。扫描拍卖行的宽度与其标签相同。上次扫描、下次扫描、拍卖和价格使用普通文字颜色，下次扫描会显示鼠标标记，因为点击它会开始扫描。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_019"] = "修理、邮件、商人以及其他已追踪来源的金币条目跟随你的语言，包括已经保存的条目。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_020"] = "AltTracker 以及暂离和 Esc 卡片现在会统计收件箱中仍未收取的已读邮件，跳过过期邮件，并在你收取全部内容后显示。Mail 详情会换行，并列出每一封已加载的邮件，而不只是前 20 封。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_021"] = "动作条保存和恢复消息跟随你的语言。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_022"] = "AltTracker 设置可以把你正在游玩的角色保持在角色列表顶部。固定当前角色默认开启，排在收藏之后。关闭后只按你选择的列排序。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_023"] = "这些设置以两列列出每个已保存的数据库。",
    -- Machine-drafted.
    ["WHATS_NEW_C_AT_024"] = "拍卖时间警告、经验关闭标记和地下城备用图标会再次显示。",
    ["WHATS_NEW_C_AT_025"] = "AltTracker 不再从角色名、职业行、货币、专业、专注或拍卖扫描冷却打开图标设计器。这些行保持游戏图标。",

    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_001"] = "Catalog 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_002"] = "Catalog 窗口、列表和设置使用共用的 OneWoW 布局。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_003"] = "Catalog 搜索会在 Catalog 窗口中查找条目。主界面搜索也会找到 Catalog 物品、NPC、任务、配方和收藏品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_004"] = "Catalog 列表使用共用行。物品搜索和大多数列表是两行。任务是三行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_005"] = "Catalog 卡片、列表和图鉴条目可以使用 Icon Designer 图案。",
    -- Machine-drafted.
    ["WHATS_NEW_C_CAT_006"] = "任务行用最强状态作为图标：战团已完成、此角色已完成、此角色进行中、已追踪小号已完成、已追踪小号进行中，或尚未开始。红色标记表示还有其他状态也适用。将鼠标悬停在图标上可查看是哪些。收藏星位于右侧中间。",
    ["WHATS_NEW_C_CAT_007"] = "目录设置不再为收藏、收集标签或任务状态图标提供图标设计器。这些标记保持原来的图案。",

    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_001"] = "Bags 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_002"] = "战团银行存储现在会读取每一个战团标签。请打开一次战团银行，以便 Explorer 显示每个标签上的物品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_003"] = "Explorer 的背包视图和标签视图会把每个栏位留在其背包或标签分区内，并显示每一个已存储的战团标签以及材料包。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_004"] = "Bags Explorer 和 Bank Explorer 使用同一列表。战团银行和公会银行留在顶部，然后是当前角色，再然后是小号。打开一个角色可选择背包、银行或该角色的公会银行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_005"] = "在 Explorer 中关闭品质边框会立即去掉边框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_006"] = "Explorer 空栏位使用与银行栏位相同的深色填充。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_007"] = "Explorer 按钮显示切换到 Explorer，或在 Explorer 打开时显示切换到 Bags / 切换到 Bank。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_008"] = "分类垂直间距也会改变紧凑分类视图中的间距。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_009"] = "物品覆层、品质边框和显示空格都有 Explorer 开关。不可用、垃圾暗化、垃圾覆层以及其他全部选项也会刷新 Explorer。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_010"] = "适用于每个窗口的设置会在开关上方显示全部。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_011"] = "搜索历史最多可保留 50 次搜索。默认仍为 10。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_012"] = "Bags、银行和 Explorer 使用与套件其余部分相同的圆角 OneWoW 面板。分类组、搜索以及背包栏和银行栏不再绘制方形框。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_013"] = "窗口栏设置在 Bags 和银行旁边有 Explorer 开关，用于搜索栏、标题栏和资料片筛选。显示 Explorer 列表会隐藏左侧的角色列表。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_014"] = "背包、银行和 Explorer 的窗口栏开关都会以同样方式刷新已打开的窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_015"] = "背包和银行栏位使用更深的填充和更粗的边缘。Explorer 不再用新物品高亮点亮每个栏位。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_016"] = "Explorer 栏位不再使用暴雪的蓝色背包栏位框。空栏位与 Bags 其余部分使用相同的深色 OneWoW 栏位。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_017"] = "Explorer 显示与实时背包和银行相同的覆层、品质边框、垃圾暗化和不可用着色。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_018"] = "Bags 设置为 Bags 和银行开关各自留出一行空间，标签和开关不再重叠。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_019"] = "在银行中移动物品会像背包一样更新银行窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_020"] = "点击银行标签后再切换到分类或列表，不再把其他标签分区留在屏幕上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_021"] = "Explorer 物品会留在 Bags 或银行窗口内。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_022"] = "显示设置分为物品显示和分类位置。标签在左侧对齐。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_023"] = "公会银行会再次显示视图菜单、搜索、分类按钮、标签图标、金币和存入控件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_024"] = "Bags 设置把共用选项归在一起。覆层和品质边框各自有 Bags 开关和银行开关。关闭覆层后，品质边框仍会保留。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_025"] = "银行、战团银行和公会银行以标签视图打开，物品留在各自栏位，你可以留出空位。列表视图仍会排序。紧凑分类间距适用于背包和银行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_026"] = "自动关闭会在你离开商人、银行或公会银行时关闭背包和银行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_027"] = "下拉列表会打开到足够宽，以显示完整物品名称，包括资料片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_028"] = "Bags 和银行共用同一套库存显示。个人银行、战团银行和公会银行在同一个银行窗口中打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_029"] = "Explorer 会以只读方式打开已保存角色的背包，或已保存的个人银行、战团银行或公会银行。在侧边列表中选择角色或公会。/1wbags explore 也可以打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_030"] = "Bags 设置以使用方式开头。完全替换会保留 OneWoW 背包和银行。仅 Explorer 把实时背包留给暴雪或其他插件，背包按键、微缩地图按钮和 /1wbags 会打开 Explorer。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_031"] = "显示、窗口栏、分类和覆层归在一起。银行标签视图标为标签。公会银行有分类视图。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_032"] = "隐藏标题栏时，可从 Bags、银行和公会银行中纹章旁的菜单打开设置、Shopping List 和 Direct Deposit。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_033"] = "背包、银行、公会银行以及公会银行记录跟随标题栏。细、标准和无会把那块空间还给物品。拖动标题栏即可移动窗口。",
    -- Machine-drafted.
    ["WHATS_NEW_C_BAGS_034"] = "分类、设置、整理、购物清单、直接存入、保存搜索以及存入匹配物品使用新图标。",
    ["WHATS_NEW_C_BAGS_035"] = "自定义分类管理器中的来源标记保持原来的圆点。分组图标仍在分类管理器中更改。在背包界面右键分组标题不再打开图标设计器。银行分页图标仍使用单图标选择。",

    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_001"] = "Mail 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_002"] = "Mail 和 Shopping List 显示同一套货运。可在任一窗口创建或编辑任何货运。删除会警告你它会从两边移除该货运，但不会移除刷取物品，也不会召回邮件。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_003"] = "选择快捷货运（箱子）可向已追踪的小号寄出多件物品。放入物品或输入其 ID，并设置每件数量。直至完成会继续未完成的寄送。直至手动停止会在每次打开邮箱时重复。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_004"] = "新建的快捷货运会在发件人邮箱等待活动 >> 处理。关闭发送前检查即可自动发送。现有刷取订单仍会自动发送。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_005"] = "选择高级货运（信封）可用于分组、金币、日程，以及搜索规则或指定物品列表。高级设置会转换快捷货运，而不会丢失其发件人或进度。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_006"] = "邮箱会缩小，以便每个标签和按钮都留在屏幕上，包括手持设备和较大的界面缩放。你仍可以拖动它。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_007"] = "窗口变窄时，收件箱按钮会换行。拍卖邮件和其他分类请使用按类别收取。勾选一封信即可看到收取所选邮件、退信和删除。收取期间会出现取消。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_008"] = "从关闭旁的齿轮打开 Mail 设置；如果隐藏了标题栏，齿轮会在标签旁。可在那里设置自动收取金币和物品，或切换到魔兽邮箱。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_009"] = "在收件人旁打开安全模式，可在发送前确认不熟悉的收件人。取消会保留你的草稿。安全模式默认关闭。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_010"] = "Mail 会阻止你给自己寄信。当 WoW 拒绝一次发送时，活动会写出原因，而不是报告超时。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_011"] = "收件箱收取栏把全部、金币、物品和按类别收取归在一起，按到期排序在右侧。空收件箱会显示一条消息和淡化的行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_012"] = "撰写给你更多书写空间。附件使用与 Bags 相同的栏位，发送按钮会显示邮资。",
    -- Machine-drafted.
    ["WHATS_NEW_C_MAIL_013"] = "将鼠标悬停在货运上不再导致错误。",
    ["WHATS_NEW_C_MAIL_014"] = "邮件设置不再为地址来源或活动标记打开图标设计器。运送图标保留。角色图标只保留角色名称。",

    -- Machine-drafted.
    ["WHATS_NEW_C_SL_001"] = "Shopping List 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_002"] = "从关闭旁的齿轮打开设置。如果隐藏标题栏，齿轮会移到标签旁。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_003"] = "从设置返回会把你的物品重新带回视野。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_004"] = "收藏、数量和列表控件在右侧对齐。购物和刷取使用与其他 OneWoW 列表相同的选中高亮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_005"] = "侧栏中的制作订单会显示制作图标，后面跟着你正在制作的物品。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_006"] = "制作会在材料旁显示配方，包括你拥有多少、需要多少，以及还缺多少。已知配方排在前面。窄窗口中各列会上下排列。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_007"] = "即使关闭搜索其他角色，个人银行现在也会与背包和战团银行一起计入。打开后会包含其他角色的背包和银行，以及所有已追踪的公会银行。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_008"] = "更柔和的弯曲边缘会显示每个清单、制作订单或物品你拥有多少。点击购物物品可查看你在哪里有副本。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_009"] = "购物物品名称在左侧对齐，并保持在一行。打开清单后数量会立刻出现，位于较长名称下方。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_010"] = "刷取会在两列上方显示说明，并按来源分组物品。选择物品可查看地点和来源。创建货运会为快捷货运填入物品和数量。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_011"] = "数量和操作留在相同的列中。没有配方时，制作图标会变暗。星星和垃圾桶与 Notes 一致。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_012"] = "将鼠标悬停在购物或刷取物品上，可在其鼠标提示下方看到快捷方式。刷取会说明来自 OneWoW 各处的物品如何按来源分组。",
    -- Machine-drafted.
    ["WHATS_NEW_C_SL_013"] = "右键点击清单并选择清单图标即可更改。选择无图标即可移除。",
    ["WHATS_NEW_C_SL_014"] = "购物清单保留清单图标。提醒图标和完成图标已去掉。采集分组仍有分组图标。",

    -- Machine-drafted.
    ["WHATS_NEW_C_DD_001"] = "Direct Deposit 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_002"] = "在金币中，选择账号规则或角色覆盖，设置要保留的金额，并选择存入、取出或两者。预览会显示在银行会发生什么，如果两者都未选择会警告你。",
    -- Machine-drafted.
    ["WHATS_NEW_C_DD_003"] = "物品会分开战团绑定物品和材料、要保留的物品，以及存入列表。立即存入物品只会移动列表中的物品。",
    ["WHATS_NEW_C_DD_004"] = "Direct Deposit 不再在金币、战团、保留或物品列表行提供图标设计器。存放消息使用标准对勾，物品行保持物品图标。",

    -- Machine-drafted.
    ["WHATS_NEW_C_TR_001"] = "Trackers 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_002"] = "可从追踪器所在行编辑、固定、删除或收藏。也可以从详情工具栏固定它。选择编辑可更改其图标。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_003"] = "每个追踪器有分开的行，分别显示标题、分类详情和进度。删除追踪器会要求确认。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_004"] = "在新建中，模板显示全彩图标，并会增高以放下说明。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_005"] = "将鼠标悬停在已固定的追踪器上，可调整不透明度、锁定移动或缩放，或隐藏滚动条。每个追踪器默认在需要时显示滚动条。隐藏滚动条后，鼠标滚轮仍然可用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_006"] = "已固定的追踪器与其他固定窗口有相同的最小化按钮和 X。双击或 Shift-点击标题栏可最小化或还原。最小化后只显示标题栏。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_007"] = "打开已固定的追踪器时，它会来到最前。点击固定窗口可把它带到主界面前面。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_008"] = "追踪器上的编辑现在包含阵营、专业和日历活动。这些会在已固定的追踪器上隐藏不匹配的分区。设为联盟或部落的分区会在标题上显示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_TR_009"] = "如果已固定追踪器上没有任何内容适用于此角色，图钉会说明这一点，而不是保持空白。",
    ["WHATS_NEW_C_TR_010"] = "创建自定义列表不再要求选择图标。之后可在编辑列表中设置列表图标。",

    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_001"] = "Notes 已重写并优化。它只需 Core 即可运行，适用于 Retail 和 Forever。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_002"] = "Notes、玩家、NPC、区域、OneWay Pins、物品和收藏品不再滚动整个页面。列表在条目超出可显示数量时仍会滚动。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_003"] = "全部七个 Notes 标签会对齐控制面板、搜索框、列表和状态栏。按钮需要更多空间时，打开添加即可找到它们。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_004"] = "编辑器面板使用你的主题。图钉颜色仍会显示在列表条目和浮动笔记上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_005"] = "在 OneWay Pins 列表上方搜索可筛选图钉和包。如果只有包内的图钉匹配，打开该包会显示这些图钉。显示已停用的包位于控制面板上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_006"] = "OneWay Pins 标签上的设置会再次打开。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_007"] = "区域固定窗口留在区域控制面板上。将鼠标悬停可看到它会显示或隐藏每一个浮动区域窗口。同一开关仍在 Notes 设置中。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_008"] = "取消固定子区域笔记后，其父区域笔记和 OneWay Pins 列表仍留在屏幕上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_009"] = "在已固定的笔记或区域笔记上点击编辑即可编辑，或在图钉列表上点击以打开 OneWay Pins。如果标题栏已隐藏，可从纹章旁的菜单选择编辑。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_010"] = "将鼠标悬停在已固定的笔记或区域笔记上，可看到它自己的不透明度滑条、锁定移动、锁定缩放和隐藏滚动条。笔记文字和待办列表默认隐藏滚动条。你仍可用鼠标滚轮滚动两者。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_011"] = "OneWay Pins 列表有相同的悬停控件，颜色为 Pins 对话框颜色。它保留自己的设置，没有区域笔记也能使用。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_012"] = "停靠到区域 Notes 默认开启时，拖动笔记会让列表切到空间更多的一侧。拖动列表本身可取消停靠，并保存单独的位置。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_013"] = "双击或 Shift-点击 OneWay Pins 标题栏可最小化或还原列表。最小化或还原任一窗口时，它仍停靠在同一条区域笔记上。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_014"] = "列表上的显示区域 Notes 现在使用与设置中区域固定窗口相同的开关。它会显示或隐藏所有区域窗口，而不会改变你固定了哪些笔记。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_015"] = "列表图标会以笔记或职业颜色发光，或在可用时匹配物品品质。发光现在适配收藏品中较小的套装成员。NPC 和区域的旗帜、罗盘、图钉、提醒和星星图标会再次显示。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_016"] = "笔记旗帜和罗盘图标使用替换后的金色圆形图片。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_017"] = "已固定笔记的折叠和向外打开按钮与关闭一致：大小相同，并跟随主题，不再保持明亮。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_018"] = "已固定的笔记、区域笔记、OneWay Pins 列表和已固定的追踪器共用同一个最小化按钮、X 和双击。最小化后，每个窗口只显示标题栏。",
    -- Machine-drafted.
    ["WHATS_NEW_C_NOTES_019"] = "笔记上的删除使用垃圾桶图片。固定使用图钉图片，笔记属性使用设置图片，提醒使用提醒图片。NPC 上的创建路径点使用路径图片。待办上的重置、添加和删除使用这些图片。管理分类使用管理图片，帮助使用帮助图片，排序使用排序图片。",
    ["WHATS_NEW_C_NOTES_020"] = "OneWay Pins 现在只列出至暗之夜包。经典旧世到地心之战，以及其他，不再包含。如果还需要那些钉，请导入包字符串。你自己保存的钉不会变。",
    ["WHATS_NEW_C_NOTES_021"] = "玩家、NPC、区域和物品的警报图标保持标准警报图案。图标设计器保留在笔记、玩家、NPC、区域、它们的分类、清单和标记上。",
    ["WHATS_NEW_C_NOTES_022"] = "清单行和分类行用设计器图案打开图标设计器。选好图标后，该行仍显示你选的图标。",
    ["WHATS_NEW_C_NOTES_023"] = "物品和收藏品保持物品或收藏品图标。添加物品和物品属性显示该图标，并且不打开图标设计器。",

})
