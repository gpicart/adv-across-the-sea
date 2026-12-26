-- What the player has seen of each region, and so which pages of the map can
-- be opened: always the ones of the region they are in, and after a League
-- also the ones of the others, if they have been there.
local RegionTravel = {}
RegionTravel.__index = RegionTravel

local WON = "FLAG_SYS_GAME_CLEAR"
local HOST_AT = 2 -- Emerald's page goes before the second region's
local FIRST_TOWN, LAST_TOWN = "FLAG_VISITED_LITTLEROOT_TOWN", "FLAG_VISITED_EVER_GRANDE_CITY"

-- `rows` are main.lua's, one a region; one that is read from no game tells
-- what was seen of it by itself (src/OwnMapRow.lua).
function RegionTravel.new(engine, rows)
  return setmetatable({ engine = engine, rows = rows }, RegionTravel)
end

function RegionTravel:flag(id)
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, id) == true
end

-- A flag of a region by its name; `row` nil is Emerald.
function RegionTravel:named(row, name)
  local flags = (row or self.rows[1]).numbers[row and "from" or "to"].flags
  local id = assert(flags.byName[name], name)
  return self:flag(row and row.numbers:flag(id) or id)
end

function RegionTravel:wonLeague()
  if self:named(nil, WON) then return true end
  for _, row in ipairs(self.rows) do
    if row.won and row.won() or not row.won and self:named(row, WON) then return true end
  end
  return false
end

-- Has the player been in a place where Fly lands, or inside a cave?  The
-- engine's own list of FireRed's map tells which flag is each place's.
function RegionTravel:seen(row, sec)
  if row.seen then return row:seen(sec) end
  local screen = self.engine.TownMap
  local flag, mode = screen.isFlagSet, screen.mode
  screen.isFlagSet = function(name) return self:named(row, name) end
  screen.mode = "fly"
  local place, cave = screen.mapsecType(sec), screen.dungeonMapsecType(sec)
  screen.isFlagSet, screen.mode = flag, mode
  local visited = screen.MAPSECTYPE.VISITED
  return place == visited or cave == visited
end

function RegionTravel:beenIn(row)
  if row then
    for sec in pairs(row.map.landings) do
      if self:seen(row, sec) then return true end
    end
    return false
  end
  local ids = self.rows[1].numbers.to.flags.byName
  for id = ids[FIRST_TOWN], ids[LAST_TOWN] do
    if self:flag(id) then return true end
  end
  return false
end

-- The region the player is in; nil is Emerald's.
function RegionTravel:here()
  for _, row in ipairs(self.rows) do
    if row.here() then return row end
  end
end

local function addPages(self, out, row, home)
  for _, page in ipairs(row.map.pages) do
    if page == home or not page.opens or self:named(row, page.opens) then out[#out + 1] = page end
  end
end

-- `home` is the page the player is on; `hostPage` is Emerald's.  As in
-- FireRed, Fly does not leave the page (Kanto and the Sevii Islands are a
-- boat apart) until a League is won.
function RegionTravel:pages(hostPage, home, mode)
  local here, across = self:here(), self:wonLeague()
  if mode == "fly" and not across then return { home } end
  local out = {}
  for index = 1, math.max(#self.rows, HOST_AT) do
    local row = self.rows[index]
    if index == HOST_AT and (not here or across and self:beenIn(nil)) then out[#out + 1] = hostPage end
    if row and (row == here or across and self:beenIn(row)) then addPages(self, out, row, home) end
  end
  return out
end

return RegionTravel
