-- The ladders that go up in Johto's caves by the buttons: each one from every
-- cell beside its foot that is walked, and off it at the other end.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/ladders.lua
--
-- SHOT_DIR gets a picture of each from beside it.  PART=<text> takes only the
-- maps with it in their names.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = dofile(HERE .. "johto_kit.lua")
local Ladders = dofile(HERE .. "../ladders.lua")
local Kit = J.Kit
local U, M = Kit.U, Kit.M
local Johto = require("mods.adv_across_the_sea.src.Johto")
local ONLY = os.getenv("PART") or ""
local SETTLE, LIMIT = 20, 600 -- frames

local places = {}
for _, place in ipairs(Johto.places) do places[place.id] = place end

-- With everyone beaten and gone, so that nobody stands in the way.
local function setUp()
  J.begin("JO_ROUTE_42", 18, 10)
  for number = 1, #Johto.story.fights do Kit.setFlag(M.Flags.trainerFlagId(Johto.trainers + number)) end
  for _, name in ipairs({ "BEASTS_GONE", "KURT_IN_WELL", "ROCKETS_GONE" }) do Kit.setFlag(J.flagId(name)) end
  J.setVar("EUSINE_MET", 1)
end

-- Whoever comes out by a door takes a step from it.
local function hasCome(door)
  local to = places[door.to].doors[door.at]
  if M.Map.current ~= door.to or M.Warp._busy then return false end
  return to[3] ~= "ladder" or M.Player.cellX == to[1] and M.Player.cellY == to[2]
end

-- One is on the ladder at the other end, and walks off it.
local function leave(name)
  local x, y = M.Player.cellX, M.Player.cellY
  for _, way in ipairs({ "down", "left", "right", "up" }) do
    if Kit.step(way) then break end
  end
  Kit.check(M.Player.cellX ~= x or M.Player.cellY ~= y, name .. ": and off it")
end

local function take(place, x, y, door, way)
  local from = Ladders.SIDES[way]
  if not M.Collision.isWalkable(x + from[1], y + from[2]) then return 0 end
  local name = ("%s %d,%d %s"):format(place.id, x, y, way)
  Kit.go(place.id, x + from[1], y + from[2], way)
  U.wait(SETTLE)
  if way ~= "up" then Kit.shot((name:gsub("[ ,]", "-"))) end
  Kit.step(way)
  Kit.check(Kit.waitFor(function() return hasCome(door) end, LIMIT), name .. ": to " .. Kit.where())
  U.wait(SETTLE)
  leave(name)
  return 1
end

local function ladders()
  for _, place in ipairs(Johto.places) do
    if place.id:find(ONLY, 1, true) then
      Ladders.each(place, function(x, y, door)
        local taken = 0
        for _, way in ipairs({ "up", "right", "left", "down" }) do
          Kit.go(place.id, x, y + 1, "down")
          taken = taken + take(place, x, y, door, way)
        end
        Kit.check(taken > 0, ("%s %d,%d: %d sides"):format(place.id, x, y, taken))
      end)
    end
  end
end

return Kit.run("ladders", { setUp, ladders })
