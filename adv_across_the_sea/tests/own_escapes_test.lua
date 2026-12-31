-- Where an ESCAPE ROPE and DIG work in Johto, and where they lead.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local OwnEscapes, Johto = Kit.module("OwnEscapes"), Kit.module("Johto")

local OPEN = { [1] = true, [2] = true, [3] = true } -- a town, a city, a road
local CAVE = 4
local count = 0
for _, place in ipairs(Johto.places) do
  local isAllowed = OwnEscapes.isAllowed(place.id)
  count = count + (isAllowed and 1 or 0)
  if place.mapType == CAVE then t.check(isAllowed, "out of a cave: " .. place.id) end
  if isAllowed then
    t.check(not (OPEN[place.mapType] or place.like) or place.id == "JO_ILEX_FOREST", "an inside: " .. place.id)
  end
end
t.equal(count, 73, "how many they are")
for id, isOne in pairs({ JO_SPROUT_TOWER_3F = true, JO_LIGHTHOUSE_6F = true, JO_RUINS_KABUTO_ITEMS = true,
  JO_RUINS_RESEARCH_CENTER = false, JO_TIN_TOWER_9F = true, JO_TIN_TOWER_ROOF = false, JO_RADIO_TOWER_1F = false,
  JO_DRAGON_SHRINE = false, JO_VIOLET_GYM = false, EM_MT_PYRE_1F = false }) do
  t.equal(OwnEscapes.isAllowed(id), isOne, id)
end

local moves, map = { isDungeon = function(kind) return kind == CAVE end }, "JO_SPROUT_TOWER_1F"
local handlers, session = {}, {}
OwnEscapes.install(Johto, { FieldMoves = moves, Map = setmetatable({}, { __index = function() return map end }),
  Runtime = { getSession = function() return session end } }, {
  on = function(_, name, call) handlers[name] = call end })
t.check(moves.isDungeon(8), "DIG in a tower")
map = "JO_VIOLET_GYM"
t.check(not moves.isDungeon(8), "and not in a GYM")
t.check(moves.isDungeon(CAVE), "in a cave as before")

-- As the engine keeps it: a cell under the way.
local function wentIn(from, x, y)
  session.escapeWarp = { map = from, x = x, y = y + 1 }
  handlers["map.entered"]()
  local to = session.escapeWarp
  return ("%s %d,%d"):format(to.map, to.x, to.y)
end
t.equal(wentIn("JO_VIOLET_CITY", 23, 9), "JO_VIOLET_CITY 23,10", "before the tower's door")
t.equal(wentIn("JO_ROUTE_34", 21, 37), "JO_ROUTE_34 21,36", "at the end of the road, not past it")
t.equal(wentIn("JO_ILEX_FOREST", 7, 44), "JO_ROUTE_34 21,36", "and not back into ILEX FOREST")
t.equal(wentIn("EM_ROUTE_104", 4, 5), "EM_ROUTE_104 4,6", "Hoenn's as they were")

t.finish()
