-- The PHONE of the POKéPAD (docs/dev/pokepad-plan.md): the contacts of each
-- region, and calling one.  A layer of the engine's menus, over START's.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local PhoneBook = require(folder .. "PhoneBook")
local PhoneScreen = require(folder .. "PhoneScreen")

local Phone = {}
Phone.__index = Phone

local LAYER = "adv_phone"
local REGIONS, TABS = { l = -1, r = 1 }, { left = -1, right = 1 }
local NO_SIGNAL = "gText_CallCantBeMadeHere"
local DIM = 0.5 -- the map round the screen, as the POKéPAD has it

-- `own`: regions, { id, name, list() } in the order of the pages; here(), the
-- id of the region the player is in; pictures (src/PhonePictures.lua);
-- call(options), which opens src/CallBox.lua.
function Phone.new(engine, own)
  local self = setmetatable({ engine = engine, own = own, screen = PhoneScreen.new(engine.Font),
    arrows = HeldArrows.new() }, Phone)
  self.layer = {
    draw = function() self:draw() end,
    update = function(dt) self:update(dt or 1 / 60) end,
    handleInput = function(input) self:handleInput(input) end,
  }
  return self
end

-- Whether there is anybody to call.
function Phone:hasContacts()
  for _, region in ipairs(self.own.regions) do
    if #region.list() > 0 then return true end
  end
  return false
end

function Phone:open(session)
  local pages = {}
  for index, region in ipairs(self.own.regions) do
    pages[index] = { id = region.id, name = region.name, contacts = region.list() }
  end
  self.session = session
  self.book = PhoneBook.new(pages, PhoneScreen.ROWS, self.own.here())
  self.engine.Stack.push(LAYER, self.layer, { hideBelow = true })
end

function Phone:close()
  self.book = nil
  self.engine.Stack.pop(LAYER)
end

function Phone:refresh()
  self.book:refresh(function(id)
    for _, region in ipairs(self.own.regions) do
      if region.id == id then return region.list() end
    end
  end)
end

-- As in Hoenn, the phone works under the sky only.
function Phone:message(contact)
  local calls = self.engine.MatchCall
  local map = calls.currentDef()
  if map and calls.mapTypeAllowsTeleportAndFly(map.mapType) then return contact.call() end
  return { key = NO_SIGNAL, ctx = calls.textCtx(self.session) }
end

function Phone:text(contact)
  local message = self:message(contact)
  if message.ir then return message end
  return { ir = self.engine.CallTexts.messageIr(message), ctx = message.ctx or message.parts[1].ctx }
end

function Phone:call()
  local contact = self.book:contact()
  if not contact then return end
  self.own.call({
    session = self.session, name = contact.name, text = self:text(contact),
    onDone = function() if self.book then self:refresh() end end,
  })
end

function Phone:sound(moved)
  if moved then self.engine.Kit.playSe("SE_SELECT") end
end

-- B leaves a road before it leaves the PHONE; START leaves at once.
function Phone:back(isLeaving)
  self:sound(true)
  if isLeaving or not self.book:close() then self:close() end
end

-- Opens a road, or calls.
function Phone:choose()
  if self.book:open() then return self:sound(true) end
  self:call()
end

-- Left and right go to the tab beside, L and R to another region; whether
-- one of them was pressed.
function Phone:turn(input)
  for button, by in pairs(TABS) do
    if input:wasPressed(button) then return true, self:sound(self.book:turnTab(by)) end
  end
  for button, by in pairs(REGIONS) do
    if input:wasPressed(button) then return true, self:sound(self.book:turn(by)) end
  end
  return false
end

function Phone:handleInput(input)
  if input:wasPressed("b") or input:wasPressed("start") then return self:back(input:wasPressed("start")) end
  if input:wasPressed("a") then return self:choose() end
  if self:turn(input) then return end
  local by, held = self.arrows:asked(input)
  if by then self:sound(self.book:move(by, held)) end
end

function Phone:update(dt) self.arrows:tick(dt) end

function Phone:draw()
  if not self.book then return end
  self.engine.Renderer.battleDim = DIM
  love.graphics.setColor(0, 0, 0, DIM)
  love.graphics.rectangle("fill", 0, 0, 240, 160)
  local view, item = self.book:view(), self.book:item()
  view.picture = self.own.pictures:get(item and item.picture)
  self.screen:draw(view)
end

return Phone
