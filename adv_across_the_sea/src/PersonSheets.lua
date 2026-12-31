-- People drawn here a pixel at a time, as files of the engine's cache: the
-- picture in battle and the sheet of their steps, under a number of their own.
-- One is { number, width, front = { x, y, rows, colors }, views, colors }:
-- `views` stand from the front, from behind and from the side.  One with
-- `back`, { frames, colors }, is the picture of somebody who battles beside
-- the player, and nothing else.
local folder = (...):gsub("[^.]+$", "")
local Pixels = require(folder .. "Pixels")
local Strides = require(folder .. "Strides")

local PersonSheets = {}

local FRONT, HEIGHT, FRAMES = 64, 32, 9
local LIKE = "data/generated/gba/ow/7.meta" -- a common man of Emerald's
local EMPTY = "\0\0\0\0"

local function paint(width, height, draw)
  local canvas, out = {}, {}
  draw(Pixels.new(width, height, function(x, y, rgb)
    canvas[y * width + x] = string.char(rgb[1], rgb[2], rgb[3], 255)
  end))
  for at = 0, width * height - 1 do out[at + 1] = canvas[at] or EMPTY end
  return table.concat(out)
end

function PersonSheets.front(person)
  local art = person.front
  return paint(FRONT, FRONT, function(pixels) pixels:stamp(art.rows, art.colors or person.colors, art.x, art.y) end)
end

-- The nine frames, one under the other: the three that stand, and the steps.
function PersonSheets.walk(person)
  return Strides.of(paint(person.width, HEIGHT * #person.views, function(pixels)
    for i, rows in ipairs(person.views) do pixels:stamp(rows, person.colors, 0, i * HEIGHT - 1 - #rows) end
  end), person.width)
end

-- The frames of a back, one under the other.
function PersonSheets.back(person)
  local art = person.back
  return paint(FRONT, FRONT * #art.frames, function(pixels)
    for i, frame in ipairs(art.frames) do pixels:stamp(frame.rows, art.colors, 0, (i - 1) * FRONT + frame.y) end
  end)
end

local function meta(person, owExtract, like)
  local sheet = assert(owExtract.decodeMeta(like))
  sheet.graphicsId, sheet.width, sheet.height, sheet.frameCount = person.number, person.width, HEIGHT, FRAMES
  return owExtract.encodeMeta(sheet)
end

-- What makes each file of a person, by how its name ends.
local function filesOf(person, owExtract)
  if person.back then
    return { ["/trainers/back_" .. person.number .. ".rgba"] = function() return PersonSheets.back(person) end }
  end
  local ow, battle = "/ow/" .. person.number, "/trainers/front/" .. person.number .. ".rgba"
  return {
    [battle] = function() return PersonSheets.front(person) end,
    [ow .. ".rgba"] = function() return PersonSheets.walk(person) end,
    [ow .. ".meta"] = function(readOther) return meta(person, owExtract, readOther(LIKE)) end,
  }
end

function PersonSheets.install(cache, owExtract, people)
  local read, exists, spec = cache.read, cache.exists, cache.assetWorkerSpec
  local files, numbers, made = {}, {}, {}
  for _, person in ipairs(people) do
    numbers[person.number] = true
    for ending, make in pairs(filesOf(person, owExtract)) do files[ending] = make end
  end
  local function maker(rel)
    return files[rel:match("/ow/[^/]+$") or rel:match("/trainers/front/[^/]+$") or rel:match("/trainers/back_[^/]+$")]
  end
  function cache.read(own, rel)
    local make = maker(rel)
    if not make then return read(own, rel) end
    made[rel] = made[rel] or make(function(other) return read(own, other) end)
    return made[rel]
  end
  function cache.exists(own, rel) return maker(rel) ~= nil or exists(own, rel) end
  -- Painted on the main thread: the engine's worker only knows files.
  function cache.assetWorkerSpec(own, root, kind, key)
    if numbers[tonumber(key)] then return nil end
    return spec(own, root, kind, key)
  end
end

return PersonSheets
