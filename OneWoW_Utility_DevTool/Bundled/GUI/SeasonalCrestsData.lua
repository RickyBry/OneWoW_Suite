-- Bundled copy. Skipped when OneWoW already loaded this GUI.
if OneWoW_GUI and OneWoW_GUI._fromSuite then return end

-- Seasonal crest files, real-world dates, and WoW calendar holiday IDs.
-- Chart: OneWoW/Docs/SEASONAL_CRESTS.md
local OneWoW_GUI = OneWoW_GUI
local C = OneWoW_GUI.Constants
local ROOT = C.MEDIA_BASE .. "Icons\\pngs\\Crests\\"

OneWoW_GUI.SeasonalCrestsData = {
    files = {
        AllSaintsDay = ROOT .. "Holiday-EU\\OneWoW-Crest-AllSaintsDay.png",
        Alliance = ROOT .. "Crests-Other\\OneWoW-Crest-Alliance.png",
        Anniversary = ROOT .. "Crests-Other\\OneWoW-Crest-Anniversary.png",
        AprilFools = ROOT .. "Crests-Other\\OneWoW-Crest-AprilFools.png",
        ArborDay = ROOT .. "Holiday-US\\OneWoW-Crest-ArborDay.png",
        ArenaSkirmishBonus = ROOT .. "Holiday-WoW\\OneWoW-Crest-ArenaSkirmishBonus.png",
        Ascension = ROOT .. "Holiday-EU\\OneWoW-Crest-Ascension.png",
        Assumption = ROOT .. "Holiday-EU\\OneWoW-Crest-Assumption.png",
        AuctionHouseDanceParty = ROOT .. "Holiday-WoW\\OneWoW-Crest-AuctionHouseDanceParty.png",
        Autumn = ROOT .. "Crests-Other\\OneWoW-Crest-Autumn.png",
        BastilleDay = ROOT .. "Holiday-EU\\OneWoW-Crest-BastilleDay.png",
        Birthday = ROOT .. "Crests-Other\\OneWoW-Crest-Birthday.png",
        Black = ROOT .. "Crests-Other\\OneWoW-Crest-Black.png",
        BlackDay = ROOT .. "Holiday-ASIA\\OneWoW-Crest-BlackDay.png",
        BlackFriday = ROOT .. "Holiday-US\\OneWoW-Crest-BlackFriday.png",
        BlizzCon = ROOT .. "Crests-Other\\OneWoW-Crest-BlizzCon.png",
        BonfireNight = ROOT .. "Holiday-EU\\OneWoW-Crest-BonfireNight.png",
        BoxingDay = ROOT .. "Holiday-EU\\OneWoW-Crest-BoxingDay.png",
        BrewOfTheMonth = ROOT .. "Holiday-WoW\\OneWoW-Crest-BrewOfTheMonth.png",
        Brewfest = ROOT .. "Holiday-WoW\\OneWoW-Crest-Brewfest.png",
        Bronze = ROOT .. "Crests-Other\\OneWoW-Crest-Bronze.png",
        BuddhasBirthday = ROOT .. "Holiday-ASIA\\OneWoW-Crest-BuddhasBirthday.png",
        BurnsNight = ROOT .. "Holiday-EU\\OneWoW-Crest-BurnsNight.png",
        CallOfTheScarab = ROOT .. "Holiday-WoW\\OneWoW-Crest-CallOfTheScarab.png",
        CallToArms = ROOT .. "Holiday-WoW\\OneWoW-Crest-CallToArms.png",
        Carnival = ROOT .. "Holiday-EU\\OneWoW-Crest-Carnival.png",
        ChildrensDay = ROOT .. "Holiday-ASIA\\OneWoW-Crest-ChildrensDay.png",
        ChildrensWeek = ROOT .. "Holiday-WoW\\OneWoW-Crest-ChildrensWeek.png",
        ChinaNationalDay = ROOT .. "Holiday-ASIA\\OneWoW-Crest-ChinaNationalDay.png",
        ChineseNewYear = ROOT .. "Holiday-ASIA\\OneWoW-Crest-ChineseNewYear.png",
        Christmas = ROOT .. "Crests-Other\\OneWoW-Crest-Christmas.png",
        Chuseok = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Chuseok.png",
        CincoDeMayo = ROOT .. "Holiday-US\\OneWoW-Crest-CincoDeMayo.png",
        CollectorsBounty = ROOT .. "Holiday-WoW\\OneWoW-Crest-CollectorsBounty.png",
        ColumbusDay = ROOT .. "Holiday-US\\OneWoW-Crest-ColumbusDay.png",
        CyberMonday = ROOT .. "Holiday-US\\OneWoW-Crest-CyberMonday.png",
        Dano = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Dano.png",
        DarkmoonFaire = ROOT .. "Holiday-WoW\\OneWoW-Crest-DarkmoonFaire.png",
        DarkspearDash = ROOT .. "Holiday-WoW\\OneWoW-Crest-DarkspearDash.png",
        DayOfTheDead = ROOT .. "Holiday-WoW\\OneWoW-Crest-DayOfTheDead.png",
        DelvesBonus = ROOT .. "Holiday-WoW\\OneWoW-Crest-DelvesBonus.png",
        DiaDeLosMuertos = ROOT .. "Holiday-US\\OneWoW-Crest-DiaDeLosMuertos.png",
        Diwali = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Diwali.png",
        Dongji = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Dongji.png",
        DoubleNinth = ROOT .. "Holiday-ASIA\\OneWoW-Crest-DoubleNinth.png",
        DragonBoat = ROOT .. "Holiday-ASIA\\OneWoW-Crest-DragonBoat.png",
        DungeonEvent = ROOT .. "Holiday-WoW\\OneWoW-Crest-DungeonEvent.png",
        EarthDay = ROOT .. "Crests-Other\\OneWoW-Crest-EarthDay.png",
        Easter = ROOT .. "Crests-Other\\OneWoW-Crest-Easter.png",
        EasternKingdomsCup = ROOT .. "Holiday-WoW\\OneWoW-Crest-EasternKingdomsCup.png",
        EidAlAdha = ROOT .. "Crests-Other\\OneWoW-Crest-EidAlAdha.png",
        EidAlFitr = ROOT .. "Crests-Other\\OneWoW-Crest-EidAlFitr.png",
        Epiphany = ROOT .. "Holiday-EU\\OneWoW-Crest-Epiphany.png",
        EuropeDay = ROOT .. "Holiday-EU\\OneWoW-Crest-EuropeDay.png",
        FathersDay = ROOT .. "Holiday-US\\OneWoW-Crest-FathersDay.png",
        Fel = ROOT .. "Crests-Other\\OneWoW-Crest-Fel.png",
        FinlandIndependenceDay = ROOT .. "Holiday-EU\\OneWoW-Crest-FinlandIndependenceDay.png",
        Fire = ROOT .. "Crests-Other\\OneWoW-Crest-Fire.png",
        FireworksCelebration = ROOT .. "Holiday-WoW\\OneWoW-Crest-FireworksCelebration.png",
        FireworksSpectacular = ROOT .. "Holiday-WoW\\OneWoW-Crest-FireworksSpectacular.png",
        FishingExtravaganza = ROOT .. "Holiday-WoW\\OneWoW-Crest-FishingExtravaganza.png",
        FlagDay = ROOT .. "Holiday-US\\OneWoW-Crest-FlagDay.png",
        FreeTShirtDay = ROOT .. "Holiday-WoW\\OneWoW-Crest-FreeTShirtDay.png",
        Frost = ROOT .. "Crests-Other\\OneWoW-Crest-Frost.png",
        Gaecheonjeol = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Gaecheonjeol.png",
        GermanUnityDay = ROOT .. "Holiday-EU\\OneWoW-Crest-GermanUnityDay.png",
        GlowcapFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-GlowcapFestival.png",
        Gold = ROOT .. "Crests-Other\\OneWoW-Crest-Gold.png",
        GoldenWeek = ROOT .. "Holiday-ASIA\\OneWoW-Crest-GoldenWeek.png",
        GreatGnomereganRun = ROOT .. "Holiday-WoW\\OneWoW-Crest-GreatGnomereganRun.png",
        Green = ROOT .. "Crests-Other\\OneWoW-Crest-Green.png",
        GroundhogDay = ROOT .. "Holiday-US\\OneWoW-Crest-GroundhogDay.png",
        Gwangbokjeol = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Gwangbokjeol.png",
        Halloween = ROOT .. "Crests-Other\\OneWoW-Crest-Halloween.png",
        HallowsEnd = ROOT .. "Holiday-WoW\\OneWoW-Crest-HallowsEnd.png",
        Hanami = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Hanami.png",
        Hangeul = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Hangeul.png",
        Hanukkah = ROOT .. "Crests-Other\\OneWoW-Crest-Hanukkah.png",
        HarvestFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-HarvestFestival.png",
        HatchingOfTheHippogryphs = ROOT .. "Holiday-WoW\\OneWoW-Crest-HatchingOfTheHippogryphs.png",
        Hinamatsuri = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Hinamatsuri.png",
        Hogmanay = ROOT .. "Holiday-EU\\OneWoW-Crest-Hogmanay.png",
        Holi = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Holi.png",
        Horde = ROOT .. "Crests-Other\\OneWoW-Crest-Horde.png",
        IndependenceDay = ROOT .. "Holiday-US\\OneWoW-Crest-IndependenceDay.png",
        IndigenousPeoplesDay = ROOT .. "Holiday-US\\OneWoW-Crest-IndigenousPeoplesDay.png",
        ItalyRepublicDay = ROOT .. "Holiday-EU\\OneWoW-Crest-ItalyRepublicDay.png",
        Jeheonjeol = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Jeheonjeol.png",
        JeongwolDaeboreum = ROOT .. "Holiday-ASIA\\OneWoW-Crest-JeongwolDaeboreum.png",
        Juneteenth = ROOT .. "Holiday-US\\OneWoW-Crest-Juneteenth.png",
        KalimdorCup = ROOT .. "Holiday-WoW\\OneWoW-Crest-KalimdorCup.png",
        KaluakFishingDerby = ROOT .. "Holiday-WoW\\OneWoW-Crest-KaluakFishingDerby.png",
        KingsDay = ROOT .. "Holiday-EU\\OneWoW-Crest-KingsDay.png",
        KirinTorTavernCrawl = ROOT .. "Holiday-WoW\\OneWoW-Crest-KirinTorTavernCrawl.png",
        KodomoNoHi = ROOT .. "Holiday-ASIA\\OneWoW-Crest-KodomoNoHi.png",
        Kwanzaa = ROOT .. "Crests-Other\\OneWoW-Crest-Kwanzaa.png",
        Labor = ROOT .. "Holiday-US\\OneWoW-Crest-Labor.png",
        LanternFestival = ROOT .. "Holiday-ASIA\\OneWoW-Crest-LanternFestival.png",
        LoveIsInTheAir = ROOT .. "Holiday-WoW\\OneWoW-Crest-LoveIsInTheAir.png",
        LoyKrathong = ROOT .. "Holiday-ASIA\\OneWoW-Crest-LoyKrathong.png",
        LuminousLuminaries = ROOT .. "Holiday-WoW\\OneWoW-Crest-LuminousLuminaries.png",
        LunarFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-LunarFestival.png",
        MLKDay = ROOT .. "Holiday-US\\OneWoW-Crest-MLKDay.png",
        MarchOfTheTadpoles = ROOT .. "Holiday-WoW\\OneWoW-Crest-MarchOfTheTadpoles.png",
        Martinmas = ROOT .. "Holiday-EU\\OneWoW-Crest-Martinmas.png",
        MayDay = ROOT .. "Holiday-EU\\OneWoW-Crest-MayDay.png",
        MemorialDay = ROOT .. "Holiday-US\\OneWoW-Crest-MemorialDay.png",
        MidAutumn = ROOT .. "Holiday-ASIA\\OneWoW-Crest-MidAutumn.png",
        Midsummer = ROOT .. "Holiday-EU\\OneWoW-Crest-Midsummer.png",
        MidsummerFireFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-MidsummerFireFestival.png",
        MoonkinFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-MoonkinFestival.png",
        MothersDay = ROOT .. "Holiday-US\\OneWoW-Crest-MothersDay.png",
        Neutral = ROOT .. "Crests-Other\\OneWoW-Crest-Neutral.png",
        NewYear = ROOT .. "Crests-Other\\OneWoW-Crest-NewYear.png",
        NewYearsEve = ROOT .. "Crests-Other\\OneWoW-Crest-NewYearsEve.png",
        Noblegarden = ROOT .. "Holiday-WoW\\OneWoW-Crest-Noblegarden.png",
        NorwayConstitutionDay = ROOT .. "Holiday-EU\\OneWoW-Crest-NorwayConstitutionDay.png",
        Obon = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Obon.png",
        Oktoberfest = ROOT .. "Holiday-EU\\OneWoW-Crest-Oktoberfest.png",
        PancakeDay = ROOT .. "Holiday-EU\\OneWoW-Crest-PancakeDay.png",
        Passover = ROOT .. "Crests-Other\\OneWoW-Crest-Passover.png",
        PatriotDay = ROOT .. "Holiday-US\\OneWoW-Crest-PatriotDay.png",
        Pentecost = ROOT .. "Holiday-EU\\OneWoW-Crest-Pentecost.png",
        PeonDay = ROOT .. "Holiday-WoW\\OneWoW-Crest-PeonDay.png",
        PeperoDay = ROOT .. "Holiday-ASIA\\OneWoW-Crest-PeperoDay.png",
        PetBattleBonus = ROOT .. "Holiday-WoW\\OneWoW-Crest-PetBattleBonus.png",
        PilgrimsBounty = ROOT .. "Holiday-WoW\\OneWoW-Crest-PilgrimsBounty.png",
        PiratesDay = ROOT .. "Holiday-WoW\\OneWoW-Crest-PiratesDay.png",
        Plunderstorm = ROOT .. "Holiday-WoW\\OneWoW-Crest-Plunderstorm.png",
        PolandConstitutionDay = ROOT .. "Holiday-EU\\OneWoW-Crest-PolandConstitutionDay.png",
        PolandIndependenceDay = ROOT .. "Holiday-EU\\OneWoW-Crest-PolandIndependenceDay.png",
        PresidentsDay = ROOT .. "Holiday-US\\OneWoW-Crest-PresidentsDay.png",
        Purple = ROOT .. "Crests-Other\\OneWoW-Crest-Purple.png",
        PvPBrawl = ROOT .. "Holiday-WoW\\OneWoW-Crest-PvPBrawl.png",
        Qingming = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Qingming.png",
        Qixi = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Qixi.png",
        RaidEvent = ROOT .. "Holiday-WoW\\OneWoW-Crest-RaidEvent.png",
        Ramadan = ROOT .. "Crests-Other\\OneWoW-Crest-Ramadan.png",
        Remembrance = ROOT .. "Holiday-EU\\OneWoW-Crest-Remembrance.png",
        RoshHashanah = ROOT .. "Crests-Other\\OneWoW-Crest-RoshHashanah.png",
        Samiljeol = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Samiljeol.png",
        SecretsOfAzeroth = ROOT .. "Holiday-WoW\\OneWoW-Crest-SecretsOfAzeroth.png",
        Seollal = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Seollal.png",
        Setsubun = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Setsubun.png",
        ShichiGoSan = ROOT .. "Holiday-ASIA\\OneWoW-Crest-ShichiGoSan.png",
        Shogatsu = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Shogatsu.png",
        Silver = ROOT .. "Crests-Other\\OneWoW-Crest-Silver.png",
        Songkran = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Songkran.png",
        SpainNationalDay = ROOT .. "Holiday-EU\\OneWoW-Crest-SpainNationalDay.png",
        SpiritOfCompetition = ROOT .. "Holiday-WoW\\OneWoW-Crest-SpiritOfCompetition.png",
        Spring = ROOT .. "Crests-Other\\OneWoW-Crest-Spring.png",
        SpringBalloonFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-SpringBalloonFestival.png",
        StAndrewsDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StAndrewsDay.png",
        StBrigidsDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StBrigidsDay.png",
        StDavidsDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StDavidsDay.png",
        StGeorgesDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StGeorgesDay.png",
        StLuciaDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StLuciaDay.png",
        StNicholasDay = ROOT .. "Holiday-EU\\OneWoW-Crest-StNicholasDay.png",
        StPatrick = ROOT .. "Crests-Other\\OneWoW-Crest-StPatrick.png",
        Summer = ROOT .. "Crests-Other\\OneWoW-Crest-Summer.png",
        SuperBowl = ROOT .. "Holiday-US\\OneWoW-Crest-SuperBowl.png",
        Tanabata = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Tanabata.png",
        Tet = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Tet.png",
        Thanksgiving = ROOT .. "Holiday-US\\OneWoW-Crest-Thanksgiving.png",
        ThousandBoatBash = ROOT .. "Holiday-WoW\\OneWoW-Crest-ThousandBoatBash.png",
        Timewalking = ROOT .. "Holiday-WoW\\OneWoW-Crest-Timewalking.png",
        TimewalkingBattleForAzeroth = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingBattleForAzeroth.png",
        TimewalkingCataclysm = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingCataclysm.png",
        TimewalkingDraenor = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingDraenor.png",
        TimewalkingLegion = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingLegion.png",
        TimewalkingNorthrend = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingNorthrend.png",
        TimewalkingOutland = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingOutland.png",
        TimewalkingPandaria = ROOT .. "Holiday-WoW\\OneWoW-Crest-TimewalkingPandaria.png",
        TrialOfStyle = ROOT .. "Holiday-WoW\\OneWoW-Crest-TrialOfStyle.png",
        Tsukimi = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Tsukimi.png",
        TurbulentTimeways = ROOT .. "Holiday-WoW\\OneWoW-Crest-TurbulentTimeways.png",
        UnGoroMadness = ROOT .. "Holiday-WoW\\OneWoW-Crest-UnGoroMadness.png",
        Valentine = ROOT .. "Crests-Other\\OneWoW-Crest-Valentine.png",
        Vesak = ROOT .. "Holiday-ASIA\\OneWoW-Crest-Vesak.png",
        VeteransDay = ROOT .. "Holiday-US\\OneWoW-Crest-VeteransDay.png",
        VolunteerGuardDay = ROOT .. "Holiday-WoW\\OneWoW-Crest-VolunteerGuardDay.png",
        WalpurgisNight = ROOT .. "Holiday-EU\\OneWoW-Crest-WalpurgisNight.png",
        WandererFestival = ROOT .. "Holiday-WoW\\OneWoW-Crest-WandererFestival.png",
        WelcomeToSanctuary = ROOT .. "Holiday-WoW\\OneWoW-Crest-WelcomeToSanctuary.png",
        WhiteDay = ROOT .. "Holiday-ASIA\\OneWoW-Crest-WhiteDay.png",
        WindsOfMysteriousFortune = ROOT .. "Holiday-WoW\\OneWoW-Crest-WindsOfMysteriousFortune.png",
        Winter = ROOT .. "Crests-Other\\OneWoW-Crest-Winter.png",
        WinterVeil = ROOT .. "Holiday-WoW\\OneWoW-Crest-WinterVeil.png",
        WoWAnniversary = ROOT .. "Holiday-WoW\\OneWoW-Crest-WoWAnniversary.png",
        WoWRemix = ROOT .. "Holiday-WoW\\OneWoW-Crest-WoWRemix.png",
        WorldQuestBonus = ROOT .. "Holiday-WoW\\OneWoW-Crest-WorldQuestBonus.png",
    },
    wow = {
        [62] = { crest = "FireworksSpectacular", priority = 55 }, -- Fireworks Spectacular
        [141] = { crest = "WinterVeil", priority = 70 }, -- Feast of Winter Veil
        [181] = { crest = "Noblegarden", priority = 70 }, -- Noblegarden
        [201] = { crest = "ChildrensWeek", priority = 70 }, -- Children's Week
        [283] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Alterac Valley
        [284] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Warsong Gulch
        [285] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Arathi Basin
        [321] = { crest = "HarvestFestival", priority = 70 }, -- Harvest Festival
        [324] = { crest = "HallowsEnd", priority = 70 }, -- Hallow's End
        [327] = { crest = "LunarFestival", priority = 70 }, -- Lunar Festival
        [335] = { crest = "LoveIsInTheAir", priority = 70 }, -- Love is in the Air
        [341] = { crest = "MidsummerFireFestival", priority = 70 }, -- Midsummer Fire Festival
        [353] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Eye of the Storm
        [372] = { crest = "Brewfest", priority = 70 }, -- Brewfest
        [398] = { crest = "PiratesDay", priority = 70 }, -- Pirates' Day
        [400] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Strand of the Ancients
        [404] = { crest = "PilgrimsBounty", priority = 70 }, -- Pilgrim's Bounty
        [409] = { crest = "DayOfTheDead", priority = 70 }, -- Day of the Dead
        [420] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Isle of Conquest
        [423] = { crest = "LoveIsInTheAir", priority = 70 }, -- Love is in the Air
        [424] = { crest = "KaluakFishingDerby", priority = 55 }, -- Kalu'ak Fishing Derby
        [435] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: The Battle for Gilneas
        [436] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Twin Peaks
        [467] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 7th Anniversary
        [479] = { crest = "DarkmoonFaire", priority = 70 }, -- Darkmoon Faire
        [484] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 8th Anniversary
        [488] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Silvershard Mines
        [489] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Temple of Kotmogu
        [490] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Alterac Valley
        [491] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Arathi Basin
        [492] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Eye of the Storm
        [493] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Isle of Conquest
        [494] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Silvershard Mines
        [495] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Strand of the Ancients
        [496] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Temple of Kotmogu
        [497] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: The Battle for Gilneas
        [498] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Twin Peaks
        [499] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Warsong Gulch
        [509] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 9th Anniversary
        [514] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 10th Anniversary
        [515] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Deepwind Gorge
        [516] = { crest = "CallToArms", priority = 40 }, -- Call to Arms: Deepwind Gorge
        [559] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [560] = { crest = "WorldQuestBonus", priority = 40 }, -- Apexis Bonus Event
        [561] = { crest = "ArenaSkirmishBonus", priority = 40 }, -- Arena Skirmish Bonus Event
        [562] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [563] = { crest = "CallToArms", priority = 40 }, -- Battleground Bonus Event
        [564] = { crest = "DungeonEvent", priority = 40 }, -- Draenor Dungeon Event
        [565] = { crest = "PetBattleBonus", priority = 40 }, -- Pet Battle Bonus Event
        [566] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 11th Anniversary
        [587] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [589] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 12th Anniversary
        [590] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's Anniversary
        [591] = { crest = "DungeonEvent", priority = 40 }, -- Legion Dungeon Event
        [592] = { crest = "WorldQuestBonus", priority = 40 }, -- World Quest Bonus Event
        [593] = { crest = "WorldQuestBonus", priority = 40 }, -- Apexis Bonus Event
        [594] = { crest = "WorldQuestBonus", priority = 40 }, -- Apexis Bonus Event
        [595] = { crest = "WorldQuestBonus", priority = 40 }, -- Apexis Bonus Event
        [596] = { crest = "DungeonEvent", priority = 40 }, -- Draenor Dungeon Event
        [597] = { crest = "DungeonEvent", priority = 40 }, -- Draenor Dungeon Event
        [598] = { crest = "DungeonEvent", priority = 40 }, -- Draenor Dungeon Event
        [599] = { crest = "PetBattleBonus", priority = 40 }, -- Pet Battle Bonus Event
        [600] = { crest = "PetBattleBonus", priority = 40 }, -- Pet Battle Bonus Event
        [601] = { crest = "PetBattleBonus", priority = 40 }, -- Pet Battle Bonus Event
        [602] = { crest = "CallToArms", priority = 40 }, -- Battleground Bonus Event
        [603] = { crest = "CallToArms", priority = 40 }, -- Battleground Bonus Event
        [604] = { crest = "CallToArms", priority = 40 }, -- Battleground Bonus Event
        [605] = { crest = "DungeonEvent", priority = 40 }, -- Legion Dungeon Event
        [606] = { crest = "DungeonEvent", priority = 40 }, -- Legion Dungeon Event
        [607] = { crest = "DungeonEvent", priority = 40 }, -- Legion Dungeon Event
        [610] = { crest = "ArenaSkirmishBonus", priority = 40 }, -- Arena Skirmish Bonus Event
        [611] = { crest = "ArenaSkirmishBonus", priority = 40 }, -- Arena Skirmish Bonus Event
        [612] = { crest = "ArenaSkirmishBonus", priority = 40 }, -- Arena Skirmish Bonus Event
        [613] = { crest = "WorldQuestBonus", priority = 40 }, -- World Quest Bonus Event
        [614] = { crest = "WorldQuestBonus", priority = 40 }, -- World Quest Bonus Event
        [615] = { crest = "WorldQuestBonus", priority = 40 }, -- World Quest Bonus Event
        [616] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [617] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [618] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [622] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [623] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [624] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [628] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [629] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [630] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [634] = { crest = "HatchingOfTheHippogryphs", priority = 55 }, -- Hatching of the Hippogryphs
        [635] = { crest = "VolunteerGuardDay", priority = 55 }, -- Volunteer Guard Day
        [638] = { crest = "CallOfTheScarab", priority = 55 }, -- Call of the Scarab
        [642] = { crest = "ThousandBoatBash", priority = 55 }, -- Thousand Boat Bash
        [643] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [644] = { crest = "UnGoroMadness", priority = 55 }, -- Un'Goro Madness
        [645] = { crest = "SpringBalloonFestival", priority = 55 }, -- Spring Balloon Festival
        [646] = { crest = "KirinTorTavernCrawl", priority = 55 }, -- Kirin Tor Tavern Crawl
        [647] = { crest = "MarchOfTheTadpoles", priority = 55 }, -- March of the Tadpoles
        [648] = { crest = "GlowcapFestival", priority = 55 }, -- Glowcap Festival
        [652] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [654] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [656] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [658] = { crest = "FireworksCelebration", priority = 55 }, -- Fireworks Celebration
        [659] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Gravity Lapse
        [660] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Southshore vs. Tarren Mill
        [662] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Southshore vs. Tarren Mill
        [663] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Gravity Lapse
        [664] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Warsong Scramble
        [666] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Arathi Blizzard
        [667] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Packed House
        [669] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Southshore vs. Tarren Mill
        [670] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Gravity Lapse
        [671] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Warsong Scramble
        [673] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Arathi Blizzard
        [674] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Packed House
        [676] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Southshore vs. Tarren Mill
        [677] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Gravity Lapse
        [678] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Warsong Scramble
        [680] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Arathi Blizzard
        [681] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Packed House
        [683] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Southshore vs. Tarren Mill
        [684] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Gravity Lapse
        [685] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Warsong Scramble
        [687] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Arathi Blizzard
        [688] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Packed House
        [691] = { crest = "TrialOfStyle", priority = 55 }, -- Trial of Style
        [692] = { crest = "AuctionHouseDanceParty", priority = 55 }, -- Auction House Dance Party
        [693] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 13th Anniversary
        [694] = { crest = "MoonkinFestival", priority = 55 }, -- Moonkin Festival
        [696] = { crest = "GreatGnomereganRun", priority = 55 }, -- The Great Gnomeregan Run
        [701] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Packed House
        [702] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deep Six
        [704] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deep Six
        [705] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deep Six
        [706] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deep Six
        [710] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [711] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [712] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [713] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [714] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [715] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [716] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [717] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [718] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [719] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [720] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [721] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [722] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [723] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [724] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [725] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [726] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [727] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [728] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [729] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [730] = { crest = "RaidEvent", priority = 40 }, -- Tomb of Sargeras
        [736] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deep Six
        [737] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Arathi Blizzard
        [756] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [757] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [758] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [759] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [760] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [761] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [762] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [763] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [764] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [765] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [766] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [767] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [768] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [769] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [770] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [771] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [772] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [773] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [774] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [775] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [776] = { crest = "RaidEvent", priority = 40 }, -- Antorus, the Burning Throne
        [807] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 14th Anniversary
        [808] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 15th Anniversary
        [920] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [921] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [922] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [923] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [924] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [925] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [926] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [927] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [928] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [929] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [930] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [931] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [932] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [933] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [934] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [935] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [936] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [938] = { crest = "DungeonEvent", priority = 40 }, -- Battle for Azeroth Dungeon Event
        [939] = { crest = "DungeonEvent", priority = 40 }, -- Battle for Azeroth Dungeon Event
        [940] = { crest = "DungeonEvent", priority = 40 }, -- Battle for Azeroth Dungeon Event
        [941] = { crest = "DungeonEvent", priority = 40 }, -- Battle for Azeroth Dungeon Event
        [979] = { crest = "RaidEvent", priority = 40 }, -- Uldir
        [1025] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1026] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1027] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1028] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1029] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1030] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1031] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1032] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1033] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1034] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1035] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1036] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1037] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1038] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1039] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1040] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1041] = { crest = "RaidEvent", priority = 40 }, -- Battle of Dazar'alor
        [1047] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Cooking Impossible
        [1048] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Cooking Impossible
        [1049] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Cooking Impossible
        [1050] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Cooking Impossible
        [1051] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Cooking Impossible
        [1052] = { crest = "WandererFestival", priority = 55 }, -- Wanderer's Festival
        [1053] = { crest = "FreeTShirtDay", priority = 55 }, -- Free T-Shirt Day
        [1054] = { crest = "LuminousLuminaries", priority = 55 }, -- Luminous Luminaries
        [1056] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1062] = { crest = "LuminousLuminaries", priority = 55 }, -- Luminous Luminaries
        [1063] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1065] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1068] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1069] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1070] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1071] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1072] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1073] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1074] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1075] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1076] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1077] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1078] = { crest = "RaidEvent", priority = 40 }, -- Crucible of Storms
        [1098] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1099] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1100] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1101] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1102] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1103] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1104] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1105] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1106] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1107] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1108] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1109] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1110] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1111] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1112] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1113] = { crest = "RaidEvent", priority = 40 }, -- The Eternal Palace
        [1120] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Classic Ashran
        [1121] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Classic Ashran
        [1122] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Classic Ashran
        [1123] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Classic Ashran
        [1124] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Classic Ashran
        [1140] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1141] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1142] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1143] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1144] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1145] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1146] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1147] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1148] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1149] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1150] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1151] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1152] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1153] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1154] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1155] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1156] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1157] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1158] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1159] = { crest = "RaidEvent", priority = 40 }, -- Ny'alotha, the Waking City
        [1166] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Temple of Hotmogu
        [1167] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Temple of Hotmogu
        [1168] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Temple of Hotmogu
        [1169] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Temple of Hotmogu
        [1170] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Temple of Hotmogu
        [1181] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 16th Anniversary
        [1194] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1195] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1196] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1197] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1198] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1199] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1200] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1201] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1202] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1203] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1204] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1205] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1206] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1207] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1208] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1209] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1210] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1211] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1212] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1213] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1214] = { crest = "RaidEvent", priority = 40 }, -- Torghast: Beasts of Prodigum
        [1215] = { crest = "RaidEvent", priority = 40 }, -- Torghast: Unbridled Darkness
        [1216] = { crest = "RaidEvent", priority = 40 }, -- Torghast: Chorus of Dead Souls
        [1217] = { crest = "DungeonEvent", priority = 40 }, -- Shadowlands Dungeon Event
        [1218] = { crest = "DungeonEvent", priority = 40 }, -- Shadowlands Dungeon Event
        [1219] = { crest = "DungeonEvent", priority = 40 }, -- Shadowlands Dungeon Event
        [1220] = { crest = "DungeonEvent", priority = 40 }, -- Shadowlands Dungeon Event
        [1221] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Warsong Scramble
        [1222] = { crest = "RaidEvent", priority = 40 }, -- Castle Nathria
        [1225] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 17th Anniversary
        [1226] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1227] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1228] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1229] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1230] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1232] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1233] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1234] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Comp Stomp
        [1235] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Comp Stomp
        [1236] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Comp Stomp
        [1237] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Comp Stomp
        [1238] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Comp Stomp
        [1239] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deepwind Dunk
        [1240] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deepwind Dunk
        [1241] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deepwind Dunk
        [1242] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deepwind Dunk
        [1243] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Deepwind Dunk
        [1244] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1245] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1246] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1247] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1248] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1249] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1250] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1251] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1252] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1253] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1254] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1255] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1256] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1257] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1258] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1259] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1260] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1261] = { crest = "RaidEvent", priority = 40 }, -- Sanctum of Domination
        [1262] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 18th Anniversary
        [1263] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1265] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1267] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1269] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1271] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1273] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1275] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1277] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1287] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1288] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1289] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1290] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1291] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1292] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1293] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1294] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1295] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1296] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1297] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1298] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1299] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1300] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1301] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1302] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1303] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1304] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1305] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1306] = { crest = "RaidEvent", priority = 40 }, -- Sepulcher of the First Ones
        [1307] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Solo Shuffle
        [1308] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Solo Shuffle
        [1309] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Solo Shuffle
        [1310] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Solo Shuffle
        [1311] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Solo Shuffle
        [1312] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Shado-Pan Showdown
        [1315] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Castle Nathria
        [1316] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sanctum of Domination
        [1317] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sepulcher of the First Ones
        [1325] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Castle Nathria
        [1326] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Castle Nathria
        [1327] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Castle Nathria
        [1328] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sanctum of Domination
        [1329] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sanctum of Domination
        [1330] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sanctum of Domination
        [1331] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sepulcher of the First Ones
        [1332] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sepulcher of the First Ones
        [1333] = { crest = "RaidEvent", priority = 40 }, -- Fated Raids: Sepulcher of the First Ones
        [1335] = { crest = "DungeonEvent", priority = 40 }, -- Dragonflight Dungeon Event
        [1336] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1337] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1338] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1339] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1340] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1341] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1342] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1343] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1344] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1345] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1346] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1347] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1348] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1349] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1350] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1351] = { crest = "RaidEvent", priority = 40 }, -- Vault of the Incarnates
        [1352] = { crest = "DungeonEvent", priority = 40 }, -- Dragonflight Dungeon Event
        [1353] = { crest = "DungeonEvent", priority = 40 }, -- Dragonflight Dungeon Event
        [1354] = { crest = "DungeonEvent", priority = 40 }, -- Dragonflight Dungeon Event
        [1355] = { crest = "WoWAnniversary", priority = 70 }, -- Dragonflight
        [1356] = { crest = "WoWAnniversary", priority = 70 }, -- Dragonflight
        [1357] = { crest = "WoWAnniversary", priority = 70 }, -- Dragonflight
        [1358] = { crest = "WoWAnniversary", priority = 70 }, -- Dragonflight
        [1361] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1362] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1363] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1364] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1365] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1366] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1367] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1368] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1369] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1370] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1371] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1372] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1373] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1374] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1375] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1376] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1377] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1378] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1379] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1380] = { crest = "RaidEvent", priority = 40 }, -- Aberrus, the Shadowed Crucible
        [1382] = { crest = "CollectorsBounty", priority = 40 }, -- A Greedy Emissary
        [1383] = { crest = "WelcomeToSanctuary", priority = 55 }, -- Welcome to Sanctuary
        [1395] = { crest = "KalimdorCup", priority = 55 }, -- Kalimdor Cup
        [1396] = { crest = "SecretsOfAzeroth", priority = 55 }, -- Secrets of Azeroth
        [1397] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 19th Anniversary
        [1398] = { crest = "SecretsOfAzeroth", priority = 55 }, -- Secrets of Azeroth
        [1399] = { crest = "SecretsOfAzeroth", priority = 55 }, -- Secrets of Azeroth
        [1400] = { crest = "EasternKingdomsCup", priority = 55 }, -- Eastern Kingdoms Cup
        [1405] = { crest = "HallowsEnd", priority = 70 }, -- Hallow's End
        [1407] = { crest = "KalimdorCup", priority = 55 }, -- Outland Cup
        [1408] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Battleground Blitz
        [1425] = { crest = "TurbulentTimeways", priority = 55 }, -- Turbulent Timeways
        [1429] = { crest = "EasternKingdomsCup", priority = 55 }, -- Northrend Cup
        [1432] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1433] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1434] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1435] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1436] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1437] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1438] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1439] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1440] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1441] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1442] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1443] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1444] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1445] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1446] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1447] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1448] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1449] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1450] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1451] = { crest = "RaidEvent", priority = 40 }, -- Amirdrassil, the Dream's Hope
        [1452] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Battleground Blitz
        [1453] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Battleground Blitz
        [1454] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Battleground Blitz
        [1455] = { crest = "PvPBrawl", priority = 40 }, -- PvP Brawl: Battleground Blitz
        [1458] = { crest = "TurbulentTimeways", priority = 55 }, -- Turbulent Timeways
        [1459] = { crest = "TurbulentTimeways", priority = 55 }, -- Turbulent Timeways
        [1460] = { crest = "TurbulentTimeways", priority = 55 }, -- Turbulent Timeways
        [1462] = { crest = "Anniversary", priority = 55 }, -- Hearthstone's 10th Anniversary
        [1495] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1496] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1497] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1500] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1501] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 21st Anniversary
        [1502] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1503] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1507] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1508] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1509] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1514] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1515] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1516] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1525] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Mists of Pandaria
        [1526] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1527] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1528] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1529] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1530] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1531] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1532] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1533] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1534] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1535] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1536] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1537] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1538] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1539] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1540] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1541] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1558] = { crest = "DungeonEvent", priority = 40 }, -- The War Within Dungeon Event
        [1559] = { crest = "DelvesBonus", priority = 40 }, -- Delves Bonus Event
        [1560] = { crest = "DelvesBonus", priority = 40 }, -- Delves Bonus Event
        [1561] = { crest = "DelvesBonus", priority = 40 }, -- Delves Bonus Event
        [1562] = { crest = "DelvesBonus", priority = 40 }, -- Delves Bonus Event
        [1563] = { crest = "DungeonEvent", priority = 40 }, -- The War Within Dungeon Event
        [1564] = { crest = "DungeonEvent", priority = 40 }, -- The War Within Dungeon Event
        [1565] = { crest = "DungeonEvent", priority = 40 }, -- The War Within Dungeon Event
        [1566] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1567] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1568] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1569] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1570] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1571] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1572] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1573] = { crest = "RaidEvent", priority = 40 }, -- Nerub-ar Palace
        [1578] = { crest = "Anniversary", priority = 55 }, -- Hearthstone's 10th Anniversary
        [1583] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1584] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1585] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1587] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's Anniversary
        [1588] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's Anniversary
        [1589] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's Anniversary
        [1590] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's Anniversary
        [1592] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1593] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1594] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1595] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 20th Anniversary
        [1599] = { crest = "PvPBrawl", priority = 40 }, -- Dastardly Duos
        [1601] = { crest = "Plunderstorm", priority = 70 }, -- Plunderstorm
        [1605] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1606] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1607] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1608] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1609] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1610] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1611] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1612] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1613] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1614] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1615] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1616] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1617] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1618] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1619] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1620] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1621] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1622] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1623] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1624] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1625] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1626] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1627] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1628] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1629] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1630] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1631] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1632] = { crest = "RaidEvent", priority = 40 }, -- Liberation of Undermine
        [1633] = { crest = "Plunderstorm", priority = 70 }, -- Plunderstorm
        [1634] = { crest = "Plunderstorm", priority = 70 }, -- Plunderstorm
        [1635] = { crest = "Plunderstorm", priority = 70 }, -- Plunderstorm
        [1636] = { crest = "WindsOfMysteriousFortune", priority = 55 }, -- Winds of Mysterious Fortune
        [1637] = { crest = "RaidEvent", priority = 40 }, -- Horrific Visions Revisited
        [1638] = { crest = "RaidEvent", priority = 40 }, -- Horrific Visions Revisited
        [1639] = { crest = "RaidEvent", priority = 40 }, -- Horrific Visions Revisited
        [1640] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1641] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1642] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1643] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1644] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1645] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1646] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1647] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1648] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1649] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1650] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1651] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1652] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1653] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1654] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1655] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1656] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1657] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1658] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1659] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1660] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1666] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1667] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1668] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1669] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1670] = { crest = "WindsOfMysteriousFortune", priority = 55 }, -- Winds of Mysterious Fortune
        [1671] = { crest = "WindsOfMysteriousFortune", priority = 55 }, -- Winds of Mysterious Fortune
        [1672] = { crest = "WindsOfMysteriousFortune", priority = 55 }, -- Winds of Mysterious Fortune
        [1673] = { crest = "PvPBrawl", priority = 40 }, -- Dastardly Duos
        [1674] = { crest = "CollectorsBounty", priority = 40 }, -- Collector's Bounty
        [1679] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1680] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1681] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1682] = { crest = "RaidEvent", priority = 40 }, -- Manaforge Omega
        [1683] = { crest = "WindsOfMysteriousFortune", priority = 55 }, -- Winds of Mysterious Fortune
        [1688] = { crest = "CollectorsBounty", priority = 40 }, -- A Greedy Emissary
        [1689] = { crest = "PvPBrawl", priority = 40 }, -- Dastardly Duos
        [1691] = { crest = "CollectorsBounty", priority = 40 }, -- A Greedy Emissary
        [1692] = { crest = "CollectorsBounty", priority = 40 }, -- A Greedy Emissary
        [1693] = { crest = "CollectorsBounty", priority = 40 }, -- A Greedy Emissary
        [1694] = { crest = "CollectorsBounty", priority = 40 }, -- Collector's Bounty
        [1695] = { crest = "CollectorsBounty", priority = 40 }, -- Collector's Bounty
        [1696] = { crest = "CollectorsBounty", priority = 40 }, -- Collector's Bounty
        [1697] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1698] = { crest = "DelvesBonus", priority = 40 }, -- Overcharged Delves
        [1699] = { crest = "DelvesBonus", priority = 40 }, -- Overcharged Delves
        [1700] = { crest = "DelvesBonus", priority = 40 }, -- Overcharged Delves
        [1703] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1705] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1707] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1709] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1719] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1720] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1721] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1722] = { crest = "Timewalking", priority = 40 }, -- Timewalking Dungeon Event
        [1735] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1737] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1738] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1739] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1740] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1742] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1743] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1745] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1746] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1747] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1748] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1750] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1751] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1753] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1754] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1755] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1757] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1758] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1759] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1761] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1762] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1763] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1764] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1766] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1771] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1773] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1774] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1775] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1777] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1778] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1779] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1780] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1782] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1783] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1785] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1786] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1787] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1789] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1790] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1793] = { crest = "DarkspearDash", priority = 55 }, -- Darkspear Dash
        [1802] = { crest = "DungeonEvent", priority = 40 }, -- Midnight Dungeon Event
        [1803] = { crest = "DungeonEvent", priority = 40 }, -- Midnight Dungeon Event
        [1804] = { crest = "DungeonEvent", priority = 40 }, -- Midnight Dungeon Event
        [1805] = { crest = "DungeonEvent", priority = 40 }, -- Midnight Dungeon Event
        [1807] = { crest = "WoWRemix", priority = 70 }, -- WoW Remix: Legion
        [1808] = { crest = "WoWAnniversary", priority = 70 }, -- WoW's 22nd Anniversary
        [1809] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1810] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1811] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1812] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1813] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1814] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1815] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1816] = { crest = "RaidEvent", priority = 40 }, -- The Dreamrift
        [1817] = { crest = "RaidEvent", priority = 40 }, -- The Voidspire
        [1818] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1819] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1820] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1821] = { crest = "RaidEvent", priority = 40 }, -- March on Quel'Danas
        [1836] = { crest = "RaidEvent", priority = 40 }, -- Sporefall
        [1837] = { crest = "RaidEvent", priority = 40 }, -- Sporefall
        [1838] = { crest = "RaidEvent", priority = 40 }, -- Sporefall
        [1839] = { crest = "RaidEvent", priority = 40 }, -- Sporefall
        [1844] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1845] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1846] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1847] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1848] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1849] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1850] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1851] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1852] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1853] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1854] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1855] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1856] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1857] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1858] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1859] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1860] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1861] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1862] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1863] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1864] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1865] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1866] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1867] = { crest = "RaidEvent", priority = 40 }, -- The Venomous Abyss
        [1872] = { crest = "RaidEvent", priority = 40 }, -- The Tidebound Grotto
        [1873] = { crest = "RaidEvent", priority = 40 }, -- The Tidebound Grotto
        [1874] = { crest = "RaidEvent", priority = 40 }, -- The Tidebound Grotto
        [1875] = { crest = "RaidEvent", priority = 40 }, -- The Tidebound Grotto
        [1880] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1881] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1882] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1883] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1884] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1885] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1886] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1887] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1888] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1889] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1890] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
        [1891] = { crest = "RaidEvent", priority = 40 }, -- The Unbinding of Kith'ix
    },
    timewalkingTex = {
        [1129672] = "TimewalkingOutland",
        [1129673] = "TimewalkingOutland",
        [1129674] = "TimewalkingOutland",
        [1129681] = "TimewalkingDraenor",
        [1129682] = "TimewalkingDraenor",
        [1129683] = "TimewalkingDraenor",
        [1129684] = "TimewalkingNorthrend",
        [1129685] = "TimewalkingNorthrend",
        [1129686] = "TimewalkingNorthrend",
        [1304686] = "TimewalkingCataclysm",
        [1304687] = "TimewalkingCataclysm",
        [1304688] = "TimewalkingCataclysm",
        [1467045] = "TimewalkingLegion",
        [1467046] = "TimewalkingLegion",
        [1467047] = "TimewalkingLegion",
        [1530588] = "TimewalkingPandaria",
        [1530589] = "TimewalkingPandaria",
        [1530590] = "TimewalkingPandaria",
        [2185211] = "TimewalkingBattleForAzeroth",
        [2185212] = "TimewalkingBattleForAzeroth",
        [3817200] = "Timewalking",
        [3817202] = "Timewalking",
        [4868795] = "Timewalking",
        [4868796] = "Timewalking",
        [5916812] = "Timewalking",
        [5916813] = "Timewalking",
        [6006157] = "Timewalking",
        [6006158] = "Timewalking",
        [6006159] = "Timewalking",
        [7705674] = "Timewalking",
        [7705675] = "Timewalking",
    },
    real = {
        { crest = "NewYear", regions = "us,eu,asia", kind = "md", priority = 100, month = 1, day = 1 },
        { crest = "NewYearsEve", regions = "us,eu,asia", kind = "md", priority = 100, month = 12, day = 31 },
        { crest = "Valentine", regions = "us,eu,asia", kind = "md", priority = 100, month = 2, day = 14 },
        { crest = "StPatrick", regions = "us,eu", kind = "md", priority = 100, month = 3, day = 17 },
        { crest = "AprilFools", regions = "us,eu,asia", kind = "md", priority = 90, month = 4, day = 1 },
        { crest = "EarthDay", regions = "us,eu,asia", kind = "md", priority = 90, month = 4, day = 22 },
        { crest = "Halloween", regions = "us,eu", kind = "md", priority = 100, month = 10, day = 31 },
        { crest = "Christmas", regions = "us,eu,asia", kind = "md", priority = 110, month = 12, day = 25 },
        { crest = "Easter", regions = "us,eu", kind = "easter", priority = 100, offset = 0 },
        { crest = "PancakeDay", regions = "eu", kind = "easter", priority = 95, offset = -47 },
        { crest = "Carnival", regions = "eu", kind = "easter", priority = 80, offset = -47, span = 5 },
        { crest = "Ascension", regions = "eu", kind = "easter", priority = 90, offset = 39 },
        { crest = "Pentecost", regions = "eu", kind = "easter", priority = 90, offset = 49 },
        { crest = "PiratesDay", regions = "us,eu,asia", kind = "md", priority = 85, month = 9, day = 19 },
        { crest = "PeonDay", regions = "us,eu,asia", kind = "md", priority = 85, month = 11, day = 30 },
        { crest = "Anniversary", regions = "us,eu,asia", kind = "md", priority = 80, month = 11, day = 23 },
        { crest = "Birthday", regions = "us,eu,asia", kind = "md", priority = 40, month = 1, day = 2 },
        { crest = "Spring", regions = "us,eu,asia", kind = "md", priority = 25, month = 3, day = 1 },
        { crest = "Summer", regions = "us,eu,asia", kind = "md", priority = 25, month = 6, day = 1 },
        { crest = "Autumn", regions = "us,eu,asia", kind = "md", priority = 25, month = 9, day = 1 },
        { crest = "Winter", regions = "us,eu,asia", kind = "md", priority = 25, month = 12, day = 1 },
        { crest = "Kwanzaa", regions = "us", kind = "range", priority = 85, month = 12, day = 26, endMonth = 1, endDay = 1 },
        { crest = "BlizzCon", regions = "us,eu,asia", kind = "range", priority = 35, month = 9, day = 1, endMonth = 11, endDay = 15 },
        { crest = "MLKDay", regions = "us", kind = "nth", priority = 95, month = 1, weekday = 2, n = 3 },
        { crest = "GroundhogDay", regions = "us", kind = "md", priority = 90, month = 2, day = 2 },
        { crest = "SuperBowl", regions = "us", kind = "superbowl", priority = 95 },
        { crest = "PresidentsDay", regions = "us", kind = "nth", priority = 95, month = 2, weekday = 2, n = 3 },
        { crest = "ArborDay", regions = "us", kind = "nth", priority = 85, month = 4, weekday = 6, n = 5, last = true },
        { crest = "CincoDeMayo", regions = "us", kind = "md", priority = 90, month = 5, day = 5 },
        { crest = "MothersDay", regions = "us", kind = "nth", priority = 95, month = 5, weekday = 1, n = 2 },
        { crest = "MemorialDay", regions = "us", kind = "nth", priority = 95, month = 5, weekday = 2, n = 5, last = true },
        { crest = "FlagDay", regions = "us", kind = "md", priority = 90, month = 6, day = 14 },
        { crest = "FathersDay", regions = "us", kind = "nth", priority = 95, month = 6, weekday = 1, n = 3 },
        { crest = "Juneteenth", regions = "us", kind = "md", priority = 95, month = 6, day = 19 },
        { crest = "IndependenceDay", regions = "us", kind = "md", priority = 100, month = 7, day = 4 },
        { crest = "Labor", regions = "us", kind = "nth", priority = 95, month = 9, weekday = 2, n = 1 },
        { crest = "PatriotDay", regions = "us", kind = "md", priority = 90, month = 9, day = 11 },
        { crest = "ColumbusDay", regions = "us", kind = "nth", priority = 85, month = 10, weekday = 2, n = 2 },
        { crest = "IndigenousPeoplesDay", regions = "us", kind = "nth", priority = 90, month = 10, weekday = 2, n = 2 },
        { crest = "DiaDeLosMuertos", regions = "us", kind = "range", priority = 95, month = 11, day = 1, endMonth = 11, endDay = 2 },
        { crest = "VeteransDay", regions = "us", kind = "md", priority = 95, month = 11, day = 11 },
        { crest = "Thanksgiving", regions = "us", kind = "nth", priority = 100, month = 11, weekday = 5, n = 4 },
        { crest = "BlackFriday", regions = "us", kind = "nth", priority = 90, month = 11, weekday = 5, n = 4, offset = 1 },
        { crest = "CyberMonday", regions = "us", kind = "nth", priority = 85, month = 11, weekday = 5, n = 4, offset = 4 },
        { crest = "Epiphany", regions = "eu", kind = "md", priority = 90, month = 1, day = 6 },
        { crest = "BurnsNight", regions = "eu", kind = "md", priority = 85, month = 1, day = 25 },
        { crest = "StBrigidsDay", regions = "eu", kind = "md", priority = 85, month = 2, day = 1 },
        { crest = "StDavidsDay", regions = "eu", kind = "md", priority = 85, month = 3, day = 1 },
        { crest = "StGeorgesDay", regions = "eu", kind = "md", priority = 85, month = 4, day = 23 },
        { crest = "KingsDay", regions = "eu", kind = "md", priority = 90, month = 4, day = 27 },
        { crest = "WalpurgisNight", regions = "eu", kind = "md", priority = 90, month = 4, day = 30 },
        { crest = "MayDay", regions = "eu", kind = "md", priority = 95, month = 5, day = 1 },
        { crest = "EuropeDay", regions = "eu", kind = "md", priority = 90, month = 5, day = 9 },
        { crest = "NorwayConstitutionDay", regions = "eu", kind = "md", priority = 90, month = 5, day = 17 },
        { crest = "PolandConstitutionDay", regions = "eu", kind = "md", priority = 85, month = 5, day = 3 },
        { crest = "ItalyRepublicDay", regions = "eu", kind = "md", priority = 85, month = 6, day = 2 },
        { crest = "Midsummer", regions = "eu", kind = "range", priority = 90, month = 6, day = 20, endMonth = 6, endDay = 26 },
        { crest = "BastilleDay", regions = "eu", kind = "md", priority = 95, month = 7, day = 14 },
        { crest = "Assumption", regions = "eu", kind = "md", priority = 90, month = 8, day = 15 },
        { crest = "Oktoberfest", regions = "eu,us", kind = "range", priority = 85, month = 9, day = 16, endMonth = 10, endDay = 3 },
        { crest = "GermanUnityDay", regions = "eu", kind = "md", priority = 90, month = 10, day = 3 },
        { crest = "SpainNationalDay", regions = "eu", kind = "md", priority = 90, month = 10, day = 12 },
        { crest = "AllSaintsDay", regions = "eu", kind = "md", priority = 90, month = 11, day = 1 },
        { crest = "BonfireNight", regions = "eu", kind = "md", priority = 95, month = 11, day = 5 },
        { crest = "PolandIndependenceDay", regions = "eu", kind = "md", priority = 90, month = 11, day = 11 },
        { crest = "Remembrance", regions = "eu", kind = "md", priority = 95, month = 11, day = 11 },
        { crest = "Martinmas", regions = "eu", kind = "md", priority = 80, month = 11, day = 11 },
        { crest = "StAndrewsDay", regions = "eu", kind = "md", priority = 85, month = 11, day = 30 },
        { crest = "FinlandIndependenceDay", regions = "eu", kind = "md", priority = 90, month = 12, day = 6 },
        { crest = "StNicholasDay", regions = "eu", kind = "md", priority = 85, month = 12, day = 6 },
        { crest = "StLuciaDay", regions = "eu", kind = "md", priority = 90, month = 12, day = 13 },
        { crest = "BoxingDay", regions = "eu", kind = "md", priority = 100, month = 12, day = 26 },
        { crest = "Hogmanay", regions = "eu", kind = "md", priority = 95, month = 12, day = 31 },
        { crest = "MothersDay", regions = "eu", kind = "easter", priority = 90, offset = -21 },
        { crest = "FathersDay", regions = "eu", kind = "nth", priority = 90, month = 6, weekday = 1, n = 3 },
        { crest = "Shogatsu", regions = "asia", kind = "range", priority = 100, month = 1, day = 1, endMonth = 1, endDay = 3 },
        { crest = "Seollal", regions = "asia", kind = "lunar", priority = 105, span = 3, key = "cny" },
        { crest = "ChineseNewYear", regions = "asia,us,eu", kind = "lunar", priority = 100, span = 3, key = "cny" },
        { crest = "Tet", regions = "asia", kind = "lunar", priority = 95, span = 3, key = "cny" },
        { crest = "LanternFestival", regions = "asia", kind = "lunar", priority = 95, key = "lantern" },
        { crest = "JeongwolDaeboreum", regions = "asia", kind = "lunar", priority = 90, key = "lantern" },
        { crest = "Setsubun", regions = "asia", kind = "md", priority = 90, month = 2, day = 3 },
        { crest = "BlackDay", regions = "asia", kind = "md", priority = 85, month = 4, day = 14 },
        { crest = "Samiljeol", regions = "asia", kind = "md", priority = 90, month = 3, day = 1 },
        { crest = "Hinamatsuri", regions = "asia", kind = "md", priority = 90, month = 3, day = 3 },
        { crest = "WhiteDay", regions = "asia", kind = "md", priority = 95, month = 3, day = 14 },
        { crest = "Qingming", regions = "asia", kind = "qingming", priority = 90 },
        { crest = "Songkran", regions = "asia", kind = "range", priority = 95, month = 4, day = 13, endMonth = 4, endDay = 15 },
        { crest = "Hanami", regions = "asia", kind = "range", priority = 80, month = 3, day = 20, endMonth = 4, endDay = 10 },
        { crest = "KodomoNoHi", regions = "asia", kind = "md", priority = 90, month = 5, day = 5 },
        { crest = "ChildrensDay", regions = "asia", kind = "md", priority = 85, month = 5, day = 5 },
        { crest = "BuddhasBirthday", regions = "asia", kind = "lunar", priority = 90, key = "vesak" },
        { crest = "Vesak", regions = "asia", kind = "lunar", priority = 90, key = "vesak" },
        { crest = "Dano", regions = "asia", kind = "lunar", priority = 85, key = "dano" },
        { crest = "DragonBoat", regions = "asia", kind = "lunar", priority = 95, key = "dragonboat" },
        { crest = "GoldenWeek", regions = "asia", kind = "range", priority = 85, month = 4, day = 29, endMonth = 5, endDay = 5 },
        { crest = "Holi", regions = "asia", kind = "lunar", priority = 90, key = "holi" },
        { crest = "Jeheonjeol", regions = "asia", kind = "md", priority = 85, month = 7, day = 17 },
        { crest = "Gwangbokjeol", regions = "asia", kind = "md", priority = 90, month = 8, day = 15 },
        { crest = "Obon", regions = "asia", kind = "range", priority = 90, month = 8, day = 13, endMonth = 8, endDay = 16 },
        { crest = "Tanabata", regions = "asia", kind = "md", priority = 90, month = 7, day = 7 },
        { crest = "Qixi", regions = "asia", kind = "lunar", priority = 90, key = "qixi" },
        { crest = "MidAutumn", regions = "asia", kind = "lunar", priority = 95, key = "midautumn" },
        { crest = "Chuseok", regions = "asia", kind = "lunar", priority = 100, span = 3, key = "midautumn" },
        { crest = "Tsukimi", regions = "asia", kind = "lunar", priority = 85, key = "midautumn" },
        { crest = "DoubleNinth", regions = "asia", kind = "lunar", priority = 85, key = "doubleninth" },
        { crest = "Gaecheonjeol", regions = "asia", kind = "md", priority = 90, month = 10, day = 3 },
        { crest = "ChinaNationalDay", regions = "asia", kind = "range", priority = 95, month = 10, day = 1, endMonth = 10, endDay = 7 },
        { crest = "Hangeul", regions = "asia", kind = "md", priority = 90, month = 10, day = 9 },
        { crest = "Dongji", regions = "asia", kind = "md", priority = 85, month = 12, day = 22 },
        { crest = "PeperoDay", regions = "asia", kind = "md", priority = 90, month = 11, day = 11 },
        { crest = "ShichiGoSan", regions = "asia", kind = "md", priority = 85, month = 11, day = 15 },
        { crest = "LoyKrathong", regions = "asia", kind = "lunar", priority = 90, key = "loykrathong" },
        { crest = "Diwali", regions = "asia", kind = "lunar", priority = 95, span = 5, key = "diwali" },
        { crest = "Ramadan", regions = "us,eu,asia", kind = "lunar", priority = 70, span = 30, key = "ramadan" },
        { crest = "EidAlFitr", regions = "us,eu,asia", kind = "lunar", priority = 95, span = 3, key = "eidfitr" },
        { crest = "EidAlAdha", regions = "us,eu,asia", kind = "lunar", priority = 95, span = 4, key = "eidadha" },
        { crest = "Passover", regions = "us,eu", kind = "lunar", priority = 80, span = 8, key = "passover" },
        { crest = "RoshHashanah", regions = "us,eu", kind = "lunar", priority = 90, span = 2, key = "rosh" },
        { crest = "Hanukkah", regions = "us,eu", kind = "lunar", priority = 90, span = 8, key = "hanukkah" },
    },
    lunar = {
        cny = {
            [2024] = { month = 2, day = 10 },
            [2025] = { month = 1, day = 29 },
            [2026] = { month = 2, day = 17 },
            [2027] = { month = 2, day = 6 },
            [2028] = { month = 1, day = 26 },
            [2029] = { month = 2, day = 13 },
            [2030] = { month = 2, day = 3 },
            [2031] = { month = 1, day = 23 },
            [2032] = { month = 2, day = 11 },
            [2033] = { month = 1, day = 31 },
            [2034] = { month = 2, day = 19 },
            [2035] = { month = 2, day = 8 },
            [2036] = { month = 1, day = 28 },
        },
        lantern = {
            [2024] = { month = 2, day = 24 },
            [2025] = { month = 2, day = 12 },
            [2026] = { month = 3, day = 3 },
            [2027] = { month = 2, day = 20 },
            [2028] = { month = 2, day = 9 },
            [2029] = { month = 2, day = 27 },
            [2030] = { month = 2, day = 17 },
            [2031] = { month = 2, day = 6 },
            [2032] = { month = 2, day = 25 },
            [2033] = { month = 2, day = 14 },
            [2034] = { month = 3, day = 5 },
            [2035] = { month = 2, day = 22 },
            [2036] = { month = 2, day = 11 },
        },
        vesak = {
            [2024] = { month = 5, day = 22 },
            [2025] = { month = 5, day = 12 },
            [2026] = { month = 5, day = 31 },
            [2027] = { month = 5, day = 20 },
            [2028] = { month = 5, day = 8 },
            [2029] = { month = 5, day = 27 },
            [2030] = { month = 5, day = 16 },
            [2031] = { month = 5, day = 6 },
            [2032] = { month = 5, day = 24 },
            [2033] = { month = 5, day = 13 },
            [2034] = { month = 5, day = 3 },
            [2035] = { month = 5, day = 22 },
            [2036] = { month = 5, day = 10 },
        },
        dano = {
            [2024] = { month = 6, day = 10 },
            [2025] = { month = 5, day = 31 },
            [2026] = { month = 6, day = 19 },
            [2027] = { month = 6, day = 9 },
            [2028] = { month = 5, day = 28 },
            [2029] = { month = 6, day = 16 },
            [2030] = { month = 6, day = 5 },
            [2031] = { month = 6, day = 24 },
            [2032] = { month = 6, day = 12 },
            [2033] = { month = 6, day = 1 },
            [2034] = { month = 6, day = 20 },
            [2035] = { month = 6, day = 10 },
            [2036] = { month = 5, day = 29 },
        },
        dragonboat = {
            [2024] = { month = 6, day = 10 },
            [2025] = { month = 5, day = 31 },
            [2026] = { month = 6, day = 19 },
            [2027] = { month = 6, day = 9 },
            [2028] = { month = 5, day = 28 },
            [2029] = { month = 6, day = 16 },
            [2030] = { month = 6, day = 5 },
            [2031] = { month = 6, day = 24 },
            [2032] = { month = 6, day = 12 },
            [2033] = { month = 6, day = 1 },
            [2034] = { month = 6, day = 20 },
            [2035] = { month = 6, day = 10 },
            [2036] = { month = 5, day = 29 },
        },
        holi = {
            [2024] = { month = 3, day = 25 },
            [2025] = { month = 3, day = 14 },
            [2026] = { month = 3, day = 3 },
            [2027] = { month = 3, day = 22 },
            [2028] = { month = 3, day = 11 },
            [2029] = { month = 3, day = 1 },
            [2030] = { month = 3, day = 20 },
            [2031] = { month = 3, day = 9 },
            [2032] = { month = 3, day = 27 },
            [2033] = { month = 3, day = 16 },
            [2034] = { month = 3, day = 5 },
            [2035] = { month = 3, day = 24 },
            [2036] = { month = 3, day = 12 },
        },
        qixi = {
            [2024] = { month = 8, day = 10 },
            [2025] = { month = 8, day = 29 },
            [2026] = { month = 8, day = 19 },
            [2027] = { month = 8, day = 8 },
            [2028] = { month = 8, day = 26 },
            [2029] = { month = 8, day = 16 },
            [2030] = { month = 8, day = 5 },
            [2031] = { month = 8, day = 24 },
            [2032] = { month = 8, day = 12 },
            [2033] = { month = 8, day = 1 },
            [2034] = { month = 8, day = 20 },
            [2035] = { month = 8, day = 10 },
            [2036] = { month = 8, day = 28 },
        },
        midautumn = {
            [2024] = { month = 9, day = 17 },
            [2025] = { month = 10, day = 6 },
            [2026] = { month = 9, day = 25 },
            [2027] = { month = 9, day = 15 },
            [2028] = { month = 10, day = 3 },
            [2029] = { month = 9, day = 22 },
            [2030] = { month = 9, day = 12 },
            [2031] = { month = 10, day = 1 },
            [2032] = { month = 9, day = 19 },
            [2033] = { month = 9, day = 8 },
            [2034] = { month = 9, day = 27 },
            [2035] = { month = 9, day = 16 },
            [2036] = { month = 10, day = 4 },
        },
        doubleninth = {
            [2024] = { month = 10, day = 11 },
            [2025] = { month = 10, day = 29 },
            [2026] = { month = 10, day = 18 },
            [2027] = { month = 10, day = 8 },
            [2028] = { month = 10, day = 26 },
            [2029] = { month = 10, day = 16 },
            [2030] = { month = 10, day = 5 },
            [2031] = { month = 10, day = 24 },
            [2032] = { month = 10, day = 12 },
            [2033] = { month = 10, day = 1 },
            [2034] = { month = 10, day = 20 },
            [2035] = { month = 10, day = 9 },
            [2036] = { month = 10, day = 27 },
        },
        loykrathong = {
            [2024] = { month = 11, day = 15 },
            [2025] = { month = 11, day = 5 },
            [2026] = { month = 11, day = 24 },
            [2027] = { month = 11, day = 14 },
            [2028] = { month = 11, day = 2 },
            [2029] = { month = 11, day = 21 },
            [2030] = { month = 11, day = 10 },
            [2031] = { month = 10, day = 31 },
            [2032] = { month = 11, day = 17 },
            [2033] = { month = 11, day = 6 },
            [2034] = { month = 11, day = 25 },
            [2035] = { month = 11, day = 15 },
            [2036] = { month = 11, day = 3 },
        },
        diwali = {
            [2024] = { month = 11, day = 1 },
            [2025] = { month = 10, day = 20 },
            [2026] = { month = 11, day = 8 },
            [2027] = { month = 10, day = 29 },
            [2028] = { month = 10, day = 17 },
            [2029] = { month = 11, day = 5 },
            [2030] = { month = 10, day = 26 },
            [2031] = { month = 11, day = 14 },
            [2032] = { month = 11, day = 2 },
            [2033] = { month = 10, day = 22 },
            [2034] = { month = 11, day = 10 },
            [2035] = { month = 10, day = 30 },
            [2036] = { month = 10, day = 19 },
        },
        ramadan = {
            [2024] = { month = 3, day = 11 },
            [2025] = { month = 3, day = 1 },
            [2026] = { month = 2, day = 18 },
            [2027] = { month = 2, day = 8 },
            [2028] = { month = 1, day = 28 },
            [2029] = { month = 1, day = 16 },
            [2030] = { month = 1, day = 6 },
            [2031] = { month = 12, day = 16 },
            [2032] = { month = 12, day = 4 },
            [2033] = { month = 11, day = 23 },
            [2034] = { month = 11, day = 13 },
            [2035] = { month = 11, day = 2 },
            [2036] = { month = 10, day = 21 },
        },
        eidfitr = {
            [2024] = { month = 4, day = 10 },
            [2025] = { month = 3, day = 31 },
            [2026] = { month = 3, day = 20 },
            [2027] = { month = 3, day = 10 },
            [2028] = { month = 2, day = 27 },
            [2029] = { month = 2, day = 15 },
            [2030] = { month = 2, day = 5 },
            [2031] = { month = 1, day = 25 },
            [2032] = { month = 1, day = 14 },
            [2033] = { month = 1, day = 3 },
            [2034] = { month = 12, day = 12 },
            [2035] = { month = 12, day = 2 },
            [2036] = { month = 11, day = 20 },
        },
        eidadha = {
            [2024] = { month = 6, day = 17 },
            [2025] = { month = 6, day = 7 },
            [2026] = { month = 5, day = 27 },
            [2027] = { month = 5, day = 17 },
            [2028] = { month = 5, day = 5 },
            [2029] = { month = 4, day = 24 },
            [2030] = { month = 4, day = 14 },
            [2031] = { month = 4, day = 3 },
            [2032] = { month = 3, day = 22 },
            [2033] = { month = 3, day = 12 },
            [2034] = { month = 3, day = 1 },
            [2035] = { month = 2, day = 19 },
            [2036] = { month = 2, day = 8 },
        },
        passover = {
            [2024] = { month = 4, day = 23 },
            [2025] = { month = 4, day = 13 },
            [2026] = { month = 4, day = 2 },
            [2027] = { month = 4, day = 22 },
            [2028] = { month = 4, day = 11 },
            [2029] = { month = 3, day = 31 },
            [2030] = { month = 4, day = 18 },
            [2031] = { month = 4, day = 8 },
            [2032] = { month = 3, day = 27 },
            [2033] = { month = 4, day = 14 },
            [2034] = { month = 4, day = 4 },
            [2035] = { month = 4, day = 24 },
            [2036] = { month = 4, day = 12 },
        },
        rosh = {
            [2024] = { month = 10, day = 3 },
            [2025] = { month = 9, day = 23 },
            [2026] = { month = 9, day = 12 },
            [2027] = { month = 10, day = 2 },
            [2028] = { month = 9, day = 21 },
            [2029] = { month = 9, day = 10 },
            [2030] = { month = 9, day = 28 },
            [2031] = { month = 9, day = 18 },
            [2032] = { month = 9, day = 6 },
            [2033] = { month = 9, day = 24 },
            [2034] = { month = 9, day = 14 },
            [2035] = { month = 10, day = 4 },
            [2036] = { month = 9, day = 22 },
        },
        hanukkah = {
            [2024] = { month = 12, day = 26 },
            [2025] = { month = 12, day = 15 },
            [2026] = { month = 12, day = 5 },
            [2027] = { month = 12, day = 25 },
            [2028] = { month = 12, day = 13 },
            [2029] = { month = 12, day = 2 },
            [2030] = { month = 12, day = 21 },
            [2031] = { month = 12, day = 10 },
            [2032] = { month = 11, day = 28 },
            [2033] = { month = 12, day = 17 },
            [2034] = { month = 12, day = 7 },
            [2035] = { month = 12, day = 25 },
            [2036] = { month = 12, day = 13 },
        },
    },
    seasons = {
        { crest = "Spring", startMonth = 3, startDay = 1, endMonth = 5, endDay = 31, wrap = false },
        { crest = "Summer", startMonth = 6, startDay = 1, endMonth = 8, endDay = 31, wrap = false },
        { crest = "Autumn", startMonth = 9, startDay = 1, endMonth = 11, endDay = 30, wrap = false },
        { crest = "Winter", startMonth = 12, startDay = 1, endMonth = 2, endDay = 28, wrap = true },
    },
}
