-- RAIKOU and ENTEI, who run along Johto's roads since they woke up under the
-- BURNED TOWER (src/RoamingPack.lua).  SUICUNE is not with them: it waits at
-- the TIN TOWER (src/PlaceTinTower.lua).
--
--   level    of both
--   awake    the flag that says they are loose
--   walkers  `choice` is the one FireRed gives them for (the first POKéMON its
--            player chose); `gone`, the flag for who was caught or beaten
--   routes   each one and where they go from it, as Emerald's own list has
--            them.  Never less than two ways on: with one, the engine would
--            look for another for ever
local function route(number) return "JO_ROUTE_" .. number end

local ROADS = {
  { 29, 30, 46 }, { 30, 29, 31 }, { 31, 30, 32, 36 }, { 32, 31, 33, 36 }, { 33, 32, 34 }, { 34, 33, 35 },
  { 35, 34, 36 }, { 36, 31, 32, 35, 37 }, { 37, 36, 38, 42 }, { 38, 37, 39, 42 }, { 39, 37, 38 },
  { 42, 37, 38, 43, 44 }, { 43, 42, 44 }, { 44, 42, 43, 45 }, { 45, 44, 46 }, { 46, 29, 45 },
}

local routes = {}
for i, road in ipairs(ROADS) do
  routes[i] = {}
  for j, number in ipairs(road) do routes[i][j] = route(number) end
end

return {
  level = 40,
  awake = "BEASTS_GONE",
  walkers = {
    { species = "SPECIES_RAIKOU", name = "RAIKOU", choice = 1, gone = "RAIKOU_OFF_TIN" },
    { species = "SPECIES_ENTEI", name = "ENTEI", choice = 0, gone = "ENTEI_OFF_TIN" },
  },
  routes = routes,
}
