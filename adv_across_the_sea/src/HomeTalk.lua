-- What is said in the houses of the player's: their bed, and the note that who
-- sold it leaves for the first visit, with something in the PC.
local HomeTalk = {}

local REST = {
  { "ask", "It's your bed.\nDo you want to rest?", yes = {
    { "rest" }, { "say", "{PLAYER} and the POKéMON are full of\nenergy!" },
  } },
}

-- The signs of a bed of two cells by two, from its upper left one.
function HomeTalk.bed(x, y)
  return { { x, y, REST }, { x + 1, y, REST }, { x, y + 1, REST }, { x + 1, y + 1, REST } }
end

-- `var` keeps that it was read; `gift` = { words, <decorations> }.
function HomeTalk.note(var, words, gift)
  return { { var = var, is = 0, steps = {
    { "say", words }, { "decor", unpack(gift, 2) }, { "got", gift[1] }, { "var", var, 1 },
  } } }
end

return HomeTalk
