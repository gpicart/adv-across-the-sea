-- Kanto's League won inside Emerald, on stand-ins for the engine's screens.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local numbers = Kit.numbers()
local inKanto = true
local open = { hall = false, credits = false }
local CLEAR, SCENE = "FLAG_SYS_GAME_CLEAR", "VAR_MAP_SCENE_INDIGO_PLATEAU_EXTERIOR"

local emerald = { IDS = { [CLEAR] = 0x864, OTHER = 1 }, SIZE = 9 }
local store = { flags = {} }
local flags = {
  VAR_IDS = { [SCENE] = 0x4079 },
  forVersion = function() return emerald end,
  getFlag = function(from, _, id) return from.flags[id] == true end,
}
local catalog = { mapIdFor = function(group) return group end }
local rows = { { id = "storage" }, { id = "player" }, { id = "quit" } }
local pc = { rootEntries = function() return rows end }
local RegionLeague = Kit.module("RegionLeague")
RegionLeague.install(numbers, {
  Flags = flags, MapCatalog = catalog, PlayerPc = pc, Space = { store = store },
  HallOfFame = { isOpen = function() return open.hall end }, Credits = { isOpen = function() return open.credits end },
  RomText = { plain = function() return "HALL OF FAME" end },
}, function() return inKanto end)
local cleared = numbers:flag(numbers.from.flags.byName[CLEAR])

t.equal(flags.forVersion("emerald"), emerald, "Emerald's flags")
open.hall = true
t.equal(flags.forVersion("emerald").IDS[CLEAR], cleared, "Kanto's Hall of Fame sets Kanto's flag")
t.check(flags.forVersion("emerald").IDS.OTHER == 1 and flags.forVersion("emerald").SIZE == 9, "the rest is the same")
t.equal(emerald.IDS[CLEAR], 0x864, "and Emerald's list is left as it was")
inKanto = false
t.equal(flags.forVersion("emerald"), emerald, "Hoenn's Hall of Fame sets Hoenn's")
t.equal(flags.VAR_IDS[SCENE], 0x24079, "the way out of the League")

t.equal(catalog.mapIdFor(3, 1), 3, "a map of Hoenn")
open.credits = true
t.check(catalog.mapIdFor(3, 1) == 303 and catalog.mapIdFor(303, 1) == 303, "the places of the credits")

local function ids()
  local out = {}
  for _, row in ipairs(pc.rootEntries()) do out[#out + 1] = row.id end
  return table.concat(out, " ")
end
t.equal(ids(), "storage player quit", "the PC before the League")
store.flags[cleared] = true
t.equal(ids(), "storage player hall quit", "and after it")
t.equal(pc.rootEntries(), pc.rootEntries(), "the same list each time it is asked")
rows = { { id = "storage" }, { id = "hall" }, { id = "quit" } }
t.equal(ids(), "storage hall quit", "once, when Hoenn's League is won too")
t.finish()
