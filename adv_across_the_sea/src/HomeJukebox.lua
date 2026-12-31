-- The JUKEBOX of the player's homes: the song each room has instead of its
-- own, picked among those of the RADIO of every region (src/RadioSongs.lua).
-- It sounds from the moment the player comes in, and is written in the save.
-- The RADIO, while it is on, is heard over it.
local folder = (...):gsub("[^.]+$", "")
local RadioSongs = require(folder .. "RadioSongs")

local HomeJukebox = {}
HomeJukebox.__index = HomeJukebox

local KEY, ID, FADE = "jukebox", "jukebox", 4

-- In the order they are seen, and where the map of a home begins to say which
-- region is its own.
HomeJukebox.REGIONS = { "kanto", "johto", "hoenn" }
local PREFIXES = { FR_ = "kanto", JO_ = "johto", EM_ = "hoenn" }

-- The songs of a region that this game has, each one once: { id, name, song,
-- isBattle }.
local function heardOf(songs, numbers)
  local out, seen = {}, {}
  local function add(song, isBattle)
    local id = numbers[song.song]
    if not id or seen[id] then return end
    seen[id] = true
    out[#out + 1] = { id = id, name = song.name, song = song.song, isBattle = isBattle }
  end
  for _, song in ipairs(songs.chill) do add(song, false) end
  add(songs.march, false)
  add(songs.lullaby, false)
  for _, song in ipairs(songs.battle) do add(song, true) end
  return out
end

-- `engine`: Audio, Map; `own`: save, the mod's values; clerks
-- (src/HomeClerks.lua), that knows where it is; bases (src/HoennBases.lua);
-- songs, the engine's numbers by name; hasJohto; crystal, those of Johto's
-- own songs, or nil.
function HomeJukebox.new(engine, own)
  local self = setmetatable({ engine = engine, own = own, lists = {} }, HomeJukebox)
  for _, region in ipairs(HomeJukebox.REGIONS) do
    if region ~= "johto" then
      self.lists[#self.lists + 1] = { region = region, songs = heardOf(RadioSongs[region], own.songs) }
    elseif own.hasJohto then
      local songs = own.crystal and RadioSongs.johto or RadioSongs.johtoLent
      self.lists[#self.lists + 1] = { region = region, songs = heardOf(songs, own.crystal or own.songs) }
    end
  end
  return self
end

-- What was picked in a home: { region, song }, or nothing.
function HomeJukebox:kept(home) return (self.own.save:get(KEY) or {})[home] end

function HomeJukebox:find(kept)
  for number, list in ipairs(self.lists) do
    for at, song in ipairs(list.region == kept.region and list.songs or {}) do
      if song.song == kept.song then return song.id, number, at end
    end
  end
end

-- The song of a map, when there is a JUKEBOX in it and it is on.
function HomeJukebox:of(mapId)
  if not mapId then return end
  local home = self.own.bases.homeOf(mapId)
  local kept = self:kept(home)
  if not kept or not self.own.clerks:placeIn(home, ID, mapId) then return end
  if home == self.own.bases.HOME and not self.own.bases:isOwn() then return end
  return (self:find(kept))
end

-- Which list and which of its songs is on where the player is, or the list
-- of that region.
function HomeJukebox:place()
  local map = self.engine.Map.current
  local kept = self:kept(self.own.bases.homeOf(map))
  if kept then
    local id, number, at = self:find(kept)
    if id then return number, at end
  end
  for number, list in ipairs(self.lists) do
    if list.region == PREFIXES[map:sub(1, 3)] then return number end
  end
  return 1
end

function HomeJukebox:isHeard()
  local song = self:of(self.engine.Map.current)
  return song ~= nil and self.engine.Audio.currentMapMusic() == song
end

-- `region` and `song` of the lists, or neither for the room's own music.
-- `radio` (src/Radio.lua) is put out, or nothing else would be heard.
function HomeJukebox:pick(region, song)
  local all = {}
  for home, kept in pairs(self.own.save:get(KEY) or {}) do all[home] = kept end
  all[self.own.bases.homeOf(self.engine.Map.current)] = region and { region = region, song = song } or nil
  self.own.save:set(KEY, all)
  if region and self.radio then self.radio:hush() end
  local audio = self.engine.Audio
  audio.fadeOutAndPlay(audio.specialMapSong() or 0, FADE)
end

-- Before src/RadioWaves.lua, that is heard over it.
function HomeJukebox:install(policy)
  local current, coming = policy.currLocationDefaultMusic, policy.warpDestinationMusic
  function policy.currLocationDefaultMusic(ctx)
    return self:of(ctx.location and ctx.location.id) or current(ctx)
  end
  function policy.warpDestinationMusic(ctx, there)
    return self:of(there and there.id) or coming(ctx, there)
  end
end

return HomeJukebox
