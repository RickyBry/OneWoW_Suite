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
            "bags-glow-white", "bags-glow-purple", "bags-glow-blue", "bags-glow-green",
            "bags-glow-orange", "bags-glow-artifact", "bags-glow-heirloom",
            "ArtifactsFX-SpinningGlowys", "ArtifactsFX-StarBurst", "PowerSwirlAnimation-StarBurst",
            "PowerSwirlAnimation-WhiteStarBurst", "PowerSwirlAnimation-SpinningGlowys",
            "bags-newitem", "ArtifactsFX-SpinningGlowys-Purple",
            "UI-Frame-jailerstower-Portrait-QualityEpic", "UI-QuestPoiImportant-OuterGlow",
            "WhiteCircle-RaidBlips",
        },
        media = { "ui\\tga\\ui-round.tga", "ui\\tga\\ui-round-soft.tga" },
        textures = { "Interface\\Buttons\\WHITE8x8", "Interface\\Challenges\\challenges-metalglow" },
    },
    frame = {
        files = {},
        atlases = {
            "Azerite-Trait-RingGlow", "auctionhouse-itemicon-border-color",
            "auctionhouse-itemicon-border-blue", "auctionhouse-itemicon-border-green",
            "auctionhouse-itemicon-border-purple", "auctionhouse-itemicon-border-gray",
            "auctionhouse-itemicon-border-orange", "auctionhouse-itemicon-border-white",
            "auctionhouse-itemicon-border-account", "auctionhouse-itemicon-border-artifact",
            "Artifacts-ItemIconBorder", "Artifacts-PerkRing-GoldMedal",
            "Artifacts-PerkRing-MainProc", "Artifacts-PerkRing-Small",
            "Artifacts-PerkRing-Highlight", "ArtifactsFX-YellowRing",
            "PowerSwirlAnimation-YellowRing", "PowerSwirlAnimation-BlueRing",
        },
        media = { "OneWoW_QoL\\cursorenhancer\\c1.tga", "OneWoW_QoL\\cursorenhancer\\c2.tga" },
    },
    icon = {
        files = {},
        atlases = { "Professions-Icon-Quality-Tier3-Small", "uitools-icon-plus", "UF-SoulShard-FX-FrameGlow" },
        media = {
            "Icons\\GoldRound\\icon-add.png", "Icons\\GoldRound\\icon-alert.png",
            "Icons\\GoldRound\\icon-alliance.png", "Icons\\GoldRound\\icon-compass.png",
            "Icons\\GoldRound\\icon-fav.png", "Icons\\GoldRound\\icon-flag.png",
            "Icons\\GoldRound\\icon-gears.png", "Icons\\GoldRound\\icon-horde.png",
            "Icons\\GoldRound\\icon-minus.png", "Icons\\GoldRound\\icon-mount.png",
            "Icons\\GoldRound\\icon-pet.png", "Icons\\GoldRound\\icon-pin.png",
            "Icons\\GoldRound\\icon-recipe.png", "Icons\\GoldRound\\icon-toy.png",
            "Icons\\GoldRound\\icon-trash.png", "Icons\\_1wUsed\\trash.png",
            "OneWoW_QoL\\cursorenhancer\\c3.tga", "OneWoW_QoL\\cursorenhancer\\sparkle.tga",
        },
        textures = {
            "Interface\\GossipFrame\\GossipGossipIcon", "Interface\\GossipFrame\\AvailableQuestIcon",
            "Interface\\TargetingFrame\\UI-TargetingFrame-Skull", "Interface\\Icons\\INV_Misc_Map_01",
            "Interface\\Icons\\INV_Misc_Coin_01", "Interface\\Icons\\INV_Misc_QuestionMark",
        },
    },
    folders = {
        "_1wUsed", "Arrows-Pointers", "Bags-Bank-Economy", "Classes-Roles-Races", "Colors",
        "Consumables-Items", "Crests", "Dungeons-Raids-Delves", "Factions-PvP", "Features",
        "GoldRound", "Letters", "Mail-Social-Party", "Map-Portals-Travel", "Math-Shapes",
        "Mounts-Pets-Creatures", "Numbers", "Professions-Crafting", "Quests-Alerts-Status",
        "Spells-Abilities", "UI-Controls", "UI-Menus-Panels", "Weapons-Armor-Gear",
    },
    groups = {
        { label = "OVR_ICON_CAT_SHAPES", layer = "icon", folders = { "Math-Shapes" }, atlases = {
            "WhiteCircle-RaidBlips", "Gamepad_Shp_Circle_64", "Gamepad_Shp_Square_64",
            "Gamepad_Shp_Triangle_64", "Gamepad_Shp_Cross_64", "Rare-Elite-Star",
            "UI-Achievement-Shield-2-Desaturated",
        } },
        { label = "OVR_ICON_CAT_MAP", layer = "icon", folders = { "Map-Portals-Travel" }, atlases = {
            "VignetteKill", "VignetteEvent-SuperTracked", "map-icon-ignored-blueexclaimation",
            "map-icon-ignored-bluequestion", "Banker", "Auctioneer", "Mailbox", "Innkeeper",
            "FlightMaster", "Repair", "StableMaster", "Class", "Profession", "Food", "Reagents",
            "Ammunition", "Poisons", "BattleMaster", "Barbershop-32x32", "poi-transmogrifier",
            "WildBattlePet",
        } },
        { label = "OVR_ICON_CAT_QUEST", layer = "icon", folders = { "Quests-Alerts-Status" }, atlases = {
            "Quest-Campaign-Available", "Quest-DailyCampaign-Available", "QuestArtifactTurnin",
            "QuestLegendary", "questlog-questtypeicon-lock", "questlog-questtypeicon-questfailed",
        } },
        { label = "OVR_ICON_CAT_WAYPOINTS", layer = "icon", folders = { "Arrows-Pointers" }, atlases = {
            "poi-door-arrow-up", "poi-traveldirections-arrow", "talents-arrow-line-red",
        } },
        { label = "OVR_ICON_CAT_BAGS", layer = "icon", folders = { "Bags-Bank-Economy", "Consumables-Items", "GoldRound" }, atlases = {
            "bags-junkcoin", "bags-icon-consumables", "bags-icon-equipment", "bags-icon-reagents",
            "bags-icon-tradegoods", "bags-icon-profession-goods", "bags-icon-scrappable",
            "lootroll-icon-transmog", "transmog-icon-tick", "transmog-icon-warning",
            "transmog-icon-disabled",
        } },
        { label = "OVR_ICON_CAT_STATUS", layer = "icon", atlases = {
            "groupfinder-icon-role-large-tank", "soulbinds_tree_conduit_icon_protect",
            "Bonus-Objective-Star", "collections-icon-favorites", "worldquest-icon-petbattle",
            "mechagon-projects", "ui-achievement-shield-2",
        } },
        { label = "OVR_ICON_CAT_WARBAND", layer = "icon", folders = { "Dungeons-Raids-Delves" }, atlases = {
            "greatvault-dragonflight-32x32", "warband-completed-icon", "warbands-icon",
            "Warfronts-BaseMapIcons-Horde-Workshop-Minimap",
            "Warfronts-BaseMapIcons-Alliance-Workshop-Minimap",
        } },
        { label = "OVR_ICON_CAT_HOUSING", layer = "icon", atlases = {
            "shop-icon-housing-beds-selected", "shop-icon-housing-mounts-up",
            "shop-icon-housing-pets-selected", "Perks-ShoppingCart",
        } },
        { label = "OVR_ICON_CAT_MISC", layer = "icon", atlases = {
            "Battlenet-ClientIcon-WoW", "BfAMission-Icon-HUB", "BfAMission-Icon-Normal",
            "midnight-beta-access", "checkmark-minimal-disabled", "AnimCreate_Icon_Template",
            "AnimCreate_Icon_Texture", "AnimCreate_Icon_Add", "AnimCreate_Icon_Mask",
        } },
    },
}
