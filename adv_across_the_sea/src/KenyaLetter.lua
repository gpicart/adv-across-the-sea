-- The letter of Route 35's gate: KENYA the SPEAROW carries it as any POKéMON
-- carries MAIL, so it is read, taken off and kept as the player wants.  The
-- officer (src/PlaceGates.lua) writes it again when nobody on the team has it,
-- and his friend (src/PlaceRoute31.lua) keeps it.
local folder = (...):gsub("[^.]+$", "")
local OwnCalendar = require(folder .. "OwnCalendar")

local KenyaLetter = {}
KenyaLetter.__index = KenyaLetter

--   kenyaRoom     1 when one more POKéMON fits in the team: MAIL does not go
--                 into a BOX
--   kenyaComes    the last one of the team is KENYA, with the letter
--   kenyaLetter   1 when somebody on the team has the letter; 2 when somebody
--                 had free hands and has it now: the texts say who; or 0
--   kenyaRead     1 when somebody on the team had it, and gave it; or 0
KenyaLetter.NAMES = { "kenyaRoom", "kenyaComes", "kenyaLetter", "kenyaRead" }
KenyaLetter.NOBODY, KenyaLetter.CARRIED, KenyaLetter.WRITTEN = 0, 1, 2

local PAPER = "ITEM_WOOD_MAIL" -- with a SLAKOTH, for somebody who is always asleep
local BIRDS = { "SPECIES_SPEAROW", "SPECIES_FEAROW" }
local NAME, WRITER, WRITERS_ID = "KENYA", "RANDY", 1001 -- as in Crystal
-- Words of the game's own list, two in each line and one in the last:
-- HEY, THERE FRIEND / WAKE UP AND / COME OVER SOMETIME / YOU SLEEP / NON-STOP.
local WORDS = { 2062, 2611, 5644, 3605, 2088, 7173, 2562, 5684, 5165 }

function KenyaLetter.new(engine) return setmetatable({ engine = engine }, KenyaLetter) end

function KenyaLetter:session() return self.engine.Runtime.getSession() end
function KenyaLetter:team() return self:session().party end
function KenyaLetter:names() return self.engine.Constants.of(self.engine.GameVersion.get()) end

local function isOurs(letter)
  return letter and letter.playerName == WRITER and letter.trainerId == WRITERS_ID
end

function KenyaLetter:carrier()
  local mail = self.engine.Mail
  for _, mon in ipairs(self:team()) do
    if mail.monHasMail(mon) and isOurs(mail.get(self:session(), mon.mail)) then return mon end
  end
end

function KenyaLetter:give(mon)
  local mail = self.engine.Mail
  local paper = self:names().items.byName[PAPER]
  local letter = mail.clear(nil)
  letter.words = { unpack(WORDS) }
  letter.playerName, letter.trainerId = WRITER, WRITERS_ID
  letter.species, letter.itemId, letter.design = mon.species, paper, mail.designOf(paper)
  return mail.giveMailToMon2(self:session(), mon, letter) ~= mail.MAIL_NONE
end

local function isFree(mon)
  return not mon.isEgg and (tonumber(mon.item or mon.heldItem) or 0) == 0
end

-- Who can take it: a SPEAROW before any other.
function KenyaLetter:hands()
  local byName, other = self:names().species.byName, nil
  for _, mon in ipairs(self:team()) do
    if isFree(mon) then
      for _, bird in ipairs(BIRDS) do
        if mon.species == byName[bird] then return mon end
      end
      other = other or mon
    end
  end
  return other
end

function KenyaLetter:write(ctx, adapters)
  if self:carrier() then return KenyaLetter.CARRIED end
  local mon = self:hands()
  if not (mon and self:give(mon)) then return KenyaLetter.NOBODY end
  local name = self.engine.Pokemon.displayName(mon)
  if adapters and adapters.setStringVar then adapters.setStringVar(1, name) end
  ctx.stringVars[1] = name
  return KenyaLetter.WRITTEN
end

function KenyaLetter:comes()
  local team = self:team()
  local mon = team[#team]
  mon.nickname = NAME
  self:give(mon)
end

function KenyaLetter:read()
  local mon = self:carrier()
  if mon then self.engine.Mail.takeMailFromMon(self:session(), mon) end
  return mon and 1 or 0
end

function KenyaLetter:handlers()
  local function answer(ctx, value)
    self.engine.Flags.setVar(self.engine.Space.store, ctx, OwnCalendar.RESULT, value)
    return false
  end
  return {
    kenyaRoom = function(ctx) return answer(ctx, #self:team() < self.engine.Mail.PARTY_SIZE and 1 or 0) end,
    kenyaComes = function() self:comes() return false end,
    kenyaLetter = function(ctx, adapters) return answer(ctx, self:write(ctx, adapters)) end,
    kenyaRead = function(ctx) return answer(ctx, self:read()) end,
  }
end

return KenyaLetter
