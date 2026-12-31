-- Johto's stairs between floors by the buttons: one stands before each,
-- goes in, comes out before those of the other floor and walks away; and one
-- gets to them walking from the cells around.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/stairs.lua
--
-- SHOT_DIR gets a picture of each, before going in and after coming out.
-- MAPS=<words> plays only the places whose names have one of them, and
-- SHARD=<n>/<m> one of m parts, from 0.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local U, M = Kit.U, Kit.M
local Johto = require("mods.adv_across_the_sea.src.Johto")

local STILL, OVER = 40, 99 -- frames; and a moment no scene waits for
local ENTERED = { stairsUp = "right", stairsRight = "right", stairsLeft = "left", stairsDown = "left" }
local BACK = { left = "right", right = "left" }
local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }

local places = {}
for _, place in ipairs(Johto.places) do places[place.id] = place end

local function isChosen(id)
  local words = os.getenv("MAPS")
  if not words then return true end
  for word in words:gmatch("%S+") do if id:find(word, 1, true) then return true end end
  return false
end

local function allStairs()
  local out, part, parts = {}, (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
  local count = 0
  for _, place in ipairs(Johto.places) do
    for i, door in ipairs(place.doors or {}) do
      if ENTERED[door[3]] and isChosen(place.id) then
        count = count + 1
        if count % tonumber(parts) == tonumber(part) then
          out[#out + 1] = { place = place, door = door, name = ("%s-%d"):format(place.id:sub(4), i) }
        end
      end
    end
  end
  return out
end

-- Nobody who waits, watches or hides the way.
local function emptyRooms()
  J.begin("JO_VIOLET_CITY", 24, 27)
  require("src.core.game3.trainer_sight").check = function() return false end
  Kit.setFlag(J.flagId("RAINBOW_WING_GIVEN"))
  for _, place in ipairs(Johto.places) do
    if place.room then
      for _, who in ipairs(place.people or {}) do
        if who.hidden and not who.found then pcall(function() Kit.setFlag(J.flagId(who.hidden)) end) end
      end
      for _, scene in ipairs(place.scenes or {}) do
        if scene.var then pcall(J.setVar, scene.var, OVER) end
      end
    end
  end
end

local function isAt(id, x, y) return Kit.where() == ("%s %d,%d"):format(id, x, y) end

-- Out on the other floor, before its stairs, and away from them.
local function arrives(row, how)
  local door = row.door
  local far = places[door.to].doors[door.at]
  Kit.waitFor(function() return M.Map.current == door.to and not M.Warp._busy end, 400)
  U.wait(STILL)
  local off = math.abs(M.Player.cellX - far[1]) + math.abs(M.Player.cellY - far[2])
  Kit.check(M.Map.current == door.to and off <= 1, ("%s %s: out at %s"):format(row.name, how, Kit.where()))
  if how == "from its cell" then Kit.shot(row.name .. "-out") end
  local from = Kit.where()
  for _, way in ipairs({ BACK[ENTERED[far[3]]] or "up", "down", "up" }) do
    if Kit.where() == from then
      Kit.step(way)
      U.wait(10)
    end
  end
  Kit.check(Kit.where() ~= from and M.Map.current == door.to, row.name .. " " .. how .. ": and away")
end

-- Whether one can begin on the cell before the door's, seen from `way`.
local function startsBefore(row, way)
  local x, y = row.door[1] - STEP[way][1], row.door[2] - STEP[way][2]
  if not pcall(Kit.go, row.place.id, x, y, way) then return false end
  U.wait(STILL)
  return isAt(row.place.id, x, y) and M.Collision.isWalkable(x, y)
end

local function plays(row)
  local id, door = row.place.id, row.door
  local side = ENTERED[door[3]]
  Kit.go(id, door[1], door[2], "down")
  U.wait(STILL)
  Kit.check(isAt(id, door[1], door[2]), row.name .. ": one stands before them")
  Kit.shot(row.name)
  Kit.step(side)
  arrives(row, "from its cell")
  local ways = 0
  if startsBefore(row, side) then
    Kit.step(side)
    if M.Map.current == id and not M.Warp._busy then Kit.step(side) end
    arrives(row, "walking in")
    ways = 1
  end
  for _, way in ipairs({ "down", "up" }) do
    if startsBefore(row, way) then
      Kit.step(way)
      if M.Map.current == id and M.Player.cellX == door[1] then ways = ways + 1 end
    end
  end
  Kit.check(ways > 0, row.name .. ": one gets there walking")
end

return Kit.run("stairs", { emptyRooms, function()
  for _, row in ipairs(allStairs()) do plays(row) end
end })
