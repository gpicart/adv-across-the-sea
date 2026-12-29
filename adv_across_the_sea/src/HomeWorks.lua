-- What can be improved in the yard of a house of the player's, paid once at
-- its PC, under HIRE: GARDEN and GARDENER (docs/dev/house-plan.md).
local folder = (...):gsub("[^.]+$", "")
local HomeYard = require(folder .. "HomeYard")

local HomeWorks = {}
HomeWorks.__index = HomeWorks

-- `words` are for the PC, `ask` has room for the price, and `flag` is one of
-- src/HomeYard.lua's; `icon` is an item.
HomeWorks.LIST = {
  { name = "GARDEN", price = 5000, flag = "GARDEN", icon = "ITEM_ORAN_BERRY",
    words = "Clears the last four beds of the yard: twelve in all.",
    ask = "Have the last four beds of the yard cleared for %s?", thanks = "Done! The yard has twelve beds now." },
  { name = "GARDENER", price = 5000, flag = "GARDENER", icon = "ITEM_WAILMER_PAIL",
    words = "Waters each day, picks what is ripe and plants it again.",
    ask = "Hire the GARDENER for %s? You pay only once.", thanks = "Thank you! The GARDENER is in the yard already." },
}
for _, work in ipairs(HomeWorks.LIST) do work.isWork = true end

-- `engine`: Flags, Map and Space; `flags`: their numbers by name; `items`: the
-- engine's, by name.
function HomeWorks.new(engine, places, flags, items)
  local self = setmetatable({ engine = engine, flags = flags, items = items, yards = {} }, HomeWorks)
  for _, place in ipairs(places) do
    if place.yard then self.yards[place.yard.home] = place.yard end
  end
  return self
end

function HomeWorks:flagOf(work) return self.flags[HomeYard.flag(self.yards[self.engine.Map.current], work.flag)] end

-- Those of the house the player is in.
function HomeWorks:offered() return self.yards[self.engine.Map.current] and HomeWorks.LIST or {} end

function HomeWorks:isDone(work)
  return self.engine.Flags.getFlag(self.engine.Space.getStore(), nil, self:flagOf(work)) == true
end

function HomeWorks:buy(work) self.engine.Flags.setFlag(self.engine.Space.getStore(), nil, self:flagOf(work), true) end

function HomeWorks:icon(work) return self.items[work.icon] end

return HomeWorks
