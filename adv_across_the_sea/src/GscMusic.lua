-- The songs of Crystal in Johto, played by the band of Emerald: which one is
-- for each moment is in src/JohtoMusic.lua.  They are read from the player's
-- own import of Crystal, Gold or Silver, and arranged (src/GscArranger.lua)
-- the first time that each one is heard.
local folder = (...):gsub("[^.]+$", "")
local GscArranger = require(folder .. "GscArranger")
local GscAudio = require(folder .. "GscAudio")
local GscScore = require(folder .. "GscScore")
local GscSongs = require(folder .. "GscSongs")
local JohtoMusic = require(folder .. "JohtoMusic")
local RegionRanges = require(folder .. "RegionRanges")
local SongDeck = require(folder .. "SongDeck")
local SongJingles = require(folder .. "SongJingles")
local SongUnder = require(folder .. "SongUnder")

local GscMusic = { GAMES = GscAudio.GAMES }
GscMusic.__index = GscMusic

-- Their numbers: over those of the game's songs, and under those that a script
-- takes for a variable (0x4000).
local FIRST = 0x3C00
local NIGHT, DAY = 18, 4 -- hours
local TRAINERS = "trainers"

-- `import` is a src/RegionImport.lua of one of GAMES; without one, or if it
-- has no songs, this is nil.  `here()` is whether the player is in Johto and
-- `hour()` what time it is.
function GscMusic.new(region, engine, import, here, hour)
  local audio = import and GscAudio.new(import)
  if not audio then return nil end
  local self = setmetatable({ region = region, engine = engine, audio = audio, here = here, hour = hour }, GscMusic)
  self.numbers, self.names = {}, {}
  for name in pairs(GscSongs.byName) do
    if audio:find("Music_" .. name) or audio:find(name) then self.names[#self.names + 1] = name end
  end
  table.sort(self.names)
  for i, name in ipairs(self.names) do self.numbers[name] = FIRST + i end
  self.deck = SongDeck.new(engine.Audio, engine.M4aPlayer, function(number) return self:read(number) end)
  return self
end

-- A song and its notes, by its number.
function GscMusic:read(number)
  local name = self.names[number - FIRST]
  if not name then return nil end
  local song = self.audio:find("Music_" .. name) or self.audio:find(name)
  return GscArranger.arrange(GscScore.read(self.audio, song), GscSongs.byName[name])
end

-- The numbers of `list` by those of Emerald's songs that they stand in for.
function GscMusic:byNumber(list)
  local out, ids = {}, self.engine.Audio.songs()
  for name, song in pairs(list) do
    for _, start in ipairs({ "MUS_", "MUS_RG_" }) do
      local id = ids[start .. name]
      if id then out[id] = self.numbers[song] end
    end
  end
  return out
end

-- Emerald's songs by name, for what is written for Johto: with ours where
-- there is one.  A name of Crystal's (src/GscSongs.lua) gives that song.
function GscMusic:songs(byName)
  local instead = self:byNumber(JohtoMusic.INSTEAD)
  return setmetatable({}, { __index = function(_, name)
    local id = byName[name]
    return id and (instead[id] or id) or self.numbers[name]
  end })
end

-- The same for src/RegionMusic.lua, that asks a src/RegionNumbers.lua.
function GscMusic:regional(numbers)
  local instead = self:byNumber(JohtoMusic.INSTEAD)
  return {
    to = numbers.to,
    regional = function(_, id) return instead[id] or numbers:regional(id) end,
  }
end

function GscMusic:placeSongs(maps)
  for _, place in ipairs(self.region.places) do
    local number = self.numbers[JohtoMusic.ofPlace(place.id)]
    if number then maps[place.id].music = number end
  end
end

function GscMusic:kindOf(trainer)
  local row = self.engine.Trainers.get(tonumber(trainer))
  return row and row.className
end

function GscMusic:isNight()
  local hour = self.hour()
  return hour >= NIGHT or hour < DAY
end

function GscMusic:wrapBattles()
  local bridge, start = self.engine.BattleBridge, self.engine.BattleBridge.start
  function bridge.start(mod, game, foe, opts, ...)
    if self.here() and opts and not (opts.song or opts.link) then
      local wild = opts.wild and foe and tonumber(foe.species)
      local kind = not opts.wild and self:kindOf(opts.trainerId)
      if wild or kind then opts.song = self.numbers[JohtoMusic.ofBattle(wild, kind, self:isNight())] end
    end
    return start(mod, game, foe, opts, ...)
  end
end

function GscMusic:wrapMeetings()
  local sight, meeting = self.engine.TrainerSight, self.engine.TrainerSight.encounterMusic
  function sight.encounterMusic(trainer)
    if not RegionRanges.owns(self.region, TRAINERS, trainer) then return meeting(trainer) end
    return self.numbers[JohtoMusic.ofMeeting(self:kindOf(trainer))] or meeting(trainer)
  end
end

-- What the engine itself plays, as the song of a victory.
function GscMusic:wrapMoments()
  local audio, playSong = self.engine.Audio, self.engine.Audio.playSong
  local instead = self:byNumber(JohtoMusic.INSTEAD)
  function audio.playSong(id, ...)
    return playSong(self.here() and instead[audio.resolveSong(id)] or id, ...)
  end
end

-- The jingles that sound over a song: the game's, and ours in their place.
function GscMusic:softJingles(jingles)
  local soft = {}
  for id, number in pairs(jingles) do
    if JohtoMusic.OVER[self.names[number - FIRST]] then soft[id], soft[number] = true, true end
  end
  return soft
end

function GscMusic:install()
  local audio, jingles = self.engine.Audio, self:byNumber(JohtoMusic.JINGLES)
  self.deck:install()
  SongJingles.new(audio, self.engine.M4aPlayer, self.deck, jingles, self.here):install()
  SongUnder.new(audio, self:softJingles(jingles), self.here):install()
  self:wrapMoments()
  self:wrapBattles()
  self:wrapMeetings()
end

return GscMusic
