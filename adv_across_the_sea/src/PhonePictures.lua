-- The picture in the window of a contact's card (src/PhoneScreen.lua):
--
--   { front = 53 }        a trainer's, by its number
--   { file = "birch" }    one of `files`, which are functions that read it
--   { home = "<map>", person = 1, facing = "left" }
--                         somebody of a map, in the place they are
--                         (src/PhoneScene.lua)
local folder = (...):gsub("[^.]+$", "")
local PhonePainter = require(folder .. "PhonePainter")
local PhoneScene = require(folder .. "PhoneScene")

local PhonePictures = {}
PhonePictures.__index = PhonePictures

local FRONT = "data/generated/gba/trainers/front/%d.rgba"
local SIZE = 64

-- `files` by name; `maps()`: the game's.
function PhonePictures.new(engine, files, maps)
  return setmetatable({ engine = engine, files = files, maps = maps, read = {},
    scene = PhoneScene.new(engine, maps) }, PhonePictures)
end

function PhonePictures:file(name)
  if self.read[name] == nil then
    local image = love.graphics.newImage(self.files[name]())
    image:setFilter("nearest", "nearest")
    self.read[name] = image
  end
  return self.read[name]
end

function PhonePictures:home(picture)
  local map = self.maps()[picture.home]
  local person = map and map.objects[picture.person]
  if not person then return end
  local window = PhonePainter.WINDOW
  local place = { map = picture.home, x = person.x, y = person.y, facing = picture.facing }
  return self.scene:paint(place, person.graphicsId, window.width, window.height)
end

function PhonePictures:make(picture)
  if picture.home then return { image = self:home(picture), whole = true } end
  if picture.file then return { image = self:file(picture.file) } end
  return { image = self.engine.Kit.rgbaImage(FRONT:format(picture.front), SIZE, SIZE) }
end

-- { image, whole }; the last one is kept while the cursor stays.
function PhonePictures:get(picture)
  if self.last ~= picture then self.last, self.made = picture, picture and self:make(picture) or {} end
  return self.made
end

return PhonePictures
