-- A game saved in a street of ECRUTEAK CITY before its houses moved, and so
-- inside a building now, goes on in the street (src/FreeGround.lua).  Whoever
-- was well where they were stays there.
--
--   tools/driver.sh adv_across_the_sea/tests/drivers/free_ground.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, check, equal = Kit.M, Kit.check, Kit.equal
local CITY = "JO_ECRUTEAK_CITY"
local WAYS = { "down", "left", "right", "up" }

-- Streets of the city as it was, where there are buildings now.  The last one, in the
-- corner behind the gate, had no way out before either.
local BURIED = {
  { 31, 29 }, { 14, 30 }, { 15, 30 }, { 29, 30 }, { 30, 30 }, { 32, 30 }, { 33, 30 }, { 37, 30 },
  { 15, 35 }, { 31, 35 }, { 13, 36 }, { 14, 36 }, { 16, 36 }, { 17, 36 }, { 22, 36 }, { 23, 36 }, { 30, 36 },
  { 32, 36 }, { 38, 36 }, { 39, 36 }, { 51, 32 },
}

local function canWalk()
  for _, way in ipairs(WAYS) do
    if Kit.step(way) then return true end
  end
  return false
end

local function buried()
  for _, cell in ipairs(BURIED) do
    local name = cell[1] .. "," .. cell[2]
    Kit.go(CITY, cell[1], cell[2], "down")
    equal(Kit.where(), CITY .. " " .. name, "saved at " .. name)
    check(not canWalk(), "with no way out")
    Kit.saveAndContinue()
    local x, y = M.Player.cellX, M.Player.cellY
    print(("[free ground] %s goes on at %d,%d"):format(name, x, y))
    check(M.Map.current == CITY and math.abs(x - cell[1]) + math.abs(y - cell[2]) <= (cell[1] == 51 and 12 or 3), "not far from there")
    Kit.shot("free-ground-" .. cell[1] .. "-" .. cell[2])
    check(canWalk(), "and walks on from " .. name)
  end
end

-- Saved in each of these places, the game goes on there.
local function untouched()
  for _, place in ipairs({ { CITY, 15, 33 }, { CITY, 31, 38 }, { "JO_BURNED_TOWER_1F", 13, 9 }, { "JO_ROUTE_41", 20, 20 },
    { "JO_ECRUTEAK_TEA_HOUSE", 6, 6 }, { "EM_LITTLEROOT_TOWN", 10, 12 }, { "FR_PALLET_TOWN", 10, 10 } }) do
    Kit.go(place[1], place[2], place[3], "down")
    local where, swims = Kit.where(), M.Player.surfing
    Kit.saveAndContinue()
    equal(Kit.where(), where, "stays")
    equal(M.Player.surfing, swims, "on foot or in the water, as before")
    print("[free ground]", where, "surfing", tostring(swims))
  end
end

return Kit.run("free ground", { function()
  J.begin(CITY, 15, 33)
  buried()
  untouched()
end })
