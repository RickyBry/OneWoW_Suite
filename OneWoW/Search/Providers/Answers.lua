-- ============================================================================
-- Direct answers
-- ============================================================================
-- Gold is the money on this character. A sum is evaluated here, digit by digit,
-- so the query is never run as code.
-- ============================================================================

local _, ns = ...

local format = format
local tinsert = tinsert

local function ParseNumber(expr, i)
    local num = expr:match("^[%d%.]+", i)
    if not num or num == "." then
        return nil, i
    end
    return tonumber(num), i + #num
end

local function ParseExpr(expr, i)
    local function parseFactor(pos)
        local ch = expr:sub(pos, pos)
        if ch == "+" or ch == "-" then
            local value, nextPos = parseFactor(pos + 1)
            if not value then
                return nil, pos
            end
            if ch == "-" then
                value = -value
            end
            return value, nextPos
        end
        if ch == "(" then
            local value, nextPos = ParseExpr(expr, pos + 1)
            if not value or expr:sub(nextPos, nextPos) ~= ")" then
                return nil, pos
            end
            return value, nextPos + 1
        end
        return ParseNumber(expr, pos)
    end

    local function parseTerm(pos)
        local value, nextPos = parseFactor(pos)
        if not value then
            return nil, pos
        end
        while true do
            local op = expr:sub(nextPos, nextPos)
            if op ~= "*" and op ~= "/" then
                break
            end
            local right, after = parseFactor(nextPos + 1)
            if not right or (op == "/" and right == 0) then
                return nil, pos
            end
            if op == "*" then
                value = value * right
            else
                value = value / right
            end
            nextPos = after
        end
        return value, nextPos
    end

    local value, nextPos = parseTerm(i)
    if not value then
        return nil, i
    end
    while true do
        local op = expr:sub(nextPos, nextPos)
        if op ~= "+" and op ~= "-" then
            break
        end
        local right, after = parseTerm(nextPos + 1)
        if not right then
            return nil, i
        end
        if op == "+" then
            value = value + right
        else
            value = value - right
        end
        nextPos = after
    end
    return value, nextPos
end

local function Eval(query)
    local expr = query:gsub("%s+", "")
    if not expr:find("[%+%-%*/]") then
        return nil
    end
    if expr:find("[^%d%.%+%-%*/%(%)]") then
        return nil
    end
    local value, pos = ParseExpr(expr, 1)
    if not value or pos ~= #expr + 1 then
        return nil
    end
    return value
end

ns.SearchRegistry:RegisterProvider({
    id = "answers",
    games = { "retail", "forever" },
    always = true,
    rows = function(query, content)
        local hits = {}
        for i = 1, #content do
            local tok = content[i]
            if tok == "gold" or tok == "money" then
                tinsert(hits, {
                    entry = { id = "answer:gold" },
                    score = 200,
                    installed = true,
                    path = ns.L["SEARCH_LINE_GOLD"],
                    title = ns.L["SEARCH_LINE_GOLD"],
                    desc = OneWoW.Format.FormatGold(GetMoney()),
                })
                break
            end
        end
        local value = Eval(query)
        if value then
            tinsert(hits, {
                entry = { id = "answer:math" },
                score = 210,
                installed = true,
                path = query,
                title = query,
                desc = format("%.4g", value),
            })
        end
        if #hits == 0 then
            return nil
        end
        return hits
    end,
})
