-- The player's house in Celadon City (src/CeladonHouse.lua), inside: a room
-- with a bed, a PC and a back door.  The middle is free for the decorations
-- and for the clerks who are hired (src/HomeClerks.lua).
local folder = (...):gsub("[^.]+$", "")
local HomeClerks = require(folder .. "HomeClerks")
local HomeTalk = require(folder .. "HomeTalk")

local ID = "FR_CELADON_HOME"
local NOTE = "There's a note by the door.\\p“Enjoy the house! An empty one is\nsad, so I left you a few things\\p"
  .. "in the PC. DECORATE puts them where\nyou like.\\p"
  .. "There's more on 4F of the DEPT.\nSTORE.”"

return {
  id = ID, name = "CELADON CITY", mapType = 8, song = "MUS_RG_CELADON",
  room = { walls = "ownHouse", width = 13, height = 10 },
  decor = { -- as src/DecoratedRoom.lua reads it
    "...ww...ww...",
    "..www.....www",
    "..ffffkf..fff",
    "ffffffkfkffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffffffffff",
    "fffffkkkfffff",
    "fffffk.kfffff",
  },
  things = { { "homeBed", 0, 1 }, { "homeDesk", 8, 1 } },
  -- To the street, whose `at` is in src/CeladonHouse.lua, and to the yard.
  doors = { { 6, 9, "down", to = "FR_CELADON_CITY" }, { 6, 1, "opening", to = ID .. "_YARD", at = 1 } },
  people = HomeClerks.people(ID, 4, 5),
  scenes = HomeTalk.note("CELADON_HOME_PRESENT", NOTE, { "{PLAYER} got a table, a cushion\nand a doll!",
    "DECOR_RAGGED_DESK", "DECOR_PIKA_CUSHION", "DECOR_PIKACHU_DOLL" }),
  signs = HomeTalk.bed(0, 2),
}
