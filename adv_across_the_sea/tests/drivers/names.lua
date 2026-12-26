-- The keyboard for names and remembering a move, on the POKéPAD: a POKéMON,
-- the player, the rival, a box and a caught one; and a move learned back with
-- a free place and with none.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/names.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local STAGE = { "FR_PALLET_TOWN", 8, 12 }
local PIKACHU, MARILL, TYPHLOSION = 25, 183, 157
local OK = 3

local function ui(name) return require("src.ui.game3." .. name) end

-- Ours have asked the engine for no picture of its own keyboard.
local function isOurs(module, name)
  local chrome, asked = module, false
  local real = chrome[name]
  chrome[name] = function(...)
    asked = true
    return real(...)
  end
  U.wait(10)
  chrome[name] = real
  return not asked
end

local function setup()
  local session = Kit.session()
  Kit.go(unpack(STAGE))
  for _, row in ipairs({ { TYPHLOSION, 60 }, { PIKACHU, 40 }, { MARILL, 12 } }) do
    M.Party.giveMon(session, row[1], row[2])
  end
end

local function open(options)
  local out = {}
  options.onDone = function(name) out.name = name end
  ui("naming").open(options)
  U.wait(30)
  return ui("naming")._state, out
end

-- Every letter of `text`, by walking to it as a player does.
local function letterAt(state, letter)
  for row, cells in ipairs(state.pages[state.page].rows) do
    for column, cell in ipairs(cells) do if cell == letter then return row, column end end
  end
end

local function write(state, text)
  for letter in text:gmatch(".") do
    local row, column = letterAt(state, letter)
    while state.row ~= row or state.col ~= column do
      Kit.tap(state.row ~= row and state.col <= 6 and "down" or "right", 2)
    end
    Kit.tap("a", 2)
  end
end

local function nickname()
  local naming = ui("naming")
  local state, out = open({ template = "NICKNAME", species = PIKACHU, seed = "PIKACHU", gender = 1, monGender = 1,
    title = naming.monTitle("PIKACHU"), maxLen = 10, session = Kit.session() })
  check(isOurs(ui("naming_chrome"), "kbQuad"), "a POKéMON is named on the POKéPAD")
  Kit.shot("names-1-empty")
  write(state, "SPARK")
  equal(state.name, "SPARK", "the letters under the cursor are written")
  Kit.shot("names-2-spark")
  Kit.tap("r", 20)
  Kit.shot("names-3-turning")
  U.wait(40)
  equal(state.pages[state.page].id, "LOWER", "R turns to")
  Kit.shot("names-4-small")
  Kit.tap("l", 60)
  equal(state.pages[state.page].id, "UPPER", "L turns back to")
  Kit.tap("l", 60)
  equal(state.pages[state.page].id, "OTHERS", "and again to")
  Kit.shot("names-5-others")
  Kit.tap("select", 60)
  equal(state.pages[state.page].id, "UPPER", "SELECT turns to")
  Kit.tap("b", 4)
  equal(state.name, "SPAR", "B erases")
  Kit.tap("start", 4)
  equal(state.btn, OK, "START goes to OK")
  Kit.shot("names-6-ok")
  Kit.tap("a", 20)
  equal(out.name, "SPAR", "A there is done, with the name")
  check(not naming.isOpen(), "and the keyboard closes")
end

local function others()
  local state = open({ template = "BOX", seed = "BOX 1", initialText = "BOX 1", maxLen = 8 })
  Kit.shot("names-7-box")
  write(state, "ABC")
  equal(state.btn, OK, "with no place left it goes to OK")
  Kit.shot("names-8-full")
  ui("naming").dismiss()
  open({ template = "RIVAL", title = "RIVAL's NAME?", seed = "BLUE" })
  Kit.shot("names-9-rival")
  ui("naming").dismiss()
  open({ template = "WALDA", maxLen = 15, title = "TELL HIM THE WORDS." })
  Kit.shot("names-10-words")
  ui("naming").dismiss()
  open({ title = "PROFILE NAME", maxLen = 24, initialText = "A long name for a thing" })
  Kit.shot("names-11-long")
  ui("naming").dismiss()
end

-- As an opening asks for the player's: with no map behind.
local function player()
  open({ template = "PLAYER", gender = 0, seed = "RED", hold = true })
  Kit.shot("names-12-player")
  ui("naming").dismiss()
end

local function caught()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = MARILL, level = 5 }, {})
  Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
  open({ template = "CAUGHT_MON", species = MARILL, seed = "MARILL", gender = "male", maxLen = 10,
    title = ui("naming").monTitle("MARILL"), sentToPc = true, session = Kit.session() })
  Kit.shot("names-13-caught")
  Kit.tap("start", 4)
  Kit.tap("a", 20)
  check(ui("naming")._state and ui("naming")._state.pcPages, "it says where the caught one went")
  Kit.shot("names-14-to-the-pc")
  Kit.press("a", function() return not ui("naming").isOpen() end, 6)
  check(not ui("naming").isOpen(), "and closes")
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.finish()
end

local function moveIds(mon)
  local ids = {}
  for place, move in ipairs(mon.moves) do ids[place] = type(move) == "table" and move.id or move end
  return ids
end

local function knows(mon, id)
  for _, own in ipairs(moveIds(mon)) do if own == id then return true end end
  return false
end

local function remember(slot)
  local menu, out = ui("rse.move_relearner"), {}
  local mon = Kit.session().party[slot]
  menu.show(mon, { session = Kit.session(), onDone = function(learned) out.learned = learned end })
  U.wait(30)
  return menu, mon, out
end

local function list()
  local menu, _, out = remember(1)
  check(isOurs(ui("window"), "stdFrame"), "remembering is on the POKéPAD")
  local count = #menu.moves()
  Kit.shot("moves-1-list")
  Kit.tap("up", 6)
  equal(menu.cursor, count, "up from the first goes to the last of " .. count)
  Kit.shot("moves-2-last")
  Kit.tap("right", 6)
  check(menu.contest, "right turns to the contest's")
  Kit.shot("moves-3-contest")
  Kit.tap("left", 6)
  Kit.tap("down", 6)
  equal(menu.cursor, 1, "down goes round")
  Kit.game.input.state.down = true
  U.wait(60)
  Kit.game.input.state.down = false
  check(menu.cursor > 3, "held, it goes on: " .. menu.cursor)
  Kit.tap("b", 10)
  Kit.shot("moves-4-give-up")
  Kit.tap("right", 6)
  equal(menu.yesNoCursor, 2, "right goes to NO")
  Kit.tap("a", 10)
  equal(menu.state, "list", "which goes back to the list")
  Kit.tap("b", 10)
  Kit.tap("a", 20)
  equal(out.learned, false, "YES leaves with nothing learned")
end

-- `mon` has four already: which one goes is asked on its summary.
local function change()
  local menu, mon, out = remember(1)
  local id = menu.moves()[1]
  Kit.tap("a", 10)
  Kit.shot("moves-5-sure")
  Kit.tap("a", 20)
  Kit.shot("moves-6-has-four")
  local summary = ui("summary_menu")
  Kit.press("a", function() return summary.isOpen() end, 60)
  U.wait(30)
  Kit.shot("moves-7-which")
  Kit.tap("a", 30)
  Kit.shot("moves-8-forgotten")
  Kit.press("a", function() return not menu.open end, 60)
  check(out.learned and knows(mon, id), "it has the move back")
  equal(#mon.moves, 4, "and four of them")
end

local function free()
  local mon = Kit.session().party[2]
  while #mon.moves > 2 do
    table.remove(mon.moves)
    if mon.pp then table.remove(mon.pp) end
    if mon.maxPp then table.remove(mon.maxPp) end
  end
  local menu, _, out = remember(2)
  local id = menu.moves()[1]
  Kit.press("a", function() return not menu.open end, 60)
  check(out.learned and knows(mon, id), "with a free place it just learns it")
end

-- More than fit, with a bar beside them, and none.
local function manyAndNone()
  local mon = Kit.session().party[1]
  mon.level = 100
  mon.moves = { mon.moves[1] }
  local menu = remember(1)
  check(#menu.moves() > 5, "a long list: " .. #menu.moves())
  Kit.tap("up", 6)
  equal(menu.cursor, #menu.moves(), "up goes to its last")
  Kit.shot("moves-10-long")
  menu.finish(false)
  menu = remember(3)
  Kit.shot("moves-9-none")
  Kit.tap("b", 10)
  Kit.press("a", function() return not menu.open end, 10)
end

local function classic()
  local ctx, row = { game = Kit.game, options = Kit.session().options }, nil
  for _, each in ipairs(ui("option_rows").build(ctx)) do
    if each.id == "adv_across_the_sea.screens" then row = each end
  end
  row.step(ctx, 1)
  open({ template = "NICKNAME", species = PIKACHU, seed = "PIKACHU", title = "PIKACHU's nickname?", maxLen = 10 })
  Kit.shot("names-15-classic")
  check(not isOurs(ui("naming_chrome"), "get"), "SCREENS on CLASSIC gives the game's keyboard")
  ui("naming").dismiss()
  local menu = remember(1)
  check(not isOurs(ui("window"), "stdFrame"), "and its way of remembering")
  menu.finish(false)
  row.step(ctx, 1)
end

return Kit.run("names", { setup, nickname, others, player, list, change, free, manyAndNone, classic, caught })
