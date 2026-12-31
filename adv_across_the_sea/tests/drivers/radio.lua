-- TEAM ROCKET in Goldenrod's RADIO TOWER, by the buttons: the news from the
-- last of the seven LEADERS, PETREL on top, the switches and the DIRECTOR
-- under the city, the lift of the DEPT. STORE, ARCHER, and the quiet after.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/radio.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, beat, flag, var, has = J.Kit, J.beat, J.flag, J.var, J.has
local look, meets, talkTo, into, climb, through = J.look, J.meets, J.talkTo, J.into, J.climb, J.through
local U, M = Kit.U, Kit.M
local TOWN, GYM, STORE = "JO_GOLDENROD_CITY", "JO_MAHOGANY_GYM", "JO_GOLDENROD_STORE_1F"
local TUNNEL, SWITCHES = "JO_GOLDENROD_UNDERGROUND", "JO_GOLDENROD_SWITCH_ROOM"
local WAREHOUSE, CELLAR = "JO_GOLDENROD_WAREHOUSE", "JO_GOLDENROD_CELLAR"
local LIFT = "JO_GOLDENROD_STORE_LIFT"
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE" }

local TUESDAY = 3
-- The day of the week for the mod, or the real one.
local date, weekday = os.date, nil
rawset(os, "date", function(format, at)
  local out = date(format, at)
  if weekday and type(out) == "table" then out.wday = weekday end
  return out
end)
local function onDay(day) weekday = day end

local function floor(number) return "JO_RADIO_TOWER_" .. number .. "F" end

local function setUp() J.begin(TOWN, 14, 20) end

-- As the news leaves it, for the parts that run alone.
local function taken(step)
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  for _, name in ipairs({ "CITY_AWAY", "TOWER_GUARD_OFF", "SCOUT_GONE" }) do Kit.setFlag(J.flagId(name)) end
  J.setVar("RADIO", step)
end

local function give(item)
  M.Bag.add(M.Session.bag, require("mods.adv_across_the_sea.src.JohtoItems").numbers()[item], 1)
end

local function before()
  Kit.go(floor(1), 1, 2, "up")
  U.wait(230)
  Kit.shot("pc")
  Kit.tap("a", 60)
  Kit.check(M.Message.isOpen(), "the PC opens")
  Kit.shot("pc-open")
  local menu = require("src.ui.game3.pc_menu")
  Kit.press("a", menu.isOpen, 20)
  Kit.check(menu.isOpen(), "and shows whose there are")
  Kit.shot("pc-menu")
  Kit.finish("b")
  look(floor(1), { { 7, 3 }, { 11, 7 } }, "desk")
  talkTo(floor(1), 6, 5, "down", "reception")
  meets(floor(2), "guard", "guard")
  look(TOWN, { { 19, 8 }, { 18, 39 } }, "entrance")
  through(TOWN, 19, 8, "up", SWITCHES, "down the northern stairs")
  through(SWITCHES, 22, 26, "up", TUNNEL, "and to the tunnel")
  through(TUNNEL, 8, 36, "up", SWITCHES, "out by the southern ones")
  through(SWITCHES, 5, 28, "down", TOWN, "to the street")
end

-- The brothers of the salon, on each day of a week from Sunday: never both.
local function salon()
  local turns = { "younger", false, "older", "younger", "older", "younger", "older" }
  for day, who in ipairs(turns) do
    onDay(day)
    Kit.go(SWITCHES, 22, 27)
    Kit.go(TUNNEL, 4, 15, "right")
    for _, name in ipairs({ "older", "younger" }) do
      Kit.equal(not flag(name:upper() .. "_BARBER_OFF"), name == who, "day " .. day .. ", the " .. name .. " one")
    end
    Kit.shot("salon-day-" .. day)
  end
end

local function shops()
  salon()
  onDay(TUESDAY)
  look(TUNNEL, { { 4, 5 }, { 4, 13 }, { 4, 23 }, { 12, 8 }, { 18, 8 }, { 5, 34 }, { 8, 36 } }, "tunnel")
  M.Session.money = 9000
  local first = M.Session.party[1]
  local fond = first.friendship
  talkTo(TUNNEL, 5, 15, "right", "older-brother")
  Kit.equal(M.Session.money, 8500, "the older one asks for 500")
  Kit.check(first.friendship > fond, "and it is fonder of the player")
  talkTo(TUNNEL, 5, 15, "right")
  Kit.equal(M.Session.money, 8500, "once a day")
  talkTo(TUNNEL, 5, 12, "right", "bargain")
  Kit.equal(M.Session.money, 5500, "a bargain")
  Kit.go(TUNNEL, 5, 22, "right")
  Kit.press("a", M.Boxes.isOpen, 20)
  Kit.shot("herbs")
  Kit.finish("b")
  for _, name in ipairs({ "eric", "teru", "issac", "donald" }) do beat(TUNNEL, name) end
  talkTo(TUNNEL, 18, 8, "up", "iron-door")
  Kit.check(not flag("BASEMENT_OPEN"), "locked")
end

local function news()
  for _, name in ipairs(BADGES) do Kit.setFlag(J.flagId(name)) end
  J.meet(GYM, "pryce")
  Kit.tap("a", 20)
  J.win("pryce")
  Kit.equal(var("RADIO"), 1, "the news")
  Kit.check(Kit.wasSaid("This is TEAM ROCKET"), "from the radio")
  Kit.check(not flag("RADIO_ROCKETS_OFF"), "they are in the city")
end

local function city()
  taken(1)
  look(TOWN, { { 17, 22 }, { 21, 20 }, { 31, 11 }, { 31, 31 }, { 33, 25 }, { 21, 40 }, { 42, 12 } }, "city")
  meets(TOWN, "rocket17", "street-guard")
end

local function tower()
  taken(1)
  through(TOWN, 14, 20, "up", floor(1), "into the TOWER")
  for i = 1, 4 do look(floor(i), { { 9, 3 }, { 15, 3 } }, "floor-" .. i) end
  beat(floor(1), "radio1")
  climb(floor(1), 17, 2, "right", floor(2), "up to the second floor")
  for i = 2, 5 do beat(floor(2), "radio" .. i) end
  climb(floor(2), 2, 2, "left", floor(3), "to the third")
  beat(floor(3), "radio6")
  beat(floor(3), "radio7")
  beat(floor(3), "marc")
  talkTo(floor(3), 15, 4, "up", "card-slot")
  Kit.check(not flag("SHUTTER_OPEN"), "nobody opens it without the CARD KEY")
  climb(floor(3), 13, 2, "right", floor(4), "to the fourth")
  for _, name in ipairs({ "radio9", "rich" }) do beat(floor(4), name) end
  climb(floor(4), 2, 2, "left", floor(5), "and to the top")
end

local function top()
  taken(1)
  into(floor(5), 1, 3, "down", "false-director")
  Kit.press("a", function() return Kit.wasSaid("Remember me") end, 100)
  U.wait(30)
  Kit.shot("petrel")
  J.win("petrel2")
  Kit.equal(var("RADIO"), 2, "PETREL tells where the DIRECTOR is")
  Kit.equal(has("ITEM_BASEMENT_KEY"), 1, "and gives the key")
  meets(floor(5), "petrel", "petrel-after")
end

local function down()
  taken(2)
  if has("ITEM_BASEMENT_KEY") == 0 then give("ITEM_BASEMENT_KEY") end
  talkTo(TUNNEL, 18, 8, "up", "iron-door-key")
  Kit.check(flag("BASEMENT_OPEN"), "the BASEMENT KEY opens it")
  Kit.shot("iron-door-open")
  through(TUNNEL, 18, 8, "up", TUNNEL, "through the iron door")
  look(TUNNEL, { { 22, 29 }, { 23, 27 } }, "basement")
  climb(TUNNEL, 23, 27, "right", SWITCHES, "down to the switches")
end

local function silver()
  taken(2)
  into(SWITCHES, 21, 4, "left", "silver")
  J.win("silver4")
  Kit.equal(var("RADIO"), 3, "Silver goes")
  Kit.shot("silver-gone")
end

-- It opens all the shutters, shuts them, and holds the others while it is on.
local function emergency()
  local function opened()
    local count = 0
    for i = 1, 11 do count = count + (flag("DOOR_" .. i) and 1 or 0) end
    return count
  end
  talkTo(SWITCHES, 21, 12, "up", "emergency-on")
  Kit.equal(opened(), 11, "the EMERGENCY switch opens all the shutters")
  look(SWITCHES, { { 17, 4 }, { 11, 4 }, { 4, 4 }, { 10, 9 }, { 18, 12 }, { 21, 12 } }, "all-open")
  talkTo(SWITCHES, 17, 2, "up", "switch-1-held")
  Kit.check(flag("SWITCH_1") and opened() == 11, "switch 1 is held")
  talkTo(SWITCHES, 21, 12, "up", "emergency-off")
  Kit.equal(opened(), 0, "off, it shuts them")
  look(SWITCHES, { { 17, 4 }, { 21, 12 } }, "all-shut")
end

local function switches()
  taken(3)
  -- EDDIE's GROWLITHE may have FLASH FIRE, and the TYPHLOSION alone would lose.
  require("tests.drivers.em_story_util").giveMon("SPECIES_METAGROSS", 60)
  look(SWITCHES, { { 14, 4 }, { 5, 4 }, { 10, 8 }, { 20, 12 } }, "switches")
  for _, name in ipairs({ "switch1", "switch2", "switch3" }) do beat(SWITCHES, name) end
  for _, cell in ipairs({ { 3, 3 }, { 11, 2 }, { 17, 1 } }) do
    talkTo(SWITCHES, cell[1], 2, "up", "switch-" .. cell[2])
    Kit.check(flag("SWITCH_" .. cell[2]), "switch " .. cell[2] .. " is on")
  end
  look(SWITCHES, { { 17, 5 }, { 11, 5 }, { 3, 5 } }, "shutters")
  beat(SWITCHES, "eddie") -- who would see the player come down
  Kit.go(SWITCHES, 3, 5, "down")
  for _ = 1, 3 do Kit.step("down") end
  Kit.check(Kit.where():find(SWITCHES .. " 3,[89]$"), "through the third shutter")
  for _, name in ipairs({ "duncan", "switch4" }) do beat(SWITCHES, name) end
  emergency()
  through(SWITCHES, 23, 11, "up", WAREHOUSE, "into the WAREHOUSE")
end

-- One floor up or down in the lift, and out of it.
local function rides(way, to)
  Kit.go(LIFT, 0, 3, "up")
  Kit.press("a", require("src.ui.game3.choice").isOpen, 20)
  Kit.tap(way)
  Kit.tap("a", 30)
  Kit.finish("a")
  through(LIFT, 2, 4, "down", to, "out on " .. to)
end

local function warehouse()
  taken(3)
  look(WAREHOUSE, { { 3, 9 }, { 12, 16 }, { 15, 3 } }, "warehouse")
  for _, name in ipairs({ "store1", "store2", "store3" }) do beat(WAREHOUSE, name) end
  meets(WAREHOUSE, "director", "director")
  Kit.check(var("RADIO") == 4 and has("ITEM_CARD_KEY") == 1, "the CARD KEY")
  climb(WAREHOUSE, 17, 3, "right", CELLAR, "to the cellar")
  look(CELLAR, { { 16, 9 }, { 8, 9 }, { 9, 8 }, { 5, 13 } }, "cellar")
  through(CELLAR, 9, 8, "up", LIFT, "to the lift")
  rides("up", STORE)
  climb(STORE, 6, 2, "up", LIFT, "and into it again")
  rides("down", CELLAR)
end

local function shutter()
  taken(4)
  if has("ITEM_CARD_KEY") == 0 then give("ITEM_CARD_KEY") end
  talkTo(floor(3), 15, 4, "up", "card-slot-key")
  Kit.check(flag("SHUTTER_OPEN"), "the CARD KEY opens the shutter")
  Kit.shot("shutter-open")
  Kit.go(floor(3), 15, 5, "right")
  for _ = 1, 2 do Kit.step("right") end
  Kit.equal(Kit.where(), floor(3) .. " 17,5", "one walks through")
  beat(floor(3), "radio8")
  climb(floor(3), 17, 2, "right", floor(4), "up behind it")
  beat(floor(4), "radio10")
  beat(floor(4), "proton")
  climb(floor(4), 14, 2, "left", floor(5), "to the studio")
end

-- A step that somebody who guards the way sees, and their battle.
local function seenBy(name, ...)
  for _, way in ipairs({ ... }) do Kit.step(way) end
  Kit.press("a", M.Battle.isActive, 60)
  Kit.shot("guard-" .. name)
  Kit.check(M.Battle.isActive(), name .. " sees who goes by")
  J.win("guard-" .. name)
  Kit.check(Kit.flag(M.Flags.trainerFlagId(J.trainerId(name))), name .. " is beaten")
  Kit.shot("guard-" .. name .. "-after")
end

-- Those who cannot be passed by, walking the way there is.
local function guards()
  taken(4)
  Kit.go(floor(4), 17, 2, "left")
  U.wait(40)
  Kit.shot("guards")
  seenBy("radio10", "down", "left")
  seenBy("proton", "left")
  for _, way in ipairs({ "left", "up", "left" }) do Kit.step(way) end
  Kit.waitFor(function() return M.Map.current == floor(5) end, 400)
  Kit.equal(M.Map.current, floor(5), "and the stairs are free")
  Kit.go(floor(3), 9, 6, "right")
  seenBy("marc", "right")
end

local function archer()
  taken(4)
  -- A HOUNDOOM takes no harm from the only one here, which is of fire.
  require("tests.drivers.em_story_util").setLevel(M.Session.party[1], 100)
  into(floor(5), 17, 5, "down", "archer")
  J.win("archer")
  Kit.shot("archer-after")
  Kit.equal(var("RADIO"), 5, "it is over")
  Kit.equal(has("ITEM_CLEAR_BELL"), 1, "a CLEAR BELL")
  Kit.check(flag("RADIO_GIVEN"), "and the RADIO, for who had none")
  Kit.check(flag("RADIO_ROCKETS_OFF") and not flag("CITY_AWAY"), "TEAM ROCKET left the city")
  Kit.check(not flag("DIRECTOR_OFF_OFFICE"), "the DIRECTOR is back in his chair")
end

local function peace()
  J.setVar("RADIO", 5)
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
  for _, name in ipairs({ "CITY_AWAY", "DIRECTOR_OFF_OFFICE" }) do Kit.setFlag(J.flagId(name), false) end
  meets(floor(3), "sunny", "sunny")
  Kit.equal(has("ITEM_TM11"), 1, "SUNNY DAY")
  meets(floor(4), "mary", "mary")
  Kit.equal(has("ITEM_SILK_SCARF"), 1, "a SILK SCARF")
  meets(floor(2), "buena", "buena")
  meets(floor(5), "directorSeated", "director-office")
  meets(floor(5), "ben", "ben")
end

local PARTS = { before = before, shops = shops, news = news, city = city, tower = tower, top = top, down = down,
  silver = silver, switches = switches, warehouse = warehouse, shutter = shutter,
  guards = guards, archer = archer, peace = peace }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("radio", only and { setUp, only }
  or { setUp, before, shops, news, city, tower, top, down, silver, switches, warehouse, shutter,
    guards, archer, peace })
