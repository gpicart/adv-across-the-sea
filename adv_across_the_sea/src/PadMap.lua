-- The map in the POKéPAD's look: MAP, the TOWN MAP, the maps on the walls and
-- FLY.  What the engine's screen does stays as it is (its cursor, its modes
-- and flying); this only draws it.
local folder = (...):gsub("[^.]+$", "")
local MapCover = require(folder .. "MapCover")
local RegionSheet = require(folder .. "RegionSheet")
local PadFrame = require(folder .. "PadFrame")
local PadPieces = require(folder .. "PadPieces")
local PassPainter = require(folder .. "PassPainter")

local PadMap = {}
PadMap.__index = PadMap

local WIDTH, HEIGHT = 240, 160
local MAP, FOOT = MapCover.MAP, MapCover.FOOT
local DOWN = MAP.y - 16 -- the engine's own map starts at 16
local SHOWN = { wall = 3, fly = 10 } -- from which state of each mode there is something to see
local TITLE = { wall = "MAP", fly = "FLY TO" }
-- From where the usual cover has its title, its tabs and its keys to here.
local TITLE_AT, TABS_AT, KEYS_AT = { -6, -9 }, { 5, -9 }, { 0, 6 }
local NAME, GAP, RIGHT = 14, 7, 226
-- By the first word of the page's name.
local TABS = { KANTO = "c85038", SEVII = "2f8f9c", HOENN = "3c8c48", JOHTO = "c08a20" }
local PLAIN = "7c7c8c"
-- Where the sea has room for the rose of the winds.
local ROSES = { KANTO = { 187, 15 }, ["SEVII 1-3"] = { 183, 15 } }

-- `map`: src/RegionMapScreen.lua; `isOn()`: whether the screens are ours.
function PadMap.new(engine, map, isOn)
  local sheets = RegionSheet.new(engine, function(page, sec) return map:isSecret(page, sec) end)
  return setmetatable({ engine = engine, map = map, isOn = isOn, sheets = sheets,
    pieces = PadPieces.new(engine.Font), }, PadMap)
end

local function shifted(by, work)
  love.graphics.push()
  love.graphics.translate(by[1], by[2])
  work()
  love.graphics.pop()
end

local function wordOf(page) return page.name:match("^%S+") end

-- One tab for each region; the Sevii Islands' three pages share theirs, with
-- the name of the one that is open.
function PadMap.tabs(pages, page)
  local out, open = {}, 1
  for _, one in ipairs(pages) do
    local word = wordOf(one)
    if #out == 0 or out[#out].word ~= word then
      out[#out + 1] = { word = word, name = word, color = TABS[word] or PLAIN }
    end
    if one == page then open, out[#out].name = #out, one.name end
  end
  return out, open
end

-- What the line at the bottom says of the square: its name, and the cave or
-- the tower inside it that the player has seen.
function PadMap:words(state)
  if state.mode == "fly" then
    local text = state.flyText or {}
    return text.name or "", text.tall and text.sub or nil
  end
  if not state.nameShown then return "" end
  return state.mapSecName, self.map:insideOf(state)
end

function PadMap:keys(state)
  local out = {}
  local TYPE = self.engine.MapScreen.TYPE
  if state.mode == "fly" and (state.mapSecType == TYPE.CITY_CANFLY or state.mapSecType == TYPE.BATTLE_FRONTIER) then
    out[1] = { "A", "Fly" }
  end
  if #state.turns > 1 then out[#out + 1] = { "L R", "Region" } end
  out[#out + 1] = { "B", "Back" }
  return out
end

function PadMap:drawFoot(state)
  local font, pieces = self.engine.Font, self.pieces
  local name, inside = self:words(state)
  font.draw(name, NAME, FOOT - 1, PadFrame.INK.word)
  local last = NAME + font.measure(name)
  if inside and inside ~= name then
    font.draw(inside, last + GAP, FOOT, PadPieces.INK.word)
    last = last + GAP + font.measure(inside, PadPieces.INK.word)
  end
  local keys = self:keys(state)
  while #keys > 0 and last + GAP + pieces:keysWidth(keys) > RIGHT do table.remove(keys) end
  if #keys == 0 then return end
  shifted({ RIGHT - pieces:keysWidth(keys) - PadPieces.KEYS_X, KEYS_AT[2] }, function() pieces:drawKeys(keys) end)
end

-- A city nobody has been to is grey where one would fly, and one that is not
-- on the map yet is not told.
function PadMap:drawMarks(state, sheet)
  local TYPE, isFly = self.engine.MapScreen.TYPE, state.mode == "fly"
  for _, one in ipairs(sheet.marks) do
    local kind = one.isCity and self.map:kind(state, one.sec) or TYPE.ROUTE
    if kind ~= TYPE.NONE then
      local isPicked = one.isCity and one.sec == state.mapSecId and state.cursorFrame == 1
      self.sheets:drawMark(one.mark, one.x, one.y - (isPicked and 1 or 0), isFly and kind == TYPE.CITY_CANTFLY)
    end
  end
end

function PadMap:drawPlayer(state, manifest)
  if not (state.showPlayerIcon and state.playerIconVisible) then return end
  local who = state.female and manifest.sprites.may or manifest.sprites.brendan
  local image = self.engine.Kit.image(who.png or who)
  if image then love.graphics.draw(image, state.playerIconX * 8 - 4, state.playerIconY * 8 - 4 + DOWN) end
end

function PadMap:drawMap(state, page)
  local manifest = self.engine.MapScreen.manifest()
  local sheet, rose = self.sheets:of(page, manifest), ROSES[page.name]
  love.graphics.draw(sheet.ground, sheet.part, MAP.x, MAP.y)
  PadPieces.within(MAP.x, MAP.y, MAP.width, MAP.height, function()
    if rose then
      self.rose = self.rose or MapCover.rose()
      love.graphics.draw(self.rose, MAP.x + rose[1], MAP.y + rose[2])
    end
    shifted({ MAP.x, MAP.y }, function() self:drawMarks(state, sheet) end)
    self:drawPlayer(state, manifest)
  end)
end

-- The page alone, as a picture; it can be asked for while something is drawn.
function PadMap:picture(page)
  local canvas = love.graphics.newCanvas(MAP.width, MAP.height)
  canvas:setFilter("nearest", "nearest")
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas({ canvas, stencil = true })
  love.graphics.translate(-MAP.x, -MAP.y)
  self.map:within(page, self.drawMap, self, { session = self.engine.Runtime.getSession() }, page)
  love.graphics.pop()
  return canvas
end

function PadMap:drawCursor(state)
  self.cursors = self.cursors or { [0] = MapCover.cursor(8), MapCover.cursor(7) }
  local image = self.cursors[state.cursorFrame] or self.cursors[0]
  local half = math.floor(image:getWidth() / 2)
  love.graphics.draw(image, state.cursorSx - half, state.cursorSy - half + DOWN)
end

function PadMap:drawAll(state, page)
  self.cover = self.cover or MapCover.paint()
  love.graphics.draw(self.cover, 0, 0)
  self:drawMap(state, page)
  self:drawCursor(state)
  shifted(TITLE_AT, function() self.pieces:drawTitle(state.title or TITLE[state.mode]) end)
  shifted(TABS_AT, function() self.pieces:drawTabs(PadMap.tabs(state.turns, page)) end)
  self:drawFoot(state)
end

-- Called with the page open, as the engine's own drawing.
function PadMap:draw(state, page)
  love.graphics.push("all")
  love.graphics.setColor(PassPainter.color("000000"))
  love.graphics.rectangle("fill", 0, 0, WIDTH, HEIGHT)
  love.graphics.setColor(1, 1, 1, 1)
  if state.state >= SHOWN[state.mode] then self:drawAll(state, page) end
  self.engine.Kit.drawFade(state.pal, 0)
  love.graphics.pop()
end

return PadMap
