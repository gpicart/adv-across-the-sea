-- Ecruteak City's spring: it moves, and what lies on its pond is on water.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Spring, things = Kit.module("PondSpring"), Kit.module("MapThings")
local MapGrid, city = Kit.module("MapGrid"), Kit.module("PlaceEcruteak")
local CELL = 16

local function same(a, b)
  for at = 0, a.width * a.height - 1 do
    if a.pixels[at] ~= b.pixels[at] then return false end
  end
  return true
end

-- Kanto's tiles: grass is 5, the hill 6, and the water another colour in each
-- frame.
local function flat(color)
  local out = {}
  for at = 0, CELL * CELL - 1 do out[at] = color end
  return out
end
local tiles = {
  block = function(_, number, name) return name == "under" and flat(number < 0x68 and 5 or 6) or {} end,
  frame = function(_, _, _, frame) return flat(10 + frame) end,
  colorsOf = function() return { [5] = true } end,
}

for _, name in ipairs({ "hill", "rings" }) do
  local draw = Spring[name]
  t.check(same(draw(tiles), draw(tiles, 0)), name .. ": without a number it is the first picture")
  local changes = 0
  for frame = 0, Spring.FRAMES - 1 do
    if not same(draw(tiles, frame), draw(tiles, (frame + 1) % Spring.FRAMES)) then changes = changes + 1 end
  end
  t.check(changes >= 4, name .. ": it moves, " .. changes .. " times a turn")
end
local grid = MapGrid.new(city, {})
local solids = grid:solids(things)
local frames, placed = {}, {}
for _, row in ipairs(city.things) do
  local thing = things[row[1]]
  placed[row[1]] = { x = row[2], y = row[3], thing = thing }
  if thing.frames then frames[thing.frames] = true end
end
t.check(next(frames) and not next(frames, next(frames)), "all that moves has as many pictures")

-- The cells of the pond with something of a picture on them.
local function drawn(place, frame)
  local picture, cells = place.thing.draw(tiles, frame), {}
  local top = place.y + 1 - picture.height / CELL
  for at in pairs(picture.pixels) do
    local x, y = at % picture.width, math.floor(at / picture.width)
    cells[(top + math.floor(y / CELL)) * grid.width + place.x + math.floor(x / CELL)] = true
  end
  return cells
end

for frame = 0, Spring.FRAMES - 1 do
  local isWater = true
  for at in pairs(drawn(placed.springRings, frame)) do
    isWater = isWater and grid:letter(at % grid.width, math.floor(at / grid.width)) == "o"
  end
  t.check(isWater, "all of picture " .. frame .. " is on the pond")
end

local spring, front = placed.spring, placed.spring.y + 1
for x = spring.x, spring.x + spring.thing.cells[1] - 1 do
  t.check(solids[spring.y * grid.width + x], "nobody goes through the rocks at " .. x)
  t.check(grid:letter(x, front) == "o" and not solids[front * grid.width + x], "one swims before them at " .. x)
end

t.finish()
