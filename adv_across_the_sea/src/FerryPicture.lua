-- FerryArt.lua as files of the engine's cache, under numbers of its own: one
-- for each distance to its cell.
local folder = (...):gsub("[^.]+$", "")
local FerryArt = require(folder .. "FerryArt")
local Pixels = require(folder .. "Pixels")

local FerryPicture = {}

FerryPicture.NUMBER, FerryPicture.MOORED = 19901, 19902 -- after the mapmaker's (MapmakerPictures.lua)
local WIDTH, HEIGHT = 32, 64
local BELOW = 24 -- its own cell: the map ends sooner than the ship
-- Between two cells: its own and the next, or the two past the water by a pier.
-- One pixel more keeps it off MR. BRINEY's boat, which sails by its side on
-- ROUTE 104.
local RIGHT = { [FerryPicture.NUMBER] = 9, [FerryPicture.MOORED] = 41 }
local LIKE = "data/generated/gba/ow/7.meta" -- any of Emerald's
local EMPTY = "\0\0\0\0"

function FerryPicture.sheet()
  local out = {}
  for at = 1, WIDTH * HEIGHT do out[at] = EMPTY end
  Pixels.new(WIDTH, HEIGHT, function(x, y, rgb)
    out[y * WIDTH + x + 1] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end):stamp(FerryArt.ROWS, FerryArt.COLORS, 0, HEIGHT - #FerryArt.ROWS)
  return table.concat(out)
end

local function meta(owExtract, like, number)
  local sheet = assert(owExtract.decodeMeta(like))
  sheet.graphicsId, sheet.width, sheet.height, sheet.frameCount = number, WIDTH, HEIGHT, 1
  sheet.drawOffX, sheet.drawOffY = RIGHT[number], BELOW
  return owExtract.encodeMeta(sheet)
end

-- The number of ours that a file is for, and its kind; nil for the game's.
local function ours(rel)
  local number, kind = rel:match("/ow/(%d+)%.(%a+)$")
  number = tonumber(number)
  if number and RIGHT[number] and (kind == "rgba" or kind == "meta") then return number, kind end
end

function FerryPicture.install(cache, owExtract)
  local read, exists, spec = cache.read, cache.exists, cache.assetWorkerSpec
  function cache.read(own, rel)
    local number, kind = ours(rel)
    if not number then return read(own, rel) end
    return kind == "rgba" and FerryPicture.sheet() or meta(owExtract, read(own, LIKE), number)
  end
  function cache.exists(own, rel) return ours(rel) ~= nil or exists(own, rel) end
  -- Painted on the main thread: the engine's worker only knows files.
  function cache.assetWorkerSpec(own, root, kind, key)
    if RIGHT[tonumber(key) or 0] then return nil end
    return spec(own, root, kind, key)
  end
end

return FerryPicture
