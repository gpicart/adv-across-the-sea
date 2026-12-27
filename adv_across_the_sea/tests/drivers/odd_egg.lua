-- The ODD EGG of ROUTE 34: its man gives it once, first with the usual colours
-- and then, asked again, with the others, and that one hatches in the game.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/odd_egg.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local ROAD, DIZZY_PUNCH, PICHU, SMOOCHUM = "JO_ROUTE_34", 146, 172, 238
local GIVEN = "ODD_EGG_GIVEN"
local Pokemon

-- What the special of the ODD EGG draws from now on, instead of a chance.
local function draw(share)
  for index = 1, 10 do
    local name, value = debug.getupvalue(M.Party.giveEggToPlayer, index)
    if name == "self" then value.roll = function() return share end return end
  end
  error("the ODD EGG's special was not found")
end

local function newest()
  local party = Kit.session().party
  return party[#party], #party
end

local function talk(shot)
  Kit.go(ROAD, 23, 17, "up")
  local _, before = newest()
  U.wait(200)
  Kit.tap("a", 150)
  if shot then Kit.shot(shot) end
  local got = Kit.press("a", function() return select(2, newest()) > before end, 200)
  U.wait(150)
  if shot then Kit.shot(shot .. "-got") end
  Kit.finish()
  return got
end

local function knows(egg, move)
  for slot = 1, 4 do
    if Pokemon.moveIdAt(egg, slot) == move then return true end
  end
  return false
end

local function given()
  Pokemon = require("src.core.game3.pokemon")
  draw(0)
  check(talk("odd-egg"), "ROUTE 34's man gives an EGG")
  local egg = newest()
  check(egg.isEgg and egg.species == PICHU, "PICHU is in it")
  check(knows(egg, DIZZY_PUNCH), "with DIZZY PUNCH")
  check(not Pokemon.isShiny(egg), "in its usual colours")
  check(J.flag(GIVEN), "and he remembers")
  check(not talk("odd-after"), "he gives no other")
end

local function hatches()
  local story = require("mods.adv_across_the_sea.src.Johto")
  Kit.setFlag(story.flags + story.story.flags[GIVEN], false)
  draw(0.62)
  if not check(talk(), "another one") then return end
  local egg, slot = newest()
  equal(egg.species, SMOOCHUM, "SMOOCHUM is in it")
  local isDone = false
  require("src.ui.game3.egg_hatch").start(egg, { session = Kit.session(), slot = slot,
    onDone = function() isDone = true end })
  Kit.waitFor(function() return Kit.wasSaid("hatched") end, 1500)
  U.wait(30)
  Kit.shot("odd-hatched")
  Kit.press("b", function() return isDone end, 100)
  check(isDone and not egg.isEgg, "it hatches")
  check(Pokemon.isShiny(egg), "in the other colours")
  check(knows(egg, DIZZY_PUNCH), "and it still knows DIZZY PUNCH")
end

return Kit.run("odd_egg", { given, hatches })
