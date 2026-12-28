-- The RADIO TOWER of Goldenrod City from the street: two storeys of glass with
-- cut corners, one before another, and on top a terrace with the mast and its
-- dishes.  The shape follows HeartGold and SoulSilver's; drawn anew in the flat
-- colours of the city around it.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")

local W, H = 112, 224
local MIDDLE = 56

local INK, GRAY = Parts.INK, Parts.GRAY
local STEEL = { { 206, 222, 239 }, { 156, 181, 214 }, { 115, 140, 181 }, { 82, 99, 148 } }
local GLASS = { { 206, 239, 255 }, { 140, 206, 247 }, { 90, 165, 230 }, { 58, 115, 189 } }
local TEAL = { { 156, 231, 222 }, { 82, 189, 189 }, { 49, 140, 156 }, { 41, 99, 123 } }
local PINK = { { 255, 214, 239 }, { 239, 148, 206 } }
local LIME = { { 206, 255, 173 }, { 123, 222, 107 } }
local GOLD = { { 255, 239, 148 }, { 247, 206, 74 }, { 214, 156, 41 } }
local STONE = { { 239, 239, 247 }, { 206, 206, 222 }, { 173, 173, 198 }, { 132, 132, 165 } }

local function disc(c, tone, x, y, radius)
  for line = -radius, radius do
    local half = math.floor(math.sqrt(radius * radius + radius - line * line))
    c:box(tone, x - half, y + line, half * 2 + 1, 1)
  end
end

-- One sheet of glass, with the sky in it.
local function sheet(c, x, y, w, h, dark)
  c:box(dark and GLASS[4] or GLASS[3], x, y, w, h)
  for line = 0, h - 1 do
    local at = w - 2 - math.floor(line * w / (h + 2))
    c:dot(dark and GLASS[3] or GLASS[1], x + at, y + line)
    c:dot(dark and GLASS[3] or GLASS[2], x + at - 1, y + line)
    c:dot(dark and GLASS[3] or GLASS[2], x + at + 1, y + line)
  end
end

-- How much higher the wall ends at a column, where its corners are cut.
local function lift(tier, column)
  local away = math.max(0, tier.cut - column, column - (tier.w - 1 - tier.cut))
  return math.floor(away * 0.6)
end

-- The wall of a storey: { x, y, w, h, cut, rows, panes }, its corners turned
-- away, `rows` of glass and a green band at its foot.
local function wall(c, tier)
  for column = 0, tier.w - 1 do
    local up = lift(tier, column)
    local left, right = column < tier.cut, column >= tier.w - tier.cut
    local top, foot, x = tier.y - up, tier.y + tier.h - 1 - up, tier.x + column
    c:box(right and STEEL[4] or left and STEEL[2] or STEEL[3], x, top, 1, tier.h)
    c:box(right and STEEL[3] or STEEL[1], x, top, 1, 2)
    c:box(right and TEAL[4] or TEAL[3], x, foot - 6, 1, 5)
    c:box(right and TEAL[3] or TEAL[2], x, foot - 7, 1, 1)
    c:box(INK, x, foot, 1, 1)
    c:box(INK, x, top - 1, 1, 1)
  end
  c:box(INK, tier.x, tier.y - lift(tier, 0), 1, tier.h)
  c:box(INK, tier.x + tier.w - 1, tier.y - lift(tier, 0), 1, tier.h)
end

local function windows(c, tier)
  local wide = tier.w - tier.cut * 2
  local each, high = math.floor(wide / tier.panes), math.floor((tier.h - 14) / tier.rows)
  local first = tier.x + tier.cut + math.floor((wide - each * tier.panes) / 2)
  for row = 0, tier.rows - 1 do
    local y = tier.y + 4 + row * high
    c:box(INK, first - 1, y - 1, each * tier.panes + 1, high)
    for pane = 0, tier.panes - 1 do sheet(c, first + pane * each, y, each - 1, high - 2) end
    c:light("wall", first, y, each * tier.panes - 1, high - 2)
    for _, x in ipairs({ tier.x + 3, tier.x + tier.w - tier.cut + 2 }) do
      local up = math.floor(tier.cut * 0.3)
      c:box(INK, x - 1, y - up - 1, tier.cut - 4, high)
      sheet(c, x, y - up, tier.cut - 6, high - 2, x > MIDDLE)
    end
  end
end

local function storey(c, tier)
  wall(c, tier)
  windows(c, tier)
end

-- What is seen from above of a storey, behind the one on top of it.
local function ledge(c, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(STEEL[1], x + 1, y + 1, w - 2, h - 1)
  c:box(STEEL[2], x + 3, y + 3, w - 6, h - 3)
end

-- A square of light around the terrace, seen from above.
local function ring(c, tones, x, y, w, h)
  c:box(INK, x - 1, y - 1, w + 2, h + 2)
  c:box(tones[2], x, y, w, h)
  c:box(tones[1], x, y, w, 1)
  c:box(tones[1], x, y, 1, h)
  c:box(INK, x + 3, y + 3, w - 6, h - 6)
  c:light("wall", x, y, w, 2)
  c:light("wall", x, y + h - 2, w, 2)
end

local function terrace(c)
  ring(c, LIME, 21, 46, 70, 46)
  for x = 25, 81, 8 do sheet(c, x, 74, 7, 14) end
  c:box(STEEL[4], 25, 50, 62, 23)
  for y = 51, 70, 5 do
    sheet(c, 25, y, 6, 4)
    sheet(c, 81, y, 6, 4, true)
  end
  ring(c, PINK, 34, 44, 44, 30)
  c:box(STONE[3], 38, 48, 36, 22)
  c:box(STONE[4], 38, 48, 36, 3)
  c:box(STONE[4], 65, 51, 9, 19)
end

local function mast(c)
  for column = 0, 17 do
    local tone = column < 4 and TEAL[2] or column < 11 and TEAL[3] or TEAL[4]
    c:box(tone, 47 + column, 26, 1, 40 - math.floor(math.abs(column - 8.5) / 3))
  end
  c:box(INK, 46, 26, 1, 38)
  c:box(INK, 65, 26, 1, 38)
  disc(c, INK, 55, 25, 9)
  c:box(INK, 46, 24, 20, 4)
  disc(c, STEEL[2], 55, 24, 8)
  disc(c, STEEL[3], 55, 25, 5)
  c:box(GLASS[1], 47, 35, 18, 3)
  c:box(GLASS[2], 47, 38, 18, 1)
  c:light("lamps", 47, 35, 18, 4)
  for line = 1, 25 do
    c:box(INK, 53, line, 5, 1)
    c:box(math.floor(line / 5) % 2 == 0 and { 231, 90, 74 } or STONE[1], 54, line, 3, 1)
  end
  c:box(INK, 53, 0, 5, 1)
end

-- A dish that looks to the left or, `right`, the other way.
local function dish(c, x, y, right)
  local way = right and -1 or 1
  c:box(INK, x + way * 3 - 2, y + 4, 5, 8)
  c:box(STONE[4], x + way * 3 - 1, y + 4, 3, 7)
  disc(c, INK, x, y, 8)
  disc(c, STONE[2], x, y, 7)
  disc(c, STONE[3], x + way, y + 1, 5)
  disc(c, STONE[1], x - way * 2, y - 2, 3)
  c:box(INK, x - way, y, 3, 2)
end

-- What the tower sends out: three waves over a point.
local function waves(c, x, y)
  for _, wave in ipairs({ { 12, 10 }, { 8, 6 } }) do
    for angle = 8, 172, 2 do
      for radius = wave[2], wave[1] do
        c:dot(radius == wave[1] and GOLD[1] or GOLD[2], x + 0.5 + math.cos(math.rad(angle)) * radius,
          y + 0.5 - math.sin(math.rad(angle)) * radius)
      end
    end
  end
  disc(c, GOLD[2], x, y, 3)
  c:box(GOLD[1], x - 2, y - 2, 2, 2)
end

-- The way in, between two tubes of light.
local function entrance(c)
  c:box(INK, 38, 134, 36, 88)
  c:box(STEEL[4], 39, 135, 34, 86)
  c:box(STEEL[2], 34, 128, 44, 8)
  c:box(STEEL[1], 34, 128, 44, 2)
  c:box(INK, 33, 127, 46, 1)
  c:box(TEAL[3], 36, 136, 40, 4)
  c:box(INK, 36, 140, 40, 1)
  for _, x in ipairs({ 47, 54, 61 }) do sheet(c, x, 146, 5, 16) end
  waves(c, 56, 183)
  for _, x in ipairs({ 38, 70 }) do
    c:box(INK, x - 1, 141, 6, 82)
    c:box(PINK[2], x, 141, 4, 81)
    c:box(PINK[1], x, 141, 2, 81)
    c:light("light", x, 141, 4, 81)
  end
  c:box(LIME[2], 45, 194, 22, 28)
  c:box(LIME[1], 45, 194, 22, 1)
  c:box(LIME[1], 45, 194, 1, 28)
  c:box(INK, 48, 197, 16, 25)
  c:box(GLASS[2], 49, 198, 6, 24)
  c:box(GLASS[2], 57, 198, 6, 24)
  c:box(GLASS[1], 49, 198, 2, 20)
  c:box(GLASS[1], 57, 198, 2, 20)
  c:light("light", 45, 194, 22, 28)
  c:door("glass", 49, 198, 14, 24)
end

return { draw = function()
  return Picture.draw(W, H, function(c)
    ledge(c, 3, 124, 106, 30)
    storey(c, { x = 14, y = 92, w = 84, h = 46, cut = 10, rows = 2, panes = 8 })
    terrace(c)
    mast(c)
    dish(c, 42, 62)
    dish(c, 71, 56, true)
    storey(c, { x = 2, y = 182, w = 108, h = 40, cut = 14, rows = 2, panes = 8 })
    storey(c, { x = 2, y = 146, w = 108, h = 38, cut = 14, rows = 2, panes = 8 })
    dish(c, 11, 128)
    entrance(c)
    c:box(GRAY, 6, 222, 104, 1)
  end)
end }
