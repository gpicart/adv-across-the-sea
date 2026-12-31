-- FREE HM by the buttons: one MAGIKARP that knows none of the moves, with the
-- eight HMs in the bag.  Trees, rocks, boulders, waterfalls and water in each
-- region, without the badge, with OFF and with both; DIVE both ways; FLASH
-- from the party menu of a dark cave, FLY from the POKéPAD's MAP and, with
-- MENU on CLASSIC, from the party menu; and an HM's move
-- that is forgotten.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/free_hm.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local MAGIKARP, PIDGEY, FIRST_HM, LAST_HM, POUND = 129, 16, 339, 346, 1
local MOVES = { "CUT", "FLY", "SURF", "STRENGTH", "FLASH", "ROCK_SMASH", "WATERFALL", "DIVE" }
local SIDES = { { 0, 1, "up" }, { 0, -1, "down" }, { 1, 0, "left" }, { -1, 0, "right" } }
local HOME = { "EM_PETALBURG_CITY", 15, 16 }
local FieldMoves, options

-- An option of two values.
local function choice(key, value)
  for _, row in ipairs(options.ROWS) do
    if row.key == key and options:get(key) ~= value then options:step(row, 1) end
  end
end

local function setOption(on) choice("freeHm", on and "on" or "off") end

-- Of the region the player is in: each has its own.
local function setBadges(on)
  for _, move in ipairs(MOVES) do
    local flag = FieldMoves.badgeFlag(move)
    if flag then Kit.setFlag(flag, on) end
  end
end

-- The mod's own RegionOptions, which its rows of OPTIONS belong to.
local function findOptions()
  local class = require("mods.adv_across_the_sea.src.RegionOptions")
  local pair = class.pair
  function class.pair(self, row)
    options = self
    return pair(self, row)
  end
  local start = require("src.ui.game3.start_menu")
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
  class.pair = pair
end

local function begin()
  FieldMoves = require("src.core.game3.field_moves")
  Kit.go(unpack(HOME))
  Kit.finish()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, MAGIKARP, 12, nil)
  for item = FIRST_HM, LAST_HM do M.Bag.add(session.bag, item, 1) end
  for name in pairs(M.Constants.of("emerald").flags.byName) do
    if name:find("^FLAG_VISITED_") then Kit.setFlag(M.Constants.of("emerald"):flag(name)) end
  end
  findOptions()
  equal(options:get("freeHm"), "on", "a new game starts with it")
end

-- A, and whether the game ends up asking; the question is left open.
local function asks()
  Kit.tap("a", 1)
  for _ = 1, 8 do
    if Kit.waitFor(M.Boxes.isOpen, 90) then return true end
    if not Kit.busy() then return false end
    Kit.tap("a", 1)
  end
  return false
end

-- Before something: not without the badge, not with OFF, and with both YES.
local function three(name, before)
  for _, case in ipairs({ { true, false, "without the badge" }, { false, true, "with OFF" } }) do
    before()
    setOption(case[1])
    setBadges(case[2])
    check(not asks(), name .. " refuses " .. case[3])
    Kit.finish()
  end
  before()
  setOption(true)
  setBadges(true)
  if not check(asks(), name .. " asks") then return end
  U.wait(20)
  Kit.shot(name .. "-asks")
  Kit.tap("a", 30)
end

local function beside(map, x, y)
  for _, side in ipairs(SIDES) do
    local cx, cy = x + side[1], y + side[2]
    if M.Collision.isWalkable(cx, cy) and not M.Objects.at(cx, cy) then
      return function()
        Kit.go(map, cx, cy, side[3])
        Kit.finish()
      end
    end
  end
end

-- The first thing of its kind on the map that can be stood beside.
local function thing(map, kind)
  Kit.go(map, 5, 5)
  Kit.finish()
  local picture = FieldMoves.GFX_IDS[kind]
  for _, one in ipairs(M.Space.ensureBundle().events[map].objects) do
    if one.graphicsId == picture and M.Objects.at(one.x, one.y) then
      Kit.go(map, one.x, one.y)
      Kit.finish()
      local before = beside(map, one.x, one.y)
      if before then return one, before end
    end
  end
end

local function clears(name, map, kind)
  local one, before = thing(map, kind)
  if not check(one, name .. " has where to be used") then return end
  Kit.underRocks(map, false)
  three(name, before)
  Kit.finish("a")
  check(not M.Objects.at(one.x, one.y), name .. " clears the way")
end

local function trees()
  clears("cut-hoenn", "EM_ROUTE116", "CUT_TREE")
  clears("cut-kanto", "FR_ROUTE_2", "CUT_TREE")
  if Kit.hasJohto() then clears("cut-johto", "JO_ILEX_FOREST", "CUT_TREE") end
end

local function rocks()
  clears("rock-hoenn", "EM_VICTORY_ROAD_B1F", "ROCK_SMASH_ROCK")
  clears("rock-kanto", "FR_MT_EMBER_EXTERIOR", "ROCK_SMASH_ROCK")
  if Kit.hasJohto() then clears("rock-johto", "JO_CIANWOOD_CITY", "ROCK_SMASH_ROCK") end
end

local function boulder(name, map)
  local one, before = thing(map, "PUSHABLE_BOULDER")
  if not check(one, name .. " has a boulder") then return end
  three(name, before)
  Kit.finish("a")
  check(Kit.flag(FieldMoves.SYS_FLAGS.USE_STRENGTH), name .. " can push from now on")
end

local function boulders()
  boulder("strength-hoenn", "EM_VICTORY_ROAD_B1F")
  boulder("strength-kanto", "FR_SEAFOAM_ISLANDS_1F")
  if Kit.hasJohto() then boulder("strength-johto", "JO_ICE_PATH_B1F") end
end

-- The first cell of the map that passes.
local function cell(map, test)
  Kit.go(map, 5, 5)
  Kit.finish()
  for y = 1, 150 do
    for x = 1, 150 do
      if M.Collision.inBounds(x, y) and M.Collision.inBounds(x, y + 1) and test(x, y) then return x, y end
    end
  end
end

local function shore(x, y)
  return M.Collision.isWalkable(x, y) and not M.Objects.at(x, y) and M.Collision.isWater(x, y + 1)
    and not M.Collision.isWater(x, y)
end

local function surf(name, map)
  local x, y = cell(map, shore)
  if not check(x, name .. " has a shore") then return end
  three(name, function()
    Kit.go(map, x, y, "down")
    Kit.finish()
  end)
  Kit.press("a", function() return M.Player.surfing end, 60)
  check(M.Player.surfing, name .. " is on the water")
  U.wait(60)
  Kit.shot(name)
  Kit.finish()
end

local function water()
  surf("surf-hoenn", HOME[1])
  surf("surf-kanto", "FR_PALLET_TOWN")
  if Kit.hasJohto() then surf("surf-johto", "JO_CHERRYGROVE_CITY") end
end

local function afloat(map, x, y, facing)
  return function()
    Kit.go(map, x, y, facing)
    M.Player.surfing, M.Player.elevation, M.Player.currentElevation = true, 1, 1
    U.wait(20)
  end
end

local function isFall(x, y) return FieldMoves.isWaterfallBehavior(M.Collision.behavior(x, y)) end

local function fall(name, map)
  local x, y = cell(map, function(x, y)
    return isFall(x, y) and M.Collision.isWater(x, y + 1) and not isFall(x, y + 1)
  end)
  if not check(x, name .. " has a waterfall") then return end
  three(name, afloat(map, x, y + 1, "up"))
  Kit.finish("a")
  check(Kit.waitFor(function() return M.Player.cellY < y and not isFall(M.Player.cellX, M.Player.cellY) end, 1200),
    name .. " is up: " .. Kit.where())
end

local function falls()
  fall("waterfall-hoenn", "EM_METEOR_FALLS_1F_1R")
  fall("waterfall-kanto", "FR_FOUR_ISLAND_ICEFALL_CAVE_ENTRANCE")
  if Kit.hasJohto() then fall("waterfall-johto", "JO_MT_MORTAR_1F") end
end

local function dive()
  local map, Dive = "EM_ROUTE124", require("src.core.game3.dive")
  local x, y = cell(map, function(x, y) return Dive.isDiveable(M.Collision.behavior(x, y)) end)
  if not check(x, "deep water") then return end
  three("dive", afloat(map, x, y, "down"))
  Kit.finish("a")
  check(Kit.waitFor(function() return M.Map.current:find("UNDERWATER") end, 900), "under " .. M.Map.current)
  U.wait(90)
  Kit.shot("dive")
  Kit.tap("b", 1)
  check(Kit.waitFor(M.Boxes.isOpen, 400) or asks(), "B asks to come up")
  Kit.tap("a", 30)
  Kit.finish("a")
  check(Kit.waitFor(function() return M.Map.current == map end, 900), "and up at " .. M.Map.current)
  U.wait(60)
end

-- The row of a menu of the team, chosen; nil when it is not there.  `slot`:
-- whose, the first's by default.
local function choose(name, slot)
  local party = require("src.ui.game3.party_menu")
  party.show(Kit.session().party, nil, { session = Kit.session() })
  U.wait(50)
  for _ = 2, slot or 1 do Kit.tap("down", 10) end
  Kit.tap("a", 30)
  equal(party.cursor, slot or 1, "the menu is of the one in place")
  for at, action in ipairs(party.ACTIONS or {}) do
    local label = type(action) == "table" and action.label or action
    if label == name then
      Kit.tap("right", 6)
      return Kit.press("down", function() return party.actionCursor == at end, 9)
    end
  end
  Kit.press("b", function() return not M.Stack.top() end, 20)
end

local function flash(name, map)
  Kit.go(map, 5, 5)
  Kit.finish()
  local lit = FieldMoves.SYS_FLAGS.FLASH_ACTIVE
  Kit.setFlag(lit, false)
  setOption(true)
  setBadges(false)
  check(not choose("FLASH"), name .. " is no row without the badge")
  setBadges(true)
  if not check(choose("FLASH"), name .. " is a row") then return end
  Kit.shot(name .. "-row")
  Kit.tap("a", 60)
  Kit.finish("a")
  check(Kit.flag(lit), name .. " lights the cave")
  check(not choose("FLASH"), name .. " is no row once it is lit")
  U.wait(120)
  Kit.shot(name)
end

local function caves()
  flash("flash-hoenn", "EM_GRANITE_CAVE_B1F")
  flash("flash-kanto", "FR_ROCK_TUNNEL_1F")
  if Kit.hasJohto() then flash("flash-johto", "JO_DARK_CAVE_WEST") end
end

local function map() return require("src.ui.game3.rse.region_map") end

-- The cursor of FLY's map, taken to a place by its name.
local function pick(name)
  local screen = map()
  Kit.waitFor(function() return screen.active() and screen.active().state == 12 end, 600)
  local state, wantX, wantY = screen.active(), nil, nil
  for y = screen.CURSOR_Y_MIN, screen.CURSOR_Y_MAX do
    for x = screen.CURSOR_X_MIN, screen.CURSOR_X_MAX do
      if screen.mapName(screen.mapSecAt(x, y)) == name then wantX, wantY = x, y end
    end
  end
  if not check(wantX, name .. " is on the map") then return end
  for _ = 1, 40 do
    local x, y = state.cursorX, state.cursorY
    local way = y > wantY and "up" or y < wantY and "down" or x > wantX and "left" or x < wantX and "right"
    if not way then break end
    Kit.waitFor(function()
      if state.cursorX ~= x or state.cursorY ~= y then return true end
      U.hold(Kit.game, way, 1)
    end, 30)
    U.wait(12)
  end
  U.wait(20)
end

local function lands(from, name, there)
  pick(name)
  Kit.shot("fly-" .. there)
  Kit.tap("a", 30)
  check(Kit.waitFor(function() return M.Map.current == there and not M.Warp._busy end, 1200),
    "flies from " .. from .. " to " .. tostring(M.Map.current))
  U.wait(200)
  Kit.finish()
end

local function openMap()
  local start = require("src.ui.game3.start_menu")
  start.show({ session = Kit.session(), game = Kit.game })
  U.wait(20)
  for index, entry in ipairs(start.ENTRIES) do if entry.id == "map" then start.cursor = index end end
  Kit.tap("a", 60)
  Kit.waitFor(function() return map().active() end, 300)
  U.wait(60)
  return map().active()
end

local function closeMap(what)
  Kit.press("b", function() return not map().active() end, 30)
  U.wait(30)
  equal(M.Stack.top() and M.Stack.top().id, "start", what .. ", B goes back to")
  Kit.press("b", function() return not M.Stack.top() end, 20)
  Kit.finish()
end

local function flights()
  Kit.go(unpack(HOME))
  Kit.finish()
  setOption(false)
  setBadges(true)
  equal(openMap().mode, "wall", "MAP with OFF is")
  closeMap("from MAP")
  setOption(true)
  equal(openMap().mode, "fly", "and with ON")
  closeMap("from FLY's")
  openMap()
  lands("MAP", "RUSTBORO CITY", "EM_RUSTBORO_CITY")
  check(not choose("FLY"), "with the POKéPAD, FLY is no row")
  check(not choose("FLASH"), "nor FLASH where nothing is dark")
  choice("menu", "classic")
  M.Party.giveMon(Kit.session(), PIDGEY, 12, nil)
  check(not choose("FLY"), "with CLASSIC, FLY is no row of who cannot learn it")
  if check(choose("FLY", 2), "and it is one of who can") then
    Kit.shot("fly-row")
    Kit.tap("a", 30)
    lands("the team", "PETALBURG CITY", HOME[1])
  end
  choice("menu", "pokepad")
  table.remove(Kit.session().party)
  Kit.go("EM_GRANITE_CAVE_B1F", 5, 5)
  Kit.finish()
  equal(openMap().mode, "wall", "in a cave MAP is")
  closeMap("in a cave")
end

-- What levelling up, a TM and a tutor run, with nobody at the buttons: YES to
-- everything, and the first move goes.
local function learnOver(mon, move)
  local learned
  require("src.core.game3.battle.learn_move").begin({ mon = mon, moveId = move,
    pushMsg = function(_, after) if after then after() end end,
    askYesNo = function(_, after) after(true) end,
    askForget = function(_, after) after(0) end,
    onDone = function(isLearned) learned = isLearned end })
  return learned
end

-- With the option on OFF and no HM in the bag.
local function forgetting()
  setOption(false)
  local bag = Kit.session().bag
  for item = FIRST_HM, LAST_HM do M.Bag.remove(bag, item, 1) end
  for _, move in ipairs(MOVES) do
    local old = FieldMoves.normalizeMoveId(move)
    local mon = { species = MAGIKARP, level = 12, moves = { old, 33, 39, 45 }, pp = {}, maxPp = {} }
    check(learnOver(mon, POUND) and mon.moves[1] == POUND, move .. " is forgotten for another")
  end
  for item = FIRST_HM, LAST_HM do M.Bag.add(bag, item, 1) end
  setOption(true)
end

local PARTS = { trees = trees, rocks = rocks, boulders = boulders, water = water, falls = falls, dive = dive,
  caves = caves, flights = flights, forgetting = forgetting }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("free hm", only and { begin, only }
  or { begin, trees, rocks, boulders, water, falls, dive, caves, flights, forgetting })
