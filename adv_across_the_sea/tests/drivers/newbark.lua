-- New Bark Town's story, played by the buttons: Elm asks for help, one of the
-- three is chosen, and his aide gives potions.  Then everybody in Johto is
-- talked to and every sign is read.  The errand is errand.lua's.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/newbark.lua
--
-- SHOT_DIR gets a picture of each scene.  All of Johto takes some minutes:
-- STAGE=0 to 5 are runs of their own, and STAGE=5 MAPS=JO_[A-C] a piece of one.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
Kit.onlyJohto()
local U, M = Kit.U, Kit.M
local Font = require("src.ui.game3.frlg_font")
local TOWN, LAB = "JO_NEW_BARK_TOWN", "JO_ELMS_LAB"
local FLAGS, VARS = 0x3000, 0x30000
local CYNDAQUIL = 155
-- Where a picture of each room is taken from, to see most of it.
local ROOMS = {
  [LAB] = { 6, 6 }, JO_PLAYERS_HOUSE_1F = { 6, 5 }, JO_PLAYERS_HOUSE_2F = { 6, 4 }, JO_ELMS_HOUSE = { 5, 3 },
  JO_FRIENDS_HOUSE = { 5, 2 }, JO_NEW_BARK_NEIGHBORS = { 5, 3 },
}
local WIDEST = 208 -- pixels of a line in the box

local function source(name) return require("mods.adv_across_the_sea.src." .. name) end
local function story() return source("JohtoStory") end
local function flag(name) return Kit.flag(FLAGS + story().flags[name]) end
local function var(name) return M.Flags.getVar(M.Space.store, nil, VARS + story().vars[name]) end

local function talk(way)
  Kit.step(way)
  Kit.said = {}
  Kit.tap("a", 20)
end

local function choosing() return M.Stack.has("across_the_sea_trio") end

local function firstVisit()
  Kit.check(flag("SILVER_OFF_ROAD") and var("ELM") == 0, "a save that has not met Johto is ready for it")
  M.Session = Kit.session()
  M.Session.party = {}
  Kit.go(TOWN, 19, 13, "up")
  Kit.shot("town")
  Kit.go(TOWN, 17, 8, "right")
  Kit.shot("window")
  talk("right")
  Kit.finish()
  Kit.check(Kit.wasSaid("where he keeps them"), "Silver is at the window")
  Kit.go(TOWN, 20, 12, "up")
  Kit.step("up")
  Kit.waitFor(function() return M.Map.current == LAB and M.Message.isOpen() end, 900)
  U.wait(60)
  M.Message.skipReveal()
  U.wait(20)
  Kit.shot("elm")
  Kit.press("a", choosing)
  Kit.check(choosing(), "he lets the player choose which three")
  U.wait(60)
  Kit.shot("three")
  Kit.press("a", function() return not choosing() end) -- Johto's, which he shows first
  Kit.finish()
  Kit.check(Kit.wasSaid("My own three"), "his own three are on the table")
  Kit.equal(var("ELM"), 1, "Elm has asked for help")
  Kit.equal(Kit.where(), LAB .. " 7,4", "in front of him")
end

local function choose()
  Kit.go(LAB, 10, 5, "up")
  talk("up")
  Kit.waitFor(function() return M.Boxes.isOpen() end, 300)
  Kit.shot("ball")
  Kit.press("a", function() return #M.Session.party > 0 end, 60)
  Kit.press("a", function() return Kit.wasSaid("nickname") and M.Boxes.isOpen() end, 60)
  Kit.finish("b")
  local mon = M.Session.party[1]
  Kit.equal(mon and mon.species, CYNDAQUIL, "Cyndaquil is the player's")
  Kit.check(flag("FIRE_TAKEN") and not flag("WATER_TAKEN"), "and its ball is not on the table")
  Kit.equal(var("ELM"), 2, "the errand has begun")
  Kit.shot("chosen")
  Kit.go(LAB, 2, 10, "up")
  talk("up")
  Kit.finish("a")
  Kit.check(flag("AIDE_GAVE"), "the aide gives potions")
  Kit.go(TOWN, 15, 12, "right")
  Kit.check(flag("SILVER_GONE"), "nobody is at the window any more")
end

-- The friend outside: Lyra, or Ethan for whoever plays as her.
local function friend()
  local saved = Kit.session().modData
  saved.adv_across_the_sea = saved.adv_across_the_sea or {}
  local own = saved.adv_across_the_sea
  local played = own.character
  for _, row in ipairs({ { played, "LYRA" }, { "lyra", "ETHAN" } }) do
    own.character = row[1]
    Kit.go(TOWN, 31, 13, "right")
    talk("right")
    U.wait(60)
    M.Message.skipReveal()
    U.wait(20)
    Kit.shot("friend-" .. row[2]:lower())
    Kit.check(Kit.wasSaid(row[2] .. ": "), row[2] .. " is the friend")
    Kit.finish()
  end
  own.character = played
end

-- Without a POKéMON of theirs nobody goes on to Route 29.
local function stopped()
  Kit.go(TOWN, 9, 15, "left")
  for _ = 1, 3 do Kit.step("left") end
  Kit.shot("stopped")
  Kit.finish()
  Kit.check(Kit.wasSaid("You can't go without one"), "a neighbour stops who has none")
  Kit.check(Kit.wasSaid("PROF. ELM was asking"), "and says where to go")
  Kit.equal(Kit.where(), TOWN .. " 9,15", "and brings them back")
end

-- Everybody, before and after, by their scripts.
local function run(key)
  Kit.said = {}
  M.Space.startScript(key)
  U.wait(4)
  Kit.waitFor(function() return #Kit.said > 0 or not Kit.busy() end, 300) -- who walks first, then talks
  Kit.press("b", function() return choosing() or not Kit.busy() end, 400)
  Kit.press("a", function() return not choosing() end) -- B does not leave Elm's question
  Kit.finish("b")
end

-- What is picked up, fights or sells is for other drivers.
-- EUSINE in the cellar walks first (ecruteak.lua), as does Silver in Olivine
-- (olivine.lua); the ELECTRODE of the hideout fight (mahogany.lua), and Silver
-- in the den (silver_week.lua).  The store's lift opens a menu (goldenrod.lua).
local OTHERS = { "LAB:person[456]", "MART:person1", "BURNED_TOWER_B1F:person4", "OLIVINE_CITY:person1$",
  "HIDEOUT_B2F:person[89]", "HIDEOUT_B2F:person10", "DRAGONS_DEN_B1F:person3$", "STORE_LIFT:sign1" }
local LEFT_OUT = { trainerbattle = true, setorcopyvar = true, pokemart = true }
local function isLeftOut(row)
  for _, who in ipairs(OTHERS) do
    if row.scriptKey:find(who) then return true end
  end
  return LEFT_OUT[M.Space.bundle.scripts[row.scriptKey][1].op]
end

local function asks(place)
  local maps = os.getenv("MAPS")
  return not maps or place.id:find(maps) ~= nil
end

-- Elm's errand changes what is said only on its way; the rest of Johto is
-- asked once, when it is over.
local ERRAND = { "NEW_BARK", "ELMS", "PLAYERS_HOUSE", "FRIENDS_HOUSE", "ROUTE_29",
  "CHERRYGROVE", "ROUTE_30", "MR_POKEMON" }
local LAST = 5
local function changes(place, stage)
  if stage == LAST then return true end
  for _, words in ipairs(ERRAND) do
    if place.id:find(words) then return true end
  end
  return false
end

-- STAGE=<value of ELM> asks about that moment alone, MAPS=<words of its name>
-- about some places.
local function everybody()
  local count, silent, wide = 0, 0, 0
  local texts = M.Space.bundle.text
  local only = tonumber(os.getenv("STAGE"))
  for stage = only or 0, only or LAST do
    for _, place in ipairs(source("Johto").places) do
      if not asks(place) or not changes(place, stage) then goto next end
      local door = place.doors[1]
      Kit.go(place.id, door and door[1] or 30, door and door[2] + (place.grid and 1 or -1) or 10)
      M.Flags.setVar(M.Space.store, nil, VARS + story().vars.ELM, stage)
      for _, list in ipairs({ "objects", "bgEvents" }) do
        for _, row in ipairs(M.Space.bundle.events[place.id][list]) do
          if row.scriptKey and row.scriptKey:find("^johto:") and not isLeftOut(row) then
            run(row.scriptKey)
            count = count + 1
            if #Kit.said == 0 then silent = silent + 1 print("silent", row.scriptKey) end
          end
        end
      end
      ::next::
    end
  end
  for key, words in pairs(texts) do
    if tostring(key):find("^johto:") then
      if Font.measure(words) > WIDEST then wide = wide + 1 print("wide", key, Font.measure(words)) end
    end
  end
  Kit.check((os.getenv("MAPS") or count > 60) and silent == 0,
    ("%d talks and signs, %d said nothing"):format(count, silent))
  Kit.equal(wide, 0, "lines that do not fit the box")
end

-- Each room with its people, once the errand has begun.
local function rooms()
  M.Flags.setVar(M.Space.store, nil, VARS + story().vars.ELM, 3)
  for id, at in pairs(ROOMS) do
    Kit.go(id, at[1], at[2], "up")
    Kit.shot("room-" .. id)
  end
end

local function saving()
  Kit.go("JO_ELMS_HOUSE", 5, 6)
  Kit.saveAndContinue()
  Kit.equal(M.Map.current, "JO_ELMS_HOUSE", "a save made in a house of Johto goes on there")
  Kit.equal(var("ELM"), 3, "with its story")
end

return Kit.run("newbark", { firstVisit, friend, stopped, choose, everybody, rooms, saving })
