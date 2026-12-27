-- The RADIO's music by the buttons, in Kanto and in Hoenn: a song goes on
-- from map to map, through a door, on the BICYCLE, over the water, after a
-- battle and after CONTINUE; the next one comes by itself; SELECT is silence,
-- another region too; and the march and the lullaby.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/airmusic.lua
local RadioKit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "radio_kit.lua")
local J, Kit = RadioKit.J, RadioKit.Kit
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local open, close, tune, read = RadioKit.open, RadioKit.close, RadioKit.tune, RadioKit.read

local BICYCLE, PIDGEY = 360, 16
local LONGEST = 200 * 60 -- frames, more than any song's
local SPUN = 70 -- frames until the notes are all over the studio
local hour = 12

local function audio() return require("src.core.game3.audio") end
local function heard() return audio().currentMapMusic() end
local function rate() return require("src.core.game3.encounters").encounterRate(10) end
local function songs(region, kind)
  local byName, out = M.Constants.of("emerald").songs.byName, {}
  for _, song in ipairs(require("mods.adv_across_the_sea.src.RadioSongs")[region][kind]) do
    out[byName[song.song]] = song.name
  end
  return out
end

local function setUp()
  J.begin("JO_GOLDENROD_CITY", 14, 20)
  Kit.setFlag(J.flagId("RADIO_GIVEN"))
  RadioKit.setClock(function() return hour end)
  require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", 60000)
  Kit.go("FR_PALLET_TOWN", 12, 3, "up")
end

-- What sounds is of that list, and the screen says its name.
local function plays(region, kind, shot)
  U.wait(SPUN)
  local name = songs(region, kind)[heard()]
  check(name ~= nil, region .. "'s " .. kind .. " sounds: " .. tostring(name or heard()))
  check(name and read():find(name, 1, true) ~= nil, "and is named")
  if shot then Kit.shot("airmusic-" .. shot) end
end

local function chill()
  open("radio")
  tune("CHILL MUSIC")
  plays("kanto", "chill", "1-chill")
  local first = heard()
  Kit.tap("a", SPUN)
  check(heard() ~= first, "A is for the next one")
  plays("kanto", "chill", "1-next")
  close()
end

local function shore(x, y)
  return M.Collision.isWalkable(x, y) and not M.Objects.at(x, y) and M.Collision.isWater(x, y + 1)
    and not M.Collision.isWater(x, y)
end

local function toShore()
  for y = 1, 30 do
    for x = 1, 30 do
      if M.Collision.inBounds(x, y + 1) and shore(x, y) then return Kit.go(M.Map.current, x, y, "down") end
    end
  end
end

local function walks()
  local song = heard()
  Kit.go("FR_ROUTE_1", 12, 2, "up")
  for _ = 1, 6 do Kit.step("up") end
  equal(M.Map.current, "FR_VIRIDIAN_CITY", "up the road")
  equal(heard(), song, "it is the same song")
  Kit.shot("airmusic-2-road")
  Kit.go("FR_PALLET_TOWN_PLAYERS_HOUSE_1F", 4, 6, "up")
  equal(heard(), song, "in a house too")
  Kit.go("FR_PEWTER_CITY", 20, 20, "down")
  equal(heard(), song, "and in the next town")
  local use = require("src.core.game3.item_use").useField
  use(Kit.session(), Kit.session().bag, BICYCLE)
  U.wait(SPUN)
  check(M.Player.biking, "on the BICYCLE")
  equal(heard(), song, "with the song")
  use(Kit.session(), Kit.session().bag, BICYCLE)
  U.wait(SPUN)
  equal(heard(), song, "and off it")
end

local function water()
  local song = heard()
  Kit.go("FR_PALLET_TOWN", 12, 3, "up")
  toShore()
  M.Player.startSurfing(Kit.game)
  audio().startSurfMusic()
  U.wait(SPUN)
  check(M.Player.surfing, "over the water")
  equal(heard(), song, "with the song")
  Kit.shot("airmusic-3-water")
  M.Player.surfing = false
  audio().stopSurfMusic()
  Kit.go("FR_ROUTE_1", 12, 20, "up")
  equal(heard(), song, "and ashore")
end

local function battle()
  local song = heard()
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = PIDGEY, level = 2 }, {})
  Kit.waitFor(M.Battle.isActive, 600)
  U.wait(60)
  check(heard() ~= song, "a battle has its own")
  require("tests.drivers.em_story_util").settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  U.wait(SPUN)
  equal(heard(), song, "after it, the RADIO's is back")
end

local function nextOne()
  open("radio")
  tune("BATTLE MUSIC")
  plays("kanto", "battle", "4-battle")
  close()
  local song = heard()
  check(Kit.waitFor(function() return heard() ~= song end, LONGEST), "it ends, and there is another one")
  U.wait(SPUN)
  check(songs("kanto", "battle")[heard()], "of the same station")
end

local function continued()
  Kit.saveAndContinue()
  U.wait(3 * SPUN)
  check(songs("kanto", "battle")[heard()], "after CONTINUE the station is still on")
end

local function silence()
  open("radio")
  Kit.tap("select", SPUN)
  check(read():find("music is off", 1, true), "SELECT is for silence")
  Kit.shot("airmusic-5-off")
  close()
  check(not songs("kanto", "battle")[heard()], "the map has its song")
  open("radio")
  Kit.tap("a", SPUN)
  plays("kanto", "battle")
  close()
  Kit.go("EM_OLDALE_TOWN", 8, 9)
  U.wait(SPUN)
  check(songs("hoenn", "chill")[heard()] == "OLDALE TOWN", "Hoenn does not hear Kanto's")
end

local function sing()
  Kit.go("FR_PALLET_TOWN", 12, 3, "up")
  local before = rate()
  open("radio")
  tune("LET'S ALL SING!")
  U.wait(SPUN)
  Kit.shot("airmusic-6-sing")
  local more = read():find("More wild", 1, true)
  close()
  equal(rate(), more and before * 2 or before / 2, "FERN's song calls the wild ones, or sends them away")
end

local function hoenn()
  Kit.go("EM_OLDALE_TOWN", 8, 9)
  local before = rate()
  open("radio")
  tune("CHILL MUSIC")
  plays("hoenn", "chill", "7-chill")
  tune("BATTLE MUSIC")
  plays("hoenn", "battle", "7-battle")
  tune("HOENN SOUND")
  U.wait(SPUN)
  Kit.shot("airmusic-7-march")
  close()
  equal(rate(), before * 2, "the march, by day")
  hour = 21
  U.wait(SPUN)
  equal(rate(), before / 2, "the lullaby, by night, comes by itself")
  open("radio")
  U.wait(SPUN)
  Kit.shot("airmusic-7-lullaby")
  tune("HOENN ON AIR")
  close()
  equal(rate(), before, "a station of talk has no effect")
  check(songs("hoenn", "chill")[heard()] == "OLDALE TOWN", "and leaves the map its song")
end

return Kit.run("airmusic", { setUp, chill, walks, water, battle, nextOne, continued, silence, sing, hoenn })
