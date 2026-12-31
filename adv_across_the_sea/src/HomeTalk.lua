-- What is said in the houses of the player's: their bed (src/HomeBed.lua),
-- and the note that who sold it leaves for the first visit, with something in
-- the PC.
local HomeBed = require((...):gsub("[^.]+$", "") .. "HomeBed")

local HomeTalk = {}

-- The signs of a bed, two cells wide, from the left one.
function HomeTalk.bed(x, y)
  return { { x, y, HomeBed.STEPS }, { x + 1, y, HomeBed.STEPS } }
end

-- `var` keeps that it was read; `gift` = { words, <decorations> }.
function HomeTalk.note(var, words, gift)
  return { { var = var, is = 0, steps = {
    { "say", words }, { "decor", unpack(gift, 2) }, { "got", gift[1] }, { "var", var, 1 },
  } } }
end

return HomeTalk
