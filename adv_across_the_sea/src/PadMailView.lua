-- What the POKéPAD's MAILBOX shows, read from the engine's: who wrote each
-- letter, the one under the cursor, what can be done with it and what is asked
-- or said.  src/PadMailScreen.lua draws it, and src/PadPc.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBagView = require(folder .. "PadBagView")

local PadMailView = {}
PadMailView.__index = PadMailView

local BACK = { "B", "Back" }
local ACTIONS = 4
local ASKS = { options = true, confirm_msg = true, confirm = true }
local STATES = { list = true, options = true, confirm_msg = true, confirm = true, message = true,
  reading = true, party = true }

-- `engine`: Mail, ItemsData and RomText.
function PadMailView.new(engine)
  return setmetatable({ engine = engine, above = 0 }, PadMailView)
end

function PadMailView.knows(box) return STATES[box.state] ~= nil end

-- A letter is being read, or the team is there to give it to.
function PadMailView.isUnder(box) return box.state == "reading" or box.state == "party" end

function PadMailView:text(key) return PadBagTalk.flat(self.engine.RomText.plain(key)) end

function PadMailView:letters(box)
  local out, mail = {}, self.engine.Mail
  local pool = mail.pool(box._session) or {}
  for place = mail.PARTY_SIZE + 1, mail.MAIL_COUNT do
    if not mail.isEmpty(pool[place]) then out[#out + 1] = pool[place] end
  end
  return out
end

function PadMailView:rows(letters)
  local out = {}
  for line = 1, math.min(PadBagView.ROWS, #letters + 1 - self.above) do
    local letter = letters[self.above + line]
    out[line] = letter and { name = tostring(letter.playerName or "") }
      or { name = self:text("gText_Cancel2"), isWay = true }
  end
  return out
end

function PadMailView:actions(box)
  local out = { chosen = box.optCursor }
  for index = 1, ACTIONS do
    out[index] = self:text(self.engine.RomText.key("gMailboxMailOptions", index - 1))
  end
  return out
end

-- The box over the bottom: { text, answers, cursor }.
function PadMailView:said(box)
  if box.state == "list" or box.state == "options" or not box._status then return end
  local out = { text = PadBagTalk.flat(box._status) }
  if box.state == "confirm" then
    out.answers, out.cursor = { self:text("gText_Yes"), self:text("gText_No") }, box.yesCursor
  end
  return out
end

function PadMailView:of(box)
  local letters, cursor = self:letters(box), box.scroll + box.row + 1
  self.above = PadBagView.above(self.above, cursor, #letters + 1)
  local letter = letters[cursor]
  return {
    title = self:text("gText_Mailbox"), rows = self:rows(letters), count = #letters + 1, above = self.above,
    cursor = cursor - self.above, letter = letter, said = self:said(box),
    kind = letter and self.engine.ItemsData.displayName(letter.itemId), writer = letter and letter.playerName,
    actions = ASKS[box.state] and self:actions(box) or nil,
    keys = { { "A", (letter or box.state == "options") and "Choose" or "Back" }, letter and BACK },
  }
end

return PadMailView
