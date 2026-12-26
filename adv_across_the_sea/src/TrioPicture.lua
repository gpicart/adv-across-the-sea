-- How the choice of the first POKéMON looks (src/TrioChoice.lua): the three
-- regions side by side, each with its own scenery and its three.  The one
-- pointed at opens; when one POKéMON is asked for, it takes the whole screen.
local RegionStrips = require((...):gsub("[^.]+$", "") .. "RegionStrips")

local TrioPicture = {}

local TOP = RegionStrips.TOP
local SPRITE, ICON = 64, 32
-- Where the three stand: beside each other's feet in an open region, one
-- under the other in a closed one, and in a row on the whole screen.
local GROUP = { { x = 0, y = 78 }, { x = -30, y = 116 }, { x = 30, y = 116 } }
local COLUMN = { { x = 7, y = 38 }, { x = 0, y = 74 }, { x = -7, y = 110 } }
local HOP = 90 -- frames between two hops of the same one
local ease, blend = RegionStrips.ease, RegionStrips.blend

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

-- `view`: trios { name, species }, cursor, question, ticks; `open`, how open
-- each region is; `whole`, how much of the screen the chosen one has;
-- `focus`, how much each of its three is pointed at; `opening`, from 0 to 1.
function TrioPicture.draw(engine, view)
  local edges = RegionStrips.edges(view.open, view.whole, view.cursor)
  RegionStrips.drawBack(view, view.trios, edges)
  if view.opening == 1 then
    for i in ipairs(view.trios) do
      drawThree(engine, view, i, (edges[i] + edges[i + 1]) / 2)
    end
  end
  RegionStrips.drawFrame(engine.Font, view, view.trios, edges)
end

return TrioPicture
