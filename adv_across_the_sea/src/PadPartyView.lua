-- What the POKéPAD's team shows, read from the engine's party menu: the card
-- of the one under the cursor, a row for each, what can be done and what is
-- asked or said.  src/PadPartyKeys.lua has what the buttons do;
-- src/PadPartyScreen.lua draws it, and src/PadParty.lua puts it in the game.
local folder = (...):gsub("[^.]+$", "")
local PadBagTalk = require(folder .. "PadBagTalk")
local PadPartyKeys = require(folder .. "PadPartyKeys")
local SummaryFacts = require(folder .. "SummaryFacts")

local PadPartyView = {}
PadPartyView.__index = PadPartyView

local FAINTED, GERM = 7, 6 -- the engine's numbers of a state; a germ has no badge here
local OWN = { list = true, switch = true, action = true, item_action = true }
-- Where a locked one says so in the place of its HP.
local WHOLE = { list = true, switch = true, choose = true, choose_multi = true }
local TITLES = { battle_switch = "CHOOSE A POKéMON", battle_faint = "CHOOSE A POKéMON", choose = "CHOOSE A POKéMON",
  softboiled = "GIVE HP TO", use = "USE", give = "GIVE", move_tutor = "TEACH" }
local STATS = { { "HP", "maxHp" }, { "ATTACK", "atk" }, { "DEFENSE", "def" }, { "SP. ATK", "spa" },
  { "SP. DEF", "spd" }, { "SPEED", "spe" } }

-- `engine`: PartyMenu, Pokemon, ItemsData, MoveLearn, RomText and what
-- src/SummaryFacts.lua asks for; `limit`: src/LevelLimit.lua.
function PadPartyView.new(engine, limit)
  return setmetatable({ engine = engine, limit = limit, facts = SummaryFacts.new(engine) }, PadPartyView)
end

function PadPartyView:isMachine(menu)
  return menu._item ~= nil and self.engine.ItemsData.isTm(menu._item)
end

-- What is in hand: { name, icon }.
function PadPartyView:inHand(menu, purpose)
  local engine = self.engine
  if purpose == "move_tutor" then
    local move = engine.MoveLearn.tutorMove(menu._tutor)
    return move and { name = engine.Pokemon.moveName(move) }
  end
  if not menu._item or not (purpose == "use" or purpose == "give") then return end
  local move = purpose == "use" and self:isMachine(menu) and engine.Pokemon.moveFromTmItem(menu._item)
  return { name = move and engine.Pokemon.moveName(move) or engine.ItemsData.displayName(menu._item),
    icon = menu._item }
end

function PadPartyView:locks(mon) return self.limit ~= nil and self.limit:locks(mon) end

-- { text, held, count }; with no text the bar says POKéMON and the time, and
-- `limit`, the level up to which they can battle here.
function PadPartyView:title(menu)
  local purpose = PadPartyKeys.purpose(menu)
  if purpose == "choose_multi" then
    return { text = "CHOOSE " .. menu._chooseMax, count = ("%d of %d"):format(#menu._chooseOrder, menu._chooseMax) }
  end
  if purpose == "choose" and menu._promptMode == "give" then return { text = "GIVE IT TO" } end
  local isLesson = purpose == "use" and self:isMachine(menu)
  return { text = isLesson and TITLES.move_tutor or TITLES[purpose], held = self:inHand(menu, purpose),
    limit = self.limit and self.limit:now() }
end

-- The engine's words on a place, "ABLE!" or "LEARNED".  It keeps them to
-- itself while it asks something, and they would come and go.
local function markOf(menu, place)
  local mode = menu.mode
  if mode == "yesno" and menu._previousMode == "use" then menu.mode = "use" end
  local words = menu.slotDescription(place)
  menu.mode = mode
  words = words and words:upper():gsub("[!.]", ""):gsub("%s+$", "")
  return words ~= "" and words or nil
end

local function orderOf(menu, place)
  for order, chosen in ipairs(menu._chooseOrder or {}) do
    if chosen == place then return order end
  end
end

-- The one that changes places, or gives its HP.
local function donorOf(menu)
  if menu.mode == "switch" then return menu.switchFrom end
  if menu.mode == "softboiled" then return menu._softboiledDonorSlot end
end

function PadPartyView:row(menu, place, mon)
  local seen = self.facts:card(mon, { _playerState = menu._session }, "party")
  local filling = menu._hpAnim
  local ailment = seen.ailment ~= GERM and seen.ailment or 0
  return {
    name = seen.name, isEgg = seen.isEgg, level = seen.level, ailment = ailment, isOut = ailment == FAINTED,
    hp = math.floor(filling and filling.slot == place and filling.current or tonumber(mon.hp) or 0),
    most = tonumber(mon.maxHp) or 1, order = orderOf(menu, place), mark = markOf(menu, place),
    isChosen = menu.cursor == place, isMoving = donorOf(menu) == place,
    isLocked = WHOLE[PadPartyKeys.purpose(menu)] ~= nil and self:locks(mon),
  }
end

function PadPartyView:rows(menu)
  local out = {}
  for place = 1, PadPartyKeys.READY - 1 do
    local mon = menu._party[place]
    out[place] = mon and self:row(menu, place, mon) or false
  end
  return out
end

-- What can be done: { words, isMove } each, the chosen one and, to pick a
-- move, a question over them.
local function actionsOf(menu)
  if menu.mode == "forget" then
    local out = { chosen = menu._forgetCursor, ask = PadBagTalk.flat(menu._forgetPrompt) }
    for index, name in ipairs(menu._forgetMoves) do out[index] = { words = tostring(name) } end
    return out
  end
  local isItem = menu.mode == "item_action"
  if not isItem and menu.mode ~= "action" then return end
  local list, moves = isItem and menu.ITEM_ACTIONS or menu.ACTIONS, not isItem and menu._fieldMoveNames or {}
  local out = { chosen = isItem and menu.itemActionCursor or menu.actionCursor }
  for index, words in ipairs(menu._actionTextsFor(list)) do
    local action = list[index]
    if type(action) == "table" then action = action.action end
    out[index] = { words = words, isMove = action ~= nil and moves[action] ~= nil }
  end
  return out
end

-- After a RARE CANDY: what each stat won first, and then what it is.
local function growthOf(menu)
  if menu.mode ~= "stat_growth" then return end
  local out = { isWon = menu._statGrowthPage == 1 }
  for index, stat in ipairs(STATS) do
    local now = menu._statGrowthNew[stat[2]] or 0
    local value = out.isWon and ("%+d"):format(now - (menu._statGrowthOld[stat[2]] or 0)) or tostring(now)
    out[index] = { name = stat[1], value = value }
  end
  return out
end

-- The box over the bottom: { text, answers, cursor }.
function PadPartyView:said(menu)
  if menu.mode == "yesno" then
    local plain = self.engine.RomText.plain
    return { text = PadBagTalk.flat(menu._yesNoPrompt or ""), cursor = menu._yesNoCursor,
      answers = { plain("gText_Yes"), plain("gText_No") } }
  end
  if menu.mode ~= "message" and menu.mode ~= "stat_growth" then return end
  return { text = PadBagTalk.flat(menu._messageText or "") }
end

local function isLookedAt(menu)
  return OWN[menu.mode] and (PadPartyKeys.purpose(menu) == "list" or menu.mode == "switch")
end

-- An item from the BAG, or a letter from the PC's mailbox.
local function isGiving(menu)
  return menu.mode == "give" or menu.mode == "choose" and menu._promptMode == "give"
end

-- The item the one under the cursor holds: where the team is looked at, and
-- where an item is given, which would take its place.
function PadPartyView:heldBy(menu, mon)
  if not (isLookedAt(menu) or isGiving(menu)) then return end
  return not self.engine.Pokemon.isEgg(mon) and self.facts:itemOf(mon) or nil
end

-- On READY it is still the last one that was chosen.
local function shown(menu)
  local order = menu._chooseOrder or {}
  return menu._party[menu.cursor] or menu._party[order[#order]] or menu._party[1]
end

function PadPartyView:of(menu)
  local mon = shown(menu)
  local card = self.facts:card(mon, { _playerState = menu._session })
  card.isLocked = self:locks(mon)
  return {
    title = self:title(menu), card = card, rows = self:rows(menu),
    actions = actionsOf(menu), growth = growthOf(menu), said = self:said(menu), held = self:heldBy(menu, mon),
    isReady = menu.mode == "choose_multi" and menu.cursor == PadPartyKeys.READY,
    keys = PadPartyKeys.of(menu, self:isMachine(menu)),
  }
end

return PadPartyView
