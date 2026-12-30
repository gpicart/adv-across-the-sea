-- The JUKEBOX: the songs of each region, and which one the room has
-- (src/HomeJukebox.lua); drawn by src/JukeboxScreen.lua.
local folder = (...):gsub("[^.]+$", "")
local HeldArrows = require(folder .. "HeldArrows")
local JukeboxScreen = require(folder .. "JukeboxScreen")

local JukeboxPage = {}
JukeboxPage.__index = JukeboxPage

local SIDES = { left = -1, right = 1, l = -1, r = 1 }

function JukeboxPage.new(engine, jukebox)
  return setmetatable({ engine = engine, jukebox = jukebox, screen = JukeboxScreen.new(engine),
    arrows = HeldArrows.new() }, JukeboxPage)
end

function JukeboxPage:open(_, host)
  local list, at = self.jukebox:place()
  self.host, self.list, self.cursor = host, list, at or 1
  self:learn()
end

-- Which list and which song is on.
function JukeboxPage:learn()
  local list, at = self.jukebox:place()
  self.on = at and { list = list, at = at }
end

function JukeboxPage:isOn(at) return self.on ~= nil and self.on.list == self.list and self.on.at == at end

function JukeboxPage:turn(by)
  self.list = (self.list - 1 + by) % #self.jukebox.lists + 1
  self.cursor = self.on and self.on.list == self.list and self.on.at or 1
end

-- The one that is on is put out.
function JukeboxPage:choose()
  local list = self.jukebox.lists[self.list]
  if self:isOn(self.cursor) then
    self.jukebox:pick()
  else
    self.jukebox:pick(list.region, list.songs[self.cursor].song)
  end
  self:learn()
end

function JukeboxPage:hear(input, dt)
  self.arrows:tick(dt)
  local by = self.arrows:asked(input)
  if by then
    self.host:sound()
    self.cursor = (self.cursor - 1 + by) % #self.jukebox.lists[self.list].songs + 1
  elseif input:wasPressed("a") then
    self.host:sound()
    self:choose()
  else
    for button, side in pairs(SIDES) do
      if input:wasPressed(button) then
        self.host:sound()
        return self:turn(side)
      end
    end
  end
end

function JukeboxPage:view()
  local lists = self.jukebox.lists
  local on = self.on and lists[self.on.list]
  return { lists = lists, list = self.list, cursor = self.cursor,
    isOn = function(at) return self:isOn(at) end, region = on and on.region, song = on and on.songs[self.on.at] }
end

return JukeboxPage
