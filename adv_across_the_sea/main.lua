-- A Tale Across the Sea: Kanto inside Emerald (docs/dev/plan.md).
--
-- Emerald is the game that runs.  Each region of src/Regions.lua is read
-- from the player's own import of its game (src/RegionImport.lua) and added
-- to Emerald's data when the game is ready, before the title screen:
--
--   * its files, found through Emerald's own cache (src/RegionCache.lua);
--   * its maps, built by the engine's own code (src/RegionMaps.lua,
--     src/AsGame.lua);
--   * the people, signs and places on them (src/RegionPeople.lua), with
--     their scripts, texts, shops and lists (src/RegionScripts.lua,
--     src/RegionBundle.lua, src/RegionSpecials.lua, src/RegionWarps.lua);
--   * its story's flags and variables (src/RegionStory.lua);
--   * where the player wakes up after losing (src/RegionWhiteout.lua);
--   * a save that opens without this mod too (src/RegionSaves.lua);
--   * its trainers, wild Pokemon and music (src/RegionTrainers.lua,
--     src/RegionWilds.lua, src/RegionMusic.lua), and the Pokemon that walks
--     along its routes (src/RegionRoamers.lua), or two at a time in Johto
--     (src/RoamingPack.lua, src/JohtoRoamers.lua), and one of each of legend
--     among them all (src/OneOfEach.lua);
--   * its Safari, its Vs. Seeker, what is hidden on its floors, its League
--     and its other special places (src/RegionSafari.lua,
--     src/RegionVsSeeker.lua, src/RegionFinds.lua, src/RegionTower.lua,
--     src/RegionLeague.lua, src/RegionPlaces.lua);
--   * its pages on the map of the wall, of Fly and of the PokeNav
--     (src/RegionMapScreen.lua, src/RegionMapPages.lua, src/RegionTravel.lua,
--     src/RegionMapNav.lua, src/RegionTownMap.lua, and src/OwnMapRow.lua for
--     Johto's), drawn in the POKéPAD's look (src/PadMap.lua, src/MapCover.lua,
--     src/RegionSheet.lua, src/MapLand.lua, src/MapRoads.lua,
--     src/MapPainting.lua, src/MapMarks.lua; src/MapPictures.lua for others), from where FREE HM of OPTIONS
--     flies (src/MapFlight.lua, src/FreeHm.lua, src/FreeHmRows.lua);
--   * the other small helps of COMFORT (src/RepelAgain.lua, src/QuickHeal.lua,
--     src/LowHpBeep.lua, src/DoubleMoney.lua, src/HalfPrices.lua,
--     src/AutoSave.lua, src/AutoSaveRow.lua, src/RetryBosses.lua);
--   * the clerks' PREMIER BALLS, one for every ten Balls (src/PremierGift.lua);
--   * the big Poké Ball before a battle, whole (src/BigBall.lua);
--   * running everywhere, buildings too (src/RunAnywhere.lua);
--   * the cry of every POKéMON of the maps that is spoken to (src/MapCries.lua);
--   * what is one for the whole adventure: the badges (src/RegionBadges.lua),
--     the bag's items (src/RegionItems.lua, src/RegionLessons.lua), the
--     Pokedex (src/RegionDex.lua, src/RegionDexTabs.lua, src/RegionDexArea.lua)
--     and the passport, which is the trainer card (src/Passport.lua,
--     src/PassPages.lua, src/PassPostcard.lua, src/PassPainter.lua,
--     src/PassLog.lua, src/BadgePaints.lua);
--   * the POKéPAD, which is the START menu (src/Pokepad.lua, src/PadTiles.lua,
--     src/PadPages.lua, src/PadFrame.lua, src/PadScreen.lua,
--     src/PadPainter.lua, src/PadIcons.lua), with the short lists of some
--     places (src/PadPlaces.lua, src/PadListScreen.lua, src/PadPostcard.lua,
--     src/PadPictures.lua) and saving (src/PadSave.lua,
--     src/PadSaveScreen.lua), the bag (src/PadBag.lua, src/PadBagView.lua,
--     src/PadBagTalk.lua, src/PadBagKeys.lua, src/PadBagScreen.lua,
--     src/PadBagSort.lua, src/PadBagKinds.lua), the
--     item given from the team (src/TeamGive.lua), the
--     team (src/PadParty.lua, src/PadPartyView.lua, src/PadPartyKeys.lua,
--     src/PadPartyScreen.lua, src/PadSmallIcon.lua), the
--     summary of a POKéMON (src/PadSummary.lua, src/SummaryFacts.lua,
--     src/SummaryCard.lua, src/SummaryPages.lua, src/SummaryMoves.lua,
--     src/SummaryMovesPage.lua, src/PadRibbons.lua), OPTIONS
--     (src/PadOptions.lua, src/PadOptionScreen.lua, src/OptionSections.lua,
--     src/OptionWords.lua, src/OptionIcons.lua) and what it opens
--     (src/PadBindings.lua, src/PadMods.lua, src/PadModsView.lua,
--     src/PadModsScreen.lua, src/PadShaders.lua, src/PadAnswers.lua),
--     buying in a shop (src/PadShop.lua, src/PadShopView.lua,
--     src/PadShopScreen.lua, src/DecorPicture.lua), the keyboard for names
--     (src/PadNames.lua, src/PadNamesScreen.lua, src/NamePictures.lua),
--     remembering a move (src/PadRelearn.lua), the PC
--     (src/PadPc.lua, src/PadPcView.lua, src/PadPcScreen.lua,
--     src/PcPainter.lua, src/PcPictures.lua, src/PadStoreView.lua,
--     src/PadMailView.lua, src/PadMailScreen.lua, src/PadLetter.lua) with its
--     BOXES (src/PadBoxes.lua, src/PadBoxView.lua, src/PadBoxKeys.lua,
--     src/PadBoxScreen.lua, src/PadBoxTeam.lua, src/PadBoxPicker.lua,
--     src/BoxGroup.lua, src/BoxItems.lua), CONTESTS
--     (src/PadContests.lua, src/ContestScreen.lua, src/ContestFacts.lua,
--     src/ConditionGraph.lua), the POKéBLOCK CASE (src/PadPokeblocks.lua,
--     src/PokeblockScreen.lua, src/PokeblockPictures.lua,
--     src/FeedScreen.lua), the sign with the name of a place
--     (src/PlaceSign.lua, src/PlaceSignPainter.lua), the pieces they share
--     (src/PadPieces.lua, src/PadTypes.lua), what is left of the POKéNAV
--     (src/PadNav.lua, src/NavScenes.lua), and the calls that come in (src/Calls.lua,
--     src/CallList.lua, src/CallBox.lua, src/CallPainter.lua,
--     src/CallWords.lua);
--   * the paper of the boxes people talk in and of every menu
--     (src/TextBoxes.lua, src/BoxPainter.lua);
--   * its PHONE, to call somebody (src/Phone.lua, src/PhoneBook.lua,
--     src/PhoneTabs.lua, src/PhoneIcons.lua,
--     src/PhoneContacts.lua, src/PhoneHoenn.lua, src/HoennNumbers.lua,
--     src/PhoneWords.lua, src/Mothers.lua, src/MotherWords.lua,
--     src/PhoneProgress.lua, src/PhoneScreen.lua, src/PhonePainter.lua,
--     src/PhonePictures.lua, src/PhoneScene.lua, src/ListCursor.lua,
--     src/HeldArrows.lua), with the DAY-CARE of each region, which has
--     POKéMON of its own (src/DayCares.lua), and the trainers in it, who
--     fight again (src/Rematches.lua, src/PhoneTrainers.lua,
--     src/PhoneJohto.lua, src/PhoneVoices.lua, src/PhoneNumber.lua,
--     src/OwnRematches.lua, src/HoennRematches.lua);
--   * the trainers of a region who fight two against two
--     (src/TrainerPairs.lua, src/KantoPairs.lua, src/PairWalk.lua,
--     src/PairEndings.lua;
--     docs/dev/double-battles-plan.md), and nobody who has lost closes the
--     way (src/WayOut.lua);
--   * a game saved where something solid stands now goes on beside it
--     (src/FreeGround.lua);
--   * its TODAY, what there is on each day of the week (src/Today.lua,
--     src/TodayBook.lua, src/TodayWeek.lua, src/TodayJohto.lua,
--     src/TodayHoenn.lua, src/TodayRematches.lua, src/TodayBeasts.lua,
--     src/TodayPlaces.lua, src/TodayScreen.lua, src/TodayPainter.lua,
--     src/TodayIcons.lua);
--   * its RADIO, with the stations of each region (src/Radio.lua,
--     src/RadioDial.lua, src/RadioTalk.lua, src/RadioScreen.lua,
--     src/RadioPainter.lua, src/RadioKanto.lua,
--     src/RadioQuiz.lua, src/LilysNotes.lua, src/RadioHoenn.lua,
--     src/HoennNews.lua, src/ContestHour.lua, src/WildNews.lua,
--     src/RadioDays.lua), who gives it (src/RadioGivers.lua), and the
--     music that goes on while the player walks (src/RadioStations.lua,
--     src/RadioSongs.lua, src/RadioMusic.lua, src/RadioWaves.lua,
--     src/RadioDisc.lua, src/RadioBackgrounds.lua);
--   * what other mods ask of each region (src/RegionRows.lua);
--   * the boat between the regions, and the professor who waits on the other
--     side (src/Shores.lua, src/Voyage.lua, src/VoyageScenes.lua,
--     src/VoyagePeople.lua, src/Arrival.lua, src/FerryPicture.lua,
--     src/FerryArt.lua, src/FerryHull.lua), who has a word about the
--     levels there: Advance Scaling's (src/SecondRegion.lua), or without it
--     the ones the badges of the other regions make (src/RegionLevels.lua,
--     src/BadgeLevels.lua), in OPTIONS (src/RegionOptions.lua), and
--     FRESH START (docs/dev/region-lock-plan.md): how high a POKéMON may be to
--     battle there (src/LevelLimit.lua, src/RegionLock.lua,
--     src/LockedFoes.lua, src/LimitNotice.lua, src/Padlock.lua);
--   * doors that open, tiles that move and floors that push
--     (src/RegionDoors.lua, src/RegionTiles.lua, src/RegionFloor.lua);
--   * the first POKéMON, of any generation (src/Starters.lua,
--     src/StarterScenes.lua, src/StarterScripts.lua, src/StarterGift.lua,
--     src/TrioChoice.lua, src/TrioPicture.lua, src/RegionStrips.lua), also
--     on Professor Elm's table (src/ElmsTable.lua);
--   * the rival of both regions, a mapmaker (src/Mapmaker.lua is his story;
--     src/MapmakerArt.lua, src/MapmakerPictures.lua, src/MapmakerTeam.lua,
--     src/MapmakerPeople.lua, src/MapmakerScenes.lua), with songs of his own
--     (src/MapmakerSongs.lua, src/MapmakerFinalSong.lua; src/SongNotes.lua,
--     src/SongChips.lua, src/SongBytes.lua and src/SongDeck.lua play them), his later meetings and how it ends
--     (src/MapmakerRoad.lua, src/MapmakerFinale.lua, src/MapmakerEnding.lua,
--     src/MapmakerVoyage.lua, src/SeaDeck.lua), and the map he finishes
--     (src/MapSheet.lua, src/SeaChart.lua), a KEY ITEM that marks the
--     legendary POKéMON (src/MapItem.lua, src/LegendSpots.lua,
--     src/LegendHunt.lua, src/LegendMarks.lua);
--   * the mods that show the map in three dimensions, which read a map by
--     the rules of the game it is from (src/MapLayouts.lua,
--     src/RegionRules.lua, src/VoxelDiorama.lua, src/SuperVoxel.lua);
--   * Johto, which no game has for this console (docs/dev/johto-plan.md): its
--     maps are written with letters and painted when they are walked
--     (src/Johto.lua, src/OwnImport.lua, src/OwnMaps.lua, src/OwnPlaces.lua,
--     src/MapGrid.lua, src/MapEdges.lua, src/MapBlocks.lua, src/GroundBlocks.lua, src/TreeTips.lua, src/HostTiles.lua,
--     src/HostSheet.lua, src/RockBlocks.lua, src/PlateauBlocks.lua, src/WoodBlocks.lua,
--     src/HedgeBlocks.lua, src/BlockPainter.lua, src/MapThings.lua,
--     src/JohtoHouses.lua, src/HouseParts.lua, src/OldParts.lua,
--     src/OldHouses.lua, src/ThatchHouses.lua, src/EcruteakHouses.lua,
--     src/CityHouses.lua, src/CityHomes.lua, src/CityThings.lua,
--     src/CityBlocks.lua, src/RoadThings.lua, src/ParkThings.lua,
--     src/SeaThings.lua, src/LakeThings.lua, src/PineIsle.lua,
--     src/Picture.lua, src/BlockFiles.lua), with the caves of ice
--     (src/FrostBlocks.lua), the boulders that fall (src/Boulders.lua) and
--     the currents of the sea (src/Currents.lua), its houses
--     inside put together with Kanto's furniture (src/RoomBlocks.lua,
--     src/RoomPainter.lua, src/Furniture.lua, src/TheatreStage.lua,
--     src/BurnedFloor.lua, src/GhostFloor.lua, src/TowerFloor.lua,
--     src/TowerRails.lua, src/SteelFloor.lua, src/IceFloor.lua,
--     src/GymPieces.lua, src/HeartPicture.lua, src/RoomLetters.lua,
--     src/FarmPieces.lua, src/HideoutPieces.lua, src/RocketMachine.lua,
--     src/PlanWalls.lua, src/HideoutPlans.lua, src/ThinWalls.lua,
--     src/RadioPlans.lua, src/RadioPieces.lua, src/UndergroundPlans.lua,
--     src/UndergroundPieces.lua, src/DragonFloor.lua, src/DragonHall.lua,
--     src/RoomGates.lua, src/LeagueRooms.lua, src/TinPlans.lua,
--     src/TinPieces.lua, src/TinRoof.lua, src/RuinPieces.lua,
--     src/RuinLetters.lua), with
--     their doors (src/Doorways.lua, src/OwnDoors.lua); its people, words
--     and battles are in src/OwnStory.lua, src/JohtoStory.lua,
--     src/SeaFights.lua, src/RocketFights.lua, src/RadioFights.lua,
--     src/DragonFights.lua, src/HillFights.lua,
--     src/LeagueRoadFights.lua, src/LeagueFights.lua,
--     src/RuinFights.lua, src/MortarFights.lua, src/OwnEvents.lua,
--     src/OwnScripts.lua, src/OwnTrainers.lua, src/OwnBadges.lua, the
--     places' files (src/Place*.lua) and what some of them share
--     (src/TollSteps.lua, src/HideoutTraps.lua, src/HideoutBoss.lua,
--     src/OddWilds.lua, src/RadioNews.lua, src/RadioStory.lua,
--     src/UndergroundStory.lua, src/SwitchDoors.lua, src/Haircuts.lua,
--     src/Whirlpool.lua, src/RuinWords.lua, src/LaprasSong.lua), with the
--     puzzles of the RUINS OF ALPH and their UNOWN (src/RuinSecrets.lua,
--     src/RuinPuzzle.lua, src/RuinPuzzleScreen.lua,
--     src/RuinPuzzlePicture.lua); the MAGNET TRAIN is in
--     src/TrainRide.lua, src/TrainPicture.lua, src/TrainScenery.lua and
--     src/TrainStation.lua, with its other station on Saffron City
--     (src/SaffronStation.lua, src/AddedBlocks.lua) and who gives its PASS
--     (src/TrainVisits.lua, src/OwnVisits.lua); its LEAGUE
--     is src/OwnLeague.lua, and how they all look is in
--     src/OwnPictures.lua, src/Strides.lua, src/JohtoCast.lua,
--     src/JohtoPeople.lua,
--     src/JohtoPortraits.lua, src/StoryPortraits.lua, src/LeagueCast.lua and
--     src/LeaguePortraits.lua; who lives next door is in
--     src/NewBarkFriend.lua; what
--     lives in its grass is in src/JohtoWilds.lua and src/OwnWilds.lua, and
--     what asks for the day in src/OwnCalendar.lua and
--     src/FruitTrees.lua; its own KEY ITEMS are
--     in src/JohtoItems.lua, KURT's BALLS in src/KurtBalls.lua and
--     src/KurtBallPainter.lua (drawn in src/KurtBallArt.lua), with their
--     APRICORNS in src/Apricorns.lua and his days in src/KurtsWork.lua,
--     what the GAME CORNER gives for coins in src/CornerPrizes.lua, its
--     VOLTORB FLIP in src/CornerFlip.lua, src/VoltorbFlip.lua,
--     src/VoltorbFlipScreen.lua and src/VoltorbFlipPicture.lua, those
--     who trade a POKéMON in src/JohtoTrades.lua, and
--     the BUG-CATCHING CONTEST in src/BugContest.lua, src/ContestScore.lua
--     and src/ContestSteps.lua;
--   * a house to buy in Celadon City (src/Homes.lua, src/OwnHomes.lua,
--     src/CeladonHouse.lua, src/PlaceCeladonHome.lua, src/HomeBed.lua,
--     src/BedHeal.lua), whose room is drawn by us (src/HomeRoom.lua,
--     src/HomePieces.lua, src/HomeCanvas.lua), by the hour
--     (src/HomeHours.lua, src/HomeLight.lua), with its PC
--     (src/RoomPcs.lua) and decorated as a SECRET BASE is
--     (src/HomeDecor.lua, src/HomePc.lua, src/DecoratedRoom.lua,
--     src/PieceSheet.lua, src/PiecePreview.lua), with what the DEPT. STORE
--     of that city sells for it (src/DecorCounter.lua), and the clerks who
--     are hired for it (src/HomeClerks.lua, src/HirePage.lua,
--     src/ClerkPlacing.lua, src/ClerkShop.lua, src/ClerkTms.lua,
--     src/ClerkLessons.lua, src/LessonPage.lua), and what else HIRE has for
--     it (src/HomeThings.lua, src/ThingArt.lua, src/WallThings.lua,
--     src/HomePages.lua): the poster of every LEAGUE won (src/WinLog.lua,
--     src/WinsPage.lua, src/WinsScreen.lua) and the JUKEBOX
--     (src/HomeJukebox.lua, src/JukeboxPage.lua, src/JukeboxScreen.lua);
--     behind it, a yard
--     (src/PlaceCeladonYard.lua, src/HomeYard.lua, src/YardThings.lua,
--     src/RowHomes.lua, src/HoneyTree.lua) with its garden
--     (src/HomeGarden.lua), its pen (src/HomePen.lua, src/PenVisitors.lua,
--     src/PenArt.lua, src/PenPage.lua, src/PenScreen.lua) with the HONEY
--     of its tree (src/PenHoney.lua, src/HoneyPage.lua,
--     src/HoneyScreen.lua), and what is improved in it (src/HomeWorks.lua);
--   * Hoenn's SECRET BASES as one more house (src/HoennBases.lua): HIRE in
--     their PC (src/BasePc.lua), and a door for their wall (src/BaseDoor.lua,
--     src/BaseArt.lua) to the yard they share (src/PlaceBaseYard.lua,
--     src/PaintedBaseYard.lua, src/HostLayout.lua);
--   * who the player can be (src/Characters.lua): on the map
--     (src/CharacterWalk.lua, src/CharacterSheets.lua) and in pictures
--     (src/CharacterPictures.lua); Ethan and Lyra are drawn by us
--     (src/JohtoHeroes.lua, src/HeroClothes.lua, src/JohtoHeroPictures.lua).
--
-- The title screen has this adventure's name (src/TitleScreen.lua,
-- src/TitleTimes.lua, src/TitlePainter.lua; its pictures, art/title, are
-- drawn by tools/title).
--
-- NEW GAME asks where and who (src/NewGame.lua, src/RegionChoice.lua,
-- src/RegionPicture.lua, src/CharacterChoice.lua) and plays that region's opening
-- (src/RegionOpening.lua, src/CharacterOpening.lua, and Johto's
-- src/ElmOpening.lua, src/ElmWords.lua, src/ElmPicture.lua and
-- src/SceneryNewBark.lua).
--
-- A region's names and numbers are moved so that they are never Emerald's:
-- src/RegionKeys.lua, src/RegionNumbers.lua and src/RegionRanges.lua say
-- where.
--
-- Other mods: `mod.find("adv_across_the_sea").exports.regionOf(mapId)` is
-- "kanto" or "johto", or nil on Emerald's own maps, and `exports.character()` is who is
-- being played: "red", "leaf", "ethan", "lyra", "brendan", "may", or nil in a save made before
-- there was a choice.  `exports.trio("kanto")`, "johto" or "hoenn", is the generation
-- of the first POKéMON chosen there: "kanto", "johto", "hoenn", or nil.
-- `exports.pokedexBooks(all)` are the regional Pokedexes to show, or all of
-- them (RegionDex:exported).  `exports.regions()` says of each region what
-- its game is, its numbers in the save, and the badges won there
-- (src/RegionRows.lua).  `exports.regionMaps()` are the pages of the map as
-- pictures (src/MapPictures.lua).  `exports.hasStoneClerk(id)` is whether a
-- clerk of the region's sells the six stones (src/StoneClerk.lua).
-- `exports.today.add(event)` puts something of another
-- mod on TODAY's list, from "game.ready" on; src/TodayBook.lua says what an
-- event is.

local LAST = -1000 -- after whatever else is done at an event

local MODULES = {
  "Regions", "RegionKeys",
  "RegionImport", "AsGame", "RegionCache", "RegionNumbers", "RegionMaps", "RegionPeople", "RegionDoors",
  "RegionTiles", "RegionStory", "RegionBundle", "RegionSpecials", "RegionWarps", "RegionTrainers", "RegionWilds",
  "RegionMusic", "RegionFloor", "RegionWhiteout", "RegionSaves", "RegionRoamers", "RoamingPack", "JohtoRoamers",
  "OneOfEach", "SecondRegion",
  "RegionOptions", "RegionLevels", "LevelLimit", "RegionLock", "LockedFoes", "LimitNotice",
  "FreeHm", "RepelAgain", "QuickHeal", "LowHpBeep", "NurseCousins", "FishSeller", "StoneClerk", "BirdShadow",
  "BigBall", "RunAnywhere", "MapCries",
  "DoubleMoney", "HalfPrices", "PremierGift", "GameCopy", "AutoSave", "AutoSaveRow",
  "RetryBosses",
  "RegionSafari", "RegionVsSeeker", "RegionFinds", "RegionLeague", "RegionTower", "RegionPlaces",
  "RegionTravel", "PadMap", "MapPictures", "RegionMapScreen", "RegionMapNav", "RegionTownMap",
  "RegionBadges", "RegionRows", "RegionItems", "RegionLessons", "RegionTutors", "RegionDex", "RegionDexArea",
  "PassLog", "PassPages", "Passport", "Pokepad", "TeamGive", "NavScenes", "TextBoxes", "CallBox", "CallList",
  "Calls", "Radio", "RadioKanto", "RadioQuiz", "RadioHoenn", "HoennNews", "ContestHour", "RadioMusic", "RadioWaves",
  "RadioBackgrounds", "RadioGivers", "RadioDays", "WildNews",
  "Today", "TodayBook", "TodayHoenn", "TodayJohto", "TodayPlaces", "TodayRematches", "TodayBeasts",
  "DayCares", "Mothers", "MotherWords",
  "Phone", "PhoneContacts", "PhoneHoenn", "PhonePictures", "PhoneProgress", "PhoneTrainers", "Rematches",
  "TrainerPairs", "KantoPairs", "WayOut", "FreeGround", "HoennNumbers", "HoennRematches",
  "RegionRival", "RegionOpening", "RegionChoice", "ElmOpening", "NewGame",
  "Characters", "CharacterWalk", "CharacterPictures", "CharacterOpening", "CharacterChoice",
  "Starters", "StarterScenes", "ElmsTable",
  "Shores", "Voyage", "VoyageScenes", "FerryPicture", "FerryHull",
  "Mapmaker", "MapmakerPictures", "MapmakerWeather", "MapmakerTeam", "MapmakerScenes", "MapmakerVoyage",
  "MapmakerSongs", "SongDeck",
  "PersonSheets", "RocketTrio", "RocketScenes", "TwoFoes", "BlastOff", "Balloon",
  "MapItem", "PerfectGift", "LegendSpots", "LegendHunt",
  "Johto", "JohtoItems", "OwnBadges", "OwnImport", "OwnMaps", "OwnMapRow", "OwnPictures",
  "OwnStory", "OwnTrainers", "OwnWilds",
  "MapThings", "HostTiles", "BugContest", "OddWilds", "RuinSecrets", "LaprasSong", "Haircuts", "OwnLeague",
  "SaffronStation", "TrainRide", "Homes", "HomeDecor", "OwnHomes", "WinLog",
  "Apricorns", "KurtBalls", "KurtBallPainter", "KurtsWork", "CornerPrizes", "CornerFlip", "JohtoTrades",
  "FruitTrees", "OwnCalendar", "Boulders", "OwnRematches", "NewBarkFriend", "TitleScreen", "TitlePainter",
  "MapLayouts", "RegionRules", "VoxelDiorama", "SuperVoxel",
}

-- The engine's modules the steps below use, by the name they are given.
local ENGINE = {
  DayCare = "core.game3.daycare", DayCareNatives = "core.game3.scripting.natives_daycare",
  Breeding = "core.game3.breeding",
  BerryTrees = "core.game3.rse.berry_trees",
  CacheFs = "import.CacheFs", GameVersion = "core.GameVersion", Versions = "import.gba.versions",
  Collision = "core.game3.collision", ScriptCollision = "core.game3.scripting.collision",
  MapCatalog = "import.gba.map_catalog", Audio = "core.game3.audio", M4aPlayer = "core.game3.m4a_player",
  M4aSeq = "core.game3.m4a_seq",
  AudioPolicy = "core.game3.audio_policy_rse",
  Experience = "core.game3.battle.experience",
  BattleBridge = "core.game3.battle_bridge", BattleProfile = "core.game3.battle.profile",
  Connections = "core.game3.connections",
  Constants = "core.game3.constants", Ctx = "core.game3.scripting.ctx", Dataset = "core.game3.dataset",
  Doors = "core.game3.doors", Encounters = "core.game3.encounters", Field = "core.game3.field",
  Flags = "core.game3.scripting.flags",
  ForcedMovement = "core.game3.forced_movement", HealLocations = "core.game3.heal_locations",
  Title = "ui.game3.rse.title_rse", TransitionChrome = "ui.game3.battle_transition_chrome",
  Birch = "ui.game3.rse.birch_speech",
  Font = "ui.game3.frlg_font", Chrome = "ui.game3.chrome", Window = "ui.game3.window",
  RomText = "core.game3.rom_text", Roamer = "core.game3.roamer",
  MapScreen = "ui.game3.rse.region_map", TownMap = "ui.game3.region_map", Player = "core.game3.player",
  Pokenav = "ui.game3.rse.pokenav.init", NavMenu = "ui.game3.rse.pokenav.main_menu",
  NavCondition = "ui.game3.rse.pokenav.condition", Pokeblock = "core.game3.rse.pokeblock",
  BlockCase = "ui.game3.rse.pokeblock_case", BlockUse = "ui.game3.rse.use_pokeblock",
  PlaceName = "ui.game3.map_name_popup",
  NavMap = "ui.game3.rse.pokenav.region_map", NavGfx = "ui.game3.rse.pokenav.gfx",
  MapNatives = "core.game3.scripting.natives_region_map_rse", Items = "core.game3.items_data",
  MapPosition = "ui.game3.region_map_position",
  Interactions = "core.game3.scripting.interaction_scripts", Map = "core.game3.map", PcAnim = "core.game3.pc_anim",
  Marts = "core.game3.marts",
  Multichoice = "core.game3.scripting.multichoice", Natives = "core.game3.scripting.natives",
  NamingChrome = "ui.game3.naming_chrome", Naming = "ui.game3.naming", NewGameScene = "ui.game3.new_game_scene",
  Ghosts = "core.game3.ghosts",
  Objects = "core.game3.objects", Opcodes = "core.game3.scripting.opcodes", OwSprites = "core.game3.ow_sprites",
  SaveData = "core.SaveData", Game = "core.Game3",
  TrainerPic = "core.game3.trainer_pic", OwExtract = "import.gba.ow_extract",
  FieldSheets = "core.game3.field_effects",
  FieldEffects = "core.game3.field_effects_rse", Contest = "core.game3.rse.contest_util",
  ContestRules = "core.game3.rse.contest",
  Trend = "core.game3.rse.dewford_trend",
  FieldNatives = "core.game3.scripting.natives_field_rse", Rtc = "core.game3.rtc", Tv = "core.game3.rse.tv",
  CableCar = "ui.game3.rse.cable_car", StarterChoose = "ui.game3.rse.starter_choose",
  PicCoords = "core.game3.battle.pic_coords",
  CallWindow = "ui.game3.rse.pokenav.call_window", MatchCall = "core.game3.rse.match_call",
  CallTexts = "ui.game3.rse.pokenav.match_call", Rematch = "core.game3.rse.rematch",
  Options = "core.game3.options", StepEvents = "core.game3.step_events",
  Choice = "ui.game3.choice",
  Message = "ui.game3.message", Fade = "ui.game3.fade", Stack = "ui.game3.stack", Party = "core.game3.party",
  PalFade = "core.game3.pal_fade", Evolution = "core.game3.evolution",
  Kit = "ui.game3.rse.scene_kit", Runtime = "core.game3.runtime",
  Vm = "core.game3.scripting.vm",
  Prize = "core.game3.battle.prize", PrizeCorner = "ui.game3.prize_corner", Profile = "core.game3.profile",
  Seagallop = "ui.game3.seagallop", Warp = "core.game3.warp",
  Semantics = "core.game3.field_semantics", Space = "core.game3.scripting.space", Tiles = "core.game3.tileset_native",
  TileAnimation = "core.game3.tileset_anim", Trade = "core.game3.scripting.natives_trade",
  TextIR = "core.game3.scripting.text_ir",
  Safari = "core.game3.safari", SaveRules = "core.game3.profiles.emerald_rules",
  StartList = "ui.game3.start_menu", SaveMenu = "ui.game3.save_menu",
  SummaryMenu = "ui.game3.summary_menu", SummarySkin = "ui.game3.rse.summary_menu",
  SummaryData = "core.game3.summary_data", LevelDisplay = "ui.LevelDisplay", MonAnim = "core.game3.mon_anim",
  BallOpen = "core.game3.battle.ball_open", Ribbons = "core.game3.rse.ribbons",
  Strings = "core.Strings", Renderer = "render.Renderer",
  StartMenu = "ui.game3.rse.start_menu_data", StartMenuFrlg = "ui.game3.start_menu_frlg",
  BattleUi = "core.game3.battle.ui", FieldModules = "core.game3.field_modules",
  VsSeeker = "core.game3.vs_seeker", VsSeekerData = "core.game3.vs_seeker_data",
  MovementTypes = "core.game3.movement_types", ItemUse = "core.game3.item_use", ItemsData = "core.game3.items_data",
  PartyMenu = "ui.game3.party_menu", Oam = "core.game3.oam",
  BagChrome = "ui.game3.rse.bag_chrome", BagMenu = "ui.game3.bag_menu", BagSkin = "ui.game3.rse.bag_menu",
  Mapsec = "ui.game3.rse.mapsec", Protocol = "link.Protocol",
  Rse = "core.game3.rse.init", Renewable = "core.game3.renewable_hidden_items",
  Adapters = "core.game3.scripting.adapters", Deoxys = "core.game3.deoxys", Ops = "core.game3.scripting.ops_a",
  SongIds = "core.game3.song_ids", Task = "core.game3.task", Tower = "core.game3.trainer_tower",
  MoveLearn = "core.game3.move_learn", Relearner = "ui.game3.rse.move_relearner",
  HallOfFame = "ui.game3.hall_of_fame", HallOfFamePc = "ui.game3.hall_of_fame_pc",
  Credits = "ui.game3.credits", PlayerPc = "ui.game3.rse.player_pc",
  ShopMenu = "ui.game3.shop_menu", ShopSkin = "ui.game3.rse.shop_menu",
  Decorations = "core.game3.rse.decoration", DecorBox = "core.game3.rse.decoration_inventory",
  DecorScreen = "ui.game3.rse.decoration", SecretBase = "core.game3.rse.secret_base", Behaviors = "core.game3.mb",
  PcMenu = "ui.game3.pc_menu", ItemStorage = "ui.game3.rse.item_storage", Mailbox = "ui.game3.rse.mailbox",
  BoxStorage = "ui.game3.box_storage_ui", PcChrome = "ui.game3.pc_chrome", ReleaseSeq = "ui.game3.release_seq",
  MailRead = "ui.game3.rse.mail", Mail = "core.game3.mail",
  Bag = "core.game3.bag", Catching = "core.game3.battle.catching",
  PokedexData = "core.game3.pokedex_data",
  Storage = "core.game3.storage", Capabilities = "core.game3.capabilities",
  FameChecker = "core.game3.fame_checker", FameScreen = "ui.game3.fame_checker", TeachyTv = "core.game3.teachy_tv",
  BattleKinds = "core.game3.battle.kinds",
  Battle = "core.game3.battle", FieldMoves = "core.game3.field_moves", BattleEngine = "core.game3.battle.engine",
  OptionPages = "ui.game3.option_rows", OptionMenu = "ui.game3.rse.option_menu",
  ShaderMenu = "ui.game3.shaderfx_menu", ControlsMenu = "ui.game3.controls_menu",
  ModManager = "ui.game3.mod_manager", BattleState = "core.game3.battle.state",
  BattleRules = "core.game3.battle.rules", Types = "core.game3.battle.types",
  LayoutNative = "core.game3.layout_native", NativePack = "import.gba.native_pack", Damage = "core.game3.battle.damage",
  MainMenu = "ui.game3.rse.main_menu_rse", Dex = "core.game3.dex", Pokedex = "ui.game3.rse.pokedex",
  Pokemon = "core.game3.pokemon", TrainerCard = "ui.game3.trainer_card",
  DexGfx = "ui.game3.rse.pokedex_gfx",
  DexList = "ui.game3.rse.pokedex_list", DexArea = "ui.game3.rse.pokedex_area",
  Family = "import.gba.family", MapTree = "import.gba.map_tree", Json = "link.Json",
  FieldView = "core.game3.field_view",
  Trainers = "core.game3.scripting.trainers", TrainerSight = "core.game3.trainer_sight",
}

-- The mod's own modules by name; `src` is the folder as `require` takes it.
local function loadModules(src)
  local m = {}
  for _, name in ipairs(MODULES) do m[name] = require(src .. name) end
  return m
end

-- The ability a POKéMON has out, by Advance Items; nil without that mod, or
-- with a version that has no hidden ones.
local function abilityAsker(mod)
  return function(mon)
    local items = mod.find("adv_items")
    local abilities = items and items.exports and items.exports.abilities
    return abilities and abilities.of(mon)
  end
end

local function loadEngine(mod)
  local engine = { isReady = require("src.import.RomImporter").isReady, abilityOut = abilityAsker(mod) }
  for name, path in pairs(ENGINE) do engine[name] = require("src." .. path) end
  return engine
end

local function findImport(m, engine, region)
  local import = m.RegionImport.find(region, engine)
  if import then return import end
  error(("%s needs your own %s ROM: import it in the launcher, then start again"):format(
    region.name, region.gamesText), 0)
end

local function ownsMap(m, region)
  return function(mapId) return type(mapId) == "string" and m.RegionCache.ownsMap(region, mapId) end
end

-- How the engine finds what a region's maps look like.
local function installLooks(m, engine, row)
  local region, import = row.region, row.import
  m.RegionCache.install(engine.Dataset.cache(), region, import)
  m.RegionPeople.wrapSprites(region, engine.Space)
  m.RegionTiles.install(engine.TileAnimation, engine.Map, row.owns)
  row.doors = m.RegionDoors.adapt(region, import:table("doors/manifest.lua"))
  m.RegionDoors.install(engine.Doors, row.doors, row.owns,
    function() return engine.Map.current end)
end

-- Where a region's numbers of maps and places lead.
local function installWarps(m, engine, row)
  local import, numbers = row.import, row.numbers
  local heals = import:table("region_map/heal_locations.lua").whiteout
  local places = import:table("region_map/fly_destinations.lua").fly_destinations
  local maps = m.AsGame.run(engine, import.game, function()
    return m.RegionWarps.read(engine.MapCatalog.mapIdFor)
  end)
  m.RegionWarps.install(row.region, maps, engine.MapCatalog)
  heals = m.RegionWarps.heals(numbers, heals)
  row.heals = heals
  m.RegionWarps.installHeals(heals, engine.HealLocations)
  m.RegionWhiteout.install(row.region, numbers, heals, engine)
  m.RegionWarps.installFly(places, engine.Field)
end

-- How it plays a region's story.
local function installStory(m, engine, row)
  local region, import, numbers = row.region, row.import, row.numbers
  local function here() return row.owns(engine.Map.current) end
  local function running() return engine.Space.vm and engine.Space.vm.ctx end
  m.RegionStory.install(region, numbers, engine, row.owns)
  m.RegionSpecials.install(region, numbers, numbers.from.specials.byId, engine)
  m.RegionSpecials.wrapTrades(import:table("trades/ingame_trades.lua"), engine.Trade, here)
  m.RegionTrainers.wrapBattleTypes(region, engine.Opcodes.forGame(numbers.to.game), running)
  m.RegionMusic.install(region, numbers, engine, here)
  m.RegionTiles.wrapNames(numbers.from, numbers.to, here)
  -- A house with decorations has the mats, the slides and the balloons of Emerald's.
  local function onFloor() return here() and not m.HomeDecor.decorates(m.Homes, engine.Map.current) end
  m.RegionFloor.wrapSpinning(engine.ForcedMovement, onFloor)
  m.RegionFloor.wrapSteps(engine.Ctx, onFloor)
  m.RegionFloor.wrapCells(engine.ScriptCollision, onFloor)
  m.RegionFloor.wrapObstacles(region, numbers.from.event_objects, engine.FieldMoves, here)
  row.here = here
end

-- Its places that are like no other.
local function installPlaces(m, engine, row)
  local region, numbers, here = row.region, row.numbers, row.here
  local forbidden = m.AsGame.run(engine, row.import.game, function()
    return m.RegionWarps.named(engine.MapCatalog, engine.VsSeeker.EXCLUDED_PRET_MAPS)
  end)
  m.RegionPlaces.install(region, numbers, engine, here)
  m.RegionSafari.install(region, numbers, engine, here)
  m.RegionVsSeeker.install(region, numbers, engine, here, forbidden)
  m.RegionFinds.install(region, engine, here)
  m.RegionTower.install(region, numbers, row.import:table("trainer_tower.lua"), engine, here)
  m.RegionLeague.install(numbers, engine, here)
  m.RegionItems.install(row, engine)
  m.RegionLessons.install(row, engine)
  m.RegionTutors.install(engine.MoveLearn, here)
end

local function addMaps(m, engine, row, game, bundle)
  local region, import, Dataset = row.region, row.import, engine.Dataset
  local cache = Dataset.cache()
  local maps = m.RegionMaps.install(region, row.numbers, function()
    return m.AsGame.run(engine, import.game, function() return Dataset.buildMaps() end)
  end, game.data.maps, function(own) Dataset.attachMidLayouts(own, cache) end)
  m.RegionPeople.install(region, row.numbers, import:table("scripts/events.lua"), maps, bundle)
  engine.Space.attachEventsToMaps(maps, bundle)
end

-- The region's rival, by the name the player gave him.
local function installRival(m, engine, row)
  local function nameOf()
    if row.scene then return row.scene.rivalName end
    local session = engine.Runtime.getSession()
    return session and session.rivalName or row.region.rival.name
  end
  m.RegionRival.wrapBattles(engine.Trainers, function() return row.rivals end, nameOf)
  m.RegionRival.wrapTexts(engine.TextIR, function() return row.scene ~= nil or row.here() end, nameOf)
end

-- Who the player can be, and how they look everywhere.
local function installCharacters(m, engine, rows, mod)
  local sources = {}
  for _, row in ipairs(rows) do sources[row.region.id] = row end
  local characters = m.Characters.new({ m.Regions[1], m.Johto }, mod.save)
  local walk = m.CharacterWalk.new(characters, sources, engine)
  walk:install()
  local pictures = m.CharacterPictures.new(characters, sources, engine)
  pictures:install()
  mod.hooks:wrap("save.new_game", function(next, session)
    characters:keep(mod.id, session)
    return next(session)
  end)
  -- A speech that was left half way chose nobody.
  mod.events:on("save.loading", function() characters:forget() end)
  return { characters = characters, walk = walk, pictures = pictures }
end

local function placeOf(region) return region and region.name:upper() or "HOENN" end

-- The screens that ask, for src/NewGame.lua, with the song of Emerald's own
-- NEW GAME.
local function choiceScreens(m, engine, cast)
  local rows = {}
  for i, character in ipairs(cast.characters.list) do
    rows[i] = {
      name = character.name, place = placeOf(cast.characters.byId[character.id].region),
      sheet = cast.walk:standing(character),
      picture = function() return cast.pictures:picture(character) end,
    }
  end
  return {
    region = function(cards, cursor) return m.RegionChoice.new(cards, engine, cursor) end,
    character = function(cursor) return m.CharacterChoice.new(rows, engine, cursor) end,
    music = function(on)
      if not on then return engine.Audio.fadeOutBgm(1) end
      engine.Audio.playSong(engine.Kit.song("MUS_ROUTE122"), { restart = true })
    end,
    chosen = function(number) cast.characters:choose(cast.characters.list[number]) end,
  }
end

local FRONT = "data/generated/gba/trainers/front/%d.rgba"

-- A region's opening, with whoever was chosen in it.
local function beginRegion(m, engine, row, cast, state)
  local character = cast.characters:current()
  local rival = row.numbers.from.trainer_classes.byName[row.region.opening.rival]
  local own = m.CharacterOpening.pictures(character, character and cast.pictures:pixels(character),
    row.import:read(FRONT:format(rival)))
  return m.RegionOpening.new(engine, row, state.textSpeed, own)
end

-- The cards of NEW GAME and what each one begins, from Kanto to Hoenn.
local function newStories(m, engine, rows, cast)
  local birch, stories = engine.Birch.new, {}
  for i, row in ipairs(rows) do
    local opening = row.region.opening
    stories[i] = {
      card = { name = row.region.name:upper(), feet = opening.feet,
        picture = function() return row.import:picture(opening.picture) end },
      character = cast.characters:firstOf(row.region),
      begin = function(state) return beginRegion(m, engine, row, cast, state) end,
    }
  end
  if m.Johto.open then
    stories[#stories + 1] = {
      card = { name = m.Johto.name:upper(), feet = m.ElmOpening.FEET, picture = m.ElmOpening.picture },
      character = cast.characters:firstOf(m.Johto),
      begin = function(...) return m.ElmOpening.new(engine, birch(...), m.Johto.begins) end,
    }
  end
  stories[#stories + 1] = {
    card = { name = "HOENN", feet = 64,
      picture = function() return engine.Kit.image("data/generated/gba/birch/birch.png") end },
    character = cast.characters:firstOf(nil),
    begin = birch,
  }
  return stories
end

local function installNewGame(m, engine, rows, cast)
  local stories = newStories(m, engine, rows, cast)
  local function current() return (cast.characters:current()) end
  function engine.Birch.new(...)
    return m.NewGame.new(stories, choiceScreens(m, engine, cast), ...)
  end
  m.CharacterOpening.wrapBirch(engine.Birch.TASKS, current)
  m.CharacterOpening.wrapOak(engine.NewGameScene, current)
  m.RegionOpening.wrapNaming(engine.Naming)
end

-- What asks for the first POKéMON of each region.
local function newStarterScenes(m, engine, mod)
  return m.StarterScenes.new(m.Starters.new({ m.Johto, unpack(m.Regions) }, mod.save), engine)
end

local function installStarters(scenes, engine, rows)
  scenes:installBag(engine.StarterChoose)
  for _, row in ipairs(rows) do scenes:installSpecials(row.region, row.numbers) end
end

-- In the scripts, once every region's are there.
local function addStarters(scenes, engine, rows)
  local bundle = engine.Space.ensureBundle(nil)
  for _, row in ipairs(rows) do scenes:installLab(row.region, row.numbers, bundle) end
  scenes:installNames(rows[1].numbers, bundle)
end

-- One of each POKéMON of legend, whatever the region.
local function newOneOfEach(m, engine, kanto, johto)
  local hoenn = engine.Constants.of(engine.GameVersion.get()).flags.byName
  return m.OneOfEach.new(engine, {
    hoenn = function(name) return hoenn[name] end,
    kanto = function(name) return kanto.numbers:flag(kanto.numbers.from.flags.byName[name]) end,
    johto = function(name) return johto.flags + johto.story.flags[name] end,
  })
end

-- A Pokemon that walks from route to route in each region.  `johto`:
-- main.lua's row, or nil while it is closed.
local function installRoamers(m, engine, rows, johto, mod)
  local list = { unpack(rows) }
  if johto then
    list[#list + 1] = { region = johto.region, owns = johto.owns, routes = m.JohtoRoamers.routes,
      level = m.JohtoRoamers.level }
  end
  local roamers = m.RegionRoamers.new(engine, list, m.Starters.HOST.id, mod.save)
  roamers:install(mod.id)
  return roamers
end

-- Johto's two, who walk at the same time, and the one of each there is.
local function installPack(m, engine, kanto, region, roamers, mod)
  local each = newOneOfEach(m, engine, kanto, region)
  each:install(roamers)
  local function number(name) return region.flags + region.story.flags[name] end
  local pack = m.RoamingPack.new(engine, roamers, region.id, m.JohtoRoamers, mod.save, {
    isSet = function(name) return engine.Flags.getFlag(engine.Space.getStore(), nil, number(name)) == true end,
    set = function(name) engine.Flags.setFlag(engine.Space.getStore(), nil, number(name), true) end,
  }, each)
  pack:install()
  return pack
end

-- The map on the wall, Fly's, the PokeNav's and the TOWN MAP, and the
-- Pokedex, which has the same pages.  `own`: Johto's (src/OwnMapRow.lua), or
-- nil while it is closed.
local function installMaps(m, engine, rows, mod, roamers, own)
  local charted = { unpack(rows) }
  charted[#charted + 1] = own
  local screen = m.RegionMapScreen.new(engine, m.RegionTravel.new(engine, charted), charted, "HOENN")
  screen:install()
  m.RegionMapNav.new(engine, screen):install()
  m.RegionTownMap.install(engine, rows)
  local dex = m.RegionDex.new(engine, screen, rows)
  dex:install()
  -- Advance Wild puts Pokemon on maps where their game has none.
  local function added(species)
    local wild = mod.find("adv_wild")
    return wild and wild.exports and wild.exports.mapsOf and wild.exports.mapsOf(species) or {}
  end
  m.RegionDexArea.new(engine, screen, charted, added, roamers):install()
  return dex
end

-- The badges of all the regions, and the passport that shows them.
local function installPassport(m, engine, rows, own)
  local log = m.PassLog.new(engine, own.here, own.save)
  log:install(own.voyage)
  local badges = m.RegionBadges.new(engine, rows)
  badges:install()
  m.Passport.new(engine, rows, { log = log, badges = badges, dex = own.dex }, m.PassPages):install()
end

-- RegionRows' list with Johto in it, whose badges count for the others and
-- theirs for it.  `own`: its row, of src/PhoneProgress.lua, or nil while it
-- is closed.
local function withOwnRegion(engine, list, own)
  if not own then return list end
  return { list = function()
    local out = list:list()
    table.insert(out, own.owns(engine.Map.current) and 1 or #out + 1, own)
    return out
  end }
end

-- How strong a region is for who comes from another one.
local function installLevels(m, engine, list, mod)
  local levels = m.RegionLevels.new(engine, list, mod.find)
  local options = m.RegionOptions.new(mod.save,
    { levels = function() return levels:isOurs() and not levels:isLocked() end })
  levels:install(options, engine.OptionPages, mod.hooks)
  return levels, options
end

-- FRESH START: how strong the player may be.  `lock` has its limit, for the
-- screens, and what is said of it.
local function installLock(m, engine, list, mod, options, voyage)
  local limit = m.LevelLimit.new(engine, list, function() return options:get("regionLock") == "on" end,
    function() return voyage:hasSailed() end)
  m.RegionLock.new(engine, limit):install()
  local notice, foes = m.LimitNotice.new(engine, limit, mod.save), m.LockedFoes.new(engine, limit)
  notice:install(mod.hooks)
  mod.events:on("game.ready", function() foes:install(mod.find) end, LAST)
  local function foretell(shore)
    for _, region in ipairs(list:list()) do
      if region.id == (shore.region or m.Starters.HOST.id) then return notice:foretell(region) end
    end
  end
  return { limit = limit, foretell = foretell }
end

-- The part of the day that is seen outside; nil without the day and night mod
-- or with its COLORS off, when it is always day.
local function partOf(read)
  if not read.part or read.option and read.option("colors") == "off" then return nil end
  return read.part()
end

-- The day of the week and the time.  The hour is the sky's, when the day and
-- night mod is there.
local function clockOf(mod)
  local clock = mod.find("adv_day")
  local read = clock and clock.exports or {}
  local now = os.date("*t", read.now and read.now() or os.time())
  return { weekday = now.wday, year = now.year, yday = now.yday, hour = read.hour and read.hour() or now.hour,
    minute = read.minute and read.minute() or now.min, part = partOf(read) }
end

-- Whether the player has the RADIO, and giving it.  Its flag is among Johto's
-- numbers, which the save keeps also while the region is closed.
local function heldRadio(m, engine)
  local flags, id = engine.Flags, m.Johto.flags + m.Johto.story.flags.RADIO_GIVEN
  return { id = id, isHeld = function() return flags.getFlag(engine.Space.store, nil, id) == true end,
    give = function() flags.setFlag(engine.Space.store, nil, id, true) end }
end

-- The POKéPAD's TODAY.  `johto`: main.lua's row; `here()`: the id of the
-- region the player is in; `trainers`: src/Rematches.lua's, by region.
-- `air`: Kanto's RADIO, of kantosAir.
local function newToday(m, engine, mod, johto, here, trainers, air)
  local function clock() return clockOf(mod) end
  local book = m.TodayBook.new({ weekday = function() return clock().weekday end, region = here })
  local places = m.TodayPlaces.new(mod.save)
  if johto then
    m.TodayJohto.addTo(book, engine, johto.region, johto.daily, places, m.OwnCalendar.now)
    m.TodayBeasts.addTo(book, johto.region.id, johto.daily.pack)
  end
  local radio = heldRadio(m, engine)
  book:add(air.quiz:event(function() return radio.isHeld() and air.hasMetBill() end))
  m.TodayHoenn.addTo(book, engine)
  for region, rematches in pairs(trainers) do m.TodayRematches.addTo(book, region, rematches) end
  for _, event in ipairs({ "map.entered", "map.reloaded" }) do
    mod.events:on(event, function() places:entered(engine.Map.current) end)
  end
  mod.exports.today = { add = function(event) book:add(event) end }
  return m.Today.new(engine, book, clock)
end

-- START's menu.  `own`: here(), as above, phone, today and radio.
local function installPokepad(m, engine, mod, options, own)
  local function facts()
    local out = clockOf(mod)
    out.region = own.here():upper()
    return out
  end
  local function split()
    local other = mod.find("adv_split")
    return other and other.exports and other.exports.category and other.exports
  end
  local function isOn() return options:get("menu") == "pokepad" end
  m.TeamGive.new(engine):install()
  m.Pokepad.new(engine, { facts = facts, split = split, phone = own.phone, today = own.today, radio = own.radio,
    limit = own.limit, hooks = mod.hooks,
    isOn = isOn, hasScreens = function() return isOn() and options:get("screens") == "pokepad" end }):install()
end

-- A region's row by its id: of src/RegionRows.lua, or that of src/Johto.lua,
-- which is in no list yet.
local function rowOf(list, johto, id)
  if johto and id == johto.region.id then return johto.progress end
  for _, row in ipairs(list:list()) do
    if row.id == id then return row end
  end
end

-- The trainers with a number, by region.
local function installRematches(m, engine, mod, row, johto)
  local out, trainerOf = {}, { [row.id] = row.trainer }
  if johto then trainerOf[johto.region.id] = johto.trainer end
  for id, trainer in pairs(trainerOf) do
    out[id] = m.Rematches.new(engine, { region = id, people = m.PhoneTrainers[id], id = trainer,
      save = mod.save, random = math.random, today = function() return m.OwnCalendar.today(m.OwnCalendar.now) end })
    out[id]:install()
  end
  return out
end

-- Hoenn's trainers.  `hoenn`: its row of RegionRows.
local function installHoennRematches(m, engine, hoenn, limit)
  m.HoennRematches.new(engine, hoenn.badges, function() return limit:ace(hoenn) end, math.random):install()
end

-- The trainers of `kanto` (a row of RegionRows) who fight together.
local function installPairs(m, engine, mod, kanto)
  local pairsOf = m.TrainerPairs.new(engine)
  pairsOf:add(m.KantoPairs, kanto.trainer)
  pairsOf:install(mod.hooks)
  return pairsOf
end

-- Whoever has lost does not shut the player in, nor does a map that has
-- changed since the game was saved.
local function installWayOut(m, engine, mod)
  local wayOut = m.WayOut.new(engine)
  wayOut:install(mod.events)
  m.FreeGround.new(engine, wayOut):install(mod.events)
  return wayOut
end

-- Whether Advance Movesets is there with its NEW MOVES on: their TMs are in
-- the MARTS.
local function hasNewTMs(mod)
  local other = mod.find("adv_movesets")
  local isOn = other and other.exports and other.exports.newMoves
  return isOn ~= nil and isOn() == true
end

-- Whether a throw can be one of Advance Battle's critical captures: it is
-- there, with its CRITICAL CATCH on, and enough species are caught.
local POKE_BALL, BEST_ODDS = 4, 255
local function hasCriticals(mod)
  local other = mod.find("adv_battle")
  local critical = other and other.exports and other.exports.critical
  return critical ~= nil and critical:threshold(POKE_BALL, BEST_ODDS) > 0
end

-- The calls that come in.  `region(id)`: its row; `known`: contacts, trainers,
-- voyage and homes.
local function installCalls(m, engine, mod, region, known)
  local calls = m.Calls.new(engine, { box = m.CallBox.new(engine), list = m.CallList, save = mod.save, region = region,
    contacts = known.contacts, mothers = known.mothers,
    trainers = known.trainers, random = math.random,
    radio = heldRadio(m, engine), hasSailed = function() return known.voyage:hasSailed() end,
    isSold = function(name) return known.homes:isSet(name) end,
    clock = function() return clockOf(mod) end, has = { newTMs = function() return hasNewTMs(mod) end,
      criticals = function() return hasCriticals(mod) end } })
  calls:install()
  mod.events:on("save.loading", function() calls:open() end)
  return calls
end

-- Kanto's and Johto's contacts.  `row`: Kanto's, of src/RegionRows.lua.
-- `own`: trainers, mapmaker, dayCares and mothers.
local function newContacts(m, engine, mod, kanto, row, johto, own)
  local progress = { johto = johto and johto.progress,
    [row.id] = m.PhoneProgress.ofGame(engine, row, kanto.region, m.Shores[1].begun),
    [m.Starters.HOST.id] = { begun = function() return m.PhoneHoenn.isOn(engine) end } }
  return m.PhoneContacts.new(engine, { save = mod.save, progress = progress, trainers = own.trainers,
    mapmaker = own.mapmaker, dayCares = own.dayCares, mothers = own.mothers })
end

-- Whose mother is in each region's first house.
local function installMothers(m, engine, characters, voyage)
  local mothers = m.Mothers.new(engine, characters, function(id) return voyage:cameTo(id, m.Starters.HOST.id) end)
  mothers:install()
  return mothers
end

-- What is said there to who is not from the region.  `kanto`: main.lua's row.
local function addMothersWords(m, engine, mothers, kanto, johto)
  local texts, host = engine.Space.ensureBundle(nil).text, m.Starters.HOST.id
  local function isKantos(key) return m.RegionKeys.owns(kanto, key) end
  mothers:addGame(kanto.id, texts, m.MotherWords.kanto, isKantos)
  mothers:addGame(host, texts, m.MotherWords.hoenn, function(key) return not isKantos(key) end)
  for key, words in pairs(johto and johto.story.elsewhere or {}) do mothers:addText(johto.region.id, key, words) end
end

-- Each region's DAY-CARE.  `region(id)`: its row; `begun(id)`: whether it has
-- a page in the PHONE.
local function installDayCares(m, engine, mod, here, region, begun)
  local host, flags, regions = m.Starters.HOST.id, {}, { "kanto", "hoenn", m.Johto.open and "johto" or nil }
  for _, id in ipairs({ "kanto", "hoenn" }) do flags[id] = region(id).flag("FLAG_PENDING_DAYCARE_EGG") end
  local dayCares = m.DayCares.new(engine, { host = host, here = here, regions = regions, eggFlags = flags,
    hasPhone = begun, save = mod.save })
  dayCares:install()
  mod.events:on("save.loading", function() dayCares:restart() end)
  return dayCares
end

-- The pictures of who is on the PHONE or on the RADIO.
local function newPictures(m, engine, kanto)
  return m.PhonePictures.new(engine, {
    oak = function() return kanto.import:pixels("trainers/front/professor_oak.png") end,
    birch = function()
      local file = engine.Dataset.cache():read("data/generated/gba/birch/birch.png")
      return love.image.newImageData(love.filesystem.newFileData(file, "birch.png"))
    end,
  }, function() return engine.Field._game.data.maps end)
end

-- The numbers of the songs of the game that hosts the regions.
local function engineSongs(engine) return engine.Constants.of(engine.GameVersion.get()).songs.byName end

local function nameOfPlayer(engine)
  local session = engine.Runtime.getSession()
  return session.name or session.playerName
end

-- What Kanto's stations ask of the game.  `kanto`: its row, of
-- src/RegionRows.lua; `sprites`: where its numbers of pictures start.
local function kantosAir(m, engine, mod, kanto, sprites)
  local days = m.RadioDays.new(m.OwnCalendar.now, function() return clockOf(mod).hour end)
  local function isSet(name)
    return engine.Flags.getFlag(engine.Space.store, nil, kanto.flag(name)) == true
  end
  return {
    fronts = sprites, quiz = m.RadioQuiz.new(m.Johto, engine, days), random = math.random, name = engine.Pokemon.name,
    wilds = m.WildNews.new(engine, m.RadioKanto.roads()),
    badges = kanto.badges, isChampion = kanto.league, songs = engineSongs(engine),
    weekday = function() return clockOf(mod).weekday end,
    hasTeeth = function() return isSet("FLAG_GOT_HM04") end,
    hasMetBill = function() return isSet("FLAG_HELPED_BILL_IN_SEA_COTTAGE") end,
    player = function() return nameOfPlayer(engine) end,
  }
end

-- And Hoenn's.  `hoenn`: its row, too.
local function hoennsAir(m, engine, hoenn)
  return {
    news = m.HoennNews.new(engine), contest = m.ContestHour.new(engine), random = math.random,
    name = engine.Pokemon.name, wilds = m.WildNews.new(engine, m.RadioHoenn.roads()),
    badges = hoenn.badges, isChampion = hoenn.league, songs = engineSongs(engine),
    player = function() return nameOfPlayer(engine) end,
  }
end

-- The RADIO's music over the maps', from one game to the next.
local function installWaves(m, engine, mod, radio, music)
  m.RadioWaves.install(engine, music, engineSongs(engine))
  for _, event in ipairs({ "save.loading", "save.created" }) do
    mod.events:on(event, function() radio:forget() end)
  end
  mod.events:on("save.loaded", function() radio:resume() end)
  mod.events:on("game.ready", function() m.RadioWaves.installRate(engine.Encounters.rules(), music) end)
end

-- The POKéPAD's RADIO, and its music.  `stations`: by the id of each region.
local function newRadio(m, engine, mod, here, pictures, stations)
  local radio
  local player = m.RadioWaves.player(engine)
  player.here, player.random = here, math.random
  function player.onAir(region) return radio:onAir(region) end
  function player.left() radio:keep() end
  local music, numbers = m.RadioMusic.new(player), engineSongs(engine)
  radio = m.Radio.new(engine, { here = here, pictures = pictures, facts = function() return clockOf(mod) end,
    stations = stations, music = music, backgroundOf = function(name) return numbers[m.RadioBackgrounds[name]] end,
    save = mod.save, isHeld = heldRadio(m, engine).isHeld })
  installWaves(m, engine, mod, radio, music)
  return radio, music
end

-- The POKéPAD's PHONE.  `own`: contacts, call, pictures, and here(), the
-- region's id.
local function newPhone(m, engine, own)
  local contacts = own.contacts
  local hoenn = m.PhoneHoenn.new(engine, function() return contacts:list(m.Starters.HOST.id) end)
  local function page(id, name)
    return { id = id, name = name, list = function() return contacts:list(id) end }
  end
  local pages = {
    page("kanto", "KANTO"), { id = m.Starters.HOST.id, name = "HOENN", list = function() return hoenn:list() end },
  }
  if m.Johto.open then pages[#pages + 1] = page("johto", "JOHTO") end
  return m.Phone.new(engine, { here = own.here, call = own.call, pictures = own.pictures, regions = pages })
end

-- The shores the boat goes to: Johto's is there once the region is open.
local function openShores(m)
  local out = {}
  for _, shore in ipairs(m.Shores) do
    if m.Johto.open or shore.region ~= m.Johto.id then out[#out + 1] = shore end
  end
  return out
end

-- The boat between the regions.  `rows`: those with a game, and Johto's.
local function installVoyage(m, engine, rows, find, levels)
  local voyage = m.Voyage.new(engine, openShores(m), rows, function() return m.SecondRegion.news(find, levels) end)
  voyage:installSeed(engine.Flags)
  voyage:installMove(engine.Space)
  return voyage
end

-- Its people and scenes.  Whoever arrives gets a first POKéMON there too.
local function addVoyage(m, engine, voyage, scenes, maps, foretell)
  local bundle = engine.Space.ensureBundle(nil)
  m.FerryPicture.install(engine.Dataset.cache(), engine.OwExtract)
  m.FerryHull.install(engine, voyage.shores, m.VoyageScenes.BOAT)
  m.VoyageScenes.install(engine, voyage, m.Shores[1], maps, function(shore)
    return scenes:addGift(shore.region or m.Starters.HOST.id, voyage.ids[shore].var(shore.starter),
      voyage.rows[1].numbers, bundle, function(kind) voyage:chosen(shore, kind) end)
  end, foretell)
end

-- Each region's own map, as its game draws it.
local function ownMaps(engine, row)
  local host = engine.Dataset.cache():read("data/generated/gba/rse/region_map/map.png")
  return {
    [row.region.id] = row.import:pixels("region_map/kanto_map.png"),
    hoenn = love.image.newImageData(love.filesystem.newFileData(host, "map.png")),
  }
end

-- The legendary POKéMON for the mapmaker's map: the games' own, and those
-- of Advance Wild.
local function newHunt(m, engine, rows, mod, parts)
  local function guests()
    local wild = mod.find("adv_wild")
    local legends = wild and wild.exports and wild.exports.legends
    return legends and legends() or {}
  end
  return m.LegendHunt.new(engine, m.LegendSpots, rows, {
    roamers = parts.roamers, screen = parts.screen, guests = guests,
    maps = function() return engine.Field._game.data.maps end,
  })
end

-- The rival who is in both regions.
local function installMapmaker(m, engine, voyage, starters, mod, hunt, limit)
  local picture, starterVars = m.MapmakerPictures.NUMBER, {}
  m.MapmakerPictures.install(engine.Dataset.cache(), engine.OwExtract)
  for shore, ids in pairs(voyage.ids) do
    starterVars[shore.region or m.Starters.HOST.id] = ids.var(shore.starter)
  end
  local function difficulty()
    local other = mod.find("adv_difficulty")
    local option = other and other.exports and other.exports.option
    return option and option("difficulty")
  end
  local team = m.MapmakerTeam.new(engine, m.Mapmaker, starters, starterVars,
    { picture = picture, difficulty = difficulty, layers = { m.MapmakerWeather.ID },
      able = function(party) return limit:able(party) end })
  m.MapmakerWeather.new(engine, function(trainer) return team:owns(trainer) end):install(mod)
  m.SongDeck.new(engine.Audio, engine.M4aPlayer, m.MapmakerSongs.byNumber):install()
  m.MapmakerSongs.install(engine.BattleBridge, function(trainer) return team:songOf(trainer) end)
  -- A person of a region keeps a number that Emerald has not got.
  local scenes = m.MapmakerScenes.new(engine, m.Mapmaker, team, { id = picture, region = m.Shores[1].region })
  scenes:install(voyage)
  local later = m.MapmakerVoyage.new(scenes, voyage, function() return ownMaps(engine, voyage.rows[1]) end,
    m.PerfectGift.new(engine), hunt)
  local refused = m.MapItem.register(mod.content)
  if refused then error("the map is not an item: " .. refused, 0) end
  m.StoneClerk.register(mod.content)
  later:install()
  return scenes, later
end

-- JESSIE, JAMES and MEOWTH.
local function installTrio(m, engine, mod, kanto)
  local people, sounds = {}, kanto.numbers.to.songs.byName
  for _, picture in pairs(m.RocketTrio.PICTURES) do people[#people + 1] = picture end
  m.PersonSheets.install(engine.Dataset.cache(), engine.OwExtract, people)
  local blast = m.BlastOff.new(engine, { bang = sounds.SE_M_EXPLOSION, fly = sounds.SE_FALL, star = sounds.SE_SHINY },
    love.timer.getTime)
  local balloon = m.Balloon.new(engine, { comes = sounds.SE_M_GUST, hop = sounds.SE_LEDGE }, love.timer.getTime)
  local trio = m.RocketScenes.new(engine, kanto, m.TwoFoes.new(engine), blast, balloon)
  trio:install()
  mod.events:on("flag.changed", function(event) trio:changed(event.id) end)
  return trio
end

-- What is found only in Johto.
local function installJohtoItems(m, engine, mod)
  local refused = m.JohtoItems.register(mod.content) or m.KurtBalls.register(mod.content)
    or m.Apricorns.register(mod.content)
  if refused then error("an item of Johto is not one: " .. refused, 0) end
  m.JohtoItems.install(engine)
  m.Apricorns.install(engine)
  m.KurtBalls.new(engine):install(mod.events)
  m.KurtBallPainter.install(engine)
end

-- What is added to the game's data.
local function addRegion(m, engine, row, game)
  local region, import, numbers = row.region, row.import, row.numbers
  local bundle = engine.Space.ensureBundle(nil)
  local pack = import:table("objects/pack.lua")
  addMaps(m, engine, row, game, bundle)
  m.RegionMaps.addBehaviors(region, pack, engine.Interactions)
  m.RegionBundle.install(region, numbers, import, pack, bundle, engine)
  m.RegionTower.nameClasses(region, numbers, import:table("trainer_tower.lua"), engine.RomText, bundle)
  m.RegionFloor.wrapFurniture(region, engine.Interactions, bundle.scripts, row.here)
  local trainers = import:table("trainers.lua")
  m.RegionTrainers.install(region, numbers, trainers, engine.Trainers.pack().trainers,
    engine.Prize.classValue)
  row.rivals = m.RegionRival.trainers(region, numbers, trainers.trainers)
  m.RegionWilds.install(region, import:table("encounters.lua"), pack.encounterTypes, engine.Encounters, row.owns)
end

local HOME = { map = "JO_NEW_BARK_TOWN", x = 30, y = 12 } -- where the CHAMPION of Johto goes back to
local COMMON_MAN = "data/generated/gba/ow/7.meta" -- Emerald's
local MAP_SHEET = "data/generated/gba/ow/%d.rgba"
local PLAYER_BACK = "data/generated/gba/trainers/back_%d.rgba"

-- The three a region gives first, by type.
local function firstsOf(m, regionId)
  for _, trio in ipairs(m.Starters.TRIOS) do
    if trio.id == regionId then return trio.species end
  end
end

-- The story of a region that is read from no game.  `kanto`: the row of the
-- region whose people walk there too.
local function newOwnStory(m, engine, region, pictures, kanto, others)
  local firsts = firstsOf(m, region.id)
  local trainers = m.OwnTrainers.new(region, engine, firsts, function(name)
    return region.sprites + pictures.numbers[name]
  end, kanto.region)
  return m.OwnStory.new(region, engine, trainers, pictures,
    { region = kanto.region, event_objects = kanto.numbers.from.event_objects }, firsts, others)
end

-- What the hour is for what lives in the grass: that of the day and night mod
-- when it is there.
local function hourOf(mod)
  local clock = mod.find("adv_day")
  local hour = clock and clock.exports and clock.exports.hour
  return hour and hour() or os.date("*t").hour
end

-- The MAGNET TRAIN, by the order of OwnScripts.RIDES.
local function newTrain(m, engine, mod)
  local station = m.SaffronStation
  return m.TrainRide.new(engine, { { map = station.INSIDE, east = true }, { map = station.TWIN } },
    function() return hourOf(mod) end)
end

-- What Johto shares with `kanto`: its songs of battle, and the way of waking
-- up in front of a nurse.
local function lendToOwnRegion(m, engine, region, kanto, owns)
  m.RegionMusic.lend(region, kanto.region, kanto.numbers, engine, function() return owns(engine.Map.current) end)
  for id, place in pairs(m.OwnStory.heals(region)) do kanto.heals[id] = place end
end

-- Ethan and Lyra are drawn over the bodies of the player's own games.
local function dressHeroes(engine, pictures, walk)
  local cache = engine.Dataset.cache()
  pictures:lend(function(name) return walk:steps(name) end,
    function(number) return cache:read(PLAYER_BACK:format(number)) end)
end

-- Who is seen in Johto as in FireRed, `kanto`'s game, or in Emerald.
local function borrowPeople(engine, pictures, kanto)
  local cache, host = engine.Dataset.cache(), engine.Constants.of(engine.GameVersion.get())
  pictures:borrow(function(who)
    local isKantos = who.from == "kanto"
    local game, files = isKantos and kanto.numbers.from or host, isKantos and kanto.import or cache
    return files:read(MAP_SHEET:format(game.event_objects.byName[who.lent]))
  end)
end

-- How the pictures of Johto are found, the same as an import's.  Ethan's and
-- Lyra's are there, so it is needed also while the region is closed.  Its
-- ground is read from `kanto`'s import.
local function installOwnLooks(m, engine, region, kanto)
  local cache = engine.Dataset.cache()
  local pictures = m.OwnPictures.new(region.drawn, region.sprites, engine.OwExtract,
    function() return cache:read(COMMON_MAN) end)
  pictures:keepDull(engine.Objects)
  borrowPeople(engine, pictures, kanto)
  local import = m.OwnImport.new(region, m.MapThings,
    m.HostTiles.new(kanto.import, engine.NativePack.decodePalettes), pictures)
  m.RegionCache.install(cache, region, import)
  return { pictures = pictures, import = import }
end

-- Its page on the map, and where the player has been.
local function installChart(m, engine, region, mod, own)
  local chart = m.OwnMapRow.new(region, engine, {
    owns = own.owns, won = own.progress.isChampion, save = mod.save, wilds = function() return own.wilds:wholeDay() end,
    isSet = function(name)
      return engine.Flags.getFlag(engine.Space.getStore(), nil, own.progress.flag(name)) == true
    end,
  })
  chart:install()
  mod.events:on("map.entered", function() chart.travel:entered(engine.Map.current) end)
  return chart
end

-- Johto, which is read from no game (src/Johto.lua).  `looks`: as above.
local function installOwnRegion(m, engine, region, kanto, mod, scenes, looks)
  local cache, owns, pictures, import = engine.Dataset.cache(), ownsMap(m, region), looks.pictures, looks.import
  m.SaffronStation.lend(cache, kanto.region.tag)
  m.SaffronStation.addDoor(kanto.doors, import.doors, region.places)
  m.RegionMaps.addPrefixes(region, engine.Profile.active().map.prefixes)
  m.RegionDoors.install(engine.Doors, function(mapId) return import.doors:list(mapId) end, owns,
    function() return engine.Map.current end)
  m.RegionStory.wrapTrainers(region, engine.Flags)
  m.RegionWarps.install(region, m.RegionWarps.written(region), engine.MapCatalog)
  m.RegionFloor.wrapCells(engine.ScriptCollision, function() return owns(engine.Map.current) end)
  m.OwnBadges.install(region, engine.FieldMoves, function() return owns(engine.Map.current) end)
  m.RegionFloor.wrapObstacles(kanto.region, kanto.numbers.from.event_objects, engine.FieldMoves,
    function() return owns(engine.Map.current) end)
  local contest = m.BugContest.new(region, engine, mod.save)
  contest:install()
  local ruins = m.RuinSecrets.new(region, engine, scenes)
  ruins:install(mod.hooks)
  local trades = m.JohtoTrades.new(engine)
  trades:install()
  local haircuts, trees = m.Haircuts.new(region, engine), m.FruitTrees.new(region, engine)
  local friend = m.NewBarkFriend.new(engine, mod.save)
  trees:install()
  local league = m.OwnLeague.new(region, engine, HOME, function() return owns(engine.Map.current) end)
  league:install(mod.events)
  local story = newOwnStory(m, engine, region, pictures, kanto,
    { contest, league, m.OddWilds.new(engine), haircuts, trees, m.ElmsTable.new(region, scenes), friend,
      ruins, m.LaprasSong.new(region, engine), m.KurtsWork.new(region, engine), m.CornerPrizes.new(region, engine),
      m.CornerFlip.new(region, engine, scenes), trades, newTrain(m, engine, mod) })
  story:install(function() return friend:name() end)
  m.Boulders.install(region, engine.Field, story.flags, function() return engine.Map.current end)
  lendToOwnRegion(m, engine, region, kanto, owns)
  local progress = m.PhoneProgress.ofJohto(engine, region, owns)
  local again = m.OwnRematches.new(region, engine, story.trainers, m.PhoneTrainers[region.id], progress.badges)
  again:install()
  local wilds = m.OwnWilds.new(region, engine, function() return hourOf(mod) end)
  for _, event in ipairs({ "map.entered", "map.reloaded" }) do mod.events:on(event, function() wilds:refresh() end) end
  local numbers = story.trainers:numbers()
  local chart = installChart(m, engine, region, mod, { owns = owns, progress = progress, wilds = wilds })
  return { region = region, import = import, pictures = pictures, owns = owns, story = story, wilds = wilds,
    again = again, progress = progress, chart = chart, trainer = function(name) return numbers[name] end,
    daily = { contest = contest, haircuts = haircuts } }
end

local function addOwnRegion(m, engine, row, game, kanto)
  local songs, bundle = engine.Constants.of(engine.GameVersion.get()).songs.byName, engine.Space.ensureBundle(nil)
  row.story:addAll(bundle)
  row.again:addTeams()
  m.OwnMaps.install(row.region, row.import, engine, songs, game.data.maps, bundle,
    function(id) return row.chart.places:numberOf(id) end)
  m.SaffronStation.build(game.data.maps, engine.Interactions, kanto.region.tag)
  row.wilds:install(row.import.blocks)
end

-- The engine gives its tiles and sprites a cache of their own when it loads;
-- they are given the one that has the regions.
local function useSharedCache(engine)
  local cache = engine.Dataset.cache()
  engine.Tiles.install(cache)
  engine.OwSprites.install(cache)
end

-- The folder of each map of a region in its import, by the map's id and by its
-- slot there.
local function mapFolders(m, engine, row, maps)
  return m.AsGame.run(engine, row.import.game, function()
    local out = {}
    for id in pairs(maps) do
      local slot = row.owns(id) and engine.MapCatalog.slotKeyFor(id)
      local folder = slot and engine.MapTree.folder(slot)
      if folder then out[id], out[slot] = folder, folder end
    end
    return out
  end)
end

-- The ships of the regions by SuperVoxel69's models (src/SuperVoxel.lua): the
-- fast ferry, also from its bow, and the S.S. ANNE.
local function shipModels(m, kanto)
  local hosts, own = kanto.numbers.to.event_objects.byName, kanto.numbers.from.event_objects.byName
  local first = kanto.region.sprites
  local ferry, anne = own.OBJ_EVENT_GFX_SEAGALLOP + first, own.OBJ_EVENT_GFX_SS_ANNE + first
  local tidal, launch = hosts.OBJ_EVENT_GFX_SS_TIDAL, hosts.OBJ_EVENT_GFX_MR_BRINEYS_BOAT
  return {
    [ferry] = { kind = "ferry", as = tidal, paint = ferry },
    [m.FerryPicture.NUMBER] = { kind = "ferry", as = launch, paint = ferry }, -- the one it turns
    [m.FerryPicture.MOORED] = { kind = "ferry", as = launch, paint = ferry },
    [anne] = { kind = "liner", as = tidal, paint = anne },
  }
end

-- The mods that show the map in three dimensions, if one is there.  `maps` are
-- the game's; Johto's and the player's houses are made of the tiles of `kanto`'s
-- game.
local function fitMapViewers(m, engine, mod, maps, kanto)
  m.MapLayouts.install(engine, function(mapId) return maps[mapId] end)
  local function gameOf(mapId)
    local pair = maps[mapId] and maps[mapId].pair or ""
    local isRegions = false
    for _, region in ipairs({ kanto.region, m.Johto, m.Homes }) do
      isRegions = isRegions or pair:find(region.tag, 1, true) == 1
    end
    return isRegions and kanto.import.game or nil
  end
  if mod.find(m.VoxelDiorama.ID) then
    m.VoxelDiorama.install(engine, m.RegionRules.new(gameOf):answerFamily(engine.Family))
  end
  local other = mod.find(m.SuperVoxel.ID)
  if other then
    local folders = mapFolders(m, engine, kanto, maps)
    local viewer = m.SuperVoxel.new(other.exports.lib, kanto.import, folders, engine.Json.decode)
    local rules = m.RegionRules.new(gameOf):answerFamily(engine.Family):answerVersion(engine.GameVersion)
    if viewer:install(rules) then viewer:installShips(engine.OwSprites, shipModels(m, kanto)) end
  end
end

-- What other mods can ask of a region (src/RegionRows.lua), and what a test
-- can: `land` takes the player to a region as the boat does, `calls` is what
-- makes the POKéPAD ring, `pairs` who fights together, `wayOut` who steps
-- aside.
local function addRegionExports(mod, m, list, voyage, tests)
  function mod.exports.regions() return list:list() end
  -- Whether somebody in the region's DEPT. STORE sells only the six stones.
  function mod.exports.hasStoneClerk(id) return id == m.Starters.HOST.id end
  mod.exports.tests = tests
  tests.hasJohto = m.Johto.open
  function mod.exports.tests.land(regionId)
    for _, shore in ipairs(voyage.shores) do
      if (shore.region or m.Starters.HOST.id) == regionId then return voyage:land(shore) end
    end
  end
end

-- The small helps of COMFORT, in OPTIONS (docs/dev/comfort-plan.md).
-- `homes`: src/OwnHomes.lua.
local function installComforts(m, engine, mod, options, homes)
  local function isOn(key)
    return function() return options:get(key) == "on" end
  end
  m.FreeHm.new(engine, isOn("freeHm"), function() return options:get("menu") == "pokepad" end):install(mod.hooks)
  m.RepelAgain.new(engine, mod.save, isOn("repelAgain")):install()
  m.LowHpBeep.new(function() return options:get("lowHpBeep") end, love.timer.getTime):install(mod.hooks)
  m.DoubleMoney.install(engine.Prize, isOn("doubleMoney"))
  local half = m.HalfPrices.new(engine, isOn("halfPrices"))
  half:install()
  homes.clerks.isCheap = isOn("cheapImprovements")
  m.PremierGift.new(engine):install()
  -- For what another mod charges: `price(n)` is what the player pays.
  function mod.exports.price(amount) return half:price(amount) end
  local gameCopy = m.GameCopy.new(engine)
  m.RetryBosses.new(engine, gameCopy, isOn("retryBosses")):install(mod.hooks)
  local autosave = m.AutoSave.new(engine, gameCopy, mod.storage, isOn("autosave"))
  autosave:install(mod.events, mod.hooks)
  m.AutoSaveRow.install(engine, autosave)
  local quickHeal = m.QuickHeal.new(engine, isOn("quickHeal"))
  quickHeal:install()
  mod.events:on("game.ready", function() quickHeal:add(engine.Space.ensureBundle(nil)) end)
end

-- What the regions have in common: the nurses, and who flies over them.
local function installCommon(m, engine, mod, here)
  local cousins = m.NurseCousins.new(engine, here)
  cousins:install()
  m.BirdShadow.new(engine, here, love.timer.getTime):install(mod.events)
  mod.events:on("game.ready", function() cousins:add(engine.Space.ensureBundle(nil)) end)
end

-- What other mods can ask.
local function addExports(mod, regionOf, dex, characters, starters)
  mod.exports.regionOf = regionOf
  function mod.exports.pokedexBooks(all) return dex:exported(all) end
  function mod.exports.character()
    local character = characters:current()
    return character and character.id
  end
  function mod.exports.trio(regionId)
    local trio = starters:chosen(regionId)
    return trio and trio.id
  end
end

return function(mod)
  mod.exports = mod.exports or {}
  local m = loadModules(mod.path:gsub("[/\\]", ".") .. ".src.")
  local engine = loadEngine(mod)
  m.OwnCalendar.follow(function()
    local day = mod.find("adv_day")
    local now = day and day.exports and day.exports.now
    return now and now()
  end)
  local regions = {}
  for i, region in ipairs(m.Regions) do
    local import = findImport(m, engine, region)
    regions[i] = {
      region = region, import = import, owns = ownsMap(m, region),
      numbers = m.RegionNumbers.new(region, engine.Constants.of(import.game),
        engine.Constants.of(engine.GameVersion.get())),
    }
  end
  for _, row in ipairs(regions) do
    -- Before "game.ready": the title asks then whether a save's map is one of
    -- the game's, and without it there would be no CONTINUE.
    m.RegionMaps.addPrefixes(row.region, engine.Profile.active().map.prefixes)
    installLooks(m, engine, row)
    installStory(m, engine, row)
    installWarps(m, engine, row)
    installPlaces(m, engine, row)
    installRival(m, engine, row)
  end
  local scenes = newStarterScenes(m, engine, mod)
  local looks = installOwnLooks(m, engine, m.Johto, regions[1])
  local johto = m.Johto.open and installOwnRegion(m, engine, m.Johto, regions[1], mod, scenes, looks) or nil
  local walked = { unpack(regions) }
  walked[#walked + 1] = johto
  local function regionOf(mapId)
    for _, row in ipairs(walked) do
      if row.owns(mapId) then return row.region.id end
    end
  end
  local function here() return regionOf(engine.Map.current) or m.Starters.HOST.id end
  local wins = m.WinLog.new(engine, here, mod.save)
  wins:install()
  local homes = m.OwnHomes.new(m.Homes, engine, { kanto = regions[1], save = mod.save, find = mod.find, wins = wins,
    now = function() return clockOf(mod) end })
  homes:install(m.MapThings, m.HostTiles.new(regions[1].import, engine.NativePack.decodePalettes))
  mod.events:on("map.entered", function() homes:entered() end)
  local cast = installCharacters(m, engine, regions, mod)
  dressHeroes(engine, looks.pictures, cast.walk)
  installNewGame(m, engine, regions, cast)
  m.TitleScreen.install(engine.Title, function() return m.TitlePainter.new(mod.path .. "/art/title") end)
  local roamers = installRoamers(m, engine, regions, johto, mod)
  if johto then johto.daily.pack = installPack(m, engine, regions[1], johto.region, roamers, mod) end
  local dex = installMaps(m, engine, regions, mod, roamers, johto and johto.chart)
  local list = m.RegionRows.new(engine, regions, { id = m.Starters.HOST.id, name = "HOENN",
    owns = function(mapId) return regionOf(mapId) == nil end })
  local everywhere = withOwnRegion(engine, list, johto and johto.progress)
  homes.regions = everywhere
  local levels, options = installLevels(m, engine, everywhere, mod)
  local voyage = installVoyage(m, engine, walked, mod.find, levels)
  local lock = installLock(m, engine, everywhere, mod, options, voyage)
  installStarters(scenes, engine, regions)
  local mapmaker, later = installMapmaker(m, engine, voyage, scenes.starters, mod,
    newHunt(m, engine, regions, mod, { roamers = roamers, screen = dex.screen }), lock.limit)
  local trio = installTrio(m, engine, mod, regions[1])
  if johto then installJohtoItems(m, engine, mod) end
  local function region(id) return rowOf(list, johto, id) end
  local kanto = region(regions[1].region.id)
  local trainers = installRematches(m, engine, mod, kanto, johto)
  installHoennRematches(m, engine, region(m.Starters.HOST.id), lock.limit)
  local together = installPairs(m, engine, mod, kanto)
  local wayOut = installWayOut(m, engine, mod)
  local mothers = installMothers(m, engine, cast.characters, voyage)
  local contacts
  local dayCares = installDayCares(m, engine, mod, here, region, function(id) return contacts:isOn(id) end)
  contacts = newContacts(m, engine, mod, regions[1], kanto, johto,
    { trainers = trainers, mapmaker = function() return later:news() end, dayCares = dayCares,
      mothers = mothers })
  local calls = installCalls(m, engine, mod, region, { contacts = contacts, mothers = mothers,
    trainers = trainers, voyage = voyage, homes = homes })
  local pictures = newPictures(m, engine, regions[1])
  local air = kantosAir(m, engine, mod, kanto, regions[1].region.sprites)
  local stations = { kanto = m.RadioKanto.stations(air),
    [m.Starters.HOST.id] = m.RadioHoenn.stations(hoennsAir(m, engine, region(m.Starters.HOST.id))) }
  local radio = newRadio(m, engine, mod, here, pictures, stations)
  homes.jukebox.radio = radio
  installPokepad(m, engine, mod, options, { here = here, limit = lock.limit,
    today = newToday(m, engine, mod, johto, here, trainers, air), radio = radio,
    phone = newPhone(m, engine, { contacts = contacts, here = here, pictures = pictures,
      call = function(call) calls.box:start(call) end }) })
  m.HoennNumbers.new(engine, mod.save, function() return options:get("menu") == "pokepad" end):install(mod.hooks)
  local look = m.PadMap.new(engine, dex.screen, function()
    return options:get("menu") == "pokepad" and options:get("screens") == "pokepad"
  end)
  dex.screen:wear(look)
  local maps = m.MapPictures.new(engine, look, dex.screen, m.Starters.HOST.id)
  function mod.exports.regionMaps() return maps:list() end
  m.TextBoxes.new(engine, function() return options:get("boxes") == "paper" end):install()
  m.BigBall.install(engine.TransitionChrome, love.graphics)
  m.RunAnywhere.install(engine.Player)
  installComforts(m, engine, mod, options, homes)
  installCommon(m, engine, mod, here)
  installPassport(m, engine, regions, { here = here, save = mod.save, voyage = voyage, dex = dex })
  m.RegionSaves.install(mod.id, engine.SaveData, regionOf, engine.HealLocations)
  mod.events:on("game.ready", function(event)
    for _, row in ipairs(regions) do addRegion(m, engine, row, event.game) end
    if johto then addOwnRegion(m, engine, johto, event.game, regions[1]) end
    homes:addAll(event.game.data.maps)
    addMothersWords(m, engine, mothers, regions[1].region, johto)
    m.RadioGivers.install(engine, engine.Space.ensureBundle(nil), heldRadio(m, engine).id, regions[1].numbers,
      m.Johto.open)
    addStarters(scenes, engine, regions)
    addVoyage(m, engine, voyage, scenes, event.game.data.maps, lock.foretell)
    local specials = regions[1].numbers.to.specials.byName
    mapmaker:addAll(specials, event.game.data.maps)
    later:addAll(specials, event.game.data.maps)
    trio:addAll(event.game.data.maps)
    m.FishSeller.install(engine, regions[1], event.game.data.maps)
    m.StoneClerk.install(engine, event.game.data.maps)
    m.MapCries.install(engine.Space, regions[1].numbers.to.species.byName, event.game.data.maps)
    m.NavScenes.install(engine, engine.Space.ensureBundle(nil),
      { flags = regions[1].numbers.to.flags.byName, specials = specials },
      function() return options:get("menu") == "pokepad" end)
    useSharedCache(engine)
  end)
  -- After the other mods' own, which is when they change the engine.
  mod.events:on("game.ready", function(event)
    fitMapViewers(m, engine, mod, event.game.data.maps, regions[1])
  end, LAST)
  addExports(mod, regionOf, dex, cast.characters, scenes.starters)
  addRegionExports(mod, m, list, voyage, { calls = calls, pairs = together, wayOut = wayOut })
end
