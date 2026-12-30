-- The pen behind the house of Celadon City, by the buttons: who comes at each
-- hour, the battle with one, run from, beaten and caught, the HONEY of its
-- tree, its sign, PEN 1 to 3 from the PC, and all of it saved.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=6 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_pen.lua
--
-- SHOT_DIR gets pictures of the pen, its sign and HIRE.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HirePage = require("mods.adv_across_the_sea.src.HirePage")
local HomePen = require("mods.adv_across_the_sea.src.HomePen")
local HomeYard = require("mods.adv_across_the_sea.src.HomeYard")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local PenPage = require("mods.adv_across_the_sea.src.PenPage")
local HoneyPage = require("mods.adv_across_the_sea.src.HoneyPage")
local Dex, PcMenu = require("src.core.game3.dex"), require("src.ui.game3.pc_menu")
local Objects, Pokemon = require("src.core.game3.objects"), require("src.core.game3.pokemon")
local SPECIES = require("src.core.game3.constants").of("emerald").species.byName
local BagMenu = require("src.ui.game3.bag_menu")
local ITEMS = require("src.core.game3.constants").of("emerald").items.byName
local REGION = require("mods.adv_across_the_sea.src.Regions")[1].flags -- Kanto's
local BALLS = 2 -- the pocket
local HOME, YARD, PLACE = CeladonHouse.INSIDE, CeladonHouse.YARD, Homes.places[2].yard
local SPOTS = PLACE.pen.spots
local now, pen, hire, sign, tree = { year = 2026, yday = 9, hour = 5 }, nil, nil, nil, nil

local pass, openHire, openSign = HomePen.pass, HirePage.open, PenPage.open
function HomePen.pass(self)
  pen, self.world.now = self, function() return now end
  return pass(self)
end
function HirePage.open(self, ...)
  hire = self
  return openHire(self, ...)
end
local openTree = HoneyPage.open
function HoneyPage.open(self, ...)
  tree = self
  return openTree(self, ...)
end
function PenPage.open(self, ...)
  sign = self
  return openSign(self, ...)
end

local function flag(name) return Homes.flags + Homes.story.flags[HomeYard.flag(PLACE, name)] end
local function record() return pen:record(PLACE) end

local function visited()
  M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT, 1)
  Kit.setFlag(Homes.flags + Homes.story.flags[CeladonHouse.SOLD])
end

local function face(x, y, dir)
  Kit.go(YARD, x, y, dir)
  Kit.finish()
end

-- Who is in sight, by the cells of the pen.
local function inSight()
  local out = 0
  for _, who in pairs(Objects._byId) do
    for _, spot in ipairs(SPOTS) do
      if who.cellX == spot[1] and who.cellY == spot[2] and not who.hidden then out = out + 1 end
    end
  end
  return out
end

-- Some that we choose, in place of who came.
local function put(...)
  for spot, name in ipairs({ ... }) do
    record().visitors[spot] = { species = name, level = 10, spot = spot, order = spot, shiny = false,
      ivs = { hp = 31, atk = 31, def = 31, spe = 1, spa = 2, spd = 3 } }
  end
  record().count = 3
end

local function comes()
  visited()
  face(8, 8, "left")
  Kit.equal(#record().visitors .. " " .. inSight(), "1 1", "one is there on the first visit")
  Kit.shot("pen-first")
  now.hour = 12
  Kit.go(HOME, 6, 3, "down")
  face(8, 8, "left")
  Kit.equal(#record().visitors .. " " .. inSight(), "2 2", "another by day")
  now.hour = 20
  Kit.go("MAP_LITTLEROOT_TOWN", 10, 10, "down")
  Kit.equal(#record().visitors, 3, "and the third at night, with the player in Hoenn")
  face(8, 8, "left")
  Kit.equal(inSight(), 3, "all of them seen")
  local before = record().visitors[1].species .. record().visitors[3].species
  Kit.saveAndContinue()
  Kit.finish()
  Kit.equal(record().visitors[1].species .. record().visitors[3].species .. inSight(), before .. "3", "saved with them")
  Kit.shot("pen-saved")
end

-- Speaks to who is in the first place, until the battle asks what to do.
local function battle()
  face(7, 6, "up")
  Kit.tap("a", 10)
  return Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
end

local function over()
  Kit.press("a", function() return not M.Battle.isActive() end, 600)
  U.wait(60)
  Kit.finish()
end

local function strong()
  M.Party.giveMon(Kit.session(), SPECIES.SPECIES_MEWTWO, 80)
end

local function fights()
  visited()
  strong()
  face(8, 8, "left")
  -- One without ROAR, which would end the battle.
  put("SANDSHREW", "PICHU", "SLOWPOKE")
  face(7, 6, "up")
  Kit.shot("pen-near")
  Kit.check(battle(), "a battle")
  U.wait(60)
  Kit.shot("pen-battle")
  local foe = M.Battle._st.enemy
  local mon = foe.mon or foe
  Kit.equal(mon.species .. " " .. mon.ivs.hp .. " " .. mon.ivs.spd, SPECIES.SPECIES_SANDSHREW .. " 31 3",
    "with that one")
  Kit.tap("down", 10)
  Kit.tap("right", 10)
  over()
  Kit.equal(#record().visitors .. " " .. inSight(), "3 3", "it stays when the player runs")
  Kit.check(battle(), "another")
  U.wait(60)
  Kit.press("up", function() return M.BattleUi._menuIndex < 3 end, 20) -- it was left on RUN
  Kit.press("left", function() return M.BattleUi._menuIndex == 1 end, 20)
  over()
  Kit.equal(#record().visitors .. " " .. inSight(), "2 2", "and leaves when it is beaten")
  Kit.shot("pen-beaten")
end

-- With a MASTER BALL from the bag.
local function catches()
  visited()
  strong()
  face(8, 8, "left")
  put("EEVEE", "PICHU", "SLOWPOKE")
  M.Bag.add(Kit.session().bag, ITEMS.ITEM_MASTER_BALL, 1)
  Kit.check(battle(), "a battle")
  U.wait(60)
  Kit.tap("right", 10)
  Kit.tap("a", 90)
  Kit.press("right", function() return BagMenu.pocketIdx == BALLS end, 5)
  Kit.shot("pen-ball")
  Kit.press("a", function() return M.Bag.get(Kit.session().bag, ITEMS.ITEM_MASTER_BALL) == 0 end, 30)
  over()
  local caught = Kit.session().party[2]
  Kit.equal(caught and caught.species, SPECIES.SPECIES_EEVEE, "it is caught")
  Kit.equal(caught and caught.ivs and caught.ivs.hp .. " " .. caught.ivs.spd, "31 3", "with its IVs")
  Kit.equal(#record().visitors .. " " .. inSight(), "2 2", "and is no longer in the pen")
end

local function badges(count)
  local flags = require("src.core.game3.constants").of("firered").flags.byName
  for i = 1, 8 do Kit.setFlag(REGION + flags[("FLAG_BADGE%02d_GET"):format(i)], i <= count) end
end

-- To a row of the tree's page.
local function toHoney(name)
  while tree:view().rows[tree.cursor].name ~= name do Kit.tap("down", 10) end
end

local function touches()
  Kit.tap("a", 60)
  Kit.check(tree and tree.isOpen, "the tree opens a page")
end

local function honey()
  visited()
  badges(4)
  for _, name in ipairs({ "PICHU", "CLEFFA", "EEVEE", "CHANSEY", "DITTO" }) do
    Dex.setSeen(Kit.session().dex, SPECIES["SPECIES_" .. name])
  end
  Kit.session().money = 1500
  face(5, 7, "up")
  touches()
  Kit.shot("pen-honey-sweet")
  toHoney("BABY")
  Kit.shot("pen-honey-baby")
  toHoney("WILD")
  Kit.shot("pen-honey-wild")
  Kit.tap("a", 20)
  Kit.shot("pen-honey-not-yet")
  Kit.tap("a", 20)
  toHoney("MEADOW")
  Kit.shot("pen-honey-meadow")
  Kit.tap("a", 20)
  Kit.shot("pen-honey-ask")
  Kit.tap("a", 20)
  Kit.shot("pen-honey-spread")
  Kit.equal(Kit.session().money .. " " .. record().honey, "500 3", "HONEY, for three")
  Kit.tap("a", 40)
  Kit.check(not tree.isOpen and not Kit.busy(), "and one walks on")
  Kit.saveAndContinue()
  Kit.finish()
  face(4, 7, "up")
  touches()
  Kit.shot("pen-honey-on")
  Kit.equal(tree:view().rows[3].price, "3 LEFT", "it says for how many, also after CONTINUE")
  toHoney("SWEET")
  Kit.tap("a", 20)
  Kit.shot("pen-honey-instead")
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money .. tostring(record().rare), "200nil", "another in its place")
  Kit.tap("a", 40)
  touches()
  toHoney("BABY")
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money .. " " .. tree.said.text, "200 You don't have enough money.", "no money, no HONEY")
  Kit.tap("b", 20)
  Kit.tap("b", 40)
  Kit.check(not Kit.busy(), "left with B")
end

local function reads()
  visited()
  for _, name in ipairs({ "PIKACHU", "SANDSHREW", "VULPIX", "PSYDUCK", "CLEFFA", "PICHU", "GASTLY", "ODDISH" }) do
    Dex.setSeen(Kit.session().dex, SPECIES["SPECIES_" .. name])
  end
  face(10, 7, "up")
  Kit.tap("a", 60)
  Kit.check(sign and sign.isOpen, "the sign opens a page")
  Kit.tap("right", 10)
  Kit.shot("pen-sign-1")
  Kit.equal(sign:view().word, "SANDSHREW", "who was seen has a name")
  for _ = 1, 3 do Kit.tap("down", 10) end
  Kit.shot("pen-sign-2")
  for _ = 1, 3 do Kit.tap("down", 10) end
  Kit.shot("pen-sign-3")
  Kit.tap("b", 30)
  Kit.finish()
  Kit.check(not sign.isOpen and not Kit.busy(), "and one walks on")
  Kit.shot("pen-sign-after")
end

local function improves()
  visited()
  Kit.session().money = 60000
  Kit.go(HOME, 8, 3, "up")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  while PcMenu._rootEntries()[PcMenu.cursor].id ~= "hire" do Kit.tap("down", 12) end
  Kit.tap("a", 30)
  local function to(name) while (hire.list[hire.cursor] or {}).name ~= name do Kit.tap("down", 10) end end
  to("PEN 2")
  Kit.tap("a", 20)
  Kit.shot("pen-hire-first")
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money, 60000, "PEN 2 waits")
  for level = 1, 3 do
    to("PEN " .. level)
    Kit.shot("pen-hire-" .. level)
    for _ = 1, 3 do Kit.tap("a", 20) end
    Kit.check(Kit.flag(flag("PEN" .. level)), "PEN " .. level)
  end
  Kit.equal(Kit.session().money, 15000, "all three are paid")
  Kit.shot("pen-hire-after")
  Kit.press("b", function() return not PcMenu.open end, 60)
  Kit.finish()
  face(8, 8, "left")
  Kit.equal(pen:level(PLACE), 3, "and the pen is the best")
  local best = 0
  for _, value in pairs(record().visitors[1].ivs) do best = best + (value == 31 and 1 or 0) end
  Kit.equal(best, 6, "with six perfect IVs: " .. Pokemon.name(pen:speciesAt(1)))
end

local PARTS = { comes, fights, catches, honey, reads, improves }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_pen", parts)
