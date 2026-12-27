-- What the POKéPAD's BOXES show, read from the engine's storage: the box or
-- the team, the POKéMON under the cursor, the list over them, and what the
-- game says.  src/PadBoxScreen.lua draws it, and src/PadBoxes.lua puts it in
-- the game.
local folder = (...):gsub("[^.]+$", "")
local BoxItems = require(folder .. "BoxItems")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadBoxKeys = require(folder .. "PadBoxKeys")
local SummaryFacts = require(folder .. "SummaryFacts")

local PadBoxView = {}
PadBoxView.__index = PadBoxView

local TITLE, SLOTS = 0, 30
local MODES = { browse = true, action_menu = true, box_menu = true, pick_box = true, deposit_box_full = true,
  pick_wallpaper = true, party_drawer = true, message = true }
-- Where each word is in the engine's list of them.
local WORDS = { CANCEL = 0, STORE = 1, WITHDRAW = 2, MOVE = 3, SUMMARY = 6, RELEASE = 7, ["SWITCH BOX"] = 9,
  WALLPAPER = 10, NAME = 11, TAKE = 12 }
local FRIENDS = 22 -- the wallpaper a friend gives; the others go after it

-- What can be done with a box: NAME is ours, for the engine has it only in
-- Ruby and Sapphire.
PadBoxView.BOX_ROWS = { "SWITCH BOX", "WALLPAPER", "NAME", "CANCEL" }

-- `engine`: RomText, Storage, PcChrome, ReleaseSeq and what
-- src/SummaryFacts.lua asks for; `limit`: src/LevelLimit.lua.
function PadBoxView.new(engine, limit)
  return setmetatable({ engine = engine, limit = limit, facts = SummaryFacts.new(engine) }, PadBoxView)
end

function PadBoxView.knows(menu) return MODES[menu.mode] ~= nil end

function PadBoxView:text(key, ctx) return PadBagTalk.flat(self.engine.RomText.plain(key, ctx)) end

function PadBoxView:word(name)
  return WORDS[name] and PadBagTalk.flat(self.engine.RomText.at("sMenuTexts", WORDS[name])) or name
end

local function isOnTeam(menu)
  return menu.mode == "party_drawer" or menu.drawerOpen and menu.mode ~= "browse"
end

-- The POKéMON under the cursor, even with another one in the hand.
function PadBoxView.under(menu)
  local session = menu._session
  if isOnTeam(menu) then return session.party[menu.partyCursor] end
  local storage = session.storage
  return menu.cursorSlot > 0 and storage.boxes[storage.currentBox].mons[menu.cursorSlot] or nil
end

local function countOf(box)
  local count = 0
  for slot = 1, SLOTS do count = count + (box.mons[slot] and 1 or 0) end
  return count
end

local function rowsOf(self, names, chosen)
  local out = { chosen = chosen }
  for index, name in ipairs(names) do out[index] = self:word(name) end
  return out
end

function PadBoxView:wallpapers(menu)
  local names, out = self.engine.PcChrome.wallpaperNames(), { chosen = menu.wallpaperCursor }
  for index = 1, #names do out[index] = PadBagTalk.flat(self.engine.RomText.at("sMenuTexts", FRIENDS + index)) end
  local walda = menu._session.waldaPhrase
  if type(walda) == "table" and walda.unlocked and self.engine.PcChrome.hasFriends() then
    out[#out + 1] = PadBagTalk.flat(self.engine.RomText.at("sMenuTexts", FRIENDS))
  end
  return out
end

-- Goodbye: the question, the two things it says, and how far up it is.
function PadBoxView:release()
  local release = self.engine.ReleaseSeq
  if not release.isActive() then return end
  local name = { dynamic = { [0] = self.engine.Pokemon.displayName(release.mon) } }
  if release.state == "confirm" then
    return { text = self:text("gText_ReleaseThisPokemon"), cursor = release.yesNoCursor,
      answers = { self:text("gText_Yes"), self:text("gText_No") } }
  end
  if release.state == "released" then return { text = self:text("gText_PkmnWasReleased", name) } end
  if release.state == "bye" then return { text = self:text("gText_ByeByePkmn", name) } end
  return nil, { slot = release.slotIdx, mon = release.mon, share = math.min(1, release.animT / 0.8) }
end

function PadBoxView:said(menu)
  if menu.mode == "message" then return { text = PadBagTalk.flat(menu._status or "") } end
  if menu.mode == "deposit_box_full" then return { text = self:text("gText_BoxIsFull2") } end
  return self:release()
end

-- The fourteen, to choose one.
function PadBoxView:picker(menu, boxes)
  if menu.mode ~= "pick_box" and menu.mode ~= "deposit_box_full" then return end
  local isDeposit = menu._pendingDeposit ~= nil
  return { boxes = boxes, chosen = menu._pickBox, count = countOf(boxes[menu._pickBox]),
    isDeposit = isDeposit,
    title = self:text(isDeposit and "gText_DepositInWhichBox" or "gText_JumpToWhichBox") }
end

-- Whose card is on the left.
function PadBoxView:shown(menu, own)
  if menu._pendingDeposit then return menu._session.party[menu._pendingDeposit.slot] end
  if menu.mode == "action_menu" and menu._actionTarget then return menu._actionTarget.mon end
  if self.engine.ReleaseSeq.isActive() then return self.engine.ReleaseSeq.mon end
  return menu.holdingMon or own.lifted and own.lifted.mon or PadBoxView.under(menu)
end

local function keysOf(menu, own, under, picker)
  local group, inBox = own.group, menu.mode == "browse"
  return PadBoxKeys.of({ mode = menu.mode, isMon = under ~= nil, onTitle = inBox and menu.cursorSlot == TITLE,
    isHolding = menu.holdingMon ~= nil,
    isCarrying = group and group.isCarried,
    isMarking = group ~= nil,
    isItems = menu.subMode == "move_items", hasItem = BoxItems.of(under) ~= nil,
    lifted = own.lifted, isDeposit = picker and picker.isDeposit })
end

-- The item in the hand, or the one under the cursor when items are moved.
function PadBoxView:itemOf(menu, own, under)
  if own.lifted then return self.facts:itemOf(own.lifted.mon) end
  return menu.subMode == "move_items" and under and self.facts:itemOf(under) or nil
end

local function lists(self, menu, own)
  if menu.mode == "action_menu" then return { actions = rowsOf(self, menu._activeActions, menu.actionCursor) } end
  if menu.mode == "box_menu" then return { side = rowsOf(self, PadBoxView.BOX_ROWS, own.boxRow) } end
  return { side = menu.mode == "pick_wallpaper" and self:wallpapers(menu) or nil }
end

-- `own`: what is ours alone: { group, lifted, boxRow }.
function PadBoxView:of(menu, own)
  local storage = self.engine.Storage.ensure(menu._session)
  local box, under = storage.boxes[storage.currentBox], PadBoxView.under(menu)
  local mon, picker = self:shown(menu, own), self:picker(menu, storage.boxes)
  local list, limit = lists(self, menu, own), self.limit and self.limit:now()
  local card = mon and self.facts:card(mon, { _playerState = menu._session }, "party") or nil
  if card then card.isLocked = limit and self.limit:locks(mon, limit) end
  local said, leaving = self:said(menu)
  local onTeam = isOnTeam(menu)
  return {
    box = box, boxes = storage.boxes, id = storage.currentBox, total = #storage.boxes, count = countOf(box),
    most = SLOTS,
    wallpaper = menu.mode == "pick_wallpaper" and menu.wallpaperCursor or box.wallpaper,
    cursor = not onTeam and menu.cursorSlot or nil, isBouncing = menu.hoverFrame == 1,
    onTitle = not onTeam and menu.cursorSlot == TITLE,
    team = { mons = menu._session.party, cursor = onTeam and menu.partyCursor or nil },
    card = card, locks = function(one) return limit and self.limit:locks(one, limit) end,
    holding = menu.holdingMon, group = own.group, lifted = own.lifted, isItems = menu.subMode == "move_items",
    item = self:itemOf(menu, own, under), actions = list.actions, side = list.side, picker = picker,
    said = said, leaving = leaving, keys = keysOf(menu, own, under, picker),
  }
end

return PadBoxView
