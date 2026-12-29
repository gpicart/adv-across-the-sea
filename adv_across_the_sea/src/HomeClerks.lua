-- The clerks who can be hired for a house of the player's
-- (docs/dev/house-plan.md): who they are, what they cost, and where each one
-- stands.  They are people of the house's map, hidden until they work there.
-- They are kept by name in this mod's part of the save, and take no place of
-- the decorations'.
local folder = (...):gsub("[^.]+$", "")
local ClerkShop = require(folder .. "ClerkShop")

local HomeClerks = {}
HomeClerks.__index = HomeClerks

local KEY, CHEAP = "homeClerks", 100

-- `words` are for the PC, `talk` what they do (src/OwnScripts.lua).
HomeClerks.LIST = {
  { id = "shop", name = "SHOP", price = 5000, who = "OBJ_EVENT_GFX_CLERK", talk = ClerkShop.TALK,
    words = "Everyday items. More for each BADGE of the region." },
}

function HomeClerks.flag(mapId, id) return mapId .. "_" .. id:upper() end

-- What they are hidden with, for a region's story; `first`: the first number.
function HomeClerks.addFlags(flags, mapId, first)
  for i, clerk in ipairs(HomeClerks.LIST) do flags[HomeClerks.flag(mapId, clerk.id)] = first + i - 1 end
  return flags
end

-- The people of a place (src/OwnEvents.lua); `x` and `y`: any cell of its floor.
function HomeClerks.people(mapId, x, y)
  local out = {}
  for i, clerk in ipairs(HomeClerks.LIST) do
    out[i] = { clerk.who, x, y, "down", name = clerk.id, clerk = clerk.id, hidden = HomeClerks.flag(mapId, clerk.id),
      talk = clerk.talk }
  end
  return out
end

-- `engine`: Flags, Map, Objects and Space; `places`: the houses; `flags`: their
-- numbers by name; `save`: the mod's own values.
function HomeClerks.new(engine, places, flags, save)
  local self = setmetatable({ engine = engine, flags = flags, save = save, people = {} }, HomeClerks)
  for _, place in ipairs(places) do
    for number, who in ipairs(place.people or {}) do
      if who.clerk then
        self.people[place.id] = self.people[place.id] or {}
        self.people[place.id][who.clerk] = number
      end
    end
  end
  return self
end

-- The numbers of the clerks among the people of the player's map, by name.
function HomeClerks:here() return self.people[self.engine.Map.current] end

-- What is known of those of the player's map: { x, y } of who works there,
-- nothing in it for who was hired and is away.
function HomeClerks:hired()
  local all = self.save:get(KEY)
  if not all then
    all = {}
    self.save:set(KEY, all)
  end
  local map = self.engine.Map.current
  all[map] = all[map] or {}
  return all[map]
end

function HomeClerks:isHired(id) return self:hired()[id] ~= nil end

function HomeClerks:hire(id) self:hired()[id] = {} end

function HomeClerks:spot(id)
  local at = self:hired()[id]
  if at and at.x then return at.x, at.y end
end

-- `isCheap()`: CHEAP IMPROVEMENTS, of COMFORT.
function HomeClerks:price(clerk)
  return self.isCheap and self.isCheap() and CHEAP or clerk.price
end

function HomeClerks:flagOf(id) return self.flags[HomeClerks.flag(self.engine.Map.current, id)] end

function HomeClerks:hide(id)
  local engine, flag = self.engine, self:flagOf(id)
  engine.Objects.removeObject(self:here()[id])
  engine.Flags.setFlag(engine.Space.getStore(), nil, flag, true)
end

-- In their place, if they have one.
function HomeClerks:show(id)
  local x, y = self:spot(id)
  if not x then return self:hide(id) end
  local engine, number, flag = self.engine, self:here()[id], self:flagOf(id)
  engine.Flags.setFlag(engine.Space.getStore(), nil, flag, false)
  engine.Objects.syncFlagVisibility(flag, false, true)
  engine.Objects.addObject(number)
  engine.Objects.setObjectXY(number, x, y)
  engine.Objects.copyObjectXYToPerm(number)
  engine.Objects.refreshGraphics()
end

function HomeClerks:showAll()
  for id in pairs(self:here() or {}) do self:show(id) end
end

function HomeClerks:put(id, x, y)
  local at = self:hired()[id]
  at.x, at.y = x, y
  self:show(id)
end

function HomeClerks:sendAway(id)
  local at = self:hired()[id]
  at.x, at.y = nil, nil
  self:hide(id)
end

-- Who works at a cell, by name.
function HomeClerks:at(x, y)
  for id in pairs(self:here() or {}) do
    local own, line = self:spot(id)
    if own == x and line == y then return id end
  end
end

function HomeClerks:isAnyHere()
  for id in pairs(self:here() or {}) do
    if self:spot(id) then return true end
  end
  return false
end

return HomeClerks
