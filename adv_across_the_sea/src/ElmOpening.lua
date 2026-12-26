-- The opening of a story that begins in Johto: Professor Elm on New Bark's
-- shore.  It goes step by step as Professor Birch's does in Emerald
-- (ui/game3/rse/birch_speech.lua), with other words, another POKéMON and
-- pictures of our own, and ends in the player's bedroom.
local folder = (...):gsub("[^.]+$", "")
local ElmPicture = require(folder .. "ElmPicture")
local ElmWords = require(folder .. "ElmWords")
local Pixels = require(folder .. "Pixels")
local SceneryNewBark = require(folder .. "SceneryNewBark")

local ElmOpening = {}

local MARILL = 183
local SONG = "MUS_GSC_ROUTE38"
local SHEET = "data/generated/gba/pokemon/front_anim/%d.rgba" -- two pictures, one under the other
local SIZE = 64
local WIDE, HIGH = 300, 160 -- of the shore; the view begins at its right end
local MARGIN = WIDE - 240
local BALL = 16
local BOX = { left = 2, top = 15, width = 27, height = 4 }
-- Where each one is seen from where Birch and his are, and their feet.
local PLACES = {
  birch = { dx = 8, dy = -2, feet = 106, wide = 20 }, lotad = { dx = -10, dy = -7, feet = 88, wide = 16 },
  brendan = { dx = 0, dy = 0, feet = 91, wide = 20 }, may = { dx = 0, dy = 0, feet = 91, wide = 20 },
}
local ORDER = { "birch", "lotad", "brendan", "may" }

local shore, elm

-- Elm from head to foot, which is also his picture where a region is chosen.
function ElmOpening.picture()
  elm = elm or Pixels.image(#ElmPicture.rows[1], #ElmPicture.rows, function(pixels)
    pixels:stamp(ElmPicture.rows, ElmPicture.colors, 0, 0)
  end)
  return elm
end

ElmOpening.FEET = #ElmPicture.rows

local function drawShore(speech)
  shore = shore or Pixels.image(WIDE, HIGH, SceneryNewBark)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(shore, -MARGIN - speech.main.bg1hofs, 0)
end

local function shown(speech, sprite)
  if sprite.invisible or not sprite.img then return 0 end
  return sprite.blend and speech.bld.eva / 16 or 1
end

local function drawShadows(speech)
  for _, who in ipairs(ORDER) do
    local sprite, place = speech.sprites[who], PLACES[who]
    local scale = sprite.scale or 1
    love.graphics.setColor(20 / 255, 70 / 255, 50 / 255, 0.35 * shown(speech, sprite))
    love.graphics.ellipse("fill", sprite.x + place.dx, place.feet, place.wide * scale, 4 * scale)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

local function drawWords(kit, speech)
  if speech.showDialogue then
    kit.birchDialogueFrame(BOX.left, BOX.top, BOX.width, BOX.height)
    local x, y = BOX.left * 8, BOX.top * 8
    if speech.printer then
      speech.printer:draw(x, y + 1, { colors = kit.messageColors(), clip = { x, y, BOX.width * 8, BOX.height * 8 } })
    end
  end
  if speech.yesNo then speech.yesNo:draw() end
end

-- The colour everything goes to while the scene fades, and how much of it.
local function fadeOf(kit, speech)
  local amount, color = kit.fadeY(speech.pal, 16)
  return amount > 0 and amount / 16 or nil, color and { color[1] / 31, color[2] / 31, color[3] / 31 }
end

local function drawSprite(kit, speech, who)
  local sprite, place = speech.sprites[who], PLACES[who]
  local alpha = shown(speech, sprite)
  if alpha == 0 then return end
  local wide, high = sprite.img:getDimensions()
  if who ~= "birch" then wide, high = SIZE, SIZE end
  local frame = high * ((sprite.frame or 0) + 1) <= sprite.img:getHeight() and sprite.frame or 0
  local quad = love.graphics.newQuad(0, frame * high, wide, high, sprite.img:getDimensions())
  local amount, color = fadeOf(kit, speech)
  if who == "lotad" and speech.monBlend > 0 and not amount then
    amount, color = speech.monBlend / 16, speech:ballColor()
  end
  local scale = sprite.scale or 1
  kit.drawTinted(sprite.img, quad, math.floor(sprite.x + sprite.x2 + place.dx),
    math.floor(sprite.y + sprite.y2 + place.dy), amount, color, alpha, scale * (sprite.sx or 1),
    scale * (sprite.sy or 1), wide / 2, high / 2)
end

local function drawBall(kit, speech)
  local ball = speech.ball
  if not ball or ball.invisible or not ball.img then return end
  local quad = love.graphics.newQuad(0, (ball.frame or 0) * BALL, BALL, BALL, ball.img:getDimensions())
  local amount, color = fadeOf(kit, speech)
  kit.drawTinted(ball.img, quad, ball.x - BALL / 2, ball.y - BALL / 2, amount, color)
end

local function draw(engine, speech)
  local kit = engine.Kit
  love.graphics.clear(0, 0, 0, 1)
  if speech.bgVisible then
    drawShore(speech)
    drawShadows(speech)
  end
  drawWords(kit, speech)
  kit.drawFade(speech.pal, 0)
  for _, who in ipairs(ORDER) do drawSprite(kit, speech, who) end
  drawBall(kit, speech)
  engine.BallOpen.draw()
end

local function wear(engine, speech)
  speech.sprites.birch.img = ElmOpening.picture()
  local front = engine.Pokemon.frontPic(MARILL)
  speech.sprites.lotad.img = engine.Kit.rgbaImage(SHEET:format(MARILL), SIZE, SIZE * 2) or front and front.image
  speech.lotadSpecies = MARILL
end

local function speak(engine, speech)
  local kit = engine.Kit
  function speech:print(name, onPause)
    self.printer = kit.printer(ElmWords.of(name, engine.TextIR) or name, { speed = self.textSpeed,
      ctx = { playerName = self.playerName, playerGender = self.gender }, textSpeedOption = self.textSpeedOption,
      onPause = onPause })
  end
  function speech.onEvent(name)
    if name == "mus_route122" then engine.Audio.playSong(kit.song(SONG), { restart = true }) end
  end
end

-- `speech`: a new one of Birch's.  `begins`: where the player is after it
-- (src/Johto.lua).
function ElmOpening.new(engine, speech, begins)
  wear(engine, speech)
  speak(engine, speech)
  local drawOwn, update = speech.draw, speech.update
  function speech:draw()
    if self.naming then return drawOwn(self) end
    draw(engine, self)
  end
  function speech:update(...)
    local result = update(self, ...)
    if type(result) == "table" and result.action == "new_game" then
      result.start, result.fieldCallback = begins, nil
    end
    return result
  end
  return speech
end

return ElmOpening
