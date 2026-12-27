-- Two trainers of a region who fight together (docs/dev/double-battles-plan.md).
-- When one of them sees the player, or is talked to, the other comes along
-- too, and it is the double battle Emerald has for two trainers who see the
-- player at once.  With one POKéMON that can battle, with one of them beaten,
-- or with no way to the player, each fights alone.
local folder = (...):gsub("[^.]+$", "")
local PairWalk = require(folder .. "PairWalk")
local PairEndings = require(folder .. "PairEndings")

local TrainerPairs = {}
TrainerPairs.__index = TrainerPairs

local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local WON = "win"

function TrainerPairs.new(engine) return setmetatable({ engine = engine, partner = {}, ending = {} }, TrainerPairs) end

-- `list`: rows like those of src/KantoPairs.lua; `id(number)`: a trainer's
-- here from its game's.
function TrainerPairs:add(list, id)
  for _, row in ipairs(list) do
    local one, other = id(row[1]), id(row[2])
    self.partner[one], self.partner[other] = other, one
    local ending = row.ending and { pieces = row.ending, id = id }
    self.ending[one], self.ending[other] = ending, ending
  end
end

local function cellOf(person)
  if person.moving and person.targetX then return { x = person.targetX, y = person.targetY } end
  return { x = person.cellX, y = person.cellY }
end

function TrainerPairs:isWaiting(person)
  local engine = self.engine
  local store, vm = engine.Space.getStore(), engine.Space.vm
  return person.visible and not person.hidden and not person.scriptBusy
    and not engine.TrainerSight.isDefeated(person, store, vm and vm.ctx)
end

-- Who is on this map with that number.
function TrainerPairs:personOf(id)
  local objects, sight = self.engine.Objects, self.engine.TrainerSight
  for _, localId in ipairs(objects._order or {}) do
    local person = objects.find(localId)
    if person and person ~= self.engine.Player and sight.getTrainerId(person) == id then return person end
  end
end

-- The other one of the pair, when both can still fight.
function TrainerPairs:partnerOf(person)
  local id = self.engine.TrainerSight.getTrainerId(person)
  local other = self.partner[id] and self:personOf(self.partner[id])
  if other and self:isWaiting(person) and self:isWaiting(other) then return other end
end

function TrainerPairs:hasTwo()
  local party, session = self.engine.Party, self.engine.Runtime.getSession()
  return party.monsStateToDoubles(session and session.party) == party.PLAYER_HAS_TWO_USABLE_MONS
end

-- Where `person` can walk, as src/PairWalk.lua asks it.
function TrainerPairs:canStep(person)
  local collision, start, height = self.engine.Collision, cellOf(person), person.currentElevation
  local swims = collision.isWater(start.x, start.y) == true
  return function(x, y, from, dir)
    return (collision.canEnter(self.engine.Runtime._game, x, y,
      { fromX = from.x, fromY = from.y, dir = dir, elevation = height, surfing = swims }))
  end
end

-- `taken`: the cell beside the player where the first one will be.
function TrainerPairs:wayOf(person, taken)
  return PairWalk.find(cellOf(person), cellOf(self.engine.Player), taken, self:canStep(person))
end

-- To the door or the stairs they leave by.
function TrainerPairs:wayOut(person)
  local door = self.engine.Collision._mapDef.warps[1]
  return PairWalk.to(cellOf(person), door, cellOf(self.engine.Player), self:canStep(person)) or {}
end

-- Both against the player, `first` from `dist` cells away.  False when it
-- cannot be: then `first` fights alone.
function TrainerPairs:call(game, first, dist, facing)
  local other = self:partnerOf(first)
  if not other or not self:hasTwo() then return false end
  local player, step = cellOf(self.engine.Player), STEP[facing]
  local steps = self:wayOf(other, { x = player.x - step[1], y = player.y - step[2] })
  if not steps then return false end
  self.coming = { person = other, steps = steps }
  self.engine.TrainerSight.engagePair(game, { eo = first, dist = dist, facing = facing },
    { eo = other, dist = 1, facing = other.facing })
  return true
end

-- The engine walks in a straight line; whoever is called has a way to go.
function TrainerPairs:wrapWalk()
  local sight, objects = self.engine.TrainerSight, self.engine.Objects
  local reveal = sight.revealThen
  function sight.revealThen(person, facing, go)
    local coming = self.coming
    if not coming or coming.person ~= person then return reveal(person, facing, go) end
    self.coming = nil
    return reveal(person, facing, function() objects.startTrack(person.localId, coming.steps, go) end)
  end
end

function TrainerPairs:wrapSight()
  local sight = self.engine.TrainerSight
  local engage = sight.engage
  function sight.engage(game, person, dist, facing)
    if not self:call(game, person, dist, facing or person.facing) then return engage(game, person, dist, facing) end
  end
end

-- Whoever is talked to is not surprised to see the player.
function TrainerPairs:wrapTalk(hooks)
  local sheets, objects = self.engine.FieldSheets, self.engine.Objects
  local exclaim = sheets.startExclamation
  function sheets.startExclamation(person, done, ...)
    if person == nil or person ~= self.talking then return exclaim(person, done, ...) end
    self.talking = nil
    return done()
  end
  hooks:wrap("world.talk", function(talk, game, person)
    if not self:partnerOf(person) then return talk(game, person) end
    objects.facePlayer(person.localId, game)
    self.talking = person
    if not self:call(game, person, 1, person.facing) then
      self.talking = nil
      return talk(game, person)
    end
  end)
end

-- What the engine does for one trainer who has lost and not for two: their
-- numbers for the PHONE.
function TrainerPairs:tellWon(ids)
  local engine, session = self.engine, self.engine.Runtime.getSession()
  for _, id in ipairs(ids) do
    local person = self:personOf(id)
    if person then
      engine.Flags.setVar(engine.Space.getStore(), engine.Space.vm.ctx, engine.Ctx.VAR_LAST_TALKED, person.localId)
    end
    engine.Rematch.onTrainerBattleWon(session, id)
  end
end

-- The engine plays the first one's scene after the battle: here, in its
-- place, the one of both.
function TrainerPairs:finish(ids, done, ...)
  local space, ending = self.engine.Space, self.ending[ids[1]]
  if not ending then return done(...) end
  local start = space.startScript
  function space.startScript()
    local people = { self:personOf(ids[1]), self:personOf(ids[2]) }
    local key = PairEndings.write(space.ensureBundle(), ending, people, function(who) return self:wayOut(who) end)
    return start(key, people[1].localId)
  end
  local ok, why = pcall(done, ...)
  space.startScript = start
  if not ok then error(why, 0) end
end

function TrainerPairs:wrapBattles()
  local bridge = self.engine.BattleBridge
  local start = bridge.start
  function bridge.start(mod, game, foe, opts, ...)
    local one, other = opts and opts.trainerId, opts and opts.trainerIdB
    if other and self.partner[one] == other and opts.done then
      local done = opts.done
      function opts.done(result, ...)
        self:finish({ one, other }, done, result, ...)
        if result == WON then self:tellWon({ one, other }) end
      end
    end
    return start(mod, game, foe, opts, ...)
  end
end

function TrainerPairs:install(hooks)
  self:wrapWalk()
  self:wrapSight()
  self:wrapTalk(hooks)
  self:wrapBattles()
end

return TrainerPairs
