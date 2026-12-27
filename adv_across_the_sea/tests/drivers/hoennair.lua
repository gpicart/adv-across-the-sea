-- Hoenn's RADIO by the buttons, with the game's own tables: GABBY and TY's
-- news with all there can be to tell, PROF. BIRCH's FIELD NOTES and the five
-- kinds of CONTEST HOUR.  Every page fits beside the studio.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/hoennair.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit = J.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local TOWN, LAYER = "EM_OLDALE_TOWN", "adv_radio"
local SPOKEN, STILL, RIGHT_EDGE = 110, 20, 226 -- frames of a page, and of a picture; where the page ends
local KINDS = { "COOL", "BEAUTY", "CUTE", "SMART", "TOUGH" }

local hoenn

local function menu() return require("src.ui.game3.start_menu") end
local function open(id)
  Kit.finish()
  Kit.tap("start", 30)
  for index, entry in ipairs(menu().ENTRIES) do
    if entry.id == id then menu().cursor = index end
  end
  U.wait(4)
  Kit.tap("a", STILL)
end

local function close()
  for _ = 1, 3 do Kit.tap("b", STILL) end
end

-- The words that are on the screen; none goes past the page.
local function read()
  local font, out = require("src.ui.game3.frlg_font"), {}
  local draw = font.draw
  function font.draw(text, x, y, look)
    out[#out + 1] = text
    if x + font.measure(text, look) > RIGHT_EDGE then check(false, "it is cut: " .. text) end
    return draw(text, x, y, look)
  end
  M.Stack.top().mod.draw()
  font.draw = draw
  return table.concat(out, " ")
end

local function hears(text, shot)
  local words
  for _ = 1, 60 do
    words = read()
    if words:find(text, 1, true) then break end
    Kit.tap("a", 2)
  end
  check(words:find(text, 1, true) ~= nil, "it is heard: " .. text)
  if shot then
    U.wait(SPOKEN)
    Kit.shot("hoennair-" .. shot)
  end
end

local function whole(count)
  for _ = 1, count do
    read()
    Kit.tap("a", 2)
  end
  equal((M.Stack.top() or {}).id, LAYER, "it goes on and on")
end

local function setUp()
  J.begin("JO_GOLDENROD_CITY", 14, 20)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  for _, row in ipairs(Kit.game.mods.exports.adv_across_the_sea.regions()) do
    if row.id == "hoenn" then hoenn = row end
  end
  Kit.go(TOWN, 8, 9)
end

local function quietDay()
  Kit.session().outbreak = nil
  open("radio")
  hears("HOENN ON AIR", "1-gabby")
  hears("SHOAL CAVE", "1-tide")
  hears("DEWFORD", "1-trend")
  whole(40)
  close()
end

-- A sale today and another one to come, an outbreak, the island and BADGES.
local function fullDay()
  local tv, session = require("src.core.game3.rse.tv"), Kit.session()
  local species = M.Constants.of(require("src.core.GameVersion").get()).species.byName.SPECIES_SURSKIT
  session.outbreak = { species = species, map = "EM_ROUTE_102" }
  local news = tv.state(session).pokeNews
  news[0] = { kind = tv.POKENEWS_LILYCOVE, state = tv.POKENEWS_STATE_ACTIVE, dayCountdown = 0 }
  news[1] = { kind = tv.POKENEWS_SLATEPORT, state = tv.POKENEWS_STATE_UPCOMING, dayCountdown = 2 }
  local natives = require("src.core.game3.scripting.natives_field_rse")
  local isPresent = natives.isMirageIslandPresent
  function natives.isMirageIslandPresent() return true end
  for number = 1, 3 do hoenn.setBadge(number) end
  open("radio")
  hears("SURSKIT", "2-outbreak")
  hears("island off")
  hears("Today there's", "2-sale")
  hears("In 2 days")
  hears("3 BADGES", "2-player")
  whole(60)
  close()
  natives.isMirageIslandPresent = isPresent
end

local function birch()
  open("radio")
  Kit.tap("r", 4)
  hears("FIELD NOTES", "3-birch")
  hears("I can see", "3-sees")
  whole(150)
  close()
end

local function contests()
  open("radio")
  Kit.tap("r", 4) -- the dial stays where it was
  for number, kind in ipairs(KINDS) do
    hears("the " .. kind, "4-" .. number)
    hears("POKéBLOCKs", "4-" .. number .. "-block")
    hears("hearts!", "4-" .. number .. "-move")
    hears("those two")
  end
  whole(100)
  close()
end

return Kit.run("hoennair", { setUp, quietDay, fullDay, birch, contests })
