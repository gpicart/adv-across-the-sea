-- The people, words and battles of a region written here, put among
-- Emerald's.  Its story (src/JohtoStory.lua) says what is kept in the save.
local folder = (...):gsub("[^.]+$", "")
local BirdShadow = require(folder .. "BirdShadow")
local FruitTrees = require(folder .. "FruitTrees")
local JohtoItems = require(folder .. "JohtoItems")
local OwnCalendar = require(folder .. "OwnCalendar")
local OwnEvents = require(folder .. "OwnEvents")
local OwnObstacles = require(folder .. "OwnObstacles")
local OwnScripts = require(folder .. "OwnScripts")
local OwnVisits = require(folder .. "OwnVisits")
local PhoneTrainers = require(folder .. "PhoneTrainers")
local RegionWarps = require(folder .. "RegionWarps")
local ScriptRows = require(folder .. "ScriptRows")
local StarterGift = require(folder .. "StarterGift")

local OwnStory = {}
OwnStory.COMMON = { BIRD_SHADOW_SEEN = BirdShadow.SEEN } -- flags of the three regions
OwnStory.__index = OwnStory

-- `trainers`: src/OwnTrainers.lua; `pictures`: src/OwnPictures.lua; `host`:
-- { region, event_objects }, the region whose people walk here too;
-- `firsts`: the species of the region's three by type; `others`: what gives
-- its scripts more specials (src/OwnCalendar.lua).
function OwnStory.new(region, engine, trainers, pictures, host, firsts, others)
  local names = engine.Constants.of(engine.GameVersion.get())
  local self = setmetatable({ region = region, engine = engine, trainers = trainers, pictures = pictures, host = host,
    firsts = firsts, others = others, comesBack = {}, flags = {}, vars = {}, names = names,
    songs = names.songs.byName }, OwnStory)
  for _, person in ipairs(PhoneTrainers[region.id]) do self.comesBack[person.trainer] = true end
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

-- The picture of somebody of a place, and the region its number is read for.
function OwnStory:sprite(who)
  if who == FruitTrees.WHO then return self.names.event_objects.byName[FruitTrees.PICTURE], self.region.id end
  local own = self.pictures.numbers[who]
  if own then return self.region.sprites + own, self.region.id end
  return assert(self.host.event_objects.byName[who], who) + self.host.region.sprites, self.host.region.id
end

-- `whoIs`: those who are somebody else by who is being played, as New Bark's
-- "friend"; each function gives the name of who they are now.
function OwnStory:install(whoIs)
  local engine, region = self.engine, self.region
  local load, resolve = engine.Flags.loadInto, engine.Space.resolveObjectGraphicsId
  function engine.Flags.loadInto(store, saved)
    local loaded = load(store, saved)
    self:seed(store)
    return loaded
  end
  local changing = {}
  for name, now in pairs(whoIs) do changing[region.sprites + self.pictures.numbers[name]] = now end
  function engine.Space.resolveObjectGraphicsId(person, neighbor)
    if not person or person.region ~= region.id then return resolve(person, neighbor) end
    local id = tonumber(person.graphicsId)
    return changing[id] and region.sprites + self.pictures.numbers[changing[id]()] or id
  end
end

local NURSE, HEALER = { 7, 4 }, 1 -- where the player stands in front of her, and her number

-- Where they wake up after losing, by number: in the Centers (`healAt` when it
-- is another cell), and at home, with a `script` of its own there.
function OwnStory.heals(region)
  local out = {}
  for _, place in ipairs(region.places) do
    if place.heal then
      local at = place.healAt or NURSE
      out[region.heals + place.heal] = { map = place.id, x = at[1], y = at[2], healerLocalId = HEALER }
    end
    local bed = place.bed
    if bed then
      out[region.heals + bed.heal] = { map = place.id, x = bed.x, y = bed.y, healerLocalId = bed.healer, isHome = true,
        script = region.id .. ":" .. place.id .. ":" .. bed.script }
    end
  end
  return out
end

-- The rows that give one of the three on the table: `key` starts the names of
-- the scripts of src/StarterGift.lua; `lookInBall`: src/ElmsTable.lua.
function OwnStory:giving(key, kind, lookInBall)
  for number, name in pairs(self.region.story.TYPES) do
    if name == kind then
      return {
        { op = "setflag", [1] = self.names.flags.byName.FLAG_SYS_POKEMON_GET },
        { op = "setvar", [1] = self.vars.STARTER, [2] = number },
        { op = "setvar", [1] = OwnScripts.ARGUMENT, [2] = number },
        { op = "special", [1] = lookInBall },
        { op = "call", target = key .. "give", [1] = key .. "give" },
      }
    end
  end
end

-- What the region's shops sell, by the name of each list.
function OwnStory:marts()
  local out, items = {}, self.names.items.byName
  self.engine.Marts.ensure()
  for name, list in pairs(self.region.story.marts) do
    local key, row = self.region.id .. ":mart:" .. name, {}
    for i, item in ipairs(list) do row[i] = assert(items[item], item) end
    self.engine.Marts._byKey[key] = { key = key, items = row }
    out[name] = key
  end
  return out
end

-- Everything a step can name (src/OwnScripts.lua).
function OwnStory:words(key, bundle, out)
  local names, own = self.names, OwnCalendar.install(self.region, self.engine, self.others)
  local obstacles = OwnObstacles.new(self.region, bundle, function(who) return self:sprite(who) end, out)
  return {
    flags = setmetatable({}, { __index = function(_, name)
      return self.flags[name] or OwnStory.COMMON[name] or names.flags.byName[name]
    end }),
    vars = self.vars, firstVar = self.region.vars, firstList = self.region.lists, fights = self.trainers:specials(),
    trainers = self.trainers:numbers(), fightOf = function(id) return self.trainers:named(id) end,
    items = setmetatable(JohtoItems.numbers(), { __index = names.items.byName }),
    species = names.species.byName, songs = self.songs,
    specials = names.specials.byName,
    mapNumber = function(id) return self.region.mapGroups, RegionWarps.numberOf(self.region, id) end,
    scriptOf = function(map, number) return bundle.events[map].objects[number].scriptKey end,
    obstacle = function(who) return obstacles:scriptOf(who) end,
    signOf = function(map, number) return bundle.events[map].bgEvents[number].scriptKey end,
    takesBack = function(...) return self.trainers:takesBack(...) end,
    comesBack = function(fight) return self.comesBack[fight] end,
    marts = self:marts(), own = own,
    gives = function(kind) return self:giving(key, kind, own.lookInBall) end,
  }
end

function OwnStory:busyNumber(busy)
  return busy.crystal and self.songs[busy.crystal] or assert(self.songs[busy.song], busy.song)
end

-- What is done on the way into a place: a Center is where the player wakes up
-- from then on, and `busySong` = { unless = <flag>, song } is heard instead of
-- the place's own until the flag is set; with `since`, a list of flags, only
-- once all of them are.  `crystal` names the song for whoever has Crystal's.
-- `arrives`: the script that goes on after it, if the place has one.
function OwnStory:arrival(place, writer, arrives)
  local key, rows = self.region.id .. ":" .. place.id .. ":arrival", {}
  local last = arrives and ScriptRows.jump(arrives) or { op = "end" }
  if place.heal then rows[1] = { op = "setrespawn", [1] = self.region.heals + place.heal } end
  local busy = place.busySong
  if busy then
    local after = key .. "After"
    local function skipIf(flag, isSet)
      rows[#rows + 1] = { op = "checkflag", [1] = assert(self.flags[flag], flag) }
      rows[#rows + 1] = { op = "goto_if", cond = isSet, target = after, [1] = isSet, [2] = after }
    end
    skipIf(busy.unless, 1)
    for _, flag in ipairs(busy.since or {}) do skipIf(flag, 0) end
    rows[#rows + 1] = { op = "savebgm", [1] = self:busyNumber(busy) }
    writer.out.scripts[after] = { last }
  end
  if #rows == 0 then return arrives end
  rows[#rows + 1] = last
  writer.out.scripts[key] = rows
  return key
end

-- A place that is one of the host region's inside keeps its nurse, its
-- scripts, and who else it says.  In a Center the player wakes up after
-- losing (`heal`).
function OwnStory:eventsOf(place, bundle, writer)
  local like, before = place.like and bundle.events[place.like], {}
  for i, person in ipairs(like and like.objects or {}) do
    if place.keep == "all" or i <= (place.keep or 0) then before[i] = person end
  end
  local out = OwnEvents.of(self.region, place, writer, function(who) return self:sprite(who) end, before)
  if like then out.mapScripts.onResume = like.mapScripts.onResume end
  out.mapScripts.onTransition = self:arrival(place, writer, out.mapScripts.onTransition)
  return out
end

function OwnStory:addAll(bundle)
  local key, out = self.region.id .. ":first:", { scripts = {}, texts = {}, elsewhere = {} }
  local specials, writer = self.names.specials.byName, OwnScripts.new(self:words(key, bundle, out), out)
  for _, place in ipairs(self.region.places) do
    bundle.events[place.id] = self:eventsOf(place, bundle, writer)
  end
  OwnVisits.add(self.region, bundle.events, writer, function(who) return self:sprite(who) end)
  self.trainers:install()
  for name, rows in pairs(StarterGift.giving(key,
    { name = specials.ChangePokemonNickname, nameInPc = specials.ChangeBoxPokemonNickname })) do
    out.scripts[name] = rows
  end
  for name, words in pairs(StarterGift.texts(key)) do out.texts[name] = words end
  for name, rows in pairs(out.scripts) do rawset(bundle.scripts, name, rows) end
  for name, words in pairs(out.texts) do bundle.text[name] = self.engine.TextIR.fromAscii(words) end
  self.elsewhere = out.elsewhere
end

return OwnStory
