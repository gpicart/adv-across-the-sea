-- The team, inside the POKéPAD (docs/dev/screens-plan.md).  The engine's party
-- menu goes on underneath, wherever it is opened: who can learn, what an item
-- does and who may battle are its own.  Ours are the drawing and the way the
-- cursor goes, which has no CANCEL to stop at.  What this mod does not know is
-- drawn whole by Emerald's.
local folder = (...):gsub("[^.]+$", "")
local PadFrame = require(folder .. "PadFrame")
local PadPartyKeys = require(folder .. "PadPartyKeys")
local PadPartyScreen = require(folder .. "PadPartyScreen")
local PadPartyView = require(folder .. "PadPartyView")

local Padlock = require(folder .. "Padlock")

local PadParty = {}
PadParty.__index = PadParty

local LAYER, FRAME = "party", 1 / 60
local STEPS = { up = -1, down = 1 }
local ARROWS = { up = true, down = true, left = true, right = true }
local SPRITES = { "mon", "ball", "status", "item" }

function PadParty.new(engine, facts, darken, isOn, limit)
  local frame = PadFrame.new(engine.Font, facts, darken)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, limit = limit,
    view = PadPartyView.new(engine, limit),
    screen = PadPartyScreen.new(frame, engine) }, PadParty)
end

-- Not in a lesson, which goes by the frame and points at Emerald's places.
function PadParty:shows(menu)
  return self.isOurs and not menu._pokedude and next(menu._party or {}) ~= nil and PadPartyKeys.knows(menu)
end

-- The map is seen round the cover, and there is none round Emerald's.
function PadParty:opened(menu, isOver)
  self.frame:open(isOver)
  for _, layer in ipairs(self.engine.Stack._layers) do
    if layer.id == LAYER then layer.fullscreen = function() return not self:shows(menu) end end
  end
end

-- Emerald's small pictures are the engine's sprites, over any drawing.
function PadParty:hideSprites(menu, isHidden)
  for _, slot in pairs(menu._oam or {}) do
    for _, key in ipairs(SPRITES) do
      if slot[key] then self.engine.Oam.setInvisible(slot[key], isHidden) end
    end
  end
end

function PadParty:draw(menu)
  self:hideSprites(menu, true)
  if menu.open and not self.engine.SummaryMenu.isOpen() then self.screen:draw(self.view:of(menu)) end
end

function PadParty:go(menu, key, to)
  if menu[key] == to then return end
  menu[key] = to
  self.engine.Kit.playSe("SE_SELECT")
end

local function pressed(input)
  for arrow in pairs(ARROWS) do
    if input:wasPressed(arrow) then return arrow end
  end
end

-- `input`, with `button` instead of the arrows.
local function with(input, button)
  return { wasPressed = function(_, key) return key == button or not ARROWS[key] and input:wasPressed(key) end }
end

-- What the engine is told.  YES and NO are side by side here, and the moves
-- beside the other actions; for the engine they are one over the other.
function PadParty:translated(menu, input)
  local arrow = pressed(input)
  if not arrow or menu._hpAnim or (menu._fadeDir or 0) ~= 0 then return input end
  if PadPartyKeys.walks(menu) then
    if STEPS[arrow] then self:go(menu, "cursor", PadPartyKeys.step(menu, STEPS[arrow])) end
    return with(input)
  end
  if menu.mode == "action" then
    self:go(menu, "actionCursor", PadPartyKeys.actionAt(menu, STEPS[arrow]))
    return with(input)
  end
  if STEPS[arrow] and menu.mode ~= "yesno" then return input end
  if menu.mode == "yesno" and arrow == (menu._yesNoCursor == 1 and "right" or "left") then
    return with(input, "down")
  end
  return with(input)
end

function PadParty:install()
  local menu = self.engine.PartyMenu
  local show, draw, handle, update = menu.show, menu.draw, menu.handleInput, menu.update
  function menu.show(...)
    local isOver = self.engine.StartList.open or self.engine.BagMenu.open or self.engine.PcMenu.open
    show(...)
    self.isOurs = self.isOn() and menu.mode ~= "oak"
    if self.isOurs then self:opened(menu, isOver) end
  end
  function menu.draw(...)
    if self:shows(menu) then return self:draw(menu) end
    if self.isOurs then self:hideSprites(menu, false) end
    draw(...)
    if self.limit and menu.open then Padlock.onTeam(menu._party or {}, self.limit) end
  end
  function menu.handleInput(input, ...)
    return handle(self:shows(menu) and self:translated(menu, input) or input, ...)
  end
  function menu.update(dt, ...)
    self.frame:tick(dt or FRAME)
    return update(dt, ...)
  end
end

return PadParty
