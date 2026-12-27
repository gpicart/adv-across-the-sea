-- SPROUT TOWER: its stairs are got to from one another with everybody in
-- their place, and its pillar sways over the people without moving its foot.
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

local function leans(draw, y, frame)
  local straight, wide = edges(draw(0), y)
  local first, last = edges(draw(frame), y)
  t.equal(last - first, wide - straight, "it is as thick as when it stands straight")
  return first - straight
end

for name, draw in pairs({ pillar = Pillar.pillar, top = Pillar.top }) do
  local quarter = Pillar.FRAMES / 4
  local right, left = leans(draw, 8, quarter), leans(draw, 8, 3 * quarter)
  t.check(right >= 3 and left == -right, ("%s: %d pixels to each side"):format(name, right))
  t.equal(leans(draw, draw(0).height - 8, quarter), 0, name .. ": its stone stays")
  for frame = 1, Pillar.FRAMES do
    local step = leans(draw, 8, frame % Pillar.FRAMES) - leans(draw, 8, frame - 1)
    t.check(math.abs(step) <= 3, name .. ": no jump in picture " .. frame)
  end
end

-- Kanto's tiles, all see-through.
local tiles = { MOVING = {}, sheet = function() return { layer = function() return {} end } end }

for _, place in ipairs(floors) do
  local blocks = RoomBlocks.new(place)
  local files = BlockFiles.of(blocks, tiles)
  local bank = assert(loadstring(files["anim_manifest.lua"]))().banks[1]
  t.equal(#bank.mids .. " " .. bank.frames, "0 " .. Pillar.FRAMES, place.id .. ": only what is over the people sways")
  t.equal(#files["anim_sway.idx"], #bank.overMids * bank.frames * SIZE, "each in each picture")
  local over = NativePack.decodeIdx(files["mids_over.idx"])
  local first, same = files["anim_sway.idx"]:sub(1, #bank.overMids * SIZE), true
  for i, mid in ipairs(bank.overMids) do
    for at = 1, SIZE do same = same and over.pixels[mid * SIZE + at] == first:byte((i - 1) * SIZE + at) end
  end
  t.check(same, place.id .. ": and begins as it is painted")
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
