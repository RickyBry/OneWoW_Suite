local _, ns = ...
local M = ns.ModuleRegistry:Current()
if not M then return end

-- Machine-drafted — deDE, pending native review.
OneWoW.Locale:Register(M._scope, "deDE", {

    ["FISHING_TITLE"] = "Angelwerkzeug",
    ["FISHING_DESC"] = "Eine sichere Schaltflaeche legt eine Angel aus deinen Taschen an, benutzt einen Koeder aus deinen Taschen und wirkt Angeln. Musik, Umgebung und Dialog werden beim Angeln leiser und beim Aufhoeren wiederhergestellt. Im Kampf passiert nichts, und wer aufhoert, wird in Ruhe gelassen.",
    ["FISHING_CAST"] = "Angeln wirken",
    ["FISHING_CAST_DESC"] = "Jeder Klick macht den naechsten Schritt: eine Angel aus den Taschen anlegen, bei aktiver Option einen Koeder benutzen, dann wirken. Ein Klick kann einen Koeder nicht beenden und danach angeln.",
    ["FISHING_LURE"] = "Koeder benutzen",
    ["FISHING_LURE_DESC"] = "Wenn die Angel keine Verzauberung hat, benutzt die Wirkschaltflaeche einen Angelkoeder aus den Taschen, bevor sie wirkt.",
    ["FISHING_REEL"] = "Schwimmer einholen",
    ["FISHING_REEL_DESC"] = "Addon-Code kann den Schwimmer nicht sicher anklicken, darum drueckt diese Option ihn nicht fuer dich.",
    ["FISHING_SOUNDS"] = "Andere Audio leiser",
    ["FISHING_SOUNDS_DESC"] = "Macht beim Angeln Musik, Umgebung und Dialog leiser und stellt sie wieder her, wenn du aufhoerst. Effekte bleiben laut, damit der Schwimmer hoerbar ist.",
})
