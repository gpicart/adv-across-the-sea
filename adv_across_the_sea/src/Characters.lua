-- Who the player can be: the two of Emerald and the ones each region brings
-- (`characters` in src/Regions.lua).  The choice is made in NEW GAME and kept
-- in the save.  Whether they are a boy or a girl is still the game's own
-- `gender`, which everything that is said goes by.
--
--   id       kept in the save: fixed
--   gender   0 a boy, 1 a girl
--   front    their picture among Emerald's trainers, by name
--
-- And those of a region:
--
--   back     the number of their back in battle, in Emerald
--   stands   them standing, among Emerald's people
--   walks    how the names of their sheets begin in the region's game
--   mapIcon  their face on the town map, in its import
--
-- Those who are in no game, because we draw them, have instead:
--
--   picture  their name among the people drawn for the region: their number is
--            that of their picture, of their back and of them standing
--   moves    the number of the back in Emerald that they move like
--   drawn    how they are drawn on the map (src/CharacterWalk.lua)
local Characters = {}
Characters.__index = Characters

local KEY = "character"

Characters.HOST = {
  { id = "brendan", name = "BRENDAN", gender = 0, front = "TRAINER_PIC_BRENDAN" },
  { id = "may", name = "MAY", gender = 1, front = "TRAINER_PIC_MAY" },
}

-- `save`: the mod's own values in the save, with get and set.
function Characters.new(regions, save)
  local self = setmetatable({ list = {}, byId = {}, save = save }, Characters)
  for _, region in ipairs(regions) do
    for _, character in ipairs(region.characters) do self:add(character, region) end
  end
  for _, character in ipairs(Characters.HOST) do self:add(character, nil) end
  return self
end

function Characters:add(character, region)
  local index = #self.list + 1
  self.list[index] = character
  self.byId[character.id] = { character = character, region = region, index = index }
end

-- The number of the pictures of someone we draw.
function Characters:pictureOf(character)
  local region = self.byId[character.id].region
  for number, name in ipairs(region.drawn.order) do
    if name == character.picture then return region.sprites + number end
  end
end

function Characters:first() return self.byId[self.list[1].id] end

-- The number of the first one of a region; nil is Emerald.
function Characters:firstOf(region)
  for i, character in ipairs(self.list) do
    if self.byId[character.id].region == region then return i end
  end
end

-- Chosen in NEW GAME, before there is a save to keep it in.
function Characters:choose(character) self.chosen = character.id end

function Characters:forget() self.chosen = nil end

-- Writes the choice in a new game's save.
function Characters:keep(modId, session)
  if not self.chosen then return end
  session.modData = session.modData or {}
  session.modData[modId] = session.modData[modId] or {}
  session.modData[modId][KEY] = self.chosen
  self.chosen = nil
end

-- Who is being played, and the region they come from: nil for Emerald's own
-- two, and for a save made before there was a choice.
function Characters:current()
  local entry = self.byId[self.chosen or self.save:get(KEY)]
  if entry then return entry.character, entry.region end
end

-- The one of Emerald that the engine takes them for.
function Characters.hostOf(character) return Characters.HOST[character.gender + 1] end

return Characters
