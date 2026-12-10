-- ============================================================================
-- OneWoW/UI/Framework.lua
-- INTERNAL BRIDGE ONLY - Do NOT add UI creation code here.
-- All shared UI functions belong in the OneWoW_GUI toolkit (OneWoW/GUI/).
-- Font functions (ApplyFont, ApplyFontToFrame, SafeSetFont, CreateFS) are
-- called directly from OneWoW_GUI. No per-addon bridges.
-- ============================================================================
local _, ns = ...

ns.UI = ns.UI or {}

local OneWoW_GUI = OneWoW_GUI

function ns.UI.SerializeVal(val, depth)
    local t = type(val)
    if t == "string" then
        return string.format("%q", val)
    elseif t == "number" or t == "boolean" then
        return tostring(val)
    elseif t == "table" then
        local parts = {}
        local inner = string.rep("  ", depth + 1)
        local outer = string.rep("  ", depth)
        for k, v in pairs(val) do
            local vStr = ns.UI.SerializeVal(v, depth + 1)
            if vStr ~= nil then
                local keyStr
                if type(k) == "string" and k:match("^[%a_][%a%d_]*$") then
                    keyStr = k
                elseif type(k) == "number" then
                    keyStr = "[" .. tostring(k) .. "]"
                else
                    keyStr = "[" .. string.format("%q", tostring(k)) .. "]"
                end
                tinsert(parts, inner .. keyStr .. " = " .. vStr)
            end
        end
        if #parts == 0 then return "{}" end
        return "{\n" .. table.concat(parts, ",\n") .. "\n" .. outer .. "}"
    end
    return nil
end
