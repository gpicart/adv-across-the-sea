-- The shadow of a big bird passes over the player once, with its cry, and
-- nobody says whose it is: on the road out of the first town with a POKéMON
-- or, in a save that is past it, on reaching another region.
local folder = (...):gsub("[^.]+$", "")
local Art = require(folder .. "BirdShadowArt")

local BirdShadow = {}
BirdShadow.__index = BirdShadow

BirdShadow.SEEN = 0x2F43 -- a flag that no game uses
BirdShadow.ROADS = { FR_ROUTE_1 = true, EM_ROUTE101 = true }
local HO_OH = 250
local OUTSIDE = { [1] = true, [2] = true, [3] = true, [6] = true } -- map types: towns, cities, roads, the sea
local CELL, STEPS = 16, 4 -- she lets the player walk a little first
local SECONDS, FROM, TO, ASIDE = 2.6, 190, -230, 28 -- her way, in pixels from the player
local DARK, BEAT, WINGS = 0.38, 0.13, { 1, 1, 1, 2, 3, 2 }

-- `engine`: FieldSheets, Map, Player, Field, Audio, Flags, Space, Runtime;
-- `here()` is the region, `now()` the time in seconds.
function BirdShadow.new(engine, here, now)
  return setmetatable({ engine = engine, here = here, now = now }, BirdShadow)
end

function BirdShadow:wasSeen()
  return self.engine.Flags.getFlag(self.engine.Space.store, nil, BirdShadow.SEEN)
end

function BirdShadow:isOutside()
  local map = self.engine.Map.currentDef()
  return map ~= nil and OUTSIDE[tonumber(map.mapType)] == true
end

-- On entering a map: whether she will pass over it.
function BirdShadow:enter()
  local region, session = self.here(), self.engine.Runtime.getSession()
  self.crossed = self.crossed or (self.region ~= nil and self.region ~= region)
  self.region, self.waits, self.start = region, nil, nil
  if self:wasSeen() or not (session and session.party and session.party[1]) then return end
  if self:isOutside() and (self.crossed or BirdShadow.ROADS[self.engine.Map.current]) then
    self.waits = { steps = 0 }
  end
end

-- Another game is not another region.
function BirdShadow:forget() self.region, self.crossed, self.waits, self.start = nil, nil, nil, nil end

function BirdShadow:fly()
  local player = self.engine.Player
  self.waits, self.crossed, self.start = nil, nil, self.now()
  self.x, self.y = player.cellX * CELL + CELL / 2 + ASIDE, player.cellY * CELL
  self.engine.Flags.setFlag(self.engine.Space.store, nil, BirdShadow.SEEN, true)
  self.engine.Audio.playCry(HO_OH)
end

-- Counts the steps of who walks freely.
function BirdShadow:watch()
  local waits, player = self.waits, self.engine.Player
  local x, y = player.cellX, player.cellY
  if waits.x and (waits.x ~= x or waits.y ~= y) then waits.steps = waits.steps + 1 end
  waits.x, waits.y = x, y
  if waits.steps >= STEPS and not self.engine.Field.isLocked() then self:fly() end
end

local function picture(rows)
  local data = love.image.newImageData(Art.width, Art.height)
  for y, runs in ipairs(rows) do
    for i = 1, #runs, 2 do
      for x = runs[i], runs[i] + runs[i + 1] - 1 do data:setPixel(x, y - 1, 0, 0, 0, 1) end
    end
  end
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

function BirdShadow:frame(elapsed)
  local index = WINGS[math.floor(elapsed / BEAT) % #WINGS + 1]
  self.pictures = self.pictures or {}
  self.pictures[index] = self.pictures[index] or picture(Art.frames[index])
  return self.pictures[index]
end

-- Where she is after some seconds; nil once she is gone.
function BirdShadow:place(elapsed)
  if elapsed >= SECONDS then return nil end
  return self.x - Art.width / 2, math.floor(self.y + FROM + (TO - FROM) * elapsed / SECONDS - Art.height / 2)
end

function BirdShadow:draw(camX, camY)
  if self.waits then self:watch() end
  if not self.start then return end
  local elapsed = self.now() - self.start
  local x, y = self:place(elapsed)
  if not x then
    self.start = nil
    return
  end
  love.graphics.setColor(1, 1, 1, DARK)
  love.graphics.draw(self:frame(elapsed), x - camX, y - camY)
  love.graphics.setColor(1, 1, 1, 1)
end

function BirdShadow:install(events)
  local sheets, bird = self.engine.FieldSheets, self
  local drawOverlay = sheets.drawOverlay
  function sheets.drawOverlay(camX, camY, ...)
    bird:draw(camX, camY)
    return drawOverlay(camX, camY, ...)
  end
  events:on("map.entered", function() bird:enter() end)
  for _, event in ipairs({ "save.loading", "save.created" }) do events:on(event, function() bird:forget() end) end
end

return BirdShadow
