-- The music of Johto's RADIO: Crystal's songs under who speaks, on CHILL
-- MUSIC, on BATTLE MUSIC and on BEN's station; a song goes on over the roads,
-- in a house, on the BICYCLE, over the water and after a battle.  Without
-- Crystal, NONE=1, there are the songs that Johto has then.
--
--   REGION_GAMES="firered crystal" CRYSTAL_ROM=<path> EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/johtoair.lua
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local RadioKit = dofile(HERE .. "radio_kit.lua")
local J, Kit = RadioKit.J, RadioKit.Kit
Kit.onlyJohto()
local Songs, crystal = dofile(HERE .. "lib/songs.lua"), dofile(HERE .. "lib/crystal_songs.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local open, close, tune, read = RadioKit.open, RadioKit.close, RadioKit.tune, RadioKit.read
local SOURCE = "mods.adv_across_the_sea.src."

local BICYCLE, HOOTHOOT = 360, 163
local SPUN, LONGEST = 70, 400 * 60 -- frames: until a song is on, and more than any lasts
local LIST = crystal and "johto" or "johtoLent"
local hour = 8

local function audio() return require("src.core.game3.audio") end
local function heard() return audio().currentMapMusic() end
local function rate() return require("src.core.game3.encounters").encounterRate(10) end
local function number(name) return crystal and crystal[name] or M.Constants.of("emerald").songs.byName[name] end

local function setUp()
  equal(not crystal, os.getenv("NONE") == "1", "whether Crystal is there")
  Songs.listen()
  J.begin("JO_NEW_BARK_TOWN", 12, 12)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
  RadioKit.setClock(function() return hour end)
  require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", 60000)
end

-- The song under each program of talk.
local function talks()
  local Backgrounds = require(SOURCE .. "RadioBackgrounds")
  local function under(program, shot)
    tune(program)
    U.wait(SPUN)
    local song = number(crystal and Backgrounds.CRYSTAL[program] or Backgrounds.OWN[program])
    equal(heard(), song, "under " .. program)
    check(Songs.isHeard(song), "it sounds")
    if shot then Kit.shot("johtoair-1-" .. shot) end
  end
  open("radio")
  under("POKéDEX SHOW")
  under("LUCKY NUMBER SHOW", "lucky")
  under("BUENA's PASSWORD")
  hour = 12
  close()
  open("radio")
  under("OAK's POKéMON TALK")
  close()
end

-- Two turns of the song that is on, in seconds.
local function length()
  return require(SOURCE .. "RadioWaves").length(audio(), require("src.core.game3.m4a_player"),
    require("src.core.game3.m4a_seq"), heard())
end

-- What sounds is of that list, and the screen says its name.
local function plays(kind, shot)
  U.wait(SPUN)
  local name
  for _, song in ipairs(require(SOURCE .. "RadioSongs")[LIST][kind]) do
    if number(song.song) == heard() then name = song.name end
  end
  check(name ~= nil, kind .. " sounds: " .. tostring(name or heard()))
  check(name and read():find(name, 1, true) ~= nil, "and is named")
  check(Songs.isHeard(heard()), "and is not silence")
  local seconds = length() or 0
  check(seconds > 10 and seconds < 400, ("two turns of it: %d seconds"):format(seconds))
  if shot then Kit.shot("johtoair-" .. shot) end
end

local function chill()
  open("radio")
  tune("CHILL MUSIC")
  plays("chill", "2-chill")
  local first = heard()
  Kit.tap("a", SPUN)
  check(heard() ~= first, "A is for the next one")
  plays("chill", "2-next")
  close()
end

local function ride(song)
  local use = require("src.core.game3.item_use").useField
  use(Kit.session(), Kit.session().bag, BICYCLE)
  U.wait(SPUN)
  check(M.Player.biking, "on the BICYCLE")
  equal(heard(), song, "with the song")
  Kit.shot("johtoair-3-bicycle")
  use(Kit.session(), Kit.session().bag, BICYCLE)
  U.wait(SPUN)
  equal(heard(), song, "and off it")
end

local function sail(song)
  M.Player.startSurfing(Kit.game)
  audio().startSurfMusic()
  U.wait(SPUN)
  equal(heard(), song, "over the water, with the song")
  M.Player.surfing = false
  audio().stopSurfMusic()
  U.wait(SPUN)
  equal(heard(), song, "and ashore")
end

local function walks()
  local song = heard()
  Kit.go("JO_ROUTE_29", 30, 10, "left")
  equal(heard(), song, "on the road it is the same song")
  ride(song)
  sail(song)
  Kit.go("JO_PLAYERS_HOUSE_1F", 4, 6, "up")
  equal(heard(), song, "in a house too")
  Kit.go("JO_VIOLET_CITY", 24, 27, "up")
  equal(heard(), song, "and in the next town")
  Kit.shot("johtoair-3-town")
end

local function battle()
  local song = heard()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = HOOTHOOT, level = 2 }, {})
  Kit.waitFor(M.Battle.isActive, 600)
  U.wait(SPUN)
  equal(heard(), number(crystal and "JohtoWildBattle" or "MUS_RG_VS_WILD"), "a battle has its own")
  require("tests.drivers.em_story_util").settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  U.wait(SPUN)
  equal(heard(), song, "after it, the RADIO's is back")
end

local function battles()
  open("radio")
  tune("BATTLE MUSIC")
  plays("battle", "4-battle")
  local song = heard()
  check(Kit.waitFor(function() return heard() ~= song end, LONGEST), "it ends, and there is another one")
  plays("battle")
  close()
  Kit.saveAndContinue()
  U.wait(3 * SPUN)
  open("radio")
  plays("battle")
  close()
end

local function ben()
  Kit.go("JO_ROUTE_29", 30, 10, "left")
  local before, isMarch = rate(), os.date("*t").wday % 2 == 1
  open("radio")
  tune("POKéMON MUSIC")
  local song = require(SOURCE .. "RadioSongs")[LIST][isMarch and "march" or "lullaby"]
  U.wait(SPUN)
  equal(heard(), number(song.song), "BEN plays " .. song.name)
  check(Songs.isHeard(heard()), "and it sounds")
  Kit.shot("johtoair-5-ben")
  close()
  equal(rate(), isMarch and before * 2 or before / 2, "it calls the wild ones, or sends them away")
  Kit.go("EM_OLDALE_TOWN", 8, 9)
  U.wait(SPUN)
  equal(heard(), M.Constants.of("emerald").songs.byName.MUS_OLDALE, "Hoenn does not hear it")
end

return Kit.run("johtoair", { setUp, talks, chill, walks, battle, battles, ben })
