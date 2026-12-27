-- The big Poké Ball that comes before a battle in a cave, when the trainer's
-- POKéMON is of the player's level or higher.  The engine draws Emerald's
-- transitions a row at a time and takes their pictures as 2^n wide and high,
-- which this one is not: it is 240x160, so the top of the ball was there four
-- times.  Here it is as in the console, 256x256 with nothing in what is over.
local BigBall = {}

local SIZE = 256

local function fits(picture)
  local width, height = picture:getDimensions()
  return width == SIZE and height == SIZE
end

-- `picture` in the corner of a clear one of SIZE x SIZE.  It is asked for in
-- the middle of a drawing, whose state stays as it was.
local function enlarge(picture, graphics)
  local canvas = graphics.newCanvas(SIZE, SIZE, { dpiscale = 1 })
  graphics.push("all")
  graphics.reset()
  graphics.setCanvas(canvas)
  graphics.clear(0, 0, 0, 0)
  graphics.setBlendMode("replace", "premultiplied")
  graphics.draw(picture, 0, 0)
  graphics.pop()
  local whole = graphics.newImage(canvas:newImageData())
  whole:setFilter("nearest", "nearest")
  canvas:release()
  return whole
end

-- `chrome`: the engine's battle_transition_chrome, which may read its
-- pictures again.
function BigBall.install(chrome, graphics)
  local own = chrome.bigPokeball
  local from, whole
  function chrome.bigPokeball()
    local picture = own()
    if not picture or fits(picture) then return picture end
    if picture ~= from then from, whole = picture, enlarge(picture, graphics) end
    return whole
  end
end

return BigBall
