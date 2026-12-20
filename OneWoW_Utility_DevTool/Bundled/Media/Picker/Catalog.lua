local ADDON_NAME, ns = ...

-- WoW cannot list this folder. Put artwork next to Catalog.lua and add its
-- filename to the matching files list, for example: files = { "Moon.png", "Sun.blp" },
-- PNG, BLP and TGA are supported. Remove the entry to retire a choice.
-- Restart WoW after adding or replacing artwork. Keep a backup before updates.
-- atlases are Blizzard atlas names; media paths are relative to OneWoW/Media.
ns.PickerCatalog = {
    background = {
        files = {},
        atlases = {
            "bags-glow-blue", "bags-glow-green", "bags-glow-purple",
            "bags-glow-orange", "bags-glow-white", "ArtifactsFX-StarBurst",
            "PowerSwirlAnimation-WhiteStarBurst",
        },
        media = { "ui\\tga\\ui-round.tga", "ui\\tga\\ui-round-soft.tga" },
    },
    frame = {
        files = {},
        atlases = {
            "Azerite-Trait-RingGlow", "Artifacts-PerkRing-GoldMedal",
            "Artifacts-PerkRing-Small", "PowerSwirlAnimation-BlueRing",
            "auctionhouse-itemicon-border-green", "auctionhouse-itemicon-border-blue",
            "auctionhouse-itemicon-border-purple", "auctionhouse-itemicon-border-orange",
            "Artifacts-ItemIconBorder",
        },
    },
    icon = {
        files = {},
        atlases = {
            "VignetteEvent-SuperTracked", "VignetteKill", "Bonus-Objective-Star",
            "Quest-Campaign-Available", "worldquest-icon-petbattle",
            "bags-icon-consumables", "bags-icon-equipment", "bags-icon-reagents",
            "Banker", "Auctioneer", "Mailbox",
        },
        media = {
            "icon-fav.png", "icon-compass.png", "icon-pin.png", "icon-flag.png",
            "icon-alert.png", "icon-mount.png", "icon-pet.png", "icon-toy.png",
            "icon-recipe.png", "icon-gears.png",
        },
    },
}
