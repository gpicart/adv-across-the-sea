-- As many decorations as the player wants: in the PC, bought or given, and put
-- in a SECRET BASE, in the bedroom or in a house.  The game keeps them in
-- lists of so many places, and the engine looks at all of a list: here a list
-- that is full is given more places, so that none ever is.  Without the mod
-- the engine reads the first ones, as many as the game had.
local NoDecorLimits = {}

local MORE = 8
local COUNT = "^%s*(%d+)/%s*%d+$" -- "12/20", how many there are of a kind

-- How many places a list of numbers should have, 0 being an empty one: as
-- many as it has, no fewer than `least`, and some more if it is full.
function NoDecorLimits.placesOf(list, least)
  local size = math.max(#list, least)
  for i = 1, size do
    if (tonumber(list[i]) or 0) == 0 then return size end
  end
  return size + MORE
end

local function fill(list, size)
  for i = #list + 1, size do list[i] = 0 end
end

-- What the player has, by kind.  The engine asks for it before each look at
-- the number of places.
local function openBox(box)
  local inventories, least = box.inventories, {}
  for kind, size in pairs(box.SIZES) do least[kind] = size end
  function box.inventories(session)
    local all = inventories(session)
    for kind, list in pairs(all or {}) do
      if least[kind] then
        box.SIZES[kind] = NoDecorLimits.placesOf(list, least[kind])
        fill(list, box.SIZES[kind])
      end
    end
    return all
  end
end

-- What is in the player's base, which is the first of them all.
local function openBases(decor, base)
  local bases, least = base.bases, decor.MAX_SECRET_BASE
  function base.bases(session)
    local all = bases(session)
    local size = NoDecorLimits.placesOf(all[1].decorations, least)
    if size == decor.MAX_SECRET_BASE then return all end
    decor.MAX_SECRET_BASE = size
    return bases(session)
  end
end

local function openBedroom(decor)
  local context, least = decor.context, decor.MAX_PLAYERS_HOUSE
  function decor.context(session, isBedroom)
    local list = context(session, isBedroom)
    if not isBedroom then return list end
    local size = NoDecorLimits.placesOf(list.items, least)
    if size == decor.MAX_PLAYERS_HOUSE then return list end
    decor.MAX_PLAYERS_HOUSE = size
    return context(session, isBedroom)
  end
end

-- Emerald's screen says how many there are out of how many fit: only the first
-- matters now.
local function countAlone(screen, font)
  local drawScreen = screen.draw
  function screen.draw(...)
    local draw = font.draw
    function font.draw(words, x, ...)
      local count = type(words) == "string" and words:match(COUNT)
      if not count then return draw(words, x, ...) end
      return draw(count, x + font.measure(words) - font.measure(count), ...)
    end
    local ok, problem = pcall(drawScreen, ...)
    font.draw = draw
    if not ok then error(problem, 0) end
  end
end

-- `engine`: DecorBox, DecorScreen, Decorations, Font and SecretBase.  Before
-- src/HomeDecor.lua, whose houses have lists of their own.
function NoDecorLimits.install(engine)
  openBox(engine.DecorBox)
  openBases(engine.Decorations, engine.SecretBase)
  openBedroom(engine.Decorations)
  countAlone(engine.DecorScreen, engine.Font)
end

return NoDecorLimits
