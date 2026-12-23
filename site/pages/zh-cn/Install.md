安装 **OneWoW**（必需）以及你真正要用的可选 `OneWoW_*` 文件夹即可。不必把压缩包里的每个插件都拷进去。

## 获取安装包

| 来源 | 说明 |
|--------|--------|
| **CurseForge** | 和其他插件一样安装、更新 |
| **Discord** | 社区机器人命令会给出与 CurseForge 相同结构的 zip |
| **GitHub** | 如果你本来就会克隆仓库，这样也可以 — 本页不教 git |

网站与社区：[https://onewow.net/](https://onewow.net/)

## 把文件夹放进 AddOns

1. 解压 zip，使你能直接看到名为 `OneWoW`、`OneWoW_Bags`、`OneWoW_QoL` 这样的文件夹 — 不要多套一层总目录。
2. 把这些文件夹复制到：

 ```text
 World of Warcraft\_retail_\Interface\AddOns\
 ```

3. 在角色选择界面打开 **插件**，启用 `OneWoW` 以及你已安装的可选模块。
4. 登录（如果已经在游戏里，用 `/reload`）。
5. 输入 `/1w` 打开枢纽。
6. 用 **管理功能** 启用或禁用可选模块。禁用功能会把它 **卸载** — 不只是隐藏。

## 这些文件夹是什么

| 种类 | 示例 | 说明 |
|------|----------|--------|
| **必需** | `OneWoW` | 核心枢纽与共享界面 |
| **功能模块** | `OneWoW_Bags`、`OneWoW_QoL`、`OneWoW_AltTracker`、`OneWoW_Catalog`、`OneWoW_Trackers`、`OneWoW_Notes`、`OneWoW_ShoppingList`、`OneWoW_Mail`、`OneWoW_DirectDeposit` | 在管理功能中启用 |
| **Catalog 数据** | `OneWoW_CatDB_*` | CatDB 数据包（每个资料片一个插件，另有其他和专业）— 与 Catalog 一起启用 |
| **AltTracker 数据** | `OneWoW_AltTracker_*` | AltTracker 的配套数据 — 与 AltTracker 一起启用 |
| **工具** | `OneWoW_Utility_DevTool` | 可选的游戏内开发检查器 |

如果启用后某个功能看起来是空的，请确认它的配套数据文件夹也在 `AddOns` 下，并且已启用。

## 相关

* [入门](Getting-Started)
* [FAQ](FAQ)
