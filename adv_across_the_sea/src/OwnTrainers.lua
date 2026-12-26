-- The battles of a region written here, among the game's trainers: they are
-- in its story (src/JohtoStory.lua, `fights`).
local OwnTrainers = {}
OwnTrainers.__index = OwnTrainers

local RESULT = 0x800D
local BEATS = { grass = "fire", fire = "water", water = "grass" }
local CLEVER = 7 -- the AI of the games' rivals: no useless moves, and the best one
local SKILL = 12 -- how good their POKéMON are, of 31

-- `firsts`: the species of the region's three by type (src/Starters.lua);
-- `picture(name)` the number of a portrait.
function OwnTrainers.new(region, engine, firsts, picture)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ region = region, engine = engine, firsts = firsts, picture = picture,
    classes = names.trainer_classes.byName, species = names.species.byName }, OwnTrainers)
end

function OwnTrainers:number(index) return self.region.trainers + index end

-- The type of the player's first one here; before there is a save, any.
function OwnTrainers:kind()
  local store, story = self.engine.Space.store, self.region.story
  return story.TYPES[store and store.vars[self.region.vars + story.vars.STARTER] or 0] or story.TYPES[0]
end

function OwnTrainers:party(fight)
  local out = {}
  for i, row in ipairs(fight.party) do
    local species = row[1] == "starter" and self.firsts[BEATS[self:kind()]] or self.species[row[1]]
    out[i] = { species = assert(species, row[1]), level = row[2], iv = SKILL }
  end
  return out
end

function OwnTrainers:install()
  local trainers = self.engine.Trainers.pack().trainers
  for i, fight in ipairs(self.region.story.fights) do
    trainers[self:number(i)] = {
      name = fight.name, className = "TRAINER", class = self.classes[fight.class], pic = self.picture(fight.front),
      gender = 0, aiFlags = CLEVER, party = self:party(fight), dialogs = {},
    }
  end
end

-- From a script: RESULT is 1 when the player lost.  The story goes on.
function OwnTrainers:fight(index, ctx, adapters)
  local engine, fight, number, over = self.engine, self.region.story.fights[index], self:number(index), false
  local function text(words) return engine.TextIR.fromAscii(words) end
  engine.Trainers.pack().trainers[number].party = self:party(fight)
  engine.Natives.awaitState(ctx, function() return over end)
  adapters.startTrainerBattle(engine.Trainers.foeFromId(number), function(result)
    engine.Flags.setVar(engine.Space.store, ctx, RESULT, result == "win" and 0 or 1)
    over = true
  end, {
    trainerId = number, defeatText = text(fight.texts.defeat), victoryText = text(fight.texts.victory),
    -- What FireRed's first rival asks for: heal, and no way back to a CENTER.
    earlyRival = true, rivalFlags = 1, noWhiteout = true,
  })
  return false
end

-- A special for each, by the fight's name.
function OwnTrainers:specials()
  local out = {}
  for i, fight in ipairs(self.region.story.fights) do
    out[fight.id] = self.region.specials + i
    self.engine.Natives.ALLOW["special:" .. out[fight.id]] = function(ctx, adapters)
      return self:fight(i, ctx, adapters)
    end
  end
  return out
end

return OwnTrainers
