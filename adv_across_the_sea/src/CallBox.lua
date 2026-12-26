-- A call, as Crystal has them: it rings, and whoever calls talks in a box;
-- there is nothing to answer.  Emerald's calls come through here too.
--
-- The engine's window (rse/pokenav/call_window.lua) stays the one that is on
-- the screens' pile, so whatever waits for it to close goes on as it was;
-- what it does at each frame and how it looks are ours.
local folder = (...):gsub("[^.]+$", "")
local CallPainter = require(folder .. "CallPainter")
local CallWords = require(folder .. "CallWords")

local CallBox = {}
CallBox.__index = CallBox

local SPEED = 9 -- pixels a frame, up and down
local RING, RINGS, SHAKE = 72, 2, 22 -- frames of each ring, how many, and how long the tab shakes in one
local DOT, BLINK = 12, 8 -- frames of each dot, and of each step of the mark
local CLOSED = 8 -- the last of the engine's own states: it closes the window

function CallBox.new(engine)
  return setmetatable({ engine = engine, painter = CallPainter.new(engine.Font) }, CallBox)
end

local function answered(input)
  return input.new and (input.new.a or input.new.b)
end

-- What Emerald is about to say: a text of a script, or a trainer's, which
-- `message` picks.
function CallBox:said(call)
  if call.text then return call.text.ir, call.text.ctx end
  local own = call.message()
  local rom = self.engine.RomText
  return rom.translate(rom.ir(own.key), own.ctx, own.key), own.ctx
end

-- The words are picked before the first ring, since the tab has the name in
-- them.  `opts.name` is who calls, when it is known.
function CallBox:prepare(call, opts)
  local ir, ctx = self:said(call)
  local words, name = CallWords.read(ir)
  call.words, call.ctx = words, ctx
  call.name = opts.name or name or self:trainerName(call)
  call.phase, call.clock, call.drop = "rise", 0, CallPainter.HEIGHT
end

-- Emerald's trainers do not always begin with their name.
function CallBox:trainerName(call)
  local match = self.engine.MatchCall
  local trainer = call.message and match.lastCall and match.lastCall.trainerId
  return trainer and match.trainerName(call.session, match.matchCallId(trainer)) or nil
end

-- What each part of a call does in a frame; it gives the next one, if any.
local PHASES = {}

function PHASES.rise(_, call)
  call.drop = math.max(0, call.drop - SPEED)
  if call.drop == 0 then return "ring" end
end

function PHASES:ring(call, input)
  if call.clock > 1 and answered(input) then return "talk" end
  if call.clock == RING * RINGS then return "talk" end
  if call.clock == RING then self.engine.Kit.playSe("SE_POKENAV_CALL") end
end

function PHASES:talk(call, input)
  local kit, options = self.engine.Kit, self.engine.Options
  if not call.printer then
    call.printer = kit.printer(call.words, { ctx = call.ctx,
      speed = kit.textSpeedDelay(options.textSpeed(call.session)) })
  elseif call.printer:isActive() then
    call.printer:run(input)
  elseif answered(input) then
    kit.playSe("SE_POKENAV_HANG_UP")
    return "fall"
  end
end

function PHASES.fall(_, call)
  call.drop = call.drop + SPEED
  if call.drop >= CallPainter.HEIGHT then return "over" end
end

function CallBox:frame(call, input)
  call.clock = call.clock + 1
  local after = PHASES[call.phase](self, call, input)
  if after then call.phase, call.clock = after, 0 end
end

local function waits(printer)
  return not printer:isActive() or printer.state == "clear" or printer.state == "scroll_start"
end

function CallBox:draw(call)
  local rings, view = call.phase == "ring", { name = call.name, drop = call.drop, sway = 0, printer = call.printer }
  if rings and call.clock % RING < SHAKE then view.sway = math.floor(call.clock / 2) % 2 * 2 - 1 end
  if call.phase == "rise" then view.dots = 0 end
  if rings then view.dots = math.floor(call.clock / DOT) % (CallPainter.DOTS + 1) end
  if call.phase == "talk" and call.printer and waits(call.printer) then
    view.prompt = math.floor(call.clock / BLINK) % 2
  end
  self.painter:draw(view)
end

-- A call of our own: { session, name, text = { ir, ctx }, onDone }.
function CallBox:start(opts) return self.engine.CallWindow.start(opts) end

-- `onStart()`: told of every call, whoever makes it.
function CallBox:install(onStart)
  local window = self.engine.CallWindow
  local start, frame = window.start, window.frame
  function window.start(opts)
    local call = start(opts)
    self:prepare(call, opts)
    onStart()
    return call
  end
  function window.frame(call, input)
    self:frame(call, input)
    if call.phase ~= "over" then return end
    call.state = CLOSED
    frame(call, input)
  end
  function window.draw(call)
    if call then self:draw(call) end
  end
end

return CallBox
