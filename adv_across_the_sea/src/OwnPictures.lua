-- The people and trainers this mod draws for a region, as the files the
-- engine reads them from: the sheet of their steps, and their picture in
-- battle.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")

local OwnPictures = {}
OwnPictures.__index = OwnPictures

local FRONT, WIDTH, HEIGHT, FRAMES = 64, 16, 32, 9
local WIDE = 32 -- who is `wide` in src/JohtoCast.lua
local EMPTY = "\0\0\0\0"
local FRONT_VIEW, BACK_VIEW, SIDE_VIEW = 1, 2, 3
-- The order of the engine's frames: which head, which body, and whether the
-- body is this one or its mirror.
local WALK = {
  { FRONT_VIEW, "stand", 1 }, { BACK_VIEW, "stand", 2 }, { SIDE_VIEW, "stand", 3 },
  { FRONT_VIEW, "step", 1 }, { FRONT_VIEW, "step", 1, true }, { BACK_VIEW, "step", 2 },
  { BACK_VIEW, "step", 2, true }, { SIDE_VIEW, "step", 3 }, { SIDE_VIEW, "step", 4 },
}

local function paint(width, height, draw)
  local canvas, out = {}, {}
  draw(Pixels.new(width, height, function(x, y, rgb)
    canvas[y * width + x] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end))
  for at = 0, width * height - 1 do out[at + 1] = canvas[at] or EMPTY end
  return table.concat(out)
end

local function mirrored(rows)
  local out = {}
  for i, row in ipairs(rows) do out[i] = row:reverse() end
  return out
end

-- `drawn`: `cast` and `portraits` are drawings by name (src/JohtoCast.lua,
-- src/JohtoPortraits.lua) and `order` their names: a picture's number is its
-- place in it, after `first`, so new ones go last.  `like()` gives the
-- engine's notes on a common man's sheet, as wide and as tall.
function OwnPictures.new(drawn, first, owExtract, like)
  local order = drawn.order
  local self = setmetatable({ cast = drawn.cast, portraits = drawn.portraits, order = order, numbers = {},
    first = first, owExtract = owExtract, like = like }, OwnPictures)
  for i, name in ipairs(order) do self.numbers[name] = i end
  return self
end

-- The same picture in all of them.
local function still(rows, colors)
  return paint(#rows[1], HEIGHT * FRAMES, function(pixels)
    for frame = 1, FRAMES do pixels:stamp(rows, colors, 0, frame * HEIGHT - #rows) end
  end)
end

-- How wide the sheet of a drawing is.
local function widthOf(who) return who.wide and WIDE or WIDTH end

-- A head and a body, in the middle of the sheet, down to the line `foot`.
local function stand(pixels, colors, width, foot, head, body)
  pixels:stamp(head, colors, math.floor((width - #head[1]) / 2), foot - #body - #head)
  pixels:stamp(body, colors, math.floor((width - #body[1]) / 2), foot - #body)
end

-- Standing, the feet are on the last line but one; walking, on the last.
function OwnPictures:walk(name)
  local who = self.cast[name]
  if who.still then return still(who.still, who.colors or self.cast.COLORS) end
  local width, colors = widthOf(who), who.colors or self.cast.COLORS
  return paint(width, HEIGHT * FRAMES, function(pixels)
    for i, frame in ipairs(WALK) do
      local bodies = who[frame[2]]
      local body = bodies and bodies[frame[3]] or who.stand[frame[1]]
      local foot = i * HEIGHT - (frame[2] == "step" and 0 or 1)
      stand(pixels, colors, width, foot, who.head[frame[1]], frame[4] and mirrored(body) or body)
    end
  end)
end

function OwnPictures:meta(number)
  local sheet, who = assert(self.owExtract.decodeMeta(self.like())), self.cast[self.order[number]]
  sheet.graphicsId, sheet.width, sheet.height, sheet.frameCount =
    self.first + number, who.wide and WIDE or WIDTH, HEIGHT, FRAMES
  return self.owExtract.encodeMeta(sheet)
end

-- Ice and water mirror whoever stands there, but not what lies in them.
function OwnPictures:keepDull(objects)
  local forDraw = objects.forDraw
  function objects.forDraw(...)
    local list = forDraw(...)
    for _, object in ipairs(list) do
      local who = self.cast[self.order[(tonumber(object.graphicsId) or 0) - self.first]]
      if who and who.dull then object.hideReflection = true end
    end
    return list
  end
end

function OwnPictures:front(name)
  local art = self.portraits[name]
  return paint(FRONT, FRONT, function(pixels) pixels:stamp(art.rows, art.colors, art.x, art.y) end)
end

-- Who a path is about, and what is asked of them; nil when it is not here.
function OwnPictures:find(rel)
  local number, extension = rel:match("/ow/(%d+)%.(%a+)$")
  local name = self.order[tonumber(number)]
  if name and self.cast[name] and (extension == "rgba" or extension == "meta") then return name, extension end
  name = self.order[tonumber(rel:match("/trainers/front/(%d+)%.rgba$"))]
  if name and self.portraits[name] then return name, "front" end
end

function OwnPictures:exists(rel) return self:find(rel) ~= nil end

function OwnPictures:read(rel)
  local name, what = self:find(rel)
  if what == "rgba" then return self:walk(name) end
  if what == "meta" then return self:meta(self.numbers[name]) end
  return name and self:front(name)
end

return OwnPictures
