-- How the band plays each song of Crystal: what a row says is told in
-- src/GscArranger.lua.  There are no notes here: they are read from the
-- player's own import.
local GscSongs = {}

local LONG, HALVES = "x===============", "x=======x======="
local OFF = "..x...x...x...x."
local RISE, ROCK = "1...2...3...2...", "1.2.3.2.1.2.3.2."
local WALTZ, WALTZ_CHOPS = "x===========", "....x...x..."

-- What is added to a song: chords that are held, a chord struck now and then,
-- and its notes one by one.
local function held(who, level, pattern, more)
  local part = more or {}
  part[1], part[2], part.level = who, pattern or HALVES, level or 1
  part.floor, part.notes = part.floor or 55, part.notes or 1
  return part
end

local function struck(who, level, pattern, more)
  local part = held({ who, "pluck" }, level or 0.8, pattern or OFF, more)
  part.gate, part.notes = part.gate or 0.7, 2
  return part
end

local function rolled(who, level, pattern, more)
  local part = held(who, level or 0.8, pattern or ROCK, more)
  part.floor = part.floor == 55 and 60 or part.floor
  return part
end

local function battle(lead, row)
  row.lead, row.second, row.bass = lead, row.second or "square", row.bass or "finger"
  row.tenor, row.drums, row.crash = row.tenor or "saw", row.drums or "battle", true
  row.also = { "echo", 0, 0.55 }
  row.parts = row.parts or { held("strings", 0.9) }
  return row
end

local function encounter(lead, second, bass, drums, parts)
  return { lead = lead, second = second, bass = bass, drums = drums, parts = parts, turn = 4 }
end

local TOWNS = {
  NewBarkTown = { lead = { "flute", "strings" }, also = { "soft", 0, 0.75 }, leads = 0.8, second = "piano",
    seconds = 0.8, bass = "fretless", drums = "shaker", parts = { held("strings", 0.8, LONG) } },
  CherrygroveCity = { lead = { "oboe", "flute" }, second = "guitar", bass = "fretless", drums = "light",
    parts = { held("strings", 0.75, LONG), rolled("celesta", 0.45, RISE, { floor = 72 }) } },
  VioletCity = { lead = { "flute", "horn" }, second = "guitar", bass = "finger", drums = "light",
    parts = { held("strings", 0.8, LONG) } },
  AzaleaTown = { lead = { "oboe", "accordion" }, second = "marimba", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.7) } },
  GoldenrodCity = { lead = { "trumpet", "whistle" }, second = "guitar", bass = "slap", drums = "pop",
    parts = { held("strings", 0.7, LONG), struck("piano", 0.5, "..x..x....x..x..") } },
  EcruteakCity = { lead = { "panpipe", "flute" }, second = "koto", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.65, LONG) } },
  PokemonCenter = { lead = { "flute", "glock" }, second = "piano", bass = "fretless", drums = "light",
    parts = { struck("guitar", 0.6) } },
  ElmsLab = { lead = { "flute", "horn" }, also = { "soft", 0, 0.75 }, leads = 0.8, second = "piano",
    seconds = 0.8, bass = "fretless", drums = "shaker", parts = { held("strings", 0.7, LONG) } },
  Gym = { lead = { "trumpet", "strings" }, second = "horn", bass = "finger", drums = "march", window = 72,
    parts = { held("strings", 0.7) } },
  GameCorner = { lead = { "trumpet", "accordion" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  DancingHall = { lead = { "panpipe", "flute" }, second = "koto", bass = "fretless", drums = "sneak",
    parts = { struck("koto", 0.5, "x.......x.......") } },
  NationalPark = { lead = { "oboe", "flute" }, second = "harp", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.8, LONG) } },
  BugCatchingContest = { lead = { "trumpet", "flute" }, second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato", 0.7) } },
  ContestResults = { lead = "flute", second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato") } },
}

local ROADS = {
  Route29 = { lead = { "flute", "trumpet" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.75), struck("guitar", 0.5) } },
  Route30 = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.75), struck("guitar", 0.5) } },
  Route36 = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "pop",
    parts = { held("strings", 0.8), struck("guitar", 0.5) } },
  Route37 = { lead = { "accordion", "oboe" }, second = "guitar", bass = "tuba", drums = "shuffle",
    parts = { struck("piano", 0.55), held("strings", 0.6, LONG) } },
  LakeOfRage = { lead = { "horn", "trumpet" }, second = "steel", bass = "finger", drums = "march",
    parts = { held("strings", 0.85) } },
  Route26 = { lead = { "trumpet", "strings" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.9) } },
  Bicycle = { lead = { "trumpet", "whistle" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  Surf = { beats = 3, half = 3, lead = { "strings", "flute" }, second = "harp", bass = "fretless", drums = "waltz",
    parts = { struck("guitar", 0.5, WALTZ_CHOPS) } },
  SSAqua = { lead = { "accordion", "trumpet" }, second = "guitar", bass = "slap", drums = "dance",
    parts = { struck("piano", 0.55) } },
  MagnetTrain = { lead = "trumpet", second = "horn", bass = "synth", drums = "fast", parts = { held("strings") } },
}

local CAVES = {
  UnionCave = { lead = { "panpipe", "oboe" }, second = "marimba", bass = "fretless", drums = "dark",
    parts = { held("strings", 0.7, LONG, { floor = 48 }) } },
  DarkCave = { lead = { "panpipe", "celesta" }, second = "bells", bass = "fretless", drums = "dark",
    parts = { held("cello", 0.8, LONG, { floor = 43 }) } },
  SproutTower = { lead = { "panpipe", "koto" }, second = "koto", bass = "fretless", drums = "sneak",
    parts = { held("cello", 0.5, HALVES, { floor = 43 }) } },
  TinTower = { lead = { "flute", "church" }, second = "harp", bass = "cello", drums = "dark",
    parts = { held("strings", 0.75, LONG) } },
  BurnedTower = { lead = { "church", "oboe" }, second = "cello", bass = "tuba", drums = "dark",
    parts = { rolled("celesta", 0.45, RISE, { floor = 72 }) } },
  Lighthouse = { lead = { "oboe", "horn" }, second = "harp", bass = "fretless", drums = "light",
    parts = { held("strings", 0.7, LONG) } },
  DragonsDen = { lead = { "panpipe", "strings" }, second = "koto", bass = "tuba", drums = "sneak",
    parts = { held("cello", 0.7, LONG, { floor = 48 }) } },
  RuinsOfAlphInterior = { lead = "church", second = "bells", bass = "cello", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  IndigoPlateau = { beats = 3, half = 3, lead = { "horn", "trumpet" }, second = "strings", bass = "tuba",
    parts = { rolled("timpani", 0.9, "1.......1.1.", { floor = 36 }), held("strings", 0.7, WALTZ) } },
  VictoryRoad = { lead = { "horn", "strings" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("cello", 0.8, LONG, { floor = 48 }) } },
  RocketHideout = { lead = { "horn", "oboe" }, second = "pizzicato", bass = "synth", drums = "sneak",
    parts = { held("cello", 0.7, LONG, { floor = 48 }) } },
  LakeOfRageRocketRadio = { lead = "bells", second = "celesta", bass = "cello" },
  RuinsOfAlphRadio = { lead = "church", second = "bells", bass = "cello" },
}

local BATTLES = {
  JohtoWildBattle = battle({ "trumpet", "strings" }, {}),
  JohtoWildBattleNight = battle({ "horn", "strings" }, { second = "echo" }),
  JohtoTrainerBattle = battle({ "trumpet", "horn" }, {}),
  JohtoGymBattle = battle({ "trumpet", "strings" }, { drums = "fast" }),
  ChampionBattle = battle({ "trumpet", "strings" }, { drums = "fast", second = "square" }),
  RivalBattle = battle({ "trumpet", "rock" }, { drums = "fast" }),
  RocketBattle = battle({ "horn", "trumpet" }, { bass = "synth" }),
  SuicuneBattle = battle({ "strings", "trumpet" }, { drums = "fast" }),
  KantoWildBattle = battle({ "trumpet", "strings" }, {}),
  KantoTrainerBattle = battle({ "trumpet", "horn" }, {}),
  KantoGymBattle = battle({ "trumpet", "strings" }, { drums = "fast" }),
}

local MEETINGS = {
  LookRival = encounter("trumpet", "horn", "finger", "battle", { held("strings", 0.8) }),
  AfterTheRivalFight = encounter("trumpet", "horn", "finger", "march", { held("strings", 0.8) }),
  LookRocket = encounter("horn", "strings", "synth", "sneak", { held("cello", 0.7) }),
  RocketTheme = encounter({ "horn", "trumpet" }, "strings", "synth", "pop", { held("strings", 0.7) }),
  LookYoungster = encounter("trumpet", "marimba", "slap", "pop", { struck("guitar", 0.6) }),
  LookLass = encounter("flute", "pizzicato", "fretless", "light", { struck("guitar", 0.5) }),
  LookBeauty = encounter("whistle", "piano", "slap", "pop", { struck("guitar", 0.6) }),
  LookHiker = encounter("tuba", "marimba", "finger", "walk", { struck("pizzicato", 0.6) }),
  LookOfficer = encounter("trumpet", "horn", "finger", "march", { held("strings", 0.7) }),
  LookPokemaniac = encounter("oboe", "marimba", "pizzicato", "sneak"),
  LookSage = encounter("panpipe", "koto", "fretless", "sneak"),
  LookKimonoGirl = encounter("panpipe", "koto", "koto", "soft"),
  LookMysticalMan = encounter("whistle", "accordion", "slap", "dance", { struck("guitar", 0.6) }),
  Clair = encounter({ "trumpet", "strings" }, "horn", "finger", "march", { held("strings", 0.7) }),
  ProfOak = encounter({ "horn", "flute" }, "guitar", "finger", "march", { held("strings", 0.7) }),
  Mom = encounter("oboe", "guitar", "fretless", "light", { held("strings", 0.6, LONG) }),
  ShowMeAround = encounter({ "flute", "whistle" }, "marimba", "slap", "pop", { struck("guitar", 0.6) }),
}

local MOMENTS = {
  WildPokemonVictory = { lead = "trumpet", second = "horn", bass = "finger", drums = "march", turn = 4,
    parts = { held("strings", 0.8) } },
  TrainerVictory = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "march", turn = 4,
    parts = { held("strings", 0.8) } },
  GymLeaderVictory = { lead = { "trumpet", "flute" }, second = "horn", bass = "finger", drums = "march", turn = 4,
    crash = true, parts = { held("strings", 0.8) } },
  SuccessfulCapture = { lead = "trumpet", second = "horn", bass = "finger", drums = "march", turn = 4,
    parts = { held("strings", 0.8) } },
  Evolution = { lead = "strings", second = "harp", bass = "cello", drums = "light",
    parts = { rolled("celesta", 0.5, ROCK, { floor = 72 }) } },
  HealPokemon = { lead = "bells", second = "celesta", bass = false },
  HallOfFame = { lead = { "trumpet", "horn" }, second = "harp", bass = "tuba", drums = "march",
    parts = { held("strings", 0.85) } },
  Credits = { lead = { "trumpet", "flute", "horn" }, second = "guitar", bass = "finger", drums = "pop", crash = true,
    parts = { held("strings", 0.85) } },
  PostCredits = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
  TitleScreen = { lead = { "trumpet", "horn" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.9) } },
  CrystalOpening = { lead = "strings", second = "horn", bass = "synth", drums = "dark",
    parts = { held("cello", 0.7) } },
  GoldSilverOpening = { lead = "flute", second = "harp", bass = "fretless", parts = { held("strings", 0.7, LONG) } },
  GoldSilverOpening2 = { lead = "trumpet", second = "horn", bass = "tuba", drums = "march",
    parts = { held("strings", 0.8) } },
  MainMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  PokemonLullaby = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.5, LONG) } },
  PokemonMarch = { lead = { "trumpet", "flute" }, second = "horn", bass = "tuba", drums = "march" },
  PokeFluteChannel = { lead = "flute", second = "harp", bass = "fretless" },
  BuenasPassword = { lead = { "accordion", "whistle" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  PokemonChannel = { lead = "trumpet", second = "piano", bass = "slap", drums = "pop" },
  ProfOaksPokemonTalk = { lead = "oboe", second = "guitar", bass = "fretless", drums = "light" },
  MobileAdapterMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  MobileAdapter = { lead = "whistle", second = "piano", bass = "slap", drums = "pop" },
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
  PalletTown = { lead = { "flute", "oboe" }, second = "guitar", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.7, LONG) } },
  ViridianCity = { lead = { "flute", "trumpet" }, second = "guitar", bass = "finger", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  CeladonCity = { lead = { "accordion", "flute" }, second = "piano", bass = "fretless", drums = "light",
    parts = { struck("guitar", 0.6) } },
  LavenderTown = { lead = { "church", "celesta" }, second = "bells", bass = "cello",
    parts = { held("cello", 0.6, LONG) } },
  VermilionCity = { lead = { "accordion", "horn" }, second = "guitar", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  Route1 = { lead = { "flute", "oboe" }, second = "pizzicato", bass = "finger", drums = "walk",
    parts = { struck("guitar", 0.6) } },
  Route2 = { lead = { "flute", "trumpet" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route3 = { lead = { "trumpet", "flute" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route12 = { lead = { "trumpet", "horn" }, second = "guitar", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  MtMoon = { lead = { "celesta", "panpipe" }, second = "bells", bass = "fretless", drums = "dark",
    parts = { held("cello", 0.6, LONG, { floor = 48 }) } },
  MtMoonSquare = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
}

-- How loud each one has to be to sound like the game's own (measured).
local LEVELS = {
  AfterTheRivalFight = 1.13, AzaleaTown = 1.23, BattleTowerLobby = 1.31, BattleTowerTheme = 1.23, Bicycle = 1.23,
  BuenasPassword = 1.29, BugCatchingContest = 1.02, BurnedTower = 1.21, CeladonCity = 1.13, ChampionBattle = 1.29,
  CherrygroveCity = 1.07, Clair = 1.27, ContestResults = 1.63, Credits = 1.24, CrystalOpening = 1.05,
  DancingHall = 1.21, DarkCave = 0.99, DragonsDen = 1.05, EcruteakCity = 1.35, ElmsLab = 1.25, Evolution = 1.2,
  GameCorner = 1.23, GoldSilverOpening = 1.39, GoldSilverOpening2 = 0.93, GoldenrodCity = 1.39, Gym = 1.15,
  GymLeaderVictory = 1.24, HallOfFame = 1.28, HealPokemon = 2.13, IndigoPlateau = 1.23, JohtoGymBattle = 1.15,
  JohtoTrainerBattle = 1.2, JohtoWildBattle = 1.32, JohtoWildBattleNight = 1.31, KantoGymBattle = 1.18,
  KantoTrainerBattle = 1.34, KantoWildBattle = 1.48, LakeOfRage = 1.17, LakeOfRageRocketRadio = 1.42,
  LavenderTown = 1.09, Lighthouse = 0.94, LookBeauty = 1.55, LookHiker = 1.46, LookKimonoGirl = 1.36,
  LookLass = 1.36, LookMysticalMan = 1.39, LookOfficer = 1.38, LookPokemaniac = 1.61, LookRival = 1.14,
  LookRocket = 1.53, LookSage = 1.19, LookYoungster = 1.58, MagnetTrain = 0.88, MainMenu = 1.39,
  MobileAdapter = 1.07, MobileAdapterMenu = 1.38, MobileCenter = 1.2, Mom = 1.48, MtMoon = 1.17, MtMoonSquare = 1.23,
  NationalPark = 1.34, NewBarkTown = 1.39, PalletTown = 1.1, PokeFluteChannel = 1.09, PokemonCenter = 1.23,
  PokemonChannel = 1.16, PokemonLullaby = 1.44, PokemonMarch = 1.15, PostCredits = 1.26, Printer = 3.02,
  ProfOak = 1.08, ProfOaksPokemonTalk = 1.19, RivalBattle = 1.18, RocketBattle = 1.28, RocketHideout = 1.2,
  RocketTheme = 1.4, Route1 = 1.41, Route12 = 1.21, Route2 = 1.24, Route26 = 1.18, Route29 = 1.15, Route3 = 1.11,
  Route30 = 1.09, Route36 = 1.11, Route37 = 1.13, RuinsOfAlphInterior = 1.16, RuinsOfAlphRadio = 1.57, SSAqua = 1.33,
  Sfx_CaughtMon = 1.41, Sfx_GetBadge = 1.44, Sfx_GetTm = 1.69, Sfx_Item = 1.74, Sfx_KeyItem = 1.25,
  Sfx_LevelUp = 1.28, Sfx_RegisterPhoneNumber = 1.5, ShowMeAround = 1.4, SproutTower = 1.05,
  SuccessfulCapture = 1.49, SuicuneBattle = 1.25, Surf = 1.27, TinTower = 1.07, TitleScreen = 1.18,
  TrainerVictory = 1.29, UnionCave = 0.98, VermilionCity = 1.31, VictoryRoad = 1.16, VioletCity = 1.1,
  ViridianCity = 1.35, WildPokemonVictory = 1.51,
}

GscSongs.byName = {}
for _, list in ipairs({ TOWNS, ROADS, CAVES, BATTLES, MEETINGS, MOMENTS, JINGLES, KANTO }) do
  for name, row in pairs(list) do
    row.level = LEVELS[name]
    GscSongs.byName[name] = row
  end
end

return GscSongs
