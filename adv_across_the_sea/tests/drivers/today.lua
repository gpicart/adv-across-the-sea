-- The POKéPAD's TODAY: nothing in a new game, a day in Hoenn and in Johto,
-- the other days, what is done, and what another mod adds.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/today.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local MONDAY, TUESDAY, THURSDAY, FRIDAY, SURSKIT = 2, 3, 5, 6, 311
local ROWS, LINE = 5, 202 -- of the list, and pixels of the bottom line
local SEEKER = { 0x2292, 0x2896, 0x2897 } -- the VS. SEEKER, CELADON and FUCHSIA CITY

-- Mods have a clock of their own, so the day is the real one.
local WEEKDAY = os.date("*t").wday

local function menu() return require("src.ui.game3.start_menu") end
local function layer() return (M.Stack.top() or {}).id end
local function flagOf(name) return require("src.core.game3.constants").of("emerald"):flag(name) end

-- The words of the screen, as the game's font is asked to write them.
local function read()
  local font, out = require("src.ui.game3.frlg_font"), {}
  local own = font.draw
  function font.draw(text, ...)
    out[#out + 1] = text
    return own(text, ...)
  end
  M.Stack.top().mod.draw()
  font.draw = own
  return table.concat(out, "|")
end

local function shows(text, isThere)
  local words = read()
  check((words:find(text, 1, true) ~= nil) == (isThere ~= false),
    text .. (isThere == false and " is not there" or " is there"))
end

local function open()
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == "today" then menu().cursor = index end
  end
  U.wait(4)
  Kit.shot("today-0-tile")
  Kit.tap("a", 20)
  return check(layer() == "adv_today", "TODAY opens")
end

local function close()
  Kit.tap("b", 12)
  equal(layer(), "start", "B goes back to the POKéPAD")
  Kit.tap("b", 20)
end

-- To another day's tab, from today's.
local function turnTo(day)
  for _ = 1, (day - WEEKDAY) % 7 do Kit.tap("right", 6) end
  U.wait(6)
end

local function newGame()
  Kit.go("FR_PALLET_TOWN", 8, 12)
  open()
  shows("Nothing you know of.")
  Kit.shot("today-1-new")
  close()
end

-- Hoenn, with an outbreak and a sale on the television.
local function hoenn()
  local session, tv = Kit.session(), require("src.core.game3.rse.tv")
  for _, town in ipairs({ "RUSTBORO_CITY", "FALLARBOR_TOWN", "LILYCOVE_CITY", "MOSSDEEP_CITY", "FORTREE_CITY" }) do
    Kit.setFlag(flagOf("FLAG_VISITED_" .. town))
  end
  local route = require("src.core.game3.constants").of("emerald").map_groups.byName.MAP_ROUTE102
  session.outbreakPokemonSpecies, session.outbreakPokemonProbability = SURSKIT, 50
  session.outbreakLocationMapGroup, session.outbreakLocationMapNum = route.group, route.num
  tv.syncOutbreak(session)
  session.pokeNews = session.pokeNews or {}
  session.pokeNews[0] = { kind = tv.POKENEWS_LILYCOVE, state = tv.POKENEWS_STATE_ACTIVE, days = 1, dayCountdown = 0 }
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  open()
  for _, text in ipairs({ "OUTBREAK", "Route 102", "ROOFTOP SALE", "SHOAL CAVE", "One ticket", "Many wild SURSKIT" }) do
    shows(text)
  end
  Kit.shot("today-2-hoenn")
  Kit.tap("right", 10)
  shows("OUTBREAK", false)
  Kit.shot("today-2-hoenn-tomorrow")
  close()
end

-- Each place of Johto is on the list once the player has been there.
local function johto()
  local places = { { "JO_ROUTE_36", 20, 9 }, { "JO_GOLDENROD_UNDERGROUND", 8, 17 }, { "JO_ROUTE_29", 30, 9 } }
  for _, place in ipairs(places) do
    Kit.go(unpack(place))
    Kit.finish()
  end
  open()
  turnTo(TUESDAY)
  shows("TUSCANY")
  shows("BUG CONTEST", false)
  close()
  Kit.go("JO_NATIONAL_PARK", 20, 20)
  open()
  shows("HAIRCUTS", WEEKDAY ~= MONDAY)
  Kit.shot("today-3-johto")
  turnTo(TUESDAY)
  shows("BUG CONTEST")
  Kit.tap("down", 10)
  shows("TUSCANY of Tuesday is on Route 29.")
  Kit.shot("today-3-johto-tuesday")
  Kit.tap("l", 10)
  shows("BUG CONTEST", false)
  close()
  open()
  turnTo(THURSDAY)
  shows("ARTHUR")
  Kit.shot("today-3-johto-thursday")
  close()
end

-- What is done today goes to the end of its region.
local function done()
  Kit.setFlag(flagOf("FLAG_DAILY_PICKED_LOTO_TICKET"))
  Kit.setFlag(flagOf("FLAG_DAILY_LILYCOVE_RECEIVED_BERRY"))
  Kit.go("EM_PETALBURG_CITY", 10, 16)
  open()
  for _ = 1, ROWS do Kit.tap("down", 6) end
  shows("Done")
  Kit.shot("today-4-done")
  Kit.game.input.state.down = true
  U.wait(180)
  Kit.game.input.state.down = false
  U.wait(6)
  if Kit.hasJohto() then shows("They have fruit again every day.") end
  Kit.shot("today-4-end")
  Kit.tap("down", 10)
  shows("Many wild SURSKIT")
  close()
end

-- Who asks goes by the day and the player's ID: the next ID by which two do.
local function askedByTwo(trainers)
  local session = Kit.session()
  local asking = trainers:ofToday().asking
  for _ = 1, 200 do
    if #asking > 1 then break end
    session.trainerId = (tonumber(session.trainerId) or 0) + 1
    asking = trainers:ofToday().asking
  end
  return asking
end

-- The trainers of Kanto's PHONE who want to fight again: those of the real
-- day, then one who waits, then all of them beaten.
local function kanto()
  local trainers = Kit.game.mods.exports.adv_across_the_sea.tests.calls.own.trainers.kanto
  Kit.go("FR_VERMILION_CITY", 20, 20)
  open()
  shows("REMATCHES", false)
  close()
  for _, id in ipairs(SEEKER) do Kit.setFlag(id) end
  for _, person in ipairs(trainers.people) do Kit.setFlag(M.Flags.trainerFlagId(person.id)) end
  local asking = askedByTwo(trainers)
  check(#asking > 1, #asking .. " want a battle today")
  open()
  shows(#asking .. " to fight")
  shows(("Call %s on the PHONE."):format(trainers:nameOf(asking[1])))
  Kit.shot("today-6-kanto-asking")
  close()
  trainers:keep("ready", asking[2], true)
  open()
  shows(("%s waits: %s."):format(trainers:nameOf(asking[2]), asking[2].place))
  Kit.shot("today-6-kanto-waits")
  Kit.tap("a", 10)
  shows(asking[1].place)
  shows("Waits there, with a hand up.")
  Kit.shot("today-7-inside")
  Kit.tap("right", 6)
  Kit.tap("up", 6)
  shows("Call first, and they'll wait there.")
  Kit.shot("today-7-inside-last")
  Kit.tap("b", 10)
  equal(layer(), "adv_today", "B goes back to the day")
  close()
  trainers:keep("ready", asking[2], nil)
  for _, person in ipairs(asking) do trainers:keep("fought", person, trainers.own.today()) end
  open()
  shows("Done")
  Kit.shot("today-6-kanto-done")
  close()
  local font, widest = require("src.ui.game3.frlg_font"), 0
  for _, person in ipairs(trainers.people) do
    widest = math.max(widest, font.measure(("%s waits: %s."):format(trainers:nameOf(person), person.place)))
  end
  check(widest <= LINE, "every name and place fits at the bottom: " .. widest)
end

-- As Advance Challenge does with the GYM LEADERS.
local function others()
  local left = 8
  Kit.game.mods.exports.adv_across_the_sea.today.add({ region = "kanto", name = "GYM LEADERS", icon = "medal",
    hint = "Each one, once a day.", state = function() return { status = left .. " to fight" } end })
  Kit.game.mods.exports.adv_across_the_sea.today.add({ region = "kanto", icon = "nothing", hint = "A page.",
    name = "A VERY LONG NAME OF ANOTHER MOD", state = function() return { status = "On now" } end })
  Kit.go("FR_VERMILION_CITY", 20, 20)
  open()
  shows("8 to fight")
  Kit.shot("today-5-kanto")
  close()
  Kit.saveAndContinue()
  open()
  turnTo(FRIDAY)
  shows(Kit.hasJohto() and "HAIRCUTS" or "SHOAL CAVE")
  close()
end

return Kit.run("today", { newGame, hoenn, Kit.inJohto(johto), done, kanto, others })
