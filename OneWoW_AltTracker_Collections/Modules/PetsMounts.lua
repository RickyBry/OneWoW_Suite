local _, ns = ...

ns.PetsMounts = {}
local Module = ns.PetsMounts

function Module:CollectData(charKey, charData)
    if not charKey or not charData then return false end

    local petsMounts = {
        pets = { collection = {} },
        mounts = { collection = {} },
    }

    local mountIDs = C_MountJournal.GetMountIDs()
    if mountIDs then
        for _, mountID in ipairs(mountIDs) do
            local name, _, icon, _, _, _, _, _, _, shouldHide, isCollected = C_MountJournal.GetMountInfoByID(mountID)

            if isCollected then
                table.insert(petsMounts.mounts.collection, {
                    mountID = mountID,
                    name = name,
                    icon = icon,
                    hidden = shouldHide and true or false,
                })
            end
        end
    end
    local shown = 0
    for i = 1, #petsMounts.mounts.collection do
        if not petsMounts.mounts.collection[i].hidden then
            shown = shown + 1
        end
    end
    petsMounts.mounts.shown = shown
    petsMounts.mounts.collected = #petsMounts.mounts.collection
    petsMounts.mounts.total = mountIDs and #mountIDs or 0

    local ownedIDs = C_PetJournal.GetOwnedPetIDs()
    for _, petID in pairs(ownedIDs) do
        local info = C_PetJournal.GetPetInfoTableByPetID(petID)
        if info then
            table.insert(petsMounts.pets.collection, {
                petID = petID,
                speciesID = info.speciesID,
                name = info.name,
                icon = info.icon,
            })
        end
    end
    petsMounts.pets.collected = #petsMounts.pets.collection
    petsMounts.pets.total = petsMounts.pets.collected

    charData.petsMounts = petsMounts
    charData.lastUpdate = time()

    return true
end
