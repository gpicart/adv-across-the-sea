-- Who knows of the other side of the sea, by the buttons: the nurses, who are
-- cousins, and the man who sells a MAGIKARP in SLATEPORT CITY.  And the shadow
-- of the bird that flies over both regions.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/seapeople.lua
--
-- SHOT_DIR gets a picture of each scene.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local RATTATA, MAGIKARP, HURT = 19, 129, 1
local MONEY = 3000
local FishSeller = require("mods.adv_across_the_sea.src.FishSeller")
local seller = FishSeller.PLACES.hoenn
local NurseCousins = require("mods.adv_across_the_sea.src.NurseCousins")
local BirdShadow = require("mods.adv_across_the_sea.src.BirdShadow")
local KANTO, HOENN = "FR_VIRIDIAN_CITY_POKEMON_CENTER_1F", "EM_OLDALE_TOWN_POKEMON_CENTER_1F"

local function begin()
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, RATTATA, 30, nil)
end

-- Heals at a CENTER, and returns whether its nurse speaks of her cousin.
local function heal(map, picture)
  local one, mon = M.Space.ensureBundle().events[map].objects[1], Kit.session().party[1]
  Kit.go(map, one.x, one.y + 2, "up")
  Kit.finish()
  Kit.said, mon.hp = {}, HURT
  Kit.press("a", M.Message.isOpen, 5)
  U.wait(260)
  if picture then
    Kit.shot(picture)
    Kit.tap("a", 260)
    Kit.shot(picture .. "-2")
  end
  check(Kit.press("a", function() return mon.hp == mon.maxHp end, 400), map .. ": healed")
  Kit.finish("b")
  check(not Kit.busy(), map .. ": the player walks on")
  return Kit.wasSaid("cousin")
end

local function forget()
  for _, region in pairs(NurseCousins.REGIONS) do Kit.setFlag(region.healed, false) end
end

local function nurses()
  forget()
  equal(heal(HOENN), false, "the first nurse has nobody to speak of")
  equal(heal(KANTO, "nurse-kanto"), true, "Kanto's speaks of Hoenn's")
  equal(heal(KANTO), false, "once")
  equal(heal(HOENN), false, "and Hoenn's does not later")
  forget()
  heal(KANTO)
  equal(heal(HOENN, "nurse-hoenn"), true, "Hoenn's speaks of Kanto's")
end

local function toSeller()
  Kit.finish("b")
  Kit.go(seller.map, seller.at.x, seller.at.y + 1, "up")
  Kit.finish()
  Kit.said = {}
end

-- Talks to him up to his question.
local function offered(money)
  toSeller()
  Kit.session().money = money
  return Kit.press("a", M.Boxes.isOpen, 120)
end

local function refusals()
  toSeller()
  Kit.shot("seller-stands")
  check(offered(MONEY), "he offers it")
  U.wait(30)
  Kit.shot("seller-offers")
  check(not Kit.wasSaid("ROUTE 4"), "to a stranger, with no excuses")
  Kit.tap("b", 40)
  Kit.finish("b")
  check(Kit.wasSaid("Think it over") and Kit.session().money == MONEY, "NO is NO")
  offered(FishSeller.PRICE - 1)
  Kit.tap("a", 40)
  Kit.finish("b")
  check(Kit.wasSaid("not that generous") and #Kit.session().party == 1, "without the money there is none")
end

local function buys()
  local kanto = require("mods.adv_across_the_sea.src.Regions")[1]
  Kit.setFlag(kanto.flags + 0x249)
  check(offered(MONEY), "he offers it to who bought Kanto's")
  check(Kit.wasSaid("Never set foot there"), "and says that it was not him")
  Kit.tap("a", 40)
  Kit.press("a", M.Boxes.isOpen, 120)
  U.wait(20)
  Kit.shot("seller-sold")
  Kit.tap("b", 40)
  Kit.finish("b")
  local party = Kit.session().party
  equal(party[2] and tonumber(party[2].species), MAGIKARP, "a MAGIKARP")
  equal(Kit.session().money, MONEY - FishSeller.PRICE, "for its price")
  check(Kit.wasSaid("racing style"), "and his goodbye")
  toSeller()
  Kit.press("a", M.Message.isOpen, 5)
  Kit.finish("a")
  check(Kit.wasSaid("my last champion") and #party == 2, "he sells one")
end

-- And in OLIVINE CITY, to who has just bought Hoenn's.
local function again()
  seller = FishSeller.PLACES.johto
  local count = #Kit.session().party
  check(offered(MONEY), "he offers one in Johto, too")
  check(Kit.wasSaid("ROUTE 4") and not Kit.wasSaid("OLIVINE"), "and was never in the other regions")
  U.wait(30)
  Kit.shot("seller-johto")
  Kit.tap("a", 40)
  Kit.press("a", M.Boxes.isOpen, 120)
  Kit.tap("b", 40)
  Kit.finish("b")
  equal(#Kit.session().party, count + 1, "another MAGIKARP")
end

-- The wise man of the TIN TOWER, who knows of the shadow.
local function tower()
  local JohtoStory = require("mods.adv_across_the_sea.src.JohtoStory")
  local johto = require("mods.adv_across_the_sea.src.Johto")
  local first = "JO_TIN_TOWER_1F"
  Kit.setFlag(johto.flags + JohtoStory.flags.TIN_WISE_OFF, false)
  M.Flags.setVar(M.Space.store, nil, johto.vars + JohtoStory.vars.TIN_TOWER, 1)
  for _, seen in ipairs({ false, true }) do
    Kit.setFlag(BirdShadow.SEEN, seen)
    Kit.go(first, 11, 4, "right")
    Kit.finish()
    Kit.said = {}
    Kit.press("a", M.Message.isOpen, 5)
    Kit.finish("a")
    check(Kit.wasSaid("golden one"), "the wise man of the TIN TOWER speaks of the bird")
    equal(Kit.wasSaid("A shadow went over you"), seen, "and of its shadow to who saw it")
  end
end

local function walks()
  for _, dir in ipairs({ "up", "down", "up", "down", "up", "down" }) do
    if Kit.flag(BirdShadow.SEEN) then return true end
    Kit.step(dir)
  end
  return Kit.flag(BirdShadow.SEEN)
end

-- Walks where she has to pass, with a picture while she is over the player.
local function passes(name, map, x, y)
  Kit.finish("b")
  Kit.setFlag(BirdShadow.SEEN, false)
  Kit.go(map, x, y)
  Kit.finish()
  local start = love.timer.getTime()
  check(walks(), name .. ": she passes")
  local seen = love.timer.getTime()
  for _, after in ipairs({ 0.9, 1.4 }) do
    while love.timer.getTime() - seen < after do coroutine.yield() end
    Kit.shot(("bird-%s-%d"):format(name, after * 10))
  end
  check(seen - start > 0 and not Kit.busy(), name .. ": and the player is free")
end

local function bird()
  passes("route1", "FR_ROUTE_1", 12, 30)
  passes("route101", "EM_ROUTE101", 10, 10)
  passes("landing", "FR_VERMILION_CITY", 20, 20)
  Kit.setFlag(BirdShadow.SEEN, false)
  Kit.go("FR_ROUTE_4", 15, 8)
  check(not walks(), "and not on any other road")
end

return Kit.run("seapeople", { begin, nurses, refusals, buys, Kit.inJohto(again), bird, Kit.inJohto(tower) })
