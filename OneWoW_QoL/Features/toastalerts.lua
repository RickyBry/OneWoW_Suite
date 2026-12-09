local OneWoW = OneWoW

-- Settings catalog for the toastalerts tab. Storage stays in core OneWoW_DB
-- under settings.toastalerts — only the feature content registers from QoL.
local reg = OneWoW.SettingsFeatureRegistry

reg:Register("toastalerts", { id = "general", games = { "retail", "forever" }, title = "TOAST_GENERAL_TITLE",        description = "TOAST_GENERAL_DESC" })
reg:Register("toastalerts", { id = "detectiontypes", games = { "retail", "forever" }, title = "TOAST_DETECTIONTYPES_TITLE", description = "TOAST_DETECTIONTYPES_DESC" })
reg:Register("toastalerts", { id = "instances", games = { "retail", "forever" }, title = "TOAST_INSTANCES_TITLE",      description = "TOAST_INSTANCES_DESC" })
reg:Register("toastalerts", { id = "notealerts", games = { "retail", "forever" }, title = "TOAST_NOTEALERTS_TITLE",     description = "TOAST_NOTEALERTS_DESC" })
reg:Register("toastalerts", { id = "upgrades", games = { "retail", "forever" }, title = "TOAST_UPGRADES_TITLE",       description = "TOAST_UPGRADES_DESC" })
