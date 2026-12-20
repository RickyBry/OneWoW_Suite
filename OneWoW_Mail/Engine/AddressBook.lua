local _, ns = ...

local OneWoW_GUI = OneWoW_GUI

ns.AddressBook = {}
local AddressBook = ns.AddressBook

--- Normalize a mail recipient for Blizzard SendMail.
--- Same-realm "Name-OwnRealm" silently fails — strip own realm only.
---@param recipient string
---@return string
function AddressBook:NormalizeRecipient(recipient)
    if not recipient or recipient == "" then
        return ""
    end
    recipient = strtrim(recipient)
    local name, realm = strsplit("-", recipient, 2)
    if not realm or realm == "" then
        return name
    end
    local ownRealm = GetNormalizedRealmName() or GetRealmName() or ""
    ownRealm = ownRealm:gsub("%s+", "")
    local realmNorm = realm:gsub("%s+", "")
    if strlower(realmNorm) == strlower(ownRealm) then
        return name
    end
    return name .. "-" .. realm
end

--- Resolve a typed/send recipient to the canonical AltTracker charKey (`Name-Realm`).
--- Bare same-realm names use the current realm. SendMail still uses NormalizeRecipient.
---@param recipient string
---@return string|nil charKey
function AddressBook:ResolveCharKey(recipient)
    recipient = strtrim(recipient or "")
    if recipient == "" then
        return nil
    end

    local name, realm = strsplit("-", recipient, 2)
    name = strtrim(name or "")
    if name == "" then
        return nil
    end
    if not realm or strtrim(realm) == "" then
        realm = GetRealmName()
    end

    local candidate = OneWoW_GUI:GetCharacterKey(name, realm)
    local API = OneWoW_AltTracker_Character_API
    if not API or not API.GetAllCharacters then
        return nil
    end
    local chars = API.GetAllCharacters()

    if candidate and chars[candidate] then
        return candidate
    end

    if candidate then
        local wantKey = strlower(candidate)
        for charKey in pairs(chars) do
            if strlower(charKey) == wantKey then
                return charKey
            end
        end
    end

    local wantName = strlower(name)
    local wantRealm = realm and strlower((tostring(realm):gsub("%s+", ""))) or nil
    for charKey, data in pairs(chars) do
        local dName = data and (data.name or data.charName)
        local dRealm = data and (data.realm or data.realmName)
        if dName and strlower(dName) == wantName then
            if not wantRealm or (dRealm and strlower((dRealm:gsub("%s+", ""))) == wantRealm) then
                if dName and dRealm then
                    return OneWoW_GUI:GetCharacterKey(dName, dRealm) or charKey
                end
                return charKey
            end
        end
    end

    return nil
end

--- True if this recipient is a known suite character.
---@param recipient string
---@return boolean
---@return string|nil charKey canonical `Name-Realm` when known
function AddressBook:IsSuiteAlt(recipient)
    local charKey = self:ResolveCharKey(recipient)
    return charKey ~= nil, charKey
end

--- True when mailing `recipient` would be Blizzard self-mail (ERR_MAIL_TO_SELF).
---@param recipient string|nil
---@return boolean
function AddressBook:IsSelfRecipient(recipient)
    recipient = strtrim(recipient or "")
    if recipient == "" then
        return false
    end

    local selfKey = OneWoW_GUI:GetCharacterKey()
    local _, charKey = self:IsSuiteAlt(recipient)
    if selfKey and charKey and strlower(charKey) == strlower(selfKey) then
        return true
    end

    local sendTo = self:NormalizeRecipient(recipient)
    if sendTo == "" then
        return false
    end
    local sendLower = strlower(sendTo)

    local playerName = UnitName("player")
    if playerName and sendLower == strlower(playerName) then
        return true
    end

    if selfKey then
        local selfSend = self:NormalizeRecipient(selfKey)
        if selfSend ~= "" and sendLower == strlower(selfSend) then
            return true
        end
    end

    return false
end

local function NormRealm(realm)
    if not realm or realm == "" then
        return ""
    end
    return strlower((tostring(realm):gsub("%s+", "")))
end

--- Realm half of a mail recipient. A bare name is this character's realm.
---@param recipient string|nil
---@return string normalized realm, spaces removed, lower case
function AddressBook:RecipientRealm(recipient)
    recipient = strtrim(recipient or "")
    local _, realm = strsplit("-", recipient, 2)
    if not realm or strtrim(realm) == "" then
        realm = GetNormalizedRealmName() or GetRealmName() or ""
    end
    return NormRealm(realm)
end

local function RecipientKey(recipient)
    local name = strsplit("-", strtrim(recipient), 2)
    return strlower(name) .. "-" .. AddressBook:RecipientRealm(recipient)
end

-- An unsolicited whisper must not be enough to bypass the prompt. Only
-- remember the names the player whispered or replied to, never the messages.
local whispered = {}
local whisperEvents = CreateFrame("Frame")
whisperEvents:RegisterEvent("CHAT_MSG_WHISPER_INFORM")
whisperEvents:SetScript("OnEvent", function(_, _, _, recipient)
    if OneWoW.Restriction.IsSecretValue(recipient) or not recipient or recipient == "" then return end
    local now = GetTime()
    for key, expires in pairs(whispered) do
        if expires <= now then whispered[key] = nil end
    end
    whispered[RecipientKey(recipient)] = now + 30 * 60
end)

--- Safe Mode is based on character identity, not how the address was entered.
---@param recipient string
---@return boolean
function AddressBook:IsKnownRecipient(recipient)
    if self:IsSuiteAlt(recipient) then return true end
    local key = RecipientKey(recipient)
    if whispered[key] and whispered[key] > GetTime() then return true end
    if IsInGuild() then
        for i = 1, GetNumGuildMembers() do
            local name = GetGuildRosterInfo(i)
            if not OneWoW.Restriction.IsSecretValue(name) and name and RecipientKey(name) == key then
                return true
            end
        end
    end
    return false
end

--- True when `recipient` is on this realm or a connected realm.
--- Connected realms share mail with this character (gold and non-Warbound items).
---@param recipient string|nil
---@return boolean
function AddressBook:IsSameRealmGroup(recipient)
    local realm = self:RecipientRealm(recipient)
    if realm == "" then
        return true
    end
    local own = NormRealm(GetNormalizedRealmName() or GetRealmName() or "")
    if realm == own then
        return true
    end
    local connected = C_AutoComplete.GetAutoCompleteRealms()
    if connected then
        for _, name in ipairs(connected) do
            if NormRealm(name) == realm then
                return true
            end
        end
    end
    return false
end

--- Build address suggestions: alts → favorites → recent → contacts → friends → guild.
---@param characters OneWoWCharacterRow[]? Prebuilt roster from the full picker.
---@return table entries { { address, text, source }, ... } Only address is a mail recipient.
function AddressBook:GetSuggestions(characters)
    local out = {}
    local seen = {}
    local selfKey = RecipientKey(UnitName("player"))

    local function add(address, source, text)
        if OneWoW.Restriction.IsSecretValue(address) or not address or address == "" then
            return
        end
        local key = RecipientKey(address)
        if key == selfKey or seen[key] then
            return
        end
        seen[key] = true
        tinsert(out, { address = address, text = text or address, source = source })
    end

    -- Guild visibility affects suggestions only, not Safe Mode's identity check.
    characters = characters or OneWoW_GUI:GetCharacterRows({ includeGuild = true })
    for _, row in ipairs(characters) do
        if row.source == "alt" then
            add(row.key, row.source, row.text)
        end
    end

    local mail = ns.db.global.mail
    for _, fav in ipairs(mail.favorites) do
        add(fav, "favorite")
    end
    for _, recent in ipairs(mail.recent) do
        add(recent, "recent")
    end
    for _, contact in ipairs(mail.contacts) do
        add(contact.name, "contact")
    end

    local numFriends = C_FriendList.GetNumFriends()
    for i = 1, numFriends do
        local info = C_FriendList.GetFriendInfoByIndex(i)
        if info then
            add(info.name, "friend")
        end
    end

    for _, row in ipairs(characters) do
        if row.source == "guild" then
            add(row.key, row.source, row.text)
        end
    end

    return out
end

--- Record a successful send recipient into recent (max 20).
---@param recipient string
function AddressBook:RememberRecipient(recipient)
    recipient = self:NormalizeRecipient(recipient)
    if recipient == "" then
        return
    end
    local mail = ns.db.global.mail
    mail.lastRecipient = recipient
    local recent = mail.recent
    for i = #recent, 1, -1 do
        if strlower(recent[i]) == strlower(recipient) then
            tremove(recent, i)
        end
    end
    tinsert(recent, 1, recipient)
    while #recent > 20 do
        tremove(recent)
    end
end

--- Filter suggestions by typed prefix.
--- Empty prefix returns the full GetSuggestions() list (alts first) for browse-on-focus.
---@param prefix string
---@param suggestions table[]? Address list for this editing session.
---@return table
function AddressBook:Autocomplete(prefix, suggestions)
    prefix = strlower(strtrim(prefix or ""))
    local out = {}
    for _, entry in ipairs(suggestions or self:GetSuggestions()) do
        if prefix == "" or strfind(strlower(entry.address), prefix, 1, true) == 1 then
            tinsert(out, entry)
        end
    end
    return out
end
