-- A Pokemon that walks from route to route in each region, on stand-ins for
-- the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionRoamers = Kit.module("RegionRoamers")

local ID, RAIKOU, LATIAS = "adv_across_the_sea", 243, 407
local SETS = { { "FR_ROUTE_1", "FR_ROUTE_2" } }
local row = {
  region = Kit.kanto(), numbers = Kit.numbers(), owns = function(map) return map:sub(1, 3) == "FR_" end,
  import = { table = function(_, name) return name == "roamer/locations.lua" and { sets = SETS } end },
}
local session, bucket, file = {}, {}, nil
local mod = {
  get = function(_, key) return bucket[key] end,
  set = function(_, key, value) bucket[key] = value end,
}
local EMERALD = { level = 40 }
local profile = { roamer = EMERALD, kinds = "kinds" }
local moved = {}
local engine = {
  Runtime = { getSession = function() return session end },
  BattleProfile = { DEFAULTS = { roamer = { level = 50, truncateIvs = true } }, get = function() return profile end },
  Roamer = { _locations = {}, onContinue = function(now, map) moved = { now.roamer, map } end },
  Map = { load = function(_, _, map) moved = { session.roamer, map } return true end },
  SaveData = { save = function(save) file = save return true end },
}
local roamers = RegionRoamers.new(engine, { row }, "hoenn", mod)
roamers:install(ID)
local function rules() return engine.BattleProfile.get(session).roamer end
local function go(map) return engine.Map.load(nil, nil, map) end

go("EM_ROUTE101")
t.check(session.roamer == nil and rules() == EMERALD, "nobody roams in Hoenn yet")
local latias, raikou = { species = LATIAS, map = "EM_ROUTE110" }, { species = RAIKOU, map = "FR_ROUTE_2" }
session.roamer = latias
t.check(go("FR_ROUTE_1") and moved[1] == nil, "Hoenn's does not come to Kanto")
t.check(rules().level == 50 and not rules().truncateIvs, "where FireRed's rules hold")
t.equal(engine.Roamer._locations[rules()], SETS, "with Kanto's routes")
t.check(roamers:of("hoenn") == latias and roamers:of("kanto") == nil, "it is still in Hoenn")
t.equal(engine.BattleProfile.get(session).kinds, "kinds", "and Emerald's in all the rest")
session.roamer = raikou
go("FR_ROUTE_2")
t.check(session.roamer == raikou and roamers:of("hoenn") == latias, "each region has its own")

-- The file, also for Emerald alone.
local save = { roamer = raikou, modData = { other = 1, [ID] = bucket } }
engine.SaveData.save(save)
t.check(file.roamer == latias and file.modData[ID].roamers.kanto == raikou, "Emerald finds its own in the file")
t.check(file.modData[ID].roamers.hoenn == nil and file.modData.other == 1, "only once, with all the rest")
t.check(save.roamer == raikou and bucket.roamers.hoenn == latias, "the game itself goes on as it was")
session, bucket = { roamer = file.roamer }, file.modData[ID]
engine.Roamer.onContinue(session, "FR_ROUTE_2")
t.check(moved[1] == raikou and roamers:of("hoenn") == latias, "and goes on so when it is read")

go("EM_ROUTE101")
t.check(session.roamer == latias and rules() == EMERALD, "back in Hoenn, with Emerald's rules")
t.equal(roamers:of("kanto"), raikou, "Kanto's waits")
save = { roamer = latias }
engine.SaveData.save(save)
t.equal(file, save, "a save in Hoenn is written as it is")

-- A beast let loose before each region had its own.
session, bucket = { roamer = { species = RAIKOU, map = "EM_ROUTE110" } }, {}
go("EM_ROUTE101")
t.check(session.roamer == nil and roamers:of("kanto").species == RAIKOU, "an old save's goes home")
t.finish()
