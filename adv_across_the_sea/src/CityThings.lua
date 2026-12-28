-- What stands in a big city, as src/MapThings.lua has it: the houses of
-- src/CityHomes.lua, and Celadon's two landmarks.
local folder = (...):gsub("[^.]+$", "")
local CityHomes = require(folder .. "CityHomes")
local CityHouses = require(folder .. "CityHouses")
local CityStreets = require(folder .. "CityStreets")
local Flats = require(folder .. "CityBlocksOfFlats")
local NameTent = require(folder .. "NameTent")
local RadioTowerFront = require(folder .. "RadioTowerFront")
local HostTiles = require(folder .. "HostTiles")

local CELADON, PAVED = HostTiles.CELADON, HostTiles.PAVED

-- `rows` of blocks of the set that begins at `first`.
local function blocks(first, rows)
  local out = {}
  for y, row in ipairs(rows) do
    out[y] = {}
    for x, block in ipairs(row) do out[y][x] = first + block end
  end
  return out
end

local function things(names, all)
  local out = {}
  for name, new in pairs(names) do
    out[new] = { cells = all[name].cells, blocks = blocks(PAVED, all[name].blocks) }
  end
  return out
end

local CityThings = {
  -- The doors of these four are on the second cell.
  cityHome = { cells = { 4, 4 }, high = 5, draw = CityHomes.home },
  billsHome = { cells = { 4, 4 }, high = 5, draw = CityHomes.billsHome },
  nameTent = { cells = { 5, 4 }, high = 6, draw = NameTent.draw }, -- and its, on the third,
  flowerShop = { cells = { 4, 4 }, high = 5, draw = CityHomes.flowerShop },
  bikeShop = { cells = { 4, 4 }, high = 5, draw = CityHomes.bikeShop },
  cityHouse = { cells = { 4, 4 }, high = 5, draw = CityHomes.house },
  undergroundHut = { cells = { 4, 4 }, high = 5, draw = CityHomes.underground },
  flats = { cells = { 5, 5 }, high = 6, draw = CityHomes.flats },
  offices = { cells = { 5, 5 }, high = 7, draw = Flats.offices },
  brickFlats = { cells = { 4, 4 }, high = 7, draw = Flats.brick },
  slimFlats = { cells = { 3, 4 }, high = 8, draw = Flats.slim },
  slimHouse = { cells = { 3, 4 }, high = 5, draw = Flats.slimLow },
  -- Nobody goes behind these two, where a lane would be hidden.
  brickTower = { cells = { 4, 6 }, high = 7, draw = Flats.brick },
  flatsWall = { cells = { 5, 6 }, high = 6, draw = CityHomes.flats },
  terrace = { cells = { 4, 4 }, high = 5, draw = Flats.terrace },
  -- The upper part of those that have another one right before them.
  flatsBack = { cells = { 5, 3 }, high = 4, draw = Flats.behind(CityHomes.flats, 4) },
  houseBack = { cells = { 4, 3 }, high = 4, draw = Flats.behind(CityHomes.house, 4) },
  brickBack = { cells = { 4, 3 }, high = 4, draw = Flats.behind(Flats.brick, 4) },
  houseTop = { cells = { 4, 3 }, high = 4, draw = Flats.behind(CityHomes.house, 4, 7) },
  -- Goldenrod's streets: the one from gate to gate, and those that leave it.
  mainStreet = CityStreets.thing({ across = 4, down = 39, meetings = { 4, 14, 30 }, kerbs = {
    { "left", 0, 4 }, { "right", 0, 4 }, { "left", 6, 14 }, { "right", 6, 14 }, { "left", 16, 30 },
    { "right", 16, 30 }, { "left", 32, 39 }, { "right", 32, 39 } } }),
  streetNorthWest = CityStreets.thing({ across = 12, down = 2, kerbs = { { "top", 0, 12 }, { "bottom", 0, 12 }, { "left", 0, 2 } } }),
  streetNorthEast = CityStreets.thing({ across = 12, down = 2, kerbs = { { "top", 0, 12 }, { "bottom", 0, 12 }, { "right", 0, 2 } } }),
  streetWest = CityStreets.thing({ across = 18, down = 2, kerbs = { { "top", 0, 18 }, { "bottom", 0, 18 }, { "left", 0, 2 } } }),
  streetEast = CityStreets.thing({ across = 14, down = 2, kerbs = { { "top", 0, 14 }, { "bottom", 0, 14 }, { "right", 0, 2 } } }),
  streetSouthWest = CityStreets.thing({ across = 6, down = 2, kerbs = { { "top", 0, 6 }, { "bottom", 0, 6 }, { "left", 0, 2 } } }),
  streetSouthEast = CityStreets.thing({ across = 10, down = 2, kerbs = { { "top", 0, 10 }, { "bottom", 0, 10 }, { "right", 0, 2 } } }),
  lamp = { cells = { 1, 1 }, high = 2, draw = CityHomes.lamp },
  -- One walks between its two feet.
  cityArch = { cells = { 4, 1 }, high = 3, draw = CityHomes.arch, steps = { { 1, 0, 0 }, { 2, 0, 0 } } },
  citySign = { cells = { 1, 1 }, blocks = blocks(PAVED, { { 0x003 } }) },
  radioTower = { cells = { 7, 12 }, high = 14, draw = RadioTowerFront.draw }, -- its door on the fourth cell
  station = { cells = { 9, 6 }, high = 7, draw = CityHouses.station }, -- and on the fifth
  -- The railway, two cells at a time, and where a street crosses it.
  track = { cells = { 2, 2 }, high = 2, draw = CityHouses.track },
  crossing = { cells = { 2, 2 }, high = 2, draw = CityHouses.crossing,
    steps = { { 0, 0, 0 }, { 1, 0, 0 }, { 0, 1, 0 }, { 1, 1, 0 } } },
  -- Its doors are on the third and the seventh cell.
  deptStore = { cells = { 9, 9 }, blocks = blocks(CELADON, {
    { 0x281, 0x282, 0x285, 0x286, 0x286, 0x286, 0x287, 0x282, 0x283 },
    { 0x289, 0x28A, 0x28D, 0x28E, 0x28E, 0x28E, 0x28F, 0x28A, 0x28B },
    { 0x289, 0x28A, 0x295, 0x296, 0x296, 0x296, 0x297, 0x28A, 0x28B },
    { 0x291, 0x292, 0x29D, 0x29E, 0x29E, 0x29E, 0x29F, 0x292, 0x293 },
    { 0x299, 0x29A, 0x290, 0x29B, 0x288, 0x29A, 0x290, 0x29B, 0x29C },
    { 0x2A1, 0x2A2, 0x298, 0x2A3, 0x284, 0x2A2, 0x298, 0x2A3, 0x2A4 },
    { 0x2A1, 0x2A2, 0x298, 0x2A3, 0x284, 0x2A2, 0x298, 0x2A3, 0x2A4 },
    { 0x2A1, 0x2A2, 0x2A0, 0x2A3, 0x284, 0x2A2, 0x2A0, 0x2A3, 0x2A4 },
    { 0x2A1, 0x2A2, 0x28C, 0x2A3, 0x284, 0x2A2, 0x28C, 0x2A3, 0x2A4 },
    { 0x2A9, 0x2AA, 0x294, 0x2AB, 0x284, 0x2AA, 0x294, 0x2AB, 0x2AC } }) },
  -- Its door is on the fourth.
  gameCorner = { cells = { 7, 4 }, blocks = blocks(CELADON, {
    { 0x2B0, 0x2B1, 0x2B1, 0x2B1, 0x2B1, 0x2B1, 0x2B2 }, { 0x2B8, 0x2B3, 0x2B3, 0x2B9, 0x2BB, 0x2BB, 0x2BA },
    { 0x2C0, 0x2B3, 0x2B4, 0x2C1, 0x2BC, 0x2BB, 0x2C2 }, { 0x2C8, 0x2B7, 0x2B5, 0x2C9, 0x2B6, 0x2B7, 0x2CA },
    { 0x2C3, 0x2BF, 0x2BD, 0x15B, 0x2BE, 0x2BF, 0x2C4 } }) },
}

-- `all`: the things of the smaller towns, some of which stand here too.
function CityThings.add(all)
  local paved = things({ center = "cityCenter", gym = "cityGym", gymSign = "cityGymSign", gate = "cityGate" }, all)
  for name, thing in pairs(paved) do all[name] = thing end
  for name, thing in pairs(CityThings) do
    if name ~= "add" then all[name] = thing end
  end
  return all
end

return CityThings
