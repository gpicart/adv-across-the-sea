-- Which legendary POKéMON the player still lacks, and where on the mapmaker's
-- map (src/SeaChart.lua) each one is now: the games' own (LegendSpots.lua) and
-- the ones that another mod puts on the map.
local folder = (...):gsub("[^.]+$", "")
local SeaChart = require(folder .. "SeaChart")
local RegionMapPages = require(folder .. "RegionMapPages")

local LegendHunt = {}
LegendHunt.__index = LegendHunt

local HOST = "hoenn"
local FAR_ISLES = "sevii" -- where the sheet has what lies beyond KANTO
-- Emerald's places count their cells from the first one of land.
local HOST_X, HOST_Y = 1, 2
LegendHunt.WAITS, LegendHunt.ROAMS, LegendHunt.UNSEEN = "waits", "roams", "unseen"
LegendHunt.CAUGHT, LegendHunt.GONE = "caught", "gone"
local CAUGHT, GONE = LegendHunt.CAUGHT, LegendHunt.GONE

-- `rows` are main.lua's; `roamers` is src/RegionRoamers.lua; `guests()` lists
-- another mod's as { name, map }; `maps()` are the game's.  `own`: a region
-- that is read from no game, with its `id`, `isSet(flag)`, `placeOf(mapId)`
-- (src/PlaceChart.lua's) and `walkers()`, everyone who runs along its roads.
function LegendHunt.new(engine, spots, rows, sources)
  local self = setmetatable({ engine = engine, spots = spots, rows = {}, roamers = sources.roamers,
    guests = sources.guests, maps = sources.maps, screen = sources.screen, own = sources.own }, LegendHunt)
  for _, row in ipairs(rows) do self.rows[row.region.id] = row end
  self.names = engine.Constants.of(engine.GameVersion.get())
  return self
end

function LegendHunt:species(name) return self.names.species.byName[name] end

function LegendHunt:isCaught(species)
  local session = self.engine.Runtime.getSession()
  return session ~= nil and self.engine.Dex.isCaught(session.dex, species)
end

function LegendHunt:isOwn(regionId) return self.own ~= nil and self.own.id == regionId end

function LegendHunt:isGone(spot)
  if self:isOwn(spot.region) then return self.own.isSet(spot.gone) end
  local row, flags = self.rows[spot.region], self.names.flags
  local id = row and row.numbers:flag(row.numbers.from.flags.byName[spot.gone]) or flags.byName[spot.gone]
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, id) == true
end

-- The cell of a place of Kanto's own map; nothing for one of the Sevii's.
local function cellOf(page, sec)
  local found, count = {}, 0
  for _, cell in ipairs(page.cells) do
    if cell.sec == sec or RegionMapPages.inside(page, cell.x, cell.y) == sec then
      count = count + 1
      found[count] = { cell.x + RegionMapPages.X, cell.y + RegionMapPages.Y }
    end
  end
  return found[math.ceil(count / 2)]
end

-- Where a map is on the sheet and the name of the place.
function LegendHunt:locate(mapId)
  local own = self.own and self.own.placeOf(mapId)
  if own then return self.own.id, own.squares[math.ceil(#own.squares / 2)], own.name end
  local def = self.maps()[mapId]
  local sec = def and tonumber(def.regionMapSectionId)
  local entry = sec and self.engine.Mapsec.entry(sec)
  if not entry or def.region and not self.rows[def.region] then return nil end -- Johto while it is closed
  for id, row in pairs(self.rows) do
    if row.owns(mapId) then
      self.screen:load()
      return id, cellOf(row.map.pages[1], sec) or FAR_ISLES, entry.name
    end
  end
  return HOST, { entry.x + HOST_X + math.floor(entry.width / 2), entry.y + HOST_Y + math.floor(entry.height / 2) },
    entry.name
end

local function mark(state, species, region, at, place)
  local x, y = SeaChart.spot(region, at)
  return { state = state, species = species, x = x, y = y, place = place }
end

-- The engine's own of a region, or the one that a spot is for.
function LegendHunt:walkerOf(spot)
  if not self:isOwn(spot.region) then return self.roamers:of(spot.region) end
  for _, one in ipairs(self.own.walkers()) do
    if tonumber(one.species) == self:species(spot.species) then return one end
  end
end

-- The one that walks in a region: nobody has set it free yet, it walks, or a
-- battle ended its walk.
function LegendHunt:walker(spot)
  local walker = self:walkerOf(spot)
  local species = walker and tonumber(walker.species) or self:species(spot.species)
  if walker and walker.active ~= false and type(walker.map) == "string" then
    local region, at, place = self:locate(walker.map)
    if region then return mark(LegendHunt.ROAMS, species, region, at, place) end
  end
  local state = not walker and LegendHunt.UNSEEN or self:isCaught(species) and CAUGHT or GONE
  return mark(state, species, spot.region, spot.ask.at, spot.ask.place)
end

function LegendHunt:standing(spot)
  local species, at, place, state = self:species(spot.species), spot.at, spot.place, LegendHunt.WAITS
  if spot.weather then
    local now = spot.weather[self.engine.Space.store.vars[self.names.vars.byName[spot.ask.var]] or 0]
    if now then place, at = now[1], { now[2], now[3] }
    else state, at, place = LegendHunt.UNSEEN, spot.ask.at, spot.ask.place end
  end
  if self:isCaught(species) then state = CAUGHT elseif self:isGone(spot) then state = GONE end
  return mark(state, species, spot.region, at, place)
end

-- Another mod's, but for those that the games have.
function LegendHunt:addGuests(marks)
  local known = {}
  for _, one in ipairs(marks) do known[one.species] = true end
  for _, guest in ipairs(self.guests()) do
    local species = self:species("SPECIES_" .. tostring(guest.name))
    local region, at, place = self:locate(guest.map)
    if species and region and SeaChart.has(region) and not known[species] then
      known[species] = true
      marks[#marks + 1] = mark(self:isCaught(species) and CAUGHT or LegendHunt.WAITS, species, region, at, place)
    end
  end
end

-- Two at the same place stand side by side.
local BESIDE, NEAR = 9, 5
local function spread(marks)
  for i, one in ipairs(marks) do
    for j = 1, i - 1 do
      local other = marks[j]
      if math.abs(one.x - other.x) < NEAR and math.abs(one.y - other.y) < NEAR then one.x = other.x + BESIDE end
    end
  end
end

-- The marks of the map, from the left to the right.
function LegendHunt:marks()
  local out = {}
  for _, spot in ipairs(self.spots) do
    if SeaChart.has(spot.region) then out[#out + 1] = spot.roams and self:walker(spot) or self:standing(spot) end
  end
  self:addGuests(out)
  spread(out)
  for i, one in ipairs(out) do one.order = i end
  table.sort(out, function(a, b)
    if a.x ~= b.x then return a.x < b.x end
    return a.order < b.order
  end)
  return out
end

return LegendHunt
