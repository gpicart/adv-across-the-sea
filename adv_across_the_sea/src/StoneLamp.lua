-- The stone lamps by the lake of SPROUT TOWER, for src/LakeThings.lua: a roof
-- with its corners out, the hollow where the light is, a foot and a base.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local StoneLamp = {}

local WIDTH = 16
-- "1" to "5" is the stone, from the light to the shade; "k" its outline, "D"
-- the hollow and "s" its shadow on the ground.
local ROWS = {
  ".......kk.......",
  "......k12k......",
  "......k23k......",
  ".....kkkkkk.....",
  "....k112233k....",
  "...k11222334k...",
  "..k1112223344k..",
  ".k111222233344k.",
  "k11122222333444k",
  "k44444455555555k",
  ".kkkkkkkkkkkkkk.",
  "..k1222222334k..",
  "..k1kkkkkkkk4k..",
  "..k2kDDDDDDk4k..",
  "..k2kDDDDDDk4k..",
  "..k2kDDDDDDk5k..",
  "..k2kDDDDDDk5k..",
  "..k3kkkkkkkk5k..",
  "..kkkkkkkkkkkk..",
  ".k111222233344k.",
  ".k444444555555k.",
  "..kkkkkkkkkkkk..",
  "....k112345k....",
  "....k112345k....",
  "..kkkkkkkkkkkk..",
  ".k111222233344k.",
  ".k444445555555ks",
  ".kkkkkkkkkkkkkks",
  "..ssssssssssssss",
}
local HOLLOW = { x = 5, y = 13, w = 6, h = 4 }
local TONES = { ["1"] = { 231, 231, 239 }, ["2"] = { 206, 206, 222 }, ["3"] = { 173, 173, 198 },
  ["4"] = { 140, 140, 173 }, ["5"] = { 107, 107, 140 }, k = Parts.INK, D = { 49, 57, 90 } }

-- `shadow`: the colour of the ground it stands on, in the shade.
function StoneLamp.new(shadow)
  local colors = { s = shadow }
  for letter, tone in pairs(TONES) do colors[letter] = tone end
  return function()
    return Picture.draw(WIDTH, #ROWS, function(c)
      c:stamp(ROWS, colors, 0, 0)
      c:light("smallDark", HOLLOW.x, HOLLOW.y, HOLLOW.w, HOLLOW.h)
    end)
  end
end

return StoneLamp
