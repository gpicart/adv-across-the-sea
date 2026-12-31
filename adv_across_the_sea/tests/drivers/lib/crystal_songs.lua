-- The numbers that the mod gave to Crystal's songs, by name, worked out again;
-- false if none of Crystal, Gold and Silver is imported.
local SOURCE = "mods.adv_across_the_sea.src."
local GscMusic, Johto = require(SOURCE .. "GscMusic"), require(SOURCE .. "Johto")
local Importer, Fs = require("src.import.RomImporter"), require("src.import.CacheFs")

local import = require(SOURCE .. "RegionImport").find({ games = GscMusic.GAMES }, {
  isReady = Importer.isReady, CacheFs = Fs, GameVersion = require("src.core.GameVersion") })
local engine = { Audio = require("src.core.game3.audio"), M4aPlayer = require("src.core.game3.m4a_player") }
local music = GscMusic.new(Johto, engine, import, function() return true end, os.time)
return music and music.numbers or false
