-- The summary of a POKéMON in the POKéPAD: every page, for a team with an
-- EGG, a traded one, a shiny one, sick ones and one with a name of its own.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/summary.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local function menu() return require("src.ui.game3.summary_menu") end
local function pokemon() return require("src.core.game3.pokemon") end

local ADAMANT, MODEST = 3, 15
local STAGE = { "FR_PALLET_TOWN", 8, 12 }

-- Its nature is its personality's rest by 25.
local function born(mon, nature)
  mon.personality = mon.personality - mon.personality % 25 + nature
  pokemon().applyStats(mon)
  mon.hp = mon.maxHp
end

local function team()
  local session = Kit.session()
  Kit.go(unpack(STAGE))
  for _, row in ipairs({ { 157, 42 }, { 6, 100 }, { 130, 41 }, { 303, 20 }, { 175, 5 }, { 35, 12 } }) do
    M.Party.giveMon(session, row[1], row[2])
  end
  local party = session.party
  party[1].ivs = { hp = 31, atk = 12, def = 27, spa = 31, spd = 20, spe = 31 }
  party[1].evs = { hp = 6, atk = 0, def = 4, spa = 252, spd = 0, spe = 248 }
  party[1].item = 200
  born(party[1], MODEST)
  party[2].isShiny, party[2].markings, party[2].nickname = true, 15, "SMAUG"
  born(party[2], ADAMANT)
  party[3].status, party[3].hp, party[3].item = "PSN", 40, 220
  party[4].pokerus, party[4].otName, party[4].otId = 0x10, "STEVEN", 777
  party[4].metLocation = nil
  party[5].isEgg, party[5].eggCycles = true, 8
  party[6].ribbons = { champion = 1, effort = 1 }
  party[6].hp, party[6].item = 0, 191
end

-- The page is ours when Emerald's drawing has not been asked for its own
-- background.
local function isOurs()
  local kit, asked = require("src.ui.game3.rse.scene_kit"), false
  local real = kit.image
  kit.image = function(path, ...)
    if tostring(path):find("info%.png") or tostring(path):find("skills%.png") then asked = true end
    return real(path, ...)
  end
  U.wait(30)
  kit.image = real
  return not asked
end

local function open(slot, options)
  options = options or {}
  options.session = Kit.session()
  menu().openMenu(options.party or Kit.session().party, slot, options)
  U.wait(90)
end

local function pages()
  open(1)
  for number, name in ipairs({ "typhlosion", "charizard", "gyarados", "shedinja", "egg", "clefairy" }) do
    equal(menu()._cursor, number, "the summary is on number")
    check(isOurs(), name .. "'s INFO is on the POKéPAD")
    Kit.shot(("summary-%d-%s-1"):format(number, name))
    if name ~= "egg" then
      Kit.tap("right", 40)
      equal(menu()._page, menu().PAGE_SKILLS, "right goes to STATS")
      check(isOurs(), name .. "'s STATS are on the POKéPAD")
      Kit.shot(("summary-%d-%s-2"):format(number, name))
      Kit.tap("left", 40)
    end
    Kit.tap("down", 90)
  end
  equal(menu()._cursor, 1, "down goes round")
  Kit.tap("right", 40)
  Kit.tap("right", 40)
  equal(menu()._page, menu().PAGE_MOVES, "two to the right is MOVES")
  Kit.shot("summary-7-moves")
  Kit.tap("b", 20)
  check(not menu().isOpen(), "B closes it")
end

-- Every place and every ability in a line of words.
local function words()
  local font, data = require("src.ui.game3.frlg_font"), require("src.core.game3.summary_data")
  local look, widest = { small = true }, 0
  for id = 1, 77 do
    local text = data.abilityDescription(id, pokemon().abilityName(id))
    widest = math.max(widest, font.measure(text, look))
  end
  print("[summary]", "widest ability", widest)
  local mapsec, wide = require("src.ui.game3.rse.mapsec"), 0
  for sec = 0, mapsec.count() - 1 do
    local width = font.measure("Met at Lv42, " .. mapsec.name(sec) .. ".", look)
    if width > 128 then wide = wide + 1 end
  end
  print("[summary]", "places that do not fit whole", wide, "of", mapsec.count())
end

local function moveNames(mon)
  local names = {}
  for place, move in ipairs(mon.moves) do
    names[place] = pokemon().moveName(type(move) == "table" and move.id or move)
  end
  return table.concat(names, " ")
end

local FLAMETHROWER, SURF, WRAP, SWORDS_DANCE, CUT = 53, 57, 35, 14, 15

local function teach(mon, ids)
  mon.moves, mon.pp, mon.maxPp = {}, {}, {}
  for place, id in ipairs(ids) do
    local most = pokemon().battleMove(id).pp
    mon.moves[place], mon.pp[place], mon.maxPp[place] = { id = id, pp = most, maxPp = most }, most, most
  end
end

-- The four at once, each with its words, the contest's, and moving one.
local function moves()
  local mon = Kit.session().party[1]
  teach(mon, { FLAMETHROWER, SWORDS_DANCE, WRAP, CUT })
  mon.moves[1].pp, mon.pp[1], mon.moves[3].pp, mon.pp[3] = 3, 3, 0, 0
  open(1, { page = menu().PAGE_MOVES })
  check(isOurs(), "MOVES is on the POKéPAD")
  Kit.shot("moves-1-all")
  Kit.tap("right", 40)
  Kit.shot("moves-2-contest")
  Kit.tap("a", 40)
  Kit.shot("moves-3-contest-one")
  Kit.tap("b", 40)
  Kit.tap("left", 40)
  Kit.tap("a", 40)
  equal(menu()._page, menu().PAGE_MOVES_INFO, "A looks at them one by one")
  check(isOurs(), "on the POKéPAD too")
  Kit.shot("moves-4-one")
  for _ = 1, 3 do Kit.tap("down", 10) end
  equal(menu()._moveCursor, 4, "down goes to the last")
  Kit.tap("down", 10)
  equal(menu()._moveCursor, 1, "and from it to the first, with no row to leave")
  Kit.tap("up", 10)
  equal(menu()._moveCursor, 4, "up goes to the last")
  local before = moveNames(mon)
  Kit.tap("a", 10)
  Kit.tap("up", 10)
  Kit.shot("moves-5-moving")
  Kit.tap("a", 10)
  check(before ~= moveNames(mon), "A puts it in its new place: " .. moveNames(mon))
  Kit.tap("b", 40)
  Kit.tap("b", 20)
  check(not menu().isOpen(), "B leaves")
end

-- Few moves: what is empty is not walked.
local function twoMoves()
  local mon = Kit.session().party[6]
  teach(mon, { SURF, CUT })
  open(6, { page = menu().PAGE_MOVES })
  Kit.shot("moves-6-two")
  Kit.tap("a", 40)
  Kit.tap("up", 10)
  equal(menu()._moveCursor, 2, "up goes to the second of two")
  Kit.tap("down", 10)
  equal(menu()._moveCursor, 1, "and down to the first")
  Kit.tap("b", 40)
  Kit.tap("b", 20)
end

local function learning()
  local chosen
  local options = { mode = "select_move", moveToLearn = SURF }
  function options.onSelectMove(slot) chosen = slot or "none" end
  open(1, options)
  check(isOurs(), "learning a fifth is on the POKéPAD")
  Kit.shot("moves-7-learn")
  local place
  for index, move in ipairs(Kit.session().party[1].moves) do if move.id == CUT then place = index end end
  while menu()._moveCursor < place do Kit.tap("down", 10) end
  Kit.tap("a", 10)
  check(menu()._hmNotice and menu().isOpen(), "an HM's is not forgotten")
  Kit.shot("moves-8-hm")
  while menu()._moveCursor < 5 do Kit.tap("down", 10) end
  Kit.shot("moves-9-new")
  Kit.tap("right", 20)
  Kit.shot("moves-9-new-contest")
  Kit.tap("a", 20)
  equal(chosen, "none", "A on the new one learns nothing")
  options.moveToLearn, options.forgetMove, chosen = nil, true, nil
  open(1, options)
  while menu()._moveCursor < 5 do Kit.tap("down", 10) end
  Kit.shot("moves-10-forget")
  Kit.tap("up", 10)
  Kit.shot("moves-11-forget-three-lines")
  Kit.tap("a", 20)
  equal(chosen, 3, "MOVE DELETER's: A forgets the last")
end

-- In a battle, from its POKéMON: SHIFT and then SUMMARY.
local function inBattle()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = 16, level = 2 }, {})
  Kit.press("a", function() return M.Battle.isActive() and M.Battle._phase == "command" end, 400)
  U.wait(60)
  Kit.tap("down", 10)
  Kit.tap("a", 90)
  Kit.tap("a", 20)
  Kit.tap("down", 10)
  Kit.tap("a", 90)
  check(menu().isOpen() and isOurs(), "SUMMARY in a battle is on the POKéPAD")
  Kit.shot("moves-12-battle-info")
  Kit.tap("right", 40)
  Kit.tap("right", 40)
  Kit.tap("a", 40)
  equal(menu()._page, menu().PAGE_MOVES_INFO, "with its MOVES")
  Kit.tap("a", 10)
  equal(menu()._swapSlot, nil, "that are not moved")
  Kit.shot("moves-13-battle-one")
  Kit.tap("b", 40)
  Kit.tap("b", 40)
  Kit.shot("moves-14-battle-after")
end

-- From INFO to Emerald's screen of its ribbons, and back to the same one.
local function ribbons()
  local nav = require("src.ui.game3.rse.pokenav.init")
  open(6)
  Kit.shot("ribbons-1-info")
  Kit.tap("a", 150)
  check(nav.isOpen() and nav.active().menuId == nav.MENU.RIBBONS_SUMMARY_SCREEN, "A opens its RIBBONS")
  Kit.shot("ribbons-2-screen")
  Kit.tap("a", 40)
  Kit.shot("ribbons-3-one")
  Kit.tap("b", 40)
  check(menu().isOpen() and menu()._cursor == 6, "with the summary under it, as it was")
  Kit.tap("b", 150)
  check(not nav.isOpen() and menu().isOpen(), "B goes back to the summary")
  check(isOurs(), "on the POKéPAD")
  Kit.shot("ribbons-4-back")
  Kit.tap("b", 30)
  check(not menu().isOpen(), "and B leaves it")
  local session = Kit.session()
  local mons = session.storage.boxes[2].mons
  mons[5] = session.party[6]
  open(5, { party = mons, context = "box" })
  Kit.tap("a", 150)
  check(nav.isOpen(), "from a box too")
  Kit.tap("b", 150)
  Kit.tap("b", 30)
  mons[5] = nil
  open(1)
  Kit.tap("a", 40)
  check(not nav.isOpen() and not menu().isOpen(), "with none, A leaves as in Emerald")
end

-- A box has holes.
local function atThePc()
  local session = Kit.session()
  open(1, { page = menu().PAGE_MOVES, party = { [1] = session.party[1], [7] = session.party[3] }, context = "box" })
  Kit.shot("moves-15-box")
  Kit.tap("b", 40)
end

-- METAPOD's CONFUSION: a move that comes with evolving, and no place for it.
local METAPOD, BUTTERFREE = 11, 12

local function evolving()
  table.remove(Kit.session().party)
  M.Party.giveMon(Kit.session(), METAPOD, 10)
  local party, scene = Kit.session().party, require("src.ui.game3.evolution_scene")
  local mon = party[#party]
  teach(mon, { FLAMETHROWER, SWORDS_DANCE, WRAP, CUT })
  scene.start(mon, BUTTERFREE, { session = Kit.session() })
  Kit.press("a", function() return menu().isOpen() end, 400)
  U.wait(60)
  if check(menu().isOpen() and isOurs(), "learning while it evolves is on the POKéPAD") then
    Kit.shot("moves-16-evolving")
    Kit.tap("a", 60)
    Kit.press("a", function() return not scene.open end, 200)
    check(not scene.open, "and the evolution ends")
    equal(moveNames(mon), "CONFUSION SWORDS DANCE WRAP CUT", "with its new move")
  end
end

-- The words of every move there is, in the lines they have.
local function moveWords()
  local font, data = require("src.ui.game3.frlg_font"), require("src.core.game3.summary_data")
  local long, count = {}, 0
  for id = 1, 700 do
    local name = pokemon().battleMove(id) and pokemon().moveName(id)
    if name then
      count = count + 1
      local text = data.moveDescription(id, name):gsub("%s*\n%s*", " ")
      local _, breaks = font.wrap(text, 127, { small = true }):gsub("\n", "")
      if breaks > 2 then long[#long + 1] = name .. ": " .. text end
    end
  end
  equal(table.concat(long, " | "), "", count .. " moves say theirs in three lines; the ones that do not")
end

-- From START's team, as a player gets there.
local function fromTheTeam()
  local start, party = require("src.ui.game3.start_menu"), require("src.ui.game3.party_menu")
  Kit.finish()
  Kit.setFlag(0x860)
  Kit.tap("start", 30)
  for index, entry in ipairs(start.ENTRIES) do if entry.id == "pokemon" then start.cursor = index end end
  Kit.tap("a", 60)
  Kit.tap("a", 20)
  Kit.tap("a", 90)
  check(menu().isOpen() and isOurs(), "SUMMARY of the team opens it")
  Kit.tap("down", 60)
  Kit.tap("b", 60)
  check(not menu().isOpen() and party.isOpen(), "B goes back to the team")
  Kit.shot("summary-7-back-to-the-team")
  Kit.press("b", function() return not Kit.busy() and not start.isOpen() end, 6)
end

local function classic()
  local rows = {}
  local ctx = { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  rows["adv_across_the_sea.menu"].step(ctx, 1)
  open(1)
  check(not isOurs(), "with MENU on CLASSIC it is Emerald's")
  Kit.shot("summary-9-classic")
  Kit.tap("b", 20)
  rows["adv_across_the_sea.menu"].step(ctx, 1)
  rows["adv_across_the_sea.screens"].step(ctx, 1)
  open(1)
  check(not isOurs(), "and with BAG & SUMMARY on CLASSIC")
  Kit.tap("b", 20)
  rows["adv_across_the_sea.screens"].step(ctx, 1)
end

return Kit.run("summary", { team, pages, words, moves, twoMoves, learning, moveWords, ribbons, fromTheTeam, classic,
  atThePc, evolving, inBattle })
