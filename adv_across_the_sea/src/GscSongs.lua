-- How the band plays each song of Crystal: what a row says is told in
-- src/GscArranger.lua.  There are no notes here: they are read from the
-- player's own import.
local GscSongs = {}

local LONG, HALVES = "x===============", "x=======x======="
local OFF = "..x...x...x...x."
local RISE, ROCK = "1...2...3...2...", "1.2.3.2.1.2.3.2."
local WALTZ = "x==========="

-- What is added to a song: chords that are held, a chord struck now and then,
-- and its notes one by one.
local function held(who, level, pattern, more)
  local part = more or {}
  part[1], part[2], part.level = who, pattern or HALVES, level or 1
  part.floor, part.notes = part.floor or 55, part.notes or 1
  return part
end

local STRUCK_FROM = { guitar = 62, pizzicato = 64, harp = 67 } -- lower, their recordings sound dull
local function struck(who, level, pattern, more)
  local part = held({ who, "pluck" }, level or 0.8, pattern or OFF, more)
  part.floor = STRUCK_FROM[who] or part.floor
  part.gate, part.notes = part.gate or 0.7, 2
  return part
end

local function rolled(who, level, pattern, more)
  local part = held(who, level or 0.8, pattern or ROCK, more)
  part.floor = part.floor == 55 and 60 or part.floor
  return part
end

-- The kettledrums, on the root of the chord.
local function drummed(pattern, level, more)
  return held("timpani", level or 0.9, pattern, more or { floor = 40 })
end

-- Notes that run without stopping, on the chip: they take no voice from the
-- others.
local function running(level, pattern, more)
  return rolled("arp", level or 0.7, pattern or ROCK, more)
end

local function battle(lead, row)
  row.lead, row.second, row.bass = lead, row.second or "square", row.bass or "finger"
  row.drums, row.crash = row.drums or "battle", true
  if row.tenor == nil then row.tenor = "saw" end
  row.also = { "echo", 0, 0.55 }
  row.intro = { lead = "strings" } -- what runs is for strings: a trumpet stumbles
  row.parts = row.parts or { held("strings", 0.9), drummed("r.......r.....r.") }
  return row
end

local function encounter(lead, second, bass, drums, parts)
  return { lead = lead, second = second, bass = bass, drums = drums, parts = parts, turn = 4 }
end

local TOWNS = {
  NewBarkTown = { lead = { "flute", "strings" }, second = "piano", bass = "fretless", drums = "shaker",
    parts = { held("strings", 0.8, LONG) } },
  CherrygroveCity = { lead = { "flute", "horn" }, second = "guitar", bass = "fretless", drums = "light",
    parts = { held("strings", 0.75, LONG), rolled("celesta", 0.45, RISE, { floor = 72 }) } },
  VioletCity = { lead = { "flute", "horn" }, second = "guitar", bass = "finger", drums = "light",
    parts = { held("strings", 0.8, LONG) } },
  AzaleaTown = { lead = { "accordion", "horn" }, second = "marimba", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.7) } },
  GoldenrodCity = { lead = { "flute", "horn" }, also = { "soft", 0, 0.75 }, second = "piano", bass = "slap",
    drums = "parade", parts = { held("strings", 0.85), running(0.55, "1.3.2.3.1.3.2.3.") } },
  EcruteakCity = { lead = { "strings", "horn" }, also = false, second = "harp", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.6, LONG), running(0.35, "1...2...3...2...") } },
  PokemonCenter = { lead = { "celesta", "flute" }, also = { "soft", 0, 0.7 }, second = "strings", bass = "finger",
    drums = "shaker", parts = { running(0.7, "1.3.2.3.1.3.2.3.") } },
  ElmsLab = { lead = { "flute", "horn" }, second = "piano", bass = "fretless", drums = "shaker",
    parts = { held("strings", 0.7, LONG) } },
  Gym = { lead = { "trumpet", "strings" }, also = { "soft", 0, 0.7 }, second = "horn", bass = "low",
    drums = "epic", crash = true, window = 72, parts = { held("strings", 0.7), drummed("r.....r.r.......") } },
  GameCorner = { lead = { "trumpet", "accordion" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  DancingHall = { lead = { "flute", "strings" }, second = "harp", bass = "fretless", drums = "sneak",
    parts = { struck("harp", 0.5, "x.......x.......") } },
  NationalPark = { lead = { "flute", "strings", "horn", "trumpet" }, also = { "soft", 0, 0.8 }, second = "harp",
    bass = "low", drums = { "soft", "light", "epic", "epic" }, crash = 2,
    parts = { held("strings", 0.95), drummed("r.......r...r...", 1, { floor = 40, from = 2 }),
      running(0.55, ROCK, { from = 1 }) } },
  BugCatchingContest = { lead = { "trumpet", "flute" }, second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato", 0.7) } },
  ContestResults = { lead = "flute", second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato") } },
}

local ROADS = {
  Route29 = { lead = { "flute", "trumpet" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.75), struck("guitar", 0.5) } },
  Route30 = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.75) } },
  Route36 = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "pop",
    parts = { held("strings", 0.8) } },
  Route37 = { lead = { "accordion", "horn" }, second = "guitar", bass = "tuba", drums = "shuffle",
    parts = { struck("piano", 0.55) } },
  LakeOfRage = { lead = { "horn", "trumpet" }, second = "steel", bass = "finger", drums = "march",
    parts = { held("strings", 0.85) } },
  Route26 = { lead = { "trumpet", "horn" }, also = { "soft", 0, 0.8 }, second = "strings", bass = "low",
    drums = "epic", crash = true, parts = { held("strings", 0.9), drummed("r..r..r.r.......", 1), running(0.6) } },
  Bicycle = { lead = { "accordion", "flute" }, also = { "soft", 0, 0.7 }, second = "piano", bass = "finger",
    drums = "parade", parts = { held("strings", 0.7), running(0.5) } },
  Surf = { beats = 3, half = 3, lead = { "strings", "flute" }, also = { "soft", 0, 0.7 }, second = "harp",
    bass = "fretless", drums = "waltz", parts = { held("strings", 0.7, WALTZ) } },
  SSAqua = { lead = { "accordion", "trumpet" }, second = "guitar", bass = "slap", drums = "dance",
    parts = { struck("piano", 0.55) } },
  MagnetTrain = { lead = "trumpet", second = "horn", bass = "synth", drums = "fast", parts = { held("strings") } },
}

local CAVES = {
  UnionCave = { lead = { "strings", "horn" }, also = false, second = "piano", bass = "low", tenor = "piano",
    drums = "dark", parts = { held("strings", 0.7, LONG) } },
  DarkCave = { lead = { "strings", "celesta" }, also = false, second = "horn", bass = "low", tenor = "piano",
    drums = "dark", parts = { held("strings", 0.7, LONG) } },
  SproutTower = { lead = { "flute", "strings" }, second = "harp", bass = "fretless", drums = "sneak",
    parts = { held("strings", 0.5, HALVES) } },
  TinTower = { lead = { "flute", "organ" }, second = "harp", bass = "tuba", drums = "dark",
    parts = { held("strings", 0.75, LONG) } },
  BurnedTower = { lead = { "organ", "strings" }, second = "horn", bass = "tuba", drums = "dark",
    parts = { rolled("celesta", 0.45, RISE, { floor = 72 }) } },
  Lighthouse = { lead = { "flute", "horn" }, second = "harp", bass = "fretless", drums = "light",
    parts = { held("strings", 0.7, LONG) } },
  DragonsDen = { lead = { "horn", "strings" }, also = false, second = "harp", bass = "low", drums = "sneak",
    parts = { held("strings", 0.7, LONG), drummed("r.......r.......", 0.8) } },
  RuinsOfAlphInterior = { lead = "organ", second = "bells", bass = "tuba", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  IndigoPlateau = { beats = 3, half = 3, lead = { "trumpet", "horn", "trumpet" }, also = { "soft", 1, 0.7 },
    second = "strings", bass = "low", drums = "triple", crash = true,
    parts = { drummed("r...r.r.r...", 1), running(0.6, "1.2.3.2.3.2.") } },
  VictoryRoad = { lead = { "horn", "strings" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.8, LONG) } },
  RocketHideout = { lead = { "horn", "strings" }, second = "pizzicato", bass = "synth", drums = "sneak",
    parts = { held("strings", 0.7, LONG) } },
  LakeOfRageRocketRadio = { lead = "bells", second = "celesta", bass = "tuba" },
  RuinsOfAlphRadio = { lead = "organ", second = "bells", bass = "tuba" },
}

local BATTLES = {
  JohtoWildBattle = battle({ "trumpet", "strings" }, {}),
  JohtoWildBattleNight = battle({ "horn", "strings" }, {}),
  JohtoTrainerBattle = battle({ "trumpet", "horn" }, {}),
  JohtoGymBattle = battle({ "trumpet", "strings" }, { drums = "fast" }),
  ChampionBattle = battle({ "trumpet", "strings" }, { drums = "fast", second = "horn", bass = "low", tenor = false,
    parts = { held("strings", 1), drummed("r..r..r.r..r..rr", 1), running(0.6, "1232123212321232") } }),
  RivalBattle = battle({ "trumpet", "strings" }, { drums = "fast", second = "horn", bass = "low", tenor = false,
    parts = { held("strings", 0.8), drummed("r.....r.r.......", 1), running(0.5, "1232123212321232") } }),
  RocketBattle = battle({ "horn", "trumpet" }, { bass = "synth" }),
  SuicuneBattle = battle({ "strings", "trumpet" }, { drums = "fast" }),
  KantoWildBattle = battle({ "trumpet", "strings" }, {}),
  KantoTrainerBattle = battle({ "trumpet", "horn" }, {}),
  KantoGymBattle = battle({ "trumpet", "strings" }, { drums = "fast" }),
}

local MEETINGS = {
  LookRival = encounter("trumpet", "horn", "finger", "battle", { held("strings", 0.8) }),
  AfterTheRivalFight = encounter("trumpet", "horn", "finger", "march", { held("strings", 0.8) }),
  LookRocket = encounter("horn", "strings", "synth", "sneak", { held("strings", 0.7) }),
  RocketTheme = encounter({ "horn", "trumpet" }, "strings", "synth", "pop", { held("strings", 0.7) }),
  LookYoungster = encounter("trumpet", "marimba", "slap", "pop", { struck("guitar", 0.6) }),
  LookLass = encounter("flute", "pizzicato", "fretless", "light", { struck("guitar", 0.5) }),
  LookBeauty = encounter("flute", "piano", "slap", "pop", { struck("guitar", 0.6) }),
  LookHiker = encounter("tuba", "marimba", "finger", "walk", { struck("pizzicato", 0.6) }),
  LookOfficer = encounter("organ", "trumpet", "slap", "pop", { held("strings", 0.7) }),
  LookPokemaniac = encounter("accordion", "marimba", "fretless", "sneak"),
  LookSage = encounter("flute", "harp", "fretless", "sneak"),
  LookKimonoGirl = encounter("flute", "harp", "fretless", "soft"),
  LookMysticalMan = encounter("accordion", "piano", "slap", "dance", { struck("guitar", 0.6) }),
  Clair = encounter({ "trumpet", "strings" }, "horn", "finger", "march", { held("strings", 0.7) }),
  ProfOak = encounter({ "horn", "flute" }, "guitar", "finger", "march", { held("strings", 0.7) }),
  Mom = encounter("flute", "guitar", "fretless", "light", { held("strings", 0.6, LONG) }),
  ShowMeAround = encounter({ "flute", "accordion" }, "marimba", "slap", "pop", { struck("guitar", 0.6) }),
}

-- The trumpets only mark the beat, as in the game's own: a tune of short notes
-- is for the flute.
local function won()
  return { intro = { lead = "horn" }, lead = "flute", also = { "soft", 0, 0.8 }, second = "square", bass = "tuba",
    drums = "parade", turn = 4, parts = { held("strings", 0.8),
      held("trumpet", 0.6, "x...x.x.x...x.x.", { floor = 60, gate = 0.6 }) } }
end

local MOMENTS = {
  WildPokemonVictory = won(),
  TrainerVictory = { intro = { lead = "strings" }, lead = "flute", also = { "soft", 0, 0.8 }, second = "strings",
    bass = "fretless", drums = "parade", turn = 4, parts = { held("horn", 0.6, HALVES), running(0.6) } },
  GymLeaderVictory = { intro = { lead = "strings" }, lead = { "flute", "horn" }, also = { "soft", 0, 0.8 },
    second = "horn", bass = "low", drums = "epic", turn = 4, crash = true,
    parts = { held("strings", 0.9), drummed("r.......r...r...") } },
  SuccessfulCapture = won(),
  Evolution = { lead = "strings", second = "harp", bass = "tuba", drums = "light",
    parts = { rolled("celesta", 0.5, ROCK, { floor = 72 }) } },
  HealPokemon = { roles = { lead = 2, second = 1, bass = 3 }, lead = "harp",
    also = { "soft", 0, 0.5 }, second = "harp", seconds = 0.6, bass = "low" },
  HallOfFame = { lead = { "trumpet", "horn" }, second = "harp", bass = "tuba", drums = "march",
    parts = { held("strings", 0.85) } },
  Credits = { lead = { "trumpet", "flute", "horn" }, second = "guitar", bass = "finger", drums = "pop", crash = true,
    parts = { held("strings", 0.85) } },
  PostCredits = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
  TitleScreen = { lead = { "trumpet", "horn" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.9) } },
  CrystalOpening = { lead = "strings", second = "horn", bass = "synth", drums = "dark",
    parts = { held("strings", 0.7) } },
  GoldSilverOpening = { lead = "flute", second = "harp", bass = "fretless", parts = { held("strings", 0.7, LONG) } },
  GoldSilverOpening2 = { lead = "trumpet", second = "horn", bass = "tuba", drums = "march",
    parts = { held("strings", 0.8) } },
  MainMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  PokemonLullaby = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.5, LONG) } },
  PokemonMarch = { lead = { "trumpet", "flute" }, second = "horn", bass = "tuba", drums = "march" },
  PokeFluteChannel = { lead = "flute", second = "harp", bass = "fretless" },
  BuenasPassword = { lead = { "accordion", "flute" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  PokemonChannel = { lead = "trumpet", second = "piano", bass = "slap", drums = "pop" },
  ProfOaksPokemonTalk = { lead = "flute", second = "guitar", bass = "fretless", drums = "light" },
  MobileAdapterMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  MobileAdapter = { lead = "flute", second = "piano", bass = "slap", drums = "pop" },
  MobileCenter = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  Printer = { lead = "marimba", second = "marimba", bass = "fretless" },
  BattleTowerTheme = { lead = { "trumpet", "horn" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.85) } },
  BattleTowerLobby = { lead = { "flute", "trumpet" }, second = "piano", bass = "slap", drums = "light",
    parts = { struck("guitar", 0.6) } },
}

-- The short ones.  Crystal has them among its sounds.
local function jingle(lead, second)
  return { lead = lead, second = second, bass = "tuba", turn = 4, enters = 0, parts = { held("strings", 0.8) } }
end
local JINGLES = {
  Sfx_Item = jingle("trumpet", "horn"), Sfx_KeyItem = jingle("trumpet", "horn"), Sfx_GetTm = jingle("trumpet", "horn"),
  Sfx_GetBadge = jingle("trumpet", "horn"), Sfx_LevelUp = jingle("trumpet", "horn"),
  Sfx_CaughtMon = jingle("trumpet", "horn"), Sfx_RegisterPhoneNumber = jingle("flute", "marimba"),
}

-- Kanto's, as Crystal has them.
local KANTO = {
  PalletTown = { lead = { "flute", "horn" }, second = "guitar", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.7, LONG) } },
  ViridianCity = { lead = { "flute", "trumpet" }, second = "guitar", bass = "finger", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  CeladonCity = { lead = { "accordion", "flute" }, second = "piano", bass = "fretless", drums = "light",
    parts = { struck("guitar", 0.6) } },
  LavenderTown = { lead = { "organ", "celesta" }, second = "bells", bass = "tuba",
    parts = { held("strings", 0.6, LONG) } },
  VermilionCity = { lead = { "accordion", "horn" }, second = "guitar", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  Route1 = { lead = { "flute", "horn" }, second = "pizzicato", bass = "finger", drums = "walk",
    parts = { struck("guitar", 0.6) } },
  Route2 = { lead = { "flute", "trumpet" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route3 = { lead = { "trumpet", "flute" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route12 = { lead = { "trumpet", "horn" }, second = "guitar", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  MtMoon = { lead = { "celesta", "strings" }, second = "piano", bass = "fretless", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  MtMoonSquare = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
}

-- How loud each one has to be to sound like the game's own (measured).
-- A flute is thin by itself: in the game's songs a square plays along with it.
-- The other square is taken where there are struck chords.
local function lined(row)
  local names = type(row.lead) == "table" and row.lead or { row.lead }
  local hasFlute, isStruck = false, false
  for _, name in ipairs(names) do hasFlute = hasFlute or name == "flute" end
  for _, part in ipairs(row.parts or {}) do isStruck = isStruck or type(part[1]) == "table" end
  if not hasFlute or row.also ~= nil then return end
  row.also, row.leads, row.seconds = { isStruck and "lining" or "soft", 0, 0.75 }, 0.8, 0.8
end

local LEVELS = {
  AfterTheRivalFight = 1.13, AzaleaTown = 1.21, BattleTowerLobby = 1.22, BattleTowerTheme = 1.15, Bicycle = 1.05,
  BuenasPassword = 1.21, BugCatchingContest = 1.02, BurnedTower = 1.03, CeladonCity = 1.23, ChampionBattle = 1.16,
  CherrygroveCity = 1.02, Clair = 1.17, ContestResults = 1.3, Credits = 1.18, CrystalOpening = 0.98,
  DancingHall = 1.23, DarkCave = 0.97, DragonsDen = 1.02, EcruteakCity = 1.37, ElmsLab = 1.21, Evolution = 1.17,
  GameCorner = 1.16, GoldSilverOpening = 1.5, GoldSilverOpening2 = 0.91, GoldenrodCity = 1.22, Gym = 1.02,
  GymLeaderVictory = 1.15, HallOfFame = 1.28, HealPokemon = 1.6, IndigoPlateau = 0.9, JohtoGymBattle = 1.15,
  JohtoTrainerBattle = 1.19, JohtoWildBattle = 1.21, JohtoWildBattleNight = 1.22, KantoGymBattle = 1.17,
  KantoTrainerBattle = 1.27, KantoWildBattle = 1.36, LakeOfRage = 1.07, LakeOfRageRocketRadio = 1.45,
  LavenderTown = 1.05, Lighthouse = 1.02, LookBeauty = 1.37, LookHiker = 1.24, LookKimonoGirl = 1.39,
  LookLass = 1.48, LookMysticalMan = 1.21, LookOfficer = 1.19, LookPokemaniac = 1.43, LookRival = 1.14,
  LookRocket = 1.47, LookSage = 1.3, LookYoungster = 1.52, MagnetTrain = 0.87, MainMenu = 1.4, MobileAdapter = 1.09,
  MobileAdapterMenu = 1.39, MobileCenter = 1.14, Mom = 1.48, MtMoon = 1.1, MtMoonSquare = 1.24, NationalPark = 0.99,
  NewBarkTown = 1.36, PalletTown = 1.22, PokeFluteChannel = 1.21, PokemonCenter = 1.14, PokemonChannel = 1.15,
  PokemonLullaby = 1.18, PokemonMarch = 1.12, PostCredits = 1.28, Printer = 3.02, ProfOak = 1.04,
  ProfOaksPokemonTalk = 1.25, RivalBattle = 1.17, RocketBattle = 1.28, RocketHideout = 1.16, RocketTheme = 1.35,
  Route1 = 1.38, Route12 = 1.12, Route2 = 1.25, Route26 = 1.02, Route29 = 1.17, Route3 = 1.13, Route30 = 1.18,
  Route36 = 1.17, Route37 = 1.02, RuinsOfAlphInterior = 1.18, RuinsOfAlphRadio = 1.46, SSAqua = 1.29,
  Sfx_CaughtMon = 1.3, Sfx_GetBadge = 1.38, Sfx_GetTm = 1.53, Sfx_Item = 1.69, Sfx_KeyItem = 1.25,
  Sfx_LevelUp = 1.27, Sfx_RegisterPhoneNumber = 1.41, ShowMeAround = 1.36, SproutTower = 1.01,
  SuccessfulCapture = 1.5, SuicuneBattle = 1.18, Surf = 1, TinTower = 1.05, TitleScreen = 1.09,
  TrainerVictory = 1.28, UnionCave = 1.03, VermilionCity = 1.13, VictoryRoad = 1.17, VioletCity = 1.15,
  ViridianCity = 1.23, WildPokemonVictory = 1.5,
}

GscSongs.byName = {}
for _, list in ipairs({ TOWNS, ROADS, CAVES, BATTLES, MEETINGS, MOMENTS, JINGLES, KANTO }) do
  for name, row in pairs(list) do
    lined(row)
    row.level = LEVELS[name]
    GscSongs.byName[name] = row
  end
end

return GscSongs
