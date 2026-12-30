-- What a radio needs: the glass of its studios with its light, the table with
-- the microphones, what plays and what sounds, the records, and the shutter
-- that closes the way up.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StudioGear = {}

local CELL = 16
local INK, WHITE, CREAM, STEEL, MAPLE = T.INK, T.WHITE, T.CREAM, T.STEEL, T.MAPLE
local GLASS, GOLD, ROSE, NIGHT, LAMPS = T.GLASS, T.GOLD, T.ROSE, T.NIGHT, T.LAMPS
local TINTS = { ROSE[2], LAMPS[4], GOLD[2], T.BLUE[4], T.LEAF[2], { 239, 148, 90 }, CREAM[1], T.TEAL[2] }

local function pane(c, x, y, w, h)
  c:box(GLASS[3], x, y, w, h)
  c:box(GLASS[2], x, y, w, 3)
  for i = 0, h - 2 do
    for _, at in ipairs({ 5, 6, 9 }) do
      local column = at + h - 4 - i
      if column >= 0 and column < w then c:dot(at == 9 and GLASS[2] or GLASS[1], x + column, y + i) end
    end
  end
  c:box(GLASS[4], x, y + h - 1, w, 1)
end

-- The red light: somebody speaks.
local function onAir(c, x, y)
  c:box(INK, x, y, 31, 11)
  c:box({ 181, 49, 66 }, x + 1, y + 1, 29, 9)
  c:box(LAMPS[1], x + 2, y + 2, 27, 7)
  c:box({ 255, 156, 132 }, x + 2, y + 2, 27, 1)
  T.write(c, "ON AIR", WHITE, x + 4, y + 3)
end

-- `wide` cells of glass, with a panel of cloth under it.
local function glass(wide)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    c:box(INK, 0, 2, w, 30)
    c:box(CREAM[1], 0, 3, w, 2)
    c:box(CREAM[3], 0, 5, w, 1)
    for x = 0, w - 1, CELL * 2 do pane(c, x + 2, 8, CELL * 2 - 4, 14) end
    c:box(CREAM[2], 0, 23, w, 1)
    for x = 0, w - 1 do
      c:box(x % 4 == 0 and T.BLUE[5] or T.BLUE[4], x, 25, 1, 5)
    end
    c:box(MAPLE[2], 0, 30, w, 1)
    onAir(c, math.floor(w / 2) - 15, 0)
  end)
end

-- A wall as high as a person's chest between two rooms, `high` cells long.
local function screenWall(high)
  return Picture.draw(CELL, high * CELL, function(c)
    c:box(T.SHADOW, 12, 4, 2, high * CELL - 4)
    c:box(INK, 4, 0, 8, high * CELL)
    c:box(CREAM[1], 5, 1, 4, high * CELL - 2)
    c:box(CREAM[2], 9, 1, 1, high * CELL - 2)
    c:box(CREAM[3], 10, 1, 1, high * CELL - 2)
    for y = 12, high * CELL - 1, 16 do c:box(CREAM[3], 5, y, 5, 1) end
    c:box(INK, 4, high * CELL - 9, 8, 1)
    c:box(T.BLUE[4], 5, high * CELL - 8, 6, 7)
    c:box(T.BLUE[3], 5, high * CELL - 8, 1, 7)
  end)
end

-- A tower with two tapes and the lights of how loud it sounds.
local function rack()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 0, 1, 16, 29)
    T.round(c, { STEEL[3], STEEL[4], STEEL[5] }, 0, 0, 16, 31)
    c:box(CREAM[2], 2, 3, 12, 9)
    for _, x in ipairs({ 5, 11 }) do T.disc(c, { NIGHT[1], NIGHT[2] }, x, 7, 2, 2) c:dot(CREAM[1], x, 7) end
    c:box(NIGHT[3], 2, 14, 12, 8)
    for i, high in ipairs({ 3, 6, 5, 2, 4, 6 }) do
      for line = 1, high do
        c:dot(line > 5 and LAMPS[1] or line > 3 and LAMPS[2] or LAMPS[3], 1 + i * 2, 21 - line)
      end
    end
    for i = 0, 3 do c:box(i % 2 == 0 and STEEL[1] or GOLD[2], 3 + i * 3, 25, 2, 2) end
    c:box(NIGHT[2], 2, 29, 12, 1)
  end)
end

local function microphone(c, x, y, tones)
  c:box(INK, x + 3, y + 8, 2, 9)
  c:box(INK, x, y + 16, 8, 2)
  c:box(STEEL[2], x + 1, y + 16, 6, 1)
  T.round(c, tones, x, y, 8, 10)
  c:box(tones[1], x + 2, y + 2, 2, 2)
  c:box(tones[3], x + 1, y + 6, 6, 1)
end

local function mixer(c, x, y)
  T.round(c, { STEEL[2], STEEL[4], STEEL[5] }, x, y, 26, 14)
  for i = 0, 6 do
    local at = x + 3 + i * 3
    c:box(NIGHT[2], at, y + 5, 1, 7)
    c:box(i % 3 == 1 and ROSE[1] or CREAM[1], at - 1, y + 6 + (i * 3) % 5, 3, 1)
    c:dot(LAMPS[i % 4 + 1], at, y + 2)
  end
end

-- Where they talk, two cells by two, and a little over what is behind it.
local function studioTable()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    T.shadow(c, 0, 9, 32, 37)
    T.round(c, MAPLE, 0, 8, 32, 32)
    c:box(CREAM[1], 2, 10, 28, 1)
    c:box(INK, 0, 38, 32, 9)
    c:box(MAPLE[4], 1, 38, 30, 8)
    c:box(MAPLE[3], 1, 39, 30, 1)
    c:box(MAPLE[3], 5, 41, 9, 4) c:box(MAPLE[3], 18, 41, 9, 4)
    microphone(c, 3, 2, { ROSE[1], ROSE[2], ROSE[3] })
    microphone(c, 20, 2, { T.BLUE[3], T.BLUE[4], T.BLUE[5] })
    c:box(CREAM[3], 13, 13, 6, 7) c:box(WHITE, 12, 12, 6, 7)
    c:box(STEEL[3], 13, 14, 4, 1) c:box(STEEL[3], 13, 16, 3, 1)
    mixer(c, 3, 23)
  end)
end

local function speaker()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 1, 2, 14, 28)
    T.round(c, T.WALNUT, 1, 1, 14, 30)
    c:box(NIGHT[2], 3, 4, 10, 24)
    T.disc(c, { STEEL[3], STEEL[4], STEEL[5] }, 8, 8, 3, 3)
    c:box(CREAM[1], 7, 7, 2, 2)
    T.disc(c, { STEEL[3], STEEL[4], STEEL[5] }, 8, 19, 4, 5)
    T.disc(c, { NIGHT[1], NIGHT[3] }, 8, 19, 2, 3)
    c:box(GOLD[2], 6, 26, 4, 1)
  end)
end

local function sleeves(c, x, y, seed)
  local at = x
  while at < x + 12 do
    local number = math.floor(c.chance(at, y, seed) * #TINTS) + 1
    local short = c.chance(at, y, seed + 1) > 0.7 and 1 or 0
    c:box(TINTS[number], at, y + short, 1, 8 - short)
    c:box(T.shade(TINTS[number], 0.72), at + 1, y + short, 1, 8 - short)
    at = at + 2
  end
end

-- Records up to the wall, `wide` cells of them; some are seen from the front.
local function records(wide)
  return Picture.draw(wide * CELL, CELL * 2 + 10, function(c)
    T.shadow(c, 0, 0, wide * CELL, 40)
    for cell = 0, wide - 1 do
      local left = cell * CELL
      c:box(INK, left, 0, CELL, 41)
      c:box(MAPLE[1], left, 1, CELL, 2)
      c:box(MAPLE[3], left, 3, CELL, 37)
      for shelf = 0, 2 do
        local y = 5 + shelf * 11
        c:box(NIGHT[2], left + 2, y, 12, 9)
        c:box(MAPLE[1], left + 1, y + 9, 14, 1)
        if (cell + shelf) % 3 == 1 then
          T.disc(c, { NIGHT[1], NIGHT[2], NIGHT[3] }, left + 9, y + 4, 4, 4)
          c:box(TINTS[cell + shelf + 1], left + 2, y + 1, 7, 8)
          c:box(CREAM[1], left + 4, y + 3, 3, 3)
          c:dot(GOLD[1], left + 11, y + 4)
        else
          sleeves(c, left + 2, y + 1, cell * 3 + shelf)
        end
      end
      c:box(MAPLE[4], left + 1, 38, 14, 2)
    end
    c:box(INK, 0, 0, 1, 41) c:box(INK, wide * CELL - 1, 0, 1, 41)
  end)
end

-- Lines of warning, aslant.
local function stripes(c, x, y, w, h)
  for line = 0, h - 1 do
    for column = 0, w - 1 do
      c:dot((column + line) % 8 < 4 and GOLD[2] or NIGHT[2], x + column, y + line)
    end
  end
end

-- The box where a shutter rolls up, seen from above, from the wall behind it
-- to its front.
local function shutterTop(c, y, h)
  c:box(INK, 2, y, 12, h)
  c:box(STEEL[1], 3, y + 1, 10, h - 1)
  c:box(STEEL[2], 4, y + 2, 9, h - 2)
  c:box(STEEL[4], 12, y + 1, 1, h - 1)
  c:box(INK, 5, y + 3, 6, h - 5)
  stripes(c, 5, y + 4, 6, h - 7)
end

-- Its front, down to the floor: the end of the box with a red light, the
-- slats between their two rails, and the bar they end in.
local function shutterFront(c, y, h)
  local foot = y + h - 1
  c:box(INK, 1, y, 14, h)
  c:box(STEEL[2], 2, y + 1, 12, 6)
  c:box(STEEL[1], 2, y + 1, 12, 1)
  c:box(STEEL[4], 2, y + 6, 12, 1)
  c:box(INK, 6, y + 2, 4, 4)
  c:box(LAMPS[1], 7, y + 3, 2, 2)
  c:dot(WHITE, 7, y + 3)
  for line = y + 8, foot - 6 do
    local at = (line - y) % 4
    c:box(at == 0 and STEEL[1] or at == 3 and STEEL[5] or STEEL[at + 1], 4, line, 8, 1)
  end
  c:box(STEEL[2], 2, y + 8, 1, h - 9)
  c:box(STEEL[4], 13, y + 8, 1, h - 9)
  stripes(c, 4, foot - 4, 8, 4)
end

-- The shutter across the way up, seen along it: as high as the wall behind it,
-- from which it comes, and over the three cells to the wall in front.
local SHUTTER_TOP, SHUTTER_FRONT, SHUTTER_END = 12, 58, 80
local function shutter()
  return Picture.draw(CELL, CELL * 5, function(c)
    c:box(T.SHADOW, 14, CELL * 2, 2, CELL * 3)
    shutterTop(c, SHUTTER_TOP, SHUTTER_FRONT - SHUTTER_TOP)
    shutterFront(c, SHUTTER_FRONT, SHUTTER_END - SHUTTER_FRONT)
  end)
end

-- Where the CARD KEY goes.
local function slot()
  return Picture.draw(CELL, CELL, function(c)
    T.round(c, STEEL, 3, 1, 10, 14)
    c:box(NIGHT[2], 5, 3, 6, 4)
    c:box(LAMPS[1], 6, 4, 4, 1)
    c:box(INK, 5, 9, 6, 1)
    c:box(GOLD[2], 5, 11, 2, 2) c:box(LAMPS[3], 9, 11, 2, 2)
  end)
end

local function solids(high, first, row)
  local out = {}
  for line = 1, high do out[line] = line < first and "" or row end
  return out
end

-- `pieces`: those of src/Furniture.lua.
function StudioGear.add(pieces)
  for name, wide in pairs({ airGlass = 4, longAirGlass = 8 }) do
    pieces[name] = { draw = function() return glass(wide) end, high = 2, solid = solids(2, 1, ("#"):rep(wide)) }
  end
  for name, wide in pairs({ recordWall2 = 2, recordWall3 = 3 }) do
    pieces[name] = { draw = function() return records(wide) end, high = 3, solid = solids(3, 3, ("#"):rep(wide)) }
  end
  pieces.chestWall = { draw = function() return screenWall(5) end, high = 5, flat = true }
  pieces.tapeTower = { draw = rack, high = 2, solid = { ".", "#" } }
  pieces.airTable = { draw = studioTable, high = 3, solid = solids(3, 2, "##") }
  pieces.bigSpeaker = { draw = speaker, high = 2, solid = { ".", "#" } }
  pieces.steelShutter = { draw = shutter, high = 5, solid = { ".", ".", "#", "#", "#" } }
  pieces.keySlot = { draw = slot, high = 1, flat = true }
  return pieces
end

return StudioGear
