-- Playing the puzzle of a chamber (src/RuinPuzzle.lua): the hand goes from one
-- cell to another, A takes and leaves a piece, and B goes away.  How it looks
-- is in src/RuinPuzzlePicture.lua.
local folder = (...):gsub("[^.]+$", "")
local RuinPuzzle = require(folder .. "RuinPuzzle")
local RuinPuzzlePicture = require(folder .. "RuinPuzzlePicture")

local RuinPuzzleScreen = {}
RuinPuzzleScreen.__index = RuinPuzzleScreen

local LAYER = "across_the_sea_ruins"
local FADE, DONE = 16, 110 -- frames: the picture whole is looked at for a while
local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }

-- `species`: whose picture it is; `puzzle`: one that was left half done.
function RuinPuzzleScreen.new(engine, species, puzzle)
  local pal = engine.PalFade.new()
  pal:beginFade(engine.PalFade.ALL, 0, FADE, 0, engine.PalFade.BLACK)
  return setmetatable({ engine = engine, species = species, puzzle = puzzle, pal = pal, step = engine.Kit.stepper(),
    ticks = 0, shine = 0, picture = RuinPuzzlePicture.new(engine, species) }, RuinPuzzleScreen)
end

function RuinPuzzleScreen:leave(solved)
  self.pal:beginFade(self.engine.PalFade.ALL, 0, 0, FADE, self.engine.PalFade.BLACK)
  self.answer = { solved = solved }
end

function RuinPuzzleScreen:touch()
  if not self.puzzle:touch() then return end
  self.engine.Kit.playSe("SE_SELECT")
  if not self.puzzle:isDone() then return end
  self.shine = 1
  self.engine.Audio.playCry(self.species)
end

function RuinPuzzleScreen:keys(new)
  if new.a then return self:touch() end
  if new.b or new.start then return self:leave(false) end
  for way, by in pairs(WAYS) do
    if new[way] then return self.puzzle:move(by[1], by[2]) end
  end
end

-- One frame.  { solved } once it is left.
function RuinPuzzleScreen:frame(input)
  self.ticks = self.ticks + 1
  self.pal:updateFade()
  if self.pal:fadeActive() then return nil end
  if self.answer then return self.answer end
  if self.shine == 0 then
    self:keys(input.new)
  else
    self.shine = self.shine + 1
    if self.shine > DONE then self:leave(true) end
  end
  return nil
end

function RuinPuzzleScreen:draw()
  self.picture:draw(self.puzzle, self.ticks, self.shine)
  self.engine.Kit.drawFade(self.pal, 0, 240, 160)
end

-- On top of the map, until it is left: `done(solved)`.
function RuinPuzzleScreen.open(engine, species, puzzle, done)
  local screen, host = RuinPuzzleScreen.new(engine, species, puzzle), {}
  function host.handleInput(input) screen.step:collect(input) end
  function host.update(dt)
    local answer = screen.step:run(dt, function(keys) return screen:frame(keys) end)
    if not answer then return end
    engine.Stack.pop(LAYER)
    done(answer.solved)
  end
  function host.draw() screen:draw() end
  engine.Stack.push(LAYER, host, { hideBelow = true, fullscreen = true })
  return screen
end

RuinPuzzleScreen.puzzle = RuinPuzzle.new
return RuinPuzzleScreen
