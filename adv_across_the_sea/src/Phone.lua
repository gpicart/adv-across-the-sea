-- The PHONE of the POKéPAD (docs/dev/pokepad-plan.md): the contacts of each
-- region, and calling one.  A layer of the engine's menus, over START's.
local folder = (...):gsub("[^.]+$", "")
local PhoneBook = require(folder .. "PhoneBook")
local PhoneScreen = require(folder .. "PhoneScreen")

local Phone = {}
Phone.__index = Phone

local LAYER = "adv_phone"
local STEPS = { up = -1, down = 1 }
local TURNS = { l = -1, left = -1, r = 1, right = 1 }
local WAIT, REPEAT = 0.35, 0.08 -- seconds until a held button goes on, and between its steps
local NO_SIGNAL = "gText_CallCantBeMadeHere"
local DIM = 0.5 -- the map round the screen, as the POKéPAD has it

-- `own`: regions, { id, name, list() } in the order of the pages; here(), the
-- id of the region the player is in; pictures (src/PhonePictures.lua);
-- call(options), which opens src/CallBox.lua.
function Phone.new(engine, own)
  local self = setmetatable({ engine = engine, own = own, screen = PhoneScreen.new(engine.Font), held = 0 }, Phone)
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
  self.session, self.held = session, 0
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
  self.own.call({
    session = self.session, name = contact.name, text = self:text(contact),
    onDone = function() if self.book then self:refresh() end end,
  })
end

function Phone:sound(moved)
  if moved then self.engine.Kit.playSe("SE_SELECT") end
end

-- Up and down go on while they are held.
function Phone:step(input)
  for button, by in pairs(STEPS) do
    if input:wasPressed(button) then
      self.held = 0
      return self:sound(self.book:move(by))
    end
    if input:isDown(button) and self.held > WAIT then
      self.held = self.held - REPEAT
      return self:sound(self.book:move(by, true))
    end
  end
  if not (input:isDown("up") or input:isDown("down")) then self.held = 0 end
end

function Phone:handleInput(input)
  if input:wasPressed("b") or input:wasPressed("start") then
    self:sound(true)
    return self:close()
  end
  if input:wasPressed("a") then return self:call() end
  for button, by in pairs(TURNS) do
    if input:wasPressed(button) then return self:sound(self.book:turn(by)) end
  end
  self:step(input)
end

function Phone:update(dt) self.held = self.held + dt end

function Phone:draw()
  if not self.book then return end
  self.engine.Renderer.battleDim = DIM
  love.graphics.setColor(0, 0, 0, DIM)
  love.graphics.rectangle("fill", 0, 0, 240, 160)
  local view = self.book:view()
  view.picture = self.own.pictures:get(self.book:contact().picture)
  self.screen:draw(view)
end

return Phone
