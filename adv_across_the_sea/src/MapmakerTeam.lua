-- The mapmaker's battles among the game's trainers.  He took his first
-- POKéMON from the same three as the player: the one that loses to theirs.
local MapmakerTeam = {}
MapmakerTeam.__index = MapmakerTeam

local LOSES_TO = { grass = "water", fire = "grass", water = "fire" }
local RANK = { normal = 0, hard = 1, ultra = 2 }
local AHEAD, BERRY = 2, "ITEM_ORAN_BERRY" -- what his first one has over the others
local IVS = { [0] = 12, 20, 31 } -- how good they are, by RANK
local CLASS = "TRAINER_CLASS_RIVAL" -- for its song in battle, and its prize
local CLEVER = 7 -- the AI of the games' rivals: no useless moves, and the best one

-- `story`: Mapmaker.lua.  `starterVars[region]`: where the game keeps which
-- of the three the player's was.  `looks`: his picture, `difficulty()`,
-- "hard", "ultra" or anything else, and the `layers` of the AI he thinks with.
function MapmakerTeam.new(engine, story, starters, starterVars, looks)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ engine = engine, story = story, starters = starters, starterVars = starterVars,
    picture = looks.picture, difficulty = looks.difficulty, layers = looks.layers,
    moves = names.moves.byName, items = names.items.byName,
    species = names.species.byName, class = names.trainer_classes.byName[CLASS] }, MapmakerTeam)
end

-- The type of his own first POKéMON in a region.  Before there is a save
-- nobody has chosen, and it goes by the first of the three.
function MapmakerTeam:kind(regionId)
  local store = self.engine.Space.store
  return LOSES_TO[self.starters:kindOf(regionId, store and store.vars[self.starterVars[regionId]])]
end

-- A row's own moves; without them it has those of its level.
function MapmakerTeam:movesOf(row)
  if not row.moves then return nil end
  local out = {}
  for i, name in ipairs(row.moves) do out[i] = self.moves[name] end
  return out
end

function MapmakerTeam:party(meeting)
  local out, rank, kind = {}, RANK[self.difficulty()] or 0, self:kind(meeting.region)
  for _, row in ipairs(self.story.parties[kind][meeting.stage + 1]) do
    if rank >= RANK[row.from or "normal"] then
      out[#out + 1] = {
        species = self.species[row[1]], level = meeting.level, iv = IVS[rank], moves = self:movesOf(row),
      }
    end
  end
  local level = meeting.level + AHEAD
  out[#out + 1] = {
    species = self.starters:grown(meeting.region, kind, level), level = level, iv = IVS[rank],
    heldItem = self.items[BERRY],
  }
  return out
end

function MapmakerTeam:number(index) return self.story.OWN.trainer + index - 1 end

function MapmakerTeam:owns(number)
  local index = (tonumber(number) or 0) - self.story.OWN.trainer + 1
  return self.story.meetings[index] ~= nil
end

function MapmakerTeam:install()
  local trainers = self.engine.Trainers.pack().trainers
  for i, meeting in ipairs(self.story.meetings) do
    trainers[self:number(i)] = {
      name = self.story.NAME, className = self.story.CLASS, class = self.class, pic = self.picture, gender = 0,
      aiFlags = CLEVER, aiMods = self.layers, party = self:party(meeting), dialogs = {},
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
