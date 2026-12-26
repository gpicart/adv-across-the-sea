-- The bag, inside the POKéPAD (docs/dev/screens-plan.md).  The engine's bag
-- goes on underneath: what A does, what can be tossed and what it says are its
-- own; only the drawing is ours.  What it does that this mod does not know is
-- drawn whole by Emerald's.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadBagKeys = require(folder .. "PadBagKeys")
local PadBagScreen = require(folder .. "PadBagScreen")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBagView = require(folder .. "PadBagView")

local PadBag = {}
PadBag.__index = PadBag

local LAYER = "bag"
local FRAME = 1 / 60
local WALKS = { list = true, move = true }
local LAST_STEP = 15 -- of the engine's way out, which darkens Emerald's screen

function PadBag.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, view = PadBagView.new(engine),
    arrows = HeldArrows.new(), screen = PadBagScreen.new(frame, engine) }, PadBag)
end

-- Everywhere the engine opens its bag, but in a place it did not have when
-- this was written.
function PadBag:suits(options)
  return self.isOn() and PadBagKeys.hasPlace(options)
end

-- The map is seen round the cover, as round every page of the POKéPAD.
function PadBag:opened()
  local stack = self.engine.Stack
  local layer = stack.top()
  if layer and layer.id == LAYER then layer.fullscreen = nil end
  if not self.engine.StartList.open then self.frame:open() end
end

function PadBag:shows(menu) return self.isOurs and PadBagKeys.knows(menu) end

function PadBag:draw(menu)
  if not menu.open then return end
  local view = self.view:of(menu)
  self.engine.BagSkin._st.scroll[menu.pocketIdx] = view.above
  self.screen:draw(view)
end

-- `input`, as if `button` alone had been pressed.
local function pressing(input, button)
  return { wasPressed = function(_, key) return key == button end,
    isDown = function(_, key) return input:isDown(key) end }
end

-- The list goes on while up or down is held, as if it were pressed again.
-- YES and NO are side by side here; for the engine one is over the other.
function PadBag:translated(menu, input)
  self.arrows:tick(FRAME)
  local by, isHeld = self.arrows:asked(input)
  if isHeld and WALKS[menu.mode] then return pressing(input, by > 0 and "down" or "up") end
  local answer = PadBagTalk.answer(menu)
  if answer == 1 and input:wasPressed("right") then return pressing(input, "down") end
  if answer == 2 and input:wasPressed("left") then return pressing(input, "up") end
  return input
end

-- The engine darkens the screen when the bag opens, closes and gives way to
-- another; a page of the POKéPAD is just turned.
function PadBag:step(menu, input, handle)
  self.frame:tick(FRAME)
  if menu._pokedude then return handle(input, menu) end -- a lesson, which goes by the frame
  menu._open = nil
  handle(self:translated(menu, input), menu)
  if menu._exit then menu._exit.k = LAST_STEP end
  local fade = self.engine.Fade
  if not menu.open and fade.active and fade.mode == fade.MODE.FROM_BLACK and not fade.doneCb then fade.clear() end
end

function PadBag:install()
  local menu, skin = self.engine.BagMenu, self.engine.BagSkin
  local show, draw, handle, shown = menu.show, skin.draw, skin.handleInput, skin.MAX_SHOWN
  function menu.show(bag, options, ...)
    self.isOurs = self:suits(options or {})
    skin.MAX_SHOWN = self.isOurs and PadBagView.ROWS or shown
    show(bag, options, ...)
    if self.isOurs then self:opened() end
  end
  function skin.draw(given)
    if self:shows(given or menu) then return self:draw(given or menu) end
    return draw(given)
  end
  function skin.handleInput(input, given)
    if self.isOurs then return self:step(given or menu, input, handle) end
    return handle(input, given)
  end
end

return PadBag
