-- The player's house in Celadon City (src/CeladonHouse.lua), inside: a room
-- with a bed, a PC and a back door.  The middle is free for the decorations.
local REST = {
  { "ask", "It's your bed.\nDo you want to rest?", yes = {
    { "rest" }, { "say", "{PLAYER} and the POKéMON are full of\nenergy!" },
  } },
}

return {
  id = "FR_CELADON_HOME", name = "CELADON CITY", mapType = 8, song = "MUS_RG_CELADON",
  room = { walls = "ownHouse", width = 13, height = 10 },
  things = { { "homeBed", 0, 1 }, { "homeDesk", 8, 1 } },
  doors = { { 6, 9, "down", to = "FR_CELADON_CITY" } }, -- `at`: src/CeladonHouse.lua
  signs = {
    { 0, 2, REST }, { 1, 2, REST }, { 0, 3, REST }, { 1, 3, REST },
    { 6, 1, "The back door won't open. The yard\nbehind it is a jungle of weeds!" },
  },
}
