-- The people and trainers this mod draws for a region, as the files the
-- engine reads them from: the sheet of their steps, and their picture in
-- battle.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local Strides = require(folder .. "Strides")

local OwnPictures = {}
OwnPictures.__index = OwnPictures

local FRONT, WIDTH, HEIGHT, FRAMES = 64, 16, 32, 9
local WIDE = 32 -- who is `wide` in src/JohtoCast.lua
local EMPTY = "\0\0\0\0"
local FRONT_VIEW, SIDE_VIEW = 1, 3
local TICKS = 5 -- how long each picture of what turns is seen
local APART = 3 -- pictures that one is ahead of another in the row above it
local LANDS = 12 -- ticks until who went somewhere is at rest
local LOWER, UNDER = 8, 255 -- for what lies flat: to the middle of its cell, and behind everybody

local function paint(width, height, draw)
  local canvas, out = {}, {}
  draw(Pixels.new(width, height, function(x, y, rgb)
    canvas[y * width + x] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end))
  for at = 0, width * height - 1 do out[at + 1] = canvas[at] or EMPTY end
  return table.concat(out)
end

-- `drawn`: `cast` and `portraits` are drawings by name (src/JohtoCast.lua,
-- src/JohtoPortraits.lua) and `order` their names: a picture's number is its
-- place in it, after `first`, so new ones go last.  `like()` gives the
-- engine's notes on a common man's sheet, as wide and as tall.
function OwnPictures.new(drawn, first, owExtract, like)
  local order = drawn.order
  local self = setmetatable({ cast = drawn.cast, portraits = drawn.portraits, backs = drawn.backs or {},
    order = order, numbers = {}, first = first, owExtract = owExtract, like = like }, OwnPictures)
  for i, name in ipairs(order) do self.numbers[name] = i end
  return self
end

-- How wide the sheet of a drawing is.
local function widthOf(who) return who.wide and WIDE or WIDTH end

-- The same picture in all of them.
local function still(who, colors)
  local width, rows = widthOf(who), who.still
  return paint(width, HEIGHT * FRAMES, function(pixels)
    local left = math.floor((width - #rows[1]) / 2)
    for frame = 1, FRAMES do pixels:stamp(rows, colors, left, frame * HEIGHT - #rows) end
  end)
end

-- Who is drawn from head to feet, in three views.
local function whole(who, colors)
  local width = widthOf(who)
  return Strides.of(paint(width, HEIGHT * SIDE_VIEW, function(pixels)
    for i = 1, SIDE_VIEW do
      local rows = who.views[i] or who.views[FRONT_VIEW]
      pixels:stamp(rows, who.colors or colors, math.floor((width - #rows[1]) / 2), i * HEIGHT - 1 - #rows)
    end
  end), width)
end

-- A sheet with each colour of `dyes` changed for its other one.
local function dyed(sheet, dyes)
  local to = {}
  for _, pair in ipairs(dyes) do to[string.char(unpack(pair[1]))] = string.char(unpack(pair[2])) end
  return (sheet:gsub("(...)(.)", function(rgb, alpha) return to[rgb] and to[rgb] .. alpha end))
end

-- Who is seen as in one of the player's games, from the sheet there.
local function lent(who, sheet)
  if who.dyes then sheet = dyed(sheet, who.dyes) end
  if who.strides then return Strides.of(sheet, WIDTH) end
  return sheet:sub(1, WIDTH * HEIGHT * FRAMES * #EMPTY)
end

-- The nine frames of a sheet.  Standing, the feet are on the last line but one;
-- walking, on the last.
function OwnPictures:walk(name)
  local who = self.cast[name]
  if who.dressed then return self.dressed(name) end
  if who.lent then return lent(who, self.sheetOf(who)) end
  if who.turns then return paint(widthOf(who), HEIGHT * who.turns, who.draw) end
  if who.still then return still(who, who.colors or self.cast.COLORS) end
  return whole(who, self.cast.COLORS)
end

-- `dressed(name)` gives the steps of those who are drawn over the player's
-- body, and `backOf(number)` the back of one of the player's own game.
function OwnPictures:lend(dressed, backOf) self.dressed, self.backOf = dressed, backOf end

-- `sheetOf(who)` gives the sheet of who is `lent` by one of the player's games.
function OwnPictures:borrow(sheetOf) self.sheetOf = sheetOf end

function OwnPictures:meta(number)
  local sheet, who = assert(self.owExtract.decodeMeta(self.like())), self.cast[self.order[number]]
  sheet.graphicsId, sheet.width, sheet.height, sheet.frameCount =
    self.first + number, widthOf(who), HEIGHT, who.turns or FRAMES
  return self.owExtract.encodeMeta(sheet)
end

-- Which of its pictures is seen of who never stops moving.
local function turnOf(object, who, ticks)
  local at, rests = math.floor(ticks / TICKS), who.rests or who.turns
  if object.moving then object.wentAt = ticks end
  if rests < who.turns and object.wentAt and ticks - object.wentAt < LANDS then
    return rests + at % (who.turns - rests)
  end
  return (at + APART * (object.cellY or 0)) % rests
end

-- What someone on the map does by what they are: ice and water mirror whoever
-- stands there, but not what lies in them.
local function settle(object, who, ticks)
  if who.dull then object.hideReflection = true end
  if who.turns then object.customFrame = turnOf(object, who, ticks) end
  if who.flat then object.raiseY, object.fixedPriority, object.subpriority = LOWER, true, UNDER end
end

-- `animation` is the engine's of the ground, of which each step is counted: its
-- own counts begin again as each map says.
function OwnPictures:keep(objects, animation)
  local forDraw, step, ticks = objects.forDraw, animation.step, 0
  function animation.step(...)
    ticks = ticks + 1
    return step(...)
  end
  function objects.forDraw(...)
    local list = forDraw(...)
    for _, object in ipairs(list) do
      local who = self.cast[self.order[(tonumber(object.graphicsId) or 0) - self.first]]
      if who then settle(object, who, ticks) end
    end
    return list
  end
end

function OwnPictures:front(name)
  local art = self.portraits[name]
  return paint(FRONT, FRONT, function(pixels) pixels:stamp(art.rows, art.colors, art.x, art.y) end)
end

-- The colour of `colors` that is nearest to a pixel's.
local function nearest(colors, r, g, b)
  local best, least
  for _, rgb in ipairs(colors) do
    local far = (rgb[1] - r) ^ 2 + (rgb[2] - g) ^ 2 + (rgb[3] - b) ^ 2
    if not least or far < least then best, least = rgb, far end
  end
  return best
end

-- The hand of the player's own game, where nothing is drawn yet.
local function lendHand(pixels, frame, hand, source, colors)
  for y = hand[2], math.min(FRONT, hand[2] + hand[4]) - 1 do
    for x = hand[1], math.min(FRONT, hand[1] + hand[3]) - 1 do
      local at = ((frame * FRONT + y) * FRONT + x) * 4
      local r, g, b, a = source:byte(at + 1, at + 4)
      if a and a > 0 then pixels.put(x, frame * FRONT + y, nearest(colors, r, g, b)) end
    end
  end
end

-- The frames of a back, one under the other.
function OwnPictures:back(name)
  local art = self.backs[name].back
  local source, skin = art.body and self.backOf(art.body), {}
  for letter in (art.skin or ""):gmatch(".") do skin[#skin + 1] = art.colors[letter] end
  return paint(FRONT, FRONT * #art.frames, function(pixels)
    for i, frame in ipairs(art.frames) do
      if frame.hand then lendHand(pixels, i - 1, frame.hand, source, skin) end
      pixels:stamp(frame.rows, art.colors, 0, (i - 1) * FRONT + frame.y)
    end
  end)
end

-- Who a path is about, and what is asked of them; nil when it is not here.
function OwnPictures:find(rel)
  local number, extension = rel:match("/ow/(%d+)%.(%a+)$")
  local name = self.order[tonumber(number)]
  if name and self.cast[name] and (extension == "rgba" or extension == "meta") then return name, extension end
  name = self.order[tonumber(rel:match("/trainers/front/(%d+)%.rgba$"))]
  if name and self.portraits[name] then return name, "front" end
  name = self.order[tonumber(rel:match("/trainers/back_(%d+)%.rgba$"))]
  if name and self.backs[name] then return name, "back" end
end

function OwnPictures:exists(rel) return self:find(rel) ~= nil end

function OwnPictures:read(rel)
  local name, what = self:find(rel)
  if what == "rgba" then return self:walk(name) end
  if what == "meta" then return self:meta(self.numbers[name]) end
  if what == "back" then return self:back(name) end
  return name and self:front(name)
end

return OwnPictures
