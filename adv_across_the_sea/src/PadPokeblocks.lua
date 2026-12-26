-- The POKéBLOCK CASE and who eats one, inside the POKéPAD
-- (docs/dev/ui-plan.md).  The engine's two screens go on underneath: what is
-- in the CASE, what is done with it and what a POKéMON gets of it are their
-- own; only the drawing is ours, and the way up and down.
local folder = (...):gsub("[^.]+$", "")
local FeedScreen = require(folder .. "FeedScreen")
local HeldArrows = require(folder .. "HeldArrows")
local PadAnswers = require(folder .. "PadAnswers")
local PadBagTalk = require(folder .. "PadBagTalk")
local PokeblockScreen = require(folder .. "PokeblockScreen")

local PadPokeblocks = {}
PadPokeblocks.__index = PadPokeblocks

local FRAME, FADE = 1 / 60, 16
local GIVE = "%s gets the %s?"
local TALKS = { toss = "gText_ThrowAwayVar1", toss_yesno = "gText_ThrowAwayVar1", tossed = "gText_Var1ThrownAway" }
-- Where the engine's screen of who eats is black for a while.
local DARK = { load = true, results_wait = true, feeding = true }

function PadPokeblocks.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, arrows = HeldArrows.new(),
    screen = PokeblockScreen.new(frame), feeding = FeedScreen.new(engine, frame) }, PadPokeblocks)
end

-- The engine has a row to leave after the last block, which ours has not: B
-- does.  Its cursor is two numbers, from 0.
local function chosenOf(case)
  return math.max(1, math.min(case.saved.scroll + case.saved.row + 1, case._st.itemsNo - 1))
end

local function goTo(case, chosen)
  local row = chosen - 1
  local scroll = math.max(0, math.min(row - math.floor(case._st.maxShowed / 2), case._st.itemsNo - case._st.maxShowed))
  case.saved.scroll, case.saved.row = scroll, row - scroll
end

function PadPokeblocks:walk(case, input)
  local count = case._st.itemsNo - 1
  local by, isHeld = self.arrows:asked(input)
  if not by or count < 2 then return by ~= nil end
  local to = chosenOf(case) + by
  if to < 1 or to > count then
    if isHeld then return true end
    to = to < 1 and count or 1
  end
  goTo(case, to)
  self.engine.Kit.playSe("SE_SELECT")
  return true
end

-- The engine puts the one that moves before the row under the cursor; ours,
-- on it.
local function putOn(case)
  local chosen = chosenOf(case)
  if chosen - 1 > case._st.toSwap then goTo(case, chosen + 1) end
end

function PadPokeblocks:stepCase(case, input, handle)
  local phase = case._st.phase
  if phase ~= "list" and phase ~= "swap" then return handle(PadAnswers.sideways(input)) end
  self.arrows:tick(FRAME)
  if self:walk(case, input) then return end
  if phase == "swap" and (input:wasPressed("a") or input:wasPressed("select")) then putOn(case) end
  handle(input)
end

-- No black between the pages of the POKéPAD.
local function skipFade(state)
  if state.fadeDir == -1 then state.fade = 0 elseif state.fadeDir == 1 then state.fade = FADE end
end

function PadPokeblocks:block(block)
  local own = self.engine.Pokeblock
  return { name = own.name(block), color = own.data(block, 0), level = own.highestFlavorLevel(block),
    feel = own.feel(block), flavors = own.flavors(block) }
end

local function actionsOf(case)
  return case.ACTIONS[case._st.caseId] or case.ACTIONS[0]
end

-- What is asked about the block under the cursor, or nil.
function PadPokeblocks:saidOfCase(case, name)
  local state, plain = case._st, self.engine.RomText.plain
  if state.phase == "actions" then
    local answers = {}
    for index, action in ipairs(actionsOf(case)) do answers[index] = plain(action.text) end
    return { text = name, answers = answers, cursor = state.actionCursor + 1 }
  end
  local key = TALKS[state.phase]
  if not key then return nil end
  local out = { text = PadBagTalk.flat(plain(key, { stringVars = { state.tossName } })) }
  if state.phase == "toss_yesno" and state.yesNo then
    out.answers, out.cursor = PadAnswers.words(self.engine), state.yesNo.cursor + 1
  end
  return out
end

function PadPokeblocks:viewOfCase(case)
  local state, own, blocks = case._st, self.engine.Pokeblock, {}
  for index = 1, state.itemsNo - 1 do blocks[index] = self:block(own.get(state.session, index - 1)) end
  local chosen = chosenOf(case)
  return { blocks = blocks, chosen = chosen, most = own.COUNT,
    moving = state.phase == "swap" and state.toSwap + 1 or nil,
    said = blocks[chosen] and self:saidOfCase(case, blocks[chosen].name) or nil }
end

function PadPokeblocks:installCase()
  local case = self.engine.BlockCase
  local show, update, draw, handle = case.show, case.update, case.draw, case.handleInput
  function case.show(options, ...)
    local result = show(options, ...)
    self.isOurs = self.isOn() and not (case._st.opts and case._st.opts.draw)
    if self.isOurs then
      goTo(case, chosenOf(case))
      self.frame:open(self.engine.StartList.open or self.wasFeeding)
      self.wasFeeding = false
      PadAnswers.showMap(self.engine, case.ID, true)
    end
    return result
  end
  function case.handleInput(input, ...)
    if not (self.isOurs and case.open and input) then return handle(input, ...) end
    self:stepCase(case, input, handle)
  end
  function case.update(...)
    if self.isOurs and case.open then
      self.frame:tick(FRAME)
      skipFade(case._st)
      -- After a toss the engine may be on its row to leave.
      if case._st.phase == "list" and case._st.itemsNo > 1 then goTo(case, chosenOf(case)) end
    end
    return update(...)
  end
  function case.draw(...)
    if not (self.isOurs and case.open) then return draw(...) end
    self.screen:draw(self:viewOfCase(case))
  end
end

-- Who eats: the engine has CANCEL after the last, which ours goes over.
local function skipCancel(state, input)
  local count = state.numSelections - 1
  if state.state ~= "input" or count < 1 then return end
  if input:isDown("up") and state.sel == 0 or input:isDown("down") and state.sel == count - 1 then
    state.sel = count
  end
end

-- What went up, by its name, once it has eaten.
local function raisedOf(state, names)
  local out = {}
  for index, by in ipairs(state.enhancements or {}) do out[names[index]] = by ~= 0 end
  return out
end

local function sign(number) return number > 0 and 1 or number < 0 and -1 or 0 end

function PadPokeblocks:viewOfFeeding(use)
  local state, own = use._st, self.engine.Pokeblock
  local mon = state.session.party[state.party[state.sel + 1] or state.party[1]]
  local block, nature = own.get(state.session, state.opts.pokeblockId), own.natureOf(mon)
  local said = state.message and { text = PadBagTalk.flat(state.message) } or nil
  if said and state.yesNo then
    said.text = GIVE:format(self.engine.Pokemon.displayName(mon), own.name(block))
    said.answers, said.cursor = PadAnswers.words(self.engine), state.yesNo.cursor + 1
  end
  return { session = state.session, mon = mon, block = self:block(block), said = said,
    conditions = own.contest(mon), raised = raisedOf(state, own.CONDITIONS), isFed = state.results ~= nil,
    nature = self.engine.RomText.at("gNatureNamePointers", nature), taste = sign(own.gain(nature, block)),
    dark = DARK[state.state] and (state.results or state.state == "feeding") and state.fade / FADE or 0 }
end

function PadPokeblocks:installUse()
  local use = self.engine.BlockUse
  local show, update, draw, handle = use.show, use.update, use.draw, use.handleInput
  local function shows() return self.isOurs and use.open and #use._st.party > 0 end
  function use.show(options, ...)
    local result = show(options, ...)
    self.wasFeeding = true
    self.frame:open(true)
    self.feeding.graph.shown = nil
    PadAnswers.showMap(self.engine, use.ID, shows())
    return result
  end
  function use.handleInput(input, ...)
    if not (shows() and input) then return handle(input, ...) end
    skipCancel(use._st, input)
    handle(use._st.state == "confirm" and PadAnswers.sideways(input) or input, ...)
  end
  function use.update(...)
    if shows() then
      self.frame:tick(FRAME)
      self.feeding.graph:tick(FRAME)
      if not (use._st.results and DARK[use._st.state]) and use._st.state ~= "feeding" then skipFade(use._st) end
    end
    return update(...)
  end
  function use.draw(...)
    if not shows() then return draw(...) end
    self.feeding:draw(self:viewOfFeeding(use))
  end
end

function PadPokeblocks:install()
  self:installCase()
  self:installUse()
end

return PadPokeblocks
