-- The steps of who is only drawn standing: from the front and from behind a
-- foot goes up, and from the side both open.  Walking, everybody is one line
-- lower than standing.
local Strides = {}

local HEIGHT, PIXEL = 32, 4
local EMPTY, BLACK = ("\0"):rep(PIXEL), "\0\0\0\255"
local LIFT = 2 -- lines that a raised foot is off the ground
local OPEN = 2 -- pixels that each foot goes to its side

-- After the three that stand: which of them each step is made of, and the foot
-- in the air; from the side, none.
local STEPS = { { 1, "left" }, { 1, "right" }, { 2, "left" }, { 2, "right" }, { 3 }, { 3 } }

local function pixel(line, x)
  if x < 0 or x * PIXEL >= #line then return EMPTY end
  return line:sub(x * PIXEL + 1, (x + 1) * PIXEL)
end

-- A line with each of its pixels as `change(x, pixel)` says.
local function changed(line, change)
  local out = {}
  for x = 0, #line / PIXEL - 1 do out[x + 1] = change(x, pixel(line, x)) end
  return table.concat(out)
end

-- With the foot of one half of the picture in the air.
local function raise(lines, foot)
  local sole = HEIGHT - LIFT
  for y = sole, HEIGHT do
    local half = #lines[y] / PIXEL / 2
    lines[y] = changed(lines[y], function(x, one)
      if (x < half) ~= (foot == "left") then return one end
      return y == sole and one ~= EMPTY and BLACK or EMPTY
    end)
  end
end

-- With one foot ahead and the other behind.
local function open(lines)
  for y = HEIGHT - LIFT + 1, HEIGHT do
    local line = lines[y]
    lines[y] = changed(line, function(x)
      local ahead = pixel(line, x + OPEN)
      return ahead ~= EMPTY and ahead or pixel(line, x - OPEN)
    end)
  end
end

local function step(standing, foot)
  local length = #standing / HEIGHT
  local lines = { EMPTY:rep(length / PIXEL) }
  for y = 0, HEIGHT - 2 do lines[y + 2] = standing:sub(y * length + 1, (y + 1) * length) end
  if foot then raise(lines, foot) else open(lines) end
  return table.concat(lines)
end

-- The nine frames of a sheet `width` pixels wide, from its first three.
function Strides.of(sheet, width)
  local frame = width * HEIGHT * PIXEL
  local out = { sheet:sub(1, frame * 3) }
  for i, one in ipairs(STEPS) do
    out[i + 1] = step(sheet:sub((one[1] - 1) * frame + 1, one[1] * frame), one[2])
  end
  return table.concat(out)
end

return Strides
