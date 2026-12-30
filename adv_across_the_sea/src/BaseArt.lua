-- What the player's homes have that no game does, seen as people of the map:
-- the door of the SECRET BASES' yard with the light that comes in, the mat that
-- leads back, the tree of the HONEY (src/HoneyTree.lua), and the poster and the
-- JUKEBOX (src/ThingArt.lua).
local folder = (...):gsub("[^.]+$", "")
local HoneyTree = require(folder .. "HoneyTree")
local Picture = require(folder .. "Picture")
local ThingArt = require(folder .. "ThingArt")
local YardThings = require(folder .. "YardThings")

local BaseArt = { DOOR = "baseDoor", MAT = { "matLeft", "matRight" }, HONEY_TREE = "honeyTree",
  POSTER = "championPoster", JUKEBOX = "jukebox" }

local FIRST, CELL = 802000, 16 -- our own numbers for pictures, after src/PenArt.lua's
BaseArt.LIGHT = 5 -- pixels of it on the floor

local INK = { k = { 57, 49, 66 }, w = { 239, 198, 132 }, m = { 198, 140, 82 }, d = { 140, 90, 57 },
  s = { 148, 214, 255 }, S = { 214, 239, 255 }, g = { 132, 214, 99 }, G = { 66, 156, 82 }, D = { 33, 99, 66 },
  c = { 255, 239, 181 }, y = { 255, 255, 222 } }
-- Wood with ivy on it, and what is seen behind: sky, trees and a path.
local FRAME = {
  "kkGgkkkkkkkkkkkk",
  "kGggGwwwwwwGgwwk",
  "kmGGmmmmmmgGGgmk",
  "kdDkkkkkkkkkGDdk",
  "kmgksSSSSSSskgmk",
  "kwGksSSSSSsskGmk",
  "kwmksgSSSgsskwmk",
  "kwmkggGsgggGkwmk",
  "kwmkGgGGgGgGkwmk",
  "kwmkGDGGDGGDkwmk",
  "kwmkDgGccGgDkwmk",
  "kwmkggccccggkwmk",
  "kwmkgcccccygkwmk",
  "kwmkccyyyyyckwmk",
  "kwdkcyyyyyyckwdk",
  "kkkkyyyyyyyykkkk",
}
local LIGHT = { "yyyyyyyy", "yyyyyyyy", "yccccccy", ".cccccc.", "..cccc.." }

local function door()
  return Picture.draw(CELL, CELL + BaseArt.LIGHT, function(c)
    c:stamp(FRAME, INK, 0, 0)
    c:stamp(LIGHT, INK, 4, CELL)
  end)
end

-- One cell of the mat, which is two wide.
local function half(number)
  return function()
    local whole, out = YardThings.mat(), { width = CELL, height = CELL, pixels = {} }
    for y = 0, CELL - 1 do
      for x = 0, CELL - 1 do
        out.pixels[y * CELL + x] = whole.pixels[y * whole.width + x + (number - 1) * CELL]
      end
    end
    return out
  end
end

-- `draw(frame)`, from 0, when there are more `frames` than one; `lift`: how much
-- higher it is seen in a shop, for the room it has over it.
local DRAWN = { { name = BaseArt.DOOR, draw = door }, { name = BaseArt.MAT[1], draw = half(1) },
  { name = BaseArt.MAT[2], draw = half(2) }, { name = BaseArt.HONEY_TREE, draw = HoneyTree.draw },
  { name = BaseArt.POSTER, draw = ThingArt.poster },
  { name = BaseArt.JUKEBOX, draw = ThingArt.jukebox, frames = ThingArt.FRAMES, lift = ThingArt.LIFT } }

-- The number of one of them, by name, or nothing.
function BaseArt.numberOf(name)
  for i, row in ipairs(DRAWN) do
    if row.name == name then return FIRST + i end
  end
end

local function put(data, picture, left)
  for at, color in pairs(picture.pixels) do
    local r, g, b = Picture.rgb(color)
    data:setPixel(left + at % picture.width, math.floor(at / picture.width), r / 255, g / 255, b / 255, 1)
  end
end

-- As the engine has those of the map, with a frame alone: which of ours it is
-- goes with `moment()`.
local function spriteOf(row, moment)
  local first, frames, own = row.draw(0), row.frames or 1, {}
  local wide, high = first.width, first.height
  local data = love.image.newImageData(wide * frames, high)
  for frame = 0, frames - 1 do
    put(data, frame == 0 and first or row.draw(frame), frame * wide)
    own[frame] = love.graphics.newQuad(frame * wide, 0, wide, high, wide * frames, high)
  end
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  local quads = setmetatable({}, { __index = function(_, at)
    if at == 0 then return own[moment and moment() or 0] end
  end })
  return { image = image, quads = quads, width = wide, height = high, frameCount = 1, inanimate = true,
    lift = row.lift }
end

-- `engine`: OwSprites and Space; `moments`: by name, which frame of theirs is
-- seen now.
function BaseArt.install(engine, moments)
  local sprites, space, made = engine.OwSprites, engine.Space, {}
  local function own(id) return DRAWN[(tonumber(id) or 0) - FIRST] end
  local function get(id)
    made[id] = made[id] or spriteOf(own(id), moments[own(id).name])
    return made[id]
  end
  for _, name in ipairs({ "get", "peekDraw", "prefetch" }) do
    local original = sprites[name]
    sprites[name] = function(id, ...)
      if own(id) then return get(tonumber(id)) end
      return original(id, ...)
    end
  end
  local resolve = space.resolveObjectGraphicsId
  function space.resolveObjectGraphicsId(object, ...)
    if object and own(object.graphicsId) then return object.graphicsId end
    return resolve(object, ...)
  end
end

return BaseArt
