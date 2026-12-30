-- The yard behind the house of Celadon City, by the buttons: out by the back
-- door and in again, the WAILMER PAIL, a BERRY planted, watered and picked, the
-- time that goes by in another region, and GARDEN and GARDENER from the PC.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=4 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_yard.lua
--
-- SHOT_DIR gets pictures of the yard, its beds and HIRE.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HirePage = require("mods.adv_across_the_sea.src.HirePage")
local HomeYard = require("mods.adv_across_the_sea.src.HomeYard")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Bag, PcMenu = require("src.core.game3.bag"), require("src.ui.game3.pc_menu")
local BagMenu, Trees = require("src.ui.game3.bag_menu"), require("src.core.game3.rse.berry_trees")
local Objects = require("src.core.game3.objects")
local ITEMS = require("src.core.game3.constants").of("emerald").items.byName
local HOME, YARD = CeladonHouse.INSIDE, CeladonHouse.YARD
local PLACE = Homes.places[2].yard
local PAIL, ORAN = ITEMS.ITEM_WAILMER_PAIL, ITEMS.ITEM_ORAN_BERRY
local DAY, GROWN = 24 * 60, 13 * 60 -- an ORAN BERRY takes twelve hours
local page

local open = HirePage.open
function HirePage.open(self, ...)
  page = self
  return open(self, ...)
end

local function count(item) return Bag.get(Kit.session().bag, item) or 0 end
local function tree(bed) return Trees.get(Kit.session(), PLACE.first + bed - 1) end
local function flag(name) return Homes.flags + Homes.story.flags[HomeYard.flag(PLACE, name)] end

local function visited()
  M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT, 1)
  Kit.setFlag(Homes.flags + Homes.story.flags[CeladonHouse.SOLD])
end

-- Who is on a cell and seen.
local function whoAt(x, y)
  local out = {}
  for _, id in ipairs(Objects._order) do
    local who = Objects._byId[id]
    if who.cellX == x and who.cellY == y and not who.hidden then out[#out + 1] = Homes.places[2].people[id].name end
  end
  return table.concat(out, " ")
end

local function face(x, y, dir)
  Kit.go(YARD, x, y, dir)
  Kit.finish()
end

local function yes(test) return Kit.press("a", test, 60) end

local function doors()
  visited()
  Kit.go(HOME, 6, 3, "up")
  Kit.step("up")
  U.hold(Kit.game, "up", 20)
  Kit.waitFor(function() return M.Map.current == YARD and not M.Warp._busy end, 400)
  U.wait(60)
  Kit.equal(Kit.where(), YARD .. " 11,13", "out by the back door, before its mat")
  Kit.shot("yard-door")
  Kit.go(YARD, 12, 13, "down")
  Kit.step("down")
  Kit.equal(Kit.where(), YARD .. " 12,14", "the other cell of the mat")
  U.hold(Kit.game, "down", 20)
  Kit.waitFor(function() return M.Map.current == HOME and not M.Warp._busy end, 400)
  U.wait(60)
  Kit.equal(Kit.where(), HOME .. " 6,2", "and in by the other cell")
  Kit.equal(count(PAIL), 0, "no pail before")
  face(13, 11, "right")
  Kit.equal(whoAt(14, 11), "pail", "there is one here")
  Kit.tap("a", 60)
  Kit.finish()
  Kit.equal(count(PAIL), 1, "the WAILMER PAIL")
  face(12, 9, "up")
  Kit.shot("yard-middle")
  face(18, 5, "up")
  Kit.shot("yard-garden")
  face(6, 8, "up")
  Kit.shot("yard-pen")
  Kit.step("up")
  Kit.equal(whoAt(14, 11) .. whoAt(14, 5), "", "taken once, and no GARDENER yet")
end

local function plants()
  visited()
  Bag.add(Kit.session().bag, ORAN, 3)
  Bag.add(Kit.session().bag, PAIL, 1)
  face(16, 5, "up")
  Kit.equal(whoAt(14, 11), "", "no pail for who has one")
  Kit.tap("a", 60)
  Kit.shot("yard-soil")
  yes(function() return BagMenu.isOpen and BagMenu.isOpen() or BagMenu.open == true end)
  U.wait(60)
  Kit.shot("yard-bag")
  yes(function() return tree(1).stage == 1 end)
  U.wait(60)
  Kit.finish()
  Kit.equal(tree(1).berry .. " " .. count(ORAN), "7 2", "an ORAN BERRY is planted")
  Kit.tap("a", 60)
  yes(function() return tree(1).watered1 end)
  Kit.check(tree(1).watered1, "and watered")
  Kit.shot("yard-watering")
  Kit.finish()
  Kit.go("MAP_LITTLEROOT_TOWN", 10, 10, "down")
  Trees.timeUpdate(Kit.session(), GROWN)
  face(16, 5, "up")
  Kit.equal(tree(1).stage, 5, "it grows while the player is in Hoenn")
  Kit.shot("yard-ripe")
  Kit.tap("a", 60)
  yes(function() return tree(1).stage == 0 end)
  Kit.finish()
  Kit.check(count(ORAN) >= 4, "picked: " .. count(ORAN))
  face(18, 11, "up")
  Kit.equal(whoAt(18, 10), "bush11 bed11", "a bush over the bed")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("wild bush"), "which is what one speaks to")
  Kit.shot("yard-bush")
  Kit.finish()
end

local function openHire()
  Kit.go(HOME, 8, 3, "up")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  while PcMenu._rootEntries()[PcMenu.cursor].id ~= "hire" do Kit.tap("down", 12) end
  Kit.tap("a", 30)
end

local function leave()
  Kit.press("b", function() return PcMenu.open and PcMenu.mode == "root" end, 60)
  Kit.press("b", function() return not PcMenu.open end, 30)
  Kit.finish()
end

local function buy(name)
  while (page.list[page.cursor] or {}).name ~= name do Kit.tap("down", 10) end
  Kit.shot("yard-hire-" .. name)
  Kit.tap("a", 20)
  Kit.shot("yard-ask-" .. name)
  Kit.tap("a", 20)
  Kit.shot("yard-done-" .. name)
  Kit.tap("a", 20)
end

local function improves()
  visited()
  Kit.session().money = 9000
  openHire()
  buy("GARDEN")
  Kit.equal(Kit.session().money, 4000, "GARDEN is paid")
  buy("GARDENER")
  Kit.equal(Kit.session().money .. tostring(Kit.flag(flag("GARDENER"))), "4000false", "no money, no GARDENER")
  Kit.session().money = 5000
  buy("GARDENER")
  Kit.equal(Kit.session().money, 0, "and with it, yes")
  Kit.shot("yard-hire-after")
  leave()
  face(18, 11, "up")
  Kit.equal(whoAt(18, 10), "bed11", "the bush is gone")
  Kit.shot("yard-twelve")
  Kit.equal(whoAt(14, 5), "gardener", "the GARDENER is there")
end

local function tends()
  visited()
  Kit.setFlag(flag("GARDENER"))
  Kit.setFlag(flag("GARDEN"))
  for bed = 1, 12 do Trees.plant(PLACE.first + bed - 1, bed % 3 + 5, 1, true, Kit.session()) end
  face(13, 5, "right")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("I water every bed"), "nothing picked yet")
  Kit.finish()
  Trees.timeUpdate(Kit.session(), 2 * DAY)
  face(18, 7, "up")
  Kit.shot("yard-tended")
  Kit.saveAndContinue()
  Trees.timeUpdate(Kit.session(), 60)
  face(13, 5, "right")
  Kit.tap("a", 60)
  Kit.shot("yard-gardener")
  Kit.press("a", function() return count(ORAN) > 0 end, 200)
  Kit.press("a", function() return Kit.wasSaid("That's all for now") end, 200)
  Kit.finish()
  local got = count(ORAN)
  Kit.check(got > 0 and count(ORAN - 1) > 0 and count(ORAN - 2) > 0, "three kinds of BERRY: " .. got)
  Kit.check(tree(1).stage > 1, "planted again")
  Kit.tap("a", 60)
  Kit.finish()
  Kit.equal(count(ORAN), got, "given once")
end

local PARTS = { doors, plants, improves, tends }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_yard", parts)
