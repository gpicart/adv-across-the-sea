-- The mapmaker's sheet when it is finished: the regions drawn with ink and a
-- few washes of colour, and the sea in between.  The shape of the land is
-- read from each game's own map, which the player's imports have; how it is
-- drawn is ours.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local SeaChart = { WIDTH = 240, HEIGHT = 160 }

local function hex(text)
  local n = tonumber(text, 16)
  return { math.floor(n / 65536), math.floor(n / 256) % 256, n % 256 }
end

local INK, FADED = hex("4a3428"), hex("8a6a50")
local PAPER, PALE, STAIN = hex("f0e0b8"), hex("f8ecd0"), hex("dcc490")
local SEA, SHOAL, WAVE = hex("b8d4cc"), hex("98c0c0"), hex("a4c8c4")
local LAND = { hex("88a868"), hex("a0bc78"), hex("bccc8c"), hex("d8d8a4") } -- the higher, the lighter
-- The same for a region that has one of its own, `wash` in its layout.
local WASHES = {
  autumn = { hex("b89850"), hex("ccb068"), hex("dcc888"), hex("ecdcac") },
  tropic = { hex("60a088"), hex("7cb49c"), hex("9cc8b0"), hex("c0dcc4") },
}
local ROAD, TOWN, SEAL = hex("e0a860"), hex("c84830"), hex("f8e8c8")

-- Where the paper ends and the frame starts.
local FRAME = 6
local SCALE = 2
-- What is on the sheet and where: SeaLayoutTwo.lua, or SeaLayoutThree.lua
-- once Johto is open.
SeaChart.layout = require(folder .. "SeaLayoutTwo")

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
  for _, isle in pairs(SeaChart.layout.isles) do
    for line, row in ipairs(isle.rows) do
      for column = 1, #row do
        local kind = tonumber(row:sub(column, column))
        if kind then kinds[(isle.y + line - 1) * SeaChart.WIDTH + isle.x + column - 1] = kind end
      end
    end
  end
end

-- Where two regions meet: the line between them is not a straight one.
local function isWest(region, x, y)
  return region.joins ~= nil and x < region.joins * (0.6 + 0.6 * Pixels.rough(y, 3, 9))
end

local function isJoined(region, there, x, y)
  if not region.joins or there == WATER then return false end
  return there == ROUTE or isWest(region, x, y)
end

-- The kinds of the whole sheet by place, WATER where no region is, and the
-- region of each.
function SeaChart.survey(maps)
  local kinds, lands = {}, {}
  for i = 0, SeaChart.WIDTH * SeaChart.HEIGHT - 1 do kinds[i] = WATER end
  for number, region in ipairs(SeaChart.layout.regions) do
    local before = SeaChart.layout.regions[number - 1] -- the one to the west of who `joins`
    for y = 0, math.floor(region.height / SCALE) - 1 do
      for x = 0, math.floor(region.width / SCALE) - 1 do
        local kind, i = commonest(region, maps[region.id], x, y), (region.y + y) * SeaChart.WIDTH + region.x + x
        if kind ~= WATER and not isJoined(region, kinds[i], x, y) then
          kinds[i] = kind
        end
        lands[i] = isWest(region, x, y) and before or kind ~= WATER and region or lands[i]
      end
    end
  end
  thin(kinds)
  for _, region in ipairs(SeaChart.layout.regions) do
    if region.fades then fade(kinds, region) end
  end
  addIsles(kinds)
  return function(x, y)
    local i = y * SeaChart.WIDTH + x
    return kinds[i] or WATER, lands[i]
  end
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
  local region = SeaChart.layout.regions[2]
  local share = (x - region.x + MIST.width) / (MIST.width + region.fades)
  local lower = math.min(1, (MIST.bottom - y) / MIST.height)
  return Pixels.tone({ SEA, PAPER, PAPER }, math.min(share * 1.4, 1) * lower, x, y, 1.2)
end

local function washOf(region) return region and WASHES[region.wash] or LAND end

-- Whether a country ends here: a dash of the pen on three rows of every five.
local function isBorder(at, x, y, region)
  local kind, beside = at(x + 1, y)
  return kind > 0 and region ~= nil and beside ~= nil and beside ~= region and y % 5 < 3
end

local function landColor(at, x, y)
  local kind, region = at(x, y)
  local wash = washOf(region)
  if kind == BLANK then return mistColor(x, y) end
  if kind == ROUTE then return ROAD end
  if isBorder(at, x, y, region) then return INK end
  -- The side in the shade of a higher one.
  if at(x - 1, y - 1) > kind and at(x - 1, y - 1) < ROUTE then return wash[math.max(1, kind - 1)] end
  return wash[kind]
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
      elseif free(x, y, 1) then
        local _, region = at(x + 1, y)
        colors.t = washOf(region)[2]
        pixels:stamp(TREE, colors, x + 1, y)
      end
    end
  end
end

local CELL = 8
local function cornerOf(region, column, row)
  return region.x + math.floor((column * CELL - region.left) / SCALE),
    region.y + math.floor((row * CELL - region.top) / SCALE)
end

-- Whether a region is on the sheet.
function SeaChart.has(regionId)
  for _, region in ipairs(SeaChart.layout.regions) do
    if region.id == regionId then return true end
  end
  return false
end

-- The middle of a cell of a region's map, or an isle's own spot.
function SeaChart.spot(regionId, at)
  local isle = SeaChart.layout.isles[at]
  if isle then return isle.x + isle.spot[1], isle.y + isle.spot[2] end
  for _, region in ipairs(SeaChart.layout.regions) do
    if region.id == regionId then
      local x, y = cornerOf(region, at[1], at[2])
      return x + CELL / SCALE / 2, y + CELL / SCALE / 2
    end
  end
end

local function towns(pixels)
  for _, region in ipairs(SeaChart.layout.regions) do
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

-- What a country's name is written on.
local function tag(pixels, name)
  pixels:box(INK, name.x, name.y, name.width, name.height)
  pixels:box(PALE, name.x + 1, name.y + 1, name.width - 2, name.height - 2)
  pixels:box(STAIN, name.x + 1, name.y + name.height - 2, name.width - 2, 1)
end

local VOLCANO = { "...rr...", "..iffi..", ".illffi.", "illfffdi" }

-- The sheet before the last line is drawn.  `maps[region](x, y)`: the red,
-- green and blue, up to 255, of a region's own map.
function SeaChart.paint(pixels, maps)
  local at, layout = SeaChart.survey(maps), SeaChart.layout
  paper(pixels)
  frame(pixels)
  countries(pixels, at)
  relief(pixels, at)
  towns(pixels)
  local isle = SeaChart.layout.isles.sevii
  pixels:stamp(VOLCANO, { i = INK, l = PALE, f = FADED, d = STAIN, r = TOWN }, isle.x + 6, isle.y + 1)
  rose(pixels, layout.rose.x, layout.rose.y)
  pixels:stamp(SHIP, { i = INK, s = PALE, a = STAIN, t = ROAD, r = TOWN, d = SHOAL }, layout.ship.x, layout.ship.y)
  for _, name in ipairs(layout.names or {}) do tag(pixels, name) end
  ribbon(pixels, layout.title.x, layout.title.y, layout.title.width)
end

-- A place of a line of the course, from its pier (0) to the middle of the
-- sea (1).  The first and the last of its points only bend it.
function SeaChart.along(points, share)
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
