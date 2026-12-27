-- One Pokedex with a book for each region: Emerald's screen, which opens on
-- the book of the region the player is in.  L and R turn to the others, once
-- the player has been there, and to the NATIONAL DEX.
--
-- Emerald has one regional list, Hoenn's, and asks it for everything: while
-- another book is open it answers with that region's.
local RegionDexTabs = require((...):gsub("[^.]+$", "") .. "RegionDexTabs")

local RegionDex = {}
RegionDex.__index = RegionDex

local TURNS = { l = -1, r = 1 }
-- Mew; Jirachi and Deoxys.
local GIVEN = { region = 1, host = 2 }

local function numbersOf(order)
  local out = {}
  for number, national in ipairs(order or {}) do out[national] = number end
  return order and out
end

-- `screen` is src/RegionMapScreen.lua; `rows` are main.lua's.  A region says
-- in `dex` how many its list has, and in `dexOrder` which they are, unless
-- they are the first of the national one; the last `dexGiven` are given away,
-- and those from `dexFirst` on are its own and not of the regions before.
function RegionDex.new(engine, screen, rows)
  local self = setmetatable({ engine = engine, screen = screen, travel = screen.travel,
    host = { name = screen.host.name } }, RegionDex)
  self.books = {}
  for _, row in ipairs(rows) do
    local region = row.region
    self.books[row] = { name = region.name:upper(), row = row, last = region.dex, order = region.dexOrder,
      numbers = numbersOf(region.dexOrder), given = region.dexGiven or GIVEN.region, first = region.dexFirst or 1,
      cover = region.dexCover }
  end
  self.rows = rows
  self.national = { name = "NATIONAL", short = "NAT'L", national = true }
  return self
end

-- The book of the region the player is in.
function RegionDex:home()
  return self.books[self.travel:here()] or self.host
end

-- The one that is open, or would be.
function RegionDex:book()
  return self.open or self:home()
end

-- A Pokemon's number in a book of ours.
local function numberIn(book, national)
  national = tonumber(national)
  if book.numbers then return book.numbers[national] end
  return national and national >= 1 and national <= book.last and national or nil
end

-- A Pokemon's number in any book.
function RegionDex:numberOf(book, species)
  if book.row then return numberIn(book, species) end
  return self.hostNumber(species)
end

-- Whether the player has seen one that is in `book` and not in `home`: a
-- first partner can be from the other side of the sea.
function RegionDex:hasSeen(book, home)
  local session = self.engine.Runtime.getSession()
  for species, on in pairs(session.dex and session.dex.seen or {}) do
    species = on and on ~= 0 and tonumber(species)
    local isOwn = species and species >= (book.first or 1) and self:numberOf(book, species)
    if isOwn and not self:numberOf(home, species) then return true end
  end
  return false
end

-- The books to turn to, the player's own region first.  `all`: also those of
-- the regions the player knows nothing of.
function RegionDex:shelf(national, all)
  self.screen:load()
  local home = self:home()
  local out = { home }
  local function add(book)
    if book ~= home and (all or self.travel:beenIn(book.row) or self:hasSeen(book, home)) then out[#out + 1] = book end
  end
  add(self.host)
  for _, row in ipairs(self.rows) do add(self.books[row]) end
  if national then out[#out + 1] = self.national end
  return out
end

-- Emerald's context for the screen, with the list of the open book.
function RegionDex:context(own, state)
  local context, book = own(state), self:book()
  if not book.row then return context end
  local list = {}
  for number = 1, book.last do list[number] = book.order and book.order[number] or number end
  context.orders = setmetatable({ numerical_hoenn = list }, { __index = context.orders })
  context.hoennNumber = function(national) return numberIn(book, national) end
  return context
end

local function openedBook(self, state)
  local list = self.engine.DexList
  if state.dexMode == list.DEX_MODE_NATIONAL then return self.national end
  return self:book()
end

local function placeOf(self, state, shelf)
  for at, book in ipairs(shelf) do
    if book == openedBook(self, state) then return at end
  end
  return 1
end

-- Turns to the next book; the screen goes dark and is drawn again.
function RegionDex:turn(state, by)
  local shelf = self:shelf(state.nationalEnabled)
  if #shelf < 2 then return false end
  local engine, list = self.engine, self.engine.DexList
  local book = shelf[(placeOf(self, state, shelf) - 1 + by) % #shelf + 1]
  if not book.national then self.open = book end
  state.dexMode = book.national and list.DEX_MODE_NATIONAL or list.DEX_MODE_HOENN
  state.dexOrder, state.selected = list.ORDER_NUMERICAL, 0
  state.ctx = engine.Pokedex.context(state)
  self:count(state)
  engine.Kit.playSe("SE_DEX_PAGE")
  state.pal:beginFade(engine.PalFade.ALL, 0, 0, 16, engine.PalFade.BLACK)
  state.fn, state.state = "openMain", 0
  return true
end

function RegionDex:count(state)
  local counts = self.engine.DexList.counts(state.ctx)
  state.counts = counts
  if state.nationalEnabled then
    state.seenCount, state.ownCount = counts.nationalSeen, counts.nationalOwned
  else
    state.seenCount, state.ownCount = counts.hoennSeen, counts.hoennOwned
  end
end

local function wrapScreen(self, screen)
  local context, number, input = screen.context, screen.hoennNumber, screen.tasks.mainInput
  function screen.context(state) return self:context(context, state) end
  function screen.hoennNumber(national)
    local book = self:book()
    if book.row then return numberIn(book, national) end
    return number(national)
  end
  function screen.tasks.mainInput(state, pressed)
    local new = pressed.new or {}
    for key, by in pairs(TURNS) do
      local still = state.menuY == 0 and state.scrollTimer == 0 and not state.menuIsOpen
      if new[key] and still and not state.isSearchResults and self:turn(state, by) then return end
    end
    return input(state, pressed)
  end
  for _, name in ipairs({ "show", "showCaughtMon" }) do
    local own = screen[name]
    screen[name] = function(...)
      -- The place in the list is remembered only for the same book.
      if self.open or self.last ~= self:home() then screen.lastSelected = 0 end
      self.open, self.last = nil, self:home()
      return own(...)
    end
  end
end

local function withVersion(save, version)
  if save.version or not version then return save end
  return setmetatable({ version = version }, { __index = save })
end

-- The tabs over the list, and a cover for each region's book.  The screen
-- fades last: the tabs are drawn before it.
function RegionDex:drawTabs(state)
  local names, shelf = {}, self:shelf(state.nationalEnabled)
  for at, book in ipairs(shelf) do names[at] = book.short or book.name end
  RegionDexTabs.drawList(self.engine.Font, names, placeOf(self, state, shelf))
  -- Emerald counts the NATIONAL DEX and the last regional book.
  local book = self:book()
  if book.row then RegionDexTabs.rename(self.engine.Font, state.sprites, book.name) end
end

local function wrapLooks(self, screen, gfx, kit)
  local draw, fade, palette = screen.draw, kit.drawFade, gfx.bgPalette
  local drawing
  function screen.draw(state)
    drawing = state and state.shown and state.page == screen.PAGE.MAIN and state
    draw(state)
    drawing = nil
  end
  function kit.drawFade(...)
    local state = drawing
    drawing = nil
    if state then self:drawTabs(state) end
    return fade(...)
  end
  function gfx.bgPalette(set)
    local own, state = palette(set), screen.active()
    local book = state and openedBook(self, state)
    if book and book.row then return RegionDexTabs.cover(own, book.cover) end
    return own
  end
end

-- Until the NATIONAL DEX, what counts is being in any region's book.
local function wrapCounts(self, dex, menu)
  local number, summary, info = dex.regionalNumber, dex.summaryCount, menu.continueInfoFromSave
  local all = false
  function dex.regionalNumber(species, version)
    local home = self:home()
    if not all then
      if home.row then return numberIn(home, species) end
      return number(species, version)
    end
    local found = number(species, version)
    for _, row in ipairs(self.rows) do found = found or numberIn(self.books[row], species) end
    return found
  end
  function dex.summaryCount(save)
    all = true
    local ok, count = pcall(summary, save)
    all = false
    if not ok then error(count, 0) end
    return count
  end
  function menu.continueInfoFromSave(save, version)
    local out = info(save, version)
    if out then out.dexCount = dex.summaryCount(withVersion(save, version)) end
    return out
  end
end

-- Whether the save has caught all a region asks for: the last ones of each
-- list, which are given away, are not needed.  `row` is nil for Emerald's.
function RegionDex:isComplete(row, dex)
  local engine, have = self.engine, {}
  for species, on in pairs(dex and dex.caught or {}) do
    local number = on and on ~= 0 and self:numberOf(row and self.books[row] or self.host, tonumber(species))
    if number then have[number] = true end
  end
  local needed = row and self.books[row].last - self.books[row].given or engine.Dex.regionalMax() - GIVEN.host
  for number = 1, needed do
    if not have[number] then return false end
  end
  return true
end

-- The books as Advance Pokedex takes them, the player's region first (its
-- src/dex/Books.lua says what each has).
function RegionDex:exported(all)
  local out = {}
  for i, book in ipairs(self:shelf(false, all)) do
    local row = book.row
    out[i] = {
      id = row and row.region.id or book.name:lower(), name = book.name,
      game = row and row.import and row.import.game or self.engine.GameVersion.get(),
      family = row and row.import and "frlg" or "rse",
      numberOf = function(species) return self:numberOf(book, species) end,
      owns = function(mapId) return self:ownerOf(mapId) == book end,
      open = function() self.open, self.engine.Pokedex.lastSelected = book, 0 end,
    }
  end
  return out
end

function RegionDex:ownerOf(mapId)
  for _, row in ipairs(self.rows) do
    if row.owns(mapId) then return self.books[row] end
  end
  return self.host
end

-- What the screen calls Hoenn's own list, when another is open.
local function wrapTexts(self, texts)
  local plain = texts.plain
  function texts.plain(key, ...)
    local text = plain(key, ...)
    if (key == "gText_DexHoennTitle" or key == "gText_DexHoennDescription") and self:book().row then
      return (text:gsub("HOENN", self:book().name))
    end
    return text
  end
end

function RegionDex:install()
  local engine = self.engine
  self.hostNumber = engine.Dex.regionalNumber
  wrapScreen(self, engine.Pokedex)
  wrapLooks(self, engine.Pokedex, engine.DexGfx, engine.Kit)
  wrapCounts(self, engine.Dex, engine.MainMenu)
  wrapTexts(self, engine.RomText)
end

return RegionDex
