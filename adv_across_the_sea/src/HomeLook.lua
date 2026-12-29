-- What the clerks of a house wear: people of FireRed's in other colours, so
-- that who sells what is known at a glance.  The one of the items is the
-- second clerk of Advance Items, and who teaches moves wears the tutors'
-- purple, as in the rest of the game.
local HomeLook = {}

local FIRST, KEY = 800000, "homes.look" -- our own numbers for pictures
local SKIN = { { 230, 107, 74 }, { 148, 58, 41 }, { 82, 16, 0 }, -- the apron
  { 181, 165, 99 }, { 206, 173, 99 }, { 123, 115, 66 }, { 58, 58, 25 } } -- the hair
local CLERK, BLACK_BELT = "OBJ_EVENT_GFX_CLERK", "OBJ_EVENT_GFX_BLACK_BELT"

HomeLook.ROWS = {
  { name = "itemClerk", who = CLERK, from = SKIN, to = { { 206, 156, 255 }, { 156, 90, 222 }, { 66, 24, 107 },
    { 107, 107, 140 }, { 107, 107, 140 }, { 66, 66, 99 }, { 33, 33, 58 } } },
  { name = "tmClerk", who = CLERK, from = SKIN, to = { { 115, 189, 255 }, { 49, 107, 206 }, { 16, 41, 115 },
    { 206, 123, 74 }, { 222, 148, 90 }, { 148, 74, 41 }, { 74, 33, 16 } } },
  { name = "moveTutor", who = BLACK_BELT,
    from = { { 255, 255, 255 }, { 197, 197, 214 }, { 140, 140, 148 }, { 74, 74, 90 } },
    to = { { 206, 156, 255 }, { 156, 90, 222 }, { 115, 57, 173 }, { 66, 24, 107 } } },
}

-- The number of who is of ours by name, or nothing.
function HomeLook.numberOf(name)
  for i, row in ipairs(HomeLook.ROWS) do
    if row.name == name then return FIRST + i end
  end
end

-- `sprite(who)`: the number of a person of FireRed's.
function HomeLook.install(engine, sprite)
  local sprites, space, bodies = engine.OwSprites, engine.Space, {}
  for i, row in ipairs(HomeLook.ROWS) do bodies[FIRST + i] = (sprite(row.who)) end
  for _, name in ipairs({ "get", "prefetch" }) do
    local original = sprites[name]
    sprites[name] = function(id, ...) return original(bodies[tonumber(id)] or id, ...) end
  end
  local resolve = space.resolveObjectGraphicsId
  function space.resolveObjectGraphicsId(object, ...)
    if object and bodies[object.graphicsId] then return object.graphicsId end
    return resolve(object, ...)
  end
end

-- Their colours, before they are seen.
function HomeLook.dress(engine)
  for i, row in ipairs(HomeLook.ROWS) do engine.OwSprites.setObjectPalette(FIRST + i, KEY, row.to, row.from) end
end

return HomeLook
