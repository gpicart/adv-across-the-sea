-- Asks which region's three POKéMON are offered: left and right go from one
-- region to another.  It can also ask for one of the three, where nobody
-- holds out a ball.  How it looks is in src/TrioPicture.lua.
local TrioPicture = require((...):gsub("[^.]+$", "") .. "TrioPicture")

local TrioChoice = {}
TrioChoice.__index = TrioChoice

local LAYER = "across_the_sea_trio"
local QUESTION = "Which region's POKéMON?"
local FADE = 16
-- In frames: the regions coming in, one opening, and one POKéMON growing.
local OPENING, TURN, GROWTH = 30, 16, 10
local THREE = 3

-- `trios`: { name, species } in the order they are shown; `species` are
-- three.  `opts`: `cursor`, the trio shown first;
-- `one`, whether one of the three is asked for too.
function TrioChoice.new(trios, engine, opts)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  local cursor, open = opts.cursor or 1, {}
  for i in ipairs(trios) do open[i] = i == cursor and 1 or 0 end
  return setmetatable({ trios = trios, engine = engine, pal = pal, step = engine.Kit.stepper(), cursor = cursor,
    one = opts.one, ticks = 0, opening = 0, open = open, whole = 0, focus = { 0, 0, 0 } }, TrioChoice)
end

function TrioChoice:leave(trio, slot)
  self.engine.Kit.playSe("SE_SELECT")
  self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
  self.answer = { trio = trio, slot = slot }
end

function TrioChoice:move(by)
  local field = self.slot and "slot" or "cursor"
  local to = self[field] + by
  if to < 1 or to > (self.slot and THREE or #self.trios) then return end
  self.engine.Kit.playSe("SE_SELECT")
  self[field] = to
end

function TrioChoice:accept()
  if not self.one then return self:leave(self.cursor) end
  if self.slot then
    self.engine.Audio.playCry(self.trios[self.cursor].species[self.slot])
    return self:leave(self.cursor, self.slot)
  end
  self.engine.Kit.playSe("SE_SELECT")
  self.slot = 1
end

function TrioChoice:cancel()
  if not self.slot then return end
  self.engine.Kit.playSe("SE_SELECT")
  self.slot = nil
end

local function towards(value, target, by)
  if value < target then return math.min(target, value + by) end
  return math.max(target, value - by)
end

function TrioChoice:animate()
  self.ticks = self.ticks + 1
  self.opening = towards(self.opening, 1, 1 / OPENING)
  self.whole = towards(self.whole, self.slot and 1 or 0, 1 / TURN)
  for i in ipairs(self.trios) do self.open[i] = towards(self.open[i], i == self.cursor and 1 or 0, 1 / TURN) end
  for slot = 1, THREE do
    self.focus[slot] = towards(self.focus[slot], slot == self.slot and 1 or 0, 1 / GROWTH)
  end
end

-- One frame.  { trio, slot } once it is chosen, by their place in the lists.
function TrioChoice:frame(input)
  self:animate()
  self.pal:updateFade()
  if self.pal:fadeActive() then return nil end
  if self.answer then return self.answer end
  local new = input.new
  if new.a then self:accept()
  elseif new.b then self:cancel()
  elseif new.left then self:move(-1)
  elseif new.right then self:move(1) end
  return nil
end

function TrioChoice:draw()
  self.question = self.slot and self.engine.Pokemon.name(self.trios[self.cursor].species[self.slot]) .. "?"
    or QUESTION
  TrioPicture.draw(self.engine, self)
  self.engine.Kit.drawFade(self.pal, 0, 240, 160)
end

-- On top of the map, until it is answered: `done(trio, slot)`.
function TrioChoice.open(trios, engine, opts, done)
  local screen = TrioChoice.new(trios, engine, opts)
  local host = {}
  function host.handleInput(input) screen.step:collect(input) end
  function host.update(dt)
    local answer = screen.step:run(dt, function(keys) return screen:frame(keys) end)
    if not answer then return end
    engine.Stack.pop(LAYER)
    done(answer.trio, answer.slot)
  end
  function host.draw() screen:draw() end
  engine.Stack.push(LAYER, host, { hideBelow = true, fullscreen = true })
  return screen
end

return TrioChoice
