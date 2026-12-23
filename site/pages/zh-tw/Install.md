安裝 **OneWoW**（必要）以及你真正要用的選用 `OneWoW_*` 資料夾即可。不必把壓縮檔裡的每個插件都拷進去。

## 取得安裝包

| 來源 | 說明 |
|--------|--------|
| **CurseForge** | 和其他插件一樣安裝、更新 |
| **Discord** | 社群機器人指令會給出與 CurseForge 相同結構的 zip |
| **GitHub** | 如果你本來就會複製儲存庫，這樣也可以 — 本頁不教 git |

網站與社群：[https://onewow.net/](https://onewow.net/)

## 把資料夾放進 AddOns

1. 解壓縮 zip，讓你能直接看到名為 `OneWoW`、`OneWoW_Bags`、`OneWoW_QoL` 這樣的資料夾 — 不要多套一層總目錄。
2. 把這些資料夾複製到：

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. 在角色選擇畫面開啟 **插件**，啟用 `OneWoW` 以及你已安裝的選用模組。
4. 登入（如果已經在遊戲裡，用 `/reload`）。
5. 輸入 `/1w` 開啟中樞。
6. 用 **管理功能** 啟用或停用選用模組。停用功能會把它 **卸載** — 不只是隱藏。

## 這些資料夾是什麼

| 種類 | 範例 | 說明 |
|------|----------|--------|
| **必要** | `OneWoW` | 核心中樞與共用介面 |
| **功能模組** | `OneWoW_Bags`、`OneWoW_QoL`、`OneWoW_AltTracker`、`OneWoW_Catalog`、`OneWoW_Trackers`、`OneWoW_Notes`、`OneWoW_ShoppingList`、`OneWoW_Mail`、`OneWoW_DirectDeposit` | 在管理功能中啟用 |
| **Catalog 資料** | `OneWoW_CatDB_*` | CatDB 資料包（每個資料片一個插件，另有其他和專業技能）— 與 Catalog 一起啟用 |
| **AltTracker 資料** | `OneWoW_AltTracker_*` | AltTracker 的配套資料 — 與 AltTracker 一起啟用 |
| **工具** | `OneWoW_Utility_DevTool` | 選用的遊戲內開發檢查器 |

如果啟用後某個功能看起來是空的，請確認它的配套資料夾也在 `AddOns` 下，並且已啟用。

## 相關

* [入門](Getting-Started)
* [FAQ](FAQ)
