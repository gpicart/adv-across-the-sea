-- The hall of the shrine in the DRAGON'S DEN: as clear and with as few colours
-- as the halls of the real games, the same on both sides, and with room for
-- whoever stands or walks in it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Picture, RoomBlocks = Kit.module("Picture"), Kit.module("RoomBlocks")
local Things = Kit.module("ShrineThings").add({})
local COLORS, DARK = 44, 60 -- the most there may be, and what no real room goes under
local PIECES = { "shrineHall", "silverDragon", "shrineLamp", "shrineCornerLeft", "shrineCornerRight", "shrineMat" }

local shrine
for _, place in ipairs(Kit.module("PlaceDragonsDen")) do
  if place.id == "JO_DRAGON_SHRINE" then shrine = place end
end

local seen, count = {}, 0
for _, name in ipairs(PIECES) do
  for _, color in pairs(Things[name].draw(0).pixels) do
    if not seen[color] then seen[color], count = true, count + 1 end
  end
end
t.check(count <= COLORS, "few colours: " .. count)
for color in pairs(seen) do
  local r, g, b = Picture.rgb(color)
  t.check(0.299 * r + 0.587 * g + 0.114 * b >= DARK, ("%d,%d,%d is not too dark"):format(r, g, b))
end

local room = RoomBlocks.new(shrine)
local function isFree(x, y) return room:cell(x, y).coll == 0 end
for y = 0, shrine.room.height - 1 do
  for x = 0, 4 do t.equal(isFree(x, y), isFree(10 - x, y), "both sides alike at " .. x .. "," .. y) end
end
for _, person in ipairs(shrine.people) do
  t.check(isFree(person[2], person[3]), person.name or person[1])
end
for y = 3, 10 do t.check(isFree(5, y), "the way to the MASTER, " .. y) end
t.check(not isFree(3, 7) and not isFree(7, 7), "nobody walks over the lamps")
t.check(not Things.shrineLamp.flat, "who is behind a lamp is seen behind it")
t.finish()
