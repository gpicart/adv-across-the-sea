-- How who is in the pen looks: by the small picture of the team's screen,
-- with its two frames, read from the player's own game.  The map has no
-- picture of its own for most of them.
local PenArt = {}

local FIRST, WHO = 801000, "penVisitor" -- our own numbers for pictures, after src/HomeLook.lua's
local FRAMES_A_SECOND = 4

function PenArt.who(spot) return WHO .. spot end

-- The number of who is in a place, by their name; or nothing.
function PenArt.numberOf(name)
  local spot = name:match("^" .. WHO .. "(%d)$")
  return spot and FIRST + tonumber(spot)
end

local function spotOf(id, most)
  local spot = (tonumber(id) or 0) - FIRST
  return spot >= 1 and spot <= most and spot or nil
end

-- As the engine has those of the map, with a frame alone: which one it is goes
-- with the clock.
local function spriteOf(icon, clock)
  local quads = setmetatable({}, { __index = function(_, frame)
    if frame == 0 then return icon.quads[math.floor(clock() * FRAMES_A_SECOND) % icon.frames] end
  end })
  return { image = icon.image, quads = quads, width = icon.w, height = icon.h, frameCount = 1, inanimate = true }
end

-- `species(spot)`: the number of who is there, or nothing; `most`: how many
-- places there are; `clock()`: seconds.
function PenArt.install(engine, most, species, clock)
  local sprites, space, made = engine.OwSprites, engine.Space, {}
  local get, prefetch, peek = sprites.get, sprites.prefetch, sprites.peekDraw
  function sprites.get(id, ...)
    local spot = spotOf(id, most)
    if not spot then return get(id, ...) end
    local who = species(spot)
    local icon = who and engine.Pokemon.icon(who)
    if not icon then return nil end
    if not made[who] or made[who].image ~= icon.image then made[who] = spriteOf(icon, clock) end
    return made[who]
  end
  function sprites.prefetch(id, ...)
    if not spotOf(id, most) then return prefetch(id, ...) end
  end
  function sprites.peekDraw(id, ...)
    if spotOf(id, most) then return sprites.get(id) end
    return peek(id, ...)
  end
  local resolve = space.resolveObjectGraphicsId
  function space.resolveObjectGraphicsId(object, ...)
    if object and spotOf(object.graphicsId, most) then return object.graphicsId end
    return resolve(object, ...)
  end
end

return PenArt
