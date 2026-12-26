-- The boxes of the whole game (docs/dev/ui-plan.md) on paper with an edge of
-- bronze: talking, YES and NO, menus, money.  Only what is under the words
-- changes; the engine says where each box goes and what is in it.  Battles
-- and the first menu, before a save is open, keep the game's.
local folder = (...):gsub("[^.]+$", "")
local BoxPainter = require(folder .. "BoxPainter")
local PadFrame = require(folder .. "PadFrame")

local TextBoxes = {}
TextBoxes.__index = TextBoxes

local TILE = 8
local OUT = 6 -- how far a menu's edge goes past its words
-- The same for a box people talk in, which leaves more at its sides.
local TALK = { left = 11, top = 7, right = 3, bottom = 6 }
local WAITING_ARROW = "data/generated/gba/chrome/fonts/down_arrow.rgba"
local ANSWERS = { width = 5, height = 4, pitch = 16 }
local CLEAR = { 0, 0, 0, 0 }

-- `isWanted()`: what the player says on the page REGIONS.
function TextBoxes.new(engine, isWanted)
  return setmetatable({ engine = engine, isWanted = isWanted, painter = BoxPainter.new() }, TextBoxes)
end

function TextBoxes:isOn()
  return not self.isResting and not self.engine.Battle.isActive() and self.isWanted()
end

-- The place of the words, in tiles, as the engine gives it.
function TextBoxes:drawMenu(left, top, width, height)
  self.last = { left, top, width, height }
  self.painter:draw(left * TILE - OUT, top * TILE - OUT, width * TILE + OUT * 2, height * TILE + OUT * 2)
end

function TextBoxes:drawTalk(left, top, width, height)
  self.painter:draw(left * TILE - TALK.left, top * TILE - TALK.top,
    width * TILE + TALK.left + TALK.right, height * TILE + TALK.top + TALK.bottom)
end

-- `ours` in place of the engine's while the boxes are paper.
function TextBoxes:swap(module, name, ours)
  local own = module[name]
  module[name] = function(...)
    if self:isOn() then return ours(...) end
    return own(...)
  end
end

function TextBoxes:swapFrames()
  local chrome = self.engine.Chrome
  local function menu(...) self:drawMenu(...) end
  self:swap(chrome, "stdFrame", menu)
  self:swap(chrome, "fixedStdFrame", menu)
  self:swap(chrome, "userFrame", function(_, ...) self:drawMenu(...) end)
  self:swap(chrome, "dialogueFrame", function() self:drawTalk(chrome.dialogueWindow()) end)
  self:swap(self.engine.Kit, "birchDialogueFrame", function(...) self:drawTalk(...) end)
end

function TextBoxes:swapArrows()
  self:swap(self.engine.Chrome, "promptArrow", function(x, y, step) self.painter:drawTip(x, y, step) end)
  self:swap(self.engine.Window, "cursorPx", function(x, y) PadFrame.arrow(x + 2, y + 3) end)
end

local function isSame(box, last)
  return last and (box.left or box.tilemapLeft) == last[1] and (box.top or box.tilemapTop) == last[2]
    and (box.w or box.width) == last[3] and (box.h or box.height) == last[4]
end

-- Some screens paint a box white once it is drawn.
function TextBoxes:keepPaper()
  local window = self.engine.Window
  local fill = window.fill
  function window.fill(box, ...)
    if self:isOn() and isSame(box, self.last) then return end
    return fill(box, ...)
  end
end

-- YES and NO of Emerald's own scenes, whose cursor is a letter.
function TextBoxes:swapAnswers()
  local engine = self.engine
  self:swap(getmetatable(engine.Kit.yesNo(0, 0)), "draw", function(menu)
    local colors = engine.Kit.messageColors("std_menu")
    local x, y = menu.tx * TILE, menu.ty * TILE + 1
    self:drawMenu(menu.tx, menu.ty, ANSWERS.width, ANSWERS.height)
    engine.Font.draw(engine.RomText.plain("gText_YesNo"), x + TILE, y, { colors = colors, linePitch = ANSWERS.pitch })
    PadFrame.arrow(x + 2, y + menu.cursor * ANSWERS.pitch + 3)
  end)
end

-- The scenes of Emerald's own print each letter on a white cell, and draw
-- the waiting arrow themselves when they have its picture.
function TextBoxes:clearLetters()
  local kit = self.engine.Kit
  local colorsOf, picture = kit.messageColors, kit.rgbaImage
  function kit.messageColors(palette, ink, ground, shadow)
    local colors = colorsOf(palette, ink, ground, shadow)
    if ground or not self:isOn() then return colors end
    return { fg = colors.fg, bg = CLEAR, shadow = colors.shadow }
  end
  function kit.rgbaImage(path, ...)
    if path == WAITING_ARROW and self:isOn() then return end
    return picture(path, ...)
  end
end

-- The first menu has no save to read the player's choice from.
function TextBoxes:leaveFirstMenu()
  local menu = self.engine.MainMenu
  local draw = menu.draw
  function menu.draw(...)
    self.isResting = true
    local ok, why = pcall(draw, ...)
    self.isResting = false
    if not ok then error(why, 0) end
  end
end

function TextBoxes:install()
  self:swapFrames()
  self:swapArrows()
  self:swapAnswers()
  self:keepPaper()
  self:clearLetters()
  self:leaveFirstMenu()
end

return TextBoxes
