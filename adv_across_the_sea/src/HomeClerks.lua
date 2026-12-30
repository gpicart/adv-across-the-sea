-- The clerks who can be hired for a house of the player's
-- (docs/dev/house-plan.md): who they are, what they cost, and where each one
-- stands.  They are people of the house's map, hidden until they work there.
-- They are kept by name in this mod's part of the save, and take no place of
-- the decorations'.
local folder = (...):gsub("[^.]+$", "")
local ClerkLessons = require(folder .. "ClerkLessons")
local ClerkShop = require(folder .. "ClerkShop")
local ClerkTms = require(folder .. "ClerkTms")
local HomeThings = require(folder .. "HomeThings")

local HomeClerks = { BASES = "EM_SECRET_BASE" } -- src/HoennBases.lua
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
  { id = "tms", name = "TMs", title = "TM clerk", price = 7500, who = "tmClerk", talk = ClerkTms.TALK,
    words = "TMs of every type. Stronger ones with more BADGES." },
  { id = "tutor", name = "MOVE TUTOR", title = "MOVE TUTOR", price = 7500, who = "moveTutor",
    talk = ClerkLessons.TALK, words = "Teaches what every tutor does. More with BADGES." },
  { id = "trainer", name = "TRAINER", title = "TRAINER", price = 10000, who = "OBJ_EVENT_GFX_COOLTRAINER_M",
    words = "Changes the EVs, IVs or nature of a POKéMON.",
    lent = { mod = "adv_learn", as = "coach",
      waits = "Show me what you can do! Win\n%s more in this region." } },
}
local BY_ID = { door = HomeThings.DOOR }
for _, list in ipairs({ HomeClerks.LIST, HomeThings.EVERYWHERE }) do
  for _, clerk in ipairs(list) do BY_ID[clerk.id] = clerk end
end
-- For whom another mod has not told what to do yet.
local QUIET = { { "say", "I'm ready to work!" } }

function HomeClerks.flag(mapId, id) return mapId .. "_" .. id:upper() end

-- Who works in a home; the door goes last, for the same reason.
local function workersOf(home)
  local out = { unpack(HomeClerks.LIST) }
  if home == HomeClerks.BASES then out[#out + 1] = HomeThings.DOOR end
  return out
end

-- Everybody and everything that can be put in it.
function HomeClerks.listOf(home)
  local out = workersOf(home)
  for _, thing in ipairs(HomeThings.EVERYWHERE) do out[#out + 1] = thing end
  return out
end

-- What they are hidden with, for a region's story; `first` and `things`: the
-- first number of who works there and that of what every home can have.
function HomeClerks.addFlags(flags, mapId, first, things)
  for i, clerk in ipairs(workersOf(mapId)) do flags[HomeClerks.flag(mapId, clerk.id)] = first + i - 1 end
  for i, thing in ipairs(HomeThings.EVERYWHERE) do flags[HomeClerks.flag(mapId, thing.id)] = things + i - 1 end
  return flags
end

-- The people of a place (src/OwnEvents.lua); `x` and `y`: any cell of its floor.
function HomeClerks.people(mapId, x, y)
  local out = {}
  for i, clerk in ipairs(HomeClerks.listOf(mapId)) do
    out[i] = { clerk.who, x, y, "down", name = clerk.id, clerk = clerk.id, hidden = HomeClerks.flag(mapId, clerk.id),
      lowered = clerk.lowered, talk = clerk.talk or not clerk.isThing and QUIET or nil }
  end
  return out
end

-- `engine`: Flags, Map, Objects and Space; `places`: the houses; `flags`: their
-- numbers by name; `save`: the mod's own values; `lent`: src/LentClerks.lua;
-- `bases`: src/HoennBases.lua.
function HomeClerks.new(engine, places, flags, save, lent, bases)
  local self = setmetatable({ engine = engine, flags = flags, save = save, lent = lent, bases = bases, people = {} },
    HomeClerks)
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

-- Those of a SECRET BASE, after the people it has: by the flag they are hidden
-- with, among its `objects`.
function HomeClerks:settle(mapId, objects)
  local own = {}
  for _, clerk in ipairs(HomeClerks.listOf(HomeClerks.BASES)) do
    local flag = self.flags[HomeClerks.flag(HomeClerks.BASES, clerk.id)]
    for number, who in ipairs(objects) do
      if who.flag == flag then own[clerk.id] = number end
    end
  end
  self.people[mapId] = own
end

-- The home the player is in: a map, or the one that all the bases are.
function HomeClerks:home() return self.bases and self.bases:home() or self.engine.Map.current end

-- The numbers of the clerks among the people of the player's map, by name.
function HomeClerks:here() return self.people[self.engine.Map.current] end

-- What the save has of all the homes, by home.
function HomeClerks:kept()
  local all = self.save:get(KEY)
  if not all then
    all = {}
    self.save:set(KEY, all)
  end
  return all
end

-- What is known of those of a home, the player's if it is not said: { x, y } of
-- who works there, nothing in it for who is away.  In a base also
-- `map`, the one it was: a place in it means nothing in another.
function HomeClerks:hired(home)
  local all = self:kept()
  home = home or self:home()
  all[home] = all[home] or {}
  return all[home]
end

-- Paid in one home, they can work in all of them.
function HomeClerks:isHired(id)
  for _, home in pairs(self:kept()) do
    if home[id] then return true end
  end
  return false
end

function HomeClerks:hire(id) self:hired()[id] = {} end

-- Who can be hired today.
function HomeClerks:offered()
  local out = {}
  if self:home() == HomeClerks.BASES then out[1] = HomeThings.DOOR end
  for _, clerk in ipairs(HomeClerks.LIST) do
    if self.lent:canCome(clerk) then out[#out + 1] = clerk end
  end
  for _, thing in ipairs(HomeThings.EVERYWHERE) do out[#out + 1] = thing end
  return out
end

-- What a yard waits for to be improved, by its name.
function HomeClerks:missing()
  if self:home() == HomeClerks.BASES and not self:isHired("door") then return HomeThings.DOOR.name end
end

-- The place of one in a map of a home.
function HomeClerks:placeIn(home, id, mapId)
  local at = self:hired(home)[id]
  return at and at.x and (not at.map or at.map == mapId) and at or nil
end

-- Where one works; whose mod is not in keeps the place for when it is back.
-- Nobody does in somebody else's base.
function HomeClerks:spot(id)
  if self:home() == HomeClerks.BASES and not self.bases:isHere() then return end
  local at = self:placeIn(self:home(), id, self.engine.Map.current)
  if at and self.lent:canCome(BY_ID[id]) then return at.x, at.y end
end

-- `isCheap()`: CHEAP IMPROVEMENTS, of COMFORT.
function HomeClerks:price(clerk)
  return self.isCheap and self.isCheap() and CHEAP or clerk.price
end

function HomeClerks:flagOf(id) return self.flags[HomeClerks.flag(self:home(), id)] end

function HomeClerks:hide(id)
  local engine, flag = self.engine, self:flagOf(id)
  engine.Objects.removeObject(self:here()[id])
  engine.Flags.setFlag(engine.Space.getStore(), nil, flag, true)
end

-- What who comes from another mod does today.  Whoever was in the room when it
-- was entered has a copy of what the map says of them, made before this.
function HomeClerks:brief(id)
  if not BY_ID[id].lent then return end
  local engine, number = self.engine, self:here()[id]
  local map = engine.Map.current
  local key = self.lent:script(BY_ID[id], map)
  engine.Space.bundle.events[map].objects[number].scriptKey = key
  local who = engine.Objects.find(number)
  if who and who.def then who.def.scriptKey = key end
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
  local here = self:hired()
  local at = here[id] or {}
  here[id], at.x, at.y = at, x, y
  at.map = self:home() == HomeClerks.BASES and self.engine.Map.current or nil
  self:show(id)
end

function HomeClerks:sendAway(id)
  local at = self:hired()[id]
  at.x, at.y = nil, nil
  self:hide(id)
end

-- The player packs up their base: who was there waits for the next one.
function HomeClerks:leaveBase()
  for _, at in pairs(self:hired(HomeClerks.BASES)) do at.x, at.y, at.map = nil, nil, nil end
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
