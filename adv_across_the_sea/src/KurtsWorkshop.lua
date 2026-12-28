-- KURT's house in Azalea Town, a workshop where BALLS are made by hand: what
-- does not move in it.  The fire, the garden behind the window and the light
-- are src/KurtsGlow.lua's.
--
--   #  something stands there    .  one walks
local folder = (...):gsub("[^.]+$", "")
local HoleFloor = require(folder .. "HoleFloor")
local KurtsBench = require(folder .. "KurtsBench")
local KurtsCrafts = require(folder .. "KurtsCrafts")
local KurtsHearth = require(folder .. "KurtsHearth")
local KurtsHome = require(folder .. "KurtsHome")
local KurtsRoom = require(folder .. "KurtsRoom")
local KurtsStore = require(folder .. "KurtsStore")
local Tones = require(folder .. "KurtsTones")

local KurtsWorkshop = {}

-- KURT stands before his bench, at 4, 3, and goes out by the columns 3 and 4.
KurtsWorkshop.FLOOR = HoleFloor.new({
  "###############",
  "###############",
  "###############",
  "...............",
  "##..........###",
  "#.....###...###",
  "###...###......",
  "###...........#",
  "...............",
}, ".", "all")

local SHADOWS = { { 0, 48, 45, 4 }, { 46, 46, 128, 4 }, { 174, 46, 66, 4 }, { 98, 108, 50, 5 },
  { 17, 79, 20, 5 }, { 1, 78, 17, 5 }, { 1, 92, 18, 4 }, { 14, 108, 38, 4 }, { 1, 124, 51, 4 } }

-- Which APRICORNS (src/Apricorns.lua) are in each.
local BASKETS = { { 7, 0, 75 }, { 6, 0, 91 }, { 4, 16, 91 }, { 5, 32, 91 },
  { 3, 0, 107 }, { 1, 16, 107 }, { 2, 32, 107 } }

local STRINGS = { { { 5, 6, 1 }, 175, 7 }, { { 3, 7, 4 }, 184, 7 } }

local function workshop(c)
  KurtsHearth.fire(c, HoleFloor.RGB)
  KurtsBench.tools(c, 54, 8)
  for _, one in ipairs(STRINGS) do KurtsCrafts.string(c, one[1], one[2], one[3]) end
  KurtsBench.bench(c, 50, 23, 76)
  KurtsStore.shelves(c, 130, 3)
  KurtsHearth.barrel(c, 0, 60)
  KurtsHearth.anvil(c)
  KurtsBench.shavings(c, 92, 114, 9)
  KurtsBench.shavings(c, 62, 58, 5)
  KurtsBench.table(c, 96, 76)
  for _, basket in ipairs(BASKETS) do KurtsStore.basket(c, basket[1], basket[2], basket[3]) end
end

local function home(c)
  KurtsHome.photo(c, 195, 10)
  KurtsStore.chest(c, 175, 33, 32)
  KurtsStore.bookcase(c, 209, 6)
  KurtsHome.cushion(c, Tones.RED, 184, 106)
  KurtsHome.cushion(c, Tones.VIOLET, 184, 78)
  KurtsHome.table(c, 219, 78)
  KurtsHome.pine(c, 224, 112)
end

local function draw(c)
  KurtsRoom.floor(c, KurtsWorkshop.FLOOR.high, SHADOWS)
  KurtsRoom.wall(c, HoleFloor.RGB)
  workshop(c)
  home(c)
end

-- `pieces`: those of src/Furniture.lua.
function KurtsWorkshop.add(pieces)
  pieces.kurtsWorkshop = KurtsWorkshop.FLOOR:piece(draw)
  return pieces
end

return KurtsWorkshop
