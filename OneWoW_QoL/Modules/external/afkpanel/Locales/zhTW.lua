local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhTW, pending native review.
OneWoW.Locale:Register(M._scope, "zhTW", {

    ["AFKPANEL_TITLE"] = "暫離面板",
    ["AFKPANEL_DESC"] = "全螢幕暫離覆蓋層，使用與 ESC 選單相同的角色卡片和區域卡片，外加資訊卡片（提醒、重置計時、專業等）。底部欄背景可選。",
    ["AFKPANEL_CAMERA_SPIN"] = "鏡頭旋轉",
    ["AFKPANEL_SHOW_DOCK"] = "顯示底部欄背景",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "在暫離卡片後面顯示金色底欄。關閉後卡片會浮在角色模型上。",
    ["AFKPANEL_SHOW_MODEL"] = "顯示角色",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "在暫離卡片之間顯示你的角色。關閉後只保留卡片和鏡頭旋轉。",
    ["AFKPANEL_ACTION"] = "角色動作",
    ["AFKPANEL_ACTION_DESC"] = "暫離畫面中角色的動作。預設先揮手，然後跳舞。",
    ["AFKPANEL_ACTION_DANCE"] = "跳舞",
    ["AFKPANEL_ACTION_SIT"] = "坐下",
    ["AFKPANEL_ACTION_STAND"] = "站立",
    ["AFKPANEL_ACTION_WAVE"] = "揮手",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - 暫離模式",
})
