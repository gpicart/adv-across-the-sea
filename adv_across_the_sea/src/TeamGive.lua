-- ITEM > GIVE from the team: in the bag, A gives the item to the POKéMON that
-- was chosen and goes back to the team, as in the games.  The engine opens
-- the same menu as on the map, with USE and TOSS, and asks whom to give it to.
local TeamGive = {}
TeamGive.__index = TeamGive

-- `engine`: BagMenu, BagSkin, PartyMenu, ItemUse, TextIR and Kit.
function TeamGive.new(engine) return setmetatable({ engine = engine }, TeamGive) end

-- The item A is pressed on, when it is for one of the team.
function TeamGive:asked(menu, input)
  if menu._location ~= "party" or menu.mode ~= "list" or not self.engine.PartyMenu.open then return nil end
  if menu._open or menu._switch or menu._exit or not input:wasPressed("a") then return nil end
  return menu.list()[menu.cursor]
end

-- The one it has goes to the bag, if the player says YES.
function TeamGive:askSwitch(gift, prompt, done)
  local party, use = self.engine.PartyMenu, self.engine.ItemUse
  local pages = self.engine.TextIR.splitPages(tostring(prompt), true)
  local question = table.remove(pages)
  local function ask()
    party.showYesNo(question, function(isYes)
      if not isYes then return done() end
      local _, said = use.switchHeld(gift.session, gift.bag, gift.item, gift.slot, gift.source)
      party.showMessage(said, done)
    end)
  end
  if #pages > 0 then return party.showMessage(table.concat(pages, "\f"), ask) end
  ask()
end

-- On the team's screen, once the bag is closed.
function TeamGive:give(gift, kind, prompt)
  local party = self.engine.PartyMenu
  local function done() party.mode = "list" end
  party.cursor = gift.slot
  if kind == "switch" then return self:askSwitch(gift, prompt, done) end
  if kind == "give" then
    prompt = self.engine.ItemUse.giveHeld(gift.session, gift.bag, gift.item, gift.slot, gift.source)
  end
  party.showMessage(prompt, done)
end

function TeamGive:choose(menu, row)
  local use = self.engine.ItemUse
  local gift = { session = menu._session, bag = menu._bag, item = row.id, slot = self.engine.PartyMenu.cursor,
    source = use.partyGiveSource(menu._bag) }
  local kind, _, prompt = use.checkGive(gift.session, gift.item, gift.slot)
  self.engine.Kit.playSe("SE_SELECT")
  if kind == "cant_hold" then return menu.showMessage(prompt) end
  menu._exit = { k = 0, curtain = false, cb = function()
    menu.close()
    self:give(gift, kind, prompt)
  end }
end

-- Before the POKéPAD's bag, which goes over it: it is for Emerald's too.
function TeamGive:install()
  local skin, bag = self.engine.BagSkin, self.engine.BagMenu
  local handle = skin.handleInput
  function skin.handleInput(input, given)
    local menu = given or bag
    local row = input and self:asked(menu, input)
    if row then return self:choose(menu, row) end
    return handle(input, given)
  end
end

return TeamGive
