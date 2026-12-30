-- Decorating the house of Celadon City: the present of the first visit, a
-- piece of each kind put from the PC, by the buttons, what is stepped on, and
-- all of it there after leaving and after going on with a saved game.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=5 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_decor.lua
--
-- SHOT_DIR gets pictures of all of it.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Decor, Box = require("src.core.game3.rse.decoration"), require("src.core.game3.rse.decoration_inventory")
local Base, Screen = require("src.core.game3.rse.secret_base"), require("src.ui.game3.rse.decoration")
local PcMenu, Objects = require("src.ui.game3.pc_menu"), require("src.core.game3.objects")
local CITY, HOME, DOOR = CeladonHouse.MAP, CeladonHouse.INSIDE, CeladonHouse.DOOR
local SOLD = Homes.flags + Homes.story.flags[CeladonHouse.SOLD]
local PRESENT = Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT
local CAVE = "EM_SECRET_BASE_RED_CAVE1"
local DESK, CUSHION, DOLL = 4, 101, 77
local NAMES = require("src.core.game3.constants").of("emerald").decorations.byName

local function number(name) return assert(NAMES["DECOR_" .. name], name) end
local function list() return Decor.context(Kit.session(), false) end
local function visited() M.Flags.setVar(M.Space.store, nil, PRESENT, 1) end

local function walk(dir, x, y)
  for _ = 1, 12 do
    if M.Player.cellX == x and M.Player.cellY == y then return end
    Kit.tap(dir, 24)
  end
end

local function count()
  local stand = 0
  for _, id in ipairs(list().items) do stand = stand + (id ~= 0 and 1 or 0) end
  return stand
end

local function openPc()
  Kit.go(HOME, 8, 3, "up")
  Kit.tap("a", 60)
  Kit.press("a", function() return PcMenu.open end, 20)
  U.wait(60)
end

-- From the PC's rows to Emerald's screen.
local function decorate()
  openPc()
  local rows = PcMenu._rootEntries()
  while rows[PcMenu.cursor].id ~= "decorate" do Kit.tap("down", 12) end
  Kit.shot("decor-pc")
  Kit.tap("a", 30)
  Kit.check(Screen.isOpen(), "DECORATE opens Emerald's screen")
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

local function toItems(id)
  local kind = Box.categoryOf(id)
  Kit.press("b", function() return Screen.state == "actions" end, 30)
  while Screen.actionCursor ~= 0 do Kit.tap("up", 8) end
  Kit.tap("a", 12)
  for _ = 1, 9 do
    if Screen.catCursor == kind then break end
    Kit.tap("down", 8)
  end
  Kit.tap("a", 12)
  for i, each in ipairs(Box.inventories(Kit.session())[kind]) do
    if each == id then
      Screen.scroll, Screen.row = 0, i - 1
      return
    end
  end
  error("not in the PC: " .. id)
end

-- Whether it could be put there.
local function put(id, x, y, shot)
  toItems(id)
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  moveTo(x, y)
  Kit.waitFor(function() return Screen.mode.blink < 5 end, 60)
  if shot then Kit.shot(shot) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "yesno" or Screen.state == "wait_press" end, 400)
  local fits = Screen.state == "yesno"
  Kit.tap("a", 60)
  if not fits then
    Kit.press("b", function() return Screen.state == "yesno" end, 40)
    Kit.tap("a", 60)
  end
  Kit.waitFor(function() return Screen.state == "items" end, 400)
  return fits
end

-- Out of the screen and of the PC.
local function leave()
  Kit.press("b", function() return not Screen.isOpen() end, 60)
  U.wait(20)
  Kit.check(PcMenu.open and PcMenu.mode == "root", "back to the PC")
  Kit.press("b", function() return not PcMenu.open end, 30)
  Kit.finish()
  U.wait(30)
end

local function dolls()
  local seen = {}
  for _, lid in ipairs(Objects._order) do
    local who = Objects._byId[lid]
    local flag = tonumber(who.def and who.def.flag) or 0
    if flag >= 0xAE and flag <= 0xBB and not who.hidden then seen[#seen + 1] = who.cellX .. "," .. who.cellY end
  end
  table.sort(seen)
  return table.concat(seen, " ")
end

local function outAndIn()
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "down")
  Kit.go(HOME, 6, 6, "down")
end

local function present()
  Kit.setFlag(SOLD)
  Box.clear(Kit.session())
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == HOME end)
  Kit.waitFor(function() return Kit.wasSaid("note by the door") end, 600)
  U.wait(120)
  Kit.shot("decor-note")
  Kit.finish("a")
  Kit.check(Kit.wasSaid("got a table"), "the present")
  for _, id in ipairs({ DESK, CUSHION, DOLL }) do Kit.check(Box.has(id, Kit.session()), "a present: " .. id) end
  Kit.equal(Box.count(Kit.session()), 3, "and no more")
  decorate()
  U.wait(30)
  Kit.shot("decor-screen")
  Kit.check(put(DESK, 3, 6, "decor-desk"), "the table on the floor")
  Kit.check(put(CUSHION, 3, 5), "the cushion on it")
  Kit.check(put(DOLL, 5, 5, "decor-doll"), "and the doll")
  leave()
  Kit.shot("decor-present")
  Kit.equal(dolls(), "3,5 5,5", "both are seen")
  walk("down", 8, 4)
  Kit.equal(Kit.where(), HOME .. " 8,4", "one walks again")
  outAndIn()
  Kit.equal(dolls() .. " " .. count(), "3,5 5,5 3", "all there on coming back, and no second note")
  Kit.shot("decor-back")
  Kit.saveAndContinue()
  U.wait(60)
  Kit.equal(dolls() .. " " .. count(), "3,5 5,5 3", "and after going on with the game")
  Kit.equal(M.Collision.behavior(4, 6) ~= 0, true, "the table is solid stuff")
  Kit.shot("decor-continued")
end

-- What the engine has of each kind, straight to the list.
local function furnish(rows)
  Box.clear(Kit.session())
  local at = list()
  for i = 1, at.size do at.items[i], at.pos[i] = 0, 0 end
  for i, row in ipairs(rows) do
    at.items[i], at.pos[i] = number(row[1]), Decor.encodePos(row[2], row[3])
    Box.add(at.items[i], Kit.session())
  end
end

-- Dolls and cushions on the floor, as no base lets them.
local function onFloor()
  visited()
  Kit.go(HOME, 6, 6, "up")
  furnish({ { "PRETTY_DESK", 2, 7 } })
  outAndIn()
  local cushion, doll, big = number("PIKA_CUSHION"), number("PICHU_DOLL"), number("SNORLAX_DOLL")
  for _, id in ipairs({ cushion, doll, big }) do Box.add(id, Kit.session()) end
  decorate()
  Kit.check(put(cushion, 5, 5, "decor-floor"), "a cushion on the floor")
  Kit.check(put(big, 10, 5), "a big doll too")
  Kit.check(not put(doll, 5, 5), "nothing on somebody else")
  Kit.check(not put(doll, 8, 3), "nor before the PC")
  Kit.check(put(doll, 3, 6), "and on a desk as ever")
  leave()
  Kit.shot("decor-floor-all")
  Kit.equal(dolls(), "10,5 3,6 5,5", "the three are seen")
  Kit.go(HOME, 5, 4, "down")
  Kit.step("down")
  Kit.equal(Kit.where(), HOME .. " 5,4", "nobody walks through a cushion")
  outAndIn()
  Kit.equal(dolls() .. " " .. count(), "10,5 3,6 5,5 4", "all there on coming back")
  Kit.saveAndContinue()
  U.wait(60)
  Kit.equal(dolls() .. " " .. count(), "10,5 3,6 5,5 4", "and after going on with the game")
  Kit.shot("decor-floor-continued")
  decorate()
  while Screen.actionCursor ~= 1 do Kit.tap("down", 8) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "putaway" end, 300)
  moveTo(5, 5)
  Kit.press("a", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 120)
  Kit.equal(dolls() .. " " .. count(), "10,5 3,6 3", "and one is put away")
end

local LIVING = {
  { "TROPICAL_PLANT", 2, 2 }, { "CUTE_TV", 5, 3 }, { "PIKA_POSTER", 3, 0 }, { "BALL_POSTER", 9, 0 },
  { "PRETTY_DESK", 2, 7 }, { "PRETTY_CHAIR", 1, 6 }, { "PRETTY_CHAIR", 5, 6 }, { "PICHU_DOLL", 3, 6 },
  { "ATTRACT_MAT", 8, 7 }, { "SNORLAX_DOLL", 9, 6 }, { "PRETTY_FLOWERS", 11, 2 }, { "GORGEOUS_PLANT", 11, 8 },
  { "BIG_PLANT", 0, 8 }, { "PIKA_CUSHION", 8, 6 }, { "KISS_POSTER", 10, 1 }, { "RED_PLANT", 10, 2 },
}

local function living()
  visited()
  Kit.go(HOME, 6, 7, "up")
  furnish(LIVING)
  outAndIn()
  Kit.shot("decor-living")
  Kit.equal(count(), 16, "sixteen pieces")
  openPc()
  Kit.press("b", function() return not PcMenu.open end, 30)
  Kit.finish()
  decorate()
  Kit.check(not Decor.hasSpace(list()), "no room for more")
  while Screen.actionCursor ~= 1 do Kit.tap("down", 8) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "putaway" end, 300)
  moveTo(3, 7)
  Kit.shot("decor-hand")
  moveTo(2, 7)
  Kit.press("a", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 120)
  Kit.equal(count(), 14, "the table is put away, with the doll on it")
  Kit.press("a", function() return Screen.state == "putaway" end, 40)
  Kit.press("b", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 60)
  leave()
  Kit.shot("decor-less")
  Kit.equal(M.Collision.behavior(3, 6), 0, "and the floor is floor")
end

local TOYS = { { "RED_BALLOON", 4, 5 }, { "MUD_BALL", 5, 5 }, { "C_LOW_NOTE_MAT", 6, 5 }, { "GLITTER_MAT", 7, 5 },
  { "JUMP_MAT", 9, 5 }, { "SPIN_MAT", 10, 5 }, { "RED_TENT", 1, 8 }, { "SLIDE", 11, 8 },
  { "SURF_MAT", 7, 8 }, { "GLASS_ORNAMENT", 2, 2 } }

local function toys()
  visited()
  Kit.go(HOME, 3, 5, "right")
  furnish(TOYS)
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "down")
  Kit.go(HOME, 3, 5, "right")
  Kit.shot("decor-toys")
  local whole = Base.fieldGrid().metatile(4, 5)
  Kit.step("right")
  U.wait(60)
  Kit.equal(Base.fieldGrid().metatile(4, 5) - whole, 3, "the balloon pops")
  Kit.step("right")
  U.wait(60)
  Kit.shot("decor-popped")
  Kit.step("right")
  Kit.step("right")
  U.wait(12)
  Kit.shot("decor-glitter")
  Kit.go(HOME, 11, 9, "up")
  walk("up", 11, 5)
  walk("right", 12, 5)
  Kit.equal(Kit.where(), HOME .. " 12,5", "up the slide")
  Kit.shot("decor-slide")
  walk("down", 12, 8)
  Kit.equal(Kit.where(), HOME .. " 12,8", "and down")
  outAndIn()
  Kit.equal(Base.fieldGrid().metatile(4, 5), whole, "and there it is again")
end

-- One of each, in all the places at once.
local function oneOfEach()
  visited()
  local session = Kit.session()
  Kit.go(HOME, 6, 6, "up")
  furnish({ { "PIKACHU_DOLL", 5, 5 } })
  Box.clear(session)
  Box.add(DOLL, session)
  local base = Base.base(session, 0)
  Kit.check(not Decor.isInPc(session, 6, 1), "what is in the house is not in the PC")
  Kit.go(CITY, DOOR.x, DOOR.y + 1, "down")
  Kit.check(not Decor.isInPc(session, 6, 1), "nor from anywhere else")
  Box.add(DOLL, session)
  Kit.check(Decor.isInPc(session, 6, 2), "another one is")
  base.decorations[1] = DOLL
  Kit.check(not Decor.isInPc(session, 6, 2), "until it is in the SECRET BASE")
  base.decorations[1], base.decorationPositions[1] = DESK, Decor.encodePos(3, 6)
  Kit.go(CAVE, 6, 6, "down")
  Base.initAppearance(true, Base.fieldGrid(), session)
  U.wait(20)
  Kit.shot("decor-cave")
  Kit.equal(Base.fieldGrid().metatile(3, 6), Decor.PRIMARY + Decor.info(DESK).tiles[4], "a base has its own blocks")
  Kit.equal(Decor.context(session, false).items, base.decorations, "and its own list")
  base.decorations[1] = 0
  Kit.check(PcMenu._rootEntries()[3].id ~= "decorate", "and no other PC decorates")
end

local PARTS = { present, living, toys, oneOfEach, onFloor }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_decor", parts)
