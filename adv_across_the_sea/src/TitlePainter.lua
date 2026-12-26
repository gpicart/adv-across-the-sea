-- Draws the title screen from the pictures of art/title, which
-- tools/title/draw.py makes: the ship between the regions, at sunset.
local TitleTimes = require((...):gsub("[^.]+$", "") .. "TitleTimes")

local TitlePainter = {}
TitlePainter.__index = TitlePainter

local WIDTH, HEIGHT = 240, 160
local MOVING, SHINING = TitleTimes.FRAMES, TitleTimes.SHINE_FRAMES
-- Each file: where it goes, and how many pictures it has, one under the other.
local PICTURES = {
  land = { 0, 0, 1 }, sea = { 0, 94, MOVING }, smoke = { 40, 72, MOVING }, ship = { 60, 84, 1 },
  foam = { 24, 134, MOVING }, small_line = { 0, 0, 1 }, big_line = { 0, 14, 1 },
  shine = { 0, 14, SHINING }, press_start = { 40, 140, 1 },
}

local function load(file, row)
  local image = love.graphics.newImage(file)
  image:setFilter("nearest", "nearest")
  local width, height = image:getDimensions()
  local picture = { image = image, x = row[1], y = row[2], quads = {} }
  for i = 0, row[3] - 1 do
    picture.quads[i] = love.graphics.newQuad(0, i * height / row[3], width, height / row[3], width, height)
  end
  return picture
end

-- `folder` is where art/title is.
function TitlePainter.new(folder)
  local self = setmetatable({ pictures = {} }, TitlePainter)
  for name, row in pairs(PICTURES) do
    self.pictures[name] = load(folder .. "/" .. name .. ".png", row)
  end
  return self
end

function TitlePainter:put(name, number, across, down)
  local picture = self.pictures[name]
  love.graphics.draw(picture.image, picture.quads[number or 0], picture.x + (across or 0), picture.y + (down or 0))
end

-- `now` is what TitleTimes.at answers.
function TitlePainter:draw(now)
  love.graphics.setColor(1, 1, 1, 1)
  self:put("land")
  self:put("sea", now.sea)
  self:put("smoke", now.smoke, now.ship, now.bob)
  self:put("ship", 0, now.ship, now.bob)
  self:put("foam", now.foam, now.ship)
  self:put("small_line", 0, 0, now.small)
  self:put("big_line", 0, 0, now.big)
  if now.shine then self:put("shine", now.shine, 0, now.big) end
  if now.press then self:put("press_start") end
end

-- The whole screen towards a colour, `amount` from 0 to 1.
function TitlePainter.veil(amount, r, g, b)
  if amount <= 0 then return end
  love.graphics.setColor(r, g, b, amount)
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
end

return TitlePainter
