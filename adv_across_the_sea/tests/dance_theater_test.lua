-- The DANCE THEATER of Ecruteak (src/PlaceDanceTheater.lua): the stage is
-- walked onto by its steps alone, and no KIMONO GIRL dresses as another.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local People, RoomBlocks = Kit.module("JohtoPeople"), Kit.module("RoomBlocks")
local Theater = Kit.module("PlaceDanceTheater")

local blocks = RoomBlocks.new(Theater)
local function open(x, y) return blocks:cell(x, y).coll == 0 end
local ways = {}
for x = 2, 14 do
  t.check(not open(x, 2), "the wall behind the stage is shut at " .. x)
  if open(x, 7) then ways[#ways + 1] = x end
end
t.check(table.concat(ways, " ") == "7 8 9", "the steps are the way up: " .. table.concat(ways, " "))

local worn = {}
for _, person in ipairs(Theater.people) do
  t.check(open(person[2], person[3]), person.name .. " stands on the floor")
  if person.trainer then
    local cloth = table.concat(assert(People[person[1]], person[1]).colors.h, ",")
    t.check(not worn[cloth], person.name .. " has a kimono of her own")
    worn[cloth] = true
  end
end

t.finish()
