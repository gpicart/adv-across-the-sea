-- What the POKéPAD's bag asks about an item and what it says, in the game's
-- own words: tossing, storing in the PC, selling, and messages.
local PadBagTalk = {}
PadBagTalk.__index = PadBagTalk

local ASKS = { toss = "gText_TossHowManyVar1s", toss_confirm = "gText_ConfirmTossItems",
  toss_done = "gText_ThrewAwayVar2Var1s", move = "gText_MoveVar1Where", deposit = "gText_DepositHowManyVar1" }

-- `engine`: RomText.
function PadBagTalk.new(engine) return setmetatable({ engine = engine }, PadBagTalk) end

-- On one line; the game cuts its own for a wider window, also after a hyphen.
function PadBagTalk.flat(text) return (tostring(text):gsub("(%a%-)\n", "%1"):gsub("%s*\n%s*", " ")) end

function PadBagTalk:words(key, ...)
  return PadBagTalk.flat(self.engine.RomText.plain(key, { stringVars = { ... } }))
end

function PadBagTalk:money(amount)
  return self:words("gText_PokedollarVar1", tostring(math.floor(tonumber(amount) or 0)))
end

-- Which answer the cursor is on, 1 for YES, while the bag asks for one.
function PadBagTalk.answer(menu)
  if menu.mode == "toss_confirm" then return menu.yesNoCursor end
  if menu.mode == "sell" and menu._sell and menu._sell.state == "confirm" then return menu._sell.yesNo end
end

function PadBagTalk:selling(sale)
  if sale.state ~= "qty" and sale.state ~= "confirm" then return nil end
  local out = { text = PadBagTalk.flat(sale.text) }
  if sale.state == "qty" then out.quantity, out.note = sale.qty, self:money(sale:total()) end
  return out
end

function PadBagTalk:asking(menu, item)
  local mode = menu.mode
  if not ASKS[mode] then return nil end
  local out = { text = self:words(ASKS[mode], item.name, tostring(menu.tossQty)) }
  if mode == "toss" or mode == "deposit" then
    out.quantity, out.note = menu.tossQty, "of " .. (tonumber(item.qty) or 1)
  end
  return out
end

-- About the item: { text, quantity, note, answers, cursor }.
function PadBagTalk:question(menu, item)
  local out
  if menu.mode == "sell" then out = self:selling(menu._sell) else out = self:asking(menu, item) end
  local answer = PadBagTalk.answer(menu)
  if out and answer then
    out.answers, out.cursor = { self:words("gText_Yes"), self:words("gText_No") }, answer
  end
  return out
end

-- What is read in a box of its own.
function PadBagTalk.message(menu)
  if menu.mode == "message" then return menu.messageText end
  if menu.mode == "deposit_done" then return menu._depositText end
  if menu.mode ~= "sell" then return nil end
  local state = menu._sell.state
  return (state == "cant" or state == "done") and menu._sell.text or nil
end

return PadBagTalk
