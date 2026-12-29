-- The house for sale on Route 40 (src/PlaceRoute40.lua), on the line of its
-- fence and with the sea before it: src/HarbourHomes.lua draws it.
local HouseSale = require((...):gsub("[^.]+$", "") .. "HouseSale")

local Route40House = { MAP = "JO_ROUTE_40", INSIDE = "JO_ROUTE_40_HOME", YARD = "JO_ROUTE_40_HOME_YARD",
  DOOR = { x = 19, y = 3 }, PRICE = 10000, SOLD = "ROUTE_40_HOUSE" }

local OWNER = HouseSale.SELLER

Route40House.seller = {
  who = "OBJ_EVENT_GFX_SAILOR", x = 20, y = 4,
  words = {
    offer = "Hear the waves? You'd wake up to\nthem here. My house is for sale!\\p"
      .. "¥10,000, with its bed and its PC.\nDo you want to buy it?",
    later = "Listen to the sea a while longer.\nIt always convinces somebody!",
    poor = "It's ¥10,000, and you don't have\nthat much. The sea can wait!",
    thanks = "Aye, it's a deal!\nHere's the key.",
    farewell = "It's too quiet for me on land.\nI want a floor that rocks!\\p"
      .. "There's a ship in OLIVINE with a\nbunk for me. Take care of it!",
  },
  -- To Olivine City, round the player if they are in the way.
  leaves = {
    { "ifFacing", "left",
      yes = { { "walk", OWNER, "down", "right", "right", "right", "right", "right", "right", "right", "right" } },
      no = { { "walk", OWNER, "right", "right", "right", "right", "right", "right", "right", "right" } } },
    { "leave", OWNER },
  },
}

Route40House.visit = HouseSale.visit(Route40House)

return Route40House
