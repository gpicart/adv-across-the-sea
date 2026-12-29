-- Whose mother lives in each region's first house.  The player's is that of
-- the region where the story began.  In a region that the boat took them to
-- she is the mother of somebody else: of the one who sets out from there in
-- its games, and is neither the player nor the rival.
--
-- What the games and Johto's story say in her house and on her phone has
-- other words for that (src/MotherWords.lua, and `elsewhere` in a `say` of
-- src/OwnScripts.lua), with {MOM}, her name, and {KID}, her child's.
local Mothers = {}
Mothers.__index = Mothers

Mothers.NAME = "MOM"

local GIRL = 1

-- By region: her child, for the character `me` ("red", "may"...) and whether
-- the player is a girl.  When the player and the rival are the two there are,
-- it is somebody else of that region's stories.
local KIDS = {
  -- As at the top of MT. SILVER (src/SilverPass.lua).
  kanto = function(me) return me == "red" and "LEAF" or "RED" end,
  -- Emerald's rival is always the one of the other house.
  hoenn = function(me, isGirl)
    if isGirl then return me == "may" and "SAPPHIRE" or "MAY" end
    return me == "brendan" and "RUBY" or "BRENDAN"
  end,
  -- The friend next door is LYRA, or ETHAN (src/NewBarkFriend.lua).
  johto = function(me) return (me == "ethan" or me == "lyra") and "KRIS" or "ETHAN" end,
}

-- `characters`: src/Characters.lua; `cameByBoat(region)`: whether the player
-- first got to a region on the boat (Voyage:cameTo).
function Mothers.new(engine, characters, cameByBoat)
  return setmetatable({ engine = engine, characters = characters, cameByBoat = cameByBoat, texts = {} }, Mothers)
end

function Mothers:isYours(region) return not self.cameByBoat(region) end

function Mothers:kid(region)
  local character = self.characters:current()
  local session = self.engine.Runtime.getSession() or {}
  local isGirl = (character and character.gender or tonumber(session.gender)) == GIRL
  return KIDS[region](character and character.id or isGirl and "may" or "brendan", isGirl)
end

-- What she is called.
function Mothers:name(region)
  return self:isYours(region) and Mothers.NAME or self:kid(region) .. "'s " .. Mothers.NAME
end

function Mothers:fill(region, words)
  return (words:gsub("{(%u+)}", { MOM = self:name(region), KID = self:kid(region) }))
end

-- What she says: `own` to her child, and `elsewhere`, when it is another
-- thing, to who is not.
function Mothers:words(region, own, elsewhere)
  if self:isYours(region) then return own end
  return self:fill(region, elsewhere or own)
end

-- The text `key` of a script has other words where she is not the player's.
function Mothers:addText(region, key, elsewhere) self.texts[key] = { region = region, words = elsewhere } end

-- The first line of a text of a game, to find it by: where a text is changes
-- from one version to another.
local function firstLine(ir)
  local out = {}
  for _, piece in ipairs(ir) do
    if piece.t == "text" then
      out[#out + 1] = piece.s
    elseif piece.t == "player" then
      out[#out + 1] = "{PLAYER}"
    else
      break
    end
  end
  return table.concat(out)
end

-- The texts of a game, `texts` by key, that `rows` (src/MotherWords.lua) has
-- other words for.  `isTheirs(key)`: whether a text is of that region.
function Mothers:addGame(region, texts, rows, isTheirs)
  for key, ir in pairs(texts) do
    local elsewhere = isTheirs(key) and type(ir) == "table" and rows[firstLine(ir)]
    if elsewhere then self:addText(region, key, elsewhere) end
  end
end

function Mothers:instead(key)
  local row = self.texts[key]
  if not row or self:isYours(row.region) then return nil end
  return self.engine.TextIR.fromAscii(self:fill(row.region, row.words))
end

-- Scripts ask for their texts in one place, and the engine's screens in
-- another.
function Mothers:install()
  local machine, texts = self.engine.Vm, self.engine.RomText
  local getText, ir = machine.getText, texts.ir
  function machine.getText(vm, key) return self:instead(key) or getText(vm, key) end
  function texts.ir(key) return self:instead(key) or ir(key) end
end

return Mothers
