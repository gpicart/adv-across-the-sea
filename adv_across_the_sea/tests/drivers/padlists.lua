-- The POKéPAD's short lists, Devon's lesson, and saving.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padlists.lua
--
-- The Safari Zones are the game's; the Battle Frontier's lists and the link
-- rooms' are opened from where the player is, with the name of their map.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local PYRAMID = "EM_BATTLE_FRONTIER_BATTLE_PYRAMID_FLOOR"
local PIKE = "EM_BATTLE_FRONTIER_BATTLE_PIKE_ROOM_NORMAL"
local MULTIS = "EM_BATTLE_FRONTIER_BATTLE_TOWER_MULTI_PARTNER_ROOM"

local function menu() return require("src.ui.game3.start_menu") end
local function saving() return require("src.ui.game3.save_menu") end
local function under() return (menu().ENTRIES[menu().cursor] or {}).id end

local function team()
  local session = Kit.session()
  Kit.setFlag(0x861)
  Kit.setFlag(0x860)
  for _, species in ipairs({ 3, 25 }) do M.Party.giveMon(session, species, 50) end
  for species = 1, 9 do session.dex.seen[species], session.dex.caught[species] = true, true end
end

local function goTo(id)
  return check(Kit.press("down", function() return under() == id end, 12), "the cursor gets to " .. id)
end

local function open(kind)
  Kit.finish()
  Kit.tap("start", 30)
  check(menu().isOpen() and menu().handleInput, "START opens the POKéPAD")
  equal(menu()._kind, kind, "with the list")
end

local function close()
  Kit.tap("b", 20)
  check(not menu().isOpen(), "B closes it")
end

local function safari()
  for _, place in ipairs({ { "FR_SAFARI_ZONE_CENTER", 20, 20 }, { "EM_SAFARI_ZONE_SOUTH", 20, 20 } }) do
    Kit.go(unpack(place))
    M.Safari.enter(Kit.session())
    open("safari")
    Kit.shot("padlists-1-" .. place[1]:sub(1, 2))
    goTo("exit")
    Kit.tap("a", 150)
    check(menu()._confirmExit, "EXIT asks first")
    Kit.shot("padlists-2-exit-" .. place[1]:sub(1, 2))
    Kit.tap("b", 10)
    goTo("bag")
    Kit.tap("a", 200)
    check(M.Stack.top().id ~= "start", "the BAG opens")
    Kit.press("b", function() return M.Stack.top().id == "start" end, 12)
    U.wait(60)
    equal(under(), "bag", "and the cursor is still on it")
    close()
    M.Safari.reset(Kit.session())
  end
end

-- START as it is on the map `id`, without going there.
local function pretend(id, action)
  local real = M.Map.current
  M.Map.current = id
  local ok, why = pcall(action)
  M.Map.current = real
  if not ok then error(why, 0) end
end

-- REST has a question of its own.
local function resting(session)
  local real = session.map
  pretend(PYRAMID, function()
    session.map = PYRAMID
    open("pyramid")
    goTo("rest_frontier")
    Kit.tap("a", 30)
    Kit.shot("padlists-3-resting")
    check(saving().isOpen(), "REST asks to save")
    Kit.tap("b", 20)
    close()
  end)
  session.map = real
end

local function frontier()
  local session = Kit.session()
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  session.frontier = session.frontier or {}
  local own = session.frontier.curChallengeBattleNum
  for _, floor in ipairs({ 0, 2, 4, 7 }) do
    session.frontier.curChallengeBattleNum = floor
    pretend(PYRAMID, function()
      open("pyramid")
      goTo("rest_frontier")
      Kit.shot("padlists-3-pyramid-" .. floor)
      close()
    end)
  end
  session.frontier.curChallengeBattleNum = own
  resting(session)
  pretend(PIKE, function()
    open("pike")
    Kit.shot("padlists-4-pike")
    close()
  end)
  local vars = require("src.ui.game3.screens").flags(session).VAR_IDS
  M.Flags.setVar(M.Space.store, nil, vars.FRONTIER_BATTLE_MODE, 2)
  pretend(MULTIS, function()
    open("multi_partner")
    Kit.shot("padlists-5-tower")
    close()
  end)
  M.Flags.setVar(M.Space.store, nil, vars.FRONTIER_BATTLE_MODE, 0)
end

local function links()
  local union = require("src.core.game3.link.union_room")
  local own = union.isUnionMap
  union.isUnionMap = function() return true end
  open("union")
  goTo("trainer")
  Kit.shot("padlists-6-union")
  close()
  union.isUnionMap = own
end

-- The scientist of Devon asks for the POKéNAV, by the number of its row in the
-- game's own list: the lesson never has the POKéPAD.
local function lesson()
  local picked
  menu().show({ session = Kit.session(), game = Kit.game, tutorial = true,
    onTutorialSelect = function(row) picked = row end })
  U.wait(30)
  Kit.shot("padlists-7-lesson")
  check(Kit.press("down", function() return under() == "pokenav" end, 8), "the lesson has the POKéNAV")
  Kit.shot("padlists-7-lesson-found")
  Kit.tap("a", 20)
  equal(picked, 3, "the lesson hears of the POKéNAV")
  check(not menu().isOpen(), "and the menu closes")
end

local function saveFrom(id, x, y, name)
  Kit.go(id, x, y)
  open("normal")
  menu().cursor = 1
  for index, entry in ipairs(menu().ENTRIES) do if entry.id == "save" then menu().cursor = index end end
  Kit.tap("a", 30)
  equal(saving()._phase, "confirm", "SAVE asks")
  Kit.shot("padlists-8-" .. name .. "-1")
  Kit.tap("right", 6)
  equal(saving().cursor, 2, "an arrow goes to NO")
  Kit.tap("a", 20)
  check(not saving().isOpen() and menu().isOpen(), "and NO goes back to the tiles")
  Kit.tap("a", 30)
  Kit.tap("a", 10)
  if saving()._phase == "overwrite" then
    Kit.shot("padlists-8-" .. name .. "-2")
    Kit.tap("a", 2)
  end
  check(Kit.waitFor(function() return saving()._phase == "saved" end, 60), "it is saved")
  U.wait(2)
  Kit.shot("padlists-8-" .. name .. "-3")
  check(Kit.waitFor(function() return not menu().isOpen() end, 200), "and everything closes alone")
end

local function saves()
  saveFrom("FR_PALLET_TOWN", 8, 12, "kanto")
  if Kit.hasJohto() then saveFrom("JO_NEW_BARK_TOWN", 13, 12, "johto") end
end

-- What the engine says when it could not write, and the Battle Frontier's
-- way in, with no START under it.
local function failing()
  local own, closed = Kit.game.saveGame, false
  Kit.game.saveGame = function() return false end
  saving().show({ session = Kit.session(), game = Kit.game, onClose = function() closed = true end })
  U.wait(30)
  Kit.press("a", function() return saving()._phase == "save_failed" end, 6)
  Kit.shot("padlists-9-failed")
  Kit.game.saveGame = own
  Kit.tap("a", 10)
  check(closed, "it could not be saved, and the one who asked knows")
end

return Kit.run("padlists", { team, safari, frontier, links, lesson, saves, failing })
