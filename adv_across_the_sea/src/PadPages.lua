-- Where each of START's rows is on the POKéPAD, and how the cursor goes from
-- one to the next.  Pure Lua: a page is a table of places, two lines of
-- `columns` of them (five unless it says so), each { entry = its number on the
-- list, tile = how it looks }.
local PadTiles = require((...):gsub("[^.]+$", "") .. "PadTiles")

local PadPages = {}
PadPages.__index = PadPages

local COLUMNS, LINES = PadTiles.COLUMNS, PadTiles.LINES
local PER_PAGE = COLUMNS * LINES

local function columnsOf(page) return page.columns or COLUMNS end
PadPages.columnsOf = columnsOf

local function numbered(entries)
  local byId = {}
  for index, entry in ipairs(entries) do
    if entry.id and not byId[entry.id] then byId[entry.id] = index end
  end
  return byId
end

local function firstOf(byId, tile)
  for _, id in ipairs(tile.rows) do
    if byId[id] then return byId[id] end
  end
end

-- The first page; `placed` gets the entries that are among them.
local function mainPage(entries, placed)
  local page, byId = { columns = PadTiles.MAIN }, numbered(entries)
  for place, tile in ipairs(PadTiles.PLACES) do
    local entry = firstOf(byId, tile)
    if entry then page[place], placed[entry] = { entry = entry, tile = tile }, true end
  end
  return page
end

local function otherTile(entry)
  local known, plain = PadTiles.OTHERS[entry.id], PadTiles.PLAIN
  return known or { name = entry.label, icon = plain.icon, color = plain.color, hint = plain.hint }
end

-- What closes the last page, in this order.
local LAST = { "mods", "exit" }
local isLast = { mods = true, exit = true }

-- The numbers of the entries that are not on the first page, MODS and EXIT
-- the last.
local function others(entries, placed)
  local out, last = {}, {}
  for index, entry in ipairs(entries) do
    if isLast[entry.id] and not last[entry.id] then
      last[entry.id] = index
    elseif not placed[index] then
      out[#out + 1] = index
    end
  end
  for _, id in ipairs(LAST) do out[#out + 1] = last[id] end
  return out
end

-- `entries`: START's list, as the engine and the other mods leave it.
function PadPages.new(entries)
  local placed = {}
  local pages = { mainPage(entries, placed) }
  for count, index in ipairs(others(entries, placed)) do
    local page = 2 + math.floor((count - 1) / PER_PAGE)
    pages[page] = pages[page] or {}
    pages[page][(count - 1) % PER_PAGE + 1] = { entry = index, tile = otherTile(entries[index]) }
  end
  return PadPages.of(pages)
end

-- With the pages already made.
function PadPages.of(pages) return setmetatable({ pages = pages }, PadPages) end

-- The page and the place of an entry.
function PadPages:find(entry)
  for number, page in ipairs(self.pages) do
    for place = 1, columnsOf(page) * LINES do
      if page[place] and page[place].entry == entry then return number, place end
    end
  end
end

local function lineOf(page, place)
  local columns = columnsOf(page)
  return math.ceil(place / columns), (place - 1) % columns + 1
end

-- The tile of `line` nearest to `column`: that one, or the ones beside it.
local function nearest(page, line, column)
  local columns = columnsOf(page)
  for away = 0, columns do
    for _, at in ipairs({ column - away, column + away }) do
      local found = at >= 1 and at <= columns and page[(line - 1) * columns + at]
      if found then return found.entry end
    end
  end
end

-- On a page, starting at a column: that line if it has a tile, or the other.
local function land(page, line, column)
  return nearest(page, line, column) or nearest(page, LINES + 1 - line, column)
end

-- The line and the column of a place.  On a page with one line it is still the
-- line the cursor came from, so that it goes on along that one.
function PadPages:spot(number, place)
  local line, column = lineOf(self.pages[number], place)
  if nearest(self.pages[number], LINES + 1 - line, column) or not self.line then self.line = line end
  return self.line, column
end

-- L and R: the page beside, in the same place if there is a tile.
function PadPages:turn(entry, by)
  local number, place = self:find(entry)
  if #self.pages < 2 or not number then return entry end
  local page = self.pages[(number - 1 + by) % #self.pages + 1]
  return land(page, self:spot(number, place)) or entry
end

local function sideways(self, number, place, by)
  local line, column = self:spot(number, place)
  local page = self.pages[number]
  for at = column + by, by > 0 and columnsOf(page) or 1, by do
    local found = page[place - column + at]
    if found then return found.entry end
  end
  page = self.pages[(number - 1 + by) % #self.pages + 1]
  return land(page, line, by > 0 and 1 or columnsOf(page))
end

-- The entry the cursor goes to from `entry`: past the last column is the
-- next page, and past the last page the first one.
function PadPages:step(entry, direction)
  local number, place = self:find(entry)
  if not number then return entry end
  if direction == "left" then return sideways(self, number, place, -1) or entry end
  if direction == "right" then return sideways(self, number, place, 1) or entry end
  local line, column = lineOf(self.pages[number], place)
  return nearest(self.pages[number], LINES + 1 - line, column) or entry
end

return PadPages
