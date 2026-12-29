-- The clerks of the house of Celadon City, by the buttons: hired from its PC
-- with and without money, put in the room, moved, sent away and put away with
-- DECORATE; what SHOP sells with no badge and with all; CHEAP IMPROVEMENTS; and
-- who works there after leaving and after going on with a saved game.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=6 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_clerks.lua
--
-- SHOT_DIR gets pictures of the PC, HIRE, the clerk in hand and at work.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local ClerkShop = require("mods.adv_across_the_sea.src.ClerkShop")
local HirePage = require("mods.adv_across_the_sea.src.HirePage")
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local HomeWorks = require("mods.adv_across_the_sea.src.HomeWorks")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Decor, Box = require("src.core.game3.rse.decoration"), require("src.core.game3.rse.decoration_inventory")
local Screen, PcMenu = require("src.ui.game3.rse.decoration"), require("src.ui.game3.pc_menu")
local Objects, shop = require("src.core.game3.objects"), require("src.ui.game3.shop_menu")
local CITY, HOME, DOOR = CeladonHouse.MAP, CeladonHouse.INSIDE, CeladonHouse.DOOR
local PRESENT = Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT
local HIDDEN = Homes.flags + Homes.story.flags[HomeClerks.flag(HOME, "shop")]
local PRICE, MONEY, DESK = 5000, 12000, 4
local page

-- The page is the mod's own: it is caught when it is opened.
local open = HirePage.open
function HirePage.open(self, ...)
  page = self
  return open(self, ...)
end

local function visited()
  M.Flags.setVar(M.Space.store, nil, PRESENT, 1)
  Kit.setFlag(Homes.flags + Homes.story.flags[CeladonHouse.SOLD])
end

local function openPc(id)
  Kit.go(HOME, 8, 3, "up")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  local rows = PcMenu._rootEntries()
  while rows[PcMenu.cursor].id ~= id do Kit.tap("down", 12) end
  U.wait(20)
  Kit.shot("clerk-pc-" .. id)
  Kit.tap("a", 30)
end

local function leave()
  Kit.press("b", function() return PcMenu.open and PcMenu.mode == "root" end, 60)
  Kit.press("b", function() return not PcMenu.open end, 30)
  Kit.finish()
  U.wait(30)
end

local function moveTo(x, y)
  for _ = 1, 80 do
    local at = Screen.mode
    local dir = at.x < x and "right" or at.x > x and "left" or at.y < y and "down" or at.y > y and "up"
    if not dir then return end
    U.hold(Kit.game, dir, 1)
    U.wait(9)
  end
end

-- With the clerk in hand; whether they could stand there.
local function put(x, y, shot)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  moveTo(x, y)
  Kit.waitFor(function() return Screen.mode.blink < 5 end, 60)
  if shot then Kit.shot(shot) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "yesno" or Screen.state == "wait_press" end, 400)
  local fits = Screen.state == "yesno"
  if shot then Kit.shot(shot .. "-asked") end
  Kit.tap("a", 30)
  Kit.check(not Screen.isOpen() or not (Screen.msg and Screen.msg.text:find("ecoration")), "words for a person")
  if fits then Kit.waitFor(function() return not Screen.isOpen() end, 300) end
  U.wait(40)
  return fits
end

local function clerk()
  for _, lid in ipairs(Objects._order) do
    local who = Objects._byId[lid]
    if who.def and tonumber(who.def.flag) == HIDDEN and not who.hidden then return who.cellX .. "," .. who.cellY end
  end
  return "nobody"
end

local function outAndIn()
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "down")
  Kit.go(HOME, 6, 6, "down")
end

-- `row`: which one of HIRE, from 0.
local function hires(x, y, row)
  openPc("hire")
  for _ = 1, row or 0 do Kit.tap("down", 12) end
  if row then Kit.shot("clerk-row-" .. row) end
  Kit.tap("a", 20)
  if row then Kit.shot("clerk-ask-" .. row) end
  Kit.tap("a", 20)
  Kit.tap("a", 20)
  Kit.check(put(x, y), "the clerk is put down")
  leave()
end

local function hire()
  visited()
  Kit.session().money = PRICE - 1
  Kit.go(HOME, 6, 6, "up")
  Kit.equal(clerk(), "nobody", "nobody works there yet")
  openPc("hire")
  Kit.shot("clerk-poor")
  Kit.tap("a", 20)
  Kit.check(page.said and page.said.text:find("enough money"), "without the money")
  Kit.tap("a", 20)
  Kit.session().money = MONEY
  U.wait(4)
  Kit.shot("clerk-hire")
  Kit.tap("a", 20)
  Kit.shot("clerk-ask")
  Kit.tap("right", 10)
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money, MONEY, "NO")
  Kit.tap("a", 20)
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money, MONEY - PRICE, "YES pays")
  Kit.shot("clerk-thanks")
  Kit.tap("a", 5)
  Kit.check(not put(6, 8, "clerk-door"), "not in the way out")
  Kit.check(put(4, 5, "clerk-hand"), "on the floor")
  Kit.check(page.isOpen, "back to HIRE")
  Kit.shot("clerk-hired")
  leave()
  Kit.equal(clerk(), "4,5", "at work")
  Kit.shot("clerk-room")
end

local function winAll()
  local badge = M.Space.store and require("src.core.game3.constants").of("firered").flags.byName.FLAG_BADGE01_GET
  local first = require("mods.adv_across_the_sea.src.Regions")[1].flags + badge
  for i = 0, 7 do Kit.setFlag(first + i) end
end

local function buys()
  visited()
  Kit.session().money = MONEY
  hires(4, 5)
  Kit.go(HOME, 4, 6, "up")
  Kit.tap("a", 30)
  Kit.shot("clerk-talk")
  Kit.press("a", function() return shop.isOpen() end, 20)
  U.wait(30)
  Kit.tap("a", 40)
  Kit.equal(#shop._items, #ClerkShop.STOCK[0], "with no badge")
  Kit.shot("clerk-shop")
  Kit.press("b", function() return not shop.isOpen() end, 30)
  Kit.finish()
  winAll()
  outAndIn()
  Kit.go(HOME, 4, 6, "up")
  Kit.tap("a", 30)
  Kit.press("a", function() return shop.isOpen() end, 20)
  U.wait(30)
  Kit.tap("a", 40)
  Kit.equal(#shop._items, 22, "with the eight")
  Kit.shot("clerk-shop-all")
end

local function stays()
  visited()
  Kit.session().money = MONEY
  hires(4, 5)
  outAndIn()
  Kit.equal(clerk(), "4,5", "there on coming back")
  Kit.saveAndContinue()
  U.wait(60)
  Kit.equal(clerk(), "4,5", "and after going on with the game")
  Kit.shot("clerk-continued")
  Kit.go(HOME, 4, 7, "up")
  Kit.step("up")
  Kit.step("up")
  Kit.equal(Kit.where(), HOME .. " 4,6", "nobody walks through them")
  openPc("hire")
  Kit.tap("a", 20)
  Kit.shot("clerk-manage")
  Kit.tap("a", 20)
  Kit.check(put(9, 6), "moved")
  Kit.equal(clerk(), "9,6", "to their new place")
  Kit.tap("a", 20)
  Kit.tap("right", 10)
  Kit.tap("a", 20)
  Kit.equal(clerk(), "nobody", "sent away")
  Kit.tap("a", 20)
  Kit.tap("a", 20)
  Kit.check(put(9, 6), "and called again, for nothing")
  Kit.equal(Kit.session().money, MONEY - PRICE, "paid once")
  leave()
end

-- DECORATE and the clerk in the same room.
local function decorates()
  visited()
  Kit.session().money = MONEY
  hires(4, 5)
  Box.clear(Kit.session())
  Box.add(DESK, Kit.session())
  openPc("decorate")
  Kit.tap("a", 12)
  Kit.tap("a", 12)
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  moveTo(3, 5)
  Kit.press("a", function() return Screen.state == "wait_press" or Screen.state == "yesno" end, 60)
  Kit.equal(Screen.state, "wait_press", "no table on a clerk")
  Kit.tap("a", 20)
  Kit.press("b", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 60)
  Kit.press("b", function() return Screen.state == "actions" end, 60)
  Kit.equal(clerk(), "4,5", "the clerk is still there")
  while Screen.actionCursor ~= 1 do Kit.tap("down", 8) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "putaway" end, 300)
  moveTo(4, 5)
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "yesno" end, 300)
  Kit.check(Screen.msg.text:find("SHOP"), "words for a person")
  Kit.shot("clerk-putaway")
  Kit.tap("a", 120)
  Kit.equal(clerk(), "nobody", "put away")
  Kit.shot("clerk-away")
  Kit.press("a", function() return Screen.state == "putaway" end, 40)
  Kit.press("b", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 60)
  Kit.press("b", function() return not Screen.isOpen() end, 60)
  leave()
  Kit.equal(Box.count(Kit.session()) .. " " .. (Decor.hasInUse(Decor.context(Kit.session(), false)) and "" or "none"),
    "1 none", "the clerk is no decoration")
  outAndIn()
  Kit.equal(clerk(), "nobody", "nor on coming back")
end

-- CHEAP IMPROVEMENTS, by its row of OPTIONS.
local function cheap()
  visited()
  local class, options = require("mods.adv_across_the_sea.src.RegionOptions"), nil
  local pair, start = class.pair, require("src.ui.game3.start_menu")
  function class.pair(self, row)
    options = self
    return pair(self, row)
  end
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
  class.pair = pair
  for _, row in ipairs(options.ROWS) do
    if row.key == "cheapImprovements" then options:step(row, 1) end
  end
  Kit.session().money = MONEY
  hires(4, 5)
  Kit.equal(Kit.session().money, MONEY - 100, "CHEAP IMPROVEMENTS")
  Kit.equal(clerk(), "4,5", "and they work as well")
end

-- Those of Advance Items, Movesets and Learning, with no badge and with eight.
-- What opens when each is spoken to, and where they stand.
local LENT = { { "items", 2, 6 }, { "tms", 4, 6 }, { "tutor", 8, 6 }, { "trainer", 10, 6 } }

local function speak(who)
  Kit.go(HOME, who[2], who[3] + 1, "up")
  Kit.tap("a", 60)
end

local function staff()
  for i, who in ipairs(LENT) do hires(who[2], who[3], i) end
  Kit.equal(Kit.session().money, 100, "each one paid")
  outAndIn()
  Kit.shot("clerks-all")
  openPc("hire")
  Kit.equal(#page.list, #HomeClerks.LIST + #HomeWorks.LIST, "five clerks and the works")
  Kit.tap("up", 20)
  Kit.equal(page:view().above, #page.list - 5, "a list longer than the page")
  Kit.shot("clerks-last")
  leave()
end

local function lends()
  visited()
  Kit.session().money = 32600
  if not Kit.game.mods.exports.adv_learn then
    openPc("hire")
    Kit.equal(#page.list, 1 + #HomeWorks.LIST, "only SHOP, and the works of the yard, without the other mods")
    return leave()
  end
  local Choice, Message = require("src.ui.game3.choice"), require("src.ui.game3.message")
  staff()
  for _, who in ipairs(LENT) do
    speak(who)
    U.wait(200)
    Kit.shot("clerk-waits-" .. who[1])
    if who[1] ~= "tutor" then
      Kit.press("a", function() return not Message.open end, 30)
      Kit.check(not Choice.isOpen() and not shop.isOpen(), who[1] .. " has nothing yet")
    end
    Kit.press("b", function() return not Message.open and not Choice.isOpen() end, 40)
    Kit.finish()
  end
  winAll()
  outAndIn()
  for _, who in ipairs(LENT) do
    speak(who)
    Kit.press("a", function() return Choice.isOpen() or shop.isOpen() end, 30)
    U.wait(30)
    Kit.check(Choice.isOpen() or shop.isOpen(), who[1] .. " at work")
    Kit.shot("clerk-works-" .. who[1])
    Kit.press("b", function() return not Message.open and not Choice.isOpen() and not shop.isOpen() end, 60)
    Kit.finish()
  end
end

local PARTS = { hire, buys, stays, decorates, cheap, lends }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_clerks", parts)
