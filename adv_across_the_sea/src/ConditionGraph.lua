-- How a POKéMON does in each kind of CONTEST: five sides, a colour each, and
-- the shape its condition makes on them.  Another POKéMON, or a POKéBLOCK
-- eaten, moves the shape from what it was.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local ConditionGraph = {}
ConditionGraph.__index = ConditionGraph

local C, ink, color = PadPainter.COLORS, PadPainter.ink, PassPainter.color
-- From the top and round, as the clock goes: where the words are, from the
-- middle, and which way they grow.
ConditionGraph.SIDES = {
  { id = "cool", name = "COOL", color = "e0562c", x = 0, y = -46, way = 0, isLine = true },
  { id = "beauty", name = "BEAUTY", color = "3c78d8", x = 33, y = -21, way = 1 },
  { id = "cute", name = "CUTE", color = "e070a8", x = 24, y = 19, way = 1 },
  { id = "smart", name = "SMART", color = "3c9a50", x = -24, y = 19, way = -1 },
  { id = "tough", name = "TOUGH", color = "c08c14", x = -33, y = -21, way = -1 },
}
local SIDES = ConditionGraph.SIDES
-- The card it is on, beside the POKéMON's, and its middle.
ConditionGraph.PANEL = { x = 90, y = 34, width = 134, height = 94 }
local PANEL, MIDDLE = ConditionGraph.PANEL, { x = 157, y = 82 }
local RADIUS, LEAST, MOST = 32, 4, 255
local RINGS = { { 1, "e6d6a8" }, { 0.97, "fff8e0" }, { 0.68, "ecdfb8" }, { 0.65, "fff8e0" }, { 0.36, "ecdfb8" },
  { 0.33, "fff8e0" } }
local LINE, SPEED, STILL = 11, 12, 1
local INK = { value = ink("383c54", nil, true), up = ink("be2c2c", nil, true) }
local SHINE = { colors = { y = "e8b030", w = "fff4c0" }, rows = {
  "...y...", "...y...", "..ywy..", "yywwwyy", "..ywy..", "...y...", "...y..." } }

function ConditionGraph.new(frame)
  local looks = {}
  for index, side in ipairs(SIDES) do looks[index] = ink(side.color, nil, true) end
  return setmetatable({ frame = frame, looks = looks }, ConditionGraph)
end

-- As far from the middle as it looks, which grows faster at first, as the
-- game's own does.
function ConditionGraph.reach(value)
  return LEAST + (RADIUS - LEAST) * math.sqrt(math.max(0, math.min(MOST, value)) / MOST)
end

-- The point of a side at a distance from the middle.
function ConditionGraph.point(index, distance)
  local angle = (index - 1) * 2 * math.pi / #SIDES
  return math.sin(angle) * distance, -math.cos(angle) * distance
end

-- `values`: by the name of the side.  `isStill`: with no way there.
function ConditionGraph:set(values, isStill)
  self.values = values
  if isStill or not self.shown then
    self.shown = {}
    for index, side in ipairs(SIDES) do self.shown[index] = values[side.id] or 0 end
  end
end

function ConditionGraph:tick(dt)
  if not self.shown then return end
  local share = math.min(1, dt * SPEED)
  for index, side in ipairs(SIDES) do
    local to = self.values[side.id] or 0
    local left = to - self.shown[index]
    self.shown[index] = math.abs(left) < STILL and to or self.shown[index] + left * share
  end
end

-- Whether a point is inside five sides that are `distance` from the middle at
-- their corners.
local function isInside(x, y, distance)
  local edge = distance * math.cos(math.pi / #SIDES)
  for index = 1, #SIDES do
    local angle = (index - 0.5) * 2 * math.pi / #SIDES
    if x * math.sin(angle) - y * math.cos(angle) > edge then return false end
  end
  return true
end

local function board()
  local size = RADIUS * 2 + 3
  local on, middle = PassPainter.new(size, size), RADIUS + 1.5
  for _, ring in ipairs(RINGS) do
    for y = 0, size - 1 do
      for x = 0, size - 1 do
        if isInside(x + 0.5 - middle, y + 0.5 - middle, RADIUS * ring[1] + 0.5) then on:rect(ring[2], x, y, 1, 1) end
      end
    end
  end
  for index = 1, #SIDES do
    for distance = 0, RADIUS - 1 do
      local x, y = ConditionGraph.point(index, distance)
      on:rect("dccb98", math.floor(middle + x), math.floor(middle + y), 1, 1)
    end
  end
  return on:image()
end

local function paint()
  return { board = board(), shine = PadPainter.picture(SHINE) }
end

-- The shape, with the colour of each side at its corner.
function ConditionGraph:drawShape(x, y)
  local corners, outline = { { x, y, 0, 0, 1, 0.97, 0.84, 0.85 } }, {}
  for index, side in ipairs(SIDES) do
    local across, down = ConditionGraph.point(index, ConditionGraph.reach(self.shown[index]))
    local red, green, blue = unpack(color(side.color))
    corners[index + 1] = { x + across, y + down, 0, 0, red, green, blue, 0.9 }
    outline[#outline + 1], outline[#outline + 2] = x + across, y + down
  end
  corners[#corners + 1] = corners[2]
  self.mesh = self.mesh or love.graphics.newMesh(#corners, "fan", "stream")
  self.mesh:setVertices(corners)
  love.graphics.draw(self.mesh)
  love.graphics.setColor(color(C.brown))
  love.graphics.setLineWidth(1)
  love.graphics.setLineStyle("rough")
  love.graphics.polygon("line", outline)
  love.graphics.setColor(1, 1, 1, 1)
end

-- The name of a side with its number, after it or under it.  `raised`: the
-- sides that just went up.
function ConditionGraph:drawSide(index, x, y, raised)
  local side, font = SIDES[index], self.frame.font
  local value, look = tostring(math.floor(self.shown[index] + 0.5)), raised[side.id] and INK.up or INK.value
  local name, number = font.measure(side.name, self.looks[index]), font.measure(value, look)
  if side.isLine then
    local left = math.floor(x - (name + 3 + number) / 2)
    font.draw(side.name, left, y + side.y, self.looks[index])
    return font.draw(value, left + name + 3, y + side.y, look)
  end
  local function at(width) return x + side.x - (side.way < 0 and width or 0) end
  font.draw(side.name, at(name), y + side.y, self.looks[index])
  font.draw(value, at(number), y + side.y + LINE, look)
end

-- What it has eaten already, out of the most it can: with it full it takes no
-- more POKéBLOCKs.
function ConditionGraph:drawSheen(sheen, x, y)
  local width = 30
  love.graphics.draw(self.art.shine, x - 20, y - 3)
  love.graphics.setColor(color(C.bronze))
  love.graphics.rectangle("fill", x - 11, y - 1, width + 2, 4)
  love.graphics.setColor(color("fff8e0"))
  love.graphics.rectangle("fill", x - 10, y, width, 2)
  love.graphics.setColor(color("e8b030"))
  love.graphics.rectangle("fill", x - 10, y, math.floor(width * math.min(MOST, sheen) / MOST), 2)
  love.graphics.setColor(1, 1, 1, 1)
end

-- The whole card.  `sheen`: what it has eaten; `raised`: the names of the
-- sides that just went up.
function ConditionGraph:draw(pieces, sheen, raised)
  self.art = self.art or paint()
  local x, y = MIDDLE.x, MIDDLE.y
  pieces:drawCard(PANEL.x, PANEL.y, PANEL.width, PANEL.height)
  love.graphics.draw(self.art.board, x - RADIUS - 1.5, y - RADIUS - 1.5)
  self:drawShape(x, y)
  for index = 1, #SIDES do self:drawSide(index, x, y, raised or {}) end
  self:drawSheen(sheen or 0, x, y + 37)
end

return ConditionGraph
