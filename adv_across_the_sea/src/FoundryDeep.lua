-- The foundry under Olivine City's GYM (src/FoundryFloor.lua): its floor with
-- the steel that runs, the belts that take the ingots away, the gears at
-- several heights, and who lives there (src/IronSnake.lua).
local folder = (...):gsub("[^.]+$", "")
local DeepShapes = require(folder .. "DeepShapes")
local DeepView = require(folder .. "DeepView")
local FoundryFloor = require(folder .. "FoundryFloor")
local FoundryWorks = require(folder .. "FoundryWorks")
local FoundryGlow = require(folder .. "FoundryGlow")
local FoundryWall = require(folder .. "FoundryWall")
local Gears = require(folder .. "Gears")
local IronSnake = require(folder .. "IronSnake")

local FoundryDeep = { MAP = "JO_OLIVINE_GYM", FLOOR = FoundryFloor.FLOOR }

local LAST = FoundryWorks.SIZE
local ROOM = FoundryWorks.ROOM
local SLICES = 60
local HIGH = math.ceil(DeepView.depthOf(LAST)) + 1

local PLATE = { { 189, 198, 222 }, { 148, 156, 189 }, { 107, 115, 156 }, { 74, 82, 123 } }
local AMBER, DARK = { 255, 206, 107 }, { 49, 49, 82 }

-- Sheets with a frame, and a row of small windows with light.
local function wallTone(along, down)
  local across, line = (along + 24) % 48, down % 64
  if across == 0 or line < 2 then return PLATE[1] end
  if across > 45 or line > 61 then return PLATE[4] end
  if line > 24 and line < 36 and across > 12 and across < 34 then
    return (across == 13 or line == 25 or across == 23) and DARK or AMBER
  end
  return PLATE[across < 8 and 2 or 3]
end

local slices = {}
for i = 0, SLICES do slices[i + 1] = LAST + (0.995 - LAST) * i / SLICES end

local FIRE, DUSK = { 1.05, 0.7, 0.55 }, { 0.62, 0.68, 0.9 } -- the light down there, and up here

local function lightAt(size, more)
  local up, out = ((size - LAST) / (1 - LAST)) ^ 0.7, {}
  for i = 1, 3 do out[i] = (FIRE[i] + (DUSK[i] - FIRE[i]) * up) * (more or 1) end
  return out
end

local WARM, DIM = { 1, 0.96, 0.94 }, { 0.8, 0.76, 0.84 } -- on what is near, and on what is not

local STEEL, BRASS, COPPER, MINT = Gears.STEEL, Gears.BRASS, Gears.COPPER, Gears.MINT

-- The great gear in the middle of the walks, and those it turns.
local function highTrain()
  local great = Gears.first(216, 214, 0.88, 20, 5, BRASS, 0.42)
  local left = Gears.with(great, 0.56, 18, 6, STEEL)
  local right = Gears.with(great, 0.04, 16, 4, COPPER)
  return { great, left, right }
end

local function lowTrain()
  local first = Gears.first(122, 266, 0.72, 24, 6, COPPER, -0.4)
  local second = Gears.first(326, 284, 0.72, 20, 5, MINT, 0.45)
  local third = Gears.first(216, 120, 0.72, 16, 4, STEEL, 0.5)
  return { first, Gears.with(first, 0.72, 12, 4, BRASS), second, Gears.with(second, 0.77, 14, 7, BRASS),
    third, Gears.with(third, 0.02, 12, 4, BRASS), Gears.with(third, 0.47, 14, 7, COPPER) }
end

local art

local function load()
  art = { walls = DeepShapes.walls(ROOM, HIGH, wallTone), high = highTrain(), low = lowTrain(),
    discs = DeepShapes.discs(8, { { 0.2, 0.75 }, { 0.45, 1 }, { 0.7, 0.72 }, { 1, 0.45 } }) }
  art.behind = FoundryGlow.behind()
end

-- The axles of the gears, from the floor to a little over each.
local function drawAxles(view, size)
  for _, train in ipairs({ art.low, art.high }) do
    for _, gear in ipairs(train) do
      if size <= gear.size + 0.03 then
        local light = lightAt(size, size > gear.size and 1.1 or 0.8)
        love.graphics.setColor(light[1], light[2], light[3], 1)
        DeepShapes.post(view, art.discs, { gear.x, gear.y, 4 }, size)
      end
    end
  end
end

-- What there is from one size to another.
local function drawSlices(view, from, to, time)
  for _, size in ipairs(slices) do
    if size > from and size <= to then
      local light = lightAt(size)
      love.graphics.setColor(light[1], light[2], light[3], 1)
      art.walls:draw(view, size, DeepView.depthOf(size))
      drawAxles(view, size)
      FoundryWorks.pour(view, size, time)
    end
  end
end

local function drawTrain(view, train, time, light)
  for _, gear in ipairs(train) do Gears.draw(view, gear, time, light) end
end

-- What turns behind the arch of the wall, before the fire.
local ARCH = FoundryWall.ARCH
local MIDDLE = Gears.first(ARCH.x + ARCH.w / 2, 60, 1, 18, 6, STEEL, 0.5)
local BEHIND = { MIDDLE, Gears.with(MIDDLE, 0.54, 14, 7, BRASS), Gears.with(MIDDLE, 0.96, 14, 7, COPPER) }

local function drawArch(view, time)
  local g = love.graphics
  local left, top = view:seen(1, ARCH.x, ARCH.y)
  g.setColor(1, 1, 1, 1)
  g.setScissor(left, top, ARCH.w, ARCH.h)
  g.draw(art.behind, left, top)
  FoundryGlow.flicker(left, top, ARCH, time)
  for _, gear in ipairs(BEHIND) do Gears.draw(view, gear, time, WARM) end
  g.setScissor()
end

function FoundryDeep.draw(view)
  if not art then load() end
  local time = love.timer.getTime()
  love.graphics.setColor(0.13, 0.13, 0.22, 1)
  love.graphics.rectangle("fill", 0, 0, view.w, view.h)
  FoundryWorks.draw(view, time)
  drawSlices(view, 0, 0.72, time)
  drawTrain(view, art.low, time, DIM)
  FoundryGlow.steam(view, time, 0.7)
  drawSlices(view, 0.72, 0.79, time)
  IronSnake.draw(view, time, WARM)
  drawSlices(view, 0.79, 0.88, time)
  drawTrain(view, art.high, time, WARM)
  drawSlices(view, 0.88, 1, time)
  drawArch(view, time)
  view:blacken()
end

function FoundryDeep.over(view)
  local g, time = love.graphics, love.timer.getTime()
  local left, top = view:seen(1, 0, 0)
  g.setScissor(left, top, view.floor.wide, view.floor.high)
  FoundryGlow.spouts(view, time)
  FoundryGlow.sparks(view, time)
  FoundryGlow.steam(view, time, 1)
  FoundryGlow.lamps(view, FoundryFloor.LAMPS, time)
  g.setScissor()
end

return FoundryDeep
