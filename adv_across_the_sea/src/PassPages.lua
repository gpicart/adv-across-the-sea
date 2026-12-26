-- What the passport says, page by page: on the front the player and the
-- badges of two or three regions, on the back their Leagues, what was lived, the team and a
-- postcard.  What it says is Passport.lua's `facts`.
local folder = (...):gsub("[^.]+$", "")
local PassPainter = require(folder .. "PassPainter")
local PassPostcard = require(folder .. "PassPostcard")

local PassPages = {}
PassPages.__index = PassPages

local color = PassPainter.color
local INK, SOFT = color("384058"), color("a08858")
local SHADE, PAPER_SHADE, NONE = color("d8ccb0"), color("e8dcc0"), { 0, 0, 0, 0 }
local RED = color("a83028")
local LEFT = { x = 14, right = 112, middle = 63 }
local PHOTO = { x = 13, y = 45, width = 54, height = 56 }
local CODE_FILL, CODE_WIDTH = "\194\183", 103 -- a dot in the middle of the line
local LAST_LETTER = "[%z\1-\127\194-\244][\128-\191]*$"
local SLOT = 26
local EMPTY = color("988868", 0.35)
local SHINE = { every = 5, lasts = 0.7 }

-- Each region's ink, and its badges' colours: the games have them in grey.
local LOOKS = {
  kanto = { ink = color("c83828"), badges = { "b0b0b8", "58a8f0", "f8c038", "80d060", "f078b0", "e8b030", "f05838",
    "58b858" } },
  hoenn = { ink = color("187858"), badges = { "d89058", "e08858", "f8d038", "f06838", "b8b8c8", "78c8f0", "e080c8",
    "5888e8" } },
  johto = { ink = color("a06808") }, -- its badges are in colour (src/JohtoBadges.lua)
}
-- Where each region goes on the page of the badges, and the stamps on that of
-- the journey, by how many regions there are.
local THREE = 3
local ROOM = { [2] = { every = 71 }, [THREE] = { every = 47, badge = 18, line = 21 } }
local STAMPS = { [2] = { x = 37, y = 51, every = 52, radius = 22.5 },
  [THREE] = { x = 30, y = 45, every = 33, radius = 16.5 } }
local STAR = { "...y...", "...y...", "yyyyyyy", ".yyyyy.", "..yyy..", ".yy.yy.", ".y...y." }

local TINT = [[vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
  vec4 pixel = Texel(image, at);
  float light = pixel.r;
  vec3 dark = color.rgb * light * 1.25;
  vec3 bright = mix(color.rgb * 0.72, mix(color.rgb, vec3(1.0), 0.55), (light - 0.55) / 0.45);
  return vec4(light < 0.55 ? dark : bright, pixel.a);
}]]
local FLAT = [[vec4 effect(vec4 color, Image image, vec2 at, vec2 screen) {
  return vec4(color.rgb, color.a * Texel(image, at).a);
}]]

-- The desk, the cover and the paper of both pages.
local function paintBook(more, regions)
  local painter = PassPainter.new()
  painter:rect("486878", 0, 0, 240, 160)
  for y = 0, 159, 8 do
    for x = y / 8 % 2 * 8, 239, 16 do painter:rect("507488", x, y, 8, 8) end
  end
  painter:box("304858", 8, 9, 230, 148)
  painter:box("182848", 4, 4, 232, 150)
  painter:box("304880", 5, 5, 230, 148)
  painter:rect("f8f0d8", 8, 8, 224, 142)
  for wave = 0, 16 do
    for x = 8, 115 do
      local up = math.floor(3 * math.sin((x + wave * 9) / 9) + 0.5)
      painter:rect(wave % 2 == 0 and "ece0c4" or "e0e8e0", x, 13 + wave * 8 + up, 1, 1)
    end
  end
  for _, line in ipairs({ { "e0d0a8", 116, 3 }, { "c8b890", 119, 1 }, { "a89870", 120, 1 }, { "e0d0a8", 121, 2 } }) do
    painter:rect(line[1], line[2], 8, line[3], 142)
  end
  more(painter, regions)
  return painter:image()
end

local function paintFront(painter, regions)
  painter:rect("a83028", 14, 24, 98, 1)
  painter:box("182848", PHOTO.x, PHOTO.y, PHOTO.width, PHOTO.height)
  painter:rect("a8d8e8", PHOTO.x + 2, PHOTO.y + 2, PHOTO.width - 4, PHOTO.height - 4)
  painter:rect("d0ecf0", PHOTO.x + 2, PHOTO.y + 2, PHOTO.width - 4, 20)
  painter:rect("e8dcc0", 8, 134, 108, 16)
  for index = 1, regions - 1 do
    painter:rect("c8b890", 126, (regions == THREE and 8 or 9) + index * ROOM[regions].every - 1, 102, 1)
  end
end

local function paintBack(painter)
  painter:rect("a83028", 14, 24, 98, 1)
  painter:rect("c8b890", 126, 24, 102, 1)
  painter:rect("d8ccb0", 128, 96, PassPostcard.WIDTH + 2, PassPostcard.HEIGHT + 3)
  painter:rect("ffffff", 126, 94, PassPostcard.WIDTH + 2, PassPostcard.HEIGHT + 3)
end

-- `engine`: Font and Pokemon; `regions`: how many there are.
function PassPages.new(engine, regions)
  local books = { front = paintBook(paintFront, regions), back = paintBook(paintBack, regions) }
  return setmetatable({ engine = engine, books = books, regions = regions,
    postcard = PassPostcard.new(), tint = love.graphics.newShader(TINT), flat = love.graphics.newShader(FLAT) },
    PassPages)
end

local function options(ink, shade, small)
  return { colors = { fg = ink, shadow = shade or NONE, bg = NONE }, font = small and "small" or nil }
end

function PassPages:text(text, x, y, ink, shade, small)
  love.graphics.setColor(1, 1, 1, 1)
  self.engine.Font.draw(text, math.floor(x), y, options(ink, shade, small))
end

function PassPages:width(text, small) return self.engine.Font.measure(text, options(INK, nil, small)) end

function PassPages:textTo(right, text, y, ink, shade)
  self:text(text, right - self:width(text), y, ink, shade)
end

function PassPages:middle(text, x, y, ink, shade, small)
  self:text(text, x - math.floor(self:width(text, small) / 2), y, ink, shade, small)
end

-- A line of the left page: what it is, and how much.
function PassPages:line(label, value, y)
  self:text(label, LEFT.x, y, SOFT, PAPER_SHADE)
  self:textTo(LEFT.right, value, y, INK, SHADE)
end

local function star(x, y, won)
  for row, dots in ipairs(STAR) do
    for column = 1, #dots do
      if dots:sub(column, column) == "y" then
        love.graphics.setColor(won and color("e8a020") or EMPTY)
        love.graphics.rectangle("fill", x + column - 1, y + row - 1, 1, 1)
      end
    end
  end
end

-- `image` in one colour.
function PassPages:shape(image, quad, x, y, ink)
  love.graphics.setShader(self.flat)
  love.graphics.setColor(ink)
  love.graphics.draw(image, quad, x, y)
  love.graphics.setShader()
end

-- One badge, or its place, inside a ring or on a small disc.
function PassPages:badge(region, number, x, y)
  local look, quad, isClose = LOOKS[region.id], region.quads[number], self.regions == THREE
  love.graphics.setColor(look.ink[1], look.ink[2], look.ink[3], isClose and 0.14 or 0.45)
  love.graphics.circle(isClose and "fill" or "line", x + 8 + (isClose and 0 or 0.5), y + 8 + (isClose and 0 or 0.5),
    isClose and 9 or 11)
  if not region.badges[number] then return self:shape(region.image, quad, x, y, EMPTY) end
  self:shape(region.image, quad, x + 1, y + 1, { 0, 0, 0, 0.35 })
  love.graphics.setShader(look.badges and self.tint or nil)
  love.graphics.setColor(look.badges and color(look.badges[number]) or { 1, 1, 1, 1 })
  love.graphics.draw(region.image, quad, x, y)
  love.graphics.setShader()
end

-- A region's name between its two stars, the League's and the Pokedex's, and
-- its eight badges.
function PassPages:region(region, y)
  self:middle(region.name, 178, y, LOOKS[region.id].ink, PAPER_SHADE)
  star(130, y + 5, region.league)
  star(219, y + 5, region.dex)
  for number = 1, 8 do
    self:badge(region, number, 128 + (number - 1) % 4 * SLOT, y + 19 + math.floor((number - 1) / 4) * 24)
  end
end

-- The same in a third of the page: the name and the stars beside the badges.
function PassPages:closeRegion(region, y)
  self:middle(region.name, 139, y + 8, LOOKS[region.id].ink, PAPER_SHADE, true)
  star(130, y + 25, region.league)
  star(141, y + 25, region.dex)
  local room = ROOM[THREE]
  for number = 1, 8 do
    self:badge(region, number, 156 + (number - 1) % 4 * room.badge, y + 3 + math.floor((number - 1) / 4) * room.line)
  end
end

-- A light that goes over the photo now and then, as on real ones.
local function shine(time)
  local since = time % SHINE.every
  if since > SHINE.lasts then return end
  local x = PHOTO.x - 40 + since / SHINE.lasts * (PHOTO.width + 60)
  for row = 0, PHOTO.height - 5 do
    local from = math.max(PHOTO.x + 2, math.floor(x + row / 2))
    local to = math.min(PHOTO.x + PHOTO.width - 2, math.floor(x + row / 2) + 9)
    love.graphics.setColor(1, 1, 1, 0.45)
    if to > from then love.graphics.rectangle("fill", from, PHOTO.y + 2 + row, to - from, 1) end
  end
end

function PassPages:photo(picture, time)
  if picture then
    local width, height = PHOTO.width - 4, PHOTO.height - 4
    self.crop = self.crop or love.graphics.newQuad(7, 0, width, height, 64, 64)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(picture, self.crop, PHOTO.x + 2, PHOTO.y + 2)
  end
  shine(time)
end

-- The line machines read, with as much of the name as fits.
function PassPages:code(facts)
  local fill = CODE_FILL
  local last = fill .. fill .. facts.id .. fill .. fill .. "KH"
  local name = facts.name
  while name ~= "" and self:width("P" .. fill .. name .. last, true) > CODE_WIDTH do
    name = name:gsub(LAST_LETTER, "")
  end
  return "P" .. fill .. name .. last
end

function PassPages:front(facts, time)
  self:middle("TRAINER PASS", LEFT.middle, 9, RED, PAPER_SHADE)
  self:line("NAME", facts.name, 27)
  self:photo(facts.picture, time)
  for row, pair in ipairs({ { "IDNo.", facts.id }, { "TIME", facts.time } }) do
    local y = 45 + (row - 1) * 28
    self:text(pair[1], 72, y, SOFT, PAPER_SHADE)
    self:text(pair[2], 72, y + 12, INK, SHADE)
  end
  self:line("MONEY", facts.money, 103)
  self:line("POKéDEX", facts.caught, 118)
  self:text(self:code(facts), 11, 136, color("687088"), nil, true)
  local draw, every = self.regions == THREE and self.closeRegion or self.region, ROOM[self.regions].every
  for index, region in ipairs(facts.regions) do draw(self, region, 9 + (index - 1) * every) end
end

-- A League's stamp, a little crooked; only its place until it is won.
function PassPages:stamp(region, x, y)
  local ink, won, radius = LOOKS[region.id].ink, region.league, STAMPS[self.regions].radius
  love.graphics.setColor(ink[1], ink[2], ink[3], won and 0.85 or 0.25)
  love.graphics.circle("line", x, y, radius)
  if not won then return self:middle(region.name, x, y - 7, EMPTY, nil, true) end
  if self.regions == THREE then
    self:middle(region.name, x, y - 11, ink, nil, true)
    star(x - 3, y + 5, true)
    return self:middle(region.league, x, y + 17, ink, nil, true)
  end
  love.graphics.circle("line", x, y, radius - 2)
  self:middle(region.name, x, y - 18, ink, nil, true)
  self:middle("LEAGUE", x, y - 8, ink, nil, true)
  self:middle(region.league, x, y + 2, ink, nil, true)
end

function PassPages:team(facts, time)
  for place, mon in ipairs(facts.team) do
    local icon = self.engine.Pokemon.monIcon(mon)
    if icon then
      local x, y = 129 + (place - 1) % 3 * 33, 24 + math.floor((place - 1) / 3) * 32
      local step = math.floor(time * 4 + place) % 2
      love.graphics.setColor(1, 1, 1, 1)
      love.graphics.draw(icon.image, icon.quads[math.min(step, icon.frames - 1)], x, y)
    end
  end
end

function PassPages:back(facts, time)
  self:middle("JOURNEY", LEFT.middle, 9, RED, PAPER_SHADE)
  for index, region in ipairs(facts.regions) do
    local row = STAMPS[self.regions]
    self:stamp(region, row.x + (index - 1) * row.every, row.y)
  end
  for row, pair in ipairs(facts.journey) do self:line(pair[1], pair[2], 79 + (row - 1) * 16) end
  self:middle("MY TEAM", 178, 9, RED, PAPER_SHADE)
  self:team(facts, time)
  self.postcard:draw(127, 95, time, facts.hour)
end

function PassPages:draw(side, facts, time)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.books[side], 0, 0)
  love.graphics.setLineStyle("rough")
  love.graphics.setLineWidth(1)
  self[side](self, facts, time)
  love.graphics.setColor(1, 1, 1, 1)
end

return PassPages
