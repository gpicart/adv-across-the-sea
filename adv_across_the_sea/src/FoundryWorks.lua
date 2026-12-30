-- The gears of Olivine City's GYM, turning.  The room's picture
-- (src/FoundryFloor.lua) has them still; here they are drawn on it, a picture
-- for each part of a tooth, only where nothing of the room covers them and
-- as dark as the shadows that fall there.
local folder = (...):gsub("[^.]+$", "")
local FoundryFloor = require(folder .. "FoundryFloor")
local GymGears = require(folder .. "GymGears")
local GymRoom = require(folder .. "GymRoom")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local FoundryWorks = {}

local PARTS = 8 -- pictures from one tooth to the next
local SPEED = 9 -- pictures a second

local MARK = { 255, 0, 255 } -- no other thing of the room has it
local OPEN = Picture.color(MARK)
local DARKER = GymRoom.darker(OPEN, GymRoom.DEEP_SHADE)

local function mark(c, gear)
  local reach = GymGears.reach(gear)
  c:box(MARK, gear.x - reach, gear.y - reach, reach * 2 + 1, reach * 2 + 1)
end

-- The room as it is without gears, and with marks where they are seen.
function FoundryWorks.layers()
  local ground = FoundryFloor.pixels(function() end)
  return { ground = ground, marks = FoundryFloor.pixels(mark) }
end

local function rgbOf(color) return { Picture.rgb(color) } end

-- What is behind the gears.
local function groundPicture(layers)
  local wide, high = FoundryFloor.FLOOR.wide, FoundryFloor.FLOOR.high
  return Pixels.image(wide, high, function(c)
    local tones = {}
    for spot = 0, wide * high - 1 do
      local color = layers.ground[spot]
      if color and (layers.marks[spot] == OPEN or layers.marks[spot] == DARKER) then
        tones[color] = tones[color] or rgbOf(color)
        c:dot(tones[color], spot % wide, math.floor(spot / wide))
      end
    end
  end)
end

-- A gear turned by so many parts of a tooth.
local function gearPicture(layers, gear, part)
  local reach, wide, tones = GymGears.reach(gear), FoundryFloor.FLOOR.wide, {}
  local left, top = gear.x - reach, gear.y - reach
  return Pixels.image(reach * 2 + 1, reach * 2 + 1, function(c)
    GymGears.draw({ dot = function(_, rgb, x, y)
      local seen = layers.marks[y * wide + x]
      if not rgb or x < 0 or x >= wide or seen ~= OPEN and seen ~= DARKER then return end
      local color = Picture.color(rgb)
      if seen == DARKER then color = GymRoom.darker(color, GymRoom.DEEP_SHADE) end
      tones[color] = tones[color] or rgbOf(color)
      c:dot(tones[color], x - left, y - top)
    end }, gear, part / PARTS)
  end)
end

-- Each picture is made the first time it is seen.
local function pictureOf(art, gear, step)
  local kept = art[gear]
  local part = step % (GymGears.period(gear) * PARTS)
  kept[part] = kept[part] or gearPicture(art.layers, gear, part)
  return kept[part]
end

local function load()
  local art = { layers = FoundryWorks.layers() }
  art.ground = groundPicture(art.layers)
  for _, gear in ipairs(FoundryFloor.GEARS) do art[gear] = {} end
  return art
end

local function draw(art, camX, camY)
  local g, step = love.graphics, math.floor(love.timer.getTime() * SPEED)
  local wide, high = g.getDimensions()
  g.setColor(1, 1, 1, 1)
  g.draw(art.ground, -camX, -camY)
  for _, gear in ipairs(FoundryFloor.GEARS) do
    local reach = GymGears.reach(gear)
    local x, y = gear.x - reach - camX, gear.y - reach - camY
    if x < wide and y < high and x + reach * 2 >= 0 and y + reach * 2 >= 0 then
      g.draw(pictureOf(art, gear, step), x, y)
    end
  end
end

-- `engine`: FieldSheets, whose things are drawn on the ground and under the
-- people, and Map.
function FoundryWorks.install(engine, map)
  local behind, art = engine.FieldSheets.drawBehind, nil
  function engine.FieldSheets.drawBehind(camX, camY)
    if engine.Map.current == map then
      art = art or load()
      draw(art, camX or 0, camY or 0)
    end
    return behind(camX, camY)
  end
end

return FoundryWorks
