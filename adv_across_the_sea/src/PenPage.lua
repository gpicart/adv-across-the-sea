-- The sign of a pen (src/HomePen.lua): who may come and when, on a page of
-- ours over the map, drawn by src/PenScreen.lua.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PenScreen = require(folder .. "PenScreen")

local PenPage = {}
PenPage.__index = PenPage

local LAYER, FRAME = "across_the_sea_pen", 1 / 60
local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local UNKNOWN = "?????"

function PenPage.new(engine)
  local self = setmetatable({ engine = engine, arrows = HeldArrows.new(WAYS), screen = PenScreen.new(engine) }, PenPage)
  self.layer = {
    draw = function() if self.isOpen then self.screen:draw(self:view()) end end,
    update = function(dt) self.screen.frame:tick(dt or FRAME) end,
    handleInput = function(input) if self.isOpen then self:handleInput(input) end end,
  }
  return self
end

-- `sign`: { groups, chance }, as HomePen:sign gives it.
function PenPage:open(sign, done)
  self.sign, self.done, self.isOpen, self.above = sign, done, true, 0
  self.group, self.slot, self.isStill = 1, 1, true
  self.screen.frame:open()
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function PenPage:close()
  local done = self.done
  self.isOpen, self.done = false, nil
  self.engine.Stack.pop(LAYER)
  done()
end

function PenPage:sound() self.engine.Kit.playSe("SE_SELECT") end

-- To the sides one goes on in the group before or after.
function PenPage:move(across, down)
  local groups = self.sign.groups
  self.slot = self.slot + across
  if self.slot > #groups[self.group].mons then
    self.group, self.slot = self.group % #groups + 1, 1
  elseif self.slot < 1 then
    self.group = (self.group - 2) % #groups + 1
    self.slot = #groups[self.group].mons
  end
  self.group = (self.group - 1 + down) % #groups + 1
  self.slot = math.min(self.slot, #groups[self.group].mons)
end

-- The button that read the sign does not close it.
function PenPage:handleInput(input)
  self.isStill = self.isStill and input:isDown("a")
  if self.isStill then return end
  self.arrows:tick(FRAME)
  local way = self.arrows:asked(input)
  if way then
    self:sound()
    self:move(way[1], way[2])
  elseif input:wasPressed("a") or input:wasPressed("b") then
    self:sound()
    self:close()
  end
end

function PenPage:word()
  local group = self.sign.groups[self.group]
  local mon = group.mons[self.slot]
  return group.isOpen and mon.isSeen and self.engine.Pokemon.name(mon.species) or UNKNOWN
end

function PenPage:view()
  self.above = math.max(self.group - PenScreen.SEEN, math.min(self.above, self.group - 1))
  return { groups = self.sign.groups, chance = self.sign.chance, above = self.above, group = self.group,
    slot = self.slot, word = self:word() }
end

return PenPage
