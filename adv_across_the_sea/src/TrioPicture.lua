-- How the choice of the first POKéMON looks (src/TrioChoice.lua): the three
-- regions side by side, each with its own scenery and its three.  The one
-- pointed at opens; when one POKéMON is asked for, it takes the whole screen.
local TrioScenery = require((...):gsub("[^.]+$", "") .. "TrioScenery")

local TrioPicture = {}

local WIDTH = 240
local TOP, BOTTOM = 18, 138 -- of the scenery
local ROW, SKEW = 2, 24 -- the lines it is drawn in; how far its edges lean
local SPRITE, ICON = 64, 32
local WHITE, NIGHT, SOFT = { 255, 255, 255 }, { 20, 22, 44 }, { 184, 192, 224 }
local REGIONS = { KANTO = { 216, 56, 56 }, JOHTO = { 216, 144, 32 }, HOENN = { 24, 152, 120 } }
local MOTES = { KANTO = { 255, 255, 255 }, JOHTO = { 232, 88, 40 }, HOENN = { 224, 255, 255 } }
-- How much wider the one pointed at is than its share.
local OPEN = 60
-- Where the three stand: beside each other's feet in an open region, one
-- under the other in a closed one, and in a row on the whole screen.
local GROUP = { { x = 0, y = 78 }, { x = -30, y = 116 }, { x = 30, y = 116 } }
local COLUMN = { { x = 7, y = 38 }, { x = 0, y = 74 }, { x = -7, y = 110 } }
local HOP = 90 -- frames between two hops of the same one

local function box(rgb, x, y, w, h, alpha, round)
  love.graphics.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, alpha or 1)
  love.graphics.rectangle("fill", x, y, w, h, round or 0)
end

local function centred(font, text, x, y, rgb)
  love.graphics.setColor(1, 1, 1, 1)
  font.draw(text, math.floor(x - font.measure(text) / 2), y, { colors = {
    fg = { rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1 }, shadow = { 0, 0, 0, 0.5 }, bg = { 0, 0, 0, 0 } } })
end

-- Fast at first, then slower: 0 to 1.
local function ease(time) return 1 - (1 - math.min(1, math.max(0, time))) ^ 3 end

local function blend(a, b, share) return a + (b - a) * share end

-- How far to the right a region's edge is at a height.
local function lean(y) return math.floor(SKEW / 2 - SKEW * y / (BOTTOM - TOP) + 0.5) end

-- The edges of the regions, by how open each one is (0 to 1), and how much of
-- the screen `whole` gives to the one at `cursor`.
function TrioPicture.edges(open, whole, cursor)
  local count, out, x = #open, { 0 }, 0
  local rest = count > 1 and OPEN / (count - 1) or 0
  for i = 1, count do
    local width = WIDTH / count - rest + (OPEN + rest) * ease(open[i])
    x = x + blend(width, i == cursor and WIDTH or 0, ease(whole))
    out[i + 1] = math.floor(x + 0.5)
  end
  out[count + 1] = WIDTH
  return out
end

-- One region's scenery from an edge to the other, with its middle between
-- them.  `slide`: how far down it still is.
local function drawScenery(name, from, to, slide, dark)
  local picture = TrioScenery.of(name)
  local shift = math.floor(TrioScenery.WIDTH / 2 - (math.max(0, from) + math.min(WIDTH, to)) / 2)
  local quad = love.graphics.newQuad(0, 0, 1, ROW, TrioScenery.WIDTH, TrioScenery.HEIGHT)
  for y = 0, BOTTOM - TOP - 1, ROW do
    local left, right = math.max(0, from + lean(y)), math.min(WIDTH, to + lean(y))
    if y + slide >= 0 and y + slide < BOTTOM - TOP and right > left then
      quad:setViewport(left + shift, y, right - left, ROW)
      love.graphics.setColor(dark, dark, dark, 1)
      love.graphics.draw(picture, quad, left, TOP + y + slide)
    end
  end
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

local function hopping(ticks, slot)
  local at = (ticks + slot * HOP / 3) % HOP
  return at < 16 and math.floor(5 * math.sin(at * math.pi / 16) + 0.5) or 0
end

-- `floor` is where the feet are.  `up`: in the middle of a hop.
local function drawFront(engine, species, x, floor, scale, light, up)
  local g, front = love.graphics, engine.Pokemon.frontPic(species)
  g.setColor(0, 0, 0, 0.3)
  g.ellipse("fill", x, floor - 2, 19 * scale, 4 * scale)
  if not front then return end
  -- What its picture leaves empty under the feet.
  local below = engine.PicCoords.front[species] or 0
  local quad = g.newQuad(0, 0, SPRITE, SPRITE, front.image:getDimensions())
  g.setColor(light, light, light, 1)
  g.draw(front.image, quad, math.floor(x - SPRITE * scale / 2), math.floor(floor - (SPRITE - below) * scale - up), 0,
    scale, scale)
end

local function drawIcon(pokemon, species, x, floor)
  local icon = pokemon.icon(species)
  if not icon then return end
  love.graphics.setColor(0.72, 0.72, 0.72, 1)
  love.graphics.draw(icon.image, icon.quads[0], math.floor(x - ICON / 2), floor - ICON)
end

-- Where one of the three stands, and how large: `whole` takes them from the
-- group to the row.
local function place(view, middle, slot, open)
  local whole, group = ease(view.whole), GROUP[slot]
  local x = blend(middle + group.x * open, 44 + (slot - 1) * 76, whole)
  local floor = blend(group.y, 104 + 10 * view.focus[slot], whole)
  return x, TOP + floor, blend(0.4 + 0.6 * open, 1 + view.focus[slot], whole)
end

local function drawThree(engine, view, index, middle)
  local open, three = ease(view.open[index]), view.trios[index].species
  if view.whole > 0 and index ~= view.cursor then return end
  if open < 0.5 then
    for slot, species in ipairs(three) do
      drawIcon(engine.Pokemon, species, middle + COLUMN[slot].x, TOP + COLUMN[slot].y)
    end
    return
  end
  local asked = math.max(view.focus[1], view.focus[2], view.focus[3])
  -- The one pointed at is in front of the others.
  for _, front in ipairs({ false, true }) do
    for slot, species in ipairs(three) do
      if (view.focus[slot] > 0.5) == front then
        local x, floor, scale = place(view, middle, slot, open)
        drawFront(engine, species, x, floor, scale, 1 - 0.45 * (asked - view.focus[slot]), hopping(view.ticks, slot))
      end
    end
  end
end

local function drawHeads(font, view, edges)
  box(NIGHT, 0, 0, WIDTH, TOP - 2)
  for i, trio in ipairs(view.trios) do
    local left, right = edges[i], edges[i + 1]
    if right - left > 36 then
      local on = i == view.cursor
      box(REGIONS[trio.name], left + 2, 1, right - left - 4, TOP - 4, on and 1 or 0.35, 3)
      centred(font, trio.name, (left + right) / 2, 1, on and WHITE or SOFT)
    end
  end
  box(WHITE, 0, TOP - 2, WIDTH, 2)
end

local function drawFoot(font, view)
  box(REGIONS[view.trios[view.cursor].name], 0, BOTTOM, WIDTH, 160 - BOTTOM)
  box(WHITE, 0, BOTTOM, WIDTH, 2)
  centred(font, view.question, WIDTH / 2, BOTTOM + 4, WHITE)
end

local function drawRegions(view, edges)
  for i, trio in ipairs(view.trios) do
    local from, to = edges[i], edges[i + 1]
    if from <= 0 and to > 0 then from = -SKEW end
    if to >= WIDTH and from < WIDTH then to = WIDTH + SKEW end
    local slide = math.floor((i % 2 == 1 and -1 or 1) * 62 * (1 - ease(view.opening * 1.3 - i * 0.1))) * ROW
    if to - from > SKEW then
      drawScenery(trio.name, from, to, slide, 0.45 + 0.55 * ease(view.open[i]))
      if i == view.cursor then drawMotes(trio.name, from, to, view.ticks) end
    end
  end
  if view.opening < 1 then return end
  for i = 2, #view.trios do
    if edges[i] > 0 and edges[i] < WIDTH then drawEdge(edges[i]) end
  end
end

-- `view`: trios { name, species }, cursor, question, ticks; `open`, how open
-- each region is; `whole`, how much of the screen the chosen one has;
-- `focus`, how much each of its three is pointed at; `opening`, from 0 to 1.
function TrioPicture.draw(engine, view)
  love.graphics.clear(NIGHT[1] / 255, NIGHT[2] / 255, NIGHT[3] / 255, 1)
  local edges = TrioPicture.edges(view.open, view.whole, view.cursor)
  drawRegions(view, edges)
  if view.opening == 1 then
    for i in ipairs(view.trios) do
      drawThree(engine, view, i, (edges[i] + edges[i + 1]) / 2)
    end
  end
  drawHeads(engine.Font, view, edges)
  drawFoot(engine.Font, view)
  love.graphics.setColor(1, 1, 1, 1)
end

return TrioPicture
