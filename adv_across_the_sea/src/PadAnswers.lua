-- What the screens that OPTIONS opens have in common: YES and NO side by
-- side, where the engine has one over the other, and the map round the cover.
local PadAnswers = {}

local ACROSS = { up = "left", down = "right" }

function PadAnswers.words(engine)
  return { engine.RomText.plain("gText_Yes"), engine.RomText.plain("gText_No") }
end

-- An input where left is up as well, and right is down.
function PadAnswers.sideways(input)
  local out = {}
  function out.wasPressed(_, button)
    return input:wasPressed(button) or ACROSS[button] ~= nil and input:wasPressed(ACROSS[button])
  end
  return setmetatable(out, { __index = input })
end

-- The engine leaves the map out behind a whole screen.
function PadAnswers.showMap(engine, id, isOurs)
  for _, layer in ipairs(engine.Stack._layers) do
    if layer.id == id then layer.fullscreen = not isOurs end
  end
end

return PadAnswers
