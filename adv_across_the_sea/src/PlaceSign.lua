-- The sign with the name of a place, which comes down when a map is entered,
-- in the POKéPAD's look (docs/dev/ui-plan.md).  When it comes, how long it
-- stays and what it says are the engine's; only the drawing is ours.  A map of
-- ours says its own name (src/OwnPlaces.lua), on the game's sign too.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PlaceSignPainter = require(folder .. "PlaceSignPainter")

local PlaceSign = {}
PlaceSign.__index = PlaceSign

local LEFT, TOP, LEAST, MARGIN = 4, 3, 62, 7
local INK = PadPainter.ink("383c54", "ece2c4")
local GAMES_ROOM = 80 -- for the words, on the game's own sign

local PAGODAS = { ["SPROUT TOWER"] = true, ["TIN TOWER"] = true, ["BURNED TOWER"] = true }

function PlaceSign.new(engine, isOn)
  return setmetatable({ engine = engine, isOn = isOn, painted = {} }, PlaceSign)
end

function PlaceSign:picture(kind, room)
  local key = kind .. room
  self.painted[key] = self.painted[key] or PlaceSignPainter.paint(kind, room)
  return self.painted[key]
end

-- The drawing for a place.  Many routes of the sea are plain routes for the
-- game: the player on the water tells.
function PlaceSign:kind(name, mapType)
  local kind = PlaceSignPainter.kindOf(mapType)
  if PAGODAS[name] then return "pagoda" end
  if kind ~= "route" then return kind end
  if name:find("FOREST") or name:find("WOODS") then return "forest" end
  return self.engine.Player.surfing and "sea" or kind
end

-- `down`: from 0, away, to 1, in its place.
function PlaceSign:draw(name, kind, down)
  local font = self.engine.Font
  local width = font.measure(name, INK)
  local room = math.max(LEAST, width + MARGIN * 2)
  local hidden = PlaceSignPainter.HEIGHT + TOP
  local y = TOP - math.floor(hidden * (1 - down) + 0.5)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self:picture(kind, room), LEFT, y)
  local paper = PlaceSignPainter.PAPER
  font.draw(name, LEFT + paper.x + paper.window + math.floor((room - width) / 2), y + paper.y, INK)
end

-- A sign just written.  The place is kept with it: the player may be in the
-- next one before it is gone.
function PlaceSign:written(window, def)
  self.window, self.mapType = window, def.mapType
  if not def.placeName then return end
  window.name = def.placeName
  local width = self.engine.Font.measure(window.name, { font = "narrow" })
  window.textX = math.max(0, math.floor((GAMES_ROOM - width) / 2))
end

function PlaceSign:install()
  local sign = self.engine.PlaceName.Rse
  local draw, frame = sign.draw, sign.frame
  function sign.frame(...)
    frame(...)
    if sign.window and sign.window ~= self.window then self:written(sign.window, sign.def or {}) end
  end
  function sign.draw(...)
    if not self.isOn() then return draw(...) end
    local task, window = sign.task, sign.window
    if not (task and window) or task.yOffset >= sign.OFFSCREEN_Y then return end
    self:draw(window.name, self:kind(window.name, self.mapType), 1 - task.yOffset / sign.OFFSCREEN_Y)
  end
end

return PlaceSign
