-- The lift of Goldenrod City's DEPT. STORE, from the cellar to the fifth floor:
-- the engine's own, as the one of the region across the sea, over the floors of
-- src/PlaceGoldenrodStore.lua.  It opens where it was called from until another
-- floor is chosen.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnScripts = require(folder .. "OwnScripts")

local StoreLift = {}
StoreLift.__index = StoreLift

StoreLift.NAMES = { "liftFloor", "liftFloors", "liftAway", "rideLift" }

-- From the top: each floor's name, its map and which of its doors is the lift's.
StoreLift.FLOORS = {
  { "5F", "JO_GOLDENROD_STORE_5F", 3 }, { "4F", "JO_GOLDENROD_STORE_4F", 3 }, { "3F", "JO_GOLDENROD_STORE_3F", 3 },
  { "2F", "JO_GOLDENROD_STORE_2F", 3 }, { "1F", "JO_GOLDENROD_STORE_1F", 4 }, { "B1F", "JO_GOLDENROD_CELLAR", 2 },
}
local FLOORS, GROUND = StoreLift.FLOORS, 5
local STAY = "EXIT"

-- What its panel does: the list begins at the floor where the lift is.
function StoreLift.steps()
  local lists, rides = {}, {}
  for i in ipairs(FLOORS) do
    lists[i] = { { "menu", "liftFloors", i - 1 } }
    rides[i] = { "ifAnswer", i - 1, yes = { { "await", "rideLift", i }, { "stop" } } }
  end
  local steps = { { "call", "liftFloor", cases = lists } }
  for _, ride in ipairs(rides) do steps[#steps + 1] = ride end
  steps[#steps + 1] = { "call", "liftAway" }
  return steps
end

function StoreLift.new(region, engine)
  return setmetatable({ engine = engine, list = region.lists + OwnScripts.MENU }, StoreLift)
end

-- Which floor it is at, from the top.
function StoreLift:floor()
  local out = self.engine.Runtime.getSession().dynamicWarp
  for i, floor in ipairs(FLOORS) do
    if out and out.map == floor[2] then return i end
  end
  return GROUND
end

-- It goes to a floor, where its door will open; the engine counts them from
-- below.
function StoreLift:ride(ctx, to)
  local from = self:floor()
  if from == to then return end
  self.engine.Runtime.getSession().dynamicWarp = { map = FLOORS[to][2], warpId = FLOORS[to][3] - 1 }
  self.engine.Natives.awaitState(ctx, self.engine.Elevator.animationTask(#FLOORS - from, #FLOORS - to))
end

function StoreLift:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  return {
    liftFloor = function(ctx, adapters)
      adapters.elevatorWindow(FLOORS[self:floor()][1])
      flags.setVar(space.store, ctx, OwnCalendar.RESULT, self:floor())
      return false
    end,
    liftFloors = function()
      local labels = {}
      for i, floor in ipairs(FLOORS) do labels[i] = floor[1] end
      labels[#labels + 1] = STAY
      self.engine.Multichoice.LISTS[self.list] = { labels = labels }
      return false
    end,
    liftAway = function(_, adapters)
      adapters.elevatorWindowClose()
      return false
    end,
    rideLift = function(ctx, adapters)
      adapters.elevatorWindowClose()
      self:ride(ctx, flags.getVar(space.store, ctx, OwnScripts.ARGUMENT))
      return false
    end,
  }
end

return StoreLift
