-- The streets of a big city: dark stones between two kerbs.  They lie on the
-- ground (`flat` in src/MapThings.lua) and take nothing of it.
local folder = (...):gsub("[^.]+$", "")
local Parts = require(folder .. "HouseParts")
local Picture = require(folder .. "Picture")
local Pixels = require(folder .. "Pixels")

local CityStreets = {}

local CELL, KERB = 16, 5
local STONE = { { 181, 165, 148 }, { 165, 148, 132 }, { 148, 132, 123 }, { 123, 107, 107 } }
local EDGE = { { 247, 247, 239 }, { 222, 222, 214 }, { 165, 165, 173 } }

-- Slabs of three sizes, rows of them half a slab from the next.
local function cobbles(c, w, h)
  for line = 0, h - 1 do
    local row = math.floor(line / 8)
    for column = 0, w - 1 do
      local at = column + row % 2 * 8
      local tone = Pixels.chance(math.floor(at / 16), row, 5) > 0.7 and STONE[1] or STONE[2]
      if line % 8 == 7 or at % 16 == 15 then tone = STONE[3] end
      c:dot(tone, column, line)
    end
  end
end

-- A kerb along a side, from cell `from` to cell `to`: `put(along, away, tone)`.
local function kerb(from, to, put)
  for along = from * CELL, to * CELL - 1 do
    for away = 0, KERB - 1 do
      local tone = away == KERB - 1 and STONE[4] or away == KERB - 2 and EDGE[3] or EDGE[along % 8 == 7 and 3 or away < 1 and 1 or 2]
      put(along, away, tone)
    end
  end
end

local PUT = {
  left = function(c) return function(along, away, tone) c:dot(tone, away, along) end end,
  right = function(c, w) return function(along, away, tone) c:dot(tone, w - 1 - away, along) end end,
  top = function(c) return function(along, away, tone) c:dot(tone, along, away) end end,
  bottom = function(c, _, h) return function(along, away, tone) c:dot(tone, along, h - 1 - away) end end,
}

-- A square of lines where two streets meet.
local function meeting(c, y, w)
  c:box(STONE[4], 0, y, w, 1)
  c:box(STONE[4], 0, y + 31, w, 1)
  c:box(STONE[1], 0, y + 1, w, 1)
  c:box(STONE[1], 0, y + 30, w, 1)
end

-- `street`: { across, down, kerbs = { { side, from, to } }, meetings = { row } },
-- all in cells.
function CityStreets.draw(street)
  local w, h = street.across * CELL, street.down * CELL
  return function()
    return Picture.draw(w, h, function(c)
      cobbles(c, w, h)
      for _, row in ipairs(street.kerbs) do kerb(row[2], row[3], PUT[row[1]](c, w, h)) end
      for _, row in ipairs(street.meetings or {}) do meeting(c, row * CELL, w) end
    end)
  end
end

-- A street that lies on the ground, as a row of src/MapThings.lua.
function CityStreets.thing(street)
  return { cells = { street.across, street.down }, high = street.down, flat = true, draw = CityStreets.draw(street) }
end

return CityStreets
