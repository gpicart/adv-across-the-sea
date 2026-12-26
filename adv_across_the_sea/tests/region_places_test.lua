-- The region's Safari, Trainer Tower and other places, on stand-ins for the
-- engine's pieces.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local kanto, numbers = Kit.kanto(), Kit.numbers()
local inKanto = false
local function here() return inKanto end

-- The Safari.
local PEN = { map = "FR_SAFARI_ZONE_CENTER", vars = {}, flags = {} }
local wildSafari = { safari = "pokeblock", kind = "wild" }
local state = {}
local safari = {
  FLAG_SYS_SAFARI_MODE = 0x800, VAR_ENTRANCE_SCENE = 0x406E,
  EXIT_MAP = "FR_ENTRANCE", EXIT_X = 4, EXIT_Y = 1,
  state = function() return state end,
  enter = function() return true end, exit = function() end, reset = function() end,
}
local profile = { get = function() return wildSafari end }
local ui = { _menuLabels = "FIGHT" }
local rules = { resetStateOnContinue = function(session) session.reset = true end }
local menu = { extraWindow = function() return "balls" end }
local flags = {
  setFlag = function(session, _, id, on) session.flags[id] = on end,
  setVar = function(session, _, id, value) session.vars[id] = value end,
}
local blocks = { compatTable = function() return profile.get().safari end }
Kit.module("RegionSafari").install(kanto, numbers, {
  Safari = safari, BattleProfile = profile, BattleUi = ui, SaveRules = rules, Flags = flags, StartMenu = menu,
  StartMenuFrlg = { extraWindow = function() return "steps and balls" end }, Pokeblock = blocks,
}, here)
t.check(safari.FLAG_SYS_SAFARI_MODE == 0x2800 and safari.VAR_ENTRANCE_SCENE == 0x2406E, "its flag and its variable")
safari.enter({})
t.check(profile.get() == wildSafari and not state.active and menu.extraWindow("safari") == "balls", "Hoenn's Safari")
inKanto = true
local battle = profile.get()
t.check(battle.safari == nil and battle.kind == "wild" and wildSafari.safari, "a battle without Pokeblocks in Kanto")
t.check(profile.get() == battle, "made once")
t.check(blocks.compatTable() == wildSafari.safari, "and POKéBLOCKs are eaten there too")
t.equal(menu.extraWindow("safari"), "steps and balls", "the menu's window")
ui._menuLabels = "FIGHT"
safari.enter({})
t.check(state.active and ui._menuLabels == nil, "its battles, with their own menu")
safari.exit({})
t.equal(state.active, nil, "until the player leaves")
rules.resetStateOnContinue(PEN)
t.check(PEN.reset and PEN.map == "FR_ENTRANCE" and PEN.vars[0x2406E] == 1, "a game closed inside starts at the gate")
local town = { map = "FR_PALLET_TOWN", vars = {}, flags = {} }
rules.resetStateOnContinue(town)
t.check(town.map == "FR_PALLET_TOWN" and town.vars[0x2406E] == 0, "any other where it was")

-- The Trainer Tower.
local RegionTower = Kit.module("RegionTower")
local pack = { facilityClassPic = { [5] = 85 }, facilityClassTrainerClass = { [5] = 65 }, encounterMusic = {},
  floors = { "floor" } }
local moved = RegionTower.adapt(kanto, numbers, pack)
t.check(moved.facilityClassPic[5] == 10085 and moved.floors == pack.floors, "the pictures of its trainers")
t.equal(moved.facilityClassTrainerClass[5], numbers:trainerClass(65), "and their classes")
t.equal(pack.facilityClassPic[5], 85, "the import's own list is left as it was")
local texts = { key = function(name, id) return name .. "[" .. id .. "]" end }
local bundle = { text = { ["kanto:gTrainerClassNames[65]"] = "KANTO'S" } }
RegionTower.nameClasses(kanto, numbers, pack, texts, bundle)
t.check(bundle.text[texts.key("gTrainerClassNames", numbers:trainerClass(65))] ~= nil,
  "a class Emerald has no name for")
local ops = { setMapLayout = function(id) return id end }
RegionTower.wrapFloors(kanto, numbers, ops, here)
t.equal(ops.setMapLayout(301), 10301, "a floor of Kanto")
inKanto = false
t.equal(ops.setMapLayout(301), 301, "and a layout of Hoenn")

-- A task that ends another one while they all run, with the engine's list.
local Task = require("src.core.game3.task")
RegionTower.wrapTasks(Task)
local entered = 0
local clock = Task.spawn(function() return false end).id
Task.spawn(function()
  entered = entered + 1
  Task.cancel(clock)
  return true
end)
Task.update(1)
Task.update(1)
t.equal(entered, 1, "a map is entered once")
local idle = Task.spawn(function() return false end).id
t.check(Task.cancel(idle) and #Task._list == 0, "and nothing is left running")

-- The rest.
local pieces = { enabled = function() return false end }
local rom = { overrides = {}, ir = function(key) return "text of " .. key end }
local stone = { VAR_DEOXYS_INTERACTION_NUM = 0x403E, VAR_DEOXYS_INTERACTION_STEP_COUNTER = 0x403F,
  FLAG_SYS_DEOXYS_AWAKENED = 0x848, OBJ_EVENT_GFX_METEORITE = 150 }
Kit.module("RegionPlaces").install(kanto, numbers, { FieldModules = pieces, RomText = rom, Deoxys = stone }, here)
t.check(not pieces.enabled("vsSeeker") and rom.overrides.gText_SafariZoneMenu == nil, "Hoenn keeps its own")
inKanto = true
t.check(pieces.enabled("vsSeeker") and not pieces.enabled("contests"), "what Kanto switches on")
t.equal(rom.overrides.gText_SafariZoneMenu, "text of kanto:gText_SafariZoneMenu", "what Kanto says its own way")
t.equal(rom.overrides.gText_Yes, nil, "and only that")
t.check(stone.VAR_DEOXYS_INTERACTION_NUM == 0x2403E and stone.FLAG_SYS_DEOXYS_AWAKENED == 0x2848
  and stone.OBJ_EVENT_GFX_METEORITE == 10150, "the stone of Birth Island")
t.finish()
