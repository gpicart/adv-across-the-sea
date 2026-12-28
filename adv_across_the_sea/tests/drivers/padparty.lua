-- The team in the POKéPAD: everything the engine's party menu does, in its
-- places, with the buttons.  Fails where the drawing is not ours, and where
-- what is chosen does not get to who asked.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/padparty.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local Story = require("tests.drivers.em_story_util")

local TEAM = {
  { "SPECIES_TYPHLOSION", 42, { "MOVE_FLAMETHROWER", "MOVE_SWIFT", "MOVE_CUT", "MOVE_STRENGTH" } },
  { "SPECIES_BLISSEY", 40, { "MOVE_SOFT_BOILED", "MOVE_LIGHT_SCREEN", "MOVE_FIRE_PUNCH", "MOVE_THUNDER_WAVE" } },
  { "SPECIES_GYARADOS", 41, { "MOVE_HYDRO_PUMP", "MOVE_DRAGON_DANCE", "MOVE_RETURN" } },
  { "SPECIES_HERACROSS", 39, { "MOVE_BRICK_BREAK", "MOVE_MEGAHORN", "MOVE_ROCK_SLIDE", "MOVE_EARTHQUAKE" } },
  { "SPECIES_XATU", 38, { "MOVE_PSYCHIC", "MOVE_FLY", "MOVE_CONFUSE_RAY", "MOVE_WISH" } },
  { "SPECIES_SWAMPERT", 100, { "MOVE_WATERFALL", "MOVE_SURF", "MOVE_STRENGTH", "MOVE_DIG" } },
}
local TYPHLOSION, BLISSEY, GYARADOS, HERACROSS, XATU, SWAMPERT = 1, 2, 3, 4, 5, 6
local SUPER_POTION, ETHER, CANDY, LEFTOVERS, ORAN, SITRUS, MAIL = 22, 34, 68, 200, 139, 142, 121
local THUNDER_STONE = 96

local function menu() return require("src.ui.game3.party_menu") end
local function pokemon() return require("src.core.game3.pokemon") end
local function summary() return require("src.ui.game3.summary_menu") end
local function bag() return require("src.ui.game3.bag_menu") end
local function mon(place) return Kit.session().party[place] end

local drawn -- by our screen, in this frame
local function watch()
  local Screen
  for path, found in pairs(package.loaded) do
    if tostring(path):find("PadPartyScreen$") then Screen = found end
  end
  local draw = assert(Screen, "no PadPartyScreen").draw
  function Screen.draw(...)
    drawn = true
    return draw(...)
  end
end

local function shot(what, isEmeralds)
  drawn = false
  Kit.shot("padparty-" .. what)
  check((drawn or false) == not isEmeralds, (isEmeralds and "Emerald" or "the POKéPAD") .. " draws " .. what)
end

local function machineOf(move)
  for item = 289, 338 do if pokemon().moveFromTmItem(item) == move then return item end end
end

local function heal()
  for _, each in ipairs(Kit.session().party) do each.hp, each.status = each.maxHp, nil end
end

local function open(options)
  options = options or {}
  options.session, options.bag = Kit.session(), Kit.session().bag
  menu().show(options.party or Kit.session().party, nil, options)
  U.wait(20)
end

local function shut()
  Kit.press("b", function() return not menu().open end, 8)
  U.wait(6)
end

local function to(place)
  Kit.press("down", function() return menu().cursor == place end, 9)
  return equal(menu().cursor, place, "the cursor is on")
end

local function act(wanted)
  local p = menu()
  local isItem = p.mode == "item_action"
  local list = isItem and p.ITEM_ACTIONS or p.ACTIONS
  local function chosen()
    local action = list[isItem and p.itemActionCursor or p.actionCursor]
    return (type(action) == "table" and action.action or action) == wanted
  end
  if not Kit.press("down", chosen, 7) then Kit.tap("right", 6) end
  check(Kit.press("down", chosen, 7), wanted .. " is there")
  Kit.tap("a", 10)
end

local function setup()
  for _, row in ipairs(TEAM) do Story.giveMon(row[1], row[2], row[3]) end
  Kit.setFlag(0x860)
  local held = { [TYPHLOSION] = LEFTOVERS, [BLISSEY] = SITRUS, [GYARADOS] = 220, [HERACROSS] = 187, [SWAMPERT] = ORAN }
  for place, item in pairs(held) do mon(place).item = item end
  mon(BLISSEY).isShiny = true
  for _, item in ipairs({ SUPER_POTION, ETHER, CANDY, ORAN, THUNDER_STONE, machineOf(89) }) do
    M.Bag.add(Kit.session().bag, item, 3)
  end
  Kit.go("FR_PALLET_TOWN", 8, 12)
  Kit.finish()
  watch()
end

local function hurt()
  mon(BLISSEY).hp = math.floor(mon(BLISSEY).maxHp * 0.4)
  mon(GYARADOS).hp, mon(HERACROSS).status, mon(XATU).hp = 17, "PSN", 0
end

-- From START, as a player gets there, and into the summary and out.
local function fromStart()
  hurt()
  local start = require("src.ui.game3.start_menu")
  Kit.tap("start", 40)
  for index, entry in ipairs(start.ENTRIES) do if entry.id == "pokemon" then start.cursor = index end end
  Kit.tap("a", 2)
  shot("start-1-first-frames")
  U.wait(20)
  shot("start-2-list")
  Kit.tap("up", 6)
  equal(menu().cursor, SWAMPERT, "up from the first goes to the last")
  shot("start-3-last")
  Kit.tap("down", 6)
  equal(menu().cursor, TYPHLOSION, "and down from the last to the first")
  Kit.tap("a", 10)
  shot("start-4-menu")
  Kit.tap("a", 2)
  Kit.shot("padparty-start-5-summary-first")
  U.wait(60)
  check(summary().isOpen(), "SUMMARY opens")
  Kit.shot("padparty-start-6-summary")
  Kit.tap("down", 30)
  Kit.tap("b", 2)
  shot("start-7-back-first")
  U.wait(20)
  check(not summary().isOpen() and menu().open, "B goes back to the team")
  shot("start-8-back")
  shut()
  U.wait(20)
  check(start.isOpen(), "and B to the POKéPAD")
  Kit.shot("padparty-start-9-pad")
  Kit.press("b", function() return not start.isOpen() end, 5)
  U.wait(10)
end

-- Four moves of the field, on the right of what is always there.
local function columns()
  open()
  Kit.tap("up", 6)
  Kit.tap("a", 10)
  local function chosen()
    local action = menu().ACTIONS[menu().actionCursor]
    return type(action) == "table" and action.action or action
  end
  check(#menu().ACTIONS >= 8, "a long list of actions")
  shot("menu-1-columns")
  Kit.tap("down", 6)
  equal(chosen(), "SWITCH", "down goes past the moves")
  Kit.tap("right", 6)
  check(menu()._fieldMoveNames[chosen()], "right goes to the moves")
  shot("menu-2-right")
  Kit.tap("left", 6)
  equal(chosen(), "SWITCH", "and left back")
  Kit.tap("up", 6)
  Kit.tap("up", 6)
  equal(chosen(), "CANCEL", "up from SUMMARY is CANCEL")
  Kit.tap("b", 6)
  shut()
end

local function switching()
  open()
  to(BLISSEY)
  Kit.tap("a", 6)
  act("SWITCH")
  Kit.tap("down", 6)
  shot("switch-1")
  Kit.tap("a", 10)
  equal(pokemon().displayName(mon(2)), "GYARADOS", "they change places")
  shot("switch-2-done")
  Kit.tap("a", 6)
  act("SWITCH")
  Kit.tap("up", 6)
  Kit.tap("a", 10)
  equal(pokemon().displayName(mon(2)), "BLISSEY", "and back")
  shut()
end

local function items()
  open()
  Kit.tap("a", 6)
  act("ITEM")
  shot("item-1-menu")
  act("TAKE")
  equal(mon(1).item == LEFTOVERS, false, "the item is taken")
  shot("item-2-taken")
  Kit.tap("a", 10)
  shot("item-3-list")
  Kit.tap("a", 6)
  act("ITEM")
  Kit.tap("a", 2)
  Kit.shot("padparty-item-4-bag-first")
  U.wait(60)
  check(bag().open, "GIVE opens the BAG")
  Kit.press("b", function() return not bag().open end, 5)
  U.wait(30)
  shot("item-5-back")
  shut()
  mon(XATU).item = MAIL
  mon(XATU).mail = 0
  open()
  to(XATU)
  Kit.tap("a", 6)
  act("MAIL")
  shot("item-6-mail")
  Kit.tap("b", 6)
  Kit.tap("b", 6)
  shut()
  mon(XATU).item, mon(XATU).mail = 0, 255
end

local function machine()
  local quake = machineOf(89)
  open({ mode = "use", item = quake })
  shot("tm-1")
  to(HERACROSS)
  Kit.tap("a", 10)
  shot("tm-2-learned")
  Kit.tap("a", 10)
  to(GYARADOS)
  Kit.tap("a", 10)
  shot("tm-3-has-room")
  Kit.press("a", function() return not menu().open or menu().mode == "use" end, 5)
  shut()
  open({ mode = "use", item = quake })
  Kit.tap("a", 10)
  shot("tm-4-four-moves")
  check(Kit.press("a", function() return menu().mode == "yesno" end, 6), "it asks")
  shot("tm-5-ask")
  Kit.tap("right", 6)
  equal(menu()._yesNoCursor, 2, "right goes to NO")
  Kit.tap("right", 6)
  equal(menu()._yesNoCursor, 2, "and stays")
  shot("tm-6-no")
  Kit.tap("left", 6)
  equal(menu()._yesNoCursor, 1, "left goes to YES")
  Kit.press("a", function() return summary().isOpen() end, 6)
  U.wait(40)
  check(summary().isOpen(), "YES asks which move to forget")
  Kit.shot("padparty-tm-7-forget")
  Kit.tap("a", 20)
  shot("tm-8-forgot")
  Kit.press("a", function() return not menu().open end, 10)
  check(pokemon().knowsMove(mon(1), 89), "and it is learned")
end

local function medicine()
  hurt()
  open({ mode = "use", item = SUPER_POTION })
  to(BLISSEY)
  local before = mon(BLISSEY).hp
  Kit.tap("a", 4)
  shot("potion-1-filling")
  Kit.waitFor(function() return menu().mode == "message" end, 200)
  shot("potion-2-said")
  equal(mon(BLISSEY).hp, before + 50, "it heals")
  Kit.tap("a", 10)
  shut()
  mon(TYPHLOSION).pp[1] = 1
  open({ mode = "use", item = ETHER })
  Kit.tap("a", 10)
  equal(menu().mode, "forget", "an ETHER asks for a move")
  shot("ether-1")
  Kit.tap("down", 6)
  Kit.tap("a", 10)
  shot("ether-2-no-effect")
  Kit.tap("a", 10)
  shut()
  open({ mode = "use", item = THUNDER_STONE })
  shot("stone")
  shut()
end

local function candy()
  open({ mode = "use", item = CANDY })
  to(HERACROSS)
  Kit.tap("a", 4)
  Kit.waitFor(function() return menu().mode == "stat_growth" end, 200)
  shot("candy-1-won")
  Kit.tap("a", 10)
  shot("candy-2-total")
  Kit.press("a", function() return menu().mode == "use" or not menu().open end, 20)
  equal(mon(HERACROSS).level, 40, "a level more")
  shut()
end

local function giving()
  open({ mode = "give", item = ORAN })
  shot("give-1")
  to(BLISSEY)
  shot("give-1-other")
  to(XATU)
  shot("give-1-nothing")
  Kit.tap("up", 6)
  Kit.press("up", function() return menu().cursor == BLISSEY end, 9)
  Kit.tap("a", 10)
  check(Kit.press("a", function() return menu().mode == "yesno" end, 5), "it asks to change items")
  shot("give-2-ask")
  Kit.tap("a", 10)
  shot("give-3-done")
  equal(mon(BLISSEY).item, ORAN, "they are changed")
  Kit.press("a", function() return not menu().open end, 5)
end

local function sharing()
  heal()
  hurt()
  mon(BLISSEY).hp = mon(BLISSEY).maxHp
  open()
  to(BLISSEY)
  Kit.tap("a", 6)
  act("SOFTBOILED")
  Kit.tap("down", 6)
  shot("softboiled")
  Kit.tap("a", 10)
  check(mon(GYARADOS).hp > 17, "it gives HP")
  shut()
end

local function choosing()
  local chosen
  open({ mode = "move_tutor", tutor = 1 })
  shot("tutor")
  shut()
  open({ mode = "choose", onSelect = function(place) chosen = place end })
  to(GYARADOS)
  shot("choose-1")
  Kit.tap("a", 10)
  equal(chosen, GYARADOS, "the one chosen gets to who asked")
  open({ mode = "choose", minigameEligible = function(place) return place % 2 == 0 end })
  shot("choose-2-contest")
  shut()
end

local function choosingThree()
  local chosen
  local function eligible(place) return type(place) ~= "number" or place ~= XATU end
  open({ mode = "choose_multi", count = 3, eligible = eligible, onSelect = function(places) chosen = places end })
  shot("three-1")
  for _, place in ipairs({ GYARADOS, TYPHLOSION }) do
    to(place)
    Kit.tap("a", 10)
    act("ENTER")
  end
  to(BLISSEY)
  shot("three-2-two")
  Kit.tap("start", 6)
  shot("three-3-ready")
  Kit.tap("down", 6)
  equal(menu().cursor, 1, "down from READY goes to the first")
  to(BLISSEY)
  Kit.tap("a", 10)
  shot("three-4-menu")
  act("ENTER")
  equal(menu().cursor, 7, "after the third it is on READY")
  shot("three-5-all")
  Kit.tap("b", 10)
  shot("three-6-leave")
  Kit.tap("right", 6)
  Kit.tap("a", 10)
  Kit.press("down", function() return menu().cursor == 7 end, 9)
  Kit.tap("a", 10)
  equal(table.concat(chosen or {}, " "), "3 1 2", "in the order they were chosen")
end

-- An EGG, a team of one, and one with no room for "Lv100".
local function others()
  local party = Kit.session().party
  local egg = {}
  for key, value in pairs(party[HERACROSS]) do egg[key] = value end
  egg.isEgg, egg.eggCycles = true, 8
  open({ party = { party[SWAMPERT], egg } })
  shot("egg-1-two")
  Kit.tap("down", 6)
  shot("egg-2")
  Kit.tap("a", 10)
  shot("egg-3-menu")
  Kit.tap("b", 6)
  shut()
  open({ party = { party[SWAMPERT] } })
  Kit.tap("down", 6)
  equal(menu().cursor, 1, "one alone stays")
  shot("alone")
  shut()
end

local function lessons()
  menu().showPokedude(Kit.session().party, { session = Kit.session(), plan = "switch" })
  U.wait(4)
  shot("lesson", true)
  menu().close()
  U.wait(6)
end

local function classic()
  local rows, ctx = {}, { game = Kit.game, options = Kit.session().options }
  for _, row in ipairs(require("src.ui.game3.option_rows").build(ctx)) do rows[row.id] = row end
  for _, key in ipairs({ "menu", "screens" }) do
    rows["adv_across_the_sea." .. key].step(ctx, 1)
    open()
    shot("classic-" .. key, true)
    Kit.tap("down", 6)
    shut()
    rows["adv_across_the_sea." .. key].step(ctx, 1)
  end
end

local function atCommand()
  return M.Battle.isActive() and M.Battle._phase == "command" and M.BattleUi._mode == "menu"
end

local function battle()
  heal()
  hurt()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = 16, level = 3 }, {})
  check(Kit.press("a", atCommand, 400), "a battle begins")
  U.wait(60)
  Kit.tap("down", 10)
  Kit.tap("a", 3)
  shot("battle-1-first")
  U.wait(30)
  shot("battle-2-list")
  Kit.tap("a", 10)
  act("SHIFT")
  shot("battle-3-already")
  Kit.tap("a", 10)
  to(BLISSEY)
  Kit.tap("a", 10)
  shot("battle-4-menu")
  Kit.tap("down", 6)
  Kit.tap("a", 60)
  check(summary().isOpen(), "SUMMARY opens")
  Kit.tap("b", 20)
  shot("battle-5-back")
  Kit.tap("b", 20)
  check(Kit.waitFor(atCommand, 90), "B goes back to the battle")
  Kit.shot("padparty-battle-6-after")
  open({ mode = "battle_faint", battle = true })
  shot("battle-7-fainted")
  Kit.tap("b", 6)
  check(menu().open, "one has to be sent")
  menu().close()
  open({ mode = "battle_switch", battle = true, layout = "double" })
  Kit.tap("down", 6)
  Kit.tap("down", 6)
  equal(menu().cursor, 3, "two at once go down the same list")
  shot("battle-8-double")
  menu().close()
end

return Kit.run("padparty", { setup, fromStart, columns, switching, items, machine, medicine, candy, giving, sharing,
  choosing, choosingThree, others, lessons, classic, battle })
