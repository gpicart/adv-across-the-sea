-- The mapmaker's map as a KEY ITEM: from the BAG and with SELECT, and what
-- its marks say of each legendary POKéMON as things change.
--
-- It reads what is drawn: with a DRIVER_SPEED over 10 it misses lines.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/legendmap.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal

local MAP = 950
local ARTICUNO, MEWTWO, LATIAS, RAIKOU = 144, 150, 407, 243
local WEATHER, KYOGRE_ROUTE_125 = 0x4037, 11
local FOUGHT_MEWTWO = 0x2000 + 0x2BC
local INIT_ROAMER = 20000 + 0x129

local NAMES = { KANTO = true, JOHTO = true, HOENN = true } -- written on the map itself
local function isOpen() return M.Stack.has("across_the_sea_sheet") end

-- What the map writes on its card, for each mark from the first.
local function read(shot)
  local Font, lines, all = require("src.ui.game3.frlg_font"), {}, {}
  local draw = Font.draw
  function Font.draw(text, ...)
    if text == "KANTO & HOENN" or text == "ACROSS THE SEA" then lines = {}
    elseif not NAMES[text] then lines[#lines + 1] = text end
    return draw(text, ...)
  end
  Kit.U.wait(40)
  local first
  for i = 1, 30 do -- until the first one again
    Kit.U.wait(4)
    local card = table.concat(lines, " ")
    if card == first then break end
    first = first or card
    all[i] = card
    if shot and i <= shot.count then Kit.shot(shot.name .. i) end
    Kit.tap("right", 6)
  end
  Font.draw = draw
  return "|" .. table.concat(all, "|") .. "|", #all
end

local function close()
  Kit.tap("b", 40)
  return check(Kit.waitFor(function() return not isOpen() end), "B closes it")
end

local function select()
  Kit.tap("select", 20)
  return check(Kit.waitFor(isOpen, 120), "SELECT opens it")
end

local function has(cards, text) return check(cards:find("|" .. text .. "|", 1, true), text) end

local function begin()
  M.Party.giveMon(Kit.session(), 25, 60)
  check(M.Bag.add(Kit.session().bag, MAP, 1), "in the BAG")
  Kit.session().registeredItem = MAP
end

local function atFirst()
  Kit.go("EM_LITTLEROOT_TOWN", 10, 10)
  select()
  local cards, count = read({ name = "legendmap-first", count = 12 })
  print(cards)
  check(count >= 12, count .. " marks: twelve, five of Johto's, and Advance Wild's with it")
  if Kit.hasJohto() then
    has(cards, "LUGIA WHIRL ISLANDS")
    has(cards, "HO-OH TIN TOWER, THE ROOF")
    has(cards, "? ? ? BURNED TOWER")
  end
  has(cards, "REGIROCK DESERT RUINS")
  has(cards, "ARTICUNO SEAFOAM ISLANDS")
  has(cards, "MOLTRES MT. EMBER")
  has(cards, "? ? ? TV NEWS AT HOME")
  has(cards, "? ? ? CELIO, ONE ISLAND")
  has(cards, "? ? ? WEATHER INSTITUTE")
  close()
end

local function later()
  local dex = require("src.core.game3.dex")
  dex.setCaught(Kit.session().dex, ARTICUNO)
  M.Space.store.flags[FOUGHT_MEWTWO] = true
  M.Space.store.vars[WEATHER] = KYOGRE_ROUTE_125
  check(require("src.core.game3.roamer").initRse(Kit.session(), false), "LATIAS starts to roam")
  Kit.session().roamer.map = "EM_ROUTE110"
  Kit.go("FR_VIRIDIAN_CITY", 20, 20)
  M.Flags.setVar(M.Space.store, nil, 0x24031, 1)
  require("src.core.game3.scripting.natives").ALLOW["special:" .. INIT_ROAMER]({ pc = { listKey = "kanto:g3:x" } }, {})
  equal(Kit.session().roamer.species, RAIKOU, "RAIKOU too")
  Kit.session().roamer.map = "FR_ROUTE_9"
  select()
  local cards = read({ name = "legendmap-later", count = 12 })
  print(cards)
  has(cards, "ARTICUNO CAUGHT!")
  has(cards, "MEWTWO IT'S GONE FOR GOOD")
  has(cards, "KYOGRE ROUTE 125")
  has(cards, "LATIAS ROUTE 110")
  has(cards, "RAIKOU ROUTE 9")
  close()
  check(LATIAS and MEWTWO and not Kit.busy(), "and the player walks again")
end

local function fromBag()
  Kit.saveAndContinue()
  check(M.Bag.has(Kit.session().bag, MAP, 1), "still there after closing the game")
  local bag = require("src.ui.game3.bag_menu")
  bag.show({ session = Kit.session(), bag = Kit.session().bag })
  Kit.U.wait(60)
  for _ = 1, 6 do
    if bag.currentPocket() == "KEY_ITEMS" then break end
    Kit.tap("right", 40)
  end
  equal(bag.currentPocket(), "KEY_ITEMS", "among the")
  Kit.shot("legendmap-bag")
  Kit.tap("a", 30)
  Kit.tap("a", 30)
  check(Kit.waitFor(isOpen, 120), "USE opens it")
  Kit.U.wait(40)
  Kit.tap("b", 60)
  check(not isOpen() and bag.isOpen(), "and B goes back to the BAG")
  Kit.shot("legendmap-bag-after")
end

return Kit.run("legendmap", { begin, atFirst, later, fromBag })
