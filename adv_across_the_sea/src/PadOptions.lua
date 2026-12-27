-- OPTIONS, inside the POKéPAD (docs/dev/ui-plan.md): a cover with a tile for
-- each section, and a page with its rows.  The rows are the engine's, with
-- those that mods add; only the order, the drawing and the buttons are ours.
-- The engine's menu is open underneath: what a row opens inside it is its own.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local OptionIcons = require(folder .. "OptionIcons")
local OptionSections = require(folder .. "OptionSections")
local PadOptionScreen = require(folder .. "PadOptionScreen")
local PadPages = require(folder .. "PadPages")
local PadPieces = require(folder .. "PadPieces")
local PadScreen = require(folder .. "PadScreen")

local PadOptions = {}
PadOptions.__index = PadOptions

local LAYER, TITLE = "option", "OPTIONS"
local ARROWS = { "up", "down", "left", "right" }
local TURNS, STEPS = { l = -1, r = 1 }, { left = -1, right = 1 }
local FRAME = 1 / 60

local function tiles()
  local out = {}
  for number, section in ipairs(OptionSections.LIST) do
    out[number] = { name = section.name, room = section.room, color = section.color, hint = section.hint,
      icon = section.id, drawing = OptionIcons[section.id] }
  end
  return out
end

function PadOptions.new(engine, frame, isOn)
  local own = tiles()
  return setmetatable({ engine = engine, frame = frame, isOn = isOn, tiles = own, arrows = HeldArrows.new(),
    cover = PadScreen.new(frame, { own }),
    screen = PadOptionScreen.new(frame, PadPieces.new(engine.Font), engine.Strings) }, PadOptions)
end

-- In the words of the game that is on: the engine's list has FireRed's.
function PadOptions:cartWords(rows)
  local engine, context = self.engine, self.context
  for _, cart in ipairs(engine.OptionMenu.CART) do
    for _, row in ipairs(rows) do
      if row.id == cart.id and cart.choices then
        row.label = engine.RomText.plain(cart.label)
        row.value = function()
          local chosen = tonumber(engine.Options.block(context.options)[cart.key]) or 0
          return (engine.RomText.plain(cart.choices[chosen + 1]):gsub("{[^}]*}", ""))
        end
      end
    end
  end
  return rows
end

-- The place of the cover for each section that has rows.
local function pagesOf(sections, own)
  local page = {}
  for number, rows in ipairs(sections) do
    if #rows > 0 then page[number] = { entry = number, tile = own[number] } end
  end
  return PadPages.of({ page })
end

-- The rows that mods add to the engine's first page alone, where its pages
-- are put together, such as the page of Vivid Worlds.
function PadOptions:added(rows)
  local pages, known, out = self.engine.OptionPages, {}, {}
  for _, row in ipairs(rows) do known[row] = true end
  for _, group in ipairs(pages.GROUPS) do known[group.id] = true end
  local function openPage(title, members) self:openPage(title, members) end
  for _, row in ipairs(pages.group(rows, openPage)) do
    if not (known[row] or row.id and known[row.id]) then out[#out + 1] = row end
  end
  return out
end

function PadOptions:openPage(title, rows)
  self.page, self.chosen = { title = title, rows = rows, from = self.chosen }, 1
end

function PadOptions:closePage()
  self.page, self.chosen = nil, self.page.from
end

-- The menu that was just opened is ours until it closes, whatever is chosen
-- in it.
function PadOptions:take(menu)
  local pages = self.engine.OptionPages
  self.context = menu._st.ctx
  local rows = self:cartWords(pages.build(self.context))
  for _, row in ipairs(self:added(rows)) do rows[#rows + 1] = row end
  self.sections, self.page = OptionSections.sort(rows, pages.GROUPS), nil
  self.pages = pagesOf(self.sections, self.tiles)
  if not self.open or #self.sections[self.open] == 0 then self.open = next(self.pages.pages[1]) end
  self.isInside, self.chosen = false, 1
  self.frame:open(self.engine.StartList.open) -- START's tiles are on the same cover
  for _, layer in ipairs(self.engine.Stack._layers) do
    if layer.id == LAYER then layer.fullscreen = not self.isOurs end
  end
end

-- SHADER FX is a list inside the engine's screen (src/PadShaders.lua).
function PadOptions:shows() return self.isOurs and not self.engine.ShaderMenu.isOpen() end

function PadOptions:sound() self.engine.Kit.playSe("SE_SELECT") end

-- The rows in sight: a mod's page, or the open section.
function PadOptions:rows() return self.page and self.page.rows or self.sections[self.open] end

function PadOptions:row() return self:rows()[self.chosen] end

function PadOptions:textOf(row)
  if not row.value then return "" end
  local isFine, text = pcall(row.value, self.context)
  return isFine and tostring(text) or "----"
end

function PadOptions:change(row, by)
  self:sound()
  local game = self.context.game
  if row.step(self.context, by) and game and game.writeOptions then game:writeOptions() end
  self.chosen = math.max(1, math.min(self.chosen, #self:rows())) -- a row can hide others
end

-- To the section beside that has rows.
function PadOptions:turn(by)
  local count = #self.sections
  repeat self.open = (self.open - 1 + by) % count + 1 until #self.sections[self.open] > 0
  self.chosen = 1
  self:sound()
end

function PadOptions:enter()
  self.isInside, self.chosen = true, 1
  self:sound()
end

function PadOptions:onCover(menu, input)
  if input:wasPressed("a") then return self:enter() end
  if input:wasPressed("b") or input:wasPressed("start") then return menu.close() end
  for _, arrow in ipairs(ARROWS) do
    if input:wasPressed(arrow) then
      local to = self.pages:step(self.open, arrow)
      if to ~= self.open then
        self.open = to
        self:sound()
      end
      return
    end
  end
end

-- A runs a row that opens something, and changes any other.
function PadOptions:press(row)
  if not row.activate then return row.step and self:change(row, 1) end
  self:sound()
  row.activate(self.context)
end

function PadOptions:walk(by, isHeld)
  local count = #self:rows()
  if count == 0 then return end
  self.chosen = (self.chosen - 1 + by) % count + 1
  if count > 1 and not isHeld then self:sound() end
end

function PadOptions:onPage(input)
  local row = self:row()
  if input:wasPressed("b") or input:wasPressed("start") then
    if self.page then self:closePage() else self.isInside = false end
    return self:sound()
  end
  if input:wasPressed("a") then return row and self:press(row) end
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) then return not self.page and self:turn(by) end
  end
  for button, by in pairs(STEPS) do
    if input:wasPressed(button) then return row and row.step and self:change(row, by) end
  end
  local by, isHeld = self.arrows:asked(input)
  if by then self:walk(by, isHeld) end
end

function PadOptions:handleInput(menu, input)
  if not self.isInside then return self:onCover(menu, input) end
  self:onPage(input)
end

function PadOptions:draw()
  if not self.isInside then return self.cover:draw({ pages = self.pages, entry = self.open, title = TITLE }) end
  self.screen:draw({ page = self.page, sections = self.sections, open = self.open, chosen = self.chosen,
    textOf = function(row) return self:textOf(row) end })
end

function PadOptions:install()
  local menu = self.engine.OptionMenu
  local show, update, draw, handleInput = menu.show, menu.update, menu.draw, menu.handleInput
  function menu.show(...)
    show(...)
    self.isOurs = self.isOn()
    if self.isOurs then self:take(menu) end
  end
  function menu.update(dt, ...)
    self.frame:tick(dt or FRAME)
    self.arrows:tick(dt or FRAME)
    return update(dt, ...)
  end
  function menu.draw(...)
    if not self:shows() then return draw(...) end
    if menu._st.pages then self:draw() end
  end
  function menu.handleInput(input, ...)
    if not (input and self:shows()) then return handleInput(input, ...) end
    if menu._st.pages then self:handleInput(menu, input) end
  end
end

return PadOptions
