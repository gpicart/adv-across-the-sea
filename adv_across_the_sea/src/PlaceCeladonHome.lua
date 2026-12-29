-- The player's house in Celadon City (src/CeladonHouse.lua), inside: a room
-- with a bed, a PC and a back door.  The middle is free for the decorations
-- and for the clerks who are hired (src/HomeClerks.lua).
local HomeClerks = require((...):gsub("[^.]+$", "") .. "HomeClerks")

local ID = "FR_CELADON_HOME"
local REST = {
  { "ask", "It's your bed.\nDo you want to rest?", yes = {
    { "rest" }, { "say", "{PLAYER} and the POKéMON are full of\nenergy!" },
  } },
}

-- What who sold it left for the first visit.
local PRESENT = {
  { "say", "There's a note by the door.\\p“Enjoy the house! An empty one is\nsad, so I left you a few things\\p"
    .. "in the PC. DECORATE puts them where\nyou like.\\p"
    .. "There's more on 4F of the DEPT.\nSTORE.”" },
  { "decor", "DECOR_RAGGED_DESK", "DECOR_PIKA_CUSHION", "DECOR_PIKACHU_DOLL" },
  { "got", "{PLAYER} got a table, a cushion\nand a doll!" },
  { "var", "CELADON_HOME_PRESENT", 1 },
}

return {
  id = ID, name = "CELADON CITY", mapType = 8, song = "MUS_RG_CELADON",
  room = { walls = "ownHouse", width = 13, height = 10 },
  decor = { -- as src/DecoratedRoom.lua reads it
    "...ww...ww...",
    "..www.....www",
    "..ffffkf..fff",
    "..ffffkfkffff",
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
  scenes = { { var = "CELADON_HOME_PRESENT", is = 0, steps = PRESENT } },
  signs = {
    { 0, 2, REST }, { 1, 2, REST }, { 0, 3, REST }, { 1, 3, REST },
  },
}
