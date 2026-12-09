local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — zhCN, pending native review.
OneWoW.Locale:Register(M._scope, "zhCN", {

    ["AFKPANEL_TITLE"] = "暂离面板",
    ["AFKPANEL_DESC"] = "全屏暂离覆盖层，使用与 ESC 菜单相同的角色卡片和地区卡片，外加信息卡片（提醒、重置计时、专业等）。底部栏背景可选。",
    ["AFKPANEL_CAMERA_SPIN"] = "镜头旋转",
    ["AFKPANEL_SHOW_DOCK"] = "显示底部栏背景",
    ["AFKPANEL_SHOW_DOCK_DESC"] = "在暂离卡片后面显示金色底栏。关闭后卡片会浮在角色模型上。",
    ["AFKPANEL_SHOW_MODEL"] = "显示角色",
    ["AFKPANEL_SHOW_MODEL_DESC"] = "在暂离卡片之间显示你的角色。关闭后只保留卡片和镜头旋转。",
    ["AFKPANEL_ACTION"] = "角色动作",
    ["AFKPANEL_ACTION_DESC"] = "暂离画面中角色的动作。默认先招手，然后跳舞。",
    ["AFKPANEL_ACTION_DANCE"] = "跳舞",
    ["AFKPANEL_ACTION_SIT"] = "坐下",
    ["AFKPANEL_ACTION_STAND"] = "站立",
    ["AFKPANEL_ACTION_WAVE"] = "招手",
    ["AFKPANEL_MODE_TITLE"] = "OneWoW QoL - 暂离模式",
})
