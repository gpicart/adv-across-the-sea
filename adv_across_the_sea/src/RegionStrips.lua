-- Regions side by side, each with its own scenery between edges that lean, and
-- the one pointed at open: what the choice of a region (src/RegionPicture.lua),
-- that of who the player is (src/CharacterChoice.lua) and that of the first
-- POKéMON (src/TrioPicture.lua) share.
--
-- `view`: cursor, question, ticks; `open`, how open each region is; `opening`,
-- from 0 to 1, how far they have come in.  `regions`: { name }, in order; when
-- a strip is for somebody of a region, `place` is the region's name and `shift`
-- how far from the middle of its scenery they are.
local TrioScenery = require((...):gsub("[^.]+$", "") .. "TrioScenery")

local RegionStrips = {}

local WIDTH = 240
local TOP, BOTTOM = 18, 138 -- of the scenery
RegionStrips.TOP = TOP
local ROW, SKEW = 2, 24 -- the lines it is drawn in; how far its edges lean
local WHITE, NIGHT, SOFT = { 255, 255, 255 }, { 20, 22, 44 }, { 184, 192, 224 }
local REGIONS = { KANTO = { 216, 56, 56 }, JOHTO = { 216, 144, 32 }, HOENN = { 24, 152, 120 } }
local MOTES = { KANTO = { 255, 255, 255 }, JOHTO = { 232, 88, 40 }, HOENN = { 224, 255, 255 } }
-- How much wider the one pointed at is than its share.
local OPEN = 60
local LATE = 0.3 -- of the time it takes them all to come in, the wait of the last

local function box(rgb, x, y, w, h, alpha, round)
  love.graphics.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, alpha or 1)
  love.graphics.rectangle("fill", x, y, w, h, round or 0)
end

local function placeOf(region) return region.place or region.name end

local function centred(font, text, x, y, rgb)
  love.graphics.setColor(1, 1, 1, 1)
  font.draw(text, math.floor(x - font.measure(text) / 2), y, { colors = {
    fg = { rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1 }, shadow = { 0, 0, 0, 0.5 }, bg = { 0, 0, 0, 0 } } })
end

-- Fast at first, then slower: 0 to 1.
function RegionStrips.ease(time) return 1 - (1 - math.min(1, math.max(0, time))) ^ 3 end

function RegionStrips.blend(a, b, share) return a + (b - a) * share end

-- How far to the right a region's edge is at a height.
local function lean(y) return math.floor(SKEW / 2 - SKEW * y / (BOTTOM - TOP) + 0.5) end

-- The edges of the regions, by how open each one is (0 to 1), and how much of
-- the screen `whole` gives to the one at `cursor`.  `wider`: instead of OPEN.
function RegionStrips.edges(open, whole, cursor, wider)
  local count, out, x = #open, { 0 }, 0
  wider = wider or OPEN
  local rest = count > 1 and wider / (count - 1) or 0
  for i = 1, count do
    local width = WIDTH / count - rest + (wider + rest) * RegionStrips.ease(open[i])
    x = x + RegionStrips.blend(width, i == cursor and WIDTH or 0, RegionStrips.ease(whole))
    out[i + 1] = math.floor(x + 0.5)
  end
  out[count + 1] = WIDTH
  return out
end

-- A picture whose upper left corner is at `x`, `y` of the scenery, as much of
-- it as is inside a region.  `strip`: from and to, its edges, and slide, how
-- far down it still is; `light`, from 0 to 1.
function RegionStrips.clip(picture, x, y, strip, light)
  local width, height = picture:getDimensions()
  local quad = love.graphics.newQuad(0, 0, 1, ROW, width, height)
  love.graphics.setColor(light, light, light, 1)
  for line = 0, height - 1, ROW do
    local at = y + line
    local left = math.max(0, x, strip.from + lean(at))
    local right = math.min(WIDTH, x + width, strip.to + lean(at))
    if at + strip.slide >= 0 and at + strip.slide < BOTTOM - TOP and right > left then
      quad:setViewport(left - x, line, right - left, ROW)
      love.graphics.draw(picture, quad, left, TOP + at + strip.slide)
    end
  end
end

-- Its scenery, with its middle between the edges.
local function drawScenery(region, strip, light)
  local middle = (math.max(0, strip.from) + math.min(WIDTH, strip.to)) / 2
  local spot = TrioScenery.WIDTH / 2 + (region.shift or 0)
  RegionStrips.clip(TrioScenery.of(placeOf(region)), -math.floor(spot - middle), 0, strip, light)
end

-- Petals, leaves or spray in the wind, inside the edges.
local function drawMotes(name, from, to, ticks)
  local height = BOTTOM - TOP
  for i = 1, 9 do
    local y = math.floor((i * 41 + ticks * (0.2 + i % 3 * 0.1)) % (height - 4))
    local x = math.floor((i * 67 - ticks * 0.3 + 6 * math.sin((ticks + i * 40) / 30)) % WIDTH)
    if x > from + lean(y) + 2 and x < to + lean(y) - 4 then box(MOTES[name], x, TOP + y, 2 + i % 2, 2, 0.75) end
  end
end

local function drawEdge(x)
  for y = 0, BOTTOM - TOP - 1, ROW do box(WHITE, x + lean(y) - 1, TOP + y, 3, ROW) end
end

local function drawHeads(font, view, regions, edges)
  box(NIGHT, 0, 0, WIDTH, TOP - 2)
  for i, region in ipairs(regions) do
    local left, right = edges[i], edges[i + 1]
    local on, fits = i == view.cursor, right - left > 36
    if fits or region.place then
      box(REGIONS[placeOf(region)], left + 2, 1, right - left - 4, TOP - 4, on and 1 or 0.35, 3)
    end
    if fits then centred(font, region.name, (left + right) / 2, 1, on and WHITE or SOFT) end
  end
  box(WHITE, 0, TOP - 2, WIDTH, 2)
end

local function drawFoot(font, view, regions)
  box(REGIONS[placeOf(regions[view.cursor])], 0, BOTTOM, WIDTH, 160 - BOTTOM)
  box(WHITE, 0, BOTTOM, WIDTH, 2)
  centred(font, view.question, WIDTH / 2, BOTTOM + 4, WHITE)
end

local function stripOf(view, edges, i)
  local from, to = edges[i], edges[i + 1]
  if from <= 0 and to > 0 then from = -SKEW end
  if to >= WIDTH and from < WIDTH then to = WIDTH + SKEW end
  local late = LATE * i / #view.open
  local far = 1 - RegionStrips.ease(view.opening * (1 + LATE) - late)
  return { from = from, to = to, middle = (edges[i] + edges[i + 1]) / 2,
    slide = math.floor((i % 2 == 1 and -1 or 1) * 62 * far) * ROW }
end

-- `inside(i, strip, light)`, if there is one, draws what stands in a region.
function RegionStrips.drawBack(view, regions, edges, inside)
  love.graphics.clear(NIGHT[1] / 255, NIGHT[2] / 255, NIGHT[3] / 255, 1)
  for i, region in ipairs(regions) do
    local strip, light = stripOf(view, edges, i), 0.45 + 0.55 * RegionStrips.ease(view.open[i])
    if strip.to - strip.from > SKEW then
      drawScenery(region, strip, light)
      if i == view.cursor then drawMotes(placeOf(region), strip.from, strip.to, view.ticks) end
      if inside then inside(i, strip, light) end
    end
  end
  if view.opening < 1 then return end
  for i = 2, #regions do
    if edges[i] > 0 and edges[i] < WIDTH then drawEdge(edges[i]) end
  end
end

-- The names above, and the question below.
function RegionStrips.drawFrame(font, view, regions, edges)
  drawHeads(font, view, regions, edges)
  drawFoot(font, view, regions)
  love.graphics.setColor(1, 1, 1, 1)
end

return RegionStrips
