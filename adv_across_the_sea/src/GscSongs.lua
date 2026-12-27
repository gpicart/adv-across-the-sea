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
  part.floor, part.notes = part.floor or 52, part.notes or 1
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
  part.floor = part.floor == 52 and 60 or part.floor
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

-- As the game's own battles are: two voices that change instrument every four
-- bars, a bass, kettledrums and a snare, and hardly anything of the chip.  With
-- a square, a wave and held strings all the time, nobody can be told apart.
local BRASS, WARM = { "trumpet", "strings", "horn", "strings" }, { "horn", "strings", "trumpet", "strings" }
local ALONG = { trumpet = "strings", horn = "strings", strings = "horn" }
local function battle(lead, row)
  row.lead, row.second, row.bass = lead, {}, row.bass or "finger"
  for i, name in ipairs(lead) do row.second[i] = ALONG[name] end
  row.turn, row.even = 4, true
  row.drums, row.crash, row.under = row.drums or "battle", "opening", false
  row.also = { "echo", 0, 0.6, true }
  row.intro = { lead = "strings", second = "horn" } -- what runs is for strings: a trumpet stumbles
  row.parts = row.parts or { drummed("r=......r=..r=..") }
  return row
end

local function encounter(lead, second, bass, drums, parts)
  return { lead = lead, second = second, bass = bass, drums = drums, parts = parts, turn = 4 }
end

local TOWNS = {
  NewBarkTown = { lead = { "flute", "strings" }, second = "piano", bass = "fretless", drums = "shaker",
    parts = { held("strings", 0.8, LONG) } },
  CherrygroveCity = { lead = { "flute", "horn" }, second = "guitar", bass = "fretless", drums = "light",
    parts = { held("strings", 0.75, LONG), running(0.4) } },
  VioletCity = { lead = { "flute", "horn" }, second = "guitar", bass = "finger", drums = "light",
    parts = { held("strings", 0.8, LONG) } },
  AzaleaTown = { lead = { "accordion", "horn" }, second = "piano", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.7) } },
  GoldenrodCity = { lead = { "flute", "horn" }, also = { "soft", 0, 0.75 }, second = "piano", bass = "slap",
    drums = "parade", parts = { held("strings", 0.85), running(0.55, "1.3.2.3.1.3.2.3.") } },
  EcruteakCity = { lead = { "strings", "flute" }, also = false, second = "harp", seconds = 0.8, bass = "fretless",
    drums = "soft", parts = { held("strings", 0.6, LONG), running(0.35, "1...2...3...2...") } },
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
  NationalPark = { lead = { "flute", "strings", "horn", "trumpet" }, also = { "soft", 0, 0.8 },
    second = { "harp", "harp", "harp", "piano" }, seconds = 0.85, bass = "low",
    drums = { "soft", "light", "epic", "epic" }, crash = 2,
    parts = { held("strings", 0.95), drummed("r.......r...r...", 1, { floor = 40, from = 2 }),
      running(0.55, ROCK, { from = 1 }) } },
  BugCatchingContest = { lead = { "trumpet", "flute" }, second = "piano", bass = "tuba", drums = "march",
    parts = { struck("pizzicato", 0.7) } },
  ContestResults = { lead = "flute", second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato") } },
}

local ROADS = {
  Route29 = { lead = { "flute", "trumpet" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.75) } },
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
  Surf = { beats = 3, half = 3, lead = { "strings", "flute" }, also = { "soft", 0, 0.7 }, second = "piano",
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
  Lighthouse = { lead = { "flute", "horn" }, second = "piano", bass = "fretless", drums = "light",
    parts = { held("strings", 0.7, LONG) } },
  DragonsDen = { lead = { "horn", "strings" }, also = false, second = "harp", bass = "low", drums = "sneak",
    parts = { held("strings", 0.7, LONG), drummed("r.......r.......", 0.8) } },
  RuinsOfAlphInterior = { lead = "organ", second = "bells", bass = "tuba", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  IndigoPlateau = { beats = 3, half = 3, lead = { "trumpet", "strings", "trumpet" }, also = { "horn", 0, 1 },
    second = "strings", bass = "low", drums = "triple", crash = true,
    parts = { drummed("r...r.r.r...", 1), running(0.6, "1.2.3.2.3.2.") } },
  VictoryRoad = { lead = { "horn", "strings" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.8, LONG) } },
  RocketHideout = { lead = { "horn", "strings" }, second = "piano", bass = "synth", drums = "sneak",
    parts = { held("strings", 0.7, LONG) } },
  LakeOfRageRocketRadio = { lead = "bells", second = "celesta", bass = "tuba" },
  RuinsOfAlphRadio = { lead = "organ", second = "bells", bass = "tuba" },
}

local HARD = { drummed("r=....r=r=....r=") }
local BATTLES = {
  JohtoWildBattle = battle(BRASS, {}),
  JohtoWildBattleNight = battle(WARM, {}),
  JohtoTrainerBattle = battle(BRASS, {}),
  JohtoGymBattle = battle(BRASS, { drums = "fast", parts = HARD }),
  ChampionBattle = battle(BRASS, { drums = "fast", parts = HARD }),
  RivalBattle = battle(WARM, { drums = "fast", parts = HARD }),
  RocketBattle = battle(WARM, { bass = "synth" }),
  SuicuneBattle = battle({ "strings", "trumpet", "strings", "horn" }, { drums = "fast", parts = HARD }),
  KantoWildBattle = battle(BRASS, {}),
  KantoTrainerBattle = battle(BRASS, {}),
  KantoGymBattle = battle(BRASS, { drums = "fast", parts = HARD }),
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
  ProfOak = encounter({ "horn", "flute" }, "piano", "finger", "march", { held("strings", 0.7) }),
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
-- Who of a row plays on the first square of the chip.
local ON_FIRST_SQUARE = { square = true, thin = true, lining = true, arp = true }
local function takesSquare(row)
  if ON_FIRST_SQUARE[row.second or ""] or row.also and ON_FIRST_SQUARE[row.also[1]] then return true end
  for _, part in ipairs(row.parts or {}) do
    if ON_FIRST_SQUARE[part[1]] then return true end
  end
  return false
end

-- The game's songs always have a square under what is played, very low: it
-- gives body to a recording that dies soon.
local function supported(row)
  if row.second ~= false and row.under == nil and not takesSquare(row) then row.under = { "lining", 0, 0.45 } end
end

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
  AfterTheRivalFight = 1.25, AzaleaTown = 1.35, BattleTowerLobby = 1.29, BattleTowerTheme = 1.22, Bicycle = 1.11,
  BuenasPassword = 1.23, BugCatchingContest = 1.15, BurnedTower = 1.14, CeladonCity = 1.31, ChampionBattle = 1.11,
  CherrygroveCity = 1.1, Clair = 1.27, ContestResults = 1.44, Credits = 1.26, CrystalOpening = 1.03,
  DancingHall = 1.33, DarkCave = 1.05, DragonsDen = 1.1, EcruteakCity = 1.47, ElmsLab = 1.31, Evolution = 1.15,
  GameCorner = 1.17, GoldSilverOpening = 1.59, GoldSilverOpening2 = 1.02, GoldenrodCity = 1.38, Gym = 1.05,
  GymLeaderVictory = 1.2, HallOfFame = 1.42, HealPokemon = 1.82, IndigoPlateau = 1.1, JohtoGymBattle = 1.07,
  JohtoTrainerBattle = 1.07, JohtoWildBattle = 1.07, JohtoWildBattleNight = 1.05, KantoGymBattle = 1.09,
  KantoTrainerBattle = 1.16, KantoWildBattle = 1.18, LakeOfRage = 1.12, LakeOfRageRocketRadio = 1.49,
  LavenderTown = 1.1, Lighthouse = 1.1, LookBeauty = 1.47, LookHiker = 1.32, LookKimonoGirl = 1.49, LookLass = 1.53,
  LookMysticalMan = 1.26, LookOfficer = 1.3, LookPokemaniac = 1.5, LookRival = 1.39, LookRocket = 1.56,
  LookSage = 1.47, LookYoungster = 1.53, MagnetTrain = 1, MainMenu = 1.48, MobileAdapter = 1.11,
  MobileAdapterMenu = 1.45, MobileCenter = 1.22, Mom = 1.57, MtMoon = 1.27, MtMoonSquare = 1.33, NationalPark = 1.14,
  NewBarkTown = 1.46, PalletTown = 1.27, PokeFluteChannel = 1.29, PokemonCenter = 1.23, PokemonChannel = 1.2,
  PokemonLullaby = 1.25, PokemonMarch = 1.22, PostCredits = 1.36, Printer = 3.23, ProfOak = 1.14,
  ProfOaksPokemonTalk = 1.3, RivalBattle = 1.04, RocketBattle = 1.25, RocketHideout = 1.23, RocketTheme = 1.45,
  Route1 = 1.5, Route12 = 1.18, Route2 = 1.33, Route26 = 1.05, Route29 = 1.22, Route3 = 1.16, Route30 = 1.22,
  Route36 = 1.22, Route37 = 1.07, RuinsOfAlphInterior = 1.29, RuinsOfAlphRadio = 2.69, SSAqua = 1.36,
  Sfx_CaughtMon = 1.48, Sfx_GetBadge = 1.53, Sfx_GetTm = 1.72, Sfx_Item = 1.86, Sfx_KeyItem = 1.33,
  Sfx_LevelUp = 1.33, Sfx_RegisterPhoneNumber = 1.58, ShowMeAround = 1.4, SproutTower = 1.09,
  SuccessfulCapture = 1.52, SuicuneBattle = 1.04, Surf = 1.08, TinTower = 1.1, TitleScreen = 1.18,
  TrainerVictory = 1.3, UnionCave = 1.06, VermilionCity = 1.18, VictoryRoad = 1.26, VioletCity = 1.25,
  ViridianCity = 1.32, WildPokemonVictory = 1.56,
}

GscSongs.byName = {}
for _, list in ipairs({ TOWNS, ROADS, CAVES, BATTLES, MEETINGS, MOMENTS, JINGLES, KANTO }) do
  for name, row in pairs(list) do
    lined(row)
    supported(row)
    row.level = LEVELS[name]
    GscSongs.byName[name] = row
  end
end

return GscSongs
