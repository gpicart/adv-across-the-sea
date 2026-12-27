-- WHO'S THAT POKéMON?, BILL's program on Kanto's RADIO: a cry a day and three
-- names.  Each third right answer has a prize, which he sends to the player's
-- PC: the storage is his.  Pure Lua but for what `engine` is asked.
local folder = (...):gsub("[^.]+$", "")
local RadioDays = require(folder .. "RadioDays")

local RadioQuiz = {}
RadioQuiz.__index = RadioQuiz

local KANTOS, CHOICES = 151, 3 -- the POKéMON he asks about, and the names he gives
RadioQuiz.EACH = 3 -- how many right answers a prize takes
-- One after another, and round again.
RadioQuiz.PRIZES = {
  { name = "a RARE CANDY", item = "ITEM_RARE_CANDY" }, { name = "a PP UP", item = "ITEM_PP_UP" },
  { name = "a MOON STONE", item = "ITEM_MOON_STONE" }, { name = "a NUGGET", item = "ITEM_NUGGET" },
  { name = "a SUN STONE", item = "ITEM_SUN_STONE" },
}

local LEFT = { [1] = "Two more, and I'll send you a prize!", [2] = "One more, and I'll send you a prize!" }

-- `region`: Johto's, which keeps the two numbers; `days`: src/RadioDays.lua's.
function RadioQuiz.new(region, engine, days)
  return setmetatable({ region = region, engine = engine, days = days }, RadioQuiz)
end

function RadioQuiz:var(name, value)
  local flags, store, id = self.engine.Flags, self.engine.Space.store, self.region.vars + self.region.story.vars[name]
  if value then return flags.setVar(store, nil, id, value) end
  return flags.getVar(store, nil, id)
end

function RadioQuiz:isDone() return self:var("QUIZ_DAY") == self.days:day() end

-- Today's three, and which of them cries: the same ones whenever it is heard.
function RadioQuiz:today()
  local day, out, taken, try = self.days:day(), {}, {}, 0
  while #out < CHOICES do
    try = try + 1
    local species = RadioDays.mix(day, try) % KANTOS + 1
    if not taken[species] then out[#out + 1], taken[species] = species, true end
  end
  return out, math.floor(RadioDays.mix(day, 0) / 100) % CHOICES + 1
end

-- What so many right answers are worth.
function RadioQuiz.prize(right)
  return RadioQuiz.PRIZES[(right / RadioQuiz.EACH - 1) % #RadioQuiz.PRIZES + 1]
end

-- Whether there was room for it.
function RadioQuiz:send(prize)
  local engine = self.engine
  local item = engine.Constants.of(engine.GameVersion.get()).items.byName[prize.item]
  return engine.Storage.addPcItem(engine.Runtime.getSession(), item, 1) == true
end

-- What a right answer is worth, told by BILL.
function RadioQuiz:reward()
  local right = self:var("QUIZ_RIGHT") + 1
  local left = LEFT[right % RadioQuiz.EACH]
  if left then
    self:var("QUIZ_RIGHT", right)
    return { left }
  end
  local prize = RadioQuiz.prize(right)
  if not self:send(prize) then
    return { "BILL: I wanted to send you a prize, but your PC is full!", "Make some room, and win it tomorrow!" }
  end
  self:var("QUIZ_RIGHT", right)
  return { ("BILL: That's %d right! You've won %s!"):format(right, prize.name),
    "It's in your PC already, with your items. I look after those machines, you know!" }
end

-- `choice`: of the three; the answer and what BILL says to it.
function RadioQuiz:answer(choice)
  local names, which = self:today()
  local species = names[which]
  local name = self.engine.Pokemon.name(species)
  self:var("QUIZ_DAY", self.days:day())
  if choice ~= which then return species, { ("BILL: Too bad! It was %s."):format(name), "Listen again tomorrow!" } end
  local out = { ("BILL: Yes! It's %s!"):format(name) }
  for _, words in ipairs(self:reward()) do out[#out + 1] = words end
  return species, out
end

function RadioQuiz:names()
  local out = {}
  for i, species in ipairs((self:today())) do out[i] = self.engine.Pokemon.name(species) end
  return out
end

function RadioQuiz:cry()
  local species, which = self:today()
  self.engine.Audio.playCry(species[which])
end

-- For TODAY; `known()`: whether the player can hear it.
function RadioQuiz:event(known)
  return { region = "kanto", name = "WHO'S THAT?", icon = "microphone", known = known,
    hint = "BILL's program, on 12.5 of the RADIO.",
    state = function()
      if self:isDone() then return { status = "Done", done = true } end
      return { status = ("%d of %d"):format(self:var("QUIZ_RIGHT") % RadioQuiz.EACH, RadioQuiz.EACH) }
    end }
end

return RadioQuiz
