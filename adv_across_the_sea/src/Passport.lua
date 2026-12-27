-- The trainer card of the whole adventure: a passport with the badges of the
-- the regions (src/PassPages.lua draws it).  Emerald's screen is still the one
-- that opens, takes the buttons and turns; another player's card, in a link,
-- is left as it is.
local folder = (...):gsub("[^.]+$", "")
local BadgePaints = require(folder .. "BadgePaints")
local PassLog = require(folder .. "PassLog")

local Passport = {}
Passport.__index = Passport

local WIDTH, HEIGHT, SPINE = 240, 160, 120
local PAGE = { x = 8, y = 8, width = 112, height = 142 }
local TURNED = 77 -- how far Emerald's card goes before it shows the other side
local BADGE_SHEET = "data/generated/gba/trainer_card/badges.rgba"
local BADGES, BADGE = 8, 16
local LAST_HOUR = 999

-- `own`: log (PassLog.lua), badges (RegionBadges.lua), dex (RegionDex.lua)
-- and, once it is open, johto: its row of PhoneProgress.lua, `chart` of
-- OwnMapRow.lua and `badgeSheet()`.
function Passport.new(engine, rows, own, pages)
  return setmetatable({ engine = engine, rows = rows, own = own, Pages = pages }, Passport)
end

-- FireRed's import keeps the badges as raw pixels, in grey as Emerald's.
local function sheetOf(import)
  local bytes = assert(import:read(BADGE_SHEET), "no badges in the import: import it again")
  local image = love.graphics.newImage(love.image.newImageData(BADGES * BADGE, BADGE, "rgba8", bytes))
  image:setFilter("nearest", "nearest")
  return image
end

-- The regions in the order they are shown, with what never changes.
function Passport:load()
  if self.shown then return end
  local quads, kit = {}, self.engine.Kit
  for number = 1, BADGES do
    quads[number] = love.graphics.newQuad((number - 1) * BADGE, 0, BADGE, BADGE, BADGES * BADGE, BADGE)
  end
  self.shown = {}
  for i, row in ipairs(self.rows) do
    self.shown[i] = { id = row.region.id, name = row.region.name:upper(), row = row, quads = quads,
      image = BadgePaints.paint(row.region.id, sheetOf(row.import)) }
  end
  local johto = self.own.johto
  if johto then
    self.shown[#self.shown + 1] = { id = johto.row.id, name = johto.row.name, own = johto.row, chart = johto.chart,
      quads = quads, image = johto.badgeSheet() }
  end
  self.shown[#self.shown + 1] = { id = PassLog.HOST, name = PassLog.HOST:upper(), quads = quads,
    image = BadgePaints.paint(PassLog.HOST, kit.image(kit.manifest("rse/trainer_card").badges.png)) }
  self.pages = self.Pages.new(self.engine, #self.shown)
end

-- The badges of one, by number, and whether its POKéDEX is complete.
function Passport:earned(region, card, session)
  local own = self.own
  if region.own then
    local held = {}
    for number = 1, BADGES do held[number] = region.own.hasBadge(number) end
    return held, own.dex:isComplete(region.chart, session.dex)
  end
  local badges = region.row and own.badges:held(region.row, self.engine.Space.store) or card.badges
  return badges, own.dex:isComplete(region.row, session.dex)
end

-- `card` is what Emerald gathers for its own.
function Passport:regions(card, session)
  local out = {}
  for i, region in ipairs(self.shown) do
    local badges, isComplete = self:earned(region, card, session)
    out[i] = { id = region.id, name = region.name, image = region.image, quads = region.quads, badges = badges,
      league = self.own.log:league(region.id), dex = isComplete }
  end
  return out
end

function Passport:journey(card, session)
  local frontier = session.frontier or {}
  return {
    { "CROSSINGS", tostring(self.own.log:crossings()) },
    { "TRADES", tostring(card.pokemonTrades) },
    { "LINK", ("W%d L%d"):format(card.linkBattleWins, card.linkBattleLosses) },
    { "BATTLE PTS", tostring(tonumber(frontier.battlePoints) or 0) },
  }
end

function Passport:gather(card, session)
  local kit = self.engine.Kit
  local pics = kit.manifest("rse/trainer_card").pics
  return {
    name = card.playerName, id = ("%05d"):format(card.trainerId), money = "¥" .. card.money,
    time = ("%d:%02d"):format(math.min(LAST_HOUR, card.playTimeHours), card.playTimeMinutes),
    caught = card.hasPokedex and tostring(card.caughtMonsCount) or "-",
    picture = kit.rgbaImage(("data/generated/gba/trainers/front/%d.rgba"):format(
      card.female and pics.female or pics.male), 64, 64),
    regions = self:regions(card, session), journey = self:journey(card, session),
    team = session.party or {}, hour = tonumber(os.date("%H")),
  }
end

-- How far the page is, from 0 to 1, and whether it goes back.
function Passport.turning(side, flip)
  local away = math.min(1, flip.top / TURNED) / 2
  local down = flip.phase == "down"
  return down and away or 1 - away, (side == "front") ~= down
end

-- One side, whole, on a picture of its own.
function Passport:sheet(side)
  self.canvas = self.canvas or {}
  local canvas = self.canvas[side] or love.graphics.newCanvas(WIDTH, HEIGHT)
  canvas:setFilter("nearest", "nearest")
  self.canvas[side] = canvas
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  love.graphics.clear(0, 0, 0, 1)
  self.pages:draw(side, self.facts, self.time)
  love.graphics.pop()
  return canvas
end

local function half(canvas, right)
  love.graphics.draw(canvas, love.graphics.newQuad(right and SPINE or 0, 0, SPINE, HEIGHT, WIDTH, HEIGHT),
    right and SPINE or 0, 0)
end

-- The page in the air, `share` of it from the spine: darker the more it is up.
local function lifted(canvas, right, share)
  local quad = love.graphics.newQuad(right and SPINE or PAGE.x, PAGE.y, PAGE.width, PAGE.height, WIDTH, HEIGHT)
  local light = 0.6 + 0.4 * share
  love.graphics.setColor(light, light, light, 1)
  love.graphics.draw(canvas, quad, right and SPINE or SPINE - PAGE.width * share, PAGE.y, 0, share, 1)
  love.graphics.setColor(1, 1, 1, 1)
end

-- The front's right page goes over and its other face is the back's left one.
function Passport:drawTurning(along, back)
  if back then along = 1 - along end
  local front, rear = self:sheet("front"), self:sheet("back")
  love.graphics.setColor(1, 1, 1, 1)
  half(front, false)
  half(rear, true)
  if along < 0.5 then lifted(front, true, 1 - along * 2) else lifted(rear, false, along * 2 - 1) end
end

function Passport:draw(card)
  local flip = card._flip
  if not flip then return self.pages:draw(card.side, self.facts, self.time) end
  local along, back = Passport.turning(card.side, flip)
  self:drawTurning(along, back)
end

function Passport:install()
  local card, engine = self.engine.TrainerCard, self.engine
  local show, update, draw, close = card.show, card.update, card.draw, card.close
  function card.show(opts)
    show(opts)
    local session = opts and opts.session
    if not (card.open and session and session == engine.Runtime.getSession()) then return end
    self:load()
    self.time, self.facts = 0, self:gather(card._card, session)
  end
  function card.update(dt)
    if self.facts then self.time = self.time + (dt or 1 / 60) end
    return update(dt)
  end
  function card.draw()
    if self.facts and card.open then return self:draw(card) end
    return draw()
  end
  function card.close()
    self.facts = nil
    return close()
  end
end

return Passport
