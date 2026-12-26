-- The people, words and battles of a region written here, put among
-- Emerald's.  Its story (src/JohtoStory.lua) says what is kept in the save.
local folder = (...):gsub("[^.]+$", "")
local OwnEvents = require(folder .. "OwnEvents")
local OwnScripts = require(folder .. "OwnScripts")
local StarterGift = require(folder .. "StarterGift")

local OwnStory = {}
OwnStory.__index = OwnStory

local GIRL = 1

-- `trainers`: src/OwnTrainers.lua; `pictures`: src/OwnPictures.lua; `host`:
-- { region, event_objects }, the region whose people walk here too;
-- `firsts`: the species of the region's three by type.
function OwnStory.new(region, engine, trainers, pictures, host, firsts)
  local names = engine.Constants.of(engine.GameVersion.get())
  local self = setmetatable({ region = region, engine = engine, trainers = trainers, pictures = pictures, host = host,
    firsts = firsts, flags = {}, vars = {}, names = names }, OwnStory)
  for name, id in pairs(region.story.flags) do self.flags[name] = region.flags + id end
  for name, id in pairs(region.story.vars) do self.vars[name] = region.vars + id end
  return self
end

-- A save that has not met the region yet.
function OwnStory:seed(store)
  local met = self.region.flags + self.region.story.MET
  if store.flags[met] then return end
  store.flags[met] = true
  for _, name in ipairs(self.region.story.start) do store.flags[self.flags[name]] = true end
end

-- Whose friend it is changes who is seen: the one of the two that is not
-- being played.
local function friendOf(engine)
  local session = engine.Runtime.getSession()
  return session and tonumber(session.gender) == GIRL and "gold" or "kris"
end

-- The picture of somebody of a place, and the region its number is read for.
function OwnStory:sprite(who)
  local own = self.pictures.numbers[who]
  if own then return self.region.sprites + own, self.region.id end
  return assert(self.host.event_objects.byName[who], who) + self.host.region.sprites, self.host.region.id
end

function OwnStory:install()
  local engine, region = self.engine, self.region
  local load, resolve = engine.Flags.loadInto, engine.Space.resolveObjectGraphicsId
  function engine.Flags.loadInto(store, saved)
    local loaded = load(store, saved)
    self:seed(store)
    return loaded
  end
  local friend = region.sprites + self.pictures.numbers.friend
  function engine.Space.resolveObjectGraphicsId(person, neighbor)
    if not person or person.region ~= region.id then return resolve(person, neighbor) end
    local id = tonumber(person.graphicsId)
    return id == friend and region.sprites + self.pictures.numbers[friendOf(engine)] or id
  end
end

-- The rows that give one of the region's three: `key` starts the names of the
-- scripts of src/StarterGift.lua.
function OwnStory:giving(key, kind)
  for number, name in pairs(self.region.story.TYPES) do
    if name == kind then
      return {
        { op = "setflag", [1] = self.names.flags.byName.FLAG_SYS_POKEMON_GET },
        { op = "setvar", [1] = self.vars.STARTER, [2] = number },
        { op = "setvar", [1] = StarterGift.SPECIES, [2] = self.firsts[kind] },
        { op = "call", target = key .. "give", [1] = key .. "give" },
      }
    end
  end
end

function OwnStory:addAll(bundle)
  local names, key, out = self.names, self.region.id .. ":first:", { scripts = {}, texts = {} }
  local specials = names.specials.byName
  local writer = OwnScripts.new({
    flags = self.flags, vars = self.vars, fights = self.trainers:specials(), items = names.items.byName,
    songs = names.songs.byName, specials = specials,
    gives = function(kind) return self:giving(key, kind) end,
  }, out)
  for _, place in ipairs(self.region.places) do
    bundle.events[place.id] = OwnEvents.of(self.region, place, writer, function(who) return self:sprite(who) end)
  end
  self.trainers:install()
  for name, rows in pairs(StarterGift.giving(key,
    { name = specials.ChangePokemonNickname, nameInPc = specials.ChangeBoxPokemonNickname })) do
    out.scripts[name] = rows
  end
  for name, words in pairs(StarterGift.texts(key)) do out.texts[name] = words end
  for name, rows in pairs(out.scripts) do rawset(bundle.scripts, name, rows) end
  for name, words in pairs(out.texts) do bundle.text[name] = self.engine.TextIR.fromAscii(words) end
end

return OwnStory
