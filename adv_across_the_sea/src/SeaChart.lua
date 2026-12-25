-- The mapmaker's sheet when it is finished: Kanto and Hoenn drawn with ink and
-- a few washes of colour, and the sea in between.  The shape of the land is
-- read from each game's own map, which the player's imports have; how it is
-- drawn is ours.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local SeaChart = { WIDTH = 240, HEIGHT = 160 }

local function hex(text)
  local n = tonumber(text, 16)
  return { math.floor(n / 65536), math.floor(n / 256) % 256, n % 256 }
end

local INK, FADED = hex("4a3428"), hex("8a6a50")
local PAPER, PALE, STAIN = hex("f0e0b8"), hex("f8ecd0"), hex("dcc490")
local SEA, SHOAL, WAVE = hex("b8d4cc"), hex("98c0c0"), hex("a4c8c4")
local LAND = { hex("88a868"), hex("a0bc78"), hex("bccc8c"), hex("d8d8a4") } -- the higher, the lighter
local ROAD, TOWN, SEAL = hex("e0a860"), hex("c84830"), hex("f8e8c8")

-- Where the paper ends and the frame starts, and each region on it.  A region
-- is `scale` times smaller than its game's map; `towns` are cells of 8 there.
local FRAME = 6
local SCALE = 2
SeaChart.REGIONS = {
  {
    id = "hoenn", x = 9, y = 78, left = 0, top = 0, width = 250, height = 150,
    towns = {
      { 5, 13 }, { 5, 11 }, { 2, 11 }, { 5, 8 }, { 3, 16 }, { 1, 7, 1, 2 }, { 9, 12, 1, 2 }, { 9, 8, 2, 1 }, { 6, 5 },
      { 4, 2 }, { 13, 2 }, { 19, 5, 2, 1 }, { 25, 7, 2, 1 }, { 22, 9 }, { 28, 10, 1, 2 }, { 18, 12 },
    },
  },
  {
    id = "kanto", x = 136, y = 6, left = 24, top = 16, width = 192, height = 143,
    fades = 13, -- its west goes on into a country that nobody has drawn yet
    button = { x = 192, y = 128 }, -- what its game draws on the sea, down to the corner
    towns = {
      { 8, 15 }, { 8, 12 }, { 8, 8 }, { 18, 7 }, { 18, 13 }, { 18, 10 }, { 15, 10 }, { 22, 10 }, { 16, 16 }, { 8, 18 },
      { 6, 7 },
    },
  },
}
-- What lies beyond KANTO's own map: a little isle with a volcano, for the
-- SEVII ISLANDS.  A digit is how high the land is.
SeaChart.ISLES = {
  sevii = { x = 204, y = 88, spot = { 4, 4 }, rows = {
    ".......11111......", ".....112222111....", "...1112233322111..", "..11222333322211..", ".112223333332221..",
    ".1122222332222211.", "..11222222222211..", "...111122221111...", "......11111.......",
  } },
}
-- From pier to pier, around the islands; the first and the last only bend it.
SeaChart.COURSE = {
  { 40, 126 }, { 51, 132 }, { 63, 138 }, { 74, 145 }, { 98, 149 }, { 126, 148 }, { 150, 126 }, { 163, 98 },
  { 165, 74 }, { 176, 59 }, { 192, 53 }, { 200, 50 },
}
SeaChart.MIDWAY = 5 / 9 -- the share of it at { 150, 126 }

local BLANK, WATER, ROUTE = 0, -1, 5

-- What a colour of the games' maps stands for: WATER, ROUTE or 1 to 4, how
-- high the land is.
function SeaChart.kindOf(r, g, b)
  if b > 180 and b > r + 20 then return WATER end
  if g > r and g > b then
    return r < 40 and 1 or r < 70 and 2 or r < 120 and 3 or 4
  end
  return ROUTE
end

local function isButton(region, x, y)
  return region.button ~= nil and x >= region.button.x and y >= region.button.y
end

local function isTown(region, x, y)
  for _, town in ipairs(region.towns) do
    local left, top = town[1] * 8 - 1, town[2] * 8 - 1
    if x >= left and y >= top and x <= left + (town[3] or 1) * 8 and y <= top + (town[4] or 1) * 8 then return true end
  end
  return false
end

-- The commonest kind among the pixels that become one.
local function commonest(region, at, x, y)
  local count, best = {}, nil
  for line = 0, SCALE - 1 do
    for column = 0, SCALE - 1 do
      local px, py = region.left + x * SCALE + column, region.top + y * SCALE + line
      local kind = SeaChart.kindOf(at(px, py))
      if isTown(region, px, py) then kind = ROUTE elseif isButton(region, px, py) then kind = WATER end
      count[kind] = (count[kind] or 0) + 1
      if not best or count[kind] > count[best] then best = kind end
    end
  end
  return best
end

-- Beyond the west of a region: paper without a line, and then nothing.
local MIST = { width = 16, bottom = 64, height = 16 }
local function fade(kinds, region)
  for y = region.y, MIST.bottom do
    for x = -MIST.width, region.fades + math.floor(Pixels.rough(y, 5, 6) * 4) do
      local i = y * SeaChart.WIDTH + region.x + x
      if x < 0 or kinds[y * SeaChart.WIDTH + region.x] ~= WATER or kinds[i] == WATER then kinds[i] = BLANK end
    end
  end
end

-- Roads as thin as a line of the pen: what touches their side is land.
local function thin(kinds)
  local edges = {}
  for i, kind in pairs(kinds) do
    if kind == ROUTE then
      for _, step in ipairs({ 1, -1, SeaChart.WIDTH, -SeaChart.WIDTH }) do
        local beside = kinds[i + step] or WATER
        if beside ~= ROUTE then edges[i] = math.max(edges[i] or 1, beside) end
      end
    end
  end
  for i, kind in pairs(edges) do kinds[i] = kind end
end

local function addIsles(kinds)
  for _, isle in pairs(SeaChart.ISLES) do
    for line, row in ipairs(isle.rows) do
      for column = 1, #row do
        local kind = tonumber(row:sub(column, column))
        if kind then kinds[(isle.y + line - 1) * SeaChart.WIDTH + isle.x + column - 1] = kind end
      end
    end
  end
end

-- The kinds of the whole sheet by place, WATER where no region is.
function SeaChart.survey(maps)
  local kinds = {}
  for i = 0, SeaChart.WIDTH * SeaChart.HEIGHT - 1 do kinds[i] = WATER end
  for _, region in ipairs(SeaChart.REGIONS) do
    for y = 0, math.floor(region.height / SCALE) - 1 do
      for x = 0, math.floor(region.width / SCALE) - 1 do
        local kind = commonest(region, maps[region.id], x, y)
        if kind ~= WATER then kinds[(region.y + y) * SeaChart.WIDTH + region.x + x] = kind end
      end
    end
  end
  thin(kinds)
  for _, region in ipairs(SeaChart.REGIONS) do
    if region.fades then fade(kinds, region) end
  end
  addIsles(kinds)
  return function(x, y) return kinds[y * SeaChart.WIDTH + x] or WATER end
end

-- How far the nearest land is, up to `most`.
local function shoreAt(at, x, y, most)
  for far = 1, most do
    for step = -far, far do
      if at(x + step, y - far) > 0 or at(x + step, y + far) > 0 or at(x - far, y + step) > 0
        or at(x + far, y + step) > 0 then return far end
    end
  end
end

local function seaColor(at, x, y)
  local far = shoreAt(at, x, y, 4)
  if far == 1 then return INK end
  if far == 2 then return SHOAL end
  if far == 4 and y % 2 == 0 then return SHOAL end
  -- Little waves, in rows.
  local row = math.floor(y / 9)
  if y % 9 == 4 and (x + row * 13) % 31 < 5 or y % 9 == 3 and (x + row * 13) % 31 == 5 then return WAVE end
  return SEA
end

local function mistColor(x, y)
  local region = SeaChart.REGIONS[2]
  local share = (x - region.x + MIST.width) / (MIST.width + region.fades)
  local lower = math.min(1, (MIST.bottom - y) / MIST.height)
  return Pixels.tone({ SEA, PAPER, PAPER }, math.min(share * 1.4, 1) * lower, x, y, 1.2)
end

local function landColor(at, x, y)
  local kind = at(x, y)
  if kind == BLANK then return mistColor(x, y) end
  if kind == ROUTE then return ROAD end
  -- The side in the shade of a higher one.
  if at(x - 1, y - 1) > kind and at(x - 1, y - 1) < ROUTE then return LAND[math.max(1, kind - 1)] end
  return LAND[kind]
end

local function paper(pixels)
  for y = 0, SeaChart.HEIGHT - 1 do
    for x = 0, SeaChart.WIDTH - 1 do
      pixels:dot(Pixels.chance(math.floor(x / 2), y, 9) > 0.93 and STAIN or PAPER, x, y)
    end
  end
end

-- The edge of the sheet, with the marks that measure it.
local function frame(pixels)
  local right, bottom = SeaChart.WIDTH - FRAME, SeaChart.HEIGHT - FRAME
  pixels:box(INK, FRAME - 4, FRAME - 4, right - FRAME + 8, bottom - FRAME + 8)
  pixels:box(PALE, FRAME - 3, FRAME - 3, right - FRAME + 6, bottom - FRAME + 6)
  for x = FRAME, right - 1, 12 do
    pixels:box(FADED, x, FRAME - 3, 6, 2)
    pixels:box(FADED, x, bottom + 1, 6, 2)
  end
  for y = FRAME, bottom - 1, 12 do
    pixels:box(FADED, FRAME - 3, y, 2, 6)
    pixels:box(FADED, right + 1, y, 2, 6)
  end
  pixels:box(INK, FRAME - 1, FRAME - 1, right - FRAME + 2, bottom - FRAME + 2)
end

local function countries(pixels, at)
  for y = FRAME, SeaChart.HEIGHT - FRAME - 1 do
    for x = FRAME, SeaChart.WIDTH - FRAME - 1 do
      pixels:dot(at(x, y) == WATER and seaColor(at, x, y) or landColor(at, x, y), x, y)
    end
  end
end

local PEAK = { "..i..", ".ilf.", "illff" }
local TREE = { ".gg.", "gttg", ".ii." }

-- Mountains on the high ground and trees on the low, never on a road.
local function relief(pixels, at)
  local colors = { i = INK, l = PALE, f = FADED, g = hex("587848"), t = LAND[2] }
  local function free(x, y, kind)
    for line = 0, 3 do
      for column = -1, 5 do
        local here = at(x + column, y + line)
        if here < kind or here == ROUTE then return false end
      end
    end
    return true
  end
  for y = FRAME + 1, SeaChart.HEIGHT - FRAME - 4, 5 do
    for x = FRAME + 2 + y % 2 * 4, SeaChart.WIDTH - FRAME - 6, 8 do
      if free(x, y, 3) then pixels:stamp(PEAK, colors, x, y)
      elseif free(x, y, 1) then pixels:stamp(TREE, colors, x + 1, y) end
    end
  end
end

local CELL = 8
local function cornerOf(region, column, row)
  return region.x + math.floor((column * CELL - region.left) / SCALE),
    region.y + math.floor((row * CELL - region.top) / SCALE)
end

-- The middle of a cell of a region's map, or an isle's own spot.
function SeaChart.spot(regionId, at)
  local isle = SeaChart.ISLES[at]
  if isle then return isle.x + isle.spot[1], isle.y + isle.spot[2] end
  for _, region in ipairs(SeaChart.REGIONS) do
    if region.id == regionId then
      local x, y = cornerOf(region, at[1], at[2])
      return x + CELL / SCALE / 2, y + CELL / SCALE / 2
    end
  end
end

local function towns(pixels)
  for _, region in ipairs(SeaChart.REGIONS) do
    for _, town in ipairs(region.towns) do
      local x, y = cornerOf(region, town[1], town[2])
      local w, h = (town[3] or 1) * 4, (town[4] or 1) * 4
      pixels:box(INK, x - 1, y, w + 2, h)
      pixels:box(INK, x, y - 1, w, h + 2)
      pixels:box(TOWN, x, y, w, h)
      pixels:box(SEAL, x + 1, y + 1, 1, 1)
    end
  end
end

-- The rose of the winds: `y` and `x` are its middle.
local function rose(pixels, x, y)
  for turn = 0, 71 do
    local angle = turn * math.pi / 36
    pixels:dot(FADED, x + math.cos(angle) * 10 + 0.5, y + math.sin(angle) * 10 + 0.5)
  end
  for long = 0, 13 do
    local wide = math.floor((13 - long) / 4)
    for side = -wide, wide do
      local color = side <= 0 and INK or PALE
      pixels:dot(long > 10 and TOWN or color, x + side, y - long)
      pixels:dot(side <= 0 and PALE or INK, x + side, y + long)
      pixels:dot(side <= 0 and INK or PALE, x - long, y + side)
      pixels:dot(side <= 0 and PALE or INK, x + long, y + side)
    end
  end
  pixels:box(INK, x - 1, y - 1, 3, 3)
  pixels:box(SEAL, x, y, 1, 1)
end

local SHIP = {
  "........i........", "........irr......", "........ir.......", "....sss.i.sss....", "...sssssissss....",
  "...ssssaissssa...", "...sssaaisssaa...", "..ssssssisssss...", "..sssssaissssa...", "..aaaaaaiaaaaa...",
  "i.......i......ii", "iitttttttttttttti", ".itttttttttttttt.", ".iiiiiiiiiiiiii..", "..ddddddddddddd..",
}

-- The ribbon that the sheet's name is written on.
local function ribbon(pixels, x, y, width)
  for side = 0, 1 do
    local from = side == 0 and x - 7 or x + width - 3
    pixels:box(INK, from, y + 4, 10, 15)
    pixels:box(STAIN, from + 1, y + 5, 8, 13)
    for cut = 0, 3 do
      local at = side == 0 and from + cut or from + 9 - cut
      pixels:box(SEA, at, y + 8 + cut, 1, 7 - cut * 2)
    end
  end
  pixels:box(INK, x, y, width, 16)
  pixels:box(PALE, x + 1, y + 1, width - 2, 14)
  pixels:box(STAIN, x + 2, y + 13, width - 4, 1)
end

SeaChart.TITLE = { x = 19, y = 14, width = 96 }
SeaChart.SIGNED = { x = 19, y = 38, width = 96 }

local VOLCANO = { "...rr...", "..iffi..", ".illffi.", "illfffdi" }

-- The sheet before the last line is drawn.  `maps[region](x, y)`: the red,
-- green and blue, up to 255, of a region's own map.
function SeaChart.paint(pixels, maps)
  local at = SeaChart.survey(maps)
  paper(pixels)
  frame(pixels)
  countries(pixels, at)
  relief(pixels, at)
  towns(pixels)
  local isle = SeaChart.ISLES.sevii
  pixels:stamp(VOLCANO, { i = INK, l = PALE, f = FADED, d = STAIN, r = TOWN }, isle.x + 6, isle.y + 1)
  rose(pixels, 209, 126)
  pixels:stamp(SHIP, { i = INK, s = PALE, a = STAIN, t = ROAD, r = TOWN, d = SHOAL }, 92, 54)
  ribbon(pixels, SeaChart.TITLE.x, SeaChart.TITLE.y, SeaChart.TITLE.width)
end

-- A place of the course, from 0 to 1.
function SeaChart.along(share)
  local points = SeaChart.COURSE
  local at = share * (#points - 3)
  local first = math.min(#points - 4, math.floor(at))
  local t = at - first
  local function mix(i)
    local a, b, c, d = points[first + 1][i], points[first + 2][i], points[first + 3][i], points[first + 4][i]
    return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
  end
  return math.floor(mix(1) + 0.5), math.floor(mix(2) + 0.5)
end

SeaChart.COLORS = { line = TOWN, ink = INK, paper = STAIN, pale = PALE }

return SeaChart
