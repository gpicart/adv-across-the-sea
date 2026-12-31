-- What is under Goldenrod City: that nobody stands inside of a thing, that all
-- its stairs can be left, that what closes a way stays in its cells, and that
-- the pole of the salon turns.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RoomBlocks, Furniture = Kit.module("RoomBlocks"), Kit.module("Furniture")
local Picture = Kit.module("Picture")

local STEPS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

for _, place in ipairs(Kit.module("PlaceGoldenrodUnderground")) do
  local blocks, isDoor = RoomBlocks.new(place), {}
  for _, door in ipairs(place.doors) do isDoor[door[1] .. "," .. door[2]] = true end
  local function isFree(x, y) return blocks:cell(x, y).coll == 0 and not isDoor[x .. "," .. y] end
  for _, person in ipairs(place.people) do
    local x, y = person[2], person[3]
    t.check(isFree(x, y) or isDoor[x .. "," .. y], place.id .. ": " .. (person.name or person[1]) .. " has a place")
  end
  for i, door in ipairs(place.doors) do
    local ways = 0
    for _, step in ipairs(STEPS) do
      if isFree(door[1] + step[1], door[2] + step[2]) then ways = ways + 1 end
    end
    t.check(ways > 0 or door[3] == "opening", place.id .. ": one leaves door " .. i)
  end
  for _, gate in ipairs(place.gates or {}) do
    local piece = Furniture.pieces[gate[2]]
    local picture = piece.draw()
    t.check(picture.width <= #piece.solid[1] * 16 and picture.height <= #piece.solid * 16,
      gate[2] .. " stays in its cells")
  end
end

-- A wall between two rooms, one over the other, is as high as any other: two
-- rows at least.
for name, plan in pairs(Kit.module("UndergroundPlans")) do
  for x = 1, #plan[1] do
    local last
    for y, row in ipairs(plan) do
      if row:sub(x, x):find("[^ #]") then
        t.check(y - (last or y - 1) ~= 2, ("%s: the wall at %d,%d has its height"):format(name, x - 1, y - 2))
        last = y
      end
    end
  end
end

local pole, shadow = Furniture.pieces.salonPole, Picture.color(Picture.SHADOW)
local seen, hasShadow = {}, false
for frame = 0, pole.frames - 1 do
  local key = {}
  local picture = pole.draw(frame)
  for at = 0, picture.width * picture.height - 1 do
    key[#key + 1] = picture.pixels[at] or "-"
    hasShadow = hasShadow or picture.pixels[at] == shadow
  end
  seen[table.concat(key, " ")] = true
end
t.check(not hasShadow, "what turns has no shadow")
local count = 0
for _ in pairs(seen) do count = count + 1 end
t.equal(count, pole.frames, "each picture of the pole is another")

t.finish()
