-- How the player's character is drawn on the map, whatever they are doing.
-- Emerald asks for a sheet by the state of the player; for a region's
-- character it is one of their own, or one painted for them
-- (src/CharacterSheets.lua), which gets a number of its own.  Those we draw,
-- who are in no game, do everything with a body lent to them
-- (src/HeroClothes.lua), so all of theirs are painted.
local folder = (...):gsub("[^.]+$", "")
local CharacterSheets = require(folder .. "CharacterSheets")
local Characters = require(folder .. "Characters")
local HeroClothes = require(folder .. "HeroClothes")

local CharacterWalk = {}
CharacterWalk.__index = CharacterWalk

local FIRST_PAINTED, AFTER_PAINTED = 19000, 20000 -- past Kanto's own; Advance Wild's begin where they end
local ROW = 20 -- painted sheets a character may have
local HEIGHT = 32
local STEPS = 9 * 32 * HEIGHT * 4 -- the bytes of the frames of somebody who walks
local ROOT = "data/generated/gba/ow/"

-- By state, the end of a sheet's name or the recipe it is painted with.
local OF_REGION = {
  NORMAL = { paint = "walking" }, MACH_BIKE = { own = "BIKE" }, ACRO_BIKE = { paint = "tricks" },
  SURFING = { own = "SURF" }, UNDERWATER = { paint = "diving" }, FIELD_MOVE = { own = "FIELD_MOVE" },
  FISHING = { own = "FISH" }, WATERING = { paint = "watering" }, VS_SEEKER = { own = "VS_SEEKER" },
  VS_SEEKER_BIKE = { own = "VS_SEEKER_BIKE" },
}
local OF_HOST = { VS_SEEKER = { paint = "seeking" }, VS_SEEKER_BIKE = { paint = "seekingOnBike" } }
local OF_DRAWN = {
  NORMAL = { paint = "walking" }, MACH_BIKE = { paint = "BIKE" }, ACRO_BIKE = { paint = "tricks" },
  SURFING = { paint = "SURF" }, UNDERWATER = { paint = "diving" }, FIELD_MOVE = { paint = "FIELD_MOVE" },
  FISHING = { paint = "FISH" }, WATERING = { paint = "watering" }, VS_SEEKER = { paint = "VS_SEEKER" },
  VS_SEEKER_BIKE = { paint = "VS_SEEKER_BIKE" },
}
local SEEKING = { vs_seeker = "VS_SEEKER", vs_seeker_bike = "VS_SEEKER_BIKE" }
-- By number: the recipes, and the sheets that are only dressed.
local PAINTED = { "walking", "tricks", "diving", "watering", "seeking", "seekingOnBike",
  "BIKE", "SURF", "FIELD_MOVE", "FISH", "VS_SEEKER", "VS_SEEKER_BIKE" }
local POSITION = {}
for i, name in ipairs(PAINTED) do POSITION[name] = i end

-- Emerald's sheets that lend a piece, by the end of their name.
local LENT = { ["lent.acro"] = "ACRO_BIKE", ["lent.dive"] = "UNDERWATER", ["lent.pail"] = "WATERING" }

-- `sources[region.id]`: { import, numbers } of each region.  The Vs. Seeker
-- is lent by the first character of the first region.
function CharacterWalk.new(characters, sources, engine)
  local self = setmetatable({ characters = characters, sources = sources, engine = engine }, CharacterWalk)
  self.host = engine.Constants.of(engine.GameVersion.get())
  return self
end

-- A sheet of a region's character by the end of its name: its number there.
function CharacterWalk:ownNumber(entry, what)
  local names = self.sources[entry.region.id].numbers.from.event_objects.byName
  return names[entry.character.walks .. what]
end

function CharacterWalk:hostNumber(character, what)
  return self.host.event_objects.byName[("OBJ_EVENT_GFX_%s_%s"):format(Characters.hostOf(character).name, what)]
end

-- The number of the sheet for a state; nil when it is Emerald's business.
function CharacterWalk:sheetFor(character, state)
  local entry = self.characters.byId[character.id]
  local sheet = (character.drawn and OF_DRAWN or entry.region and OF_REGION or OF_HOST)[state]
  if not sheet then return nil end
  if sheet.own then return self:ownNumber(entry, sheet.own) + entry.region.sprites end
  return FIRST_PAINTED + entry.index * ROW + POSITION[sheet.paint]
end

-- Walking, whoever it is.
function CharacterWalk:standing(character)
  return self:sheetFor(character, "NORMAL") or self:hostNumber(character, "NORMAL")
end

-- The files --------------------------------------------------------------------

function CharacterWalk:hostSheet(number)
  local cache = self.engine.Dataset.cache()
  return self:decode(cache:read(ROOT .. number .. ".meta"), cache:read(ROOT .. number .. ".rgba"))
end

function CharacterWalk:regionSheet(entry, what)
  local import, number = self.sources[entry.region.id].import, self:ownNumber(entry, what)
  return self:decode(import:read(ROOT .. number .. ".meta"), import:read(ROOT .. number .. ".rgba"))
end

function CharacterWalk:decode(meta, pixels)
  local sheet = assert(self.engine.OwExtract.decodeMeta(meta))
  sheet.pixels = pixels
  return sheet
end

-- One we draw, in a sheet of whom they have the body of.  `drawn` says whose:
-- { art, body, twin }, the drawing and the names of two characters whose
-- sheets show the same things in their hands.
function CharacterWalk:dressed(character, what)
  local drawn, byId = character.drawn, self.characters.byId
  local body, twin = self:regionSheet(byId[drawn.body], what), self:regionSheet(byId[drawn.twin], what)
  local sheet = HeroClothes.dress(drawn.art, what, body, twin)
  for key, value in pairs(body) do
    if sheet[key] == nil then sheet[key] = value end
  end
  sheet.palette, sheet.mappedReflectionPalette = HeroClothes.palettes(drawn.art)
  return sheet
end

-- Standing and walking, for whoever we draw when it is not the player.
function CharacterWalk:steps(id)
  return self:dressed(self.characters.byId[id].character, "NORMAL").pixels:sub(1, STEPS)
end

function CharacterWalk:ownSheet(entry, what)
  if entry.character.drawn then return self:dressed(entry.character, what) end
  return self:regionSheet(entry, what)
end

-- Finds a sheet by the name a recipe gives it, reading each only once.
function CharacterWalk:sheets(entry)
  local own = entry.region and { walk = "NORMAL", bike = "BIKE" } or { throw = "FIELD_MOVE", bike = "MACH_BIKE" }
  local found = {}
  return function(name)
    if found[name] then return found[name] end
    local what = name:match("^own%.(.+)$")
    if name == "lent.seeker" then found[name] = self:regionSheet(self.characters:first(), "VS_SEEKER")
    elseif not what then found[name] = self:hostSheet(self:hostNumber(entry.character, LENT[name]))
    elseif entry.region then found[name] = self:ownSheet(entry, own[what])
    else found[name] = self:hostSheet(self:hostNumber(entry.character, own[what])) end
    return found[name]
  end
end

local function isPainted(number) return number ~= nil and number >= FIRST_PAINTED and number < AFTER_PAINTED end

function CharacterWalk:painted(number)
  local at = number - FIRST_PAINTED
  local character = self.characters.list[math.floor(at / ROW)]
  local name = PAINTED[at % ROW]
  if character and name then return self.characters.byId[character.id], name end
end

-- One of the two files of a sheet.
function CharacterWalk:file(sheet, number, extension)
  if extension == "rgba" then return sheet.pixels end
  sheet.graphicsId = number
  return self.engine.OwExtract.encodeMeta(sheet)
end

-- Both files of a painted sheet; its colours are those of who it is of.
function CharacterWalk:paint(number, extension)
  local entry, name = self:painted(number)
  if not entry then return nil end
  local recipe = CharacterSheets.RECIPES[name]
  if not recipe then return self:file(self:dressed(entry.character, name), number, extension) end
  local sheetOf = self:sheets(entry)
  if extension == "rgba" then return CharacterSheets.paint(name, sheetOf).pixels end
  local like, meta = sheetOf(entry.region and "own.walk" or "own.throw"), {}
  for key, value in pairs(like) do meta[key] = value end
  meta.width, meta.height, meta.frameCount = CharacterSheets.widthOf(name, sheetOf), HEIGHT, #recipe.frames
  return self:file(meta, number, extension)
end

function CharacterWalk:wrapCache(cache)
  local read, exists, spec = cache.read, cache.exists, cache.assetWorkerSpec
  local function numberIn(rel)
    local number, extension = rel:match("/ow/(%d+)%.(%a+)$")
    number = tonumber(number)
    if isPainted(number) then return number, extension end
  end
  function cache.read(own, rel)
    local number, extension = numberIn(rel)
    if number then return self:paint(number, extension) end
    return read(own, rel)
  end
  function cache.exists(own, rel)
    local number = numberIn(rel)
    if number then return self:painted(number) ~= nil end
    return exists(own, rel)
  end
  -- Painted on the main thread: the engine's worker only knows files.
  function cache.assetWorkerSpec(own, root, kind, key)
    if kind == "sprite" and isPainted(tonumber(key)) then return nil end
    return spec(own, root, kind, key)
  end
end

-- Which one is drawn ------------------------------------------------------------

function CharacterWalk:wrapStates(owSprites)
  local stateOf, numberOf = owSprites.avatarState, owSprites.avatarGraphicsId
  function owSprites.avatarState(player)
    local state = stateOf(player)
    return state == "FIELD_MOVE" and SEEKING[player.fieldMoveKind] or state
  end
  function owSprites.avatarGraphicsId(state, isFemale, avatars, who)
    local character = (who or "player") == "player" and self.characters:current()
    local number = character and self:sheetFor(character, state)
    if number then return number end
    return numberOf(OF_HOST[state] and "FIELD_MOVE" or state, isFemale, avatars, who)
  end
  -- Decorating a secret base Emerald draws its own two with a doll.
  local getDraw = owSprites.getDraw
  function owSprites.getDraw(number, ...)
    local character, region = self.characters:current()
    if region and number == self:hostNumber(character, "DECORATING") then
      number = self:sheetFor(character, "NORMAL")
    end
    return getDraw(number, ...)
  end
end

-- Their reflection in the water --------------------------------------------------

local function rgb(color)
  local function channel(value) return math.floor(value % 32 * 255 / 31 + 0.5) end
  return { channel(color), channel(math.floor(color / 32)), channel(math.floor(color / 1024)) }
end

local function colorsOf(palette)
  local out = {}
  for i = 0, 15 do out[i + 1] = rgb(palette[i] or 0) end
  return out
end

-- Emerald's list of who is reflected how, with this character's sheets after
-- it: like those of Emerald's own character, in their own colours.
function CharacterWalk:addReflections(manifest, entry)
  local sheet = self:ownSheet(entry, "NORMAL")
  if not sheet.mappedReflectionPalette then return end
  local tag = FIRST_PAINTED + entry.index * ROW
  manifest.palettes[tag] = colorsOf(sheet.palette)
  manifest.palettes[tag + 1] = colorsOf(sheet.mappedReflectionPalette)
  manifest.playerReflections[tag] = tag + 1
  for state in pairs(OF_REGION) do
    local like = manifest.gfx[self:hostNumber(entry.character, OF_HOST[state] and "FIELD_MOVE" or state)]
    local row = {}
    for key, value in pairs(like) do row[key] = value end
    row.paletteTag = tag
    manifest.gfx[self:sheetFor(entry.character, state)] = row
  end
end

function CharacterWalk:wrapReflections(fieldEffects)
  local list, done = fieldEffects.fc, nil
  function fieldEffects.fc()
    local manifest = list()
    if manifest and manifest ~= done then
      done = manifest
      for _, entry in pairs(self.characters.byId) do
        if entry.region then self:addReflections(manifest, entry) end
      end
    end
    return manifest
  end
end

function CharacterWalk:install()
  self:wrapCache(self.engine.Dataset.cache())
  self:wrapStates(self.engine.OwSprites)
  self:wrapReflections(self.engine.FieldEffects)
end

return CharacterWalk
