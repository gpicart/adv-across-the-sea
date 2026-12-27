-- The songs of Crystal in Johto: each place has its own, they sound, and so do
-- those of the battles, the victories, who sees the player and the jingles.
-- Without an import of Crystal, NONE=1, all of it is as before.
--
--   REGION_GAMES="firered crystal" CRYSTAL_ROM=<path> EMERALD_ROM=<path> FIRERED_ROM=<path> \
--     tools/driver.sh adv_across_the_sea/tests/drivers/johto_music.lua
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = dofile(HERE .. "johto_kit.lua")
local Songs = dofile(HERE .. "lib/songs.lua")
local Kit, U, M = J.Kit, J.Kit.U, J.Kit.M
local Audio = require("src.core.game3.audio")
local SOURCE = "mods.adv_across_the_sea.src."
local GscMusic, JohtoMusic = require(SOURCE .. "GscMusic"), require(SOURCE .. "JohtoMusic")
local Johto = require(SOURCE .. "Johto")
local IS_NONE = os.getenv("NONE") == "1"

-- The numbers that the mod gave them, worked out again.
local function numbers()
  local Importer, Fs = require("src.import.RomImporter"), require("src.import.CacheFs")
  local import = require(SOURCE .. "RegionImport").find({ games = GscMusic.GAMES }, {
    isReady = Importer.isReady, CacheFs = Fs, GameVersion = require("src.core.GameVersion") })
  local engine = { Audio = Audio, M4aPlayer = require("src.core.game3.m4a_player") }
  local music = GscMusic.new(Johto, engine, import, function() return true end, os.time)
  return assert(music, "Crystal is not imported").numbers
end

local own = IS_NONE and {} or numbers()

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
end

local function jingles()
  Kit.go("JO_VIOLET_CENTER", 7, 6, "up")
  U.wait(600)
  Audio.playFanfare("MUS_OBTAIN_ITEM")
  Kit.check(Audio._fanfareSd[own.Sfx_Item] ~= nil, "a jingle of ours is recorded")
  Kit.check((Audio._fanfareFrames or 0) > 100, "and as long as it is")
  U.wait(400)
  hear("PokemonCenter", "after the jingle")
end

-- Nothing of Johto's goes with the player to Kanto.
local function kanto()
  Kit.go("FR_VERMILION_CITY", 20, 20, "up")
  Kit.check(Songs.current() < 0x3C00, "Kanto keeps its songs")
  Audio.playSong("MUS_VICTORY_WILD")
  Kit.check(Songs.current() < 0x3C00, "and its victories")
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

return Kit.run("johto_music", IS_NONE and { setUp, without } or { setUp, places, battles, jingles, kanto })
