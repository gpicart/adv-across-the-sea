-- The marks of the mapmaker's map: where each legendary POKéMON is, and what
-- the map says when it is caught, beaten, walking or not seen yet.
local Kit = dofile((arg[0]:match("^(.*/)") or "./") .. "kit.lua")
local t = Kit.new()
local fireRed, emerald = Kit.constants()
local Hunt, Spots, Marks = Kit.module("LegendHunt"), Kit.module("LegendSpots"), Kit.module("LegendMarks")
local Chart = Kit.module("SeaChart")

local store, caught, walkers, guests = { vars = {}, flags = {} }, {}, {}, {}
local engine = {
  Constants = { of = function() return emerald end }, GameVersion = { get = function() return "emerald" end },
  Runtime = { getSession = function() return { dex = {} } end },
  Dex = { isCaught = function(_, species) return caught[species] == true end },
  Flags = { getFlag = function(from, _, id) return from.flags[id] == true end }, Space = { store = store },
  Mapsec = { entry = function(sec)
    if sec == 25 then return { name = "ROUTE 110", x = 8, y = 7, width = 1, height = 3 } end
    return { name = "FAR ISLE", x = 0, y = 0, width = 1, height = 1 }
  end },
}
local row = {
  region = Kit.kanto(), numbers = Kit.numbers(), owns = function(id) return id:find("^FR_") ~= nil end,
  map = { pages = { { cells = {} } } },
}
local hunt = Hunt.new(engine, Spots, { row }, {
  roamers = { of = function(_, region) return walkers[region] end }, screen = { load = function() end },
  guests = function() return guests end,
  maps = function() return { EM_ROUTE110 = { regionMapSectionId = 25 }, FR_ISLE = { regionMapSectionId = 143 } } end,
})
local function find(name)
  for _, one in ipairs(hunt:marks()) do
    if one.species == emerald.species.byName["SPECIES_" .. name] then return one end
  end
end
local function said(name) local one = find(name) return one and one.state .. " " .. one.place end

t.equal(#hunt:marks(), #Spots, "a mark each")
for _, one in ipairs(hunt:marks()) do
  t.check(one.x > 6 and one.x < Chart.WIDTH - 10 and one.y > 16 and one.y < Chart.HEIGHT - 6,
    one.place .. ": on the sheet")
end
for _, spot in ipairs(Spots) do
  local ids = spot.region == "hoenn" and emerald or fireRed
  t.check(emerald.species.byName[spot.species], spot.species)
  t.check(spot.roams or ids.flags.byName[spot.gone], spot.species .. ": its flag")
  t.check(spot.at or spot.ask, spot.species .. ": a place")
end

t.equal(said("GROUDON"), "unseen WEATHER INSTITUTE", "nobody knows yet")
store.vars[emerald.vars.byName.VAR_ABNORMAL_WEATHER_LOCATION] = 11
t.equal(said("KYOGRE"), "waits ROUTE 125", "the weather tells")
t.equal(said("GROUDON"), "unseen WEATHER INSTITUTE", "of one at a time")
store.flags[0x2000 + fireRed.flags.byName.FLAG_FOUGHT_MEWTWO] = true
t.equal(find("MEWTWO").state, "gone", "beaten")
caught[emerald.species.byName.SPECIES_MEWTWO] = true
t.equal(find("MEWTWO").state, "caught", "or caught")

t.equal(said("LATIAS"), "unseen TV NEWS AT HOME", "at home")
walkers.hoenn = { species = emerald.species.byName.SPECIES_LATIOS, active = true, map = "EM_ROUTE110" }
t.equal(said("LATIOS"), "roams ROUTE 110", "where it is now")
walkers.hoenn.active = false
t.equal(find("LATIOS").state, "gone", "and it walks no more")

guests = { { name = "CELEBI", map = "FR_ISLE" }, { name = "RAYQUAZA", map = "FR_ISLE" },
  { name = "MEW", map = "NOWHERE" } }
t.equal(said("CELEBI"), "waits FAR ISLE", "another mod's")
t.equal(said("RAYQUAZA"), "waits SKY PILLAR", "but not twice")
t.equal(find("MEW"), nil, "nor without a map")

-- With Johto on the sheet.
local Region = Kit.module("Johto")
local places, set, loose = Kit.module("PlaceChart").new(Region), {}, {}
local spots = { unpack(Spots) }
for _, spot in ipairs(Kit.module("LegendSpotsJohto")) do
  spots[#spots + 1] = spot
  t.check(spot.roams or Region.story.flags[spot.gone], spot.species .. ": its flag in Johto")
end
hunt.spots, guests = spots, {}
hunt.own = {
  id = "johto", isSet = function(name) return set[name] == true end, walkers = function() return loose end,
  placeOf = function(mapId) return mapId:find("^JO_") and places:of(mapId) or nil end,
}
t.equal(#hunt:marks(), #Spots, "nothing of Johto on the sheet of two")
Chart.layout = Kit.module("SeaLayoutThree")
t.equal(#hunt:marks(), #Spots + 5, "five more on the sheet of three")
for _, one in ipairs(hunt:marks()) do
  t.check(one.x > 6 and one.x < Chart.WIDTH - 10 and one.y > 16 and one.y < Chart.HEIGHT - 6,
    one.place .. ": on the sheet of three")
end
t.equal(said("LUGIA"), "waits WHIRL ISLANDS", "LUGIA waits")
set.LUGIA_MET = true
t.equal(said("LUGIA"), "gone WHIRL ISLANDS", "until it is met")
t.equal(said("ENTEI"), "unseen BURNED TOWER", "asleep")
loose = { { species = emerald.species.byName.SPECIES_ENTEI, active = true, map = "JO_ROUTE_38" } }
t.equal(said("ENTEI"), "roams ROUTE 38", "and then on the road")
Chart.layout = Kit.module("SeaLayoutTwo")

local lines = Marks.wrap("ASK THE WEATHER INSTITUTE", 15, function(text) return #text end)
t.equal(table.concat(lines, "/"), "ASK THE WEATHER/INSTITUTE", "in two lines")

t.finish()
