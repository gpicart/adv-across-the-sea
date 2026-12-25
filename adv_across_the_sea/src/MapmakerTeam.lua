-- The mapmaker's battles among the game's trainers.  He took his first
-- POKéMON from the same three as the player: the one that loses to theirs.
local MapmakerTeam = {}
MapmakerTeam.__index = MapmakerTeam

local LOSES_TO = { grass = "water", fire = "grass", water = "fire" }
local FIRST = "first"
local CLASS = "TRAINER_CLASS_RIVAL" -- for its song in battle, and its prize
local CLEVER = 7 -- the AI of the games' rivals: no useless moves, and the best one

-- `story`: Mapmaker.lua.  `starterVars[region]`: where the game keeps which
-- of the three the player's was.
function MapmakerTeam.new(engine, story, starters, starterVars, picture)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ engine = engine, story = story, starters = starters, starterVars = starterVars,
    picture = picture, species = names.species.byName, class = names.trainer_classes.byName[CLASS] }, MapmakerTeam)
end

-- His own first POKéMON in a region, as grown as it is at `level`.  Before
-- there is a save nobody has chosen, and it goes by the first of the three.
function MapmakerTeam:first(regionId, level)
  local store = self.engine.Space.store
  local number = store and store.vars[self.starterVars[regionId]]
  return self.starters:grown(regionId, LOSES_TO[self.starters:kindOf(regionId, number)], level)
end

function MapmakerTeam:party(meeting)
  local out = {}
  for i, row in ipairs(meeting.team) do
    local name, level = row[1], row[2]
    local species = name == FIRST and self:first(meeting.region, level) or self.species[name]
    out[i] = { species = species, level = level, iv = 0 }
  end
  return out
end

function MapmakerTeam:number(index) return self.story.OWN.trainer + index - 1 end

function MapmakerTeam:install()
  local trainers = self.engine.Trainers.pack().trainers
  for i, meeting in ipairs(self.story.meetings) do
    trainers[self:number(i)] = {
      name = self.story.NAME, className = self.story.CLASS, class = self.class, pic = self.picture, gender = 0,
      aiFlags = CLEVER, party = self:party(meeting), dialogs = {},
    }
  end
end

-- `done(lost)`.  Losing does not send the player back: the story goes on.
function MapmakerTeam:fight(index, texts, adapters, done)
  local trainers, number = self.engine.Trainers, self:number(index)
  trainers.pack().trainers[number].party = self:party(self.story.meetings[index])
  adapters.startTrainerBattle(trainers.foeFromId(number), function(result) done(result ~= "win") end, {
    trainerId = number, defeatText = texts.defeat, victoryText = texts.victory,
    -- What FireRed's first rival asks for: heal, and no way back to a CENTER.
    earlyRival = true, rivalFlags = 1, noWhiteout = true,
  })
end

return MapmakerTeam
