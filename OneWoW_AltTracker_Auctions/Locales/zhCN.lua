local ADDON_NAME = ...

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(ADDON_NAME, "zhCN", {
    ["DB_KEYS_MERGED"] = "已合并 拍卖数据 中的 %d 个重复角色键。",
    ["AH_CACHE_RESET"] = "已丢弃旧的拍卖行价格缓存格式。请进行一次完整扫描以重建价格。",
    ["AH_CACHE_PURGED"] = "已清理 %d 条过期的拍卖行价格（超过 %d 天）。",
})
