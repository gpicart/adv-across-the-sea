-- The house for sale on Route 40, by the buttons: bought, its first visit, its
-- bed, PC and SHOP, its yard with a bed of earth and its pen, all of them with
-- Johto's BADGES; the woods beside Olivine City, and the decorations of
-- Goldenrod City's DEPT. STORE.  What both houses share is looked at in
-- home.lua, home_decor.lua, home_clerks.lua, home_yard.lua and home_pen.lua.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=6 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/route40_home.lua
--
-- SHOT_DIR gets pictures of all of it.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local DecorCounter = require("mods.adv_across_the_sea.src.DecorCounter")
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local HomePen = require("mods.adv_across_the_sea.src.HomePen")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local House = require("mods.adv_across_the_sea.src.Route40House")
local Johto = require("mods.adv_across_the_sea.src.Johto")
local PenVisitors = require("mods.adv_across_the_sea.src.PenVisitors")
local Bag, Marts = require("src.core.game3.bag"), require("src.core.game3.marts")
local PcMenu, Trees = require("src.ui.game3.pc_menu"), require("src.core.game3.rse.berry_trees")
local shop, Objects = require("src.ui.game3.shop_menu"), require("src.core.game3.objects")
local Decor = require("src.core.game3.rse.decoration")
local DECOR = require("src.core.game3.constants").of("emerald").decorations.byName
local ITEMS = require("src.core.game3.constants").of("emerald").items.byName
local ROUTE, HOME, YARD, DOOR, PRICE = House.MAP, House.INSIDE, House.YARD, House.DOOR, House.PRICE
local PLACE = Homes.places[4].yard
local SOLD = Homes.flags + Homes.story.flags[House.SOLD]
local PRESENT = Homes.vars + Homes.story.vars.ROUTE_40_HOME_PRESENT
local PAIL, ORAN, STILL = ITEMS.ITEM_WAILMER_PAIL, ITEMS.ITEM_ORAN_BERRY, 40

local now, pen, clerks = { year = 2026, yday = 9, hour = 5 }, nil, nil
local pass, showAll = HomePen.pass, HomeClerks.showAll
function HomePen.pass(self)
  pen, self.world.now = self, function() return now end
  return pass(self)
end
function HomeClerks.showAll(self)
  clerks = self
  return showAll(self)
end

local function said(text, what) Kit.check(Kit.wasSaid(text), what) end

local function look(name, map, x, y, facing)
  Kit.go(map, x, y, facing)
  Kit.finish()
  U.wait(STILL)
  Kit.shot(name)
end

local function visited()
  M.Flags.setVar(M.Space.store, nil, PRESENT, 1)
  Kit.setFlag(SOLD)
end

local function badges(count)
  for i, name in ipairs({ "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }) do
    Kit.setFlag(Johto.flags + Johto.story.flags[name .. "_BADGE"], i <= count)
  end
end

local function isSellerHere()
  for _, who in pairs(Objects._byId) do
    if who.cellX == House.seller.x and who.cellY == House.seller.y and not who.hidden then return true end
  end
  return false
end

-- From a side of who sells it.
local function buys(x, y, facing, name)
  Kit.session().money = PRICE + 5
  Kit.go(ROUTE, x, y, facing)
  Kit.tap("a", 120)
  Kit.press("a", function() return M.Boxes.isOpen() end)
  U.wait(STILL)
  Kit.shot(name .. "-ask")
  Kit.press("a", function() return Kit.wasSaid("bunk for me") end)
  Kit.press("a", function() return not M.Message.isOpen() end)
  U.wait(70)
  Kit.shot(name .. "-leaves")
  Kit.waitFor(function() return not Kit.busy() end, 600)
  Kit.equal(Kit.session().money .. tostring(Kit.flag(SOLD)), "5true", name .. ": paid, and it is the player's")
  Kit.equal(Kit.where(), ("%s %d,%d"):format(ROUTE, x, y), "who has not been moved")
  Kit.check(not isSellerHere(), "nobody sells it any more")
end

local function street()
  look("r40-street", ROUTE, DOOR.x, DOOR.y + 1, "up")
  Kit.step("up")
  Kit.equal(Kit.where(), ROUTE .. " 19,4", "the door does not open")
  Kit.tap("a", 40)
  Kit.finish()
  said("It's locked", "the note on the door")
  Kit.session().money = PRICE - 1
  Kit.go(ROUTE, 20, 5, "up")
  Kit.tap("a", 60)
  Kit.finish("a")
  said("don't have", "without the money")
  Kit.equal(Kit.session().money .. tostring(Kit.flag(SOLD)), PRICE - 1 .. "false", "nothing is paid")
  buys(19, 4, "right", "r40-buy")
end

local function otherSide()
  buys(21, 4, "left", "r40-side")
  Kit.go(ROUTE, DOOR.x, DOOR.y + 1, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == HOME and not M.Warp._busy end, 600)
  U.wait(80)
  Kit.shot("r40-note")
  Kit.finish()
  said("Welcome aboard", "the note of the first visit")
  said("a cushion", "and what comes with it")
  Kit.equal(Kit.where(), HOME .. " 6,9", "inside")
  Kit.shot("r40-inside")
end

local function lives()
  visited()
  M.Party.giveMon(Kit.session(), 25, 30)
  local mon = Kit.session().party[1]
  mon.hp = 1
  look("r40-room", HOME, 6, 4, "up")
  Kit.go(HOME, 10, 2, "right")
  Kit.tap("a", 120)
  Kit.finish("a")
  said("full of energy", "the bed")
  Kit.check(mon.hp > 1, "heals the team")
  Kit.go(HOME, 0, 3, "up")
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  Kit.shot("r40-pc")
  local rows = {}
  for _, row in ipairs(PcMenu._rootEntries()) do rows[#rows + 1] = row.id end
  Kit.check(table.concat(rows, " "):find("decorate hire", 1, true), "the PC of a house")
  Kit.press("b", function() return not PcMenu.open end, 30)
  Kit.finish()
end

-- On the floor, where a base does not let them be.
local function dolls()
  visited()
  look("r40-empty", HOME, 6, 6, "up")
  local list = Decor.context(Kit.session(), false)
  for i, row in ipairs({ { "WATER_CUSHION", 4, 5 }, { "MARILL_DOLL", 8, 5 }, { "LAPRAS_DOLL", 10, 6 },
    { "PIKA_CUSHION", 2, 7 } }) do
    list.items[i], list.pos[i] = assert(DECOR["DECOR_" .. row[1]], row[1]), Decor.encodePos(row[2], row[3])
  end
  Kit.go(ROUTE, DOOR.x, DOOR.y + 1, "down")
  look("r40-dolls", HOME, 6, 6, "up")
  for i = 1, 4 do
    local who = Objects.at(Decor.decodePos(list.pos[i]))
    Kit.check(who and not who.hidden, "the one in place " .. i .. " is seen")
  end
end

local function shops()
  visited()
  badges(8)
  Kit.go(HOME, 6, 5, "up")
  clerks:hire("shop")
  clerks:put("shop", 4, 5)
  Kit.go(HOME, 4, 6, "up")
  U.wait(STILL)
  Kit.shot("r40-clerk")
  Kit.equal(#Marts._byKey["homes:mart:shop"].items, 22, "the SHOP counts Johto's BADGES")
  Kit.equal(#Marts._byKey["homes:mart:tms"].items, 50, "and so does the TM clerk")
  badges(0)
  Kit.go(HOME, 4, 6, "up")
  Kit.equal(#Marts._byKey["homes:mart:shop"].items, 4, "and with none has four things")
  Kit.saveAndContinue()
  Kit.equal(Kit.where(), HOME .. " 4,6", "the game goes on inside")
  Kit.equal(clerks:at(4, 5), "shop", "with the clerk")
  Kit.go(HOME, 6, 8, "down")
  Kit.step("down")
  U.hold(Kit.game, "down", 20)
  Kit.waitFor(function() return M.Map.current == ROUTE and not Kit.busy() end, 600)
  U.wait(60)
  Kit.equal(Kit.where(), ROUTE .. " 19,4", "out to the route")
  Kit.shot("r40-out")
end

local function garden()
  visited()
  Kit.go(HOME, 6, 3, "up")
  Kit.step("up")
  U.hold(Kit.game, "up", 20)
  Kit.waitFor(function() return M.Map.current == YARD and not M.Warp._busy end, 400)
  U.wait(60)
  Kit.equal(Kit.where(), YARD .. " 11,13", "out by the back door, before its mat")
  Kit.shot("r40-yard-door")
  Kit.go(YARD, 9, 10, "down")
  Kit.tap("a", 60)
  Kit.finish()
  Kit.equal(Bag.get(Kit.session().bag, PAIL), 1, "the WAILMER PAIL")
  Bag.add(Kit.session().bag, ORAN, 1)
  look("r40-yard-garden", YARD, 5, 5, "up")
  Trees.plant(PLACE.first + 1, 7, 1, true, Kit.session())
  Trees.timeUpdate(Kit.session(), 13 * 60)
  look("r40-yard-ripe", YARD, 5, 5, "up")
  Kit.tap("a", 60)
  Kit.press("a", function() return Trees.get(Kit.session(), PLACE.first + 1).stage == 0 end, 60)
  Kit.finish()
  Kit.check(Bag.get(Kit.session().bag, ORAN) > 1, "a BERRY is picked")
  Kit.go(YARD, 12, 13, "down")
  Kit.step("down")
  U.hold(Kit.game, "down", 20)
  Kit.waitFor(function() return M.Map.current == HOME and not M.Warp._busy end, 400)
  U.wait(60)
  Kit.equal(Kit.where(), HOME .. " 6,2", "and in by the other cell")
end

local function visitors()
  visited()
  M.Party.giveMon(Kit.session(), 25, 30)
  badges(3)
  look("r40-pen-first", YARD, 14, 8, "right")
  local record = pen:record(PLACE)
  Kit.equal(#record.visitors, 1, "one is there on the first visit")
  local johtos = {}
  for _, group in ipairs(PenVisitors.LISTS.johto) do
    for _, name in ipairs(group.species) do johtos[name] = true end
  end
  Kit.check(johtos[record.visitors[1].species], "of Johto's: " .. record.visitors[1].species)
  Kit.check(record.visitors[1].level >= 16 and record.visitors[1].level <= 18, "at the level of three BADGES")
  for spot, name in ipairs({ "SENTRET", "AIPOM", "WOOPER" }) do
    record.visitors[spot] = { species = name, level = 10, spot = spot, order = spot, shiny = false,
      ivs = { hp = 31, atk = 31, def = 31, spe = 1, spa = 2, spd = 3 } }
  end
  Kit.go(HOME, 6, 5, "down")
  look("r40-pen", YARD, 15, 8, "right")
  Kit.go(YARD, 13, 7, "up")
  Kit.tap("a", 60)
  Kit.shot("r40-pen-sign")
  Kit.press("b", function() return not Kit.busy() end, 20)
  Kit.go(YARD, 16, 8, "right")
  Kit.tap("a", 60)
  Kit.check(Kit.press("a", M.Battle.isActive, 300), "the battle with who is there")
end

local function around()
  look("r40-woods-north", ROUTE, 16, 4, "up")
  look("r40-woods-east", ROUTE, 23, 5, "right")
  for _, y in ipairs({ 24, 20 }) do look("r40-olivine-" .. y, "JO_OLIVINE_CITY", 2, y, "left") end
end

local function counter()
  Kit.go(DecorCounter.GOLDENROD, 10, 8, "up")
  Kit.finish()
  U.wait(STILL)
  Kit.shot("r40-counter")
  Kit.tap("a", 20)
  Kit.press("a", function() return M.Boxes.isOpen() end, 20)
  U.wait(STILL)
  Kit.tap("a", 10)
  Kit.waitFor(function() return shop.isOpen() end)
  Kit.equal(shop.isOpen() and shop.state, "list", "decorations are sold")
  Kit.tap("b", 40)
  Kit.press("b", function() return not Kit.busy() end, 30)
end

local PARTS = { { street }, { otherSide }, { lives, shops }, { garden, dolls }, { visitors }, { around, counter } }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, group in ipairs(PARTS) do
  if i % of == tonumber(first) then
    for _, part in ipairs(group) do parts[#parts + 1] = part end
  end
end
return Kit.run("route40_home", parts)
