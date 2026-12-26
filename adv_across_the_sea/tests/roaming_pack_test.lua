-- RAIKOU and ENTEI on Johto's roads at the same time, on stand-ins for the
-- engine, and what TODAY says of them.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local RegionRoamers, RoamingPack = Kit.module("RegionRoamers"), Kit.module("RoamingPack")
local OneOfEach = Kit.module("OneOfEach")
local TodayBook, TodayBeasts = Kit.module("TodayBook"), Kit.module("TodayBeasts")
local Beasts, Johto = Kit.module("JohtoRoamers"), Kit.module("Johto")

local RAIKOU, ENTEI, LATIAS = 243, 244, 407

-- The roads: known places with something wild, from where one can go on.
local isRoad = {}
for _, road in ipairs(Beasts.routes) do isRoad[road[1]] = true end
for _, road in ipairs(Beasts.routes) do
  t.check(Johto.wilds[road[1]] and Johto.wilds[road[1]].day, road[1] .. " has tall grass")
  t.check(#road >= 3, road[1] .. " has two ways on")
  for i = 2, #road do t.check(isRoad[road[i]] and road[i] ~= road[1], road[1] .. " leads to " .. road[i]) end
end
t.check(Johto.story.flags[Beasts.awake], "the flag that lets them loose")
for _, walker in ipairs(Beasts.walkers) do t.check(Johto.story.flags[walker.gone], walker.name .. "'s flag") end

local session, bucket, set = {}, {}, {}
local save = {
  get = function(_, key) return bucket[key] end,
  set = function(_, key, value) bucket[key] = value end,
}
local _, emerald = Kit.constants()
local engine = {
  Runtime = { getSession = function() return session end },
  BattleProfile = { DEFAULTS = { roamer = { level = 50 } }, get = function() return { roamer = { level = 40 } } end },
  Constants = { of = function() return emerald end }, GameVersion = { get = function() return "emerald" end },
  Map = { load = function(_, _, map) return map end },
  SaveData = { save = function() end },
}
-- Each one moves to the next road.
local function step(now)
  if now.roamer.active then now.roamer.map = "JO_ROUTE_" .. (tonumber(now.roamer.map:match("%d+")) + 1) end
end
engine.Roamer = { _locations = {}, move = step, onContinue = function(now) if now.roamer then step(now) end end,
  init = function(now, choice)
    now.roamer = { species = choice == 1 and RAIKOU or ENTEI, active = true, map = "JO_ROUTE_" .. (30 + choice) }
  end,
  onBattleEnd = function(now, _, result) if result == "caught" then now.roamer.active = false end end }
local row = { region = { id = "johto" }, owns = function(map) return map:sub(1, 3) == "JO_" end,
  routes = Beasts.routes, level = Beasts.level }
local roamers = RegionRoamers.new(engine, { row }, "hoenn", save)
roamers:install("adv_across_the_sea")
-- One of each: whoever is caught in any region.
local caught, numbers = {}, {}
engine.Dex = { isCaught = function(_, species) return caught[species] == true end }
engine.Space = { getStore = function() end }
engine.Flags = { setFlag = function(_, _, id) numbers[id] = true end }
local firered = Kit.constants()
local each = OneOfEach.new(engine, {
  hoenn = function(name) return emerald.flags.byName[name] and "hoenn " .. name end,
  kanto = function(name) return firered.flags.byName[name] and "kanto " .. name end,
  johto = function(name) return Johto.story.flags[name] and "johto " .. name end,
})
each:install(roamers)
local pack = RoamingPack.new(engine, roamers, "johto", Beasts, save, {
  isSet = function(name) return set[name] == true end, set = function(name) set[name] = true end,
}, each)
pack:install()
local function go(map) engine.Map.current = map return engine.Map.load(nil, nil, map) end
local function move(map) engine.Roamer.move(session, "connection", map) end

local book = TodayBook.new({ weekday = function() return 1 end, region = function() return "johto" end })
TodayBeasts.addTo(book, "johto", pack)
local function today()
  local event = book:list(1)[1]
  if not event then return "nothing" end
  local out = { event.status }
  for _, one in ipairs(event.rows()) do out[#out + 1] = one.name .. " " .. one.status end
  return table.concat(out, ", ")
end

session.roamer = { species = LATIAS, active = true, map = "EM_ROUTE110" }
go("JO_ROUTE_29")
t.check(session.roamer == nil and #pack:all() == 0, "asleep under the tower")
t.equal(today(), "nothing", "and nobody knows")
set.BEASTS_GONE = true
go("JO_ECRUTEAK_CITY")
t.equal(#pack:all(), 2, "awake, both are loose")
t.equal(engine.BattleProfile.get(session).roamer.level, 40, "at Lv 40")
t.equal(today(), "2 loose, RAIKOU Not met yet, ENTEI Not met yet", "on TODAY")
local raikou, entei = session.roamer, pack:all()[2]
t.check(raikou.species == RAIKOU and entei.species == ENTEI, "RAIKOU and ENTEI")
go("JO_ROUTE_29")
t.equal(#pack:all(), 2, "once only")

move("JO_ROUTE_31")
t.check(raikou.map == "JO_ROUTE_32" and entei.map == "JO_ROUTE_31", "both move")
t.check(session.roamer == entei, "and the engine has the one that is here")
move("JO_ROUTE_33")
t.check(session.roamer == raikou, "each in its turn")
local read = session
session = nil -- a save is read before the game goes on with it
engine.Roamer.onContinue(read, "JO_ROUTE_35")
session = read
t.equal(#pack:all(), 2, "nobody is lost when a save is read")
t.check(raikou.map == "JO_ROUTE_34" and entei.map == "JO_ROUTE_33", "also when the game is read")

go("EM_ROUTE101")
t.equal(session.roamer.species, LATIAS, "LATIAS is in Hoenn")
move("EM_ROUTE102")
t.equal(raikou.map, "JO_ROUTE_34", "and nobody moves in Johto meanwhile")
go("JO_ROUTE_34")
t.equal(session.roamer.species, RAIKOU, "they wait there")

engine.Roamer.onBattleEnd(session, nil, "ran")
t.equal(today(), "2 loose, RAIKOU Route 34, ENTEI Not met yet", "who was met is on TODAY")
engine.Roamer.onBattleEnd(session, nil, "caught")
t.check(set.RAIKOU_OFF_TIN and not set.ENTEI_OFF_TIN, "who was caught does not come to the TIN TOWER")
t.check(session.roamer == entei, "and the engine goes on with the other")
move("JO_ROUTE_37")
t.equal(entei.map, "JO_ROUTE_34", "which still moves")
t.equal(today(), "1 loose, RAIKOU Done, ENTEI Not met yet", "TODAY knows")
engine.Roamer.onBattleEnd(session, nil, "caught")
t.equal(today(), "Done, RAIKOU Done, ENTEI Done", "and when it is over")
go("JO_ROUTE_30")
t.equal(#pack:all(), 2, "nobody comes back")
t.check(next(numbers) == nil, "who was only met or beaten may still be in another region")

-- RAIKOU caught in Kanto, with a new game's beasts still asleep.
session, bucket, set = { roamer = { species = RAIKOU, active = true, map = "FR_ROUTE_1", region = "kanto" } }, {},
  { BEASTS_GONE = true }
caught[RAIKOU], caught[250] = true, true
go("JO_ROUTE_29")
t.check(session.roamer.species == ENTEI and session.roamer.active, "in Johto only ENTEI runs")
t.check(set.RAIKOU_OFF_TIN and not set.ENTEI_OFF_TIN, "and RAIKOU does not come to the TIN TOWER")
t.equal(today(), "1 loose, RAIKOU Done, ENTEI Not met yet", "as TODAY says")
for _, name in ipairs({ "hoenn FLAG_CAUGHT_HO_OH", "kanto FLAG_FOUGHT_HO_OH", "johto HO_OH_CAUGHT" }) do
  t.check(numbers[name], "HO-OH is nowhere else: " .. name)
end
t.check(not numbers["johto LUGIA_CAUGHT"], "and LUGIA still is")
session.roamer = { species = ENTEI, active = true, map = "JO_ROUTE_30", region = "johto" }
caught[ENTEI] = true
go("JO_ROUTE_30")
t.check(session.roamer.active == false, "one caught across the sea stops at the next map")
session.roamer = { species = LATIAS, active = true, map = "EM_ROUTE110" }
caught[LATIAS] = true
go("EM_ROUTE101")
t.check(session.roamer.active, "LATIAS is of Hoenn alone, whose own rules hold")
t.finish()
