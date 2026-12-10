local _, ns = ...

-- Listed only by this game's TOC. The other games load their own copy.
-- Summons a collected mount by its journal name for the self-test mount step.
ns.SelfTestMount = {}

---@param mountName string
---@return boolean summoned
---@return string|nil reason
function ns.SelfTestMount.Summon(mountName)
    for _, mountID in ipairs(C_MountJournal.GetMountIDs()) do
        local name, _, _, _, isUsable, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mountID)
        if name == mountName then
            if not (isCollected and isUsable) then
                return false, "mount is not usable here"
            end
            C_MountJournal.SummonByID(mountID)
            return true
        end
    end
    return false, "mount not found"
end
