-- SPROUT TOWER's stairs (src/TowerStairs.lua) in the colours of the other
-- places with floors, so that all of Johto goes up and down alike.
local folder = (...):gsub("[^.]+$", "")
local TowerStairs = require(folder .. "TowerStairs")

local SideStairs = {}

SideStairs.DYES = {
  tin = {
    steps = { { 255, 247, 198 }, { 255, 222, 132 }, { 231, 173, 82 }, { 189, 123, 57 }, { 132, 82, 49 } },
    rail = { { 247, 140, 107 }, { 214, 82, 66 }, { 156, 49, 49 } },
    ball = { { 255, 239, 156 }, { 222, 173, 66 } },
    dark = { { 82, 57, 66 }, { 57, 41, 57 }, { 33, 24, 41 } },
    shadow = { 198, 140, 66 },
  },
  lighthouse = {
    steps = { { 255, 255, 255 }, { 226, 230, 243 }, { 189, 198, 226 }, { 140, 156, 198 }, { 82, 107, 165 } },
    rail = { { 255, 231, 148 }, { 236, 193, 86 }, { 184, 137, 66 } },
    ball = { { 148, 206, 255 }, { 74, 132, 214 } },
    dark = { { 66, 82, 132 }, { 49, 57, 99 }, { 33, 33, 66 } },
    shadow = { 165, 123, 90 },
  },
  studio = {
    steps = { { 255, 251, 239 }, { 239, 231, 214 }, { 206, 206, 214 }, { 156, 165, 189 }, { 107, 115, 156 } },
    rail = { { 255, 231, 148 }, { 236, 193, 86 }, { 184, 137, 66 } },
    ball = { { 255, 165, 173 }, { 222, 82, 107 } },
    dark = { { 74, 82, 123 }, { 57, 57, 99 }, { 33, 33, 66 } },
    shadow = { 148, 156, 181 },
  },
  rocket = {
    steps = { { 255, 247, 255 }, { 222, 206, 247 }, { 189, 165, 222 }, { 148, 123, 189 }, { 99, 82, 140 } },
    rail = { { 247, 247, 255 }, { 198, 206, 222 }, { 132, 140, 165 } },
    ball = { { 255, 156, 140 }, { 206, 57, 66 } },
    dark = { { 74, 66, 107 }, { 49, 41, 82 }, { 24, 24, 49 } },
    shadow = { 107, 107, 57 },
  },
  iron = {
    steps = { { 239, 243, 250 }, { 206, 212, 228 }, { 165, 173, 198 }, { 123, 130, 160 }, { 82, 88, 120 } },
    rail = { { 255, 231, 148 }, { 236, 193, 86 }, { 184, 137, 66 } },
    ball = { { 255, 231, 148 }, { 236, 193, 86 } },
    dark = { { 66, 70, 99 }, { 46, 49, 74 }, { 26, 28, 46 } },
    shadow = { 115, 120, 144 },
  }, -- under Goldenrod City, behind the iron door
}

-- What a door does (src/Doorways.lua), by where its stairs go.
local DOORS = { UpRight = "stairsUp", UpLeft = "stairsLeft", DownRight = "stairsRight", DownLeft = "stairsDown" }

-- The thing and the kind of door of the stairs that are entered from a cell.
-- `way`: "UpRight", "UpLeft", "DownRight" or "DownLeft", and "Post" after an
-- "Up" that ends away from a wall.
function SideStairs.at(dye, way, x, y)
  local left = way:find("Left") and 1 or 0
  local above = way:find("^Up") and 1 or 0
  return { dye .. way, x - left, y - above }, DOORS[(way:gsub("Post$", ""))]
end

-- `pieces`: those of src/Furniture.lua.
function SideStairs.add(pieces)
  for name, dye in pairs(SideStairs.DYES) do TowerStairs.dyed(pieces, name, dye) end
  return pieces
end

return SideStairs
