-- What the MOVE TUTOR of a house teaches (src/ClerkLessons.lua), on a page of
-- ours with the look of a shop of the POKéPAD (src/PadShopScreen.lua): the
-- moves on the left, those that wait for a badge too, and what each one does
-- on the right.  Who learns it is chosen on the engine's own screen.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local LentClerks = require(folder .. "LentClerks")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBagView = require(folder .. "PadBagView")
local PadFrame = require(folder .. "PadFrame")
local PadShopScreen = require(folder .. "PadShopScreen")
local SummaryMoves = require(folder .. "SummaryMoves")

local LessonPage = {}
LessonPage.__index = LessonPage

local LAYER, FRAME = "across_the_sea_lessons", 1 / 60
local BACK, NEXT = { "B", "Back" }, { { "A", "Next" } }
local FIRST_TM, LAST_TM, PLAIN_DISC = 289, 338, 310 -- no TM of the game's is of type BUG
local WAITS = "That one is not for beginners. Win %s more in one region first!"
local NOBODY = "There is nobody in your team to teach %s to."

-- `lessons`: src/ClerkLessons.lua; `badges()`: the most of one region;
-- `categories`: src/MoveCategory.lua.
function LessonPage.new(engine, lessons, badges, categories)
  local self = setmetatable({ engine = engine, lessons = lessons, badges = badges, arrows = HeldArrows.new(),
    talk = PadBagTalk.new(engine), facts = SummaryMoves.new(engine, categories) }, LessonPage)
  self.frame = PadFrame.new(engine.Font, nil, function(share) engine.Renderer.battleDim = share end)
  self.screen = PadShopScreen.new(self.frame, engine, categories)
  self.layer = {
    draw = function() if self.isOpen then self.screen:draw(self:view()) end end,
    update = function(dt) self.frame:tick(dt or FRAME) end,
    handleInput = function(input) if self.isOpen then self:handleInput(input) end end,
  }
  return self
end

function LessonPage:open(session, done)
  self.session, self.done, self.isOpen, self.said = session, done, true, nil
  self.cursor, self.above, self.isStill = 1, 0, true
  self.list, self.won = self.lessons:all(), self.badges()
  self.discs = self.discs or self:findDiscs()
  self.frame:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function LessonPage:close()
  local done = self.done
  self.isOpen, self.done = false, nil
  self.engine.Stack.pop(LAYER)
  done()
end

function LessonPage:sound(name) self.engine.Kit.playSe(name or "SE_SELECT") end

-- A TM of each type, for its picture.
function LessonPage:findDiscs()
  local pokemon, out = self.engine.Pokemon, {}
  for item = FIRST_TM, LAST_TM do
    local rec = pokemon.battleMove(pokemon.moveFromTmItem(item)) or {}
    local kind = tonumber(rec.type) or 0
    out[kind] = out[kind] or item
  end
  return out
end

function LessonPage:isReady(lesson) return lesson.badges <= self.won end

-- How many of the team could be taught.
function LessonPage:pupils(lesson)
  local learn, count = self.engine.MoveLearn, 0
  for _, mon in ipairs(self.session.party) do
    if learn.canMonLearnTutorMove(mon, lesson.number) == learn.CAN_LEARN_MOVE then count = count + 1 end
  end
  return count
end

function LessonPage:refuse(text)
  self:sound("SE_FAILURE")
  self.said = { text = text }
end

function LessonPage:teach(lesson)
  self:sound()
  self.isStill = true
  self.engine.PartyMenu.show(self.session.party, nil, { mode = "move_tutor", tutor = lesson.number,
    session = self.session, onClose = function() self.frame:open() end })
end

function LessonPage:choose()
  local lesson = self.list[self.cursor]
  if not lesson then
    self:sound()
    return self:close()
  end
  if not self:isReady(lesson) then
    return self:refuse(WAITS:format(LentClerks.count(lesson.badges - self.won)))
  end
  if self:pupils(lesson) == 0 then return self:refuse(NOBODY:format(self.facts:move(lesson.move).name)) end
  self:teach(lesson)
end

function LessonPage:hear(input)
  if not (input:wasPressed("a") or input:wasPressed("b")) then return end
  self:sound()
  self.said = nil
end

-- The button that ended what was said before does not choose the first move.
function LessonPage:handleInput(input)
  self.isStill = self.isStill and input:isDown("a")
  if self.isStill then return end
  if self.said then return self:hear(input) end
  self.arrows:tick(FRAME)
  local by = self.arrows:asked(input)
  if by then
    self:sound()
    self.cursor = (self.cursor - 1 + by) % (#self.list + 1) + 1
  elseif input:wasPressed("a") then
    self:choose()
  elseif input:wasPressed("b") then
    self:sound()
    self:close()
  end
end

function LessonPage:row(lesson)
  if not lesson then return { name = self.talk:words("gText_Cancel2"), isWay = true } end
  local name = self.engine.Pokemon.moveName(lesson.move)
  if self:isReady(lesson) then return { name = name } end
  return { name = name, price = LentClerks.count(lesson.badges), isDear = true, isFar = true }
end

function LessonPage:rows()
  local out = {}
  for i = self.above + 1, math.min(self.above + PadBagView.ROWS, #self.list + 1) do
    out[#out + 1] = self:row(self.list[i])
  end
  return out
end

function LessonPage:card(lesson)
  if not lesson then return { icon = self.engine.BagChrome.returnIconIndex(), text = "Back to the house." } end
  local move = self.facts:move(lesson.move)
  return { icon = self.discs[move.type] or PLAIN_DISC, points = tostring(move.most), move = move, text = move.words,
    label = "CAN LEARN", owned = tostring(self:pupils(lesson)) }
end

function LessonPage:keys(lesson)
  if self.said then return NEXT end
  if not lesson then return { { "A", "Back" } } end
  return { { "A", self:isReady(lesson) and "Teach" or "Ask" }, BACK }
end

-- Where a shop has the money, how many there are to teach.
function LessonPage:ready()
  local count = 0
  for _, lesson in ipairs(self.list) do count = count + (self:isReady(lesson) and 1 or 0) end
  return count .. " of " .. #self.list
end

function LessonPage:view()
  local lesson, count = self.list[self.cursor], #self.list + 1
  self.above = PadBagView.above(self.above, self.cursor, count)
  return { title = "MOVE TUTOR", money = self:ready(), rows = self:rows(), count = count, above = self.above,
    cursor = self.cursor - self.above, card = self:card(lesson), keys = self:keys(lesson), said = self.said }
end

return LessonPage
