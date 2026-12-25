-- Finding the player's import, reading it, and running the engine as it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionImport, AsGame, kanto = Kit.module("RegionImport"), Kit.module("AsGame"), Kit.kanto()

local files = {
  ["leafgreen/data/generated/gba/warps.lua"] = "return { one = 1 }",
}
local ready = {}
local engine = {
  CacheFs = {
    readAt = function(rel) return files[rel] end,
    existsAt = function(rel) return files[rel] ~= nil end,
  },
  GameVersion = { cachePrefix = function(game) return game .. "/" end },
  isReady = function(game) return ready[game] == true end,
}

t.equal(RegionImport.find(kanto, engine), nil, "nothing imported")
ready.leafgreen = true
local import = RegionImport.find(kanto, engine)
t.equal(import and import.game, "leafgreen", "LeafGreen alone is enough")
t.equal(import:table("warps.lua").one, 1, "its tables are read")
t.check(import:exists("data/generated/gba/warps.lua"), "a file that is there")
t.check(not import:exists("data/generated/gba/other.lua"), "a file that is not")
local ok, why = pcall(import.table, import, "other.lua")
t.check(not ok and why:find("leafgreen's import has no other.lua", 1, true), "a missing table is named")
ready.firered = true
t.equal(RegionImport.find(kanto, engine).game, "firered", "FireRed first when both are there")

local playing, selected, mounts = "emerald", nil, 0
local switching = {
  GameVersion = { get = function() return playing end, set = function(game) playing = game end },
  Versions = { select = function(game) selected = game end },
  Dataset = { mountExtractRoots = function() mounts = mounts + 1 end },
}
t.equal(AsGame.run(switching, "firered", function() return playing .. selected end),
  "fireredfirered", "runs as FireRed")
t.equal(playing .. selected, "emeraldemerald", "and is Emerald again")
t.equal(mounts, 2, "what the engine keeps of a game is dropped both times")
ok, why = pcall(AsGame.run, switching, "firered", function() error("broken", 0) end)
t.check(not ok and why == "broken", "a failure is passed on")
t.equal(playing .. selected, "emeraldemerald", "and is Emerald again after a failure")
t.finish()
