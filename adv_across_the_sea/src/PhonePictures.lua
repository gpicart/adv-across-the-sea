-- The picture in the window of a contact's card (src/PhoneScreen.lua):
--
--   { front = 53 }        a trainer's, by its number
--   { mon = 25 }          a POKéMON's, by its number
--   { file = "birch" }    one of `files`, which are functions that read it
--   { home = "<map>", person = 1, facing = "left" }
--                         somebody of a map, in the place they are
--                         (src/PhoneScene.lua); `sprite`, their picture on
--                         the map, instead of `person`; `width` and `height`,
--                         for another window
--   { spots = { { map, trainer }, ... } }
--                         a road with its trainers on it
local folder = (...):gsub("[^.]+$", "")
local PhonePainter = require(folder .. "PhonePainter")
local PhoneScene = require(folder .. "PhoneScene")

local PhonePictures = {}
PhonePictures.__index = PhonePictures

local WAYS = { up = true, down = true, left = true, right = true }
local FRONT = "data/generated/gba/trainers/front/%d.rgba"
local MON = "data/generated/gba/pokemon/front/%d.rgba"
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

local function whoIs(map, sprite)
  for _, object in ipairs(map.objects) do
    if object.graphicsId == sprite then return object end
  end
end

function PhonePictures:home(picture)
  local map = self.maps()[picture.home]
  local person = map and (map.objects[picture.person] or whoIs(map, picture.sprite))
  if not person then return end
  local people = { { sprite = person.graphicsId, x = person.x, y = person.y, facing = picture.facing } }
  local window = PhonePainter.WINDOW
  return self.scene:paint(picture.home, people, picture.width or window.width, picture.height or window.height)
end

-- Of the maps of a road, the one with the most of its trainers, and who they
-- are there.
local function fullest(spots)
  local byMap, best = {}, nil
  for _, spot in ipairs(spots) do
    local there = byMap[spot.map] or { map = spot.map, trainers = {}, count = 0 }
    byMap[spot.map] = there
    there.trainers[spot.trainer], there.count = true, there.count + 1
    if not best or there.count > best.count then best = there end
  end
  return best
end

function PhonePictures:road(spots)
  local place, people = fullest(spots), {}
  local map = self.maps()[place.map]
  for _, object in ipairs(map and map.objects or {}) do
    local id = self.engine.TrainerSight.getTrainerId({ def = object, scriptKey = object.scriptKey })
    if place.trainers[id or 0] then
      local facing = tostring(object.facing):lower()
      people[#people + 1] = { sprite = object.graphicsId, x = object.x, y = object.y,
        facing = WAYS[facing] and facing or "down" }
    end
  end
  local window = PhonePainter.WINDOW
  return self.scene:paint(place.map, people, window.width, window.height)
end

function PhonePictures:make(picture)
  if picture.home then return { image = self:home(picture), whole = true } end
  if picture.spots then return { image = self:road(picture.spots), whole = true } end
  if picture.file then return { image = self:file(picture.file) } end
  if picture.mon then return { image = self.engine.Kit.rgbaImage(MON:format(picture.mon), SIZE, SIZE) } end
  return { image = self.engine.Kit.rgbaImage(FRONT:format(picture.front), SIZE, SIZE) }
end

-- { image, whole }; the last one is kept while the cursor stays.
function PhonePictures:get(picture)
  if self.last ~= picture then self.last, self.made = picture, picture and self:make(picture) or {} end
  return self.made
end

return PhonePictures
