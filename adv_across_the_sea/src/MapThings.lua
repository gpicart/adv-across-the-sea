-- What stands on a map of ours, by name:
--
--   cells   { width, height } it takes on the ground; no height for what
--           goes over everything, as a railway on its pillars
--   blocks  rows of blocks of Kanto's towns (src/HostTiles.lua), which may be
--           higher than its cells; or
--   draw    gives its picture, `high` cells high, which stands on the lowest
--           row of its cells.  What is higher than them is drawn over whoever
--           walks behind
--   frames  of one that moves: how many pictures `draw(tiles, frame)` gives,
--           from 0.  All of those of a map have as many
--   flat    of one that lies on the ground, as what is painted on it: it is
--           under the people, and its cells do what they did
--   seen    of one with holes as large as a cell: whether something of it is on
--           a column and a line of its cells, from 0
--   steps   its cells that are walked: { column, rows above the lowest, what
--           the cell does }, as stairs with a rail
local folder = (...):gsub("[^.]+$", "")
local BurnedCellar = require(folder .. "BurnedCellar")
local CaveMouth = require(folder .. "CaveMouth")
local CityThings = require(folder .. "CityThings")
local JohtoHouses = require(folder .. "JohtoHouses")
local OldHouses = require(folder .. "OldHouses")
local EcruteakHouses = require(folder .. "EcruteakHouses")
local FreeLadder = require(folder .. "FreeLadder")
local ForestShrine = require(folder .. "ForestShrine")
local HarbourThings = require(folder .. "HarbourThings")
local HostTiles = require(folder .. "HostTiles")
local LakeThings = require(folder .. "LakeThings")
local ThatchHouses = require(folder .. "ThatchHouses")
local DragonHall = require(folder .. "DragonHall")
local RoadThings = require(folder .. "RoadThings")
local ParkThings = require(folder .. "ParkThings")
local PondSpring = require(folder .. "PondSpring")
local SeaThings = require(folder .. "SeaThings")
local YardThings = require(folder .. "YardThings")
local CAVE, FROST = HostTiles.CAVE, HostTiles.FROST

-- metatile_behaviors.h: a cell that is not left, or entered, by a side.
local NOT_EAST, NOT_WEST, NOT_SOUTH, NOT_NORTH_EAST = 0x30, 0x31, 0x33, 0x34

-- One walks beside the shrine, under the ends of its eaves, but not behind it,
-- where nobody would be seen.  There are trees at the back of its left side.
local SHRINE_SIDES = { { 0, 0, 0 }, { 3, 0, 0 }, { 3, 1, 0 }, { 3, 2, 0 } }

-- The ends of the torii's beams go over the trees at its sides, whose lowest
-- row has nothing of it.
local function overTrees(column, line) return line < 3 or column > 0 and column < 5 end

local GATE_ROOF = { 0x04C, 0x04D, 0x04D, 0x04D, 0x04D, 0x04E }
local SIDE_GATE = { { false, 0x044, 0x045, 0x045, 0x045, 0x045, 0x046, false },
  { 0x18D, 0x04C, 0x04D, 0x04D, 0x04D, 0x04D, 0x04E, 0x18E },
  { 0x138, 0x183, 0x184, 0x184, 0x184, 0x184, 0x185, 0x13C },
  { 0x140, 0x1B6, 0x1B5, 0x1B5, 0x1B5, 0x1B5, 0x1B7, 0x144 },
  { 0x148, 0x064, 0x065, 0x065, 0x065, 0x065, 0x066, 0x14C } }
-- Its first and last block end the path at that side, unless it goes on there.
local LIGHT_ENDS = { [1] = -1, [4] = 1 }
local FOUR_STEPS = { { 0, 0, 0 }, { 1, 0, 0 }, { 2, 0, 0 }, { 3, 0, 0 } }

return YardThings.add(BurnedCellar.add(DragonHall.add(RoadThings.add(LakeThings.add(
  HarbourThings.add(SeaThings.add(ParkThings.add(CityThings.add({
  center = { cells = { 5, 4 }, blocks = {
    { 0x17B, 0x17C, 0x17D, 0x17E, 0x17F }, { 0x048, 0x049, 0x04A, 0x04B, 0x187 },
    { 0x050, 0x051, 0x052, 0x053, 0x18F }, { 0x058, 0x059, 0x05A, 0x05B, 0x197 },
    { 0x060, 0x061, 0x062, 0x186, 0x19F } } },
  mart = { cells = { 4, 3 }, blocks = { { 0x028, 0x029, 0x02A, 0x02B }, { 0x030, 0x031, 0x032, 0x033 },
    { 0x038, 0x039, 0x03A, 0x03B }, { 0x040, 0x041, 0x062, 0x063 } } },
  gym = { cells = { 7, 4 }, blocks = { { 0x139, 0x13A, 0x13A, 0x13A, 0x13A, 0x13A, 0x13B },
    { 0x141, 0x142, 0x142, 0x142, 0x142, 0x142, 0x143 }, { 0x149, 0x14A, 0x14A, 0x14A, 0x14A, 0x14A, 0x14B },
    { 0x150, 0x151, 0x152, 0x153, 0x154, 0x155, 0x156 }, { 0x158, 0x159, 0x15A, 0x15B, 0x15C, 0x15D, 0x15E } } },
  gymSign = { cells = { 1, 1 }, blocks = { { 0x160 }, { 0x168 } } },
  beachGymSign = { cells = { 1, 1 }, blocks = { { 0x160 }, { HostTiles.SANDY + 0x168 } } },
  -- A hill with a cave in it, on its fifth cell.
  cave = { cells = { 8, 6 }, blocks = { { 0x068, 0x069, 0x069, 0x069, 0x069, 0x069, 0x069, 0x06A },
    { 0x070, 0x06B, 0x06C, 0x06C, 0x06C, 0x06C, 0x06D, 0x072 },
    { 0x070, 0x073, 0x071, 0x071, 0x071, 0x071, 0x075, 0x072 },
    { 0x070, 0x073, 0x071, 0x071, 0x071, 0x071, 0x075, 0x072 },
    { 0x070, 0x07B, 0x07C, 0x07C, 0x07C, 0x07C, 0x07D, 0x072 },
    { 0x078, 0x079, 0x079, 0x079, 0x0A9, 0x079, 0x079, 0x07A } } },
  mouth = { cells = { 1, 1 }, blocks = { { 0x0A9 } } }, -- of a cave, in the face of a hill
  -- In a cave: the light of day in the wall below, and the ways up and down.
  caveExit = { cells = { 3, 1 }, blocks = { { CAVE + 0x2C8, CAVE + 0x2C9, CAVE + 0x2CA } } },
  caveWay = { cells = { 1, 1 }, high = 1, draw = CaveMouth.draw }, -- into another part of it
  ladderUp = { cells = { 1, 2 }, blocks = { { CAVE + 0x28E }, { CAVE + 0x296 } } },
  ladderDown = { cells = { 1, 1 }, blocks = { { CAVE + 0x285 } } },
  -- The same in a cave of ice, and a hole.
  coldExit = { cells = { 3, 1 }, blocks = { { FROST + 0x2C8, FROST + 0x2C9, FROST + 0x2CA } } },
  coldUp = { cells = { 1, 1 }, high = 2, draw = FreeLadder.draw },
  coldDown = { cells = { 1, 1 }, blocks = { { FROST + 0x285 } } },
  coldHole = { cells = { 1, 1 }, blocks = { { FROST + 0x286 } } },
  -- The house where a road becomes another one, its door from the second cell
  -- to the fifth, and the light on the ground before it.  From behind only its
  -- roof is seen, down to the edge of the map.
  gate = { cells = { 6, 4 }, behind = 2, blocks = { { 0x044, 0x045, 0x045, 0x045, 0x045, 0x046 }, GATE_ROOF, GATE_ROOF,
    { 0x183, 0x184, 0x184, 0x184, 0x184, 0x185 }, { 0x05C, 0x188, 0x189, 0x189, 0x18A, 0x05E },
    { 0x064, 0x190, 0x191, 0x191, 0x192, 0x066 } } },
  gateLight = { cells = { 4, 1 }, blocks = { { 0x198, 0x199, 0x199, 0x19A } }, steps = FOUR_STEPS, ends = LIGHT_ENDS },
  gateBehind = { cells = { 6, 8 }, blocks = { { 0x044, 0x045, 0x045, 0x045, 0x045, 0x046 }, GATE_ROOF, GATE_ROOF,
    GATE_ROOF, GATE_ROOF, GATE_ROOF, GATE_ROOF, GATE_ROOF } },
  gateLightBehind = { cells = { 4, 1 }, blocks = { { 0x178, 0x179, 0x179, 0x17A } }, steps = FOUR_STEPS,
    ends = LIGHT_ENDS },
  -- The same house on a road that goes from side to side.  Its doors are the
  -- first and the last cell of its lowest row but one.
  sideGate = { cells = { 8, 3 }, behind = 2, blocks = SIDE_GATE, onGround = { true, [8] = true } },
  shrine = { cells = { 4, 3 }, high = 5, draw = ForestShrine.draw, steps = SHRINE_SIDES },
  mailbox = { cells = { 1, 1 }, blocks = { { 0x2A5 }, { 0x2AD } } },
  -- Logs, side by side, and one behind the other on the left.
  fence = { cells = { 1, 1 }, blocks = { { 0x0E6 } } },
  fenceCorner = { cells = { 1, 1 }, blocks = { { 0x0E8 } } },
  sideFence = { cells = { 1, 1 }, blocks = { { 0x0F0 } } },
  -- The stairs on its right go up to a landing, where Elm's own door is.  The
  -- last two are the grass beyond its rail.
  lab = { cells = { 7, 4 }, high = 6, draw = JohtoHouses.lab,
    steps = { { 6, 0, NOT_EAST }, { 6, 1, NOT_EAST }, { 6, 2, NOT_EAST }, { 6, 3, NOT_NORTH_EAST },
      { 7, 3, NOT_WEST }, { 6, 4, NOT_SOUTH } } },
  playersHome = { cells = { 5, 4 }, high = 6, draw = JohtoHouses.playersHome },
  home = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.cabin },
  researchCenter = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.researchCabin },
  pinkHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.pinkCabin },
  oldHome = { cells = { 5, 3 }, high = 6, draw = OldHouses.home },
  kurtsHome = { cells = { 5, 3 }, high = 6, draw = ThatchHouses.kurts },
  kiln = { cells = { 5, 3 }, high = 5, draw = ThatchHouses.kiln },
  logs = { cells = { 1, 1 }, high = 1, draw = ThatchHouses.logs },
  well = { cells = { 3, 2 }, high = 3, draw = OldHouses.well },
  academy = { cells = { 8, 3 }, high = 7, draw = OldHouses.academy },
  tower = { cells = { 8, 5 }, high = 10, draw = OldHouses.tower },
  redHome = { cells = { 5, 3 }, high = 5, draw = EcruteakHouses.home },
  sagesHome = { cells = { 5, 3 }, high = 5, draw = EcruteakHouses.sagesHome },
  -- Its door is on the fourth cell.
  sagesHall = { cells = { 8, 3 }, high = 7, draw = EcruteakHouses.sagesHall },
  torii = { cells = { 6, 1 }, high = 4, draw = EcruteakHouses.torii, seen = overTrees,
    steps = { { 2, 0, 0 }, { 3, 0, 0 } } },
  spring = { cells = { 5, 2 }, high = 3, draw = PondSpring.hill, frames = PondSpring.FRAMES },
  springRings = { cells = { 5, 2 }, high = 2, flat = true, draw = PondSpring.rings, frames = PondSpring.FRAMES },
  theatre = { cells = { 7, 4 }, high = 8, draw = EcruteakHouses.theatre },
  bellTower = { cells = { 6, 4 }, high = 15, draw = EcruteakHouses.bellTower },
  burnedTower = { cells = { 7, 4 }, high = 7, draw = EcruteakHouses.burnedTower },
  ochreHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.ochreCabin },
  portHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.portCabin },
  islandHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.islandCabin },
  ninjaHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.ninjaCabin },
  souvenirs = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.souvenirs },
  farmHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.farmCabin },
  mountainHome = { cells = { 5, 3 }, high = 5, draw = JohtoHouses.mountainCabin },
})))))))))
