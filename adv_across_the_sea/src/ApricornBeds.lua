-- APRICORNS (src/Apricorns.lua) in the beds of the player's yards
-- (src/HomeGarden.lua).  Planted, each is one more berry for the engine, which
-- has 43: it waters, grows and picks them as its own, with what is told here,
-- and the GARDENER looks after them too.  They are chosen in the bag among the
-- BERRIES, though they are kept with the ITEMS.
local folder = (...):gsub("[^.]+$", "")
local Apricorns = require(folder .. "Apricorns")

local ApricornBeds = {}
ApricornBeds.__index = ApricornBeds

local FIRST = 110 -- the wild ones are before them
local LISTED = 43 -- the BERRIES of the game's own list
local PATH = "/berry_trees/apricorn_bed_"
-- Hours for each of the four stages: a day until they are ripe.
local HOURS, FEWEST, MOST = 6, 2, 4
local WIDTH, HEIGHT = 16, 32
local LOW_ROWS, HIGH_FRAMES = 48, 6 -- the earth and the sprout, which are any berry's; then young, in flower and ripe
local GROUND = 30

local YOUNG = {
  "......gggg......", "....ggllllg.....", "...glLLlllmg....", "...glLllmllg....", "..gllllllllmg...",
  "..gmlllmllmmg...", "...gmmllmmmg....", "....ggmmmgg.....", "......ggg.......",
}
local STEM = { ".......bB.......", ".......bd.......", ".......bd.......", ".....ssbdss.....", "......ssss......" }
-- White, with the colour of the fruit in the middle: green petals would be lost
-- among the leaves.
local FLOWER = { ".ff.", "fmmf", "fdmf", ".ff." }

-- `isHere()`: whether the player is in a yard.
function ApricornBeds.new(engine, isHere)
  local self = setmetatable({ engine = engine, isHere = isHere, items = {} }, ApricornBeds)
  for i, row in ipairs(Apricorns.LIST) do
    self.items[row.number] = FIRST + i
  end
  return self
end

function ApricornBeds.of(berry) return Apricorns.LIST[(tonumber(berry) or 0) - FIRST] end

local function paint(apricorn, pixels)
  local flower = { FLOWER, { f = { 255, 255, 255 }, m = apricorn.m, d = apricorn.d } }
  for frame = 0, HIGH_FRAMES - 1 do
    local top, low = frame * HEIGHT, frame % 2
    if frame < 2 then
      pixels:stamp(STEM, Apricorns.TREE_COLORS, 0, top + GROUND - #STEM)
      pixels:stamp(YOUNG, Apricorns.TREE_COLORS, 0, top + GROUND - #STEM - #YOUNG + low)
    else
      Apricorns.paintTree(pixels, top, low, frame < 4 and flower or Apricorns.fruit(apricorn))
    end
  end
end

-- `like`: the picture of one of the engine's, whose first rows are the same
-- in all.
function ApricornBeds.bytes(apricorn, like)
  return like:sub(1, WIDTH * LOW_ROWS * 4)
    .. Apricorns.painted(HEIGHT * HIGH_FRAMES, function(pixels) paint(apricorn, pixels) end)
end

function ApricornBeds.addPictures(engine)
  local own
  local function picture(path, read)
    local root, number = path:match("^(.*)" .. PATH .. "(%d+)%.rgba$")
    return number and ApricornBeds.bytes(Apricorns.LIST[tonumber(number)], read(root .. "/berry_trees/" .. own))
  end
  Apricorns.lend(engine, picture, function(trees)
    local like = trees[1]
    own = like.file
    for i, row in ipairs(Apricorns.LIST) do
      trees[FIRST + i] = { berry = FIRST + i, sheet = row.id:lower():gsub(" ", "_"), frames = like.frames,
        stages = like.stages, file = "apricorn_bed_" .. i .. ".rgba", width = like.width, height = like.height }
    end
  end)
end

-- What the engine asks about a berry.
function ApricornBeds:wrapTrees()
  local trees, items = self.engine.BerryTrees, self.items
  local info, toBerry, toItem, countString = trees.info, trees.itemToBerry, trees.berryToItem, trees.countString
  function trees.info(berry, ...)
    local row = ApricornBeds.of(berry)
    if not row then return info(berry, ...) end
    return { name = row.id, stageDuration = HOURS, minYield = FEWEST, maxYield = MOST }
  end
  function trees.itemToBerry(item, ...) return items[tonumber(item)] or toBerry(item, ...) end
  function trees.berryToItem(berry, ...)
    local row = ApricornBeds.of(berry)
    return row and row.number or toItem(berry, ...)
  end
  function trees.countString(berry, count)
    local row = ApricornBeds.of(berry)
    if not row then return countString(berry, count) end
    return row.id .. ((tonumber(count) or 0) < 2 and "" or "S")
  end
end

-- Those in the bag, as its rows.
function ApricornBeds:carried(bag, list)
  local out = {}
  for _, row in ipairs(list(bag, "ITEMS")) do
    if self.items[self.engine.ItemsData.toNumericId(row.id)] then out[#out + 1] = row end
  end
  return out
end

-- The bag that a bed opens has them after the BERRIES, with the numbers that
-- follow.
function ApricornBeds:wrapBag()
  local bag, skin, data = self.engine.Bag, self.engine.BagSkin, self.engine.ItemsData
  local list, choose, numberOf = bag.listPocket, skin.chooseBerry, data.berryNumber
  local isChoosing = false
  function skin.chooseBerry(ctx, done, location)
    isChoosing = location == nil and self.isHere()
    return choose(ctx, function(...)
      isChoosing = false
      return done(...)
    end, location)
  end
  function bag.listPocket(own, pocket)
    local rows = list(own, pocket)
    if not isChoosing or pocket ~= "BERRY_POUCH" then return rows end
    local all = { unpack(rows) }
    for _, row in ipairs(self:carried(own, list)) do all[#all + 1] = row end
    return all
  end
  function data.berryNumber(id, ...)
    local berry = isChoosing and self.items[data.toNumericId(id)]
    return berry and berry - FIRST + LISTED or numberOf(id, ...)
  end
  local scripts = self.engine.NativesBerry
  local hasBerries = scripts.playerHasBerries
  function scripts.playerHasBerries()
    if hasBerries() then return true end
    local session = self.engine.Runtime.getSession()
    return self.isHere() and #self:carried(session.bag, list) > 0
  end
end

function ApricornBeds:install()
  ApricornBeds.addPictures(self.engine)
  self:wrapTrees()
  self:wrapBag()
end

return ApricornBeds
