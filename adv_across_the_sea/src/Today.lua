-- TODAY, of the POKéPAD (docs/dev/pokepad-plan.md): what there is on each day
-- of the week in the three regions.  A layer of the engine's menus, over
-- START's.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadFrame = require(folder .. "PadFrame")
local TodayScreen = require(folder .. "TodayScreen")
local TodayWeek = require(folder .. "TodayWeek")

local Today = {}
Today.__index = Today

local LAYER = "adv_today"
local TURNS = { l = -1, left = -1, r = 1, right = 1 }

-- `book`: src/TodayBook.lua's; `facts()`: { weekday (1 is Sunday), hour,
-- minute }.
function Today.new(engine, book, facts)
  local frame = PadFrame.new(engine.Font, facts, function(share) engine.Renderer.battleDim = share end)
  frame:tick(1) -- the cover is up already, with the tiles on it
  local self = setmetatable({ engine = engine, book = book, facts = facts, arrows = HeldArrows.new(),
    screen = TodayScreen.new(frame) }, Today)
  self.layer = {
    draw = function() self:draw() end,
    update = function(dt) self.arrows:tick(dt or 1 / 60) end,
    handleInput = function(input) self:handleInput(input) end,
  }
  return self
end

function Today:open()
  self.week = TodayWeek.new(self.book, self.facts().weekday, TodayScreen.ROWS)
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function Today:close()
  self.week = nil
  self.engine.Stack.pop(LAYER)
end

function Today:sound() self.engine.Kit.playSe("SE_SELECT") end

function Today:handleInput(input)
  local isBack = input:wasPressed("b")
  if isBack or input:wasPressed("start") then
    self:sound()
    if isBack and self.week:leave() then return end
    return self:close()
  end
  if input:wasPressed("a") then
    if self.week:enter() then self:sound() end
    return
  end
  self:move(input)
end

-- To another day, unless an event is open, and along the list.
function Today:move(input)
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) and not self.week.inside then
      self.week:turn(by)
      return self:sound()
    end
  end
  local by, held = self.arrows:asked(input)
  if by and self.week:move(by, held) then self:sound() end
end

function Today:draw()
  if self.week then self.screen:draw(self.week, self.facts().weekday) end
end

return Today
