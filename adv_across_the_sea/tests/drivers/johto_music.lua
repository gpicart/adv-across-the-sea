-- The songs of Crystal in Johto: each place has its own, they sound, and so do
-- those of the battles, the victories, who sees the player and the jingles.
-- Without an import of Crystal, NONE=1, all of it is as before.
--
--   REGION_GAMES="firered crystal" CRYSTAL_ROM=<path> EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     [PART=chiefs|eusine|toll|doors|jingles] tools/driver.sh adv_across_the_sea/tests/drivers/johto_music.lua
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = dofile(HERE .. "johto_kit.lua")
local Songs = dofile(HERE .. "lib/songs.lua")
local Kit, U, M = J.Kit, J.Kit.U, J.Kit.M
local Audio = require("src.core.game3.audio")
local Story = require("tests.drivers.em_story_util")
local SOURCE = "mods.adv_across_the_sea.src."
local JohtoMusic = require(SOURCE .. "JohtoMusic")
local Johto = require(SOURCE .. "Johto")
local IS_NONE = os.getenv("NONE") == "1"

local PART = os.getenv("PART")
local own = IS_NONE and {} or assert(dofile(HERE .. "lib/crystal_songs.lua"), "Crystal is not imported")

local function hear(song, what)
  Kit.check(own[song] and Songs.isHeard(own[song]), what .. ": " .. song)
end

local VISITS = {
  { "JO_NEW_BARK_TOWN", 12, 12, "NewBarkTown" }, { "JO_ROUTE_29", 30, 10, "Route29" },
  { "JO_VIOLET_CITY", 24, 27, "VioletCity" }, { "JO_GOLDENROD_CITY", 20, 20, "GoldenrodCity" },
  { "JO_VIOLET_CENTER", 7, 6, "PokemonCenter" }, { "JO_VICTORY_ROAD", 10, 10, "VictoryRoad" },
}

local function places()
  local maps, wrong = Kit.game.data.maps, 0
  for _, place in ipairs(Johto.places) do
    local song = JohtoMusic.ofPlace(place.id)
    if song and maps[place.id].music ~= own[song] then wrong = wrong + 1 end
  end
  Kit.equal(wrong, 0, "every place has its song")
  for _, row in ipairs(VISITS) do
    Kit.go(row[1], row[2], row[3], "up")
    Kit.finish("a")
    hear(row[4], row[1])
  end
end

-- One against somebody of the story, or against something wild, begun and won.
local function battle(opts, species, song, victory)
  local foe = opts.trainerId and M.Trainers.foeFromId(opts.trainerId) or { species = species, level = 3 }
  M.Bridge.start(M.Runtime._mod, Kit.game, foe, opts)
  Kit.waitFor(function() return M.Battle.isActive() end, 900)
  hear(song, "the battle")
  if victory then
    Audio.playSong(victory[1])
    hear(victory[2], victory[1])
  end
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.finish("a")
  U.wait(60)
end

local function trainer(name)
  for i, fight in ipairs(Johto.story.fights) do
    if fight.id == name then return Johto.trainers + i end
  end
end

local function battles()
  Kit.go("JO_ROUTE_29", 30, 10, "up")
  local hour = os.date("*t").hour
  battle({ wild = true }, 16, (hour >= 18 or hour < 4) and "JohtoWildBattleNight" or "JohtoWildBattle",
    { "MUS_VICTORY_WILD", "WildPokemonVictory" })
  hear("Route29", "after it")
  for name, song in pairs({ falkner = "JohtoGymBattle", silver1 = "RivalBattle", petrel = "RocketBattle",
    lance = "ChampionBattle", joey = "JohtoTrainerBattle" }) do
    battle({ trainerId = trainer(name) }, nil, song)
  end
  local Sight = require("src.core.game3.trainer_sight")
  Kit.equal(Sight.encounterMusic(trainer("daniel")), own.LookHiker, "who sees the player")
  Kit.equal(Sight.encounterMusic(trainer("duncan")), own.LookPokemaniac, "a thief of the UNDERGROUND")
end

-- What is on while each of TEAM ROCKET's chiefs talks to the player, and that
-- a LEADER talks in silence.
local CHIEFS = {
  { "PROTON in the well", "JO_SLOWPOKE_WELL_B1F", 9, 7, "up" },
  { "PROTON in the TOWER", "JO_RADIO_TOWER_4F", trainer = "proton", after = "RocketTheme" },
  { "PETREL in his office", "JO_ROCKET_HIDEOUT_B3F", 11, 11, "up", vars = { ROCKETS = 5 }, steps = true },
  { "ARIANA", "JO_ROCKET_HIDEOUT_B2F", 15, 19, "up", vars = { ROCKETS = 6 }, steps = true },
  { "PETREL in the TOWER", "JO_RADIO_TOWER_5F", 1, 3, "down", vars = { RADIO = 1 }, steps = true,
    says = "Remember me", after = "RocketTheme" },
  { "ARCHER", "JO_RADIO_TOWER_5F", 17, 5, "down", vars = { RADIO = 4 }, steps = true, isDuo = true },
}

local function winAtOnce()
  Kit.press("a", M.Battle.isActive, 300)
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.finish("a")
end

-- ARIANA fights beside ARCHER: by the buttons, and strong enough for one alone.
local function winBoth()
  Story.setLevel(M.Session.party[1], 100)
  J.win("archer")
end

local function chief(row)
  Kit.finish("a")
  for name, value in pairs(row.vars or {}) do J.setVar(name, value) end
  if row.trainer then J.meet(row[2], row.trainer) else Kit.go(row[2], row[3], row[4], row[5]) end
  if row.steps then Kit.step(row[5]) else Kit.tap("a", 20) end
  Kit.waitFor(M.Message.isOpen, 900)
  if row.says then Kit.press("a", function() return Kit.wasSaid(row.says) end, 100) end
  hear("LookRocket", row[1])
  if row.isDuo then winBoth() else winAtOnce() end
  U.wait(60)
  if row.after then hear(row.after, "after " .. row[1]) else Kit.check(Songs.isTheMaps(), "after " .. row[1]) end
end

-- The two who ask for money on Route 43, by each column, with money and
-- without.
local function toll()
  Kit.setFlag(J.flagId("HIDEOUT_GONE"), false)
  J.setVar("TOLL", 0)
  for x, money in pairs({ [3] = 5000, [4] = 5000, [5] = 300 }) do
    local who = "the toll, column " .. x
    M.Session.money = money
    Kit.go("JO_ROUTE_43_GATE", x, 6, "up")
    Kit.check(Songs.isTheMaps(), who .. ": the gate's song before")
    Kit.step("up")
    Kit.waitFor(M.Message.isOpen, 900)
    hear("LookRocket", who)
    Kit.press("a", function() return Kit.wasSaid("Come again") end, 100)
    hear("LookRocket", who .. ", paid")
    Kit.finish("a")
    Kit.check(Kit.waitFor(Songs.isTheMaps, 300), who .. ": the gate's song after")
    Kit.equal(M.Session.money, math.max(money - 1000, 0), who .. ": what is left")
  end
end

-- From one floor to the next the song, as TEAM ROCKET's, goes on: it neither goes
-- down nor begins again.  { from, x, y, way, to }
local DOORS = {
  { "JO_RADIO_TOWER_1F", 17, 2, "right", "JO_RADIO_TOWER_2F" },
  { "JO_RADIO_TOWER_2F", 2, 2, "left", "JO_RADIO_TOWER_3F" },
  { "JO_RADIO_TOWER_3F", 13, 2, "right", "JO_RADIO_TOWER_4F" },
  { "JO_RADIO_TOWER_4F", 2, 2, "left", "JO_RADIO_TOWER_5F" },
  { "JO_RADIO_TOWER_5F", 12, 2, "left", "JO_RADIO_TOWER_4F" },
  { "JO_RADIO_TOWER_2F", 17, 2, "right", "JO_RADIO_TOWER_1F" },
  { "JO_ROCKET_HIDEOUT_B1F", 27, 2, "right", "JO_MAHOGANY_SHOP" },
  { "JO_MAHOGANY_SHOP", 6, 2, "up", "JO_ROCKET_HIDEOUT_B1F" },
  { "JO_ROCKET_HIDEOUT_B1F", 2, 21, "left", "JO_ROCKET_HIDEOUT_B2F" },
  { "JO_ROCKET_HIDEOUT_B2F", 2, 3, "left", "JO_ROCKET_HIDEOUT_B3F" },
  { "JO_GOLDENROD_UNDERGROUND", 8, 36, "up", "JO_GOLDENROD_SWITCH_ROOM" },
}

-- Calls `during` and gives how many times a song was started or faded out.
local function changesOf(during)
  local count, calls = 0, {}
  for _, name in ipairs({ "playSong", "fadeOutBgm" }) do
    calls[name] = Audio[name]
    Audio[name] = function(...)
      count = count + 1
      return calls[name](...)
    end
  end
  during()
  for name, call in pairs(calls) do Audio[name] = call end
  return count
end

local function goesOn(row)
  local from, x, y, way, to = unpack(row, 1, 5)
  Kit.go(from, x, y, way)
  U.wait(60)
  local song = Songs.current()
  local changes = changesOf(function()
    Kit.step(way)
    if M.Map.current == from and not M.Warp._busy then Kit.step(way) end
    Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
    U.wait(60)
  end)
  Kit.equal(M.Map.current, to, "from " .. from)
  Kit.check(changes == 0 and Songs.current() == song, ("%s to %s: song %s goes on, %d changes, now %s"):format(from, to,
    tostring(song), changes, tostring(Songs.current())))
end

-- And by a way that fades the song, as the stairs do in later engines.
local function goesOnAnyway()
  Kit.go("JO_RADIO_TOWER_1F", 9, 4, "up")
  U.wait(60)
  Kit.equal(changesOf(function()
    Kit.go("JO_RADIO_TOWER_2F", 9, 4, "up")
    U.wait(60)
  end), 0, "nor by a way that fades")
end

local function doors()
  Kit.finish("a")
  require("src.core.game3.trainer_sight").check = function() return false end
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  Kit.setFlag(J.flagId("HIDEOUT_GONE"), false)
  for _, name in ipairs({ "RED_GYARADOS_GONE", "LANCE_OFF_LAKE", "CABINET_GONE" }) do Kit.setFlag(J.flagId(name)) end
  for _, row in ipairs(DOORS) do goesOn(row) end
  goesOnAnyway()
  Kit.go("JO_RADIO_TOWER_2F", 9, 4, "up")
  hear("RocketTheme", "the taken TOWER")
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"))
  Kit.go("JO_RADIO_TOWER_1F", 9, 4, "up")
  hear("GoldenrodCity", "the TOWER in peace")
end

local function chiefs()
  Kit.setFlag(J.flagId("RADIO_ROCKETS_OFF"), false)
  for _, row in ipairs(CHIEFS) do chief(row) end
  J.meet("JO_VIOLET_GYM", "falkner")
  Kit.tap("a", 20)
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(60)
  hear("Gym", "a LEADER has none")
  J.win("falkner")
end

-- From his first words on the beach until he has gone.
local function eusine()
  Kit.finish("a")
  J.setVar("BEASTS", 2)
  Kit.go("JO_CIANWOOD_CITY", 11, 17, "up")
  Kit.step("up")
  Kit.waitFor(M.Message.isOpen, 900)
  Kit.press("a", function() return Kit.wasSaid("Wasn't that") end, 300)
  hear("LookMysticalMan", "EUSINE comes in")
  Kit.press("a", M.Battle.isActive, 600)
  hear("SuicuneBattle", "his battle")
  M.Bridge.finishPending("win")
  Kit.waitFor(function() return not M.Battle.isActive() end, 900)
  Kit.waitFor(M.Message.isOpen, 900)
  hear("LookMysticalMan", "after it")
  Kit.press("a", function() return Kit.flag(J.flagId("EUSINE_OFF_CIANWOOD")) end, 900)
  U.wait(200) -- his goes down slowly
  hear("EcruteakCity", "he has gone")
end

local function jingles()
  Kit.go("JO_VIOLET_CENTER", 7, 6, "up")
  U.wait(600)
  Audio.playFanfare("MUS_OBTAIN_ITEM")
  Kit.check(Audio._fanfareSd[own.Sfx_Item] ~= nil, "a jingle of ours is recorded")
  Kit.check((Audio._fanfareFrames or 0) > 100, "and as long as it is")
  U.wait(400)
  hear("PokemonCenter", "after the jingle")
  Audio.stopAll()
  Audio.playSe("MUS_RG_CAUGHT_INTRO")
  Kit.check(Audio._fanfareSd[own.Sfx_CaughtMon] ~= nil and Audio._fanfareActive, "a catch has ours too")
  Audio.waitSe("MUS_RG_CAUGHT_INTRO", function() Audio.playSong("MUS_CAUGHT") end)
  U.wait(400)
  hear("SuccessfulCapture", "after the one of a catch")
end

-- The song goes on under the jingle of an item, softer, and not under others.
local function under()
  Kit.go("JO_VIOLET_CITY", 24, 27, "up")
  U.wait(60)
  Audio.playFanfare("MUS_OBTAIN_ITEM")
  U.wait(60)
  Kit.check(Audio._fanfareActive and not Audio._bgmPaused and Audio._duck <= 0.5,
    "under an item's the song goes on, softer")
  Kit.waitFor(function() return not Audio._fanfareActive end, 900)
  U.wait(120)
  Kit.check(Audio._duck == 1, "and it is itself again")
  hear("VioletCity", "after it")
  Audio.playFanfare("MUS_OBTAIN_BADGE")
  U.wait(30)
  Kit.check(Audio._bgmPaused, "a BADGE's stops it")
  Kit.waitFor(function() return not Audio._fanfareActive end, 900)
end

-- Nothing of Johto's goes with the player to Kanto.
local function kanto()
  Kit.go("FR_VERMILION_CITY", 20, 20, "up")
  Kit.check(Songs.current() < 0x3C00, "Kanto keeps its songs")
  Audio.playSong("MUS_VICTORY_WILD")
  Kit.check(Songs.current() < 0x3C00, "and its victories")
  Audio.playFanfare("MUS_OBTAIN_ITEM")
  Kit.check(Audio._bgmPaused, "and its jingles stop them")
end

local function without()
  for _, row in ipairs(VISITS) do
    Kit.go(row[1], row[2], row[3], "up")
    Kit.finish("a")
    Kit.check(Songs.current() and Songs.current() < 0x3C00, row[1] .. " has the song it had")
  end
end

local function setUp()
  Songs.listen()
  M.Trainers = require("src.core.game3.scripting.trainers")
  J.begin("JO_NEW_BARK_TOWN", 12, 12)
end

return Kit.run("johto_music", IS_NONE and { setUp, without }
  or PART == "chiefs" and { setUp, chiefs } or PART == "eusine" and { setUp, eusine }
  or PART == "toll" and { setUp, toll } or PART == "doors" and { setUp, doors }
  or PART == "jingles" and { setUp, jingles, under, kanto }
  or { setUp, places, battles, chiefs, eusine, toll, doors, jingles, under, kanto })
