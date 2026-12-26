-- Who or what is being named, in the window beside the name: the POKéMON's
-- icon, the player or the rival walking on the spot, or a box's PC.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local NamePictures = {}
NamePictures.__index = NamePictures

local SIZE = 34
local SKY = { "8cc8ee", "a4d4f1", "bce2f5", "daf1f9" }
local LAND, GRASS, BLADE = 25, "88c870", "5ca050"
local FEET = 31 -- the line people stand on
local WALK = { pace = 60 / 8, frames = { 3, 0, 4, 0 } }
local RIVAL = { pace = 6, width = 16, height = 32, tops = { 0, 96, 0, 128 } }
local ICON = 32
local PC = { pace = 30, files = { "data/generated/gba/naming/pc_icon_off.png",
  "data/generated/gba/naming/pc_icon_on.png" } }
local GIRL = { [1] = true, female = true, F = true }
local SEA = { "3458b0", "3c64c0", "4470cc", "4c7cd8" }

function NamePictures.new(engine) return setmetatable({ engine = engine }, NamePictures) end

-- A place outside, small.
local function window()
  local on = PassPainter.new(SIZE, SIZE)
  on:bands(SKY, 0, LAND)
  on:rect(GRASS, 0, LAND, SIZE, SIZE - LAND)
  for x = 1, SIZE - 2, 5 do on:rect(BLADE, x, LAND + x * 3 % 7 + 1, 2, 1) end
  on:rect(BLADE, 0, LAND, SIZE, 1)
  for _, edge in ipairs({ { 0, 0, SIZE, 1 }, { 0, SIZE - 1, SIZE, 1 }, { 0, 0, 1, SIZE }, { SIZE - 1, 0, 1, SIZE } }) do
    on:rect(PadPainter.COLORS.deep, unpack(edge))
  end
  return on:image()
end

-- Behind the cover where there is no map: the sea at night.
function NamePictures.sea()
  local on = PassPainter.new()
  on:bands(SEA, 0, on.height)
  for y = 6, on.height, 10 do
    for x = y * 7 % 24, on.width, 24 do
      on:rect("78a4f0", x, y, 3, 1)
      on:rect("78a4f0", x + 3, y - 1, 6, 1)
      on:rect("78a4f0", x + 9, y, 3, 1)
    end
  end
  return on:image()
end

-- These draw what is named, in the middle of the window at `x`, `y`; false
-- when there is no picture of it.

function NamePictures:drawMon(state, x, y)
  local pokemon, species = self.engine.Pokemon, tonumber(state.species) or 0
  local icon = species > 0 and pokemon.icon(pokemon.picSpecies(species, state.personality))
  if not (icon and icon.image) then return false end
  local left, top = x + (SIZE - (icon.w or ICON)) / 2, y + SIZE - 2 - (icon.h or ICON)
  local quad = icon.quads and icon.quads[0]
  if quad then love.graphics.draw(icon.image, quad, left, top) else love.graphics.draw(icon.image, left, top) end
  return true
end

function NamePictures:drawRival(x, y, age)
  local image = self.engine.NamingChrome.get("rival")
  if not image then return false end
  local top = RIVAL.tops[math.floor(age * RIVAL.pace) % #RIVAL.tops + 1]
  local quad = love.graphics.newQuad(0, top, RIVAL.width, RIVAL.height, image:getDimensions())
  love.graphics.draw(image, quad, x + (SIZE - RIVAL.width) / 2, y + FEET - RIVAL.height)
  return true
end

function NamePictures:drawPlayer(state, x, y, age)
  local sprites = self.engine.OwSprites
  local isGirl = GIRL[state.gender] or false
  local versions = self.engine.Versions
  local id = sprites.avatarGraphicsId("NORMAL", isGirl)
    or (isGirl and versions.OW_PLAYER_FEMALE or versions.OW_PLAYER_MALE)
  local sprite = sprites.get(id)
  if not (sprite and sprite.image) then return false end
  local step = WALK.frames[math.floor(age * WALK.pace) % #WALK.frames + 1]
  local quad = sprite.quads[sprites.pose(sprite, "down", false, false, { frame = step })]
  if not quad then return false end
  love.graphics.draw(sprite.image, quad, x + (SIZE - sprite.width) / 2, y + FEET - sprite.height)
  return true
end

function NamePictures:drawPc(x, y, age)
  local image = self.engine.Kit.image(PC.files[math.floor(age * PC.pace / 8) % 2 + 1])
  if not image then return false end
  love.graphics.draw(image, x + math.floor((SIZE - image:getWidth()) / 2), y + FEET - image:getHeight())
  return true
end

function NamePictures:draw(state, x, y, age)
  self.window = self.window or window()
  love.graphics.draw(self.window, x, y)
  local kind = state.template
  if kind == "BOX" and self:drawPc(x, y, age) then return end
  if (kind == "NICKNAME" or kind == "CAUGHT_MON") and self:drawMon(state, x, y) then return end
  if kind == "RIVAL" and self:drawRival(x, y, age) then return end
  self:drawPlayer(state, x, y, age)
end

return NamePictures
