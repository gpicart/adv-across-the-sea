-- Celadon's Game Corner and what is hidden on Kanto's floors, inside
-- Emerald: coins under the machines, a machine that pays, coins that are
-- bought and spent, an item dug up from under the player's feet, and the
-- items that come back after 1500 steps.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/corner.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal

local CORNER, PRIZES = "FR_CELADON_CITY_GAME_CORNER", "FR_CELADON_CITY_GAME_CORNER_PRIZE_ROOM"
local GOT_COIN_CASE = 0x102 -- Hoenn's: there is one for both
local COIN_CASE, ITEMFINDER, MACHO_BRACE = 260, 261, 181
local STEPS, HOENN_STARTER = 0x24023, 0x4023

local function coins() return M.Bag.Coins.get(Kit.session()) end

local function hiddenAt(map, x, y)
  for _, row in ipairs(M.Space.bundle.events[map].bgEvents) do
    if row.x == x and row.y == y and row.type == "hidden_item" then return row end
  end
end

-- Ten coins at 3,8, from the cell below.
local function hiddenCoins()
  local spot = hiddenAt(CORNER, 3, 8)
  Kit.go(CORNER, 3, 9, "up")
  Kit.tap("a", 60)
  check(Kit.wasSaid("10 COINS"), "coins are found: " .. table.concat(Kit.said, " "))
  check(not Kit.flag(spot.flag) and coins() == 0, "with nothing to put them in, they stay there")
  Kit.finish()
  M.Bag.add(Kit.session().bag, COIN_CASE, 1)
  Kit.setFlag(GOT_COIN_CASE)
  Kit.said = {}
  Kit.tap("a", 60)
  Kit.shot("corner-1-coins")
  Kit.finish()
  equal(coins(), 10, "with the COIN CASE they are kept")
  check(Kit.wasSaid("COIN CASE") and Kit.flag(spot.flag), "once: " .. table.concat(Kit.said, " "))
end

local function buying()
  Kit.session().money = 30000
  local clerk = Kit.game.data.maps[CORNER].objects[2]
  Kit.go(CORNER, clerk.x, clerk.y + 2, "up")
  U.wait(60)
  Kit.press("a", function() return coins() > 10 end)
  Kit.finish()
  equal(coins(), 60, "the clerk sells 50 coins")
  equal(Kit.session().money, 29000, "for 1000")
end

-- Emerald's machine: 5 waits for a coin, 12 for a reel to be stopped.
local BETTING, SPINNING = 5, 12

local function machine() return require("src.ui.game3.rse.slot_machine").active() end

local function spin(core)
  Kit.tap("down", 15)
  Kit.tap("a", 10)
  for _ = 1, 3 do
    Kit.waitFor(function() return core.state == SPINNING end, 600)
    Kit.tap("a", 20)
  end
  Kit.waitFor(function() return core.state == BETTING end, 1500)
end

local function slots()
  Kit.go(CORNER, 1, 7, "left")
  M.Bag.Coins.set(Kit.session(), 100)
  Kit.press("a", machine)
  local core = machine().core
  Kit.waitFor(function() return core.state == BETTING end, 900)
  Kit.shot("corner-2-slots")
  for _ = 1, 4 do spin(core) end
  Kit.shot("corner-3-slots")
  local left = core.coins
  check(left ~= 100, "a slot machine plays: 100 coins are " .. left)
  Kit.tap("b", 60)
  Kit.press("a", function() return not machine() end)
  check(Kit.finish(), "and lets the player go")
  equal(coins(), left, "with what is left")
end

local function prize()
  M.Bag.Coins.set(Kit.session(), 9000)
  local clerk = Kit.game.data.maps[PRIZES].objects[3]
  Kit.go(PRIZES, clerk.x, clerk.y + 2, "up")
  local mons = #Kit.session().party
  Kit.tap("a", 60)
  Kit.press("a", function() return coins() < 9000 end)
  Kit.finish()
  equal(#Kit.session().party, mons + 1, "a prize is a Pokemon, for " .. 9000 - coins() .. " coins")
end

-- Giovanni left it where he stood.
local function underfoot()
  local spot = hiddenAt("FR_VIRIDIAN_CITY_GYM", 2, 2)
  Kit.go("FR_VIRIDIAN_CITY_GYM", 2, 2, "down")
  M.Bag.add(Kit.session().bag, ITEMFINDER, 1)
  U.wait(60)
  M.Field.useItemfinder(Kit.session(), true)
  Kit.waitFor(function() return Kit.flag(spot.flag) end, 900)
  U.wait(60)
  Kit.shot("corner-4-underfoot")
  Kit.finish("a")
  equal(M.Bag.get(Kit.session().bag, MACHO_BRACE), 1, "the ITEMFINDER digs up the MACHO BRACE under the player")
  check(Kit.wasSaid("dug up") or Kit.wasSaid("MACHO BRACE"), table.concat(Kit.said, " "))
end

local function renewable()
  local beach = "SEVII_ONE_ISLAND_TREASURE_BEACH"
  local vars = M.Space.store.vars
  local before = vars[HOENN_STARTER]
  Kit.go("FR_PALLET_TOWN", 6, 8)
  local steps, walked = tonumber(vars[STEPS]) or 0, 0
  for _, dir in ipairs({ "left", "right", "left", "right" }) do
    local x = M.Player.cellX
    Kit.step(dir)
    walked = walked + math.abs(M.Player.cellX - x)
  end
  equal(M.Space.store.vars[STEPS], steps + walked, "steps are counted for what grows back")
  local hidden = {}
  for _, row in ipairs(M.Space.bundle.events[beach].bgEvents) do
    if row.type == "hidden_item" then hidden[#hidden + 1] = row end
  end
  for _, row in ipairs(hidden) do Kit.setFlag(row.flag) end
  local back = 0
  for _ = 1, 8 do
    M.Space.store.vars[STEPS] = 1500
    Kit.go(beach, 10, 20)
    for _, row in ipairs(hidden) do if not Kit.flag(row.flag) then back = back + 1 end end
    Kit.go("FR_PALLET_TOWN", 6, 8)
  end
  check(back > 0, ("after 1500 of them the beach has items again: %d in 8 visits"):format(back))
  equal(M.Space.store.vars[HOENN_STARTER], before, "and Hoenn's starter is still the one")
end

return Kit.run("corner", {
  function() M.Party.giveMon(Kit.session(), 25, 40) end,
  hiddenCoins, buying, slots, prize, underfoot, renewable,
})
