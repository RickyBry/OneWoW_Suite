local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["KEYSTONE_TITLE"] = "史诗钥石",
    ["KEYSTONE_DESC"] = "史诗钥石界面打开时，如果插槽是空的，并且背包里有钥石，就会自动插入。",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "自动插入",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "界面打开且插槽为空时，插入你的史诗钥石。",
})
