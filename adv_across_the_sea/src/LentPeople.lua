-- People of Johto who are already in the player's own games: KOGA, BRUNO and
-- LANCE in FireRed, and the odd tree of Route 36 in Emerald.  Nothing of them
-- is here, only whose sheet is read (src/JohtoCast.lua).  FireRed's three only
-- stand, so the steps of who walks are made of how they stand.
local LentPeople = {}

local WIDTH, HEIGHT, FRAMES = 16, 32, 9
local PIXEL = 4
local LINE, FRAME = WIDTH * PIXEL, WIDTH * HEIGHT * PIXEL
local EMPTY, BLACK = ("\0"):rep(PIXEL), "\0\0\0\255"
local HALF = WIDTH / 2
local LIFT = 2 -- lines that a raised foot is off the ground

-- After the three that stand: which of them each step is made of, and the foot
-- in the air; from the side the body only goes down.
local STEPS = { { 1, "left" }, { 1, "right" }, { 2, "left" }, { 2, "right" }, { 3 }, { 3 } }

local function pixel(line, x) return line:sub(x * PIXEL + 1, (x + 1) * PIXEL) end

-- Half of a line, `inside` the foot in the air, changed by `change(pixel)`.
local function halfChanged(line, foot, change)
  local out = {}
  for x = 0, WIDTH - 1 do
    local isFoot = (x < HALF) == (foot == "left")
    out[x + 1] = isFoot and change(pixel(line, x)) or pixel(line, x)
  end
  return table.concat(out)
end

local function outlined(one) return one == EMPTY and EMPTY or BLACK end
local function nothing() return EMPTY end

-- One line lower than standing, with a foot up.
local function step(standing, foot)
  local lines = { EMPTY:rep(WIDTH) }
  for y = 0, HEIGHT - 2 do lines[y + 2] = standing:sub(y * LINE + 1, (y + 1) * LINE) end
  if foot then
    local sole = HEIGHT - LIFT
    lines[sole] = halfChanged(lines[sole], foot, outlined)
    for y = sole + 1, HEIGHT do lines[y] = halfChanged(lines[y], foot, nothing) end
  end
  return table.concat(lines)
end

-- The nine frames of `who`, from the sheet of theirs in the player's game.
function LentPeople.walk(who, sheet)
  if not who.strides then return sheet:sub(1, FRAME * FRAMES) end
  local out = { sheet:sub(1, FRAME * 3) }
  for i, one in ipairs(STEPS) do
    out[i + 1] = step(sheet:sub((one[1] - 1) * FRAME + 1, one[1] * FRAME), one[2])
  end
  return table.concat(out)
end

return LentPeople
