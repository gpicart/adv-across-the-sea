-- What can be improved in the yard of a house of the player's, paid once
-- for all of them at any PC, under HIRE: GARDEN, GARDENER and PEN 1 to 3 (docs/dev/house-plan.md).
local folder = (...):gsub("[^.]+$", "")
local HomeYard = require(folder .. "HomeYard")

local HomeWorks = {}
HomeWorks.__index = HomeWorks

-- `words` are for the PC, `ask` has room for the price, and `flag` is one of
-- src/HomeYard.lua's; `icon` is an item, and `after`
-- the one that comes first.
HomeWorks.LIST = {
  { name = "GARDEN", price = 5000, flag = "GARDEN", icon = "ITEM_ORAN_BERRY",
    words = "Clears the last four beds of the yard: twelve in all.",
    ask = "Have the last four beds of the yard cleared for %s?", thanks = "Done! The yard has twelve beds now." },
  { name = "GARDENER", price = 5000, flag = "GARDENER", icon = "ITEM_WAILMER_PAIL",
    words = "Waters each day, picks what is ripe and plants it again.",
    ask = "Hire the GARDENER for %s? You pay once for all your yards.",
    thanks = "Thank you! The GARDENER is in the yard already." },
  { name = "PEN 1", price = 10000, flag = "PEN1", icon = "ITEM_GREAT_BALL",
    words = "The pen: 15 rare in 100, with four perfect IVs.",
    ask = "Improve the pen for %s? Rare POKéMON will come more.", thanks = "Done! The pen is at level 1." },
  { name = "PEN 2", price = 15000, flag = "PEN2", icon = "ITEM_ULTRA_BALL", after = "PEN 1",
    words = "The pen: 20 rare in 100, with five perfect IVs.",
    ask = "Improve the pen again for %s?", thanks = "Done! The pen is at level 2." },
  { name = "PEN 3", price = 20000, flag = "PEN3", icon = "ITEM_MASTER_BALL", after = "PEN 2",
    words = "The pen: 30 rare in 100, with six perfect IVs.",
    ask = "Make the pen the best there is for %s?", thanks = "Done! The pen can't get any better." },
}
for _, work in ipairs(HomeWorks.LIST) do work.isWork = true end

-- `engine`: Flags and Space; `flags`: their numbers by name; `items`: the
-- engine's, by name; `home()`: the home the player is in.
function HomeWorks.new(engine, places, flags, items, home)
  local self = setmetatable({ engine = engine, flags = flags, items = items, home = home, yards = {} }, HomeWorks)
  for _, place in ipairs(places) do
    if place.yard then self.yards[place.yard.home] = place.yard end
  end
  return self
end

function HomeWorks:isSet(yard, work)
  local flag = self.flags[HomeYard.flag(yard, work.flag)]
  return self.engine.Flags.getFlag(self.engine.Space.getStore(), nil, flag) == true
end

-- Those of the house the player is in.
function HomeWorks:offered() return self.yards[self.home()] and HomeWorks.LIST or {} end

-- What one yard has, all of them have.
function HomeWorks:isDone(work)
  for _, yard in pairs(self.yards) do
    if self:isSet(yard, work) then return true end
  end
  return false
end

-- What has to be bought before it, by its name.
function HomeWorks:missing(work)
  for _, other in ipairs(HomeWorks.LIST) do
    if other.name == work.after and not self:isDone(other) then return other.name end
  end
end

function HomeWorks:buy(work)
  for _, yard in pairs(self.yards) do
    self.engine.Flags.setFlag(self.engine.Space.getStore(), nil, self.flags[HomeYard.flag(yard, work.flag)], true)
  end
end

-- For a game where a yard was improved by itself, or came later.
function HomeWorks:share()
  for _, work in ipairs(HomeWorks.LIST) do
    if self:isDone(work) then self:buy(work) end
  end
end

function HomeWorks:icon(work) return self.items[work.icon] end

return HomeWorks
