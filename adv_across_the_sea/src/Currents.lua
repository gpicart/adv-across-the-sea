-- The currents around the WHIRL ISLANDS: foam that runs over a block of the
-- sea, a bit further in each frame.
local Picture = require((...):gsub("[^.]+$", "") .. "Picture")

local Currents = {}

local CELL, SIZE, SPEED = 16, 256, 2
local FOAM = {
  "................", "..WWW...........", ".WcccWW......WW.", "Wc...ccWW..WWccW",
  "c......ccWWcc..c", ".........cc.....",
  "................", "................", "................", "..........WWW...", "WW.......WcccWW.",
  "ccWW..WWWc...ccW",
  "..ccWWccc......c", "....cc..........", "................", "................",
}
local COLORS = { W = Picture.color({ 255, 255, 255 }), c = Picture.color({ 189, 230, 255 }) }

-- `colors`, those of a block of the sea by pixel, with the foam on them.
function Currents.over(colors, frame)
  local out = {}
  for at = 0, SIZE - 1 do
    local x, y = (at % CELL + frame * SPEED) % CELL, math.floor(at / CELL)
    out[at] = COLORS[FOAM[y + 1]:sub(x + 1, x + 1)] or colors[at]
  end
  return out
end

return Currents
