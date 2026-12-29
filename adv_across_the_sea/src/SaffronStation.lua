-- The station of the MAGNET TRAIN in Saffron City, where the two tall houses
-- beside SILPH CO. were: the same building as Goldenrod City's.  The city is
-- the player's own FireRed's; this puts a building on it.
local folder = (...):gsub("[^.]+$", "")
local AddedBlocks = require(folder .. "AddedBlocks")
local CityHouses = require(folder .. "CityHouses")
local MapLayouts = require(folder .. "MapLayouts")

local SaffronStation = { MAP = "FR_SAFFRON_CITY", INSIDE = "FR_SAFFRON_STATION", TWIN = "JO_GOLDENROD_STATION" }

SaffronStation.PAIR = "general__saffron_city"
local FIRST, GROUND = 0x400, 0x2EC -- past the blocks a game can have; the dark paving round the houses
local LEFT, TOP = 20, 25 -- its upper left cell
SaffronStation.DOOR = { x = LEFT + 4, y = TOP + 5 }
SaffronStation.SIGN = { x = LEFT + 6, y = TOP + 6 }
local OPEN, SOLID, READ = { 0, 3 }, { 7, 0 }, { 0x82, 0 } -- a cell to walk, a wall and a sign, and how high each is
local DOOR = 0x69 -- MB_ANIMATED_DOOR, as in src/Doorways.lua
-- What is there instead of the houses and their fence: { x, y, wide, high, block, what it is }.
local PAVED = { { 19, 25, 1, 1, 0x2E9 }, { 19, 26, 1, 1, 0x2E4 }, { 19, 27, 1, 4, GROUND }, { 19, 31, 10, 1, GROUND },
  { 19, 32, 1, 1, 0x2F3 }, { 20, 32, 11, 1, 0x2F4 }, { 26, 31, 1, 1, 0x002, READ } }

local function blocks()
  SaffronStation.added = SaffronStation.added or AddedBlocks.new(CityHouses.station(), GROUND, FIRST, 1)
  return SaffronStation.added
end

-- The city's blocks as they are read; `tag`: of its region.
function SaffronStation.lend(cache, tag)
  blocks():install(cache, "/native/" .. tag .. SaffronStation.PAIR .. "/")
end

local function doorOf(places)
  for _, place in ipairs(places) do
    for _, door in ipairs(place.doors or {}) do
      if door.to == SaffronStation.TWIN and door[3] == "door" then return place.id, door end
    end
  end
end

-- The door opens as its twin's: `list` is the engine's of the city's region
-- (src/RegionDoors.lua), `doors` src/OwnDoors.lua and `places` its maps.
function SaffronStation.addDoor(list, doors, places)
  local twin, door = doorOf(places)
  local theirs = doors:list(twin)
  local town = doors.import.blocks[twin]
  local own = theirs.by_mid[town.numbers[town:key(door[1], door[2]) + 1]]
  local number = blocks():number(SaffronStation.DOOR.x - LEFT, SaffronStation.DOOR.y - TOP)
  list.doors[own.tile], list.by_mid[number] = theirs.doors[own.tile], own
end

-- The city's cells with the station: each { mid, coll, elev }.
function SaffronStation.cells(layout)
  local added, out = blocks(), {}
  for i, cell in ipairs(layout.cells) do out[i] = cell end
  local function put(x, y, mid, what) out[y * layout.width + x + 1] = { mid = mid, coll = what[1], elev = what[2] } end
  for _, row in ipairs(PAVED) do
    for y = row[2], row[2] + row[4] - 1 do
      for x = row[1], row[1] + row[3] - 1 do put(x, y, row[5], row[6] or OPEN) end
    end
  end
  for row = 0, added.down - 1 do
    for column = 0, added.across - 1 do
      local x, y = LEFT + column, TOP + row
      local isDoor = x == SaffronStation.DOOR.x and y == SaffronStation.DOOR.y
      put(x, y, added:number(column, row), (row < added.tall or isDoor) and OPEN or SOLID)
    end
  end
  return out
end

-- On the game's `maps`, with the way in: `tag` as above.
function SaffronStation.build(maps, interactions, tag)
  local city, inside, door = maps[SaffronStation.MAP], maps[SaffronStation.INSIDE], SaffronStation.DOOR
  MapLayouts.change(city.midLayout, SaffronStation.cells(city.midLayout))
  local way = { x = door.x, y = door.y, destMap = SaffronStation.INSIDE, destWarp = 1 }
  city.warps[#city.warps + 1] = way
  inside.warps[1].destWarp = #city.warps
  inside.regionMapSectionId = city.regionMapSectionId
  local does = interactions.behaviors[tag .. SaffronStation.PAIR]
  does[blocks():number(door.x - LEFT, door.y - TOP)] = DOOR
end

return SaffronStation
