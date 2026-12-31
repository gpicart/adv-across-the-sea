-- More decorations than the game lets: a house and a SECRET BASE with more
-- pieces than sixteen and more dolls than fourteen, all of them there after
-- leaving and after going on with a saved game, and the last ones put and put
-- away by the buttons.  Buying past the old room is in decor_counter.lua.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 DRIVER_SPEED=4 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/many_decor.lua
--
-- SHOT_DIR gets pictures of the rooms and of the lists.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local CeladonHouse = require("mods.adv_across_the_sea.src.CeladonHouse")
local HoennBases = require("mods.adv_across_the_sea.src.HoennBases")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Decor, Box = require("src.core.game3.rse.decoration"), require("src.core.game3.rse.decoration_inventory")
local Base, Screen = require("src.core.game3.rse.secret_base"), require("src.ui.game3.rse.decoration")
local Rse, Objects = require("src.core.game3.rse.init"), require("src.core.game3.objects")
local Choice = require("src.ui.game3.choice")
local HOME, CITY = CeladonHouse.INSIDE, CeladonHouse.MAP
local PRESENT = Homes.vars + Homes.story.vars.CELADON_HOME_PRESENT
local TREE, TREE_NUMBER, OUTSIDE = "EM_SECRET_BASE_TREE1", 161, { "EM_ROUTE119", 7, 20 }
local NAMES = require("src.core.game3.constants").of("emerald").decorations.byName

local function number(name) return assert(NAMES["DECOR_" .. name], name) end
local function list() return Decor.context(Kit.session(), false) end

local function count()
  local all = 0
  for _, id in ipairs(list().items) do all = all + (id ~= 0 and 1 or 0) end
  return all
end

-- How many dolls stand on the floor from line `first` to `last`.
local function dolls(first, last)
  local all = 0
  for _, lid in ipairs(Objects._order) do
    local who = Objects._byId[lid]
    local flag = tonumber(who.def and who.def.flag) or 0
    local isDoll = who.owner == "adv_across_the_sea:dolls" or flag >= 0xAE and flag <= 0xBB
    if isDoll and not who.hidden and who.cellY >= first and who.cellY <= last then all = all + 1 end
  end
  return all
end

local function add(name, x, y)
  local at, id = list(), number(name)
  Kit.check(Box.add(id, Kit.session()), "in the PC: " .. name)
  Decor.record(at, id, x, y)
end

local function clean()
  Box.clear(Kit.session())
  local at = list()
  for i = 1, at.size do at.items[i], at.pos[i] = 0, 0 end
end

local DOLLS = { "PICHU_DOLL", "PIKACHU_DOLL", "MARILL_DOLL", "TOGEPI_DOLL", "CYNDAQUIL_DOLL", "CHIKORITA_DOLL",
  "TOTODILE_DOLL", "JIGGLYPUFF_DOLL", "MEOWTH_DOLL", "CLEFAIRY_DOLL", "DITTO_DOLL" }

local function rowOfDolls(y, from, to)
  for x = from, to do add(DOLLS[(x + y) % #DOLLS + 1], x, y) end
end

local function choose(id)
  local kind = Box.categoryOf(id)
  while Screen.actionCursor ~= 0 do Kit.tap("up", 8) end
  Kit.tap("a", 12)
  for _ = 1, 9 do
    if Screen.catCursor == kind then break end
    Kit.tap("down", 8)
  end
  Kit.shot("many-kinds")
  Kit.tap("a", 12)
  Kit.shot("many-list")
  local inBase, inRoom = Decor.inUse(Kit.session(), kind)
  for i, each in ipairs(Box.inventories(Kit.session())[kind]) do
    if each == id and not inBase[i] and not inRoom[i] then
      Screen.scroll, Screen.row = i - 1, 0
      return
    end
  end
  error("none free in the PC: " .. id)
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

local function put(id, x, y)
  choose(id)
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "place" end, 300)
  Kit.equal(Screen.state, "place", "there is room for one more")
  moveTo(x, y)
  Kit.press("a", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 60)
  Kit.waitFor(function() return Screen.state == "items" end, 400)
  Kit.press("b", function() return Screen.state == "actions" end, 30)
end

local function putAway(x, y)
  while Screen.actionCursor ~= 1 do Kit.tap("down", 8) end
  Kit.tap("a", 5)
  Kit.waitFor(function() return Screen.state == "putaway" end, 300)
  moveTo(x, y)
  Kit.press("a", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 120)
end

local function openScreen()
  Screen.open({ session = Kit.session(), recordSecretBaseVisit = false })
  U.wait(30)
end

-- Around whatever `again()` does, which leaves the player in the same room.
local function stays(name, pieces, first, last, again)
  local seen = dolls(first, last)
  again()
  Kit.equal(count() .. " " .. dolls(first, last), pieces .. " " .. seen, name)
end

local function house()
  M.Flags.setVar(M.Space.store, nil, PRESENT, 1)
  Kit.go(HOME, 6, 6, "up")
  clean()
  for y = 4, 5 do rowOfDolls(y, 0, 12) end
  for i, name in ipairs({ "RED_PLANT", "TROPICAL_PLANT", "PRETTY_FLOWERS", "COLORFUL_PLANT" }) do
    add(name, i + 7, 8)
  end
  Kit.go(CITY, 53, 12, "down")
  Kit.go(HOME, 6, 6, "down")
  Kit.equal(count() .. " " .. dolls(4, 5), "30 26", "thirty pieces, and every doll is seen")
  Kit.shot("many-house")
  stays("after going on with the game", 30, 4, 5, function() Kit.saveAndContinue() U.wait(60) end)
  Box.add(number("TREECKO_DOLL"), Kit.session())
  openScreen()
  put(number("TREECKO_DOLL"), 6, 7)
  Kit.equal(count() .. " " .. dolls(4, 7), "31 27", "one more by the buttons")
  Kit.shot("many-one-more")
  putAway(6, 7)
  Kit.equal(count() .. " " .. dolls(4, 7), "30 26", "and it is put away")
  Kit.press("a", function() return Screen.state == "putaway" end, 40)
  Kit.waitFor(function() return Screen.mode.blink < 5 end, 60)
  Kit.check(not Screen.mode.hideCursor and not Screen.mode.avatarDX, "the cursor is there for the next one")
  Kit.shot("many-cursor")
  moveTo(12, 5)
  Kit.press("a", function() return Screen.state == "yesno" end, 40)
  Kit.tap("a", 120)
  Kit.equal(count() .. " " .. dolls(4, 7), "29 25", "and so is another")
end

local function enterBase()
  Kit.go(unpack(OUTSIDE))
  U.wait(60)
  Base._curId = TREE_NUMBER
  Base.startScript("SecretBase_EventScript_InitSecretBase")
  Kit.waitFor(function() return M.Map.current == TREE end, 600)
  Kit.press("a", function() return Choice.isOpen() end, 60)
  Kit.tap("a", 200)
  Kit.finish()
end

local function goIn(x, y)
  Rse.setVar("VAR_SECRET_BASE_INITIALIZED", 0, Kit.session())
  Kit.go(TREE, x, y, "down")
  Kit.finish()
  U.wait(30)
end

local function base()
  enterBase()
  Kit.check(M.Map.current:find(HoennBases.HOME), "in a base")
  clean()
  for i, name in ipairs({ "SURF_MAT", "THUNDER_MAT", "FIRE_BLAST_MAT" }) do
    local x = 3 * i -- its middle: the corners of a round mat hold nothing
    add(name, x - 1, 6)
    rowOfDolls(5, x - 1, x + 1)
    rowOfDolls(4, x, x)
    rowOfDolls(6, x, x)
  end
  goIn(1, 7)
  Kit.equal(count() .. " " .. dolls(4, 6), "18 15", "eighteen pieces, and fifteen dolls on the mats")
  Kit.shot("many-base")
  stays("after leaving", 18, 4, 6, function() Kit.go(unpack(OUTSIDE)) goIn(1, 7) end)
  stays("after going on with the game", 18, 4, 6, function() Kit.saveAndContinue() U.wait(60) end)
  openScreen()
  putAway(10, 5)
  Kit.equal(count() .. " " .. dolls(4, 6), "17 14", "one is put away")
end

local PARTS = { house, base }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("many_decor", parts)
