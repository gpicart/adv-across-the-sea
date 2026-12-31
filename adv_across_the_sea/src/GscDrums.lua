-- The drums of the songs of Johto.  Crystal's are bursts of noise, by the
-- number of the set and of the drum: here is which real one each of them is.
-- And rhythms of our own, for the songs that have none or too few.
--
-- A rhythm is a pattern of sixteenths by key, a list of them for one bar each;
-- X is louder, o softer and - softer still.  `fill` is for the last bar before
-- the song turns to something else.
local GscDrums = {}

local KICK, SNARE, RIM, CLAP, HAT, OPEN, CRASH, TAMBOURINE, RIDE = 36, 38, 40, 39, 42, 46, 57, 54, 53
local LOW_TOM = 43
GscDrums.HAT, GscDrums.OPEN, GscDrums.CRASH, GscDrums.KICK, GscDrums.SNARE = HAT, OPEN, CRASH, KICK, SNARE

-- { key, how hard } by set and drum.
local PLAYED = {
  [0] = { { SNARE, 112 }, { SNARE, 106 }, { SNARE, 98 }, { SNARE, 84 }, { LOW_TOM, 88 }, { HAT, 66 }, { HAT, 60 },
    { HAT, 80 }, { RIM, 78 }, { RIM, 74 }, { RIM, 70 } },
  [1] = { [5] = { HAT, 92 }, [6] = { OPEN, 80 }, [9] = { SNARE, 90 }, [10] = { RIM, 88 }, [11] = { RIM, 74 },
    [12] = { RIM, 64 } },
  [3] = { { SNARE, 96 }, { RIM, 60 }, { SNARE, 88 }, { KICK, 100 }, { HAT, 90 }, { HAT, 40 }, { OPEN, 78 },
    { HAT, 78 }, { TAMBOURINE, 76 }, nil, { KICK, 112 }, { OPEN, 72 } },
  [4] = { { HAT, 40 }, { RIM, 60 }, { SNARE, 88 }, { KICK, 100 }, { SNARE, 104 }, nil, { HAT, 78 }, { HAT, 56 },
    nil, nil, { KICK, 112 }, { OPEN, 76 } },
  [5] = { { SNARE, 94 }, { RIM, 74 }, { RIM, 64 }, { OPEN, 80 }, { HAT, 80 }, { TAMBOURINE, 76 }, nil, nil,
    { OPEN, 76 }, { SNARE, 88 }, { RIM, 60 }, { KICK, 108 } },
}

local LEVELS = { x = 88, X = 112, o = 64, ["-"] = 44 }

local ROLL = { [SNARE] = "..........o.xxXX", [KICK] = "X.......x......." }

GscDrums.OPENING = { [RIM] = "........o.o.xxxx" }
GscDrums.OPENING_IN_THIRDS = { [RIM] = "......o.oxxx" }

-- `isWhole`: all of it is played, whatever Crystal's drums do; `isAlone`: and
-- Crystal's are not.
GscDrums.RHYTHMS = {
  -- The game's battles have a snare and kettledrums, and nothing that hisses.
  battle = { [SNARE] = { "....X.......X...", "....X.......X.o." }, fill = { [SNARE] = "....X...x.x.XxXX" },
    isWhole = true, isAlone = true },
  fast = { [SNARE] = { "....X..o....X...", "....X..o..o.X..o" }, fill = { [SNARE] = "X...x.x.XxxxXXXX" },
    isWhole = true, isAlone = true },
  march = { [KICK] = "X.......x.......", [SNARE] = { "....x..o....x.oo", "....x..o..o.x.oo" },
    [HAT] = "o...o...o...o...",
    fill = ROLL },
  -- The snare of the game's own marches, which never rests.
  epic = { [KICK] = { "X.......x.x.....", "X.......x.....x." }, [RIM] = { "x.oox.oox.oox.oo", "x.oox.oox.ooxxxx" },
    [TAMBOURINE] = "..o...o...o...o.", fill = { [RIM] = "x.oox.ooxxxxXXXX", [KICK] = "X.......x......." },
    isWhole = true },
  parade = { [KICK] = "x.......x.......", [RIM] = { "x.o.x.oox.o.x.oo", "x.o.x.oox.oox.oo" },
    [TAMBOURINE] = "..o...o...o...o.",
    fill = {} },
  -- In thirds, for a row with `thirds`.
  jig = { [KICK] = "x..o..x..o..", [SNARE] = "...x.....x..", [RIM] = { "x.o..ox.o..o", "x.o..ox.o.oo" },
    [TAMBOURINE] = "..o..o..o..o", fill = { [KICK] = "x.....x.....", [SNARE] = "...x..x.xXXX" }, isWhole = true },
  tread = { [KICK] = "X.....x.....", [SNARE] = { "...x.o...x.o", "...x.o...xoo" }, [HAT] = "o..o..o..o..",
    fill = { [KICK] = "X.....x.....", [SNARE] = "......o.oxxX" } },
  triple = { [KICK] = "X...........", [RIM] = { "x.oox.x.x.x.", "x.oox.x.xxxx" },
    [TAMBOURINE] = "....o...o...", fill = {},
    isWhole = true },
  pop = { [KICK] = { "X.....x.x.......", "X.....x.x..x...." }, [SNARE] = "....x.......x...", [HAT] = "o.-.o.-.o.-.o.-.",
    fill = ROLL },
  light = { [KICK] = "x.........x.....", [RIM] = "....o.......o...",
    [TAMBOURINE] = "o.-.o.-.o.-.o.-.", fill = {} },
  soft = { [KICK] = "o...............", [RIM] = "........-.......",
    [TAMBOURINE] = "-...-...-...-...", fill = {} },
  shaker = { [KICK] = "o...............", [TAMBOURINE] = "o...x...o...x.-.", fill = {} },
  shuffle = { [KICK] = "x.......x.......", [SNARE] = "....o.......o...",
    [HAT] = "o..-o..-o..-o..-", fill = ROLL },
  walk = { [KICK] = "x.......x.......", [RIM] = "....o.......o.-.",
    [TAMBOURINE] = "..-...-...-...-.", fill = {} },
  dance = { [KICK] = "X...X...X...X...", [CLAP] = "....x.......x...", [OPEN] = "..o...o...o...o.",
    [HAT] = "o..-o..-o..-o..-", fill = ROLL },
  sneak = { [KICK] = "x.....o...o.....", [RIM] = "....o..-....o...",
    [TAMBOURINE] = "o.--o.--o.--o.--", fill = {} },
  dark = { [KICK] = { "x...............", "x.........o....." }, [LOW_TOM] = "............-.o.", fill = {} },
  waltz = { [KICK] = "x...........", [TAMBOURINE] = "....o...o...", fill = {} },
  ride = { [KICK] = "x.....x.........", [RIM] = "....x.......x...",
    [RIDE] = "o.o-o.o-o.o-o.o-", fill = ROLL },
}

-- What Crystal's channel of noise plays, in the band's drums.
function GscDrums.played(notes)
  local out = {}
  for _, note in ipairs(notes) do
    local drum = PLAYED[note.kit] and PLAYED[note.kit][note.drum]
    if drum then out[#out + 1] = { at = note.at, key = drum[1], level = drum[2] } end
  end
  return out
end

-- One bar of a rhythm from `at`; `put(at, key, level)` for each stroke.
function GscDrums.bar(rhythm, index, at, step, put)
  for key, patterns in pairs(rhythm) do
    if type(key) == "number" then
      local pattern = type(patterns) == "table" and patterns[index % #patterns + 1] or patterns
      for i = 1, #pattern do
        local level = LEVELS[pattern:sub(i, i)]
        if level then put(at + (i - 1) * step, key, level) end
      end
    end
  end
end

return GscDrums
