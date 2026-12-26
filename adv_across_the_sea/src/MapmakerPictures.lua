-- The mapmaker's pictures (MapmakerArt.lua) as files of the engine's cache:
-- the one in battle and the sheet of his steps, under a number of their own.
local folder = (...):gsub("[^.]+$", "")
local MapmakerArt = require(folder .. "MapmakerArt")
local Pixels = require(folder .. "Pixels")
local Strides = require(folder .. "Strides")

local MapmakerPictures = {}

MapmakerPictures.NUMBER = 19900 -- past the player's painted sheets (CharacterWalk.lua)
local FRONT, WIDTH, HEIGHT, FRAMES = 64, 16, 32, 9
local OW = "/ow/" .. MapmakerPictures.NUMBER
local WALK, META = OW .. ".rgba", OW .. ".meta"
local BATTLE = "/trainers/front/" .. MapmakerPictures.NUMBER .. ".rgba"
local LIKE = "data/generated/gba/ow/7.meta" -- a common man of Emerald's, as wide and as tall
local EMPTY = "\0\0\0\0"

local function paint(width, height, draw)
  local canvas, out = {}, {}
  draw(Pixels.new(width, height, function(x, y, rgb)
    canvas[y * width + x] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end))
  for at = 0, width * height - 1 do out[at + 1] = canvas[at] or EMPTY end
  return table.concat(out)
end

function MapmakerPictures.front()
  local art = MapmakerArt.FRONT
  return paint(FRONT, FRONT, function(pixels) pixels:stamp(art.rows, MapmakerArt.COLORS, art.x, art.y) end)
end

-- His nine frames, one under the other: the three that stand, and the steps.
function MapmakerPictures.walk()
  return Strides.of(paint(WIDTH, HEIGHT * #MapmakerArt.VIEWS, function(pixels)
    for i, rows in ipairs(MapmakerArt.VIEWS) do
      pixels:stamp(rows, MapmakerArt.COLORS, 0, i * HEIGHT - 1 - #rows)
    end
  end), WIDTH)
end

local function meta(owExtract, like)
  local sheet = assert(owExtract.decodeMeta(like))
  sheet.graphicsId, sheet.width, sheet.height, sheet.frameCount =
    MapmakerPictures.NUMBER, WIDTH, HEIGHT, FRAMES
  return owExtract.encodeMeta(sheet)
end

local function endsWith(text, ending) return text:sub(-#ending) == ending end

function MapmakerPictures.install(cache, owExtract)
  local read, exists, spec = cache.read, cache.exists, cache.assetWorkerSpec
  local made = {}
  local function make(own, rel)
    if endsWith(rel, BATTLE) then return MapmakerPictures.front() end
    if endsWith(rel, WALK) then return MapmakerPictures.walk() end
    if endsWith(rel, META) then return meta(owExtract, read(own, LIKE)) end
  end
  function cache.read(own, rel)
    made[rel] = made[rel] or make(own, rel)
    return made[rel] or read(own, rel)
  end
  function cache.exists(own, rel)
    return endsWith(rel, BATTLE) or endsWith(rel, WALK) or endsWith(rel, META) or exists(own, rel)
  end
  -- Painted on the main thread: the engine's worker only knows files.
  function cache.assetWorkerSpec(own, root, kind, key)
    if tonumber(key) == MapmakerPictures.NUMBER then return nil end
    return spec(own, root, kind, key)
  end
end

return MapmakerPictures
