-- The POKéPAD's team without the game: where the cursor goes, what each row,
-- the title and the bottom say, and what the engine is told of the buttons.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local PadPartyKeys, PadPartyView = Kit.module("PadPartyKeys"), Kit.module("PadPartyView")
local PadParty = Kit.module("PadParty")

local function said(keys)
  local out = {}
  for index, key in ipairs(keys) do out[index] = key[1] .. " " .. key[2] end
  return table.concat(out, ", ")
end

-- The cursor.
local menu = { mode = "list", cursor = 1, _party = { {}, {}, {} } }
t.equal(PadPartyKeys.step(menu, -1), 3, "up from the first is the last")
menu.cursor = 3
t.equal(PadPartyKeys.step(menu, 1), 1, "and there is no CANCEL under it")
menu.mode = "choose_multi"
t.equal(PadPartyKeys.step(menu, 1), 7, "but there is a READY for several")
menu.cursor = 7
t.equal(PadPartyKeys.step(menu, 1), 1, "and the first is after it")
menu.mode, menu.cursor, menu._party = "battle_switch", 2, { {}, {}, [5] = {} }
t.equal(PadPartyKeys.step(menu, 1), 5, "an empty place is skipped")
menu.cursor = 7
t.equal(PadPartyKeys.step(menu, -1), 5, "a place that is not there has a way out")
t.equal(PadPartyKeys.step({ mode = "list", cursor = 1, _party = {} }, 1), 1, "nobody")

-- The actions.
local function columnsOf(...)
  local out = {}
  for side, column in ipairs(PadPartyKeys.columns(...)) do out[side] = table.concat(column, " ") end
  return table.concat(out, " | ")
end
local MOVES = { DIG = true, FLASH = true }
local acts = { ACTIONS = { "SUMMARY", "SWITCH", "ITEM", "CANCEL" }, actionCursor = 1 }
t.equal(columnsOf(acts), "1 2 3 4", "without moves there is one column")
t.equal(PadPartyKeys.actionAt(acts), 1, "with nothing beside")
t.equal(PadPartyKeys.actionAt(acts, -1), 4, "up from SUMMARY is CANCEL")
acts = { ACTIONS = { "SUMMARY", { action = "FLASH" }, "DIG", "SWITCH", "ITEM", { label = "RELEARN" }, "CANCEL" },
  _fieldMoveNames = MOVES, actionCursor = 1 }
t.equal(columnsOf(acts), "1 4 5 6 7 | 2 3", "the moves go on the right")
t.equal(PadPartyKeys.actionAt(acts, 1), 4, "down goes past them")
t.equal(PadPartyKeys.actionAt(acts, -1), 7, "and up is still CANCEL")
t.equal(PadPartyKeys.actionAt(acts), 2, "the first move is beside SUMMARY")
acts.actionCursor = 7
t.equal(PadPartyKeys.actionAt(acts), 3, "beside a gap is the last")
acts.actionCursor = 3
t.equal(PadPartyKeys.actionAt(acts) .. " " .. PadPartyKeys.actionAt(acts, 1), "4 2", "and back, or round the moves")
acts = { ACTIONS = { 1, 2, 3, 4, 5, 6, 7, "DIG" }, _fieldMoveNames = MOVES }
t.equal(columnsOf(acts), "1 2 3 4 5 7 | 8 6", "what does not fit goes under the moves, not CANCEL")

-- What the buttons do.
t.check(not PadPartyKeys.knows({ mode = "oak" }), "a lesson has no drawing")
t.equal(said(PadPartyKeys.of({ mode = "use" }, false)), "A Use, B Back", "an item")
t.equal(said(PadPartyKeys.of({ mode = "use" }, true)), "A Teach, B Back", "a machine")
t.equal(said(PadPartyKeys.of({ mode = "battle_faint" })), "A Choose", "one has to be sent")
t.equal(said(PadPartyKeys.of({ mode = "choose_multi", cursor = 7 })), "A Ready, B Back", "on READY")

-- What it shows.
local engine = {
  Pokemon = { isEgg = function(mon) return mon.isEgg == true end, displayName = function(mon) return mon.name end,
    moveName = function(move) return "MOVE " .. move end, moveFromTmItem = function(item) return item - 288 end },
  SummaryData = { gender = function() end, isShiny = function() end,
    statusAilment = function(mon) return mon.hp == 0 and 7 or mon.state or 0 end },
  ItemsData = { toNumericId = tonumber, displayName = function(id) return "ITEM " .. id end,
    isTm = function(id) return id >= 289 end },
  BallOpen = { ballIdForItem = function(item) return item end },
  LevelDisplay = { visible = function(mon, where) return not (mon.isHidden and where == "party") end },
  MoveLearn = { tutorMove = function(tutor) return tutor end },
  RomText = { plain = function(key) return key end }, Runtime = {},
}
local view = PadPartyView.new(engine)
local ANA = { name = "ANA", level = 12, hp = 30, maxHp = 40, item = 200 }
local BOB = { name = "BOB", level = 9, hp = 0, maxHp = 20, isHidden = true }
local EGG = { name = "EGG", isEgg = true, hp = 10, maxHp = 10, item = 200 }
local SICK = { name = "SICK", level = 5, hp = 5, maxHp = 5, state = 6 }
local own = {}
local function open(changes)
  own = { open = true, mode = "list", _previousMode = "list", cursor = 1, _party = { ANA, BOB, EGG, SICK },
    slotDescription = function() return own.words end,
    _actionTextsFor = function(list)
      local out = {}
      for index, action in ipairs(list) do out[index] = type(action) == "table" and action.label or action end
      return out
    end }
  for key, value in pairs(changes or {}) do own[key] = value end
  return view:of(own)
end

local shown = open()
t.equal(shown.title.text, nil, "the team alone says POKéMON and the time")
t.equal(shown.rows[1].name .. shown.rows[1].level .. " " .. shown.rows[1].hp .. "/" .. shown.rows[1].most,
  "ANA12 30/40", "a row")
t.check(shown.rows[1].isChosen and not shown.rows[2].isChosen, "the one under the cursor")
t.check(shown.rows[2].isOut and shown.rows[2].level == nil, "one is out, with its level hidden")
t.equal(shown.rows[4].ailment, 0, "a germ has no badge")
t.equal(shown.rows[5], false, "an empty place")
t.equal(shown.held.name, "ITEM 200", "what the first one holds")
t.equal(open({ cursor = 2 }).held, nil, "nothing")
t.equal(open({ cursor = 3 }).held, nil, "an EGG does not say")
t.equal(open({ mode = "choose", _previousMode = "choose" }).held, nil, "nor is it said where one is chosen")
t.equal(open({ mode = "action", _previousMode = "battle_switch", ACTIONS = {} }).held, nil, "or in a battle")
t.equal(open({ mode = "give", _previousMode = "give", _item = 22 }).held.name, "ITEM 200", "it is on giving an item")
t.equal(open({ mode = "give", _previousMode = "give", _item = 22, cursor = 2 }).held, nil, "to one with nothing")
t.equal(open({ mode = "choose", _previousMode = "choose", _promptMode = "give" }).held.name, "ITEM 200", "or a letter")
t.equal(open({ mode = "use", _previousMode = "use", _item = 22 }).held, nil, "but not on using one")

shown = open({ _hpAnim = { slot = 1, current = 33.4 } })
t.equal(shown.rows[1].hp, 33, "HP that is filling")
shown = open({ mode = "use", _previousMode = "use", _item = 290, words = "ABLE!" })
t.equal(shown.title.text .. " " .. shown.title.held.name, "TEACH MOVE 2", "a machine says its move")
t.equal(shown.rows[1].mark, "ABLE", "and who can learn it")
shown = open({ mode = "yesno", _previousMode = "use", _item = 290, _yesNoPrompt = "Sure\nof it?", _yesNoCursor = 2,
  slotDescription = function() return own.mode == "use" and "LEARNED" or nil end })
t.equal(shown.rows[1].mark, "LEARNED", "also while it asks")
t.equal(own.mode, "yesno", "with the engine left as it was")
t.equal(shown.said.text .. shown.said.cursor, "Sure of it?2", "what it asks")
shown = open({ mode = "message", _previousMode = "use", _item = 22, _messageText = "Done." })
t.equal(shown.title.text .. " " .. shown.title.held.name, "USE ITEM 22", "an item in hand, while it speaks")
t.equal(open({ mode = "move_tutor", _tutor = 4 }).title.held.name, "MOVE 4", "a tutor's move")
shown = open({ mode = "choose_multi", cursor = 7, _chooseMax = 3, _chooseOrder = { 4, 2 } })
t.equal(shown.title.text .. ", " .. shown.title.count, "CHOOSE 3, 2 of 3", "several")
t.equal(tostring(shown.rows[4].order) .. tostring(shown.rows[1].order), "1nil", "with their order")
t.check(shown.isReady and shown.card.name == "BOB", "on READY the card is the last one's")
shown = open({ mode = "switch", switchFrom = 2 })
t.check(shown.rows[2].isMoving and not shown.rows[1].isMoving, "the one that changes places")

shown = open({ mode = "action", ACTIONS = { "SUMMARY", { label = "CUT", action = "CUT" }, { label = "RELEARN" } },
  actionCursor = 2, _fieldMoveNames = { CUT = true } })
t.equal(shown.actions[2].words .. shown.actions.chosen, "CUT2", "what can be done")
t.equal(#shown.actions.columns, 2, "in two columns")
t.check(shown.actions[2].isMove and not shown.actions[1].isMove and not shown.actions[3].isMove, "a move of the field")
shown = open({ mode = "forget", _forgetPrompt = "Which\none?", _forgetMoves = { "CUT", "FLY" }, _forgetCursor = 1 })
t.equal(shown.actions.ask .. shown.actions[2].words, "Which one?FLY", "a move to pick")
local growth = { mode = "stat_growth", _statGrowthPage = 1, _statGrowthOld = { maxHp = 20 },
  _statGrowthNew = { maxHp = 23 }, _messageText = "Up!" }
t.equal(open(growth).growth[1].value, "+3", "what a stat won")
growth._statGrowthPage = 2
t.equal(open(growth).growth[1].value, "23", "and what it is")

-- What the engine is told.
local told, sounds, isOn, layer = nil, 0, true, { id = "party", fullscreen = true }
local party = { mode = "list", cursor = 1, _party = { {}, {}, {} } }
function party.show(options)
  party.open, party.mode, party._pokedude = true, options.mode or "list", nil
end
function party.handleInput(input)
  told = ""
  for _, key in ipairs({ "up", "down", "left", "right", "a", "b" }) do
    if input:wasPressed(key) then told = told .. key end
  end
end
function party.draw() told = "Emerald" end
function party.update() end
PadParty.new({ PartyMenu = party, Font = {}, StartList = {}, BagMenu = {}, PcMenu = {}, Stack = { _layers = { layer } },
  Kit = { playSe = function() sounds = sounds + 1 end } }, function() end, function() end,
  function() return isOn end):install()
local function press(...)
  local keys = {}
  for _, key in ipairs({ ... }) do keys[key] = true end
  party.handleInput({ wasPressed = function(_, key) return keys[key] == true end })
  return told
end
party.show({})
t.equal(layer.fullscreen(), false, "the map is seen round it")
t.equal(press("down", "a") .. party.cursor, "a2", "the cursor is ours, A is the engine's")
t.equal(press("left") .. party.cursor .. sounds, "21", "left does nothing, without a sound")
party._hpAnim = {}
t.equal(press("down") .. party.cursor, "down2", "it waits while HP fills")
party._hpAnim = nil
party.mode, party.ACTIONS, party._fieldMoveNames = "action", { "SUMMARY", "DIG", "SWITCH", "CANCEL" }, { DIG = true }
party.actionCursor = 1
t.equal(press("down") .. party.actionCursor, "3", "down a column is ours")
t.equal(press("right") .. party.actionCursor, "2", "and across")
t.equal(press("a") .. party.actionCursor, "a2", "A is the engine's")
party.mode, party._yesNoCursor = "yesno", 1
t.equal(press("right"), "down", "right goes to NO")
t.equal(press("left"), "", "there is nothing left of YES")
party.mode = "a new one"
t.equal(press("down"), "down", "what is not known is the engine's")
t.equal(layer.fullscreen(), true, "whole")
party.draw()
t.equal(told, "Emerald", "with its drawing")
party.show({ mode = "oak" })
party.mode = "battle_switch"
t.equal(press("down"), "down", "and all of the battle OAK speaks in")
party.show({})
party._pokedude = {}
t.equal(press("down"), "down", "and a lesson")
isOn = false
party.show({})
t.equal(press("down"), "down", "and CLASSIC")

t.finish()
