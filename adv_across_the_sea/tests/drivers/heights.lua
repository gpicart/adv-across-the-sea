-- The high floors of Johto's caves by the buttons: up and down each of their
-- stairs, and that there is no other way down.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/heights.lua
--
-- SHOT_DIR gets a picture of each stairs.  PART=<text> takes only the maps with
-- it in their names.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local U, M = Kit.U, Kit.M
local HIGH = { u = true, U = true }
local ONLY = os.getenv("PART") or ""

local Johto = require("mods.adv_across_the_sea.src.Johto")

-- With everyone beaten, so that nobody stops the player.
local function setUp()
  J.begin("JO_ROUTE_42", 18, 10)
  for number = 1, #Johto.story.fights do Kit.setFlag(M.Flags.trainerFlagId(Johto.trainers + number)) end
end

local function letters(place)
  local rows = {}
  for row in place.grid:gmatch("%S+") do rows[#rows + 1] = row end
  return function(x, y) return (rows[y + 1] or ""):sub(x + 1, x + 1) end, #rows[1], #rows
end

local function climbTo(row)
  local way = row < M.Player.cellY and "up" or "down"
  for _ = 1, 4 do
    if (way == "up") == (M.Player.cellY > row) and M.Player.cellY ~= row then Kit.step(way) end
  end
end

-- With ice at their foot one does not stop there.
local function climb(id, at, x, y)
  local name = ("%s %d,%d"):format(id, x, y)
  Kit.go(id, x, y + 1, "up")
  climbTo(y - 1)
  Kit.check(M.Map.current == id and M.Player.cellY < y, name .. ": up")
  Kit.shot(("%s-%d-%d"):format(id, x, y))
  if at(x, y + 1) == "I" then return end
  climbTo(y + 1)
  Kit.check(M.Map.current == id and M.Player.cellY > y, name .. ": down")
end

-- From the upper side of a high floor, where there is no rock to see.
local function edge(id, x, y)
  Kit.go(id, x, y, "up")
  Kit.step("up")
  Kit.equal(Kit.where(), ("%s %d,%d"):format(id, x, y), "nobody jumps down")
  U.wait(4)
end

local function floors(place)
  local at, width, height = letters(place)
  local edges = 0
  for y = 1, height - 2 do
    for x = 0, width - 1 do
      if at(x, y) == "n" then climb(place.id, at, x, y) end
      if edges < 2 and HIGH[at(x, y)] and at(x, y - 1):find("[cuO]") and at(x, y - 1) ~= at(x, y) then
        edges = edges + 1
        edge(place.id, x, y)
      end
    end
  end
end

local function all()
  for _, place in ipairs(Johto.places) do
    if place.grid and place.grid:find("n", 1, true) and place.mapType == 4 and place.id:find(ONLY, 1, true) then
      floors(place)
    end
  end
end

return Kit.run("heights", { setUp, all })
