-- The fruit trees of a region written here: one fruit a day each, on the
-- grown berry tree that Emerald has for that berry.  They are `fruitTree`
-- among the people of a place (src/OwnEvents.lua), and what grows on them is
-- in their step `fruit` (src/OwnScripts.lua).
--
-- The engine draws them, moving as Hoenn's do: it is told that these trees
-- are full of berries, or grown without any on the day they were picked.
-- They are not among the trees of the save: nobody plants or waters them.
local folder = (...):gsub("[^.]+$", "")
local Apricorns = require(folder .. "Apricorns")
local OwnCalendar = require(folder .. "OwnCalendar")

local FruitTrees = {}
FruitTrees.__index = FruitTrees

FruitTrees.WHO, FruitTrees.PICTURE = "fruitTree", "OBJ_EVENT_GFX_BERRY_TREE"
FruitTrees.NAMES = { "treeRipe", "treePicked" }

local TREE = 0x8004 -- which one a script asks about
local MOVEMENT = 12 -- MOVEMENT_TYPE_BERRY_TREE_GROWTH

-- The variable of a tree and what grows on it, both by name.
function FruitTrees.of(row)
  for _, step in ipairs(row.talk) do
    if step[1] == "fruit" then return step[2], step[3] end
  end
  error("a tree without fruit")
end

-- Makes a tree of `person`, a row of src/OwnEvents.lua.
function FruitTrees.plant(person, row, vars)
  local var = FruitTrees.of(row)
  person.movementType, person.berryTreeId = MOVEMENT, assert(vars[var], var)
  return person
end

-- `now()`: the time, as os.time gives it.
function FruitTrees.new(region, engine, now)
  return setmetatable({ region = region, engine = engine, now = now or OwnCalendar.now, berries = {} }, FruitTrees)
end

function FruitTrees:isRipe(ctx, id)
  return self.engine.Flags.getVar(self.engine.Space.store, ctx, id) ~= OwnCalendar.today(self.now)
end

-- The tree on the map loses its fruit at once, without the sparkle of one
-- that grows.
function FruitTrees:redraw(id)
  for _, object in pairs(self.engine.Objects._byId) do
    if object.berryTree and object.berryTree.id == id then object.berryTree.init = nil end
  end
end

function FruitTrees:handlers()
  local flags, space = self.engine.Flags, self.engine.Space
  local function asked(ctx) return self.region.vars + flags.getVar(space.store, ctx, TREE) end
  return {
    treeRipe = function(ctx)
      flags.setVar(space.store, ctx, OwnCalendar.RESULT, self:isRipe(ctx, asked(ctx)) and 1 or 0)
      return false
    end,
    treePicked = function(ctx)
      flags.setVar(space.store, ctx, asked(ctx), OwnCalendar.today(self.now))
      self:redraw(asked(ctx))
      return false
    end,
  }
end

-- What grows on each tree, as the engine counts berries.
function FruitTrees:learn()
  local items = self.engine.Constants.of(self.engine.GameVersion.get()).items.byName
  for _, place in ipairs(self.region.places) do
    for _, row in ipairs(place.people or {}) do
      if row[1] == FruitTrees.WHO then
        local var, item = FruitTrees.of(row)
        local id = self.region.vars + assert(self.region.story.vars[var], var)
        self.berries[id] = Apricorns.tree(item) or assert(items[item], item) - items.ITEM_CHERI_BERRY + 1
      end
    end
  end
end

-- The engine looks at a tree to draw it, and the WAILMER PAIL to water it.
function FruitTrees:install()
  self:learn()
  local trees = self.engine.BerryTrees
  local peek, water = trees.peek, trees.water
  function trees.peek(session, id)
    local berry = self.berries[id]
    if not berry then return peek(session, id) end
    return { berry = berry, stage = self:isRipe(nil, id) and trees.STAGE_BERRIES or trees.STAGE_TALLER }
  end
  function trees.water(id, session)
    if self.berries[id] then return false end
    return water(id, session)
  end
end

return FruitTrees
