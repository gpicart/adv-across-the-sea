-- A game saved where something solid stands goes on in the nearest free place
-- (src/FreeGround.lua): here, in the houses and trees of both regions, as when
-- a map has changed since.  Whoever was well where they were stays there.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/free_ground.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal
local WAYS = { "down", "left", "right", "up" }
local FAR = 8 -- the most it takes: the cliff behind RUSTBORO CITY

local TOWNS = { "FR_PALLET_TOWN", "FR_CERULEAN_CITY", "EM_LITTLEROOT_TOWN", "EM_RUSTBORO_CITY" }
local FREE = { { "FR_PALLET_TOWN", 10, 10 }, { "FR_POKEMON_TOWER_4F", 13, 13 }, { "EM_LITTLEROOT_TOWN", 10, 12 },
  { "EM_ROUTE105", 20, 20 } }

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

-- Saved in each of these places, the game goes on there.
local function untouched()
  for _, place in ipairs(FREE) do
    Kit.go(place[1], place[2], place[3], "down")
    local where, swims = Kit.where(), M.Player.surfing
    Kit.saveAndContinue()
    equal(Kit.where(), where, "stays")
    equal(M.Player.surfing, swims, "on foot or in the water, as before")
  end
end

return Kit.run("free ground", { buried, untouched })
