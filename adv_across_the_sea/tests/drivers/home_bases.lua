-- Hoenn's SECRET BASES as a home, by the buttons: HIRE in their PC, the YARD
-- DOOR bought, hung on the wall and walked through, what cannot be put over it
-- or before it, the yard and its pen, a base left for another, and a game
-- saved in the yard.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=6 DRIVER_SPEED=4 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_bases.lua
--
-- SHOT_DIR gets pictures of the PC, HIRE, the door in hand and the yard.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HoneyPage = require("mods.adv_across_the_sea.src.HoneyPage")
local HirePage = require("mods.adv_across_the_sea.src.HirePage")
local HoennBases = require("mods.adv_across_the_sea.src.HoennBases")
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local HomeYard = require("mods.adv_across_the_sea.src.HomeYard")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local PenPage = require("mods.adv_across_the_sea.src.PenPage")
local PlaceBaseYard = require("mods.adv_across_the_sea.src.PlaceBaseYard")
local Choice = require("src.ui.game3.choice")
local Decor, Base = require("src.core.game3.rse.decoration"), require("src.core.game3.rse.secret_base")
local Rse = require("src.core.game3.rse.init")
local Box = require("src.core.game3.rse.decoration_inventory")
local Screen = require("src.ui.game3.rse.decoration")
local Objects = require("src.core.game3.objects")
local PcMenu = require("src.ui.game3.pc_menu")
local HOUSE, HOUSE_YARD_MAP, HOUSE_YARD = CeladonHouse.INSIDE, Homes.places[2].id, Homes.places[2].yard
local TREE, RED = "EM_SECRET_BASE_TREE1", "EM_SECRET_BASE_RED_CAVE1"
local NUMBER = { [TREE] = 161, [RED] = 1 }
local SPECIES = require("src.core.game3.constants").of("emerald").species.byName
local OUTSIDE, YARD = { "EM_ROUTE119", 7, 20 }, HoennBases.YARD
local DOOR, MONEY = { x = 6, y = 0 }, 50000
local hire, sign, tree, labels

local open = HirePage.open
function HirePage.open(self, ...)
  hire = self
  return open(self, ...)
end
local openTree = HoneyPage.open
function HoneyPage.open(self, ...)
  tree = self
  return openTree(self, ...)
end
local openSign = PenPage.open
function PenPage.open(self, ...)
  sign = self
  return openSign(self, ...)
end

local function settle()
  Kit.waitFor(function() return not M.Warp._busy end, 600)
  U.wait(40)
end

-- A new base, by the game's own scripts from outdoors: it asks whether this
-- will be the one.
local function enter(map)
  Kit.go(unpack(OUTSIDE))
  settle()
  Base._curId = NUMBER[map]
  Base.startScript("SecretBase_EventScript_InitSecretBase")
  Kit.waitFor(function() return M.Map.current == map end, 600)
  Kit.press("a", function() return Choice.isOpen() end, 60)
  Kit.tap("a", 200)
  settle()
  Kit.finish()
end

local function stand(x, y, way)
  Rse.setVar("VAR_SECRET_BASE_INITIALIZED", 0, Kit.session()) -- as the game's way in, that keeps the PC
  Kit.go(M.Map.current, x, y, way)
  Kit.finish()
end

-- Beside the PC of the base, and into HIRE.
local function pc()
  local x, y = Base.findMetatile(Base.fieldGrid(), Base.metatile("METATILE_SecretBase_PC"))
  if Kit.where() ~= ("%s %d,%d"):format(M.Map.current, x, y + 1) then stand(x, y + 1, "up") end
  Kit.tap("a", 40)
  Kit.press("a", Choice.isOpen, 40)
  U.wait(20)
end

local function openHire(shot)
  pc()
  if shot then Kit.shot(shot) end
  labels = Choice.options
  Kit.tap("down", 10)
  Kit.tap("down", 10)
  Kit.tap("a", 40)
  Kit.check(hire and hire.isOpen, "HIRE opens")
end

local function to(name)
  while (hire.list[hire.cursor] or {}).name ~= name do Kit.tap("down", 10) end
end

local function leaveHire()
  Kit.press("b", function() return not hire.isOpen end, 60)
  Kit.finish()
end

local function moveTo(x, y)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  for _ = 1, 80 do
    local at = Screen.mode
    local dir = at.x < x and "right" or at.x > x and "left" or at.y < y and "down" or at.y > y and "up"
    if not dir then return end
    U.hold(Kit.game, dir, 1)
    U.wait(9)
  end
end

-- What is in hand is put there; whether it could be.
local function put(x, y, shot)
  moveTo(x, y)
  U.wait(10)
  if shot then Kit.shot(shot) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "yesno" or Screen.state == "wait_press" end, 400)
  local fits = Screen.state == "yesno"
  if shot then Kit.shot(shot .. "-asked") end
  Kit.tap("a", 30)
  if fits then Kit.waitFor(function() return not Screen.isOpen() end, 300) end
  U.wait(40)
  return fits
end

-- Bought and hung on the wall.
local function getDoor(x, y)
  Kit.session().money = MONEY
  openHire()
  to("YARD DOOR")
  for _ = 1, 3 do Kit.tap("a", 25) end
  Kit.check(put(x, y), "the door is on the wall")
  leaveHire()
end

local function walk(way, axis, cell)
  for _ = 1, 20 do
    if M.Player[axis] == cell then return end
    U.hold(Kit.game, way, 1)
    U.wait(20)
  end
end

local function walkThrough()
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == YARD end, 400)
  settle()
end

local function goThrough(x, y)
  stand(x, y + 1, "up")
  walkThrough()
end

local function goBack(map)
  U.hold(Kit.game, "down", 20)
  Kit.waitFor(function() return M.Map.current == map end, 400)
  settle()
end

local function seen(id)
  local number = Homes.flags + Homes.story.flags[HomeClerks.flag(HoennBases.HOME, id)]
  for _, lid in ipairs(Objects._order) do
    local who = Objects._byId[lid]
    if who.def and tonumber(who.def.flag) == number and not who.hidden then return who.cellX .. "," .. who.cellY end
  end
  return "none"
end

local function buysAndGoes()
  enter(TREE)
  Kit.equal(M.Map.current .. " " .. seen("door") .. " " .. seen("shop"), TREE .. " none none", "a new base")
  Kit.session().money = MONEY
  openHire("base-pc")
  Kit.equal(table.concat(labels, ","), "DECORATION,PACK UP,HIRE,EXIT", "the lines of its PC")
  Kit.shot("base-hire")
  to("GARDEN")
  Kit.tap("a", 20)
  Kit.check(hire.said and hire.said.text:find("YARD DOOR comes first"), "the yard waits for its door")
  Kit.tap("a", 20)
  to("YARD DOOR")
  Kit.tap("a", 20)
  Kit.shot("base-ask")
  Kit.tap("a", 20)
  Kit.equal(Kit.session().money, MONEY - 10000, "paid")
  Kit.shot("base-thanks")
  Kit.tap("a", 5)
  Kit.check(not put(5, 3, "base-floor"), "not on the floor")
  Kit.check(put(DOOR.x, DOOR.y, "base-hand"), "on the wall")
  Kit.check(hire.isOpen, "back to HIRE")
  Kit.shot("base-in-place")
  leaveHire()
  Kit.equal(seen("door"), "6,0", "it is there")
  Kit.shot("base-door")
  walk("right", "cellX", DOOR.x)
  walk("up", "cellY", DOOR.y + 1)
  Kit.equal(Kit.where(), TREE .. " 6,1", "before the door, on the first visit")
  walkThrough()
  Kit.equal(Kit.where(), YARD .. " 13,23", "to the yard")
  Kit.shot("base-yard-mat")
  Kit.step("up")
  Kit.shot("base-yard-off-mat")
  Kit.step("down")
  goBack(TREE)
  Kit.equal(Kit.where(), TREE .. " 6,1", "and back before the door")
  Kit.shot("base-back")
  Kit.check(Base.findMetatile(Base.fieldGrid(), Base.metatile("METATILE_SecretBase_PC")), "the PC is still there")
  local out = Kit.game.data.maps[TREE].warps[1]
  Kit.equal(Kit.session().dynamicWarp.map, OUTSIDE[1], "the way out is the same")
  Kit.shot("base-way-out")
  walk("down", "cellY", out.y - 1)
  walk("left", "cellX", out.x)
  walk("down", "cellY", out.y)
  U.hold(Kit.game, "down", 20)
  Kit.waitFor(function() return M.Map.current == OUTSIDE[1] end, 300)
  Kit.equal(M.Map.current, OUTSIDE[1], "and out")
end

local function pieceNamed(name)
  for id = 1, Decor.NUM_DECORATIONS do
    if Box.info(id).name == name then return id end
  end
  error(name)
end

local function rules()
  enter(TREE)
  getDoor(DOOR.x, DOOR.y)
  local grid, x, y = Base.fieldGrid(), DOOR.x, DOOR.y
  stand(3, 6, "up")
  local function fits(name, column, line)
    return Decor.canPlace(grid, { x = column, y = line, initialX = 3, initialY = 6 }, pieceNamed(name))
  end
  Kit.check(not fits("BALL POSTER", x, y), "no poster over it")
  Kit.check(fits("BALL POSTER", x + 1, y) and fits("BALL POSTER", x - 1, y), "one at each side")
  Kit.check(not fits("LONG POSTER", x - 1, y) and not fits("LONG POSTER", x, y), "nor half of a wide one")
  Kit.check(fits("LONG POSTER", x + 1, y), "a wide one at its side")
  Kit.check(not fits("SMALL DESK", x, y + 1) and fits("SMALL DESK", x, y + 2), "no desk before it")
  Kit.check(not fits("BIG PLANT", x, y + 1) and not fits("BIG PLANT", x - 1, y + 1), "nor a plant")
  Kit.check(fits("SURF MAT", x, y + 3), "a mat can lie there")
  openHire()
  to("SHOP")
  for _ = 1, 3 do Kit.tap("a", 25) end
  Kit.check(not put(x, y + 1, "base-clerk-door"), "nobody works before it")
  Kit.check(put(x - 2, y + 2), "beside it they do")
  leaveHire()
  Kit.equal(seen("shop"), "4,2", "at work")
  Kit.shot("base-clerk")
  stand(4, 3, "up")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("Welcome home!"), "and sells")
  Kit.finish()
end

local function another()
  enter(TREE)
  getDoor(DOOR.x, DOOR.y)
  pc()
  Kit.tap("down", 10)
  Kit.tap("a", 40)
  Kit.press("a", function() return M.Map.current == OUTSIDE[1] end, 60)
  settle()
  Kit.equal(M.Map.current .. " " .. Base.base(Kit.session(), 0).secretBaseId, OUTSIDE[1] .. " 0", "packed up")
  enter(RED)
  Kit.equal(seen("door"), "none", "the door waits")
  openHire()
  to("YARD DOOR")
  Kit.shot("base-second")
  Kit.tap("a", 25)
  Kit.check(put(4, 0), "up again for nothing")
  leaveHire()
  Kit.equal(Kit.session().money, MONEY - 10000, "paid once")
  goThrough(4, 0)
  Kit.equal(M.Map.current, YARD, "to the same yard")
  goBack(RED)
  Kit.equal(Kit.where(), RED .. " 4,1", "and back to the new base")
  Kit.shot("base-red")
  openHire()
  to("YARD DOOR")
  Kit.tap("a", 25)
  Kit.shot("base-manage")
  Kit.tap("down", 10)
  Kit.tap("a", 25)
  Kit.shot("base-down")
  Kit.tap("a", 25)
  leaveHire()
  Kit.equal(seen("door"), "none", "taken down")
  stand(4, 1, "up")
  Kit.check(not Kit.step("up"), "a wall again")
end

-- With who came to the pen, and back in it.
local function fights()
  M.Party.giveMon(Kit.session(), SPECIES.SPECIES_MEWTWO, 80)
  local spot
  for i, at in ipairs(PlaceBaseYard.yard.pen.spots) do
    if Objects.at(at[1], at[2]) then spot = spot or i end
  end
  Kit.check(spot, "somebody came")
  local at = PlaceBaseYard.yard.pen.spots[spot]
  stand(at[1], at[2] + 1, "up")
  Kit.shot("base-yard-pen")
  Kit.tap("a", 10)
  Kit.check(Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400), "a battle")
  U.wait(60)
  Kit.shot("base-yard-battle")
  Kit.press("a", function() return not M.Battle.isActive() end, 600)
  U.wait(60)
  Kit.finish()
  Kit.equal(M.Map.current, YARD, "back in the yard")
  Kit.shot("base-yard-after")
end

local function yard()
  enter(TREE)
  getDoor(DOOR.x, DOOR.y)
  openHire()
  Kit.session().money = 90000
  for _, name in ipairs({ "GARDEN", "GARDENER", "PEN 1" }) do
    to(name)
    for _ = 1, 3 do Kit.tap("a", 25) end
  end
  leaveHire()
  goThrough(DOOR.x, DOOR.y)
  stand(14, 16, "up")
  Kit.shot("base-yard")
  stand(10, 17, "up")
  Kit.shot("base-yard-west")
  stand(20, 15, "up")
  Kit.shot("base-yard-east")
  local function talk(x, y, way, words)
    stand(x, y, way)
    Kit.said = {}
    Kit.tap("a", 60)
    Kit.check(Kit.wasSaid(words), words)
    Kit.shot("base-yard-" .. x .. "-" .. y)
    Kit.finish()
  end
  talk(18, 10, "left", "I water every bed")
  local money = Kit.session().money
  stand(5, 9, "up")
  Kit.tap("a", 60)
  Kit.check(tree and tree.isOpen, "the tree takes HONEY")
  Kit.shot("base-yard-honey")
  Kit.press("a", function() return not tree.isOpen end, 60)
  Kit.equal(tree.tree.rows[1].name .. Kit.session().money, "SWEET" .. money - 300, "SWEET, paid")
  Kit.finish()
  talk(19, 8, "up", "soft")
  stand(11, 14, "up")
  Kit.tap("a", 60)
  Kit.check(sign and sign.isOpen, "the sign opens a page")
  Kit.shot("base-yard-sign")
  Kit.finish()
  fights()
end

local function saves()
  enter(TREE)
  getDoor(DOOR.x, DOOR.y)
  Kit.saveAndContinue()
  Kit.finish()
  Kit.equal(M.Map.current .. " " .. seen("door"), TREE .. " 6,0", "saved in the base")
  goThrough(DOOR.x, DOOR.y)
  Kit.saveAndContinue()
  Kit.finish()
  Kit.equal(Kit.where(), YARD .. " 13,23", "saved in the yard")
  Kit.shot("base-yard-continued")
  goBack(TREE)
  Kit.equal(Kit.where(), TREE .. " 6,1", "its mat knows the way")
  Kit.equal(Kit.session().dynamicWarp.map, OUTSIDE[1], "and the base its own")
end

-- By the PC of Celadon's house.
local function openHouse()
  Kit.go(HOUSE, 8, 3, "up")
  Kit.finish()
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
  while PcMenu._rootEntries()[PcMenu.cursor].id ~= "hire" do Kit.tap("down", 12) end
  Kit.tap("a", 30)
end

local function flag(name) return Homes.flags + Homes.story.flags[name] end

-- What is paid in one home is paid in all: also what a house had by itself.
local function shares()
  M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT, 1)
  Kit.setFlag(flag(CeladonHouse.SOLD))
  Kit.setFlag(flag(HomeYard.flag(HOUSE_YARD, "GARDENER")))
  enter(TREE)
  getDoor(DOOR.x, DOOR.y)
  openHire()
  to("SHOP")
  for _ = 1, 3 do Kit.tap("a", 25) end
  Kit.check(put(DOOR.x - 2, 2), "SHOP in the base")
  to("GARDENER")
  Kit.shot("base-shared")
  Kit.equal(hire:row(hire.list[hire.cursor]).price, "DONE", "the house's GARDENER is the base's too")
  to("GARDEN")
  for _ = 1, 3 do Kit.tap("a", 25) end
  leaveHire()
  local money = Kit.session().money
  goThrough(DOOR.x, DOOR.y)
  stand(18, 10, "left")
  Kit.tap("a", 60)
  Kit.check(Kit.wasSaid("I water every bed"), "who is in the yard")
  Kit.finish()
  openHouse()
  to("SHOP")
  Kit.shot("base-house-hire")
  Kit.equal(hire:row(hire.list[hire.cursor]).price, "OFF", "hired, and with no place in the house")
  Kit.tap("a", 20)
  Kit.check(put(4, 5), "put there")
  to("GARDEN")
  Kit.equal(hire:row(hire.list[hire.cursor]).price, "DONE", "GARDEN is the house's too")
  Kit.press("b", function() return not PcMenu.open end, 60)
  Kit.finish()
  Kit.equal(Kit.session().money, money, "for nothing")
  Kit.go(HOUSE_YARD_MAP, 11, 14, "up")
  Kit.check(Kit.flag(flag(HomeYard.flag(HOUSE_YARD, "GARDEN"))), "with its beds cleared")
  Kit.shot("base-house-yard")
end

local PARTS = { buysAndGoes, rules, another, yard, saves, shares }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_bases", parts)
