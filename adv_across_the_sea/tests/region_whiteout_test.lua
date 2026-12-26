-- Losing in either region, on stand-ins for the engine's field.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local RegionWhiteout = Kit.module("RegionWhiteout")
local Flags = require("src.core.game3.scripting.flags")

local HOME = { map = "FR_HOME", x = 8, y = 5, healerLocalId = 1 }
local PEWTER = { map = "FR_PEWTER", x = 7, y = 4, healerLocalId = 3 }
local heals = { [numbers:heal(1)] = HOME, [numbers:heal(3)] = PEWTER }
local healLocations = {
  model = function() return "heal_row" end,
  get = function(id) return heals[id] or { map = "EM_BED" } end,
}
local store = Flags.newStore()
local ran, seen, started = {}, nil, nil
local space = {
  store = store,
  vm = { isRunning = function() return false end },
  runImmediately = function(name) ran[#ran + 1] = name end,
  startScript = function(key, id) started = key .. " " .. tostring(id) end,
}
local field = { _session = {} }
function field.respawnAtHeal(opts)
  seen = { model = healLocations.model(), home = healLocations.get(1).map, opts = opts }
  if not seen.model then field.resetEliteFour() end -- as the engine's does in FireRed
  if opts and opts.fails then error("broken", 0) end
end
RegionWhiteout.install(kanto, numbers, heals, { Field = field, Space = space, Flags = Flags,
  HealLocations = healLocations })

local LORELEI, CHAMPION, SCENE = 0x24B8, Flags.trainerFlagId(8438), 0x24068
local function lose(place, opts)
  store.flags[LORELEI], store.flags[CHAMPION], store.vars[SCENE] = true, true, 3
  store.flags[0x4B8] = true
  ran = {}
  field._session = { healMap = place.map, healX = place.x, healY = place.y }
  return pcall(field.respawnAtHeal, opts)
end
local function leagueIsNew()
  return not store.flags[LORELEI] and not store.flags[CHAMPION] and store.vars[SCENE] == 0 and store.flags[0x4B8]
end

lose(PEWTER)
t.check(seen.model == nil and seen.home == "FR_HOME", "resting in Kanto, the player wakes up as in Kanto")
t.equal(field._session.healHealerLocalId, 3, "in front of its nurse")
t.equal(table.concat(ran, " "), "EventScript_WhiteOut", "Hoenn forgets its League too")
t.check(leagueIsNew(), "and Kanto its own, not Emerald's flag of that number")
t.check(healLocations.model() == "heal_row" and healLocations.get(1).map == "EM_BED", "all is put back")

lose({ map = "EM_PETALBURG", x = 1, y = 1 })
t.check(seen.model == "heal_row" and seen.home == "EM_BED", "resting in Hoenn, as in Hoenn")
t.check(#ran == 0 and leagueIsNew(), "where the engine runs Hoenn's script, and Kanto's League is new")

lose(PEWTER, { fieldMove = true })
t.check(seen.model == "heal_row" and store.flags[LORELEI], "Teleport is not a loss")

local ok, why = lose(PEWTER, { fails = true })
t.check(not ok and why == "broken" and healLocations.model() == "heal_row", "put back after an error")

space.startScript("EventScript_AfterWhiteOutHeal", 3)
t.equal(started, "kanto:EventScript_AfterWhiteOutHeal 3", "the nurse's words are Kanto's")
heals[2090] = { map = "JO_HOME", x = 7, y = 5, healerLocalId = 1, isHome = true, script = "johto:waking" }
lose(heals[2090])
t.equal(seen.home, "JO_HOME", "a house of a region written here is home too")
space.startScript("EventScript_AfterWhiteOutMomHeal", 1)
t.equal(started, "johto:waking 1", "with MOM's own words")
space.startScript("g3:1", 2)
t.equal(started, "g3:1 2", "any other script stays as it is")
t.finish()
