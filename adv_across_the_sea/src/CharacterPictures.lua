-- The player's character outside the map: in battle, on the trainer card, in
-- the Hall of Fame, the Pokedex, the town map and the few scenes where
-- Emerald draws its own two by name.  Emerald has the pictures and the backs
-- of Red and Leaf among its own, so what changes is which one is asked for.
local folder = (...):gsub("[^.]+$", "")
local Characters = require(folder .. "Characters")
local HeroClothes = require(folder .. "HeroClothes")
local Pixels = require(folder .. "Pixels")

local CharacterPictures = {}
CharacterPictures.__index = CharacterPictures

local FRONT = "data/generated/gba/trainers/front/%d.rgba"
local SPEECH = "data/generated/gba/birch/%s.png"
local MAP_ICON = "data/generated/gba/rse/region_map/%s_icon.png"
local CARD = "rse/trainer_card"
local SIZE = 64
-- A face on the town map: where the head of 24 begins in it, and the chin,
-- which on the map is the body's.
local ICON = { size = 16, left = -4, top = 1 }
local CHIN = { "........dFFFFFFd........", ".........######........." }

function CharacterPictures.new(characters, sources, engine)
  local self = setmetatable({ characters = characters, sources = sources, engine = engine, cards = {}, faces = {} },
    CharacterPictures)
  self.readFront = engine.Kit and engine.Kit.rgbaImage -- as Emerald's, before wrapKit
  self.host = engine.Constants.of(engine.GameVersion.get())
  return self
end

-- A region's character, when that is who is being played.
function CharacterPictures:visitor()
  local character, region = self.characters:current()
  if region then return character, region end
end

function CharacterPictures:front(character)
  if character.picture then return self.characters:pictureOf(character) end
  return self.host.trainer_classes.byName[character.front]
end

-- Them standing on the map.
function CharacterPictures:standing(character)
  if character.picture then return self.characters:pictureOf(character) end
  return self.host.event_objects.byName[character.stands]
end

-- The picture `number`, or the character's when it is the one of whom Emerald
-- takes them for.
function CharacterPictures:frontFor(number)
  local character = self:visitor()
  if character and tonumber(number) == self:front(Characters.hostOf(character)) then return self:front(character) end
  return number
end

function CharacterPictures:wrapTrainers(trainerPic)
  local front = trainerPic.front
  function trainerPic.front(number) return front(self:frontFor(number)) end
  for _, name in ipairs({ "back", "backAnims", "backIdleFrame" }) do
    local own = trainerPic[name]
    trainerPic[name] = function(number)
      local character = self:visitor()
      if character and (tonumber(number) or 0) == character.gender then
        number = name ~= "back" and character.moves or character.back or self.characters:pictureOf(character)
      end
      return own(number)
    end
  end
end

-- Theirs, whoever is being played: NEW GAME shows them all, and the last game
-- is still there then.
function CharacterPictures:picture(character)
  return self.readFront(FRONT:format(self:front(character)), SIZE, SIZE)
end

function CharacterPictures:pixels(character)
  return self.engine.Dataset.cache():read(FRONT:format(self:front(character)))
end

-- What Emerald reads as a file with the name of one of its two.
function CharacterPictures:named(path)
  local character, region = self:visitor()
  if not character then return nil end
  local host = Characters.hostOf(character).id
  if path == SPEECH:format(host) then return self:picture(character) end
  if path ~= MAP_ICON:format(host) then return nil end
  if character.drawn then return self:face(character) end
  return self.sources[region.id].import:picture(character.mapIcon)
end

-- The face of someone we draw, for the town map.
function CharacterPictures:face(character)
  local art = character.drawn.art
  self.faces[character.id] = self.faces[character.id] or Pixels.image(ICON.size, ICON.size, function(pixels)
    pixels:stamp(art.head.front, art.colors, ICON.left, ICON.top)
    pixels:stamp(CHIN, art.colors, ICON.left, ICON.top + HeroClothes.FACE)
  end)
  return self.faces[character.id]
end

-- The card's list with the character's picture in it, made once for each.
function CharacterPictures:card(manifest)
  local character = self:visitor()
  if not (character and manifest) then return manifest end
  local kept = self.cards[character.id]
  if not kept or kept.of ~= manifest then
    local card = setmetatable({ pics = {} }, { __index = manifest })
    for gender, number in pairs(manifest.pics) do card.pics[gender] = self:frontFor(number) end
    kept = { of = manifest, card = card }
    self.cards[character.id] = kept
  end
  return kept.card
end

function CharacterPictures:wrapKit(kit)
  local image, rgbaImage, manifest = kit.image, kit.rgbaImage, kit.manifest
  function kit.image(path) return path and self:named(path) or image(path) end
  function kit.rgbaImage(path, width, height)
    local number = path:match("/trainers/front/(%d+)%.rgba$")
    return rgbaImage(number and FRONT:format(self:frontFor(number)) or path, width, height)
  end
  function kit.manifest(name)
    if name == CARD then return self:card(manifest(name)) end
    return manifest(name)
  end
end

-- Emerald has Red and Leaf standing too, for those who came by the cable: in
-- contests and in the cable car they are drawn with those.
function CharacterPictures:wrapScenes(contest, cableCar)
  local contestant, template = contest.contestantFromMon, cableCar.owTemplate
  local names = self.host.event_objects.byName
  function contest.contestantFromMon(...)
    local out, character = contestant(...), self:visitor()
    if out and character then out.trainerGfxId = self:standing(character) end
    return out
  end
  function cableCar.owTemplate(car, number, callback)
    local character = self:visitor()
    if character and callback and number == names["OBJ_EVENT_GFX_RIVAL_" .. Characters.hostOf(character).name
      .. "_NORMAL"] then number = self:standing(character) end
    return template(car, number, callback)
  end
end

function CharacterPictures:install()
  self:wrapTrainers(self.engine.TrainerPic)
  self:wrapKit(self.engine.Kit)
  self:wrapScenes(self.engine.Contest, self.engine.CableCar)
end

return CharacterPictures
