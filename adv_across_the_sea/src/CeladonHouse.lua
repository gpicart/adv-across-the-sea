-- The house for sale in Celadon City, to the right of the POKéMON CENTER: a
-- row house of the city's own blocks where trees and the end of a path were.
-- The city is the player's own FireRed's; this puts a building on it.
local folder = (...):gsub("[^.]+$", "")
local HouseSale = require(folder .. "HouseSale")
local MapLayouts = require(folder .. "MapLayouts")

local CeladonHouse = { MAP = "FR_CELADON_CITY", INSIDE = "FR_CELADON_HOME", YARD = "FR_CELADON_HOME_YARD",
  PRICE = 10000, SOLD = "CELADON_HOUSE" }

local LEFT, TOP = 52, 5 -- its upper left cell, with the two lines before the roof
CeladonHouse.DOOR = { x = 53, y = 11 }
-- A cell to walk, a wall and a door, and how high each is.
local OPEN, SOLID, DOOR = { 0, 3 }, { 7, 0 }, { 0x71, 0 }

-- Its blocks, line by line: the feet of the trees that stay, the grass behind,
-- the edge of the roof, which who walks behind is seen through, the walls, and
-- the ground before the door.
local LINES = {
  { SOLID, 36, 37 },
  { OPEN, 1, 1 },
  { OPEN, 729, 730, 730, 774 },
  { SOLID, 736, 737, 737, 740 },
  { SOLID, 744, 745, 747, 748 },
  { SOLID, 788, 789, 790, 756 },
  { SOLID, 741, 61, 743, 764 },
  { OPEN, [3] = 366 },
}

-- The city's cells with the house: each { mid, coll, elev }.
function CeladonHouse.cells(layout)
  local out = {}
  for i, cell in ipairs(layout.cells) do out[i] = cell end
  for line, row in ipairs(LINES) do
    for column = 0, 3 do
      local x, y, mid = LEFT + column, TOP + line - 1, row[column + 2]
      local what = x == CeladonHouse.DOOR.x and y == CeladonHouse.DOOR.y and DOOR or row[1]
      if mid then out[y * layout.width + x + 1] = { mid = mid, coll = what[1], elev = what[2] } end
    end
  end
  return out
end

-- On the game's `maps`, with the way in.
function CeladonHouse.build(maps)
  local city, inside, door = maps[CeladonHouse.MAP], maps[CeladonHouse.INSIDE], CeladonHouse.DOOR
  MapLayouts.change(city.midLayout, CeladonHouse.cells(city.midLayout), true)
  city.warps[#city.warps + 1] = { x = door.x, y = door.y, destMap = CeladonHouse.INSIDE, destWarp = 1 }
  inside.warps[1].destWarp = #city.warps
end

local OWNER, CENTER = HouseSale.SELLER, { x = 48, y = 11 }

CeladonHouse.seller = {
  who = "OBJ_EVENT_GFX_GENTLEMAN", x = 54, y = 12,
  words = {
    offer = "Nice house, isn't it? It's for sale!\n¥10,000, with its bed and its PC.\\p"
      .. "Do you want to buy it?",
    later = "Take your time. Houses don't run\naway, as far as I know!",
    poor = "It's ¥10,000, and you don't have\nthat much. I'll wait here!",
    thanks = "It's a deal! Here's the key.",
    farewell = "Fill it with things you like.\nA house is happier that way.\\p"
      .. "My POKéMON are at the CENTER.\nThey'll want to hear about this!",
  },
  -- To the POKéMON CENTER, round the player if they are in the way.
  leaves = {
    { "ifFacing", "right",
      yes = { { "walk", OWNER, "down", "left", "left", "left", "left", "left", "left", "up" } },
      no = { { "walk", OWNER, "left", "left", "left", "left", "left", "left" } } },
    { "enter", CENTER.x, CENTER.y, OWNER },
  },
}

CeladonHouse.visit = HouseSale.visit(CeladonHouse)

return CeladonHouse
