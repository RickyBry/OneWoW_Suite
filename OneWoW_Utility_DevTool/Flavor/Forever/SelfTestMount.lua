local _, ns = ...

-- Listed only by this game's TOC. The other games load their own copy.
ns.SelfTestMount = {}

---@param mountName string
---@return boolean summoned
---@return string|nil reason
function ns.SelfTestMount.Summon(mountName)
    return false, "mount summon is not supported on this game"
end
