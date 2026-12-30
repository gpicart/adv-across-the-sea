-- The house for sale in Celadon City, by the buttons: locked, without the
-- money, bought, slept in, its PC, saved in, and the way behind the houses.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home.lua
--
-- SHOT_DIR gets pictures of all of it.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local CITY, HOME, DOOR, PRICE = CeladonHouse.MAP, CeladonHouse.INSIDE, CeladonHouse.DOOR, CeladonHouse.PRICE
local SOLD = Homes.flags + Homes.story.flags[CeladonHouse.SOLD]
local PRESENT = Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT -- home_decor.lua plays the first visit
local Stack = require("src.ui.game3.stack")
local MONEY, STILL = 23000, 30

-- Walks that way as far as a cell, one at a time.
local function walk(dir, x, y)
  for _ = 1, 30 do
    if M.Player.cellX == x and M.Player.cellY == y then return end
    Kit.tap(dir, 20)
  end
end

local function said(text, what) Kit.check(Kit.wasSaid(text), what) end

local function visited() M.Flags.setVar(M.Space.store, nil, PRESENT, 1) end

local function talk(x, y, facing, button)
  Kit.go(CITY, x, y, facing)
  Kit.tap("a", 40)
  Kit.finish(button)
end

local function locked()
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "up")
  U.wait(STILL)
  Kit.shot("home-city")
  Kit.step("up")
  Kit.equal(Kit.where(), CITY .. " 53,12", "the door does not open")
  Kit.tap("a", 40)
  Kit.finish()
  said("It's locked", "the note on the door")
end

local function noMoney()
  Kit.session().money = PRICE - 1
  talk(54, 13, "up", "b")
  said("run away", "no")
  talk(54, 13, "up", "a")
  said("don't have that much", "without the money")
  Kit.equal(Kit.session().money, PRICE - 1, "nothing is paid")
  Kit.check(not Kit.flag(SOLD), "nor sold")
end

local function buys()
  Kit.session().money = MONEY
  Kit.go(CITY, 53, 12, "right")
  Kit.tap("a", 150)
  Kit.shot("home-offer")
  Kit.press("a", function() return M.Boxes.isOpen() end)
  U.wait(STILL)
  Kit.shot("home-ask")
  Kit.press("a", function() return Kit.wasSaid("They'll") end)
  Kit.press("a", function() return not M.Message.isOpen() end)
  U.wait(100)
  Kit.shot("home-leaves")
  Kit.finish("a")
  Kit.equal(Kit.session().money, MONEY - PRICE, "what it costs")
  Kit.check(Kit.flag(SOLD), "it is the player's")
  Kit.equal(Kit.where(), CITY .. " 53,12", "who has not been moved")
  Kit.shot("home-sold")
end

local function enters()
  visited()
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "up")
  Kit.tap("a", 40)
  Kit.finish()
  said("'s house", "the door says whose it is")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == HOME and not Kit.busy() end)
  U.wait(60)
  Kit.equal(Kit.where(), HOME .. " 6,9", "inside")
  Kit.shot("home-inside")
end

local function sleeps()
  visited()
  for i = 0, 5 do
    M.Party.giveMon(Kit.session(), 25 + i, 30)
    local last = Kit.session().party[#Kit.session().party]
    last.hp, last.pokeball = 1, i + 1
  end
  local mon = Kit.session().party[1]
  Kit.go(HOME, 2, 2, "left")
  Kit.tap("a", 120)
  Kit.shot("home-bed")
  local isHealing = function() return Stack.has("bed_heal") end
  Kit.check(Kit.press("a", isHealing, 60), "the team's Balls are on the dark screen")
  for i, frames in ipairs({ 60, 60, 60, 80 }) do
    U.wait(frames)
    Kit.shot("home-rest-" .. i)
  end
  Kit.check(isHealing() and mon.hp == 1, "not healed until the song is over")
  Kit.check(Kit.waitFor(function() return not isHealing() end, 900), "and then the light comes back")
  Kit.finish("a")
  Kit.shot("home-rested")
  said("full of energy", "the bed")
  Kit.check(mon.hp > 1, "heals the team")
end

local function usesPc()
  visited()
  Kit.go(HOME, 8, 3, "up")
  Kit.tap("a", 60)
  Kit.press("a", function() return not M.Message.isOpen() or M.Boxes.isOpen() end, 6)
  U.wait(90)
  Kit.shot("home-pc")
  Kit.check(Kit.wasSaid("booted up"), "the PC")
  Kit.finish()
  U.wait(STILL)
  Kit.shot("home-pc-off")
end

local function goesOn()
  visited()
  Kit.go(HOME, 6, 5, "down")
  Kit.saveAndContinue()
  Kit.equal(Kit.where(), HOME .. " 6,5", "the game goes on inside")
  Kit.shot("home-continued")
  Kit.waitFor(function()
    U.hold(Kit.game, "down", 1)
    return M.Map.current == CITY
  end)
  Kit.waitFor(function() return M.Map.current == CITY and not Kit.busy() end)
  U.wait(60)
  Kit.equal(Kit.where(), CITY .. " 53,12", "out to the street")
  Kit.shot("home-out")
end

-- Behind the house, from the path of the north to the one beside the CENTER.
local function behind()
  Kit.go(CITY, 54, 3, "down")
  walk("down", 54, 6)
  walk("left", 51, 6)
  Kit.equal(Kit.where(), CITY .. " 51,6", "one passes behind it")
  Kit.go(CITY, 53, 6, "down")
  Kit.step("down")
  Kit.step("down")
  Kit.equal(Kit.where(), CITY .. " 53,7", "as far as its roof")
  Kit.shot("home-behind")
  Kit.go(CITY, 51, 8, "down")
  walk("down", 51, 12)
  Kit.equal(Kit.where(), CITY .. " 51,12", "and down the alley")
end

-- Those that go together, for as many copies as there are.
local PARTS = { { locked, noMoney }, { buys, enters }, { sleeps, usesPc }, { goesOn, behind } }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, group in ipairs(PARTS) do
  if i % of == tonumber(first) then
    for _, part in ipairs(group) do parts[#parts + 1] = part end
  end
end
return Kit.run("home", parts)
