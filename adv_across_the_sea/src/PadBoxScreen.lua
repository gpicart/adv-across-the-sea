-- Draws the POKéPAD's BOXES: the card of the POKéMON on the left, as in the
-- team, and on the right the thirty places of the box on its own wallpaper with
-- the team under them, or the fourteen boxes to choose one.
local folder = (...):gsub("[^.]+$", "")
local BoxItems = require(folder .. "BoxItems")
local PadBoxPicker = require(folder .. "PadBoxPicker")
local Padlock = require(folder .. "Padlock")
local PadBoxTeam = require(folder .. "PadBoxTeam")
local PadFrame = require(folder .. "PadFrame")
local PadPainter = require(folder .. "PadPainter")
local PadPieces = require(folder .. "PadPieces")
local PadSmallIcon = require(folder .. "PadSmallIcon")
local PcPainter = require(folder .. "PcPainter")
local SummaryCard = require(folder .. "SummaryCard")

local PadBoxScreen = {}
PadBoxScreen.__index = PadBoxScreen

local S, C, ink = PadPainter.SCREEN, PadPainter.COLORS, PadPainter.ink
local PANEL = { x = 89, y = 33, width = 136, height = 97 }
local GRID = { x = 91, y = 34, columns = 6, rows = 5, wide = 22, high = 19 }
local PAPER = { x = 12, y = 34 } -- of the wallpaper, what goes in the corner of the panel
local WALL = { x = 80, y = 16 } -- where the engine draws them
local ICON = { half = 16, up = 10, held = 9 } -- from the top of a place to its POKéMON's, and in the hand
local TOP = { y = S.y + 2, height = 13, right = S.x + S.width - 5, key = 3, gap = 8 }
local ON_TITLE = { x = S.x + 40, y = S.y + 28 } -- what is in the hand, under the name of the box
local LIST = { wide = 74, pitch = 16, pad = 4, y = 36 }
local SIDE = { x = 17, y = 34, width = 70, height = 94, seen = 5 }
local TURN = 0.16 -- seconds from one box to the next
local ITEM = 10
local CHIP = { x = 20, y = 87, width = 64, height = 13 } -- the item, over the foot of the card's window
local INK = { word = ink("383c54", nil, true), chosen = ink("be2c2c", nil, true), lit = ink("121c40"),
  count = ink("ffffff", nil, true), key = ink("f8dc82", nil, true), hint = ink("c4d0f0", nil, true) }

-- What is dull: who cannot be chosen now, or is somewhere else.
local function alphaOf(view, mon, isMarked)
  if view.group and view.group.isCarried and isMarked then return 0.4 end
  if view.lifted and view.lifted.mon == mon then return 1 end
  return view.isItems and not view.lifted and not BoxItems.of(mon) and 0.4 or 1
end

-- `engine`: Pokemon, PcChrome, BagChrome and what src/SummaryCard.lua asks for.
function PadBoxScreen.new(frame, engine)
  local function icon(id, x, y) engine.BagChrome.drawItemIcon(id, x, y) end
  local pieces = PadPieces.new(frame.font, icon)
  local self = setmetatable({ frame = frame, font = frame.font, engine = engine, pieces = pieces,
    card = SummaryCard.new(engine, frame, pieces), items = PadSmallIcon.new(icon, ITEM) }, PadBoxScreen)
  self.team, self.picker = PadBoxTeam.new(self), PadBoxPicker.new(self)
  return self
end

PadBoxScreen.PANEL, PadBoxScreen.INK, PadBoxScreen.alphaOf = PANEL, INK, alphaOf
PadBoxScreen.pickedBeside = PadBoxPicker.beside

-- A POKéMON's small picture, by the middle of its feet's line.  `look`:
-- { alpha, scale, isUp }.
function PadBoxScreen:drawMon(mon, x, y, look)
  local icon = self.engine.Pokemon.monIcon(mon)
  if not (icon and icon.image) then return end
  look = look or {}
  love.graphics.setColor(1, 1, 1, look.alpha or 1)
  local quad, scale = icon.quads and (icon.quads[look.isUp and 1 or 0] or icon.quads[0]), look.scale or 1
  if quad then love.graphics.draw(icon.image, quad, x, y, 0, scale, scale, ICON.half, ICON.half)
  else love.graphics.draw(icon.image, x, y, 0, scale, scale, ICON.half, ICON.half) end
  love.graphics.setColor(1, 1, 1, 1)
end

-- The wallpaper of a box, as the engine has it, behind a part of the page.
function PadBoxScreen:drawWallpaper(id, x, y)
  love.graphics.push()
  love.graphics.translate(x - WALL.x - PAPER.x, y - WALL.y - PAPER.y)
  self.engine.PcChrome.drawWallpaper(id, self.walda)
  love.graphics.pop()
end

local function placeOf(slot)
  return GRID.x + (slot - 1) % GRID.columns * GRID.wide, GRID.y + math.floor((slot - 1) / GRID.columns) * GRID.high
end

local function middleOf(slot)
  local x, y = placeOf(slot)
  return x + GRID.wide / 2, y - ICON.up + ICON.half
end

function PadBoxScreen:drawPlace(slot, isMarked)
  local x, y = placeOf(slot)
  love.graphics.setColor(1, 1, 1, isMarked and 0.95 or 0.42)
  love.graphics.draw(self.pieces:box(GRID.wide - 1, GRID.high - 1, isMarked and "c8e4fc" or C.paper,
    isMarked and "4c78c0" or "c4b488"), x, y)
  love.graphics.setColor(1, 1, 1, 1)
end

-- What it holds, small, up to a corner; the one in the hand is not there.
function PadBoxScreen:drawItemMark(view, mon, right, bottom)
  local item = not (view.lifted and view.lifted.mon == mon) and BoxItems.of(mon)
  local image = item and self.items:of(self.engine.ItemsData.toNumericId(item))
  if not image then return end
  love.graphics.draw(image, right - image:getWidth(), bottom - image:getHeight())
end

-- Who cannot battle in this region has a padlock, by the left corner below.
function PadBoxScreen.drawLock(view, mon, left, bottom)
  if view.lifted and view.lifted.mon == mon or not view.locks(mon) then return end
  love.graphics.draw(Padlock.small(), left, bottom - Padlock.small():getHeight())
end

-- The places first, so that no POKéMON is cut by the one beside it.
function PadBoxScreen:drawMons(view, box, id)
  local group = view.group
  for slot = 1, view.most do self:drawPlace(slot, group and group:indexOf(id, slot) ~= nil) end
  local isHere = id == view.id and view.cursor and view.cursor > 0
  if isHere then
    local x, y = placeOf(view.cursor)
    self.pieces:drawHeld(x - 1, y - 1, GRID.wide + 1, GRID.high + 1)
  end
  for slot = 1, view.most do
    local mon = box.mons[slot]
    if mon and not (view.leaving and view.leaving.slot == slot) then
      local x, y = middleOf(slot)
      local isUp = isHere and view.cursor == slot and view.isBouncing and not view.holding
      self:drawMon(mon, x, y - (isUp and 1 or 0),
        { isUp = isUp, alpha = alphaOf(view, mon, group and group:indexOf(id, slot)) })
      PadBoxScreen.drawLock(view, mon, x - GRID.wide / 2 + 1, y + ICON.up - ICON.half + GRID.high - 2)
      if view.isItems then
        self:drawItemMark(view, mon, x + GRID.wide / 2 - 2, y + ICON.up - ICON.half + GRID.high - 2)
      end
    end
  end
end

-- One box takes the other's place; `share` is how much is left to go.
function PadBoxScreen:turning(view)
  local last, now = self.last, self.frame.age
  if last and last.id ~= view.id and last.walda == self.walda then
    local ahead = (view.id - last.id) % view.total
    self.turn = { from = last, way = ahead <= view.total / 2 and 1 or -1, at = now }
  end
  self.last = { id = view.id, box = view.box, wallpaper = view.wallpaper, walda = self.walda }
  local left = self.turn and 1 - (now - self.turn.at) / TURN or 0
  if left <= 0 or left > 1 then self.turn = nil end
  return self.turn, left * left
end

-- A panel of it, `shift` to the right of its place.
function PadBoxScreen:drawBack(id, shift)
  PadPieces.within(PANEL.x + shift, PANEL.y + 1, PANEL.width, PANEL.height - 2, function()
    self:drawWallpaper(id, PANEL.x + shift, PANEL.y)
  end)
end

function PadBoxScreen:drawBox(view)
  local turn, left = self:turning(view)
  love.graphics.draw(self.pieces:box(PANEL.width, PANEL.height, C.rule, C.bronze), PANEL.x, PANEL.y)
  local shift = turn and math.floor(PANEL.width * left) * turn.way or 0
  PadPieces.within(PANEL.x + 1, PANEL.y + 1, PANEL.width - 2, PANEL.height - 2, function()
    self:drawBack(view.wallpaper, shift)
    if turn then self:drawBack(turn.from.wallpaper, shift - PANEL.width * turn.way) end
  end)
  if not turn then return self:drawMons(view, view.box, view.id) end
  PadPieces.within(PANEL.x + 1, PANEL.y - 6, PANEL.width - 2, PANEL.height + 5, function()
    love.graphics.translate(shift, 0)
    self:drawMons(view, view.box, view.id)
    love.graphics.translate(-PANEL.width * turn.way, 0)
    self:drawMons(view, turn.from.box, turn.from.id)
  end)
end

local function drawShadow(x, y)
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.ellipse("fill", x, y, 8, 3)
  love.graphics.setColor(1, 1, 1, 1)
end

function PadBoxScreen:drawCount(count, x, y)
  love.graphics.draw(self.pieces:box(count > 9 and 17 or 13, 13, "be2c2c", "6c1420", 6), x, y)
  self.frame:middle(tostring(count), x, y - 1, count > 9 and 18 or 14, INK.count)
end

-- What is in the hand, over (x, y), which is the middle of a place: a
-- POKéMON, several or an item.
function PadBoxScreen:drawHand(view, x, y)
  local group = view.group and view.group.isCarried and view.group
  if not (view.holding or group or view.lifted) then return end
  local sway = math.floor(math.sin(self.frame.age * 6) + 0.5)
  drawShadow(x, y + 9)
  if view.holding then return self:drawMon(view.holding, x, y - ICON.held + sway) end
  if view.lifted then return self.pieces:drawItem(view.item.id, x - 9, y - 20 + sway, 0.75) end
  local mons = group:mons(view.boxes)
  for index = math.min(3, #mons), 1, -1 do
    self:drawMon(mons[index], x + (index - 1) * 5, y - ICON.held + sway - (index - 1) * 3)
  end
  self:drawCount(#mons, math.min(x + 8, PANEL.x + PANEL.width - 17), y - 4 + sway)
end

-- Up and away.
function PadBoxScreen:drawLeaving(leaving)
  local x, y = middleOf(leaving.slot)
  self:drawMon(leaving.mon, x, y - leaving.share * 40, { alpha = 1 - leaving.share, scale = 1 - leaving.share * 0.85 })
end

-- The name of the box between the arrows that turn it.
function PadBoxScreen:drawTitle(view)
  local x, name = S.x + 14, view.box.name or ""
  local width = self.font.measure(name)
  if view.onTitle then
    love.graphics.draw(self.pieces:box(width + 8, TOP.height + 1, C.brass, C.edge, 4), x - 4, TOP.y)
  end
  self.pieces:drawMore("<", x - 9, view.onTitle)
  self.font.draw(name, x, S.y + 1, view.onTitle and INK.lit or PadFrame.INK.title)
  self.pieces:drawMore(">", x + width + 5, view.onTitle)
end

-- What the buttons do, at the right of the title, for the team is on the line
-- at the bottom.
function PadBoxScreen:drawHints(keys)
  local x = TOP.right
  for index = #keys, 1, -1 do
    local key, words = keys[index][1], keys[index][2]
    x = x - self.font.measure(words, INK.hint)
    self.font.draw(words, x, TOP.y - 1, INK.hint)
    x = x - TOP.key - self.font.measure(key, INK.key)
    self.font.draw(key, x, TOP.y - 1, INK.key)
    x = x - TOP.gap
  end
end

function PadBoxScreen:drawTop(view)
  if view.picker then return self.pieces:drawTitle(view.picker.title) end
  self:drawTitle(view)
  self:drawHints(view.keys)
end

-- The item that moves, or the one under the cursor.
function PadBoxScreen:drawItemName(item)
  love.graphics.draw(self.pieces:box(CHIP.width, CHIP.height, "fffaea", C.bronze), CHIP.x, CHIP.y)
  self.frame:middle(self.frame:fitted(item.name, CHIP.width - 6, INK.word), CHIP.x, CHIP.y - 1, CHIP.width, INK.word)
end

-- What can be done, away from the one it is for.
function PadBoxScreen:drawActions(actions, isRight)
  local x = isRight and PANEL.x + PANEL.width - LIST.wide - 2 or PANEL.x + 2
  local height = #actions * LIST.pitch + LIST.pad * 2
  love.graphics.draw(self.pieces:box(LIST.wide, height, "fffaea", C.bronze, 4), x, LIST.y)
  for index, words in ipairs(actions) do
    self:drawRow(words, x + 3, LIST.y + LIST.pad + (index - 1) * LIST.pitch, LIST.wide - 6, index == actions.chosen)
  end
end

function PadBoxScreen:drawRow(words, x, y, width, isChosen)
  if isChosen then
    self.pieces:drawHeld(x, y, width, LIST.pitch)
    PadFrame.arrow(x + 3, y + 4)
  end
  self.font.draw(self.frame:fitted(words, width - 12, INK.word), x + 10, y + 1, isChosen and INK.chosen or INK.word)
end

-- In the place of the card: what is done with the box, seen beside it.
function PadBoxScreen:drawSide(rows)
  self.pieces:drawCard(SIDE.x, SIDE.y, SIDE.width, SIDE.height)
  local box = { x = SIDE.x + 3, y = SIDE.y + 6, width = SIDE.width - 6, pitch = LIST.pitch, seen = SIDE.seen }
  self.pieces:drawList(box, #rows, rows.chosen, function(index, y, right, isChosen)
    if isChosen then PadFrame.arrow(box.x + 3, y + 4) end
    local words = self.frame:fitted(rows[index], right - box.x - 12, INK.word)
    self.font.draw(words, box.x + 10, y + 1, isChosen and INK.chosen or INK.word)
  end)
end

function PadBoxScreen:drawLeft(view)
  if view.side then return self:drawSide(view.side) end
  if view.card then
    self.card:draw(nil, view.card)
    return view.item and self:drawItemName(view.item)
  end
  self.crate = self.crate or PcPainter.scene("storage")
  local box, count = view.box, view.count
  if view.picker then
    box = view.picker.boxes[view.picker.chosen]
    count = view.picker.count
  end
  self.card:drawPlace(self.crate, box.name or "", ("%d/%d"):format(count, view.most))
end

function PadBoxScreen:drawRight(view)
  if view.picker then return self.picker:draw(view.picker) end
  self:drawBox(view)
  if view.said then return end
  self.team:draw(view)
  if view.leaving then self:drawLeaving(view.leaving) end
  if view.team.cursor then return self:drawHand(view, self.team.middleOf(view.team.cursor)) end
  if view.cursor > 0 then return self:drawHand(view, middleOf(view.cursor)) end
  self:drawHand(view, ON_TITLE.x, ON_TITLE.y)
end

-- `view`: what src/PadBoxView.lua reads; `walda`: the wallpaper a friend gave.
function PadBoxScreen:draw(view, walda)
  self.walda = walda
  self.frame:draw(function()
    self:drawTop(view)
    self:drawLeft(view)
    self:drawRight(view)
    if view.actions then
      self:drawActions(view.actions, ((view.team.cursor or view.cursor) - 1) % GRID.columns < GRID.columns / 2)
    end
    if view.picker then self.pieces:drawKeys(view.keys) end
    if view.said then self.pieces:drawSaid(view.said, self.frame.age) end
  end)
end

return PadBoxScreen
