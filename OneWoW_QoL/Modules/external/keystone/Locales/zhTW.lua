local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW, pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["KEYSTONE_TITLE"] = "傳奇鑰石",
    ["KEYSTONE_DESC"] = "傳奇鑰石介面開啟時，如果插槽是空的，而且背包裡有鑰石，就會自動插入。",
    ["KEYSTONE_TOGGLE_AUTOSLOT"] = "自動插入",
    ["KEYSTONE_TOGGLE_AUTOSLOT_DESC"] = "介面開啟且插槽是空的時，插入你的傳奇鑰石。",
})
