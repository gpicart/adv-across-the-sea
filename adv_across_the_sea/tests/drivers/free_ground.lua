-- A game saved where something solid stands goes on in the nearest free place
-- (src/FreeGround.lua): here, in the houses and trees of both regions, as when
-- a map has changed since.  Whoever was well where they were stays there.
-- In Johto, the streets of ECRUTEAK CITY as they were before its houses moved.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/free_ground.lua
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = require("mods.adv_across_the_sea.src.Johto").open and dofile(HERE .. "johto_kit.lua")
local Kit = J and J.Kit or dofile(HERE .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal
local WAYS = { "down", "left", "right", "up" }
local FAR = 8 -- the most it takes: the cliff behind RUSTBORO CITY

local TOWNS = { "FR_PALLET_TOWN", "FR_CERULEAN_CITY", "EM_LITTLEROOT_TOWN", "EM_RUSTBORO_CITY" }
local CITY = "JO_ECRUTEAK_CITY"
local FREE = { { "FR_PALLET_TOWN", 10, 10 }, { "FR_POKEMON_TOWER_4F", 13, 13 }, { "EM_LITTLEROOT_TOWN", 10, 12 },
  { "EM_ROUTE105", 20, 20 } }

-- Streets of the city as it was, where there are buildings now.  The last
-- one, in the corner behind the gate, had no way out before either.
local BURIED = {
  { 31, 29 }, { 14, 30 }, { 15, 30 }, { 29, 30 }, { 30, 30 }, { 32, 30 }, { 33, 30 }, { 37, 30 },
  { 15, 35 }, { 31, 35 }, { 13, 36 }, { 14, 36 }, { 16, 36 }, { 17, 36 }, { 22, 36 }, { 23, 36 }, { 30, 36 },
  { 32, 36 }, { 38, 36 }, { 39, 36 }, { 51, 32 },
}

local JOHTO_FREE = { { CITY, 15, 33 }, { CITY, 31, 38 }, { "JO_BURNED_TOWER_1F", 13, 9 }, { "JO_ROUTE_41", 20, 20 },
  { "JO_ECRUTEAK_TEA_HOUSE", 6, 6 } }

local function canWalk()
  for _, way in ipairs(WAYS) do
    if Kit.step(way) then return true end
  end
  return false
end

local function isSolid(x, y)
  local collision = M.Collision
  return collision.inBounds(x, y) and not collision.isWalkable(x, y) and not collision.isWater(x, y)
    and not collision.warpAt(x, y)
end

-- A cell of the open map with something solid on every side of it.
local function buriedCell()
  local layout = M.Collision._mapDef.midLayout
  for y = 4, layout.height - 5 do
    for x = 4, layout.width - 5 do
      if isSolid(x, y) and isSolid(x + 1, y) and isSolid(x - 1, y) and isSolid(x, y + 1) and isSolid(x, y - 1) then
        return x, y
      end
    end
  end
end

local function buried()
  for _, town in ipairs(TOWNS) do
    Kit.go(town, 10, 10, "down")
    local x, y = buriedCell()
    Kit.go(town, x, y, "down")
    check(not canWalk(), ("shut in at %s %d,%d"):format(town, x, y))
    Kit.saveAndContinue()
    local far = math.abs(M.Player.cellX - x) + math.abs(M.Player.cellY - y)
    print("[free ground]", town, x .. "," .. y, "goes on at", Kit.where())
    check(M.Map.current == town and far > 0 and far <= FAR, "goes on not far from there")
    Kit.shot("free-ground-" .. town)
    check(canWalk(), "and walks on")
  end
end

local function buriedInJohto()
  for _, cell in ipairs(BURIED) do
    local name = cell[1] .. "," .. cell[2]
    Kit.go(CITY, cell[1], cell[2], "down")
    equal(Kit.where(), CITY .. " " .. name, "saved at " .. name)
    check(not canWalk(), "with no way out")
    Kit.saveAndContinue()
    local x, y = M.Player.cellX, M.Player.cellY
    print(("[free ground] %s goes on at %d,%d"):format(name, x, y))
    local far = math.abs(x - cell[1]) + math.abs(y - cell[2])
    check(M.Map.current == CITY and far <= (cell[1] == 51 and 12 or 3), "not far from there")
    Kit.shot("free-ground-" .. cell[1] .. "-" .. cell[2])
    check(canWalk(), "and walks on from " .. name)
  end
end

-- Saved in each of these places, the game goes on there.
local function untouched(places)
  for _, place in ipairs(places) do
    Kit.go(place[1], place[2], place[3], "down")
    local where, swims = Kit.where(), M.Player.surfing
    Kit.saveAndContinue()
    equal(Kit.where(), where, "stays")
    equal(M.Player.surfing, swims, "on foot or in the water, as before")
  end
end

return Kit.run("free ground", { buried, function() untouched(FREE) end, Kit.inJohto(function()
  J.begin(CITY, 15, 33)
  buriedInJohto()
  untouched(JOHTO_FREE)
end) })
