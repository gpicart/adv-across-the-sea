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

for _, name in ipairs({ "rocks", "water" }) do
  local first = Spring[name](nil, 0)
  t.check(same(Spring[name](), first), name .. ": without a number it is the first picture")
  t.check(same(Spring[name](nil, Spring.FRAMES), first), name .. ": the last picture goes on in the first one")
  for frame = 0, Spring.FRAMES - 1 do
    t.check(not same(Spring[name](nil, frame), Spring[name](nil, frame + 1)), name .. ": it moves after " .. frame)
  end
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
  local picture, cells = place.thing.draw(nil, frame), {}
  local top = place.y + 1 - picture.height / CELL
  for at in pairs(picture.pixels) do
    local x, y = at % picture.width, math.floor(at / picture.width)
    cells[(top + math.floor(y / CELL)) * grid.width + place.x + math.floor(x / CELL)] = true
  end
  return cells
end

for frame = 0, Spring.FRAMES - 1 do
  local isWater = true
  for at in pairs(drawn(placed.springWater, frame)) do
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
