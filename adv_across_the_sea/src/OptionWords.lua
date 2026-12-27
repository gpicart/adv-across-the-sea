-- What the bottom line of OPTIONS says of each row, on one line of the
-- POKéPAD.  A row that is not here has its section's (src/OptionSections.lua).
local OptionWords = {}

OptionWords.HELP = {
  ["adv_across_the_sea.freeHm"] = "The HM and its badge are enough.",
  ["adv_across_the_sea.repelAgain"] = "Asks to use another when one ends.",
  ["adv_across_the_sea.quickHeal"] = "The nurse heals at once.",
  ["adv_across_the_sea.autosave"] = "Saves by itself, apart from your save.",
  ["adv_across_the_sea.lowHpBeep"] = "The alarm of the red HP bar.",
  ["adv_across_the_sea.doubleMoney"] = "Trainers pay twice as much.",
  ["adv_across_the_sea.halfPrices"] = "Every shop charges half.",
  textSpeed = "How fast the words come out.",
  speedOverworld = "How fast the world goes.",
  speedBattle = "How fast battles go.",
  speedMenu = "How fast the menus go.",

  musicVol = "How loud the music is.",
  sfxVol = "How loud everything else is.",
  sound = "STEREO is best with headphones.",
  musicFilter = "Makes the music softer.",
  audioMode = "The game's music, a mod's, or both.",

  ["adv_across_the_sea.menu"] = "What START opens.",
  ["adv_across_the_sea.screens"] = "The BAG, team, OPTIONS and shops.",
  ["adv_across_the_sea.boxes"] = "The boxes people talk in.",
  frameType = "The edge of the game's own boxes.",
  zoom = "How much of the map is in sight.",
  tilt = "Lays the map down, as if in 3D.",
  videoMode = "In a window or on the whole screen.",
  orientation = "Which way up the phone is.",
  uiLayout = "Where the menus go on a wide window.",
  uiLetterbox = "What is around the menus.",
  faithfulRes = "Locks the window to this size.",
  screenPos = "Where the game is in the window.",
  voidFill = "What is seen past a map's edge.",
  shaderfx = "A filter over the picture.",
  shaderfx2 = "Another, on top of the first.",
  fpsCap = "The most pictures a second.",
  vsync = "Stops the picture from tearing.",
  logicClock = "59.73HZ is the real machine's.",
  performance = "Lower it if the game is slow.",

  controls = "Choose the key of each button.",
  buttonMode = "What L and R do.",
  touchControls = "The buttons on the screen.",
  haptics = "The phone shakes at each touch.",
  hotbar = "The bar with the extra keys.",

  battleScene = "Shows what each move looks like.",
  battleStyle = "SET: no change after a knock-out.",
  ["adv_battle.hud"] = "The new boxes and buttons.",
  ["adv_battle.lastBall"] = "SELECT throws the last BALL again.",
  ["adv_battle.catchChance"] = "How likely the BALL is to catch.",

  ["adv_challenge.trainerAi"] = "How well trainers choose moves.",
  ["adv_challenge.difficulty"] = "HARD and ULTRA bring better teams.",
  ["adv_challenge.trainerDex"] = "NATIONAL: teams of every region.",
  ["adv_across_the_sea.levels"] = "Badges make other regions stronger.",
  ["adv_challenge.levelScaling"] = "Trainers keep up with your levels.",
  ["adv_challenge.wildScaling"] = "So do the wild POKéMON.",
  ["adv_challenge.scaleFrom"] = "Which of your levels count.",
  ["adv_challenge.levelCap"] = "No level over the next LEADER's.",
  ["adv_challenge.expShare"] = "Who gets EXP. after a battle.",
  ["adv_challenge.expRate"] = "How much EXP. a battle gives.",
  ["adv_challenge.rematch"] = "Who fights you a second time.",

  ["adv_dex.wild"] = "Which wild POKéMON there are.",
  ["adv_dex.timeOfDay"] = "Some come by day, some by night.",
  ["adv_dex.tradeEvos"] = "They evolve without a trade.",
  ["adv_dex.shinyOdds"] = "How often a POKéMON is shiny.",
  ["adv_dex.dexnav"] = "What lives where you stand.",
  ["adv_dex.dexnavCall"] = "Calls one of them to battle.",
  ["adv_dex.dexnavChain"] = "Each one in a row is better.",
  ["adv_dex.dexStyle"] = "The look of the POKéDEX.",

  ["adv_moves.split"] = "Physical or special, by the move.",
  ["adv_moves.mark"] = "Shows which one each move is.",
  ["adv_moves.fairy"] = "The FAIRY type.",
  ["adv_moves.movedata"] = "Power, PP and type of the moves.",
  ["adv_moves.movesets"] = "What POKéMON learn by level.",
  ["adv_moves.newmoves"] = "75 moves of the later games.",
  ["adv_moves.itemdata"] = "What held items are worth.",
  ["adv_moves.itemshops"] = "A second clerk in every MART.",
  ["adv_moves.bagspace"] = "How much fits in the BAG.",
  ["adv_moves.tms"] = "A TM is not used up.",
  ["adv_moves.tutors"] = "Tutors teach as often as asked.",
  ["adv_moves.relearn"] = "Forgotten moves, from the team.",
  ["adv_moves.dexmoves"] = "A page of moves in the POKéDEX.",
  ["adv_moves.trainers"] = "Who changes EVs, IVs and natures.",

  ["adv_day.dayLength"] = "How long a day of the game is.",
  ["adv_day.colors"] = "The light of each hour.",
  ["adv_day.lights"] = "Windows and lamps, by night.",
  ["adv_day.myLight"] = "The one you carry, by night.",

  mods = "See, change or turn off each one.",
  eventTickets = "Tickets to the far-off islands.",
}

-- They can be OFF, but have more than two values: no switch.
OptionWords.IS_LONG = {
  ["adv_across_the_sea.lowHpBeep"] = true,
  musicFilter = true, faithfulRes = true, tilt = true, shaderfx = true, shaderfx2 = true, haptics = true,
  ["adv_challenge.levelScaling"] = true, ["adv_challenge.levelCap"] = true, ["adv_challenge.rematch"] = true,
  ["adv_moves.trainers"] = true, ["adv_day.myLight"] = true,
}

return OptionWords
