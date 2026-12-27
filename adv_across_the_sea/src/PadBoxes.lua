-- The BOXES of POKéMON, on the POKéPAD's cover (docs/dev/ui-plan.md).  The
-- engine's storage goes on underneath: who may leave the team, what is full
-- and what letting one go does are its own.  Ours are the drawing, naming a
-- box, SELECT to take one at once, moving several with START, and handing an
-- item from one to another.  What this mod does not know is drawn whole by
-- Emerald's.
local folder = (...):gsub("[^.]+$", "")
local BoxGroup = require(folder .. "BoxGroup")
local BoxItems = require(folder .. "BoxItems")
local HeldArrows = require(folder .. "HeldArrows")
local PadAnswers = require(folder .. "PadAnswers")
local PadBoxScreen = require(folder .. "PadBoxScreen")
local PadBoxView = require(folder .. "PadBoxView")

local PadBoxes = {}
PadBoxes.__index = PadBoxes

local LAYER, FRAME = "box_storage", 1 / 60
local TITLE, TEAM, COLUMNS, LAST_ROW = 0, 6, 6, 24
local WAYS = { up = "up", down = "down", left = "left", right = "right" }
local FULL, MAIL = "The BOX has no room for all of them.", "MAIL can't be moved from here."

function PadBoxes.new(engine, frame, isOn, limit)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, view = PadBoxView.new(engine, limit),
    screen = PadBoxScreen.new(frame, engine), arrows = HeldArrows.new(WAYS), own = { boxRow = 1 } }, PadBoxes)
end

function PadBoxes:shows(menu) return self.isOurs and PadBoxView.knows(menu) end

function PadBoxes:sound(name) self.engine.Kit.playSe(name) end

-- An input with one button, whichever the player pressed.
local function only(button)
  return { wasPressed = function(_, key) return key == button end, isDown = function() return false end }
end

-- Where the engine's cursor is.
local function toBox(menu, slot)
  menu.mode, menu.drawerOpen, menu.cursorSlot = "browse", false, slot
end

local function toTeam(menu, place)
  menu.mode, menu.drawerOpen, menu.partyCursor = "party_drawer", true, place
end

function PadBoxes:say(menu, words)
  menu._status, menu.mode = words, "message"
  menu._actionSource = menu.drawerOpen and "party" or "box"
  self:sound("SE_FAILURE")
end

-- Takes the one under the cursor as the engine's MOVE does.
function PadBoxes:grab(menu, mon)
  local onTeam, storage = menu.mode == "party_drawer", menu._session.storage
  menu._actionSource = onTeam and "party" or "box"
  menu._actionTarget = { mon = mon, loc = menu._actionSource, boxId = not onTeam and storage.currentBox or nil,
    slot = onTeam and menu.partyCursor or menu.cursorSlot }
  menu._activeActions, menu.actionCursor, menu.mode = { "MOVE" }, 1, "action_menu"
  self.handle(only("a"))
end

function PadBoxes:lift(menu, mon)
  local item = BoxItems.of(mon)
  if not item then return end
  if self.engine.Mail.isMailItem(self.engine.ItemsData.toNumericId(item)) then return self:say(menu, MAIL) end
  self.own.lifted = { mon = mon }
  self:sound("SE_SELECT")
end

-- What SELECT and START do; whether they did something.
function PadBoxes:shortcut(menu, input)
  local mon = PadBoxView.under(menu)
  if not mon or menu.holdingMon then return false end
  local isItems = menu.subMode == "move_items"
  if input:wasPressed("select") then
    if isItems then self:lift(menu, mon) else self:grab(menu, mon) end
    return true
  end
  if not input:wasPressed("start") or isItems or menu.mode ~= "browse" then return false end
  self.own.group = BoxGroup.new()
  self.own.group:toggle(menu._session.storage.currentBox, menu.cursorSlot)
  self:sound("SE_SELECT")
  return true
end

-- Round the box and the team; nothing is chosen while something is carried.
function PadBoxes:walk(menu, input)
  for _, button in ipairs({ "up", "down", "left", "right", "l", "r" }) do
    if input:wasPressed(button) then return self:step(menu, only(button)) end
  end
end

function PadBoxes:carryItem(menu, input)
  local lifted, mon = self.own.lifted, PadBoxView.under(menu)
  if input:wasPressed("b") then
    self.own.lifted = nil
    return self:sound("SE_SELECT")
  end
  if not input:wasPressed("a") then return self:walk(menu, input) end
  if not mon or self.engine.Pokemon.isEgg(mon) then return self:sound("SE_FAILURE") end
  local item = BoxItems.of(mon)
  if item and self.engine.Mail.isMailItem(self.engine.ItemsData.toNumericId(item)) then return self:say(menu, MAIL) end
  if mon ~= lifted.mon then BoxItems.swap(lifted.mon, mon) end
  self.own.lifted = nil
  self:sound("SE_SELECT")
end

function PadBoxes:putGroup(menu)
  local storage = menu._session.storage
  if not self.own.group:put(storage.boxes, storage.currentBox, menu.cursorSlot) then return self:say(menu, FULL) end
  self.own.group = nil
  self:sound("SE_SELECT")
end

-- Marking them, and then carrying them.  The cursor stays among the places of
-- the box.
function PadBoxes:carryGroup(menu, input)
  local group, storage = self.own.group, menu._session.storage
  if input:wasPressed("b") then
    self.own.group = nil
    return self:sound("SE_SELECT")
  end
  if input:wasPressed("a") and group.isCarried then return self:putGroup(menu) end
  if input:wasPressed("a") and PadBoxView.under(menu) then
    group:toggle(storage.currentBox, menu.cursorSlot)
    return self:sound("SE_SELECT")
  end
  if input:wasPressed("start") and #group.marked > 0 then
    group.isCarried = true
    return self:sound("SE_SELECT")
  end
  local slot = menu.cursorSlot
  self:walk(menu, input)
  if menu.mode ~= "browse" or menu.cursorSlot <= TITLE then toBox(menu, slot) end
end

-- The rows of a box, with NAME, which the engine does not have.
function PadBoxes:boxMenu(menu, input)
  local rows, own = PadBoxView.BOX_ROWS, self.own
  local by = input:wasPressed("up") and -1 or input:wasPressed("down") and 1
  if by then
    own.boxRow = (own.boxRow - 1 + by) % #rows + 1
    return self:sound("SE_SELECT")
  end
  if not input:wasPressed("a") then return self.handle(input) end
  if rows[own.boxRow] == "NAME" then return self:nameBox(menu) end
  menu.boxMenuCursor = own.boxRow - (own.boxRow > 3 and 1 or 0)
  self.handle(input)
end

function PadBoxes:nameBox(menu)
  local storage = menu._session.storage
  local box = storage.boxes[storage.currentBox]
  menu.mode = "browse"
  self:sound("SE_SELECT")
  self.engine.Naming.open({ template = "BOX", session = menu._session, initialText = box.name, seed = box.name,
    onDone = function(name)
      if name and name ~= "" then box.name = name end
    end })
end

-- The fourteen are in rows here; for the engine they are one after another.
function PadBoxes:pickBox(menu, input)
  local by = input:wasPressed("up") and -1 or input:wasPressed("down") and 1
  if not by then return self.handle(input) end
  menu._pickBox = PadBoxScreen.pickedBeside(menu._pickBox, by, self.engine.Storage.TOTAL_BOXES_COUNT)
  self:sound("SE_SELECT")
end

-- The team has no holes: the cursor goes with the one that was put in it.
function PadBoxes:chooseInTeam(menu, input)
  local wasHolding = menu.holdingMon ~= nil
  self.handle(input)
  if wasHolding and not menu.holdingMon then menu.partyCursor = math.min(menu.partyCursor, #menu._session.party) end
end

-- In the team, a row under the box: its sides go round, up is the box's last
-- row and down its name.  L, R and B are the box's.
function PadBoxes:stepTeam(menu, input)
  local place = menu.partyCursor
  local by = input:wasPressed("left") and -1 or input:wasPressed("right") and 1
  if by then menu.partyCursor = (place - 1 + by) % TEAM + 1
  elseif input:wasPressed("up") then toBox(menu, LAST_ROW + place)
  elseif input:wasPressed("down") then toBox(menu, TITLE)
  elseif input:wasPressed("a") then return self:chooseInTeam(menu, input)
  else
    menu.mode, menu.cursorSlot = "browse", LAST_ROW + place
    self.handle(input)
    if menu.open and menu.mode == "browse" then toTeam(menu, place) end
    return
  end
  self:sound("SE_SELECT")
end

-- The engine's cursor in the box, with the team under its last row and over
-- its name, where the engine has two buttons.
function PadBoxes:step(menu, input)
  if menu.mode == "party_drawer" then return self:stepTeam(menu, input) end
  local slot = menu.cursorSlot
  local isLast = slot > LAST_ROW and input:wasPressed("down")
  if isLast or slot == TITLE and input:wasPressed("up") then
    toTeam(menu, isLast and (slot - 1) % COLUMNS + 1 or 1)
    return self:sound("SE_SELECT")
  end
  self.handle(input)
end

-- The arrows go on while they are held, among the POKéMON.
function PadBoxes:repeating(menu, input)
  if menu.mode ~= "browse" and menu.mode ~= "party_drawer" then return input end
  local way = self.arrows:asked(input)
  return { isDown = function(_, key) return input:isDown(key) end,
    wasPressed = function(_, key) return way ~= nil and key == way or not WAYS[key] and input:wasPressed(key) end }
end

function PadBoxes:handleInput(menu, input)
  if self.engine.ReleaseSeq.isActive() then return self.handle(PadAnswers.sideways(input)) end
  input = self:repeating(menu, input)
  if menu.mode == "box_menu" then return self:boxMenu(menu, input) end
  if menu.mode == "pick_box" then return self:pickBox(menu, input) end
  if menu.mode ~= "browse" and menu.mode ~= "party_drawer" then return self.handle(input) end
  if self.own.lifted then return self:carryItem(menu, input) end
  if self.own.group then return self:carryGroup(menu, input) end
  if self:shortcut(menu, input) then return end
  self:step(menu, input)
  if menu.mode == "box_menu" then self.own.boxRow = 1 end
end

-- The engine's animations go with its own places, and hold the buttons while
-- they last.
function PadBoxes:opened(menu)
  self.own, menu._presentation = { boxRow = 1 }, nil
  PadAnswers.showMap(self.engine, LAYER, true)
  self.frame:open(self.engine.PcMenu.open or self.engine.StartList.open)
end

-- In a challenge of the Battle Frontier the team is a copy, and the one that
-- was left outside comes back over it: a POKéMON stored meanwhile would be
-- twice, and one taken out would be lost.
local function isTeamLent(session)
  local frontier = session.frontier
  return frontier ~= nil and (tonumber(frontier.challengeStatus) or 0) ~= 0
end

-- The POKéPAD's row for them: MOVE POKéMON, which also stores and takes out.
function PadBoxes:addRow(entries, session)
  if isTeamLent(session) or #(session.party or {}) == 0 then return end
  entries[#entries + 1] = { id = "box", label = "BOX", onSelect = function()
    self.engine.BoxStorage.show({ session = session, subMode = "move" })
  end }
end

function PadBoxes:install()
  local menu = self.engine.BoxStorage
  local show, draw, handle, update = menu.show, menu.draw, menu.handleInput, menu.update
  self.handle = handle
  function menu.show(...)
    show(...)
    self.isOurs = self.isOn()
    if self.isOurs then self:opened(menu) end
  end
  function menu.draw(...)
    if not self:shows(menu) then return draw(...) end
    if menu.open then self.screen:draw(self.view:of(menu, self.own), menu._session.waldaPhrase) end
  end
  function menu.handleInput(input, ...)
    if menu.open and input and self:shows(menu) then return self:handleInput(menu, input) end
    return handle(input, ...)
  end
  function menu.update(dt, ...)
    if self.isOurs then
      self.frame:tick(dt or FRAME)
      self.arrows:tick(dt or FRAME)
    end
    return update(dt, ...)
  end
end

return PadBoxes
