local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

local format = string.format
local floor, abs = math.floor, math.abs

-- ============================================================================
-- Format
-- ============================================================================
-- Suite-wide number and money formatting. Money display preferences
-- (moneyDisplay.*) live in OneWoW_DB and are read through
-- OneWoW_GUI:GetSetting at call time so toggles apply immediately.
-- ============================================================================

local Format = {}
ns.Format = Format

--- Format a number with digit grouping. Grouping off returns the raw digits.
--- Regional mode uses FormatLargeNumber (client locale separator). Otherwise
--- US-style commas.
---@param n number|string|nil coerced via tonumber; nil/invalid treated as 0
---@return string
function Format.FormatNumber(n)
    n = floor(tonumber(n) or 0)
    if n < 0 then
        n = abs(n)
    end
    if not OneWoW_GUI:GetSetting("moneyDisplay.useGrouping") then
        return tostring(n)
    end
    if OneWoW_GUI:GetSetting("moneyDisplay.useRegionalNumbers") then
        return FormatLargeNumber(n)
    end
    local s = tostring(n)
    local pos = #s % 3
    if pos == 0 then pos = 3 end
    local parts = { s:sub(1, pos) }
    for i = pos + 1, #s, 3 do
        parts[#parts + 1] = s:sub(i, i + 2)
    end
    return table.concat(parts, ",")
end

local GOLD_DIGIT = "|cFFFFD100"
local SILVER_DIGIT = "|cFFC0C0C0"
local COPPER_DIGIT = "|cFFAD6A24"
local WHITE_DIGIT = "|cFFFFFFFF"

-- Same colors as the |c codes above, for widgets that SetTextColor.
local GOLD_RGB = { 255 / 255, 209 / 255, 0 }
local SILVER_RGB = { 192 / 255, 192 / 255, 192 / 255 }
local COPPER_RGB = { 173 / 255, 106 / 255, 36 / 255 }
local WHITE_RGB = { 1, 1, 1 }
local COIN_RGB = {
    gold = GOLD_RGB,
    silver = SILVER_RGB,
    copper = COPPER_RGB,
}

--- Digit and letter colors for one coin. Digits follow useWhiteValues.
--- Letters stay the coin color, matching FormatGold.
---@param coin "gold"|"silver"|"copper"
---@return number digitR
---@return number digitG
---@return number digitB
---@return number letterR
---@return number letterG
---@return number letterB
function Format.CoinRGB(coin)
    local rgb = COIN_RGB[coin]
    local digit = OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues") and WHITE_RGB or rgb
    return digit[1], digit[2], digit[3], rgb[1], rgb[2], rgb[3]
end

---@param useWhite boolean
---@return string goldColor
---@return string silverColor
---@return string copperColor
local function AmountColors(useWhite)
    if useWhite then
        return WHITE_DIGIT, WHITE_DIGIT, WHITE_DIGIT
    end
    return GOLD_DIGIT, SILVER_DIGIT, COPPER_DIGIT
end

--- Pixel size of a coin icon. The suite font offset moves it by one point
--- at most, up or down. A +32 font stays one step above the base size.
---@param base number unscaled pixel size
---@return number
function Format.CoinIconSize(base)
    local offset = OneWoW_GUI:GetFontSizeOffset() or 0
    if offset > 1 then
        offset = 1
    elseif offset < -1 then
        offset = -1
    end
    return base + offset
end

local function CoinPixelSize(base)
    local size = Format.CoinIconSize(base or 14)
    if size < 8 then size = 8 end
    return math.floor(size)
end

local function ScaleCoinIcon(icon, base)
    if not icon then return "" end
    local size = CoinPixelSize(base)
    return (icon:gsub(":%d+:%d+:", ":" .. size .. ":" .. size .. ":", 1))
end

--- Color the amount with a |cAARRGGBB prefix, then append the coin texture from a Blizzard %d texture fmt.
---@param color string
---@param amount number
---@param textureFmt string SILVER_AMOUNT_TEXTURE or COPPER_AMOUNT_TEXTURE
---@return string
local function ColoredCoinTexture(color, amount, textureFmt, iconBase)
    local icon = textureFmt:format(amount, 0, 0):match("|T.+")
    return color .. amount .. "|r" .. ScaleCoinIcon(icon, iconBase)
end

---@param gold number
---@param silver number
---@param cop number
---@param useWhite boolean
---@param iconBase number|nil
---@return string
local function CoinTextureString(gold, silver, cop, useWhite, iconBase)
    local gC, sC, cC = AmountColors(useWhite)
    local goldStr = ScaleCoinIcon(GOLD_AMOUNT_TEXTURE_STRING:format(gC .. Format.FormatNumber(gold) .. "|r", 0, 0), iconBase)
    local silverStr = ColoredCoinTexture(sC, silver, SILVER_AMOUNT_TEXTURE, iconBase)
    local copperStr = ColoredCoinTexture(cC, cop, COPPER_AMOUNT_TEXTURE, iconBase)
    if gold > 0 then
        return goldStr .. " " .. silverStr .. " " .. copperStr
    elseif silver > 0 then
        return silverStr .. " " .. copperStr
    end
    return copperStr
end

--- Format a copper amount as gold/silver/copper text. Respects the
--- moneyDisplay settings: coin textures vs colored g/s/c letters, and
--- white vs classic gold/silver/copper digits in both modes. Gold amounts
--- always use FormatNumber grouping. goldOnly keeps the gold amount
--- (including 0) and drops silver and copper.
--- iconBase is the unscaled coin pixel size. The top stat row passes 10.
---@param copper number|nil copper amount; nil/non-number treated as 0
---@param goldOnly boolean|nil when true, omit silver and copper
---@param iconBase number|nil unscaled coin pixels; default 14
---@return string
function Format.FormatGold(copper, goldOnly, iconBase)
    if copper == nil or type(copper) ~= "number" then
        copper = 0
    else
        copper = floor(tonumber(copper) or 0)
    end

    local useLetters = OneWoW_GUI:GetSetting("moneyDisplay.useLetters")
    local useWhite = OneWoW_GUI:GetSetting("moneyDisplay.useWhiteValues")
    local isNegative = copper < 0
    local absCopper = abs(copper)
    local gold = floor(absCopper / 10000)
    local silver = floor((absCopper % 10000) / 100)
    local cop = absCopper % 100
    local prefix = isNegative and "-" or ""
    local goldNum = Format.FormatNumber(gold)

    if goldOnly then
        local gC = AmountColors(useWhite)
        if not useLetters then
            return prefix .. ScaleCoinIcon(GOLD_AMOUNT_TEXTURE_STRING:format(gC .. goldNum .. "|r", 0, 0), iconBase)
        end
        return prefix .. format("%s%s|r%sg|r", gC, goldNum, GOLD_DIGIT)
    end

    if not useLetters then
        return prefix .. CoinTextureString(gold, silver, cop, useWhite, iconBase)
    end

    local gC, sC, cC = AmountColors(useWhite)
    if gold > 0 then
        return prefix .. format(
            "%s%s|r%sg|r %s%s|r%ss|r %s%s|r%sc|r",
            gC, goldNum, GOLD_DIGIT, sC, silver, SILVER_DIGIT, cC, cop, COPPER_DIGIT
        )
    elseif silver > 0 then
        return prefix .. format(
            "%s%s|r%ss|r %s%s|r%sc|r",
            sC, silver, SILVER_DIGIT, cC, cop, COPPER_DIGIT
        )
    end
    return prefix .. format("%s%s|r%sc|r", cC, cop, COPPER_DIGIT)
end
