-- What the player sees in a corner of the park while the BUG-CATCHING CONTEST
-- (src/BugContest.lua) runs: the POKéMON kept until now, the PARK BALLS and
-- the minutes left.  A tag of the POKéPAD's leather, drawn before the engine's
-- own windows: under them, and out of the reach of the night's colours.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local ContestTag = {}
ContestTag.__index = ContestTag

local C, round = PadPainter.COLORS, PadPainter.round
local SCREEN, MARGIN = 240, 4 -- as the place's sign, in the other corner
local HEIGHT, LEAST = 51, 84 -- the width follows the name
local NAME_X, NAME_MARGIN = 40, 6
local INK, SOFT = PadPainter.ink("383c54", "ece2c4"), PadPainter.ink("ece2c4", nil, true)

local COLORS = { k = "080a1a", g = "58a848", y = "f8dc82", w = "f8f8f8", s = "c0c8d8", p = "f8eed2" }
local BALL = { colors = COLORS, rows = {
  "..kkkkk..",
  ".kgggggk.",
  "kggwgggyk",
  "kgggggggk",
  "kkkkwkkkk",
  "kwwkwkwwk",
  "kwwwkwwsk",
  ".kwwwssk.",
  "..kkkkk..",
} }
local CLOCK = { colors = COLORS, rows = {
  "..kkkkk..",
  ".kpppppk.",
  "kpppkpppk",
  "kpppkpppk",
  "kpppkkkpk",
  "kpppppppk",
  "kpppppppk",
  ".kpppppk.",
  "..kkkkk..",
} }

-- `engine`: UiPass, Stack, Battle, Pokemon and Font.
-- `contest`: src/BugContest.lua.
function ContestTag.new(engine, contest)
  return setmetatable({ engine = engine, contest = contest, papers = {} }, ContestTag)
end

-- The two lines beside the picture.
function ContestTag:lines(mon)
  if not mon then return "Nothing", "yet" end
  return self.engine.Pokemon.name(mon.species), "Lv. " .. mon.level
end

function ContestTag:width(name)
  return math.max(LEAST, NAME_X + self.engine.Font.measure(name, INK) + NAME_MARGIN)
end

-- The still part, painted once for each width.
local function paint(width)
  local on = PassPainter.new(width + 2, HEIGHT + 2)
  round(on, C.edge, 2, 2, width, HEIGHT, 6)
  on.data:mapPixel(function(_, _, _, _, _, alpha) return 0, 0, 0, alpha * 0.3 end)
  round(on, C.edge, 0, 0, width, HEIGHT, 6)
  round(on, C.navy, 1, 1, width - 2, HEIGHT - 2, 5)
  on:rect(C.light, 6, 1, width - 12, 1)
  round(on, C.bronze, 4, 4, width - 8, 30, 2)
  on:rect(C.paper, 5, 5, width - 10, 28)
  on:rect("a8dc90", 6, 6, 30, 26) -- the grass behind the POKéMON
  on:rect("78b860", 6, 23, 30, 9)
  on:rect(C.bronze, 36, 5, 1, 28)
  return on:image()
end

function ContestTag:paper(width)
  self.papers[width] = self.papers[width] or paint(width)
  self.ball = self.ball or PadPainter.picture(BALL)
  self.clock = self.clock or PadPainter.picture(CLOCK)
  return self.papers[width]
end

function ContestTag:drawPokemon(mon)
  if not mon then return self.engine.Font.draw("?", 18, 11, INK) end
  local icon = self.engine.Pokemon.monIcon(mon)
  if not icon then return end
  local quad = icon.quads and icon.quads[0]
  if quad then return love.graphics.draw(icon.image, quad, 5, 1) end
  love.graphics.draw(icon.image, 5, 1)
end

function ContestTag:drawLeft(width, balls, minutes)
  local g, font, time = love.graphics, self.engine.Font, minutes .. " min"
  local from = width - 6 - font.measure(time, SOFT)
  g.draw(self.ball, 7, 37)
  g.draw(self.clock, from - 12, 37)
  font.draw(tostring(balls), 19, 35, SOFT)
  font.draw(time, from, 35, SOFT)
end

-- What to show, or nil when the map is not what is seen.
function ContestTag:seen()
  if self.engine.Battle.isActive() or self.engine.Stack.fullscreen() then return nil end
  return self.contest:seen()
end

function ContestTag:draw()
  local seen = self:seen()
  if not seen then return end
  local g, font = love.graphics, self.engine.Font
  local name, below = self:lines(seen.mon)
  local width = self:width(name)
  local paper = self:paper(width)
  g.push("all")
  g.translate(SCREEN - MARGIN - width, MARGIN)
  g.setColor(1, 1, 1, 1)
  g.draw(paper, 0, 0)
  self:drawPokemon(seen.mon)
  font.draw(name, NAME_X, 5, INK)
  font.draw(below, NAME_X, 18, INK)
  self:drawLeft(width, seen.balls, seen.minutes)
  g.pop()
end

function ContestTag:install()
  local pass = self.engine.UiPass
  local drawUi = pass.drawUi
  function pass.drawUi(...)
    self:draw()
    return drawUi(...)
  end
end

return ContestTag
