OneWoW 套件面向玩家的聊天命令。只有该插件 **已安装且已启用** 时命令才有效（见 [管理功能](Getting-Started)）。

首页的 **插件卡片** 会显示各功能的主 `/1w…` 命令。首页的 **命令选项** 列出 Direct Deposit 和 Shopping List 的子命令。

调试和仅开发者使用的命令不写在这里。

## 枢纽（OneWoW）

| 命令 | 作用 |
|---------|----------------|
| `/1w` | 开关 OneWoW 枢纽 |

随时可从 **设置 → 管理功能**（首页标签上的链接）重新打开功能选择器。

## 功能模块

| 功能 | 命令 | 作用 |
|---------|---------|----------------|
| [Bags](Bags) | `/1wbags` | 开关 Bags 界面 |
| [Notes](Notes) | `/1wn` | 在枢纽中打开 Notes |
| [AltTracker](AltTracker) | `/1wat` | 在枢纽中打开 AltTracker |
| [AltTracker](AltTracker) | `/1wat status` | 显示当前赛季，以及进度正在追踪的列表 |
| [Catalog](Catalog) | `/1wcat` | 在枢纽中打开 Catalog |
| [Trackers](Trackers) | `/1wt` | 在枢纽中打开 Trackers |
| [QoL](QoL) | `/1wqol` | 在枢纽中打开 QoL |
| [Shopping List](Shopping-List) | `/1wsl` | 开关购物清单窗口 |
| [Mail](Mail) | `/1wmail` | 开关 Mail 界面 |
| [Direct Deposit](Direct-Deposit) | `/1wdd` | 开关 Direct Deposit 窗口 |
| Direct Deposit | `/1wdd deposit` | 开始一次手动存入 |
| Direct Deposit | `/1wdd pause` 或 `stop` | 停止进行中的存入 |

## 实用工具

| 功能 | 命令 | 作用 |
|---------|---------|----------------|
| [DevTools](DevTool) | `/1wdt` | 开关 DevTools 窗口 |
| [DevTools](DevTool) | `/1wdt devmode` | 开关浮动错误列表 |

### Shopping List 额外参数

| 参数 | 效果 |
|------|--------|
| *（无）* | 开关窗口 |
| `show` / `hide` | 显示或隐藏 |
| `help` | 打印帮助 |
| `add <itemID>` | 把该物品加入当前清单（数量 1） |

## QoL 模块快捷命令

这些需要已加载 **QoL**。有些只有在该模块启用时才存在。

| 命令 | 模块 | 作用 |
|---------|--------|----------------|
| `/bagbar` `/owbb` | 背包栏 | 开关背包栏模块 |
| `/copytext` `/ct` | 复制文本 | 把光标下的界面文字抓进复制对话框（仅在复制文本启用时） |

## 相关

* [入门](Getting-Started)
* [安装](Install)
* [发行说明](Release-Notes)
* [Bags 搜索语法](Bags-Search-Syntax) — Bags 搜索（以及相关套件搜索界面）用的表达式，不是斜杠命令
