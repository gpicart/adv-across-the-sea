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

-- `words` are for the PC and `title` for what is said of them; `talk` is what
-- they do (src/OwnScripts.lua), or `lent` the mod they come from
-- (src/LentClerks.lua), its export and what they say with too few badges.
-- A new one goes last: their places in the list are in the save's flags.
HomeClerks.LIST = {
  { id = "shop", name = "SHOP", title = "SHOP clerk", price = 5000, who = "OBJ_EVENT_GFX_CLERK", talk = ClerkShop.TALK,
    words = "Everyday items. More for each BADGE of the region." },
  { id = "items", name = "ITEMS", title = "ITEMS clerk", price = 7500, who = "itemClerk",
    words = "Items to hold, BERRIES and rare POKé BALLS.",
    lent = { mod = "adv_items", as = "clerk",
      waits = "I sell to seasoned TRAINERS. Win\n%s more in one region!" } },
  { id = "tms", name = "TMs", title = "TM clerk", price = 7500, who = "tmClerk",
    words = "TMs from far away. More for each BADGE.",
    lent = { mod = "adv_movesets", as = "tmClerk",
      waits = "My TMs are for LEADER beaters.\nWin %s and come back!" } },
  { id = "tutor", name = "MOVE TUTOR", title = "MOVE TUTOR", price = 7500, who = "moveTutor",
    words = "Teaches what every tutor does. More with BADGES.",
    lent = { mod = "adv_movesets", as = "tutor", waits = "My lessons are not easy.\nWin %s more first!" } },
  { id = "trainer", name = "TRAINER", title = "TRAINER", price = 10000, who = "OBJ_EVENT_GFX_COOLTRAINER_M",
    words = "Changes the EVs, IVs or nature of a POKéMON.",
    lent = { mod = "adv_learn", as = "coach",
      waits = "Show me what you can do! Win\n%s more in this region." } },
}
local BY_ID = {}
for _, clerk in ipairs(HomeClerks.LIST) do BY_ID[clerk.id] = clerk end
-- For whom another mod has not told what to do yet.
local QUIET = { { "say", "I'm ready to work!" } }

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
      talk = clerk.talk or QUIET }
  end
  return out
end

-- `engine`: Flags, Map, Objects and Space; `places`: the houses; `flags`: their
-- numbers by name; `save`: the mod's own values; `lent`: src/LentClerks.lua.
function HomeClerks.new(engine, places, flags, save, lent)
  local self = setmetatable({ engine = engine, flags = flags, save = save, lent = lent, people = {} }, HomeClerks)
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

-- Who can be hired today.
function HomeClerks:offered()
  local out = {}
  for _, clerk in ipairs(HomeClerks.LIST) do
    if self.lent:canCome(clerk) then out[#out + 1] = clerk end
  end
  return out
end

-- Where one works; whose mod is not in keeps the place for when it is back.
function HomeClerks:spot(id)
  local at = self:hired()[id]
  if at and at.x and self.lent:canCome(BY_ID[id]) then return at.x, at.y end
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

-- What who comes from another mod does today.
function HomeClerks:brief(id)
  if not BY_ID[id].lent then return end
  local map = self.engine.Map.current
  self.engine.Space.bundle.events[map].objects[self:here()[id]].scriptKey = self.lent:script(BY_ID[id], map)
end

-- In their place, if they have one.
function HomeClerks:show(id)
  local x, y = self:spot(id)
  if not x then return self:hide(id) end
  self:brief(id)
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
