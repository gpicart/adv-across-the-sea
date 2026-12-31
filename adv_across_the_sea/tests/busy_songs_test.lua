-- The song of a busy place, told to the engine before the player gets there.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BusySongs = Kit.module("BusySongs")

local flags, OWN = {}, 1
local places = { { id = "TOWN" }, { id = "TOWER", busySong = { unless = "OFF", song = 2 } },
  { id = "SHOP", busySong = { since = { "SEEN", "MET" }, unless = "OFF", song = 3 } } }
local songs = BusySongs.new(places, function(busy) return busy.song end, function(name) return flags[name] == true end)
local policy = { warpDestinationMusic = function() return OWN end }
songs:install(policy)
local function at(id) return policy.warpDestinationMusic({}, { id = id }) end

t.equal(at("TOWN"), OWN, "a place has its own")
t.equal(at("TOWER"), 2, "a busy one the other")
flags.SEEN = true
t.equal(at("SHOP"), OWN, "not before all has happened")
flags.MET = true
t.equal(at("SHOP"), 3, "and then it does")
flags.OFF = true
t.equal(at("TOWER") + at("SHOP"), 2 * OWN, "until it is over")
t.equal(policy.warpDestinationMusic({}, nil), OWN, "nowhere")

t.finish()
