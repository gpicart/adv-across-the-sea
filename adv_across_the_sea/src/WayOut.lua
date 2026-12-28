-- A trainer who comes up to the player stays there once beaten, and with two
-- of them (src/TrainerPairs.lua) that may be the only way out.  After each
-- battle, and in a game that is loaded, whoever closes a way goes back to
-- where they stand on the map.
local folder = (...):gsub("[^.]+$", "")
local PairWalk = require(folder .. "PairWalk")

local WayOut = {}
WayOut.__index = WayOut

WayOut.CELLS = 3000 -- at most, that are looked at for a way round somebody

local WAYS = { { "down", 0, 1 }, { "up", 0, -1 }, { "left", -1, 0 }, { "right", 1, 0 } }
-- Where they look, by their way of standing.
local LOOKS = { [7] = "up", [8] = "down", [9] = "left", [10] = "right" }

-- Where the engine places the trainers itself, each time anew.
local SHUFFLED = { "^EM_BATTLE_", "^EM_TRAINER_HILL_" }

function WayOut.new(engine) return setmetatable({ engine = engine, isDue = false }, WayOut) end

local function key(x, y) return x .. "," .. y end

-- Whether somebody on foot, or in the water, gets from `cell` to the one at
-- x, y.  `cell`: { x, y, height }.
function WayOut:canEnter(cell, x, y, dir)
  local collision = self.engine.Collision
  return (collision.canEnter(self.engine.Runtime._game, x, y, { fromX = cell.x, fromY = cell.y, dir = dir,
    elevation = cell.height, surfing = collision.isWater(cell.x, cell.y) == true }))
end

function WayOut:nextCell(cell, x, y)
  local collision = self.engine.Collision
  return { x = x, y = y, height = collision.nextElevation(collision._mapDef, cell.height, x, y, cell.x, cell.y) }
end

-- What there is around `cell`: the cells one can go to from it, and what has
-- to be got to by another way, by its key: a cell to "walk" on, or a door or
-- a person to stand "beside".
function WayOut:around(cell)
  local open, wanted, collision = {}, {}, self.engine.Collision
  for _, way in ipairs(WAYS) do
    local x, y = cell.x + way[2], cell.y + way[3]
    if self:canEnter(cell, x, y, way[1]) then
      open[#open + 1] = self:nextCell(cell, x, y)
      wanted[key(x, y)] = "walk"
    elseif collision.warpAt(x, y) or self.engine.Objects.blocks(x, y, nil, cell.height) then
      wanted[key(x, y)] = "beside"
    end
  end
  return open, wanted
end

-- Whether from `start` one gets to all that is `wanted`.
function WayOut:reaches(start, wanted)
  local queue, seen, at = { start }, { [key(start.x, start.y)] = true }, 1
  wanted[key(start.x, start.y)] = nil
  while next(wanted) and queue[at] and at <= WayOut.CELLS do
    local cell = queue[at]
    at = at + 1
    for _, way in ipairs(WAYS) do
      local x, y = cell.x + way[2], cell.y + way[3]
      local where = key(x, y)
      if wanted[where] == "beside" then wanted[where] = nil end
      if not seen[where] and self:canEnter(cell, x, y, way[1]) then
        seen[where], wanted[where] = true, nil
        queue[#queue + 1] = self:nextCell(cell, x, y)
      end
    end
  end
  return next(wanted) == nil
end

-- Whether what is on one side of `person` can't be got to from the other.
function WayOut:closes(person)
  local cell = { x = person.cellX, y = person.cellY, height = person.currentElevation }
  if self.engine.Collision.warpAt(cell.x, cell.y) then return true end
  local open, wanted = self:around(cell)
  return open[1] ~= nil and not self:reaches(open[1], wanted)
end

-- How the map has them: { x, y, movementType }.
function WayOut:homeOf(person)
  local here = self.engine.Map.current
  for _, name in ipairs(SHUFFLED) do
    if here:find(name) then return nil end
  end
  local map = self.engine.Space.ensureBundle().events[here]
  for _, object in ipairs(map and map.objects or {}) do
    if object.localId == person.localId then return object end
  end
end

-- Whoever has lost and is not where the map has them.
function WayOut:strays()
  local engine, out = self.engine, {}
  local store, vm = engine.Space.getStore(), engine.Space.vm
  for _, localId in ipairs(engine.Objects._order or {}) do
    local person = engine.Objects.find(localId)
    if person and person ~= engine.Player and person.visible and not person.hidden
      and engine.TrainerSight.isDefeated(person, store, vm and vm.ctx) then
      local home = self:homeOf(person)
      if home and (home.x ~= person.cellX or home.y ~= person.cellY) then
        out[#out + 1] = { person = person, home = home }
      end
    end
  end
  return out
end

-- As the map has them, at home.
function WayOut:settle(person, home)
  local objects, kind = self.engine.Objects, tonumber(home.movementType)
  objects.setObjectXY(person.localId, home.x, home.y)
  if kind then
    objects.setTrainerMovementType(person, kind)
    objects.rememberPerm(self.engine.Map.current, person.localId, { movementType = kind, facing = LOOKS[kind] })
  end
  person.facing = LOOKS[kind] or person.facing
  person.frozen, person.scriptBusy = false, false
end

function WayOut:sendHome(person, home, done)
  local player = self.engine.Player
  local steps = PairWalk.to({ x = person.cellX, y = person.cellY }, home, { x = player.cellX, y = player.cellY },
    function(x, y, from, dir)
      return self:canEnter({ x = from.x, y = from.y, height = person.currentElevation }, x, y, dir)
    end)
  local function arrive()
    self:settle(person, home)
    done()
  end
  -- With no way to walk there, they are there at once.
  if not steps then return arrive() end
  self.engine.Objects.startTrack(person.localId, steps, arrive)
end

function WayOut:playerCell() return key(self.engine.Player.cellX, self.engine.Player.cellY) end

-- One after the other: when one has gone, the next may not be in the way.
-- With the player on the cell they go back to, they wait for the next step.
function WayOut:clear()
  local field = self.engine.Field
  for _, stray in ipairs(self:strays()) do
    local person, home = stray.person, stray.home
    if self:closes(person) then
      if self:playerCell() == key(home.x, home.y) then
        self.waitsFrom = self:playerCell()
      elseif not self.engine.Objects.blocks(home.x, home.y) then
        field.locked = true
        return self:sendHome(person, home, function()
          field.locked = false
          self.isDue = true
        end)
      end
    end
  end
end

function WayOut:isFree()
  local engine = self.engine
  local vm = engine.Space.vm
  return not engine.Field.locked and not engine.Battle.isActive() and not (vm and vm:isRunning())
    and not engine.Warp.isBusy() and not engine.Message.isOpen() and not engine.Player.moving
end

function WayOut:poll()
  if self.waitsFrom and self.waitsFrom ~= self:playerCell() then self.isDue = true end
  if not self.isDue or not self:isFree() then return end
  self.isDue, self.waitsFrom = false, nil
  self:clear()
end

function WayOut:install(events)
  local field, bridge = self.engine.Field, self.engine.BattleBridge
  local poll, start = field.pollSafariBalls, bridge.start
  -- The engine calls it on every frame of the map.
  function field.pollSafariBalls(...)
    self:poll()
    return poll(...)
  end
  function bridge.start(mod, game, foe, opts, ...)
    if opts and opts.trainerId then self.isDue = true end
    return start(mod, game, foe, opts, ...)
  end
  events:on("save.loaded", function() self.isDue = true end)
end

return WayOut
