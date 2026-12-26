-- The regions as other mods ask for them, on a stand-in for the save.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local numbers = Kit.numbers()
local inKanto = false
local row = {
  region = Kit.kanto(), numbers = numbers, import = { game = "leafgreen" },
  here = function() return inKanto end, owns = function(id) return id:find("^FR_") ~= nil end,
}
local store = { flags = {} }
local engine = {
  Flags = {
    getFlag = function(from, _, id) return from.flags[id] == true end,
    setFlag = function(to, _, id, on) to.flags[id] = on end,
  },
  Space = { getStore = function() return store end },
}
local rows = Kit.module("RegionRows").new(engine, { row }, { id = "hoenn", name = "HOENN",
  owns = function(id) return id:find("^EM_") ~= nil end })

local function order()
  local ids = {}
  for i, region in ipairs(rows:list()) do ids[i] = region.id end
  return table.concat(ids, " ")
end
t.equal(order(), "hoenn kanto", "in Hoenn, Hoenn is first")
inKanto = true
t.equal(order(), "kanto hoenn", "in Kanto, Kanto")
local kanto, hoenn = unpack(rows:list())

t.equal(kanto.name .. " " .. kanto.game .. " " .. kanto.family, "KANTO leafgreen frlg", "Kanto's game")
t.equal(hoenn.name .. " " .. hoenn.game .. " " .. hoenn.family, "HOENN emerald rse", "Hoenn's")
t.check(kanto.owns("FR_ROUTE_1") and not hoenn.owns("FR_ROUTE_1"), "Route 1 is Kanto's")
t.check(hoenn.owns("EM_ROUTE101") and not kanto.owns("EM_ROUTE101"), "Route 101 is Hoenn's")

t.equal(kanto.flag("FLAG_BADGE01_GET"), 0x2820, "a flag of Kanto by its name")
t.equal(hoenn.flag("FLAG_BADGE01_GET"), 0x867, "Hoenn's by the same name")
t.equal(kanto.flag("FLAG_SYS_POKEDEX_GET"), hoenn.flag("FLAG_SYS_POKEDEX_GET"), "one that is the same in both")
t.equal(kanto.var("VAR_STARTER_MON"), 0x24031, "a variable of Kanto")
t.equal(kanto.var("VAR_NATIONAL_DEX"), hoenn.var("VAR_NATIONAL_DEX"), "and one of both")
t.check(not pcall(kanto.flag, "FLAG_NOBODY_HAS"), "a name nobody has is an error")

t.equal(kanto.trainer("TRAINER_LEADER_BROCK"), 8414, "Brock by his name")
t.equal(kanto.trainer(414), 8414, "and by his number")
t.equal(kanto.ownTrainer(8414), 414, "and back")
t.equal(kanto.ownTrainer(414), nil, "one of Hoenn's is not Kanto's")
t.equal(hoenn.ownTrainer(8414), nil, "nor the other way round")
t.equal(hoenn.ownTrainer(265), 265, "Hoenn's keep their number")
t.equal(kanto.trainerClass("TRAINER_CLASS_LEADER"), hoenn.trainerClass("TRAINER_CLASS_LEADER"), "a kind both have")
t.equal(kanto.trainerClass("TRAINER_CLASS_RIVAL_EARLY"), 1081, "one of Kanto's alone")
t.equal(hoenn.trainerClass("TRAINER_CLASS_RIVAL_EARLY"), nil, "which Hoenn has not got")
t.equal(kanto.sprite(62), 10062, "a picture of Kanto")
t.equal(hoenn.sprite(49), 49, "and one of Hoenn")

t.equal(kanto.badges() + hoenn.badges(), 0, "no badges yet")
kanto.setBadge(1)
kanto.setBadge(8, true)
hoenn.setBadge(2)
t.check(kanto.hasBadge(1) and kanto.hasBadge(8) and not kanto.hasBadge(2), "Kanto's badges, one by one")
t.equal(kanto.badges() .. " " .. hoenn.badges(), "2 1", "each region counts its own")
kanto.setBadge(1, false)
t.equal(kanto.badges(), 1, "a badge can be taken away")
store = { flags = { [kanto.flag("FLAG_SYS_GAME_CLEAR")] = true } }
t.check(kanto.league() and not hoenn.league() and kanto.badges() == 0, "another save, with Kanto's League won")

t.finish()
