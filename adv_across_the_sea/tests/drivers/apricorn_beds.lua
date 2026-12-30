-- APRICORNS in the beds of the player's yards, by the buttons: chosen in the
-- bag among the BERRIES, watered, grown, seen at each stage, picked, looked
-- after by the GARDENER, and saved.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=3 DRIVER_SPEED=4 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/apricorn_beds.lua
--
-- SHOT_DIR gets pictures of all of it.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local Apricorns = require("mods.adv_across_the_sea.src.Apricorns")
local HomeYard = require("mods.adv_across_the_sea.src.HomeYard")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Bag, BagMenu = require("src.core.game3.bag"), require("src.ui.game3.bag_menu")
local Trees = require("src.core.game3.rse.berry_trees")
local ITEMS = require("src.core.game3.constants").of("emerald").items.byName
local PAIL, ORAN, FIRST = ITEMS.ITEM_WAILMER_PAIL, ITEMS.ITEM_ORAN_BERRY, 111
local RED, BLUE, DAY = Apricorns.LIST[1].number, Apricorns.LIST[2].number, 24 * 60

local function yardOf(home)
  for _, place in ipairs(Homes.places) do
    if place.yard and place.yard.home == home then return place.id, place.yard end
  end
end
local KANTO, KANTOS = yardOf("FR_CELADON_HOME")
local JOHTO, JOHTOS = yardOf("JO_ROUTE_40_HOME")

local function count(item) return Bag.get(Kit.session().bag, item) or 0 end
local function give(item, many) Bag.add(Kit.session().bag, item, many) end
local function tree(yard, bed) return Trees.get(Kit.session(), yard.first + bed - 1) end

-- Before a bed that nothing hides.
local function stand(map, yard, bed)
  Kit.go(map, yard.beds[bed][1], yard.beds[bed][2] + 1, "up")
  Kit.finish()
end

-- From the bed to the bag, and to a row of it.
local function choose(item)
  Kit.tap("a", 60)
  Kit.check(Kit.press("a", function() return BagMenu.open == true end, 60), "the bag opens")
  U.wait(60)
  local rows = BagMenu.list()
  for i, row in ipairs(rows) do
    if row.id == item then
      while BagMenu.cursor < i do Kit.tap("down", 10) end
    end
  end
  return #rows
end

local function plants(map, yard, name, alone)
  give(RED, 2)
  give(BLUE, 1)
  give(PAIL, 1)
  if not alone then give(ORAN, 2) end
  stand(map, yard, 1)
  Kit.equal(choose(RED), alone and 2 or 3, "those that can be planted")
  Kit.shot(name .. "-bag")
  Kit.press("a", function() return tree(yard, 1).stage == 1 end, 60)
  U.wait(60)
  Kit.shot(name .. "-planted")
  Kit.finish()
  Kit.check(Kit.wasSaid("planted one RED APRICORN"), "it says which")
  Kit.equal(tree(yard, 1).berry .. " " .. count(RED), FIRST .. " 1", "one is planted")
  Kit.tap("a", 60)
  Kit.press("a", function() return tree(yard, 1).watered1 end, 60)
  Kit.finish()
  Trees.timeUpdate(Kit.session(), DAY - 60)
  Kit.equal(tree(yard, 1).stage, 4, "in flower")
  stand(map, yard, 1)
  Kit.tap("a", 200)
  Kit.shot(name .. "-flower")
  Kit.finish()
  Trees.timeUpdate(Kit.session(), 60)
  stand(map, yard, 1)
  Kit.saveAndContinue()
  Kit.finish()
  Kit.equal(tree(yard, 1).stage, 5, "ripe after a day, and saved")
  Kit.tap("a", 60)
  Kit.shot(name .. "-ripe")
  Kit.press("a", function() return tree(yard, 1).stage == 0 end, 60)
  Kit.finish()
  Kit.check(count(RED) >= 3 and Kit.wasSaid("RED APRICORNS"), "picked: " .. count(RED))
  Kit.equal(#Bag.listPocket(Kit.session().bag, "BERRY_POUCH"), alone and 0 or 1, "the bag is as ever")
end

local function inJohto() plants(JOHTO, JOHTOS, "apri-johto") end
local function inKanto() plants(KANTO, KANTOS, "apri-kanto", true) end

-- Each colour, and each stage; then the GARDENER.
local function tended()
  local story = Homes.story.flags
  for _, name in ipairs({ "GARDENER", "GARDEN" }) do Kit.setFlag(Homes.flags + story[HomeYard.flag(JOHTOS, name)]) end
  local session, first = Kit.session(), JOHTOS.first
  for bed = 1, 7 do Trees.plant(first + bed - 1, FIRST + bed - 1, 5, true, session) end
  for bed = 8, 10 do Trees.plant(first + bed - 1, FIRST + bed - 8, bed - 7, true, session) end
  Kit.go(JOHTO, 5, 7, "up")
  Kit.finish()
  U.wait(60)
  Kit.shot("apri-all")
  for bed = 1, 7 do Trees.plant(first + bed - 1, FIRST + bed - 1, 4, true, session) end
  Kit.go(JOHTO, 5, 7, "up")
  U.wait(60)
  Kit.shot("apri-blossom")
  Trees.timeUpdate(session, DAY + 60)
  local gardener = JOHTOS.gardener
  Kit.go(JOHTO, gardener[1] + (gardener[3] == "right" and 1 or -1), gardener[2], gardener[3] == "right" and "left" or "right")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return Kit.wasSaid("That's all for now") end, 400)
  Kit.finish()
  local kinds = 0
  for _, row in ipairs(Apricorns.LIST) do kinds = kinds + (count(row.number) > 0 and 1 or 0) end
  Kit.equal(kinds, 7, "all seven from the GARDENER")
  Kit.check(tree(JOHTOS, 1).stage > 0, "and they grow again")
end

local PARTS = { inJohto, inKanto, tended }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("apricorn_beds", parts)
