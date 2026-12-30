-- What the insides of Johto's houses are made of: walls, floors and furniture
-- of Kanto's houses, by the numbers of their blocks in the player's own
-- import (src/HostSheet.lua).
--
--   walls   by style: the three rows of the wall, the floor, and the floor in
--           the shade of the left side; or `draw`, which gives the picture of
--           a whole room (src/OldRoomWalls.lua), which may be one cell higher
--   plans   those of an inside of several rooms, by style (src/PlanWalls.lua)
--   pieces  by name: `rows` of blocks, of which only what stands on the floor
--           is taken; `solid`, a row of letters for each, "#" where nobody
--           walks, "c" where one talks to who is behind it and "p" a PC, which
--           opens from below.  Besides:
--             whole  the floor is taken too
--             cut    { left, top, width, height } in pixels: only that part,
--                    with everything that is on it, as a rug; `lift` is how
--                    much higher it is put, and `shade` the lines of floor it
--                    darkens below
--             bare   blocks of a floor it was drawn on, which is taken away,
--                    and `rim` one more colour that goes with it
--             dyes   some of its colours, each with the one it has instead
--             worn   it takes the tint of its room
--             draw   gives its picture, in place of `rows`: its last cell and
--                    those where nobody walks are under the people, so that
--                    the head of who stands before it is seen, and the rest
--                    over them, unless it is `flat`; `high` is how many cells
--                    it has downwards
--             opens  it has the leaves of a door (Pixels:door), which opens
--                    if the room has a `door` there (src/OwnDoors.lua)
--             frames it sways: how many pictures `draw(frame)` gives, from 0.
--                    Only what is over the people moves, and nothing else is
--                    drawn on top of it
--
-- Most blocks are the same in all of Kanto's houses; `pair` is the set of
-- tiles of those that are not.
local folder = (...):gsub("[^.]+$", "")
local BurnedFloor = require(folder .. "BurnedFloor")
local BurnedRuins = require(folder .. "BurnedRuins")
local CasinoPieces = require(folder .. "CasinoPieces")
local DragonHall = require(folder .. "DragonHall")
local CraterFloor = require(folder .. "CraterFloor")
local DojoFloor = require(folder .. "DojoFloor")
local FoundryFloor = require(folder .. "FoundryFloor")
local DragonFloor = require(folder .. "DragonFloor")
local FarmPieces = require(folder .. "FarmPieces")
local FlowerStand = require(folder .. "FlowerStand")
local FrostPieces = require(folder .. "FrostPieces")
local TreeFloor = require(folder .. "TreeFloor")
local GhostFloor = require(folder .. "GhostFloor")
local GreenhouseFloor = require(folder .. "GreenhouseFloor")
local GymPieces = require(folder .. "GymPieces")
local GuestThings = require(folder .. "GuestThings")
local HideoutDoor = require(folder .. "HideoutDoor")
local HideoutPieces = require(folder .. "HideoutPieces")
local BeachRoom = require(folder .. "BeachRoom")
local HomePieces = require(folder .. "HomePieces")
local HomeRoom = require(folder .. "HomeRoom")
local IceFloor = require(folder .. "IceFloor")
local KimonoThings = require(folder .. "KimonoThings")
local KurtsWorkshop = require(folder .. "KurtsWorkshop")
local GreatLamp = require(folder .. "GreatLamp")
local LighthouseDecor = require(folder .. "LighthouseDecor")
local LighthouseHoles = require(folder .. "LighthouseHoles")
local LighthouseWalls = require(folder .. "LighthouseWalls")
local LighthouseWindows = require(folder .. "LighthouseWindows")
local LeagueRooms = require(folder .. "LeagueRooms")
local OldFloorThings = require(folder .. "OldFloorThings")
local OldHearth = require(folder .. "OldHearth")
local OldHomeThings = require(folder .. "OldHomeThings")
local OldPharmacy = require(folder .. "OldPharmacy")
local OldRoomWalls = require(folder .. "OldRoomWalls")
local OldShelves = require(folder .. "OldShelves")
local OldStairs = require(folder .. "OldStairs")
local OldTables = require(folder .. "OldTables")
local OldWallThings = require(folder .. "OldWallThings")
local StudioDecor = require(folder .. "StudioDecor")
local StudioDesks = require(folder .. "StudioDesks")
local StudioGear = require(folder .. "StudioGear")
local StudioPlates = require(folder .. "StudioPlates")
local StudioWalls = require(folder .. "StudioWalls")
local PottedPlants = require(folder .. "PottedPlants")
local StationThings = require(folder .. "StationThings")
local StationHall = require(folder .. "StationHall")
local PortDoor = require(folder .. "PortDoor")
local PersianStatue = require(folder .. "PersianStatue")
local RocketMachine = require(folder .. "RocketMachine")
local RuinPieces = require(folder .. "RuinPieces")
local SagesHall = require(folder .. "SagesHall")
local SagesThings = require(folder .. "SagesThings")
local StoreCrates = require(folder .. "StoreCrates")
local SkyGym = require(folder .. "SkyGym")
local SouvenirShop = require(folder .. "SouvenirShop")
local SproutPillar = require(folder .. "SproutPillar")
local TheatreHall = require(folder .. "TheatreHall")
local TheatreStage = require(folder .. "TheatreStage")
local TinPieces = require(folder .. "TinPieces")
local TinRoof = require(folder .. "TinRoof")
local TowerFloor = require(folder .. "TowerFloor")
local TowerRails = require(folder .. "TowerRails")
local TowerStairs = require(folder .. "TowerStairs")
local SideStairs = require(folder .. "SideStairs")
local CraterLadders = require(folder .. "CraterLadders")
local UndergroundPieces = require(folder .. "UndergroundPieces")
local UndergroundShops = require(folder .. "UndergroundShops")
local UndergroundStairs = require(folder .. "UndergroundStairs")
local UndergroundThings = require(folder .. "UndergroundThings")
local UndergroundWalls = require(folder .. "UndergroundWalls")

local Furniture = { PAIR = "player_house" }
local DOJO, STORE = "pewter_gym", "building__department_store"

Furniture.walls = {
  home = { rows = { 0x020, 0x028, 0x009 }, floor = 0x001, shade = 0x009 },
  bright = { rows = { 0x09B, 0x0A3, 0x0B1 }, floor = 0x0A9, shade = 0x0B1 },
  wooden = { rows = { 0x108, 0x110, 0x111 }, floor = 0x109, shade = 0x111 },
  laboratory = { rows = { 0x069, 0x071, 0x079 }, floor = 0x081, shade = 0x082 },
  dojo = { pair = DOJO, rows = { 0x2C1, 0x2C9, 0x2DB }, floor = 0x2C0, shade = 0x2C8 },
  pink = { pair = STORE, rows = { 0x283, 0x28B, 0x282 }, floor = 0x281, shade = 0x281 },
  casino = CasinoPieces.wall,
  ruins = { pair = RuinPieces.PAIR, rows = { 0x284, 0x287, 0x2DC }, floor = 0x288, shade = 0x290 },
  ownHouse = { draw = HomeRoom.draw },
  beachHome = { draw = BeachRoom.draw },
}

OldRoomWalls.add(Furniture.walls)
Furniture.walls.station = { draw = StationHall.draw }
Furniture.walls.burned = { draw = BurnedFloor.draw }
Furniture.walls.sages = { draw = SagesHall.draw }
Furniture.walls.theatre = { draw = TheatreHall.draw }

Furniture.plans = {
  hideout = { pair = "building__silph_co", floor = 0x281, shade = 0x282, last = 0x29A, lastShade = 0x299,
    high = 0x289, low = 0x291,
    left = { top = 0x288, side = 0x290, last = 0x298, high = 0x2DE, low = 0x2E6, foot = 0x2B4 },
    right = { top = 0x28C, side = 0x294, last = 0x29C, high = 0x2DF, low = 0x2E7, foot = 0x2B3 } },
  studio = { draw = StudioWalls.draw },
  underground = { draw = UndergroundWalls.draw, over = UndergroundWalls.over },
  lighthouse = { draw = LighthouseWalls.draw },
}

-- Mats of straw, as many as are asked for.
local function tatami(wide, high)
  local rows = {}
  for y = 1, high do
    local first = y == 1 and 0x2C2 or y == high and 0x2D2 or 0x2CA
    rows[y] = {}
    for x = 1, wide do rows[y][x] = first + (x == 1 and 0 or x == wide and 2 or 1) end
  end
  return rows
end

local NOBODY = { "##", "##", "##" }

local function ownBed(style)
  return { draw = function() return HomePieces.bed(style) end, high = 2, flat = true, solid = { "..", "##" } }
end

local function ownDesk(style)
  return { draw = function() return HomePieces.desk(style) end, high = 2, flat = true, solid = { "..", "p#" },
    lamp = HomePieces.LAMP }
end

Furniture.pieces = {
  -- Against a wall.
  sink = { rows = { { 0x020, 0x020 }, { 0x031, 0x032 }, { 0x039, 0x03A } } },
  graySink = { rows = { { 0x0D8, 0x0D9 }, { 0x0E0, 0x0E1 }, { 0x0E8, 0x0E9 } } },
  woodenSink = { rows = { { 0x138, 0x139 }, { 0x140, 0x141 }, { 0x148, 0x149 } } },
  fridge = { rows = { { 0x0AF }, { 0x0B7 }, { 0x0BF } } },
  redFridge = { rows = { { 0x10F }, { 0x117 }, { 0x11F } } },
  cupboard = { rows = { { 0x02E, 0x02F }, { 0x036, 0x037 }, { 0x03E, 0x03F } } },
  woodenCupboard = { rows = { { 0x10C, 0x10D }, { 0x114, 0x115 }, { 0x11C, 0x11D } } },
  stove = { pair = "oak_lab", rows = { { 0x108 }, { 0x326 }, { 0x32E } } },
  television = { rows = { { 0x02D }, { 0x035 }, { 0x03D } } },
  brightTelevision = { rows = { { 0x0AA }, { 0x035 }, { 0x0BA } } },
  shelf = { rows = { { 0x10E }, { 0x116 }, { 0x11E } } },
  bookcase = { rows = { { 0x02B, 0x02C }, { 0x033, 0x034 }, { 0x03B, 0x03C } } },
  woodenBookcase = { rows = { { 0x13D, 0x13E }, { 0x145, 0x146 }, { 0x14D, 0x14E } } },
  drawers = { rows = { { 0x020 }, { 0x030 }, { 0x038 } } },
  desk = { rows = { { 0x287, 0x020 }, { 0x28F, 0x086 }, { 0x297, 0x05A } } },
  books = { rows = { { 0x06B, 0x06C }, { 0x073, 0x074 }, { 0x07B, 0x07C } } },
  machines = { pair = "oak_lab", rows = { { 0x2F9, 0x2FA }, { 0x301, 0x302 }, { 0x309, 0x30A } } },
  computer = { rows = { { 0x06D, 0x06E }, { 0x075, 0x076 }, { 0x07D, 0x07E } } },
  healer = { pair = "oak_lab", rows = { { 0x2B8, 0x2B9 }, { 0x2C0, 0x2C1 }, { 0x2DC, 0x2DD } }, solid = NOBODY },
  -- Those of a house of the player's; `p` is where the PC is.
  homeBed = ownBed("city"), homeDesk = ownDesk("city"),
  beachBed = ownBed("beach"), beachDesk = ownDesk("beach"),
  -- On the wall.
  window = { rows = { { 0x021, 0x022 }, { 0x029, 0x02A } } },
  woodenWindow = { rows = { { 0x118, 0x160 }, { 0x120, 0x168 } } },
  smallWindow = { rows = { { 0x161 }, { 0x169 } } },
  labWindow = { rows = { { 0x098 }, { 0x0A0 } } },
  map = { rows = { { 0x170, 0x171 }, { 0x178, 0x179 } } },
  painting = { rows = { { 0x119 }, { 0x121 } } },
  notes = { rows = { { 0x096 }, { 0x0A6 } } },
  calendar = { pair = "oak_lab", rows = { { 0x28D }, { 0x295 } } },
  -- A dojo's: scrolls, banners down to the floor, a fan and flowers.
  scroll = { pair = DOJO, whole = true, rows = { { 0x2C7 }, { 0x2CF } } },
  fan = { pair = DOJO, whole = true, rows = { { 0x2C6 }, { 0x2CE } } },
  flowers = { pair = DOJO, whole = true, solid = { ".", "#" }, rows = { { 0x2E3 }, { 0x2E4 } } },
  banner = { pair = DOJO, whole = true, solid = { "..", "..", "#.", "#.", "#.", "#." }, rows = {
    { 0x2C5, 0x2C1 }, { 0x2CD, 0x2C9 }, { 0x2CD, 0x2DB }, { 0x2CD, 0x2D0 }, { 0x2D5, 0x2D0 }, { 0x2DD, 0x2D0 } } },
  -- A shop's: glass cases, and Whitney's cushions.
  glassCase = { pair = STORE, solid = { "...", "###" }, rows = { { 0x2F8, 0x2F9, 0x2FA }, { 0x300, 0x301, 0x302 } } },
  flowerStand = { draw = FlowerStand.left, high = 3, solid = { "...", "###", "###" } },
  flowerStandRight = { draw = FlowerStand.right, high = 3, solid = { "...", "###", "###" } },
  redBucket = { draw = FlowerStand.red, high = 2, solid = { ".", "#" } },
  yellowBucket = { draw = FlowerStand.yellow, high = 2, solid = { ".", "#" } },
  blueBucket = { draw = FlowerStand.blue, high = 2, solid = { ".", "#" } },
  dragonAltar = { draw = DragonHall.altar, high = 2, solid = DragonHall.ALTAR_SOLID },
  dragonShrine = { draw = DragonHall.inside, high = 10, flat = true, solid = DragonHall.SOLID },
  -- On the floor.
  statue = { pair = DOJO, whole = true, solid = { "..", "#.", ".." },
    rows = { { 0x2D6, 0x2C0 }, { 0x2DE, 0x2D0 }, { 0x2D1, 0x2D8 } } },
  lowStatue = { pair = DOJO, worn = true, solid = { ".", "#" }, rows = { { 0x2D6 }, { 0x2DE } },
    bare = { 0x2C0, 0x2C8, 0x2D0 } },
  mats = { pair = DOJO, whole = true, rows = tatami(5, 5) },
  wideMats = { pair = DOJO, whole = true, rows = tatami(7, 4) },
  longMats = { pair = DOJO, whole = true, rows = tatami(3, 7) },
  dojoMat = { pair = DOJO, whole = true, worn = true, rows = { { 0x2E0, 0x2E1, 0x2E2 }, { 0x01A, 0x01B, 0x01C } } },
  nightMat = { pair = DOJO, whole = true, rows = { { 0x2E0, 0x2E1, 0x2E2 }, { 0x01A, 0x01B, 0x01C } } },
  pillar = { draw = SproutPillar.pillar, high = 11, frames = SproutPillar.FRAMES,
    solid = { "", "", "", "", "", "", "", "", ".##.", ".##.", ".##." } },
  pillarHole = { draw = SproutPillar.hole, high = 3, flat = true },
  stepsUp = { draw = SproutPillar.stepsUp, high = 2, flat = true },
  pillarTop = { draw = SproutPillar.top, high = 5, frames = SproutPillar.FRAMES,
    solid = { "", "", ".##.", ".##.", ".##." } },
  diningTable = { cut = { 3, 3, 90, 58 }, solid = { "......", "..##..", "..##..", "......" }, rows = {
    { 0x0C3, 0x0C4, 0x0C4, 0x0C4, 0x0C4, 0x0C5 }, { 0x0CB, 0x0C6, 0x0C8, 0x0C9, 0x0C7, 0x0CD },
    { 0x0CB, 0x0C6, 0x0D0, 0x0D1, 0x0C7, 0x0CD }, { 0x0D3, 0x0D4, 0x0D4, 0x0D4, 0x0D4, 0x0D5 },
  } },
  greenTable = { cut = { 3, 3, 90, 58 }, solid = { "......", "..##..", "..##..", "......" }, rows = {
    { 0x043, 0x044, 0x044, 0x044, 0x044, 0x046 }, { 0x053, 0x04B, 0x04C, 0x04D, 0x04E, 0x056 },
    { 0x053, 0x04B, 0x054, 0x055, 0x04E, 0x056 }, { 0x05B, 0x05C, 0x05C, 0x05C, 0x05C, 0x05E },
  } },
  woodenTable = { solid = { ".##.", ".##." },
    rows = { { 0x16F, 0x165, 0x166, 0x167 }, { 0x16F, 0x16D, 0x16E, 0x167 } } },
  -- A television and a game console on their rug; `aerial` goes above it.
  gameRug = { cut = { 3, 3, 74, 58 }, solid = { "..#..", "..#..", ".....", "....." }, rows = {
    { 0x043, 0x044, 0x035, 0x044, 0x046 }, { 0x053, 0x045, 0x28E, 0x045, 0x056 },
    { 0x053, 0x045, 0x296, 0x045, 0x056 }, { 0x05B, 0x05C, 0x05C, 0x05C, 0x05E },
  } },
  aerial = { rows = { { 0x286 } } },
  bed = { solid = { "...", ".#.", ".#." },
    rows = { { 0x283, 0x284, 0x285 }, { 0x28B, 0x28C, 0x28D }, { 0x293, 0x294, 0x295 } } },
  workbench = { pair = "oak_lab", solid = { "...", "###" },
    rows = { { 0x305, 0x306, 0x307 }, { 0x30D, 0x30E, 0x30F } } },
  stool = { pair = "oak_lab", rows = { { 0x310 } } },
  showTable = { pair = "oak_lab", solid = { "###", "..." },
    rows = { { 0x2A8, 0x2A9, 0x2AA }, { 0x2B0, 0x2B1, 0x2B2 } } },
  -- Bookcases in the middle of a room, up to one of its sides.
  leftBooks = { pair = "oak_lab", cut = { 0, 9, 80, 31 }, lift = 8, shade = 5, solid = { "#####", "#####", "....." },
    rows = { { 0x2BA, 0x28B, 0x28C, 0x28B, 0x28C }, { 0x073, 0x073, 0x074, 0x073, 0x074 },
      { 0x287, 0x283, 0x284, 0x283, 0x284 } } },
  rightBooks = { pair = "oak_lab", cut = { 0, 9, 80, 31 }, lift = 8, shade = 5, solid = { "#####", "#####", "....." },
    rows = { { 0x28B, 0x28C, 0x28B, 0x28C, 0x28C }, { 0x073, 0x074, 0x073, 0x074, 0x074 },
      { 0x283, 0x284, 0x283, 0x284, 0x284 } } },
  plant = { rows = { { 0x0F5 }, { 0x0FD } }, solid = { ".", "#" }, bare = { 0x0A9, 0x0B1 } },
  -- Ways out: the mat in front of a door, one at the side, and stairs.
  mat = { pair = "oak_lab", rows = { { 0x290, 0x291, 0x292 }, { 0x298, 0x299, 0x29A } } },
  sideMat = { rows = { { 0x007 }, { 0x00F } } },
  stairsUp = { whole = true, solid = { "###", ".##", "..." },
    rows = { { 0x028, 0x016, 0x017 }, { 0x01D, 0x01E, 0x01F }, { 0x025, 0x026, 0x027 } } },
  stairsDown = { whole = true, solid = { "###", "##.", "##." },
    rows = { { 0x015, 0x028, 0x028 }, { 0x005, 0x006, 0x007 }, { 0x00D, 0x00E, 0x00F } } },
}
for _, more in ipairs({ FarmPieces, HideoutPieces, HideoutDoor, TowerFloor, LighthouseDecor, LighthouseHoles,
  LighthouseWindows,
  GreatLamp,
  IceFloor, RocketMachine, PersianStatue, GymPieces,
  TowerRails, TowerStairs, SideStairs, CraterLadders, DragonFloor, CasinoPieces,
  UndergroundPieces, UndergroundShops, UndergroundStairs, UndergroundThings, StoreCrates,
  LeagueRooms, TinPieces, TinRoof, RuinPieces, SkyGym, GhostFloor,
  CraterFloor, FrostPieces, TreeFloor, DojoFloor, FoundryFloor, GreenhouseFloor,
  KurtsWorkshop, OldShelves, OldWallThings, OldHearth, OldTables, OldPharmacy, SouvenirShop, OldFloorThings,
  OldHomeThings, OldStairs, KimonoThings, GuestThings, StudioPlates, StudioDesks, StudioGear, StudioDecor,
  PottedPlants, StationHall, StationThings, SagesThings, TheatreStage,
  BurnedFloor, BurnedRuins, PortDoor }) do more.add(Furniture.pieces) end

return Furniture
