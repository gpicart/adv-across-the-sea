-- The mapmaker's battles among the game's trainers.  He took his first
-- POKéMON from the same three as the player: the one that loses to theirs.
local MapmakerSongs = require((...):gsub("[^.]+$", "") .. "MapmakerSongs")

local MapmakerTeam = {}
MapmakerTeam.__index = MapmakerTeam

local LOSES_TO = { grass = "water", fire = "grass", water = "fire" }
local RANK = { normal = 0, hard = 1, ultra = 2 }
local AHEAD, TOP = 2, 100 -- levels: his first one's over the others, and the last there is
local BERRY, LATE_BERRY = "ITEM_ORAN_BERRY", "ITEM_SITRUS_BERRY" -- what it holds
local IVS = { [0] = 12, 20, 31 } -- how good they are, by RANK
local CLASS = "TRAINER_CLASS_RIVAL" -- for its prize
local CLEVER = 7 -- the AI of the games' rivals: no useless moves, and the best one

-- `story`: Mapmaker.lua.  `starterVars[region]`: where the game keeps which
-- of the three the player's was.  `looks`: his picture, `difficulty()`,
-- "hard", "ultra" or anything else, and the `layers` of the AI he thinks with.
function MapmakerTeam.new(engine, story, starters, starterVars, looks)
  local names = engine.Constants.of(engine.GameVersion.get())
  return setmetatable({ engine = engine, story = story, starters = starters, starterVars = starterVars,
    picture = looks.picture, difficulty = looks.difficulty, layers = looks.layers, able = looks.able,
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

-- A list of moves written in one line.
function MapmakerTeam:known(words)
  local out = {}
  for name in words:gmatch("%S+") do out[#out + 1] = assert(self.moves["MOVE_" .. name], name) end
  return out
end

-- Places are as strong as they are, and he as the player's best when that is
-- more: the regions can be played in any order.
function MapmakerTeam:level(meeting)
  local best, session = 0, self.engine.Runtime.getSession()
  if not meeting.part then return meeting.level end
  local team = session and self.able(session.party) or {}
  for _, mon in ipairs(team) do best = math.max(best, tonumber(mon.level) or 0) end
  return math.min(TOP - AHEAD, math.max(meeting.level, best - AHEAD))
end

function MapmakerTeam:early(meeting, rank, kind)
  local out = {}
  for _, row in ipairs(self.story.parties.early[kind][meeting.stage + 1]) do
    if rank >= RANK[row.from or "normal"] then
      out[#out + 1] = { species = self.species[row[1]], level = meeting.level, moves = self:movesOf(row) }
    end
  end
  return out
end

-- What one is at a level, and whether it grows no more.
function MapmakerTeam:grown(name, level)
  local line, now, isLast = self.story.parties.lines[name], name, true
  for _, step in ipairs(line) do
    if level >= step[1] then now = step[2] else isLast = false end
  end
  return assert(self.species["SPECIES_" .. now], now), isLast
end

function MapmakerTeam:late(meeting, level, kind)
  local out = {}
  for _, row in ipairs(self.story.parties.late[kind]) do
    if meeting.part > 1 or not row.isLate then
      local species, isLast = self:grown(row[1], level)
      local moves = isLast and row.final or meeting.part == 1 and row.half or row.moves
      out[#out + 1] = {
        species = species, level = level, moves = self:known(moves),
        heldItem = row.item and self.items["ITEM_" .. row.item],
      }
    end
  end
  return out
end

-- His first one: with the moves of its level until it has grown up.
function MapmakerTeam:first(meeting, level, kind)
  local trio = self.starters:trio(meeting.region)
  local knows = meeting.part and level >= self.story.parties.GROWN and self.story.parties.firsts[trio.id][kind]
  return {
    species = self.starters:grown(meeting.region, kind, level), level = level,
    moves = knows and self:known(knows) or nil, heldItem = self.items[meeting.part and LATE_BERRY or BERRY],
  }
end

function MapmakerTeam:party(meeting)
  local rank, kind, level = RANK[self.difficulty()] or 0, self:kind(meeting.region), self:level(meeting)
  local out = meeting.part and self:late(meeting, level, kind) or self:early(meeting, rank, kind)
  out[#out + 1] = self:first(meeting, level + AHEAD, kind)
  for _, mon in ipairs(out) do mon.iv = IVS[rank] end
  return out
end

function MapmakerTeam:number(index) return self.story.OWN.trainer + index - 1 end

function MapmakerTeam:owns(number)
  local index = (tonumber(number) or 0) - self.story.OWN.trainer + 1
  return self.story.battles[index] ~= nil
end

-- What a battle with a trainer sounds like, if it is his.
function MapmakerTeam:songOf(number)
  return self:owns(number) and (self.song or MapmakerSongs.BATTLE) or nil
end

function MapmakerTeam:install()
  local trainers = self.engine.Trainers.pack().trainers
  for i, meeting in ipairs(self.story.battles) do
    trainers[self:number(i)] = {
      name = self.story.NAME, className = self.story.CLASS, class = self.class, pic = self.picture, gender = 0,
      aiFlags = CLEVER, aiMods = self.layers, party = self:party(meeting), dialogs = {},
    }
  end
end

-- `done(lost)`; `song` when it is not that of all his battles.  Losing does
-- not send the player back: the story goes on.
function MapmakerTeam:fight(index, texts, adapters, done, song)
  self.song = song
  local trainers, number = self.engine.Trainers, self:number(index)
  trainers.pack().trainers[number].party = self:party(self.story.battles[index])
  adapters.startTrainerBattle(trainers.foeFromId(number), function(result) done(result ~= "win") end, {
    trainerId = number, defeatText = texts.defeat, victoryText = texts.victory,
    -- What FireRed's first rival asks for: heal, and no way back to a CENTER.
    earlyRival = true, rivalFlags = 1, noWhiteout = true,
  })
end

return MapmakerTeam
