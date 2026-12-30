-- The seven APRICORNS of Johto, which KURT makes BALLS of
-- (src/KurtsWork.lua), and the trees they grow on: drawn by us, and moved by
-- the engine as if they were one more berry tree of its own.
local folder = (...):gsub("[^.]+$", "")
local ItemPicture = require(folder .. "ItemPicture")
local Pixels = require(folder .. "Pixels")

local Apricorns = {}

local PRICE = 200
local FIRST_TREE = 100 -- they are berries from here on: the engine has 43
local WIDTH, HEIGHT, FRAMES = 16, 32, 4
local PATH = "/berry_trees/apricorn_"

-- `m`, `d` and `h`: its colour, in the shade and in the light.
Apricorns.LIST = {
  { id = "RED APRICORN", number = 967, description = "A red fruit. KURT can\nmake a LEVEL BALL\nout of it.",
    m = { 239, 66, 58 }, d = { 181, 33, 41 }, h = { 255, 156, 140 } },
  { id = "BLUE APRICORN", number = 968, description = "A blue fruit. KURT can\nmake a LURE BALL\nout of it.",
    m = { 66, 123, 239 }, d = { 41, 74, 173 }, h = { 156, 198, 255 } },
  { id = "YELLOW APRICORN", number = 969, description = "A yellow fruit. KURT\ncan make a MOON BALL\nout of it.",
    m = { 247, 206, 58 }, d = { 206, 140, 33 }, h = { 255, 239, 165 } },
  { id = "GREEN APRICORN", number = 970, description = "A green fruit. KURT can\nmake a FRIEND BALL\nout of it.",
    m = { 82, 206, 90 }, d = { 41, 140, 74 }, h = { 189, 247, 165 } },
  { id = "PINK APRICORN", number = 971, description = "A pink fruit. KURT can\nmake a LOVE BALL\nout of it.",
    m = { 255, 148, 189 }, d = { 222, 99, 148 }, h = { 255, 214, 231 } },
  { id = "WHITE APRICORN", number = 972, description = "A white fruit. KURT can\nmake a FAST BALL\nout of it.",
    m = { 239, 239, 247 }, d = { 181, 189, 214 }, h = { 255, 255, 255 } },
  { id = "BLACK APRICORN", number = 973, description = "A black fruit. KURT can\nmake a HEAVY BALL\nout of it.",
    m = { 99, 99, 107 }, d = { 66, 66, 74 }, h = { 181, 181, 189 } },
}

local FRUIT = {
  "........................", "........................", "........................",
  "...........oo...........", "..........onNo..........", "....oooo..onNo..oo......",
  "...onNnnooonNooonNo.....", "...oNnnnnnnnnnnnNNo.....", "....oNnnNnnnNnnNNo......",
  "....oNNNmNnNmNNNoo......", "...ommNmmmNmmmNmddo.....", "...ommmmmmmmmmmmmddo....",
  "..ommhwmmmmmmmmmmddo....", "..ommwwmmmmmmmmmmddo....", "..ommhmmmmmmmmmmdddo....",
  "..ommmmmmmmmmmmmdddo....", "..ommmmmmmmmmmmddddo....", "...ommmmmmmmmmddddo.....",
  "...odmmmmmmmmdddddo.....", "....oddmmmdddddddo......", ".....ooddddddddoo.......",
  ".......oooddooo.........", "..........oo............", "........................",
}
local FRUIT_COLORS = { o = { 49, 49, 49 }, n = { 198, 140, 82 }, N = { 140, 90, 58 }, w = { 255, 255, 255 } }

local CROWN = {
  "................", "................", "......gggg......", "....ggllllgg....", "...gllLLllllg...",
  "..gllLllllmllg..", "..glLllmlllmlg..", ".gllllllllmllmg.", ".glllmlllllllmg.", "gmllllllmllllmmg",
  "gllmllllllmllmmg", "gmllllmllllmlmmg", "gmmlllllllllmmmg", ".gmmllmlllmmmmg.", ".gmmmmlllmmmmmg.",
  "..ggmmmmmmmmgg..", "....ggggggggg...",
}
local TRUNK = {
  "......gbBdg.....", ".......bBd......", ".......bBd......", "......bbBdd.....", "....sbbbBddds...",
  "...ssbdsbdsbds..", "...sssssssssss..", ".....sssssss....",
}
Apricorns.TREE_COLORS = {
  g = { 33, 99, 57 }, l = { 140, 222, 99 }, L = { 206, 247, 148 }, m = { 74, 173, 82 },
  b = { 173, 115, 66 }, B = { 140, 90, 58 }, d = { 99, 58, 41 }, s = { 58, 58, 25 },
}
local TREE_COLORS = Apricorns.TREE_COLORS
local HANGING, HANGING_AT = { ".oo.", "ohmo", "omdo", ".oo." }, { { 2, 13 }, { 9, 10 }, { 8, 16 } }
local INK = { 49, 41, 41 }

local function colorsOf(apricorn, colors)
  return setmetatable({ m = apricorn.m, d = apricorn.d, h = apricorn.h }, { __index = colors })
end

-- Returns why not when the game refuses one.
function Apricorns.register(content)
  for _, row in ipairs(Apricorns.LIST) do
    local ok, reason = content.items:register(row.id, { name = row.id, index = row.number, price = PRICE,
      pocket = "ITEMS", description = row.description })
    if not ok then return row.id .. ": " .. tostring(reason) end
  end
end

-- Which tree an item grows on, as the engine counts berries; nil for the
-- others.
function Apricorns.tree(item)
  for i, row in ipairs(Apricorns.LIST) do
    if "ITEM_" .. row.id:gsub(" ", "_") == item then return FIRST_TREE + i end
  end
end

-- A grown tree with its ground at `top` + 30, its crown `low` pixels lower:
-- with `thing` { rows, colors } where its fruit hangs, or bare.
function Apricorns.paintTree(pixels, top, low, thing)
  pixels:stamp(TRUNK, TREE_COLORS, 0, top + 22)
  pixels:stamp(CROWN, TREE_COLORS, 0, top + 5 + low)
  for _, at in ipairs(thing and HANGING_AT or {}) do pixels:stamp(thing[1], thing[2], at[1], top + at[2] + low) end
end

function Apricorns.fruit(apricorn) return { HANGING, colorsOf(apricorn, { o = INK }) } end

-- The four frames of a tree, one over the other: bare and with fruit, each
-- standing and with its crown a pixel lower.
function Apricorns.paint(apricorn, pixels)
  for frame = 0, FRAMES - 1 do
    Apricorns.paintTree(pixels, frame * HEIGHT, frame % 2, frame >= 2 and Apricorns.fruit(apricorn))
  end
end

-- What `paint(pixels)` draws, 16 wide and `high`, as the engine reads the
-- pictures of its own trees.
function Apricorns.painted(high, paint)
  local cells = {}
  for i = 1, WIDTH * high do cells[i] = "\0\0\0\0" end
  paint(Pixels.new(WIDTH, high, function(x, y, rgb)
    cells[y * WIDTH + x + 1] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end))
  return table.concat(cells)
end

function Apricorns.bytes(apricorn)
  return Apricorns.painted(HEIGHT * FRAMES, function(pixels) Apricorns.paint(apricorn, pixels) end)
end

-- What the engine has to know of a tree.  `like`: one of its own.
function Apricorns.entry(number, like)
  local entry = { berry = FIRST_TREE + number, sheet = Apricorns.LIST[number].id:lower():gsub(" ", "_"),
    file = "apricorn_" .. number .. ".rgba", width = WIDTH, height = HEIGHT * FRAMES,
    frames = {}, stages = {} }
  for frame = 0, FRAMES - 1 do entry.frames[frame + 1] = { y = frame * HEIGHT, w = WIDTH, h = HEIGHT } end
  local full = #like.stages
  for stage, row in ipairs(like.stages) do
    local first = stage == full and 2 or 0
    entry.stages[stage] = { gfxId = like.stages[full].gfxId, paletteSlot = row.paletteSlot,
      anim = { { frame = first, duration = 48 }, { frame = first + 1, duration = 48 } } }
  end
  return entry
end

-- What draws the map may read from a cache of its own: any of the engine's
-- gives the pictures too, `picture(path, read)`, and `add(trees)` puts what is
-- known of each beside its own trees.
function Apricorns.lend(engine, picture, add)
  local manifest, lent = engine.FieldEffects.berryManifest, setmetatable({}, { __mode = "k" })
  local function open(cache)
    local read = cache.read
    function cache:read(path)
      return picture(path, function(own) return read(self, own) end) or read(self, path)
    end
    lent[cache] = true
  end
  function engine.FieldEffects.berryManifest()
    local all, cache = manifest(), engine.FieldSheets._cache or engine.Dataset.cache()
    if all and not lent[cache] then
      open(cache)
      add(all.trees)
    end
    return all
  end
end

-- Those that grow wild.
local function picture(path)
  local number = path:match(PATH .. "(%d+)%.rgba$")
  return number and Apricorns.bytes(Apricorns.LIST[tonumber(number)])
end

local function add(trees)
  for i in ipairs(Apricorns.LIST) do trees[FIRST_TREE + i] = Apricorns.entry(i, trees[1]) end
end

function Apricorns.install(engine)
  for _, row in ipairs(Apricorns.LIST) do
    ItemPicture.wrap(engine, row.number, FRUIT, colorsOf(row, FRUIT_COLORS))
  end
  Apricorns.lend(engine, picture, add)
end

return Apricorns
