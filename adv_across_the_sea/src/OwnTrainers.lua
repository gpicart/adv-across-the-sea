-- The battles of a region written here, among the game's trainers: they are
-- in its story (src/JohtoStory.lua, `fights`).
local folder = (...):gsub("[^.]+$", "")
local OwnDuos = require(folder .. "OwnDuos")
local RegionRanges = require(folder .. "RegionRanges")

local OwnTrainers = {}
OwnTrainers.__index = OwnTrainers

local RESULT, GIRL = 0x800D, 1
local BEATS = { grass = "fire", fire = "water", water = "grass" }
local CLEVER = 7 -- the AI of the games' rivals: no useless moves, and the best one
local PLAIN = 1 -- that of most people: no useless moves
local SKILL = 12 -- how good their POKéMON are, of 31

-- `firsts`: the species of the region's three by type (src/Starters.lua);
-- `picture(name)` the number of a portrait; `host`: the region whose kinds of
-- trainers are found here too; `backs` those of whoever fights beside the
-- player (src/OwnDuos.lua).
function OwnTrainers.new(region, engine, firsts, picture, host, backs)
  local names = engine.Constants.of(engine.GameVersion.get())
  local self = setmetatable({ region = region, engine = engine, firsts = firsts, picture = picture, host = host,
    before = {}, classes = names.trainer_classes.byName, species = names.species.byName, moves = names.moves.byName,
  }, OwnTrainers)
  self.duos = OwnDuos.new(self, engine, backs)
  return self
end

function OwnTrainers:number(index) return self.region.trainers + index end

-- The type of the player's first one here; before there is a save, any.
function OwnTrainers:kind()
  local store, story = self.engine.Space.store, self.region.story
  return story.TYPES[store and store.vars[self.region.vars + story.vars.STARTER] or 0] or story.TYPES[0]
end

-- Those of its level, unless the story names them.
function OwnTrainers:movesOf(row)
  if not row.moves then return nil end
  local out = {}
  for i, name in ipairs(row.moves) do out[i] = assert(self.moves["MOVE_" .. name], name) end
  return out
end

function OwnTrainers:speciesOf(row)
  if row[1] ~= "starter" then return self.species["SPECIES_" .. row[1]] end
  local kind, grown = BEATS[self:kind()], row.grown or 0
  return self.firsts[kind] + (type(grown) == "table" and grown[kind] or grown)
end

function OwnTrainers:party(fight)
  local out = {}
  for i, row in ipairs(fight.party) do
    local species = self:speciesOf(row)
    out[i] = { species = assert(species, row[1]), level = row[2], iv = fight.like and not fight.clever and 0 or SKILL,
      moves = self:movesOf(row) }
  end
  return out
end

-- One of those of the story, by its name and its number in it.
function OwnTrainers:named(id)
  for i, fight in ipairs(self.region.story.fights) do
    if fight.id == id then return fight, i end
  end
  error("no battle is called " .. tostring(id))
end

function OwnTrainers:numbers()
  local out = {}
  for i, fight in ipairs(self.region.story.fights) do out[fight.id] = self:number(i) end
  return out
end

-- One of the host region's of a kind, as "YOUNGSTER": what is theirs because
-- of it (their picture, the money, the song) is taken from the first.  A
-- `woman` is the first with another picture: her games don't always say so.
function OwnTrainers:like(kind, woman)
  local trainers, ids = self.engine.Trainers.pack().trainers, {}
  for id, row in pairs(trainers) do
    if row.className == kind and RegionRanges.owns(self.host, "trainers", id) then ids[#ids + 1] = id end
  end
  table.sort(ids)
  local first = trainers[assert(ids[1], kind)]
  if not woman then return first end
  for _, id in ipairs(ids) do
    if trainers[id].pic ~= first.pic then return trainers[id] end
  end
  error("no woman is a " .. kind)
end

-- The picture of somebody of the host region, by their name.
function OwnTrainers:face(name)
  for id, row in pairs(self.engine.Trainers.pack().trainers) do
    if row.name == name and RegionRanges.owns(self.host, "trainers", id) then return row.pic end
  end
  error("nobody is called " .. name)
end

function OwnTrainers:row(fight)
  local out = { name = fight.name, className = "TRAINER", class = self.classes[fight.class], gender = 0,
    aiFlags = CLEVER, party = self:party(fight), dialogs = {} }
  if fight.like then
    local like = self:like(fight.like, fight.woman)
    for _, field in ipairs({ "className", "class", "pic", "gender", "baseMoney", "encounterMusic", "items" }) do
      out[field] = like[field]
    end
    if fight.woman then out.gender = GIRL end
    out.aiFlags, out.partySize = fight.clever and CLEVER or PLAIN, #out.party
  end
  out.doubleBattle = fight.few ~= nil -- two against two (src/OwnScripts.lua)
  if fight.title then
    out.className = fight.title
  end
  if fight.front then out.pic = self.picture(fight.front) end
  if fight.face then out.pic = self:face(fight.face) end
  if fight.seen then out.pic = assert(self.classes[fight.seen], fight.seen) end
  return out
end

function OwnTrainers:install()
  local trainers = self.engine.Trainers.pack().trainers
  for i, fight in ipairs(self.region.story.fights) do trainers[self:number(i)] = self:row(fight) end
end

-- How a battle is lost, as FireRed's rival has it: with his words and, if it
-- `goesOn`, healed on the spot; the others end at the last CENTER.
local function ending(fight)
  return { earlyRival = true, rivalFlags = fight.goesOn and 1 or 0, noWhiteout = fight.goesOn }
end

-- How a flag is before the battle begins: who loses and wakes up at a CENTER
-- finds whoever had come out for it hidden again.
function OwnTrainers:takesBack(id, flag, was)
  self.before[id] = self.before[id] or {}
  self.before[id][flag] = was
end

function OwnTrainers:asBefore(fight)
  if fight.goesOn then return end
  for flag, was in pairs(self.before[fight.id] or {}) do
    self.engine.Flags.setFlag(self.engine.Space.store, nil, flag, was)
  end
end

-- The party as it is today: it may go by the player's first POKéMON.
function OwnTrainers:refresh(index)
  self.engine.Trainers.pack().trainers[self:number(index)].party = self:party(self.region.story.fights[index])
end

-- What one says when beaten, and after beating the player.
function OwnTrainers:words(fight)
  local text, texts = self.engine.TextIR.fromAscii, fight.texts
  return { defeatText = text(texts.defeat), victoryText = texts.victory and text(texts.victory) }
end

-- One battle against one; `losing`: how it is lost.
function OwnTrainers:alone(fight, adapters, losing, done)
  local _, index = self:named(fight.id)
  local options = self:words(fight)
  for name, value in pairs(losing) do options[name] = value end
  options.trainerId = self:number(index)
  self:refresh(index)
  adapters.startTrainerBattle(self.engine.Trainers.foeFromId(options.trainerId), done, options)
end

-- From a script: RESULT is 1 when the player lost.
function OwnTrainers:fight(index, ctx, adapters)
  local engine, fight, over = self.engine, self.region.story.fights[index], false
  engine.Natives.awaitState(ctx, function() return over end)
  local function done(result)
    if result ~= "win" then self:asBefore(fight) end
    engine.Flags.setVar(engine.Space.store, ctx, RESULT, result == "win" and 0 or 1)
    over = true
  end
  if fight.beside then
    self.duos:fight(fight, adapters, ending(fight), done)
  else
    self:alone(fight, adapters, ending(fight), done)
  end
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
