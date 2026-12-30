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
  row.turn, row.mix = 4, "battle"
  row.drums, row.crash = row.drums or "battle", "opening"
  row.also = { "echo", 0, 0.6, true }
  row.intro = { lead = "strings", second = "horn" } -- what runs is for strings: a trumpet stumbles
  row.parts = row.parts or { drummed("r=......r=..r=..") }
  return row
end

local function encounter(lead, second, bass, drums, parts, more)
  local row = more or {}
  row.lead, row.second, row.bass, row.drums, row.parts, row.turn = lead, second, bass, drums, parts, 4
  return row
end

local TOWNS = {
  NewBarkTown = { lead = { "flute", "strings" }, second = "piano", bass = "fretless", drums = "shaker",
    parts = { held("strings", 0.8, LONG) } },
  CherrygroveCity = { lead = { "flute", "strings" }, second = "guitar", bass = "fretless", drums = "light",
    parts = { held("strings", 0.75, LONG), running(0.4) } },
  VioletCity = { lead = { "flute", "horn" }, second = "guitar", bass = "finger", drums = "light",
    parts = { held("strings", 0.8, LONG) } },
  AzaleaTown = { lead = { "flute", "strings" }, second = "piano", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.7) } },
  GoldenrodCity = { lead = { "flute", "horn" }, also = { "soft", 0, 0.75 }, second = "piano", bass = "slap",
    drums = "parade", parts = { held("strings", 0.85), running(0.55, "1.3.2.3.1.3.2.3.") } },
  EcruteakCity = { lead = { "strings", "flute" }, also = false, second = "harp", seconds = 0.8, bass = "fretless",
    drums = "soft", parts = { held("strings", 0.6, LONG), running(0.35, "1...2...3...2...") } },
  PokemonCenter = { lead = { "celesta", "horn" }, also = { "soft", 0, 0.7 }, second = "strings", bass = "finger",
    drums = "shaker", parts = { running(0.7, "1.3.2.3.1.3.2.3.") } },
  ElmsLab = { lead = { "strings", "horn" }, second = "piano", bass = "fretless", drums = "shaker",
    parts = { held("strings", 0.7, LONG) } },
  Gym = { lead = { "trumpet", "strings" }, also = { "soft", 0, 0.7 }, second = "horn", bass = "low",
    drums = "epic", crash = true, window = 72, parts = { held("strings", 0.7), drummed("r.....r.r.......") } },
  GameCorner = { split = 58, floor = 55, lead = { "accordion", "strings" }, second = "piano", bass = "slap",
    drums = "pop", parts = { struck("guitar", 0.6) } },
  DancingHall = { window = 1, split = 64, lead = { "strings", "harp" }, second = { "harp", "piano" }, bass = "fretless",
    drums = "sneak", parts = { struck("harp", 0.5, "x.......x.......") } },
  NationalPark = { lead = { "flute", "strings", "horn", "trumpet" }, also = { "soft", 0, 0.8 },
    second = { "harp", "harp", "harp", "piano" }, seconds = 0.85, bass = "low",
    drums = { "soft", "light", "epic", "epic" }, crash = 2,
    parts = { held("strings", 0.95), drummed("r.......r...r...", 1, { floor = 40, from = 2 }),
      running(0.55, ROCK, { from = 1 }) } },
  BugCatchingContest = { split = 62, lead = { "trumpet", "flute" }, second = "piano", bass = "tuba",
    drums = "march", parts = { struck("pizzicato", 0.7) } },
  ContestResults = { lead = "trumpet", second = "marimba", bass = "tuba", drums = "march",
    parts = { struck("pizzicato") } },
}

local ROADS = {
  Route29 = { lead = { "flute", "trumpet" }, second = "guitar", bass = "finger", drums = "march",
    parts = { held("strings", 0.75) } },
  Route30 = { lead = { "trumpet", "strings" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.75) } },
  Route36 = { lead = { "trumpet", "strings" }, second = "horn", bass = "finger", drums = "pop",
    parts = { held("strings", 0.8) } },
  -- A march: its short notes, always the same one, are for a trumpet.
  Route37 = { lead = { "trumpet", "horn", "strings", "trumpet" }, also = { "square", 0, 0.7 }, second = "horn",
    bass = "finger", drums = "march", crash = true, covers = true, mix = "place", turn = 4,
    parts = { drummed("r.......r...r...") } },
  LakeOfRage = { lead = { "horn", "strings" }, second = "guitar", bass = "finger", drums = "march",
    parts = { held("strings", 0.85) } },
  Route26 = { lead = { "trumpet", "strings" }, also = { "soft", 0, 0.8 }, second = "horn", bass = "low",
    drums = "epic", crash = true, parts = { held("strings", 0.9), drummed("r..r..r.r.......", 1), running(0.6) } },
  Bicycle = { lead = { "accordion", "trumpet" }, also = { "soft", 0, 0.7 }, second = "piano", bass = "finger",
    drums = "parade", parts = { held("strings", 0.7), running(0.5) } },
  Surf = { beats = 3, half = 3, lead = { "strings", "flute" }, also = { "soft", 0, 0.7 }, second = "piano",
    bass = "fretless", drums = "waltz", parts = { held("strings", 0.7, WALTZ) } },
  SSAqua = { lead = { "flute", "trumpet" }, second = "guitar", bass = "slap", drums = "dance",
    parts = { struck("piano", 0.55) } },
  MagnetTrain = { lead = "strings", second = "horn", bass = "synth", drums = "fast", parts = { held("strings") } },
}

local CAVES = {
  UnionCave = { lead = { "strings", "horn" }, also = false, second = "piano", bass = "low", tenor = "piano",
    drums = "dark", parts = { held("strings", 0.7, LONG) } },
  DarkCave = { lead = { "strings", "celesta" }, also = false, second = "horn", bass = "low", tenor = "piano",
    drums = "dark", parts = { held("strings", 0.7, LONG) } },
  -- As low as Crystal's: an octave up, on a flute, it is no temple.
  SproutTower = { up = -12, lead = { "strings", "horn" }, also = false, second = "guitar",
    bass = "fretless", drums = "sneak",
    parts = { held("strings", 0.5, HALVES) } },
  TinTower = { lead = { "flute", "strings" }, second = "harp", bass = "tuba", drums = "dark",
    parts = { held("strings", 0.75, LONG) } },
  BurnedTower = { lead = { "organ", "strings" }, second = "horn", bass = "tuba", drums = "dark",
    parts = { rolled("celesta", 0.45, RISE, { floor = 72 }) } },
  Lighthouse = { lead = { "flute", "horn" }, second = "piano", bass = "fretless", drums = "light",
    parts = { held("strings", 0.7, LONG) } },
  DragonsDen = { lead = { "strings", "trumpet" }, also = false, second = "harp", bass = "low", drums = "sneak",
    parts = { held("strings", 0.7, LONG), drummed("r.......r.......", 0.8) } },
  RuinsOfAlphInterior = { lead = "organ", second = "bells", bass = "tuba", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  IndigoPlateau = { beats = 3, half = 3, lead = { "trumpet", "strings", "trumpet" }, also = { "horn", 0, 1 },
    second = "strings", bass = "low", drums = "triple", crash = true, covers = true,
    parts = { drummed("r...r.r.r...", 1), running(0.6, "1.2.3.2.3.2.") } },
  VictoryRoad = { lead = { "trumpet", "strings" }, second = "horn", bass = "finger", drums = "march",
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
  LookRocket = encounter("trumpet", "strings", "synth", "sneak", { held("strings", 0.7) }),
  RocketTheme = encounter({ "horn", "trumpet" }, "strings", "synth", "pop", { held("strings", 0.7) }),
  LookYoungster = encounter("trumpet", "marimba", "slap", "pop", { struck("guitar", 0.6) }),
  LookLass = encounter("flute", "pizzicato", "fretless", "light", { struck("guitar", 0.5) },
    { intro = { second = "strings" } }),
  LookBeauty = encounter("flute", "piano", "slap", "pop", { struck("guitar", 0.6) }, { window = 1, split = 64 }),
  LookHiker = encounter("horn", "piano", "finger", "walk", { struck("pizzicato", 0.6) }),
  LookOfficer = encounter("trumpet", "horn", "slap", "pop", { held("strings", 0.7) }, { window = 1 }),
  LookPokemaniac = encounter("strings", "marimba", "fretless", "sneak", nil, { split = 58 }),
  LookSage = encounter("strings", "harp", "fretless", "sneak", { rolled("harp", 0.6, RISE) }),
  LookKimonoGirl = encounter("flute", "harp", "fretless", "soft", nil,
    { roles = { lead = 3, second = 2, bass = 1 }, split = 64, third = "piano",
      intro = { third = "strings" } }),
  LookMysticalMan = encounter("trumpet", "piano", "slap", "dance", { struck("guitar", 0.6) }),
  Clair = encounter({ "trumpet", "horn" }, "horn", "finger", "march", { held("strings", 0.7) }),
  ProfOak = encounter({ "horn", "strings" }, "piano", "finger", "march", { held("strings", 0.7) }),
  Mom = encounter("strings", "guitar", "fretless", "light", { held("strings", 0.6, LONG) }, { split = 58 }),
  ShowMeAround = encounter({ "flute", "accordion" }, "piano", "slap", "pop", { struck("guitar", 0.6) },
    { split = 58 }),
}

-- The trumpets only mark the beat, and loud, as in the game's own: a tune of
-- short notes is for the flute.
local function won()
  return { mix = "feast", intro = { second = "celesta" }, lead = "flute", also = { "soft", 0, 0.4 }, second = "square",
    seconds = 0.8, third = "celesta", bass = "tuba", drums = "parade", turn = 4, crash = "opening", parts = {
      held("trumpet", 1.3, "x...x.x.x...x.x.", { floor = 60, gate = 0.6, notes = 2 }) } }
end

-- After the trumpets that open it, the tune skips in thirds.
local function trainerBeaten()
  return { mix = "feast", thirds = true, intro = { lead = "trumpet", second = "trumpet" }, lead = "flute",
    also = { "celesta", 0, 0.8 }, second = "horn", seconds = 0.9, bass = "tuba", drums = "jig", turn = 4,
    crash = "opening", parts = { running(0.9, "123432123432", { floor = 72 }) } }
end

-- Brass from the first note: strings and a flute alone sound dull here.
local function leaderBeaten()
  return { mix = "feast", intro = { lead = "trumpet", second = "trumpet" }, lead = { "flute", "trumpet" },
    also = { "soft", 0, 1 }, second = { "trumpet", "horn" }, bass = "tuba", drums = "epic", turn = 4, crash = true,
    parts = { drummed("r.......r...r...") } }
end

local MOMENTS = {
  WildPokemonVictory = won(),
  TrainerVictory = trainerBeaten(),
  GymLeaderVictory = leaderBeaten(),
  SuccessfulCapture = won(),
  Evolution = { lead = "strings", second = "harp", bass = "tuba", drums = "light",
    parts = { rolled("celesta", 0.5, ROCK, { floor = 72 }) } },
  HealPokemon = { roles = { lead = 2, second = 1, bass = 3 }, mix = "jingle", lead = "harp",
    also = { "soft", 0, 0.4, "harp" }, second = "harp", seconds = 0.6, bass = "fretless", low = 0.6 },
  HallOfFame = { lead = { "trumpet", "horn" }, second = "harp", bass = "tuba", drums = "march",
    parts = { held("strings", 0.85) } },
  Credits = { lead = { "trumpet", "flute", "horn" }, second = "guitar", bass = "finger", drums = "pop", crash = true,
    parts = { held("strings", 0.85) } },
  PostCredits = { lead = "celesta", second = "piano", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
  TitleScreen = { lead = { "trumpet", "horn" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.9) } },
  CrystalOpening = { lead = "strings", second = "horn", bass = "synth", drums = "dark",
    parts = { held("strings", 0.7) } },
  GoldSilverOpening = { lead = "flute", second = "harp", bass = "fretless", parts = { held("strings", 0.7, LONG) } },
  GoldSilverOpening2 = { lead = "trumpet", second = "horn", bass = "tuba", drums = "march",
    parts = { held("strings", 0.8) } },
  MainMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  PokemonLullaby = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.5, LONG) } },
  PokemonMarch = { thirds = true, lead = { "trumpet", "flute" }, second = "horn", bass = "tuba",
    drums = "tread" },
  PokeFluteChannel = { lead = "flute", second = "harp", bass = "fretless" },
  BuenasPassword = { lead = { "accordion", "flute" }, second = "piano", bass = "slap", drums = "pop",
    parts = { struck("guitar", 0.6) } },
  PokemonChannel = { lead = "trumpet", second = "piano", bass = "slap", drums = "pop" },
  ProfOaksPokemonTalk = { lead = "flute", second = "guitar", bass = "fretless", drums = "light" },
  MobileAdapterMenu = { lead = "flute", second = "piano", bass = "fretless", drums = "light" },
  MobileAdapter = { lead = "flute", second = "piano", bass = "slap", drums = "pop" },
  MobileCenter = { lead = "horn", second = "piano", bass = "fretless", drums = "light" },
  Printer = { lead = "marimba", second = "marimba", bass = "fretless" },
  BattleTowerTheme = { lead = { "trumpet", "horn" }, second = "horn", bass = "finger", drums = "march", crash = true,
    parts = { held("strings", 0.85) } },
  BattleTowerLobby = { lead = { "accordion", "trumpet" }, second = "piano", bass = "slap", drums = "light",
    parts = { struck("guitar", 0.6) } },
}

-- The short ones.  Crystal has them among its sounds.
-- As the game's own: a chord of one instrument that
-- strikes together, a square, a bass, and nothing held under them.
local function jingle(who, second, more)
  local row = more or {}
  row.lead, row.second, row.mix = who, second or who, "jingle"
  if row.chorus == nil then row.chorus = who end
  if row.bass == nil then row.bass = "tuba" end
  row.also, row.turn, row.enters = { "soft", 0, 0.5, who }, 4, 0
  return row
end
local JINGLES = {
  Sfx_Item = jingle("harp"),
  Sfx_KeyItem = jingle("harp", nil, { bass = false }), -- Crystal has none in these two
  Sfx_LevelUp = jingle("harp", nil, { bass = false }),
  Sfx_GetTm = jingle("flute", nil, { chorus = false }), -- two are enough, as in the game's
  Sfx_GetBadge = jingle("trumpet", "square", { floor = 60, parts = { drummed("r...r...r...r...", 0.8) } }),
  Sfx_CaughtMon = jingle("trumpet", "square", { beaten = true }), -- a feast, as the game's: brass and drums
  -- As Crystal has it: a chord under each note of the tune covers it.
  Sfx_RegisterPhoneNumber = jingle("trumpet", "horn", { chorus = false, beaten = true }),
}

-- Kanto's, as Crystal has them.
local KANTO = {
  PalletTown = { lead = { "flute", "strings" }, second = "guitar", bass = "fretless", drums = "soft",
    parts = { held("strings", 0.7, LONG) } },
  ViridianCity = { lead = { "flute", "trumpet" }, second = "guitar", bass = "finger", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  CeladonCity = { lead = { "accordion", "strings" }, second = "piano", bass = "fretless", drums = "light",
    parts = { struck("guitar", 0.6) } },
  LavenderTown = { lead = { "organ", "strings" }, second = "bells", bass = "tuba",
    parts = { held("strings", 0.6, LONG) } },
  VermilionCity = { lead = { "accordion", "strings" }, second = "piano", bass = "tuba", drums = "walk",
    parts = { struck("pizzicato", 0.6) } },
  Route1 = { lead = { "flute", "horn" }, second = "pizzicato", bass = "finger", drums = "walk",
    parts = { struck("guitar", 0.6) } },
  Route2 = { lead = { "strings", "trumpet" }, second = "horn", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route3 = { lead = { "trumpet", "flute" }, second = "pizzicato", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  Route12 = { lead = { "trumpet", "strings" }, second = "guitar", bass = "finger", drums = "march",
    parts = { held("strings", 0.7) } },
  MtMoon = { lead = { "celesta", "strings" }, second = "piano", bass = "fretless", drums = "dark",
    parts = { held("strings", 0.6, LONG) } },
  MtMoonSquare = { lead = "celesta", second = "harp", bass = "fretless", parts = { held("strings", 0.6, LONG) } },
}

-- How loud each one has to be to sound like the game's own (measured).
-- As the game's own places are: the tune, who goes along, a bass as loud as
-- the tune, and light drums.  All that is added to that takes turns, so there
-- is always air to tell each one apart: the held strings come while the flute
-- or the first one sings, what runs in the next turn, and a square goes only
-- with the flute, that is thin by itself.
local function isLong(row) return not (type(row.drums) == "table" or row.turn) end

local function goesAlong(row)
  local names, isStruck = type(row.lead) == "table" and row.lead or { row.lead }, false
  for _, part in ipairs(row.parts or {}) do isStruck = isStruck or type(part[1]) == "table" end
  for _, name in ipairs(names) do
    if name == "flute" then return { isStruck and "lining" or "soft", 0, 0.6, "flute" } end -- each by its own square
  end
  return row.also and { row.also[1], row.also[2], 0.7, true } or false
end

-- Few and soft notes of a square, to one side: where a place has only held
-- strings, they are for the turns without them.
local function sparkled(row)
  local part = row.parts and #row.parts == 1 and row.parts[1]
  if part and part[1] == "strings" and not row.beats then
    row.parts[2] = running(0.45, "1=2=3=2=1=2=3=2=", { gate = 0.8 })
  end
end

local function cleared(row)
  row.mix = "place"
  row.also = goesAlong(row)
  if isLong(row) then row.turn = 4 end
  for _, part in ipairs(row.parts or {}) do
    if part[1] == "strings" then part.on = 0 elseif part[1] == "arp" then part.on = 1 end
  end
end

local LEVELS = {
  AfterTheRivalFight = 0.92, AzaleaTown = 1.05, BattleTowerLobby = 1.13, BattleTowerTheme = 0.92, Bicycle = 0.97,
  BuenasPassword = 1.11, BugCatchingContest = 0.95, BurnedTower = 0.75, CeladonCity = 1.08, ChampionBattle = 1,
  CherrygroveCity = 0.86, Clair = 0.92, ContestResults = 1.3, Credits = 0.93, CrystalOpening = 0.88,
  DancingHall = 1.16, DarkCave = 0.91, DragonsDen = 0.91, EcruteakCity = 1.16, ElmsLab = 0.91, Evolution = 1,
  GameCorner = 1.11, GoldSilverOpening = 1.4, GoldSilverOpening2 = 0.85, GoldenrodCity = 1.09, Gym = 0.88,
  GymLeaderVictory = 1.11, HallOfFame = 1.05, HealPokemon = 1.84, IndigoPlateau = 1.07, JohtoGymBattle = 1.01,
  JohtoTrainerBattle = 1, JohtoWildBattle = 1, JohtoWildBattleNight = 0.99, KantoGymBattle = 1,
  KantoTrainerBattle = 1.09, KantoWildBattle = 1.12, LakeOfRage = 0.83, LakeOfRageRocketRadio = 1.38,
  LavenderTown = 0.8, Lighthouse = 0.84, LookBeauty = 1.18, LookHiker = 1.01, LookKimonoGirl = 1.32,
  LookLass = 1.3, LookMysticalMan = 1.11, LookOfficer = 1.07, LookPokemaniac = 1.19, LookRival = 0.95,
  LookRocket = 1.34, LookSage = 1.2, LookYoungster = 1.32, MagnetTrain = 0.93, MainMenu = 1.24, MobileAdapter = 0.95,
  MobileAdapterMenu = 1.1, MobileCenter = 0.95, Mom = 1.24, MtMoon = 1, MtMoonSquare = 1.38, NationalPark = 0.93,
  NewBarkTown = 1.09, PalletTown = 0.95, PokeFluteChannel = 0.98, PokemonCenter = 0.96, PokemonChannel = 1,
  PokemonLullaby = 1.19, PokemonMarch = 0.91, PostCredits = 1.25, Printer = 2.34, ProfOak = 0.81,
  ProfOaksPokemonTalk = 0.99, RivalBattle = 0.98, RocketBattle = 1.13, RocketHideout = 1.01, RocketTheme = 1.17,
  Route1 = 1.05, Route12 = 0.95, Route2 = 0.95, Route26 = 0.88, Route29 = 0.91, Route3 = 0.94, Route30 = 0.83,
  Route36 = 0.84, Route37 = 0.85, RuinsOfAlphInterior = 0.87, RuinsOfAlphRadio = 1.83, SSAqua = 1.14,
  Sfx_CaughtMon = 1.52, Sfx_GetBadge = 1.53, Sfx_GetTm = 1.33, Sfx_Item = 1.6, Sfx_KeyItem = 1.6,
  Sfx_LevelUp = 1.6, Sfx_RegisterPhoneNumber = 1.5, ShowMeAround = 1.31, SproutTower = 0.82,
  SuccessfulCapture = 1.58, SuicuneBattle = 1, Surf = 0.96, TinTower = 0.84, TitleScreen = 0.88,
  TrainerVictory = 1.36, UnionCave = 0.85, VermilionCity = 0.99, VictoryRoad = 0.93, VioletCity = 0.94,
  ViridianCity = 0.94, WildPokemonVictory = 1.56,
}

GscSongs.byName = {}
for _, list in ipairs({ TOWNS, ROADS, KANTO }) do
  for _, row in pairs(list) do sparkled(row) end
end
for _, list in ipairs({ TOWNS, ROADS, CAVES, BATTLES, MEETINGS, MOMENTS, JINGLES, KANTO }) do
  for name, row in pairs(list) do
    if not row.mix then cleared(row) end
    row.level = LEVELS[name]
    GscSongs.byName[name] = row
  end
end

return GscSongs
