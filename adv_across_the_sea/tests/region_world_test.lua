-- Warps, specials, trainers, wild Pokemon, music and floors.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local songs = numbers.to.songs.byName
local inKanto = false
local function here() return inKanto end

-- Warps.
local RegionWarps = Kit.module("RegionWarps")
local maps = RegionWarps.read(function(group, number) if group == 3 and number < 2 then return "FR_" .. number end end)
local catalog = { mapIdFor = function(group) return "EM_" .. group end }
RegionWarps.install(kanto, maps, catalog)
t.equal(catalog.mapIdFor(303, 1), "FR_1", "a map of Kanto by number")
t.equal(catalog.mapIdFor(3, 1), "EM_3", "a map of Hoenn")
local heal = { get = function(id) return id == 1 and "own" or nil end }
RegionWarps.installHeals(RegionWarps.heals(numbers, { [2] = { map = "FR_A", x = 7, y = 4 } }), heal)
t.check(heal.get(1002).map == "FR_A" and heal.get(1) == "own" and heal.get(2) == nil, "where to wake up")

-- Specials.
local RegionSpecials = Kit.module("RegionSpecials")
local natives = { ALLOW = {}, BY_NAME = {} }
function natives.bind(game)
  natives.BY_NAME = { Go = function(_, adapters) adapters.warp(3, 5); return game end,
    EnableNationalPokedex = function() return game end, SetUnlockedPokedexFlags = function() return game end }
end
local kept = {} -- flags and variables
local flags = {
  setFlag = function(_, _, id, on) kept[id] = on end, getFlag = function(_, _, id) return kept[id] end,
  setVar = function(_, _, id, value) kept[id] = value end,
}
RegionSpecials.install(kanto, numbers, { [6] = "SetUnlockedPokedexFlags", [7] = "Go", [8] = "EnableNationalPokedex",
  [9] = "Missing", [10] = "IsNationalPokedexEnabled" }, { Natives = natives, Flags = flags, Space = {} })
local group
t.equal(natives.ALLOW["special:20007"]({}, { warp = function(g) group = g end }), "firered", "FireRed's own")
t.equal(group, 303, "warps with its map numbers")
t.equal(natives.ALLOW["special:20006"]({}, {}), "emerald", "what Emerald does its own way")
kept[0x896] = true
t.check(select(2, natives.ALLOW["special:20010"]({})) == 0 and kept[0x800D] == 0,
  "with Hoenn's NATIONAL DEX, OAK has not given his")
t.equal(natives.ALLOW["special:20008"]({}, {}), "emerald", "OAK's is Emerald's")
t.equal(select(2, natives.ALLOW["special:20010"]({})), 1, "and Kanto knows that he gave it")
t.equal(natives.ALLOW["special:20009"], nil, "what nobody has")

-- What a special leaves written is found where the script looks for it.
local space = { bundle = { text = {} } }
RegionSpecials.install(kanto, numbers, { [7] = "Go" }, { Natives = natives, Space = space,
  Opcodes = require("src.core.game3.scripting.opcodes"), TextIR = require("src.core.game3.scripting.text_ir") })
natives.ALLOW["special:20007"]({ stringVars = { [4] = "HELLO" } }, { warp = function() end })
local written = space.bundle.text["g3:02021d18"]
t.check(written and written[1].s == "HELLO", "what a trainer of the Trainer Tower says")

local trade = { entry = function() return "own" end, MAIL_MESSAGES = {} }
RegionSpecials.wrapTrades({ trades = { [1] = "mr. mime" }, mail = {} }, trade, here)
t.equal(trade.entry(1), "own", "a trade in Hoenn")
inKanto = true
t.equal(trade.entry(1), "mr. mime", "a trade in Kanto")

-- Trainers.
local RegionTrainers = Kit.module("RegionTrainers")
local list = { [414] = "own" }
RegionTrainers.install(kanto, numbers, { classNames = { [84] = "LEADER" }, trainers = {
  [414] = { class = 84, pic = 116, name = "BROCK", scriptKey = "g3:1" },
} }, list, function(class) return class end)
local brock = list[8414]
t.check(list[414] == "own" and brock.name == "BROCK", "Brock beside Hoenn's trainer")
t.check(brock.className == "LEADER" and brock.class == 32 and brock.baseMoney == 84, "his class and his prize")
t.check(brock.pic == 10116 and brock.scriptKey == "kanto:g3:1", "his picture and his script")
local running
local opcodes = { trainerBattleType = function() return "PYRAMID" end }
RegionTrainers.wrapBattleTypes(kanto, opcodes, function() return running end)
t.equal(opcodes:trainerBattleType(9), "PYRAMID", "Emerald's ninth kind of battle")
running = { pc = { listKey = "kanto:g3:1" } }
t.equal(opcodes:trainerBattleType(9), "EARLY_RIVAL", "Kanto's")

-- Wild Pokemon.
local wilds = { _tables = {}, _encounterTypes = { a__b = 1 }, ensureLoaded = function() end }
function wilds.installEncounterTypes(types) wilds._encounterTypes = types end
Kit.module("RegionWilds").install(kanto, { FR_ROUTE_1 = "pidgey", ["3:19"] = "same" }, { c__d = 2 }, wilds,
  function(id) return id == "FR_ROUTE_1" end)
t.check(wilds._tables.FR_ROUTE_1 == "pidgey" and wilds._tables["3:19"] == nil, "by the map's name")
t.check(wilds._encounterTypes.a__b == 1 and wilds._encounterTypes["kanto.c__d"] == 2, "a cave's floor")

-- Music.
local profile = { battleSong = function() return songs.MUS_VS_WILD end, victorySong = function() end }
local bridge = { start = function(_, _, _, opts) return opts.song end }
local sight = { encounterMusic = function() return "own" end }
local audio = { songs = function() return songs end }
local policy = { live = function() return { songs = songs } end, mapMusicFadeoutSpeed = function() return 4 end }
Kit.module("RegionMusic").install(kanto, numbers, {
  BattleProfile = profile, BattleBridge = bridge, TrainerSight = sight, Audio = audio, AudioPolicy = policy,
  Trainers = { get = function() return { encounterMusic = 128 + 6 } end },
}, here)
t.equal(profile.battleSong(nil, { wild = true }), songs.MUS_RG_VS_WILD, "a battle in Kanto")
t.equal(profile.battleSong(nil, { link = true }), songs.MUS_VS_WILD, "a battle with a friend")
t.equal(bridge.start(nil, nil, { species = 150 }, { wild = true }), songs.MUS_RG_VS_MEWTWO, "Mewtwo")
t.equal(sight.encounterMusic(8001), songs.MUS_RG_ENCOUNTER_ROCKET, "a Rocket sees you")
t.equal(sight.encounterMusic(1), "own", "a trainer of Hoenn sees you")
t.equal(policy.live().songs.MUS_SURF, songs.MUS_RG_SURF, "on the water")
t.equal(audio.songs().MUS_LITTLEROOT, songs.MUS_LITTLEROOT, "the rest stay")
inKanto = false
t.equal(profile.battleSong(nil, { wild = true }), songs.MUS_VS_WILD, "a battle in Hoenn")
t.equal(audio.songs().MUS_CYCLING, songs.MUS_CYCLING, "the bicycle in Hoenn")
t.equal(policy.mapMusicFadeoutSpeed(), 1, "a door does not wait for the music")

-- Floors and furniture.
local RegionFloor = Kit.module("RegionFloor")
local forced = { TABLE = "firered", activeTable = function() return "emerald" end,
  isForcedMovementTile = function() return false end }
RegionFloor.wrapSpinning(forced, here)
t.check(forced.activeTable() == "emerald" and not forced.isForcedMovementTile(0x54), "nothing spins in Hoenn")
local cells = { impl = function(family) return family or "rse" end }
RegionFloor.wrapCells(cells, here)
t.equal(cells.impl(), "rse", "a tile changed in Hoenn")
local moves = { GFX_IDS = { PUSHABLE_BOULDER = 87 } }
RegionFloor.wrapObstacles(kanto, { byName = { OBJ_EVENT_GFX_PUSHABLE_BOULDER = 97 } }, moves, here)
t.equal(moves.GFX_IDS.PUSHABLE_BOULDER, 87, "a boulder in Hoenn")
local interactions = { interactions = {} }
function interactions.scriptFor() return interactions.interactions and "own" or "EventScript_PC" end
RegionFloor.wrapFurniture(kanto, interactions, { ["kanto:EventScript_PC"] = {} }, here)
t.equal(interactions.scriptFor(), "own", "a PC in Hoenn")
inKanto = true
t.equal(cells.impl(), "frlg", "and in Kanto")
t.equal(moves.GFX_IDS.PUSHABLE_BOULDER, 97 + kanto.sprites, "a boulder in Kanto")
t.equal(cells.impl("rse"), "rse", "unless it is asked by name")
t.check(forced.activeTable() == "firered" and forced.isForcedMovementTile(0x57), "arrows spin in Kanto")
t.check(not forced.isForcedMovementTile(0x58), "and stop")
t.equal(interactions.scriptFor(), "kanto:EventScript_PC", "a PC in Kanto")
t.check(interactions.interactions ~= nil, "Emerald's list is put back")

-- Blocks by name.
local to = { id = function(_, _, name) return name == "METATILE_A" and 5 or nil end }
Kit.module("RegionTiles").wrapNames({ metatile_labels = { byName = { METATILE_A = 9 } } }, to, here)
t.equal(to:id("metatile_labels", "METATILE_A"), 9, "a block in Kanto")
inKanto = false
t.equal(to:id("metatile_labels", "METATILE_A"), 5, "a block in Hoenn")
t.finish()
