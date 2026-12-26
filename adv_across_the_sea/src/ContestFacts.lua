-- What CONTESTS of the POKéPAD says: who does best in each kind of CONTEST,
-- in the team and in the boxes, and who has ribbons.  No drawing here.
local ContestFacts = {}
ContestFacts.__index = ContestFacts

local MARKS = 4

-- `engine`: Ribbons, Pokemon, NavCondition and RomText.
function ContestFacts.new(engine) return setmetatable({ engine = engine }, ContestFacts) end

local function whole(value) return math.floor(tonumber(value) or 0) end

function ContestFacts.conditions(mon) return type(mon.contest) == "table" and mon.contest or {} end

-- The most first; the ones that are the same have the same place.
function ContestFacts.ranked(entries)
  for order, entry in ipairs(entries) do entry.order = order end
  table.sort(entries, function(one, other)
    if one.value ~= other.value then return one.value > other.value end
    return one.order < other.order
  end)
  for index, entry in ipairs(entries) do
    local before = entries[index - 1]
    entry.rank = before and before.value == entry.value and before.rank or index
  end
  return entries
end

local function boxName(session, box)
  local boxes = session.storage and session.storage.boxes or {}
  return boxes[box] and boxes[box].name or ("BOX %d"):format(box)
end

-- Every POKéMON of the player for which `valueOf(mon)` is something.
function ContestFacts:all(session, valueOf)
  local out = {}
  self.engine.Ribbons.forEachMon(session, function(mon, box)
    local value = valueOf(mon)
    if value then out[#out + 1] = { mon = mon, value = value, place = box and boxName(session, box) or "TEAM" } end
  end)
  return ContestFacts.ranked(out)
end

function ContestFacts:team(session)
  local out = {}
  for _, mon in ipairs(session.party or {}) do
    if self.engine.Ribbons.hasSpeciesNotEgg(mon) then out[#out + 1] = { mon = mon } end
  end
  return out
end

-- `page`: "team", "ribbons" or the name of a condition.
function ContestFacts:list(session, page)
  if page == "team" then return self:team(session) end
  if page == "ribbons" then
    return self:all(session, function(mon)
      local count = self.engine.Ribbons.count(mon)
      return count > 0 and count or nil
    end)
  end
  return self:all(session, function(mon) return whole(ContestFacts.conditions(mon)[page]) end)
end

-- Its ribbons in the game's order, those of events last: { id, isGift }.
function ContestFacts:ribbons(mon)
  local normal, gift = self.engine.Ribbons.monRibbonIds(mon, self.engine.NavCondition.manifest().ribbonData)
  local out = {}
  for _, id in ipairs(normal) do out[#out + 1] = { id = id } end
  for _, id in ipairs(gift) do out[#out + 1] = { id = id, isGift = true } end
  return out
end

-- The game's words for one, a line or two.
function ContestFacts:words(session, ribbon)
  local manifest = self.engine.NavCondition.manifest()
  local keys = manifest.ribbonDescriptions[ribbon.id] or {}
  if ribbon.isGift then
    local event = self.engine.Ribbons.giftRibbonAt(session, ribbon.id)
    keys = event > 0 and manifest.giftRibbonDescriptions[event - 1] or {}
  end
  local out = {}
  for line = 1, 2 do out[line] = keys[line] and self.engine.RomText.plain(keys[line]) or nil end
  return out
end

-- The marks of the PC, which tell it apart there.
function ContestFacts.hasMark(mon, mark)
  return math.floor(whole(mon.markings) / 2 ^ (mark - 1)) % 2 == 1
end

function ContestFacts.toggleMark(mon, mark)
  local marks = whole(mon.markings) % 2 ^ MARKS
  mon.markings = marks + (ContestFacts.hasMark(mon, mark) and -1 or 1) * 2 ^ (mark - 1)
end

return ContestFacts
