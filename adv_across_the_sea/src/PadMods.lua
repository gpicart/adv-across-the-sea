-- MODS, on the POKéPAD's cover (docs/dev/ui-plan.md).  The engine's manager
-- goes on underneath: what is on, what each one needs, the profiles and the
-- restart are its own; only the drawing is ours.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PadAnswers = require(folder .. "PadAnswers")
local PadModsScreen = require(folder .. "PadModsScreen")
local PadModsView = require(folder .. "PadModsView")

local PadMods = {}
PadMods.__index = PadMods

local LAYER, FRAME = "mod_manager", 1 / 60

function PadMods.new(engine, frame, isOn)
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, arrows = HeldArrows.new(),
    screen = PadModsScreen.new(engine, frame) }, PadMods)
end

-- START's tiles and OPTIONS are on the same cover.
function PadMods:take()
  self.isOurs = self.isOn()
  PadAnswers.showMap(self.engine, LAYER, self.isOurs)
  if self.isOurs then self.frame:open(self.engine.StartList.open or self.engine.OptionMenu.isOpen()) end
end

-- The engine goes a row for each press, and there can be many mods.
function PadMods:hold(manager, input)
  local by, isHeld = self.arrows:asked(input)
  if isHeld and manager.screen ~= "options" and not manager.overlay then manager:moveCursor(by) end
end

function PadMods:handleInput(menu, input, handleInput)
  local manager = menu._mgr
  if not (self.isOurs and manager and input) then return handleInput(input) end
  if menu._prompt then return handleInput(input) end
  if manager.overlay then return handleInput(PadAnswers.sideways(input)) end
  self:hold(manager, input)
  handleInput(input)
end

function PadMods:draw(menu)
  local manager = menu._mgr
  local view = PadModsView.read(manager, menu._prompt)
  if not view then return false end
  function view.textOf(row)
    local isFine, text = pcall(row.value, manager.game)
    return isFine and tostring(text) or "----"
  end
  local left = self.screen:draw(view)
  -- The engine would go on past the end of what a mod says.
  if left and manager.descScroll then manager.descScroll = math.min(manager.descScroll, math.max(1, left + 1)) end
  return true
end

function PadMods:install()
  local menu = self.engine.ModManager
  local show, update, draw, handleInput = menu.show, menu.update, menu.draw, menu.handleInput
  function menu.show(...)
    local wasOpen = menu.open
    show(...)
    if menu.open and not wasOpen then self:take() end
  end
  function menu.update(...)
    self.frame:tick(FRAME)
    self.arrows:tick(FRAME)
    return update(...)
  end
  function menu.handleInput(input) return self:handleInput(menu, input, handleInput) end
  function menu.draw(...)
    if not (self.isOurs and menu.open and menu._mgr and self:draw(menu)) then return draw(...) end
  end
end

return PadMods
