-- Paints the screen of the PC: a monitor, once for each thing it shows, put
-- together from src/PcPictures.lua and the drawings the POKéPAD has already.
local folder = (...):gsub("[^.]+$", "")
local OptionIcons = require(folder .. "OptionIcons")
local PadIcons = require(folder .. "PadIcons")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")
local PcPictures = require(folder .. "PcPictures")

local PcPainter = {}

PcPainter.SIZE = { width = 86, height = 79 }
local GLASS = { x = 6, y = 6, width = 74, height = 52 }
local CASE = { outline = "24223a", body = "ccd4e6", light = "f4f6fc", shade = "98a4c4", dark = "6c7498",
  rim = "343c5c" }
local FOOT = { neck = { x = 34, width = 18 }, plate = { x = 22, width = 42 } }
local LAMP, SCREW = "78f078", "f86050"

-- What is on the screen for each row, by { drawing, x, y }, the ones behind
-- first.  What is in the crate goes between its back and its front.
local BACK, FRONT = { "crate_back", 12, 16 }, { "crate_front", 12, 25 }
PcPainter.SCENES = {
  storage = { BACK, { "ball", 9, 8 }, { "ball", 37, 8 }, { "ball", 23, 4 }, FRONT },
  player = { { "letter", 38, 25 }, { "bag", 14, 11 } },
  hall = { { "trophy", 19, 8 }, { "star", 5, 12 }, { "star", 57, 12 } },
  items = { { "crate_back", 12, 16 }, { "potion", 19, 3 }, { "ball", 32, 5 }, FRONT },
  mailbox = { { "mailbox", 15, 2 } },
  decoration = { { "plant", 17, 2 } },
  hire = { { "clerk", 16, 6 } },
  off = { { "power", 15, 4 } },
  take_item = { BACK, { "potion", 20, 1 }, { "up", 44, 2 }, FRONT },
  store_item = { BACK, { "potion", 20, 1 }, { "down", 44, 2 }, FRONT },
  toss_item = { { "bin", 20, 18 }, { "potion", 18, -5 }, { "down", 42, 0 } },
  take_mon = { BACK, { "ball", 15, 0 }, { "up", 44, 2 }, FRONT },
  store_mon = { BACK, { "ball", 15, 0 }, { "down", 44, 2 }, FRONT },
  move_mon = { { "left", 4, 18 }, { "ball", 23, 11 }, { "right", 52, 18 } },
  move_item = { { "left", 4, 18 }, { "potion", 26, 12 }, { "right", 52, 18 } },
}

local function drawing(name) return PcPictures[name] or PadIcons[name] or OptionIcons[name] end

local round = PadPainter.round

local function case(on)
  local width = PcPainter.SIZE.width
  local neck, plate = FOOT.neck, FOOT.plate
  on:rect(CASE.outline, neck.x - 1, 66, neck.width + 2, 9)
  on:rect(CASE.dark, neck.x, 66, neck.width, 8)
  on:rect(CASE.shade, neck.x + 2, 69, 4, 5)
  round(on, CASE.outline, plate.x, 72, plate.width, 7, 3)
  round(on, CASE.body, plate.x + 1, 73, plate.width - 2, 5, 2)
  on:rect(CASE.light, plate.x + 3, 73, plate.width - 6, 1)
  round(on, CASE.outline, 0, 0, width, 69, 7)
  round(on, CASE.shade, 1, 1, width - 2, 67, 6)
  round(on, CASE.body, 1, 1, width - 2, 65, 6)
  on:rect(CASE.light, 6, 1, width - 12, 1)
  on:rect(CASE.light, 1, 6, 1, 54)
  on:rect(LAMP, width - 12, 62, 3, 2)
  on:rect(SCREW, width - 18, 62, 3, 2)
  for x = 10, 26, 4 do on:rect(CASE.dark, x, 61, 2, 4) end
end

-- Light of the row's colour, with a shine across it as on glass.
local function glass(color)
  local on = PassPainter.new(GLASS.width, GLASS.height)
  local bands = {}
  for step = 0, 5 do bands[step + 1] = PadPainter.shaded(color, 0.74 + step * 0.08, step * 5) end
  on:bands(bands, 0, GLASS.height)
  for y = 0, GLASS.height - 1 do
    local x = GLASS.width - 12 - math.floor(y / 2)
    on:rect(PadPainter.shaded(color, 1.1, 18), x, y, 5, 1)
    on:rect(PadPainter.shaded(color, 1.1, 18), x + 9, y, 2, 1)
  end
  on:rect(PadPainter.shaded(color, 0.6), 0, GLASS.height - 7, GLASS.width, 7)
  on:rect(PadPainter.shaded(color, 0.8), 0, GLASS.height - 7, GLASS.width, 1)
  return on
end

-- A scene alone, with nothing behind it.
function PcPainter.scene(name)
  local on = PassPainter.new(GLASS.width, GLASS.height)
  for _, thing in ipairs(PcPainter.SCENES[name]) do PadPainter.stamp(on, drawing(thing[1]), thing[2], thing[3]) end
  return on:image()
end

-- `name` is one of SCENES, or nil for a row of another mod.
function PcPainter.monitor(name, color)
  local on, screen = PassPainter.new(PcPainter.SIZE.width, PcPainter.SIZE.height), glass(color)
  for _, thing in ipairs(PcPainter.SCENES[name] or { { "card", 23, 11 } }) do
    PadPainter.stamp(screen, drawing(thing[1]), thing[2], thing[3])
  end
  case(on)
  on:rect(CASE.rim, GLASS.x - 1, GLASS.y - 1, GLASS.width + 2, GLASS.height + 2)
  on.data:paste(screen.data, GLASS.x, GLASS.y, 0, 0, GLASS.width, GLASS.height)
  return on:image()
end

return PcPainter
