-- LEVELS BY BADGES in the battles (BadgeLevels.lua has the rule): the teams
-- of a region's trainers, where the engine builds them, and its wild Pokemon,
-- where their battle starts.  A trainer's evolve on the way; wild ones only go
-- up, so that each place still has its own.
--
-- With Advance Scaling the levels are that mod's business.  The mapmaker has
-- a rule of his own (MapmakerTeam.lua), and the Battle Frontier and the
-- Trainer Tower build their teams elsewhere.
local folder = (...):gsub("[^.]+$", "")
local BadgeLevels = require(folder .. "BadgeLevels")
local Evolution = require(folder .. "Evolution")
local FoeSteps = require(folder .. "FoeSteps")
local LearnedMoves = require(folder .. "LearnedMoves")
local SpeciesData = require(folder .. "SpeciesData")

local RegionLevels = {}
RegionLevels.__index = RegionLevels

local SCALING, STEP = "adv_scaling", "scaling"
-- What the engine copies from the first one of a team onto the foe.
local LEAD = { "species", "level", "moves", "heldItem" }
-- Battles, by what they or their Pokemon are marked with, that stay as they
-- are: roaming Pokemon keep their level, and the others follow rules.
local LEFT_ALONE = {
  "roamer", "pyramid", "pike", "frontier", "link", "safariTutorial", "oldManTutorial", "tutorialKind",
  "firstBattle", "firstBattleKind",
}
-- What a wild Pokemon's level decides, for the battle to work out again.
local BY_LEVEL = {
  "moves", "pp", "maxPp", "hp", "maxHp", "attack", "defense", "speed", "spAtk", "spDef", "atk", "def", "spe",
  "spa", "spd",
}

-- `rows`: RegionRows.  `find` is the mod's own.
function RegionLevels.new(engine, rows, find)
  return setmetatable({ engine = engine, rows = rows, find = find, species = SpeciesData.new() }, RegionLevels)
end

-- Whether it is this mod that says the levels.
function RegionLevels:isOurs() return self.find(SCALING) == nil end

-- With REGION LOCK every region is at the levels of its game.
function RegionLevels:isLocked() return self.options:get("regionLock") == "on" end

function RegionLevels:isOn()
  return self:isOurs() and not self:isLocked() and self.options:get("levels") == "badges"
end

-- What the badges of the other regions add up to in one, by its row.
function RegionLevels:points(region) return BadgeLevels.points(self.rows:list(), region.id) end

-- Whether they make the region the player is in stronger.
function RegionLevels:isRaised() return self:isOn() and self:points(self.rows:list()[1]) > 0 end

function RegionLevels:regionOf(trainer)
  for _, region in ipairs(self.rows:list()) do
    if region.ownTrainer(trainer) then return region end
  end
end

function RegionLevels:power(move)
  local row = self.engine.Pokemon.battleMove(move)
  return row and tonumber(row.power) or 0
end

-- One of a team at its new level.  Its moves are the ROM's own list: a copy.
function RegionLevels:raise(mon, level, seed)
  local Pokemon, from = self.engine.Pokemon, mon.level
  mon.species = Evolution.evolve(self.species, mon.species, level, {
    seed = seed, personality = mon.personality or seed * 65536,
    stats = function(species) return SpeciesData.stats(species, level, mon) end,
  })
  mon.level = level
  if not mon.moves or #mon.moves == 0 then return end
  mon.moves = { unpack(mon.moves) }
  LearnedMoves.learn(mon.moves, Pokemon.learnset(mon.species), function(move) return self:power(move) end, from, level)
end

function RegionLevels:raiseTeam(foe)
  local region = self:isOn() and self:regionOf(foe.trainerId)
  local points = region and self:points(region) or 0
  if points == 0 or #(foe.party or {}) == 0 then return end
  local seed = Evolution.trainerSeed(foe.trainerClass, foe.trainerId)
  for _, mon in ipairs(foe.party) do
    local level = BadgeLevels.raised(mon.level, points)
    if level > mon.level then self:raise(mon, level, seed) end
  end
  for _, key in ipairs(LEAD) do foe[key] = foe.party[1][key] end
end

local function isLeftAlone(wild, battle)
  for _, key in ipairs(LEFT_ALONE) do
    if wild[key] or battle and battle[key] then return true end
  end
  return false
end

function RegionLevels:raiseWild(wild, battle)
  if type(wild) ~= "table" or not wild.level or not self:isOn() or isLeftAlone(wild, battle) then return end
  local level = BadgeLevels.raised(wild.level, self:points(self.rows:list()[1]))
  if level == wild.level then return end
  wild.level = level
  for _, key in ipairs(BY_LEVEL) do wild[key] = nil end
end

function RegionLevels:install(options, pages, hooks)
  self.options = options
  options:install(pages, hooks)
  local bridge, trainers = self.engine.BattleBridge, self.engine.Trainers
  if not FoeSteps.isTaken(trainers, STEP) then
    FoeSteps.install(trainers, STEP, function(foe) self:raiseTeam(foe) end)
  end
  local startWild = bridge.startWild
  function bridge.startWild(mod, game, wild, battle, ...)
    self:raiseWild(wild, battle)
    return startWild(mod, game, wild, battle, ...)
  end
end

return RegionLevels
