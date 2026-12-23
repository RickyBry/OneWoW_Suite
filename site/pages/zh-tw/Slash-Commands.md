OneWoW 套件面向玩家的聊天指令。只有該插件 **已安裝且已啟用** 時指令才有效（見 [管理功能](Getting-Started)）。

首頁的 **插件卡片** 會顯示各功能的主 `/1w…` 指令。首頁的 **指令選項** 列出 Direct Deposit 和 Shopping List 的子指令。

偵錯和僅開發者使用的指令不寫在這裡。

## 中樞（OneWoW）

| 指令 | 作用 |
|---------|----------------|
| `/1w` | 開關 OneWoW 中樞 |

隨時可從 **設定 → 管理功能**（首頁分頁上的連結）重新開啟功能選擇器。

## 功能模組

| 功能 | 指令 | 作用 |
|---------|---------|----------------|
| [Bags](Bags) | `/1wbags` | 開關 Bags 介面 |
| [Notes](Notes) | `/1wn` | 在中樞中開啟 Notes |
| [AltTracker](AltTracker) | `/1wat` | 在中樞中開啟 AltTracker |
| [AltTracker](AltTracker) | `/1wat status` | 顯示目前賽季，以及進度正在追蹤的清單 |
| [Catalog](Catalog) | `/1wcat` | 在中樞中開啟 Catalog |
| [Trackers](Trackers) | `/1wt` | 在中樞中開啟 Trackers |
| [QoL](QoL) | `/1wqol` | 在中樞中開啟 QoL |
| [Shopping List](Shopping-List) | `/1wsl` | 開關購物清單視窗 |
| [Mail](Mail) | `/1wmail` | 開關 Mail 介面 |
| [Direct Deposit](Direct-Deposit) | `/1wdd` | 開關 Direct Deposit 視窗 |
| Direct Deposit | `/1wdd deposit` | 開始一次手動存入 |
| Direct Deposit | `/1wdd pause` 或 `stop` | 停止進行中的存入 |

## 實用工具

| 功能 | 指令 | 作用 |
|---------|---------|----------------|
| [DevTools](DevTool) | `/1wdt` | 開關 DevTools 視窗 |
| [DevTools](DevTool) | `/1wdt devmode` | 開關浮動錯誤清單 |

### Shopping List 額外參數

| 參數 | 效果 |
|------|--------|
| *（無）* | 開關視窗 |
| `show` / `hide` | 顯示或隱藏 |
| `help` | 列印說明 |
| `add <itemID>` | 把該物品加入目前清單（數量 1） |

## QoL 模組快捷指令

這些需要已載入 **QoL**。有些只有在該模組啟用時才存在。

| 指令 | 模組 | 作用 |
|---------|--------|----------------|
| `/bagbar` `/owbb` | 背包列 | 開關背包列模組 |
| `/copytext` `/ct` | 複製文字 | 把游標下的介面文字抓進複製對話框（僅在複製文字啟用時） |

## 相關

* [入門](Getting-Started)
* [安裝](Install)
* [發行說明](Release-Notes)
* [Bags 搜尋語法](Bags-Search-Syntax) — Bags 搜尋（以及相關套件搜尋介面）用的運算式，不是斜線指令
