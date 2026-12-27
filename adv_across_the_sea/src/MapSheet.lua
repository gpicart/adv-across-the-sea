-- The mapmaker's finished map on the whole screen (src/SeaChart.lua).  The
-- first time, the course between the regions is drawn from every pier until
-- the lines meet in the middle of the sea.  Afterwards it may have marks on it
-- (src/LegendMarks.lua).
local folder = (...):gsub("[^.]+$", "")
local SeaChart = require(folder .. "SeaChart")
local Pixels = require(folder .. "Pixels")

local MapSheet = {}
MapSheet.__index = MapSheet

local LAYER = "across_the_sea_sheet"
local FADE = 16
-- In frames: before the pen moves, how long it takes, and until the names.
local PAUSE, DRAWING, SIGNING = 40, 150, 40
local DASHES = 5 -- between two points of the course, one drawn and one not
local INK, SOFT = SeaChart.COLORS.ink, SeaChart.COLORS.paper

local function toImage(paint)
  local data = love.image.newImageData(SeaChart.WIDTH, SeaChart.HEIGHT)
  paint(Pixels.new(SeaChart.WIDTH, SeaChart.HEIGHT, function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end))
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- `maps[region]`: the ImageData of its game's own map, or what gives the red,
-- green and blue of a place, up to 255.
function MapSheet.picture(maps)
  local at = {}
  for id, data in pairs(maps) do
    at[id] = type(data) == "function" and data or function(x, y)
      local r, g, b = data:getPixel(x, y)
      return r * 255, g * 255, b * 255
    end
  end
  return toImage(function(pixels) SeaChart.paint(pixels, at) end)
end

-- `opts`: `picture`, `names` the two who made it, and `marks`, with which the
-- course is drawn already.
function MapSheet.new(engine, opts)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  return setmetatable({ engine = engine, pal = pal, step = engine.Kit.stepper(), picture = opts.picture,
    names = opts.names, marks = opts.marks, ticks = opts.marks and PAUSE + DRAWING + SIGNING or 0 }, MapSheet)
end

-- How much of the course is drawn, and whether the names are there.
function MapSheet:drawn() return math.max(0, math.min(1, (self.ticks - PAUSE) / DRAWING)) end
function MapSheet:isSigned() return self.ticks >= PAUSE + DRAWING + SIGNING end

-- One frame; true once it is closed.
function MapSheet:frame(input)
  self.pal:updateFade()
  if self.pal:fadeActive() then return false end
  if self.isLeaving then return true end
  if not self:isSigned() then
    self.ticks = self.ticks + 1
    if self.ticks == PAUSE + DRAWING then self.engine.Kit.playSe("SE_SUCCESS") end
  elseif input.new.b or input.new.a and not self.marks then
    self.engine.Kit.playSe("SE_SELECT")
    self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
    self.isLeaving = true
  elseif self.marks then
    self.marks:frame(input)
  end
  return false
end

local function box(rgb, x, y, w, h)
  love.graphics.setColor(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  love.graphics.rectangle("fill", x, y, w, h)
end

local function ink(rgb) return { rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1 } end

function MapSheet:write(text, x, y, color)
  love.graphics.setColor(1, 1, 1, 1)
  self.engine.Font.draw(text, x, y, { colors = {
    fg = ink(color or INK), shadow = ink(SOFT), bg = { 0, 0, 0, 0 } } })
end

-- In the middle of a place.
function MapSheet:writeIn(text, place)
  self:write(text, math.floor(place.x + (place.width - self.engine.Font.measure(text)) / 2), place.y)
end

-- Each line from its pier to the middle of the sea.
function MapSheet:drawCourse()
  for _, line in ipairs(SeaChart.layout.courses) do
    local dashes = (#line - 3) * DASHES
    for dash = 0, dashes, 2 do
      local share = dash / dashes
      if share <= self:drawn() then
        local x, y = SeaChart.along(line, share)
        box(SeaChart.COLORS.line, x, y, 2, 2)
      end
    end
  end
end

-- The spot, once every line has got there, and the ship on her way to it.
function MapSheet:drawMiddle()
  local x, y = SeaChart.along(SeaChart.layout.courses[1], 1)
  local since = self.ticks - PAUSE - DRAWING
  if since < 0 then return end
  if since < 12 then
    local size = 3 + since
    love.graphics.setColor(1, 1, 1, 1 - since / 12)
    love.graphics.circle("line", x + 1, y + 1, size)
  end
  for _, mark in ipairs({ { SeaChart.COLORS.ink, 1 }, { SeaChart.COLORS.line, 0 } }) do
    for step = -3, 3 do
      box(mark[1], x + step, y + step + mark[2], 2, 2)
      box(mark[1], x + step, y - step + mark[2], 2, 2)
    end
  end
end

function MapSheet:draw()
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.picture, 0, 0)
  self:drawCourse()
  self:drawMiddle()
  self:writeIn(SeaChart.layout.title.text, SeaChart.layout.title)
  for _, name in ipairs(SeaChart.layout.names or {}) do self:writeIn(name.text, name) end
  if self.marks then self.marks:draw(function(...) self:write(...) end)
  elseif self:isSigned() then self:writeIn(self.names, SeaChart.layout.signed) end
  self.engine.Kit.drawFade(self.pal, 0, SeaChart.WIDTH, SeaChart.HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
end

-- On top of the map until it is closed.
function MapSheet.open(engine, opts, done)
  local screen, host = MapSheet.new(engine, opts), {}
  function host.handleInput(input) screen.step:collect(input) end
  function host.update(dt)
    if not screen.step:run(dt, function(keys) return screen:frame(keys) or nil end) then return end
    engine.Stack.pop(LAYER)
    done()
  end
  function host.draw() screen:draw() end
  engine.Stack.push(LAYER, host, { hideBelow = true, fullscreen = true })
  return screen
end

return MapSheet
