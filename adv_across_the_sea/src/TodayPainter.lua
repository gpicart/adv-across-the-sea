-- The still parts of TODAY, painted once: the strip of the week, the tab of a
-- day, the row under the cursor, the regions' marks and the drawings of
-- src/TodayIcons.lua.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local TodayIcons = require(folder .. "TodayIcons")

local TodayPainter = {}

local S, C, round = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.round
-- On the screen: the strip of the days, a tab on it, a row of the list and a
-- region's mark.
TodayPainter.STRIP = { x = S.x, y = S.y + S.top + 2, width = S.width, height = 16 }
TodayPainter.TAB = { x = 16, y = 32, width = 28, height = 18, pitch = 30 }
TodayPainter.ROW = { x = 16, y = 49, width = 203, height = 17, pitch = 16 }
TodayPainter.CHIP = { width = 32, height = 11 }

TodayPainter.REGIONS = {
  kanto = { name = "KANTO", color = "d85444", ink = "ffece0" },
  hoenn = { name = "HOENN", color = "308c68", ink = "e8fcec" },
  johto = { name = "JOHTO", color = "705cbc", ink = "f0eaff" },
}
local PLAIN = "page"
local FADED = 0.55 -- how much of the paper is on the drawing of what is done
local CHECK = { "......1", ".....11", "1...11.", "11.11..", ".111...", "..1...." }

function TodayPainter.strip()
  local size = TodayPainter.STRIP
  local on = PassPainter.new(size.width, size.height + 1)
  on:rect(C.wave, 0, 0, size.width, size.height)
  on:rect(C.rule, 0, size.height, size.width, 1)
  return on:image()
end

-- The tab of the day that is seen, which goes on into the page.
function TodayPainter.tab()
  local size = TodayPainter.TAB
  local on = PassPainter.new(size.width, size.height)
  round(on, C.bronze, 0, 0, size.width, size.height + 4, 3)
  round(on, C.paper, 1, 1, size.width - 2, size.height + 4, 2)
  on:rect(C.brass, 3, 1, size.width - 6, 1)
  return on:image()
end

function TodayPainter.held()
  local size = TodayPainter.ROW
  local on = PassPainter.new(size.width, size.height)
  round(on, C.brown, 0, 0, size.width, size.height, 4)
  round(on, C.bright, 1, 1, size.width - 2, size.height - 2, 3)
  round(on, "fff6d4", 2, 2, size.width - 4, size.height - 4, 2)
  return on:image()
end

function TodayPainter.chip(hex)
  local size = TodayPainter.CHIP
  local on = PassPainter.new(size.width, size.height)
  round(on, hex, 0, 0, size.width, size.height, 3)
  on:rect(PadPainter.shaded(hex, 1, 48), 2, 0, size.width - 4, 1)
  return on:image()
end

function TodayPainter.check()
  local on = PassPainter.new(#CHECK[1], #CHECK)
  for line, row in ipairs(CHECK) do
    for column in row:gmatch("()1") do on:rect("308854", column - 1, line - 1, 1, 1) end
  end
  return on:image()
end

-- A colour with some of the paper's on it.
local function faded(hex)
  local out = {}
  for at = 1, 5, 2 do
    local own, paper = tonumber(hex:sub(at, at + 1), 16), tonumber(C.band:sub(at, at + 1), 16)
    out[#out + 1] = ("%02x"):format(math.floor(own + (paper - own) * FADED))
  end
  return table.concat(out)
end

local function fadedIcon(icon)
  local colors = {}
  for letter, hex in pairs(icon.colors) do colors[letter] = faded(hex) end
  return { colors = colors, rows = icon.rows }
end

local function icons()
  local out = {}
  for name, icon in pairs(TodayIcons) do
    out[name] = { [false] = PadPainter.picture(icon), [true] = PadPainter.picture(fadedIcon(icon)) }
  end
  return setmetatable(out, { __index = function(all) return all[PLAIN] end })
end

function TodayPainter.all()
  local chips = {}
  for id, region in pairs(TodayPainter.REGIONS) do chips[id] = TodayPainter.chip(region.color) end
  return {
    strip = TodayPainter.strip(), tab = TodayPainter.tab(), held = TodayPainter.held(),
    check = TodayPainter.check(), chips = chips, icons = icons(),
  }
end

return TodayPainter
