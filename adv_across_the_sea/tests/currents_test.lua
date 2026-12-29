-- The currents of a sea: each cell's water runs to the next one until the
-- whirlpool, where two meet both come in, and their banks go on from a cell to
-- the next without a cut.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Currents, CurrentWays = Kit.module("Currents"), Kit.module("CurrentWays")
local MapGrid, Picture = Kit.module("MapGrid"), Kit.module("Picture")
local place = Kit.module("PlaceRoute41")
local CELL, SIZE = 16, 256
local MOST_STEPS = 500 -- longer than any of them

local grid = MapGrid.new(place)
local sea, deep = {}, Picture.color({ 74, 123, 222 })
for at = 0, SIZE - 1 do sea[at] = deep end

local pools = {}
for _, who in ipairs(place.people) do
  if who[1] == "whirlpool" then pools[who[3] * grid.width + who[2]] = true end
end

local function cells(each)
  for y = 0, grid.height - 1 do
    for x = 0, grid.width - 1 do
      if grid:letter(x, y) == "%" then each(x, y, CurrentWays.split(CurrentWays.at(grid, x, y))) end
    end
  end
end

local function wayOf(x, y) return CurrentWays.split(CurrentWays.at(grid, x, y)) end

local function reaches(x, y)
  for _ = 1, MOST_STEPS do
    if pools[y * grid.width + x] then return true end
    if grid:letter(x, y) ~= "%" then return false end
    local exit = wayOf(x, y).exit
    x, y = x + exit[1], y + exit[2]
  end
  return false
end

-- If a cell says that water comes in from another one.
local function takes(way, dx, dy)
  if way.isSource then return false end
  for _, entry in ipairs(way.entries) do
    if entry[1] == dx and entry[2] == dy then return true end
  end
  return false
end

local many, meetings = 0, 0
cells(function(x, y, way)
  local at = ("the current at %d,%d"):format(x, y)
  many = many + 1
  if #way.entries > 1 then meetings = meetings + 1 end
  t.check(reaches(x, y), at .. " runs to a whirlpool")
  local nextX, nextY = x + way.exit[1], y + way.exit[2]
  if not pools[nextY * grid.width + nextX] then
    t.check(takes(wayOf(nextX, nextY), -way.exit[1], -way.exit[2]), at .. " is taken by the next one")
  end
end)
t.check(many > 300, "all of Route 41's are looked at")
t.check(meetings >= 5, "beside the whirlpools two streams meet")

-- How many pixels of a side of a block have the current on them.
local function wide(colors, side)
  local count = 0
  for i = 0, CELL - 1 do
    local x = side[1] == 0 and i or side[1] > 0 and CELL - 1 or 0
    local y = side[2] == 0 and i or side[2] > 0 and CELL - 1 or 0
    if colors[y * CELL + x] ~= deep then count = count + 1 end
  end
  return count
end

local blocks = {}
local function blockOf(x, y)
  local number = CurrentWays.at(grid, x, y)
  blocks[number] = blocks[number] or Currents.over(sea, 0, number)
  return blocks[number]
end

local SIDES = { { 1, 0 }, { 0, 1 } }
cells(function(x, y, way)
  for _, side in ipairs(SIDES) do
    local otherX, otherY = x + side[1], y + side[2]
    if grid:letter(otherX, otherY) == "%" then
      local other = wayOf(otherX, otherY)
      local isOne = takes(way, side[1], side[2]) or takes(other, -side[1], -side[2])
      local apart = math.abs(wide(blockOf(x, y), side) - wide(blockOf(otherX, otherY), { -side[1], -side[2] }))
      if isOne then t.check(apart <= 3, ("no cut between %d,%d and the next"):format(x, y)) end
    end
  end
end)

for number in pairs(blocks) do
  local seen = {}
  for frame = 0, Currents.FRAMES - 1 do
    local out = Currents.over(sea, frame, number)
    local one = table.concat(out, ",", 0, SIZE - 1)
    if frame < Currents.FRAMES / 2 then t.check(not seen[one], "a current moves in frame " .. frame) end
    seen[one] = true
  end
  local again = table.concat(Currents.over(sea, Currents.FRAMES, number), ",", 0, SIZE - 1)
  t.equal(again, table.concat(blocks[number], ",", 0, SIZE - 1), "and ends where it began")
end

t.finish()
