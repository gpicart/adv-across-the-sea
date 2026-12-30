-- The player's house on Route 40 (src/Route40House.lua), inside: as Celadon
-- City's (src/PlaceCeladonHome.lua), with the PC at the left, the bed at the
-- right and the sea in its windows.
local folder = (...):gsub("[^.]+$", "")
local HomeClerks = require(folder .. "HomeClerks")
local HomeTalk = require(folder .. "HomeTalk")

local ID = "JO_ROUTE_40_HOME"
local NOTE = "There's a note by the door.\\p“Welcome aboard! I left you a few\nthings in the PC. DECORATE puts\\p"
  .. "them where you like.\\pThe DEPT. STORE of GOLDENROD has\nmore, on 4F.”"

return {
  id = ID, name = "ROUTE 40", mapType = 8, song = "MUS_RG_ROUTE24",
  room = { walls = "beachHome", width = 13, height = 10 },
  decor = { -- as src/DecoratedRoom.lua reads it
    "...ww...ww...",
    "..www...ww...",
    "..ffffkffff..",
    "kfffffkffffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffkkkfffff",
    "fffffk.kfffff",
  },
  things = { { "beachDesk", 0, 1 }, { "beachBed", 11, 1 } },
  doors = { { 6, 9, "down", to = "JO_ROUTE_40", at = 1 }, { 6, 1, "opening", to = ID .. "_YARD", at = 1 } },
  people = HomeClerks.people(ID, 4, 5),
  scenes = HomeTalk.note("ROUTE_40_HOME_PRESENT", NOTE, { "{PLAYER} got a table, a cushion\nand a doll!",
    "DECOR_SMALL_DESK", "DECOR_WATER_CUSHION", "DECOR_MARILL_DOLL" }),
  signs = HomeTalk.bed(11, 2),
}
