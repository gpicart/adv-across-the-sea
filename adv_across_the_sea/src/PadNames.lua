-- The keyboard for names, inside the POKéPAD (docs/dev/ui-plan.md).  The
-- engine's goes on underneath: it knows the letters, where the cursor is and
-- what each button does; only its drawing is ours, and L and R, which turn to
-- the letters beside.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadNamesScreen = require(folder .. "PadNamesScreen")
local PadPieces = require(folder .. "PadPieces")

local PadNames = {}
PadNames.__index = PadNames

local LAYER = "naming"
local TURNS = { l = -1, r = 1 }
local FRAME = 1 / 60
local KINDS = { PLAYER = "YOUR NAME", RIVAL = "RIVAL", BOX = "BOX NAME", CAUGHT_MON = "NICKNAME",
  NICKNAME = "NICKNAME", WALDA = "SECRET WORDS" }
local MONS = { CAUGHT_MON = true, NICKNAME = true }
local SIGNS = { [0] = "♂", [1] = "♀", male = "♂", female = "♀", M = "♂", F = "♀" }

function PadNames.new(engine, darken, isOn)
  local frame = PadFrame.new(engine.Font, nil, darken)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn,
    screen = PadNamesScreen.new(engine, frame, PadPieces.new(engine.Font)) }, PadNames)
end

-- The map, or the battle, is seen round the cover.  An opening (`hold`) has
-- none, and the sea is painted behind it.
local function hasMap(state) return not state.hold end

-- The engine draws this screen twice, once for being on top and once more;
-- half dark twice is too dark.
function PadNames:drawOnce(naming)
  local top = self.engine.Stack.top()
  if not top or top.id ~= LAYER then return end
  top.mod = setmetatable({ draw = function() end }, { __index = naming })
  top.fullscreen = nil
end

-- To the letters beside: the engine's own turn, which only goes forward.
function PadNames.turn(state, input, handleInput)
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) then
      handleInput({ wasPressed = function(_, key) return key == "select" end, isDown = function() return false end })
      if state.swapT then state.swapTo = (state.page - 1 + by) % #state.pages + 1 end
      return true
    end
  end
end

-- What src/PadNamesScreen.lua draws.
function PadNames.view(state)
  local page = state.pages[state.page]
  local row = page.rows[state.row] or {}
  local isBeside = state.col > #row
  return {
    title = not state.title:find("^%s*$") and state.title or nil, kind = KINDS[state.template] or "NAME",
    name = state.name, most = state.maxLen, pages = state.pages, page = state.page, to = state.swapTo,
    turned = state.swapT and state.swapT / 128 or 0, row = not isBeside and state.row or nil, column = state.col,
    button = isBeside and state.btn or nil, sign = MONS[state.template] and SIGNS[state.monGender] or nil,
    said = state.pcPages and state.pcPages[state.pcPage] or nil, state = state,
    hasMap = hasMap(state),
  }
end

function PadNames:install()
  local naming = self.engine.Naming
  local open, update, draw, handleInput = naming.open, naming.update, naming.draw, naming.handleInput
  function naming.open(...)
    local state = open(...)
    self.isOurs = self.isOn() and state.pages ~= nil
    if self.isOurs then
      self.frame:open()
      if hasMap(state) then self:drawOnce(naming) end
    end
    return state
  end
  function naming.update(dt, ...)
    self.frame:tick(dt or FRAME)
    return update(dt, ...)
  end
  function naming.handleInput(input, ...)
    local state = naming._state
    local canTurn = self.isOurs and state and input and not (state.finished or state.pcPages or state.swapT)
    if canTurn and PadNames.turn(state, input, handleInput) then return end
    return handleInput(input, ...)
  end
  function naming.draw(...)
    if not (self.isOurs and naming.openFlag and naming._state) then return draw(...) end
    self.screen:draw(PadNames.view(naming._state))
  end
end

return PadNames
