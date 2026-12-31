-- The tiles Johto is made of: those of Kanto's towns and houses, read from
-- the player's own import.  Nothing of them is kept in this mod.
--
-- Colours are the numbers of src/Picture.lua.
local folder = (...):gsub("[^.]+$", "")
local Currents = require(folder .. "Currents")
local HostSheet = require(folder .. "HostSheet")
local Picture = require(folder .. "Picture")
local TreeTips = require(folder .. "TreeTips")
local WaterEdges = require(folder .. "WaterEdges")

local HostTiles = {}
HostTiles.__index = HostTiles

HostTiles.PAIR = "pallet_outdoor" -- the ground's
-- The other sets, each from a number on: Mt. Moon's, Viridian Forest's, and
-- those of two cities.  The last one is the first set again, for what stands
-- on a city's paving: where a block has grass there is paving instead, as in
-- Celadon's; and once more, on a park's slabs.
HostTiles.CAVE, HostTiles.FOREST, HostTiles.SAFFRON = 0x10000, 0x20000, 0x30000
HostTiles.CELADON, HostTiles.PAVED, HostTiles.SLABS = 0x40000, 0x50000, 0x60000
-- And with its trees in autumn, yellow and red.  Between two trees the second
-- name is that of the one in front, whose point is seen.
HostTiles.GOLD, HostTiles.SCARLET = 0x70000, 0x80000
HostTiles.GOLD_SCARLET, HostTiles.SCARLET_GOLD = 0x90000, 0xA0000
-- And on a beach: sand where there is grass, or the sea.
HostTiles.SANDY, HostTiles.WET = 0xB0000, 0xC0000
HostTiles.DEEP = 0xD0000 -- trees in a deep forest
HostTiles.HIGH = 0xE0000 -- on top of a hill: rock where there is grass
-- The Seafoam Islands', and again with ice where there is floor.
HostTiles.FROST, HostTiles.ICY = 0xF0000, 0x100000
HostTiles.RAPID = 0x110000 -- the sea with its currents, a number of src/CurrentWays.lua each
-- A rock of the sea, or the front of a pier, beside what ends the sea on its
-- left or on its right.
HostTiles.REEF, HostTiles.REEF_RIGHT = 0x120000, 0x130000
HostTiles.STONES = 0x140000 -- Saffron's, with its stones where there is grass
-- Sand that ends in foam and in grass: the number of the block with the foam
-- and, `GREEN` by `GREEN`, which of `GREENS` has the grass.
HostTiles.SHORE = 0x150000
HostTiles.NARROW = 0x170000 -- a pond that ends on its right too
local STEP = 0x10000
local GREEN = 0x1000
local GREENS = { [0] = 0x0D3, 0x0D4, 0x0D5, 0x0DB, 0x0DD, 0x0E3, 0x0E4, 0x0E5, 0x102, 0x103, 0x104, 0x105 }
local SAND = 0x0DC
-- A block of a cave by the water: its number and, `GREEN` by `GREEN`, which of
-- `LAPS` goes over it.  Of each block of a lap only what it has and the plain
-- one has not is seen, and only where what is below it is plain too.
HostTiles.LAPPED = 0x160000
HostTiles.CORNERS = { left = 1, right = 2, both = 3 } -- of the land, over water
HostTiles.BANKS = { middle = 4, left = 5, right = 6, both = 7 } -- where the water ends, over land
HostTiles.LIP = 8 -- the upper end of a high floor, over land beside it
local OPEN, BARE = 0x1AE, 0x281 -- the water of a cave and its floor
local LAPS = {
  { plain = OPEN, 0x1B4 }, { plain = OPEN, 0x1B3 }, { plain = OPEN, 0x1B4, 0x1B3 },
  { plain = BARE, 0x133 }, { plain = BARE, 0x132 }, { plain = BARE, 0x134 }, { plain = BARE, 0x132, 0x134 },
  { plain = BARE, 0x2D1 },
}
local PAIRS = { [0] = HostTiles.PAIR, "general__cave", "general__viridian_forest", "general__saffron_city",
  "general__celadon_city", [HostTiles.FROST / STEP] = "general__seafoam_islands",
  [HostTiles.ICY / STEP] = "general__seafoam_islands", [HostTiles.STONES / STEP] = "general__saffron_city",
  [HostTiles.LAPPED / STEP] = "general__cave" }
-- What moves, as FireRed counts it (tileset_anim.lua): each of its files has
-- all its blocks in a frame, and then again in the next.  And the currents,
-- drawn by us and faster than the sea under them.
local HOSTS = { "water", "flower" }
HostTiles.MOVING = { "water", "flower", "current" }

local SIZE = 256 -- pixels of a block
local SHARED = 0x280 -- the blocks before this one are the same in all the sets
local CAVE_FLOOR = 0x281
local ICE = 0x34B
-- Moss, that is stepped on: none of it goes over the people.
local FLAT = { [HostTiles.FOREST + 0x281] = true }
-- The sea, and as it is seen where it ends at a side.  And a pond's.
local SEA, POND = 0x12B, 0x1AE
local ENDS = { [HostTiles.REEF] = 0x12A, [HostTiles.REEF_RIGHT] = 0x12C, [HostTiles.NARROW] = 0x1AF }
local POND_TOP, POND_CORNER = 0x1A5, 0x1A7 -- where one begins, and its corner on the right
local FRONTS, FRONT = { [0x1CD] = true, [0x1CE] = true, [0x1CF] = true }, 4 * 16 -- of a pier, and its pixels
local FENCE, FENCED = 6 * 16, { [0x2B0] = true, [0x2B1] = true, [0x2B2] = true } -- pixels above a roof of Celadon's
local GRASS = { 0x008, 0x009, 0x010, 0x011 }
local GROUND = { 0x008, 0x009, 0x010, 0x011, 0x0DB, 0x0DC, 0x0DD } -- and that of a path
local NATURE = { 0x008, 0x009, 0x010, 0x011, 0x0D3, 0x0D4, 0x0D5, 0x0DB, 0x0DC, 0x0DD, 0x0E3, 0x0E4, 0x0E5 }
local PAVING = HostTiles.SAFFRON + 0x2E9
local PAVINGS = { [HostTiles.CELADON] = PAVING, [HostTiles.PAVED] = PAVING, [HostTiles.STONES] = PAVING,
  [HostTiles.SLABS] = 0x1C1, [HostTiles.SANDY] = 0x0DC, [HostTiles.WET] = 0x12B, [HostTiles.HIGH] = 0x071 }

-- The leaves' tones, from the shade to the light.
local YELLOW = { { 140, 74, 24 }, { 206, 115, 33 }, { 247, 173, 57 }, { 255, 222, 115 } }
local RED = { { 107, 41, 41 }, { 173, 57, 41 }, { 231, 107, 66 }, { 255, 165, 107 } }
local DARK = { { 24, 66, 41 }, { 41, 107, 57 }, { 66, 148, 66 }, { 107, 189, 82 } }
-- By set: the tones of a tree, and those of the one in front.
local LEAVES = { [HostTiles.GOLD] = { YELLOW, YELLOW }, [HostTiles.SCARLET] = { RED, RED },
  [HostTiles.GOLD_SCARLET] = { YELLOW, RED }, [HostTiles.SCARLET_GOLD] = { RED, YELLOW },
  [HostTiles.DEEP] = { DARK, DARK } }
-- As in src/GroundBlocks.lua.
local FOOT, LAST = { [0x014] = true, [0x015] = true, [0x016] = true, [0x017] = true }, 0x010

-- `import`: src/RegionImport.lua, Kanto's.  `decodePalettes`: native_pack.lua.
function HostTiles.new(import, decodePalettes)
  return setmetatable({ import = import, decodePalettes = decodePalettes, sheets = {}, kept = {} }, HostTiles)
end

-- One of Kanto's sets of tiles, by the engine's name for it.
function HostTiles:sheet(pair)
  self.sheets[pair] = self.sheets[pair] or HostSheet.new(self.import, pair, self.decodePalettes)
  return self.sheets[pair]
end

local function moving(rows)
  local out = {}
  for _, kind in ipairs(HOSTS) do
    local row = { frames = rows[kind].frames, slots = {}, count = #rows[kind].mids }
    for i, block in ipairs(rows[kind].mids) do row.slots[block] = i - 1 end
    out[kind] = row
  end
  return out
end

function HostTiles:load()
  if self.moving then return end
  local source = self:sheet(HostTiles.PAIR):file("anim_manifest.lua")
  self.moving = moving(assert(load(source, "@anim_manifest.lua", "t", {}))())
end

-- A block as Kanto's game has it: the pair of tilesets it is in, and its
-- number there.
function HostTiles.nameOf(number)
  local block = WaterEdges.split(number)
  local own = block % STEP
  if block - own == HostTiles.RAPID then return HostTiles.PAIR, SEA end
  return PAIRS[math.floor(block / STEP)] or HostTiles.PAIR, block >= HostTiles.SHORE and own % GREEN or own
end

-- The number of the sand that ends in the foam of a block and in the grass of
-- another one.
function HostTiles.shore(foam, grass)
  for i = 0, #GREENS do
    if GREENS[i] == grass then return HostTiles.SHORE + i * GREEN + foam end
  end
  error(("no sand ends in grass as %03X"):format(grass))
end

-- The number of a block of a cave with one of `LAPS` over it.
function HostTiles.lapped(block, lap) return HostTiles.LAPPED + lap * GREEN + block - HostTiles.CAVE end

-- A block of the ground under the people, with an edge of the water on it.
function HostTiles:edged(number)
  local block, edge = WaterEdges.split(number)
  return WaterEdges.over(self:block(block, "under"), block, edge, function(each) return self:block(each, "under") end)
end

function HostTiles:sheetOf(block)
  local pair, own = HostTiles.nameOf(block)
  return self:sheet(pair), own
end

-- Water has grass at its corners: in a cave there is floor instead.
local function withoutGrass(colors, sheet)
  local floor = sheet:layer(CAVE_FLOOR, "bottom")
  for at, color in pairs(colors) do
    local r, g, b = Picture.rgb(color)
    if g > r and g > b then colors[at] = floor[at] end
  end
end

-- The floor of a cave of ice, and then ice in its place.
local function frozen(colors, sheet)
  local floor, ice = {}, sheet:layer(ICE, "bottom")
  for _, color in pairs(sheet:layer(CAVE_FLOOR, "bottom")) do floor[color] = true end
  for at, color in pairs(colors) do
    if floor[color] then colors[at] = ice[at] end
  end
end

-- The colours of some blocks, as a set.
function HostTiles:colorsOf(blocks)
  if not self.kept[blocks] then
    local out = {}
    for _, block in ipairs(blocks) do
      for _, color in pairs(self:sheet(HostTiles.PAIR):layer(block, "bottom")) do out[color] = true end
    end
    self.kept[blocks] = out
  end
  return self.kept[blocks]
end

-- The colours of the grass and of a path of sand.
function HostTiles:nature() return self:colorsOf(NATURE) end

function HostTiles:pave(colors, block, with)
  local paving = self:block(with, "under")
  local grass = self:colorsOf(block - block % STEP == HostTiles.SLABS and GROUND or GRASS)
  local fence = FENCED[block - HostTiles.CELADON] and FENCE or 0
  for at, color in pairs(colors) do
    if grass[color] or at < fence then colors[at] = paving[at] end
  end
end

local TONES = { 84, 135, 190 } -- how light a green is at most, by tone

local function toneOf(r, g, b)
  local light = (r * 2 + g * 3 + b) / 6
  for tone, most in ipairs(TONES) do
    if light <= most then return tone end
  end
  return #TONES + 1
end

-- Not the shadow of a tree on the grass, which is bluer.
local function isLeaf(r, g, b) return g > r and b < g * 0.6 end

-- A layer of a tree in autumn.
local function autumn(colors, sheet, own, name, leaves)
  local out, last = {}, FOOT[own] and sheet:layer(own + LAST, name)
  for at, color in pairs(colors) do
    local r, g, b = Picture.rgb(color)
    local tones = leaves[last and last[at] ~= color and 2 or 1]
    out[at] = isLeaf(r, g, b) and Picture.color(tones[toneOf(r, g, b)]) or color
  end
  return out
end

-- The three layers of a set's own, by name.
local function layer(sheet, own, name, from)
  local colors, leaves = sheet:layer(own, name), LEAVES[from]
  return leaves and autumn(colors, sheet, own, name, leaves) or colors
end

-- One of those, with the shore or the posts of a pier that end the water beside
-- it: what the block of that side has and the open water has not.  `seen(block)` gives
-- the colours of a block.
local function reef(own, from, seen)
  local out, isNarrow = {}, from == HostTiles.NARROW
  local sea = seen(isNarrow and POND or SEA)
  local side = seen(own == POND_TOP and POND_CORNER or ENDS[from])
  local first = FRONTS[own] and FRONT or 0
  for at, color in pairs(seen(own)) do
    local isSide = at >= first and (not isNarrow or at % 16 >= 8)
    out[at] = isSide and side[at] ~= sea[at] and side[at] or color
  end
  return out
end

-- The sand of a shore, over what `foam` has: the grass is what the block of
-- its side has and the sand has not.  `foam` may be another edge of grass, and
-- what is grass there stays.
function HostTiles:shoreOver(foam, block)
  local out, sand = {}, self:block(SAND, "under")
  local grass = self:block(GREENS[math.floor(block % STEP / GREEN)], "under")
  local lawn = self:colorsOf(GRASS)
  for at, color in pairs(foam) do out[at] = not lawn[color] and grass[at] ~= sand[at] and grass[at] or color end
  return out
end

-- A block of a cave with what the water beside it changes.
function HostTiles:lapsOver(block)
  local own, out = block % STEP, {}
  local lap = LAPS[math.floor(own / GREEN)]
  local plain = self:block(HostTiles.CAVE + lap.plain, "under")
  for at, color in pairs(self:block(HostTiles.CAVE + own % GREEN, "under")) do out[at] = color end
  for _, number in ipairs(lap) do
    for at, color in pairs(self:block(HostTiles.CAVE + number, "under")) do
      if color ~= plain[at] and out[at] == plain[at] then out[at] = color end
    end
  end
  return out
end

-- What is over the people in a block with the tip of a tree.
function HostTiles:withTip(block, tip)
  local out = {}
  for at, color in pairs(self:block(block, "over")) do out[at] = color end
  for at, color in pairs(self:block(tip, "over")) do out[at] = color end
  return out
end

-- A block of the ground, "under" the people or "over" them: its colours by
-- pixel, from 0 to 255, nil where it is see-through.
function HostTiles:block(number, name)
  local edged, tip = TreeTips.split(number)
  if tip and name == "over" then return self:withTip(edged, tip) end
  local block, edge = WaterEdges.split(edged)
  if edge and name == "under" then
    self.kept[edged] = self.kept[edged] or self:edged(edged)
    return self.kept[edged]
  end
  local sheet, own = self:sheetOf(block)
  local from = block - block % STEP
  if name == "over" then return FLAT[block] and {} or layer(sheet, own, "top", from) end
  if ENDS[from] and not self.kept[block] then
    self.kept[block] = reef(own, from, function(each) return self:block(each, name) end)
  end
  if from == HostTiles.SHORE and not self.kept[block] then
    self.kept[block] = self:shoreOver(self:block(own, name), block)
  end
  if from == HostTiles.LAPPED and not self.kept[block] then self.kept[block] = self:lapsOver(block) end
  if not self.kept[block] then
    local out, bottom, middle = {}, layer(sheet, own, "bottom", from), layer(sheet, own, "middle", from)
    for at = 0, SIZE - 1 do out[at] = middle[at] or bottom[at] end
    if FLAT[block] then for at, color in pairs(layer(sheet, own, "top", from)) do out[at] = color end end
    if from == HostTiles.CAVE then withoutGrass(out, sheet) end
    if from == HostTiles.ICY then frozen(out, sheet) end
    if PAVINGS[from] then self:pave(out, block, PAVINGS[from]) end
    self.kept[block] = from == HostTiles.RAPID and Currents.over(out, 0, block - from) or out
  end
  return self.kept[block]
end

-- What the rocks at the sides of a block hide of a reflection in its water, as
-- a set of pixels.
function HostTiles:hides(number)
  local block, edge = WaterEdges.split((TreeTips.split(number)))
  local blocks, out = WaterEdges.rocks(block, edge), {}
  local from = block - block % STEP
  if from == HostTiles.LAPPED then
    for _, own in ipairs(LAPS[math.floor(block % STEP / GREEN)]) do blocks[#blocks + 1] = HostTiles.CAVE + own end
  end
  blocks[#blocks + 1], blocks[#blocks + 2] = block, ENDS[from]
  for _, each in ipairs(blocks) do
    local sheet, own = self:sheetOf(each)
    for at in pairs(sheet:layer(own, "middle")) do out[at] = true end
  end
  return out
end

local function isRapid(number) return number >= HostTiles.RAPID and number < HostTiles.REEF end

-- The number a block moves by, and the set it is of: a rock by a
-- shore moves as the rock, and the shore of a city and the waterfall of a cave
-- as any other.
local function movingAs(number)
  local block = WaterEdges.split((TreeTips.split(number)))
  local own = block % STEP
  local from = block - own
  if from == HostTiles.SHORE then return own % GREEN, from end
  if from == HostTiles.PAVED or ENDS[from] then return own, from end
  if from == HostTiles.CAVE and own < SHARED then return own, from end
  return block, 0
end

-- How a block moves: one of `MOVING`, or nil.  A cell of a house has none.
function HostTiles:motion(number)
  if not number then return nil end
  self:load()
  if isRapid(number) then return "current" end
  local block = movingAs(number)
  for kind, row in pairs(self.moving) do
    if row.slots[block] then return kind end
  end
end

function HostTiles:frames(kind)
  self:load()
  return kind == "current" and Currents.FRAMES or self.moving[kind].frames
end

-- The sea under a current moves at its own pace.
function HostTiles:rapid(number, frame)
  return Currents.over(self:frame("water", SEA, math.floor(frame / Currents.PACE)), frame, number - HostTiles.RAPID)
end

-- One that has an edge of the water too.
function HostTiles:edgedFrame(kind, number, frame)
  local block, edge = WaterEdges.split(number)
  return WaterEdges.over(self:frame(kind, block, frame), block, edge, function(each)
    return self:motion(each) == kind and self:frame(kind, each, frame) or self:block(each, "under")
  end)
end

-- A block that moves, as it is in a frame.
function HostTiles:frame(kind, number, frame)
  self:load()
  local edged = TreeTips.split(number)
  if select(2, WaterEdges.split(edged)) then return self:edgedFrame(kind, edged, frame) end
  if kind == "current" then return self:rapid(number, frame) end
  local row, block, from = self.moving[kind], movingAs(number)
  if ENDS[from] then return reef(block, from, function(each) return self:frame(kind, each, frame) end) end
  if from == HostTiles.SHORE then
    return self:shoreOver(self:frame(kind, block, frame), (TreeTips.split(number)))
  end
  row.file = row.file or self:sheet(HostTiles.PAIR):file("anim_" .. kind .. ".rgba")
  local start, out = (frame * row.count + row.slots[block]) * SIZE * 4, {}
  for at = 0, SIZE - 1 do
    out[at] = Picture.color({ row.file:byte(start + at * 4 + 1, start + at * 4 + 3) })
  end
  if from == HostTiles.PAVED then self:pave(out, from + block, PAVING) end
  return out
end

return HostTiles
