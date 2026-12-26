-- Up and down on a list, or the four arrows, which go on while they are held.
local HeldArrows = {}
HeldArrows.__index = HeldArrows

local STEPS = { up = -1, down = 1 }
local WAIT, REPEAT = 0.35, 0.08 -- seconds until a held button goes on, and between its steps

-- `steps`: what each button is, up and down unless told.
function HeldArrows.new(steps) return setmetatable({ held = 0, steps = steps or STEPS }, HeldArrows) end

-- `input`, as if `button` alone had been pressed.
function HeldArrows.pressing(input, button)
  return { wasPressed = function(_, key) return key == button end,
    isDown = function(_, key) return input:isDown(key) end }
end

function HeldArrows:tick(dt) self.held = self.held + dt end

-- How many rows to go, and whether it is because the button is held; or nil.
function HeldArrows:asked(input)
  local isHeld = false
  for button, by in pairs(self.steps) do
    if input:wasPressed(button) then
      self.held = 0
      return by, false
    end
    isHeld = isHeld or input:isDown(button)
    if input:isDown(button) and self.held > WAIT then
      self.held = self.held - REPEAT
      return by, true
    end
  end
  if not isHeld then self.held = 0 end
end

return HeldArrows
