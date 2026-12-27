-- The drums of the songs of Johto.  Crystal's are bursts of noise, by the
-- number of the set and of the drum: here is which real one each of them is.
-- And rhythms of our own, for the songs that have none or too few.
--
-- A rhythm is a pattern of sixteenths by key, a list of them for one bar each;
-- X is louder, o softer and - softer still.  `fill` is for the last bar before
-- the song turns to something else.
local GscDrums = {}

local KICK, SNARE, RIM, CLAP, HAT, OPEN, CRASH, TAMBOURINE, RIDE = 36, 38, 40, 39, 42, 46, 57, 54, 53
local LOW_TOM, MID_TOM, HIGH_TOM = 43, 47, 50
GscDrums.HAT, GscDrums.OPEN, GscDrums.CRASH = HAT, OPEN, CRASH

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

local TOMS = { [SNARE] = "X.x.x...........", [HIGH_TOM] = "......x.x.......", [MID_TOM] = "..........x.x...",
  [LOW_TOM] = "..............X.", [KICK] = "X.......x......." }
local ROLL = { [SNARE] = "..........o.xxXX", [KICK] = "X.......x......." }

GscDrums.OPENING = { [RIM] = "........o.o.xxxx" }

-- `isLast`: the drums ask for a voice after everyone else.  `isWhole`: all of it
-- is played, whatever Crystal's drums do.
GscDrums.RHYTHMS = {
  battle = { [KICK] = { "X..x..x...x..x..", "X..x..x...x.x.x." }, [SNARE] = "....X.......X..-",
    [HAT] = "x-o-x-o-x-o-x-o-",
    fill = TOMS },
  fast = { [KICK] = { "X.x...x.X.x...x.", "X.x...x.X..x..x." }, [SNARE] = "....X..-....X.-.",
    [HAT] = "x.o.x.o.x.o.x.o.",
    fill = TOMS },
  march = { [KICK] = "X.......x.......", [SNARE] = { "....x..o....x.oo", "....x..o..o.x.oo" },
    [HAT] = "o...o...o...o...",
    fill = ROLL, isLast = true },
  -- The snare of the game's own marches, which never rests.
  epic = { [KICK] = { "X.......x.x.....", "X.......x.....x." }, [RIM] = { "x.oox.oox.oox.oo", "x.oox.oox.ooxxxx" },
    [TAMBOURINE] = "..o...o...o...o.", fill = { [RIM] = "x.oox.ooxxxxXXXX", [KICK] = "X.......x......." },
    isLast = true, isWhole = true },
  parade = { [KICK] = "x.......x.......", [RIM] = { "x.o.x.oox.o.x.oo", "x.o.x.oox.oox.oo" },
    [TAMBOURINE] = "..o...o...o...o.",
    fill = {}, isLast = true },
  triple = { [KICK] = "X...........", [RIM] = { "x.oox.x.x.x.", "x.oox.x.xxxx" },
    [TAMBOURINE] = "....o...o...", fill = {},
    isLast = true, isWhole = true },
  pop = { [KICK] = { "X.....x.x.......", "X.....x.x..x...." }, [SNARE] = "....x.......x...", [HAT] = "o.-.o.-.o.-.o.-.",
    fill = ROLL, isLast = true },
  light = { [KICK] = "x.........x.....", [RIM] = "....o.......o...",
    [TAMBOURINE] = "o.-.o.-.o.-.o.-.", fill = {}, isLast = true },
  soft = { [KICK] = "o...............", [RIM] = "........-.......",
    [TAMBOURINE] = "-...-...-...-...", fill = {}, isLast = true },
  shaker = { [KICK] = "o...............", [TAMBOURINE] = "o...x...o...x.-.", fill = {}, isLast = true },
  shuffle = { [KICK] = "x.......x.......", [SNARE] = "....o.......o...",
    [HAT] = "o..-o..-o..-o..-", fill = ROLL, isLast = true },
  walk = { [KICK] = "x.......x.......", [RIM] = "....o.......o.-.",
    [TAMBOURINE] = "..-...-...-...-.", fill = {}, isLast = true },
  dance = { [KICK] = "X...X...X...X...", [CLAP] = "....x.......x...", [OPEN] = "..o...o...o...o.",
    [HAT] = "o..-o..-o..-o..-", fill = ROLL, isLast = true },
  sneak = { [KICK] = "x.....o...o.....", [RIM] = "....o..-....o...",
    [TAMBOURINE] = "o.--o.--o.--o.--", fill = {}, isLast = true },
  dark = { [KICK] = { "x...............", "x.........o....." }, [LOW_TOM] = "............-.o.", fill = {} },
  waltz = { [KICK] = "x...........", [TAMBOURINE] = "....o...o...", fill = {}, isLast = true },
  ride = { [KICK] = "x.....x.........", [RIM] = "....x.......x...",
    [RIDE] = "o.o-o.o-o.o-o.o-", fill = ROLL, isLast = true },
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
