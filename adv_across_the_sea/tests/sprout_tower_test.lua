-- SPROUT TOWER: its stairs are got to from one another with everybody in
-- their place, and its pillar moves a little, all of it, within its hole.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local t = Kit.new()
Kit.constants() -- finds the engine
local NativePack = require("src.import.gba.native_pack")
local BlockFiles, RoomBlocks = Kit.module("BlockFiles"), Kit.module("RoomBlocks")
local Pillar, floors = Kit.module("SproutPillar"), Kit.module("PlaceSproutTower")
local SIZE = 256

-- The first and the last pixel of a line of a picture.
local function edges(picture, y)
  local first, last
  for x = 0, picture.width - 1 do
    if picture.pixels[y * picture.width + x] then first, last = first or x, x end
  end
  return first, last
end

-- How far to the right it is in a picture, which is the same at every line.
local function away(draw, frame)
  local straight, picture, first = draw(0), draw(frame), nil
  for y = 0, straight.height - 1 do
    local from, wide = edges(straight, y)
    local left, right = edges(picture, y)
    if from then
      first = first or left - from
      if left - from ~= first or right - wide ~= first then return nil end
    end
  end
  return first
end

local hole = Pillar.hole()
for name, draw in pairs({ pillar = Pillar.pillar, top = Pillar.top }) do
  local quarter = Pillar.FRAMES / 4
  t.equal(away(draw, quarter), 2, name .. ": to the right, a little")
  t.equal(away(draw, 3 * quarter), -2, name .. ": and as much to the left")
  for frame = 1, Pillar.FRAMES do
    local now, before = away(draw, frame % Pillar.FRAMES), away(draw, frame - 1)
    t.check(now and before and math.abs(now - before) <= 1, name .. ": all of it, no jump in picture " .. frame)
    local first, last = edges(draw(frame), draw(0).height - 20)
    local left, right = edges(hole, hole.height - 20)
    t.check(first > left + 3 and last < right - 3, name .. ": within its hole in picture " .. frame)
  end
end

-- Kanto's tiles, all see-through.
local tiles = { MOVING = {}, sheet = function() return { layer = function() return {} end } end }

for _, place in ipairs(floors) do
  local blocks = RoomBlocks.new(place)
  local files = BlockFiles.of(blocks, tiles)
  local banks = assert(loadstring(files["anim_manifest.lua"]))().banks
  t.equal(#banks, 2, place.id .. ": it sways under the people and over them")
  for _, bank in ipairs(banks) do
    local isOver = bank.overFile ~= nil
    local mids, file = isOver and bank.overMids or bank.mids, files[bank.overFile or bank.file]
    t.equal(#file, #mids * bank.frames * SIZE, "each in each picture")
    local still = NativePack.decodeIdx(files[isOver and "mids_over.idx" or "mids.idx"])
    local same = #mids > 0
    for i, mid in ipairs(mids) do
      for at = 1, SIZE do same = same and still.pixels[mid * SIZE + at] == file:byte((i - 1) * SIZE + at) end
    end
    t.check(same, place.id .. ": and begins as it is painted")
  end
end

-- The way through, past the people.
for _, place in ipairs(floors) do
  local taken = {}
  for _, who in ipairs(place.people) do taken[who[2] .. "," .. who[3]] = true end
  local walk = Reach.floorOf(place, RoomBlocks)
  for i, door in ipairs(place.doors) do
    t.check(not taken[door[1] .. "," .. door[2]], ("%s: nobody on way %d"):format(place.id, i))
    local _, count = Reach.among(walk, taken, door[1], door[2])
    t.check(count > 8, ("%s: %d cells from way %d"):format(place.id, count, i))
  end
end

-- The second floor's stairs to the top, and the rest of its row behind them.
local second = floors[2]
local isReached = false
for i = 1, 3 do
  local seen = Reach.among(Reach.floorOf(second, RoomBlocks), {}, second.doors[i][1], second.doors[i][2])
  isReached = isReached or seen["8,15"] and seen["13,16"]
end
t.check(isReached, "one gets to the stairs to the top, and past them")

t.finish()
