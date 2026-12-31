-- The garden of a yard (src/HomeYard.lua).  Its beds are Hoenn's: the engine
-- plants, waters, grows and picks them as any of its own, by their number in
-- the save.  With a GARDENER they are grown here in place of the engine:
-- always watered, picked when they are ripe and planted again.
local folder = (...):gsub("[^.]+$", "")
local HomeYard = require(folder .. "HomeYard")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")

local HomeGarden = { NAMES = { "gardenBasket", "gardenTaken" } }
HomeGarden.__index = HomeGarden

local KEY, MOST = "homeGarden", 999 -- of a BERRY in the basket
local HOENNS = 89 -- trees of its own, the first ones

-- `engine`: BerryTrees, Flags, Map and Space; `places`: those with a `yard`;
-- `isSet(name)`: a flag of the story; `save`: the mod's own values.
function HomeGarden.new(engine, places, isSet, save)
  local self = setmetatable({ engine = engine, isSet = isSet, save = save, yards = {} }, HomeGarden)
  for _, place in ipairs(places) do self.yards[place.id] = place.yard end
  return self
end

function HomeGarden:hasGardener(yard) return self.isSet(HomeYard.flag(yard, "GARDENER")) end

-- What the GARDENER of a yard keeps: how many of each BERRY, by its number
-- written as a word, as a save has it.
function HomeGarden:basket(yard)
  local all = self.save:get(KEY)
  if not all then
    all = {}
    self.save:set(KEY, all)
  end
  all[yard.key] = all[yard.key] or {}
  return all[yard.key]
end

function HomeGarden:pick(yard, tree, session)
  local basket, berry = self:basket(yard), tostring(tree.berry)
  basket[berry] = math.min(MOST, (basket[berry] or 0) + tree.berryYield)
  self.engine.BerryTrees.grow(tree, nil, session) -- to a sprout
  tree.regrowthCount = 0
end

-- So many minutes of a tree with a GARDENER.
function HomeGarden:tend(yard, id, tree, minutes, session)
  local trees = self.engine.BerryTrees
  local whole = math.max(1, trees.stageDuration(tree.berry, session))
  tree.stopGrowth = false
  if tree.stage == trees.STAGE_BERRIES then
    self:pick(yard, tree, session)
    tree.minutesUntilNextStage = whole
  end
  trees.water(id, session)
  while minutes >= tree.minutesUntilNextStage do
    minutes = minutes - tree.minutesUntilNextStage
    tree.minutesUntilNextStage = whole
    trees.grow(tree, nil, session)
    if tree.stage == trees.STAGE_BERRIES then self:pick(yard, tree, session) end
    trees.water(id, session)
  end
  tree.minutesUntilNextStage = tree.minutesUntilNextStage - minutes
end

-- The trees that a GARDENER looks after, by number: { yard, tree }.
function HomeGarden:looked(all)
  local out = {}
  for _, yard in pairs(self.yards) do
    for id = yard.first, yard.first + #yard.beds - 1 do
      local tree = all[id]
      if self:hasGardener(yard) and type(tree) == "table" and tree.berry ~= 0 and tree.stage ~= 0 then
        out[id] = { yard = yard, tree = tree }
      end
    end
  end
  return out
end

-- The engine does not see those while the time goes by for the others.
function HomeGarden:install()
  local trees = self.engine.BerryTrees
  local update = trees.timeUpdate
  function trees.timeUpdate(session, minutes, random)
    local all = trees.state(session)
    local looked = self:looked(all)
    for id in pairs(looked) do all[id] = nil end
    update(session, minutes, random)
    for id, row in pairs(looked) do
      all[id] = row.tree
      self:tend(row.yard, id, row.tree, math.max(0, tonumber(minutes) or 0), session)
    end
  end
end

-- The next BERRY to be given, and how many.
function HomeGarden:next(yard)
  local least
  for berry in pairs(self:basket(yard)) do
    if not least or tonumber(berry) < tonumber(least) then least = berry end
  end
  return least, least and self:basket(yard)[least]
end

-- What a script asks of the GARDENER it speaks to.
function HomeGarden:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  local function set(ctx, var, value) flags.setVar(space.store, ctx, var, value) end
  local function here() return self.yards[self.engine.Map.current] end
  return {
    gardenBasket = function(ctx)
      local berry, count = self:next(here())
      if berry then
        set(ctx, OwnScripts.GIFT, self.engine.BerryTrees.berryToItem(tonumber(berry)))
        set(ctx, OwnScripts.GIFTS, count)
      end
      set(ctx, OwnCalendar.RESULT, berry and 1 or 0)
      return false
    end,
    gardenTaken = function()
      self:basket(here())[self:next(here())] = nil
      return false
    end,
  }
end

-- What Hoenn's own beds do when they are spoken to: the first one found.  The
-- fruit trees of a story written here (src/FruitTrees.lua) have the numbers of
-- its variables, and something else to say.
local function bedScript(events)
  for _, map in pairs(events) do
    for _, who in ipairs(map.objects or {}) do
      local tree = who.berryTreeId
      if tree and tree <= HOENNS and who.scriptKey then return who.scriptKey end
    end
  end
  error("no berry trees in Hoenn")
end

function HomeGarden.bringScript(events, mapId)
  local key = bedScript(events)
  for _, who in ipairs(events[mapId].objects) do
    if who.berryTreeId then who.scriptKey = key end
  end
end

return HomeGarden
