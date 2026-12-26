-- Where a Pokemon lives, in the Pokedex: Emerald's AREA page with a map for
-- each region the player has been to.  It opens on the player's own when the
-- Pokemon is there, or on the first one that has it; L and R turn the page.
local folder = (...):gsub("[^.]+$", "")
local RegionMapPages = require(folder .. "RegionMapPages")
local RegionDexTabs = require(folder .. "RegionDexTabs")

local RegionDexArea = {}
RegionDexArea.__index = RegionDexArea

local TURNS = { l = -1, r = 1 }
local LOADS = 1 -- the state in which Emerald looks for the Pokemon and draws
local LISTENS = 1 -- the state in which the page takes buttons
local KINDS = { "land", "water", "fishing", "rocks", "rockSmash" }

-- `screen` is src/RegionMapScreen.lua, which has the pages; `added(species)`
-- lists the maps where another mod puts a Pokemon; `roamers` is
-- src/RegionRoamers.lua.
function RegionDexArea.new(engine, screen, rows, added, roamers)
  return setmetatable({ engine = engine, screen = screen, travel = screen.travel, rows = rows, added = added,
    roamers = roamers, own = {} }, RegionDexArea)
end

local function lives(wilds, species)
  for _, kind in ipairs(KINDS) do
    for _, slot in ipairs(wilds[kind] and wilds[kind].slots or {}) do
      if slot.species == species then return true end
    end
  end
  return false
end

-- The places of a page, each with the squares it takes: { x, y, width,
-- height } as Emerald counts a cave's.
function RegionDexArea.places(page, inside)
  local grounds, caves = {}, {}
  for _, cell in ipairs(page.cells) do
    grounds[cell.sec] = true
    local sec = inside(page, cell.x, cell.y)
    if sec and not caves[sec] then caves[sec] = { x = cell.x - 1, y = cell.y - 2, width = 1, height = 1 } end
  end
  return grounds, caves
end

-- The places of a region that have the Pokemon.  Its import lists the wild
-- ones by the name of the map; `sectionOf` gives the map's place, or nil;
-- `added` are more maps that have it.
function RegionDexArea.sections(encounters, species, sectionOf, added)
  local out = {}
  for _, map in ipairs(added or {}) do
    local sec = sectionOf(map)
    if sec then out[sec] = true end
  end
  for map, wilds in pairs(encounters) do
    local sec = type(wilds) == "table" and lives(wilds, species) and sectionOf(map)
    if sec then out[sec] = true end
  end
  return out
end

local function rowOf(self, page)
  for _, row in ipairs(self.rows) do
    if row.region == page.region then return row end
  end
end

-- What Emerald's own search answers, for a region's page.
function RegionDexArea:search(page, species)
  local row = rowOf(self, page)
  -- One that walks from route to route is where it is now.
  local walker = self.roamers:of(row.region.id) or {}
  local function sectionOf(map)
    return row.owns(map) and self.maps[map] and tonumber(self.maps[map].regionMapSectionId)
  end
  row.wilds = row.wilds or row.wildTables and row:wildTables() or row.import:table("encounters.lua")
  local sections = RegionDexArea.sections(row.wilds, species, sectionOf, self.added(species))
  if tonumber(walker.species) == species then
    local sec = walker.active ~= false and type(walker.map) == "string" and sectionOf(walker.map)
    sections = sec and { [sec] = true } or {}
  end
  local grounds, caves = RegionDexArea.places(page, RegionMapPages.inside)
  local out = { overworld = {}, special = {}, caves = caves }
  for sec in pairs(sections) do
    if grounds[sec] then out.overworld[#out.overworld + 1] = { sec = sec }
    elseif caves[sec] and not self.screen:isSecret(page, sec) then out.special[#out.special + 1] = sec end
  end
  return out
end

-- Emerald's own search looks for the one that walks in Hoenn, not for the one
-- of the region the player is in.
local function withHostWalker(self, context)
  local walker, group, num = self.roamers:of(self.roamers.host), nil, nil
  if walker and walker.map then group, num = self.engine.MapCatalog.groupNumFor(walker.map) end
  local own = walker and { species = walker.species, active = walker.active ~= false, group = group, num = num }
  return setmetatable({ roamer = own or false }, { __index = context })
end

-- The pages the player may look at, their own first.
function RegionDexArea:pages()
  local home, out = self.screen:home(), {}
  local here = self.travel:here()
  out[1] = home
  local function add(row, pages)
    if row ~= here and not self.travel:beenIn(row) then return end
    for _, page in ipairs(pages) do
      if page ~= home and (not page.opens or self.travel:named(row, page.opens)) then out[#out + 1] = page end
    end
  end
  if here then add(here, here.map.pages) end
  add(nil, { self.screen.host })
  for _, row in ipairs(self.rows) do
    if row ~= here then add(row, row.map.pages) end
  end
  return out
end

-- Draws the page `at` as Emerald draws its own, and says if anything is there.
function RegionDexArea:load(state, at)
  local page = state.areaPages[at]
  self.page = page
  state.state = LOADS
  self.screen:within(page, self.own.loadArea, state)
  self.page = nil
  state.areaAt, state.area.page = at, page
  if page.region then
    state.area.map = RegionMapPages.image(page, function(sec) return self.screen:isSecret(page, sec) end)
  end
  if page ~= self.screen:home() then state.area.player = nil end
  return not state.area.unknown
end

-- The page has faded out: it opens where the Pokemon is.
function RegionDexArea:open(state)
  self.maps = self.engine.Field._game.data.maps
  state.areaPages = self:pages()
  for at in ipairs(state.areaPages) do
    if self:load(state, at) then return end
  end
  self:load(state, 1)
end

function RegionDexArea:turn(state, by)
  local count = #state.areaPages
  if count < 2 then return end
  self:load(state, (state.areaAt - 1 + by) % count + 1)
  state.fn, state.state, state.area.inputState = "areaInput", 0, LISTENS
  self.engine.Kit.playSe("SE_SELECT")
end

function RegionDexArea:wrapTasks(tasks)
  local own = self.own
  own.loadArea, own.areaInput = tasks.loadArea, tasks.areaInput
  function tasks.loadArea(state)
    if state.state == LOADS then return self:open(state) end
    return own.loadArea(state)
  end
  function tasks.areaInput(state, input)
    for key, by in pairs(TURNS) do
      if input.new and input.new[key] and state.area.inputState == LISTENS then return self:turn(state, by) end
    end
    return own.areaInput(state, input)
  end
end

function RegionDexArea:wrapSearch(area)
  local find, markers = area.findMapsWithMon, area.markerPositions
  function area.findMapsWithMon(species, context)
    if not (self.page and self.page.region) then return find(species, withHostWalker(self, context)) end
    self.found = self:search(self.page, species)
    return self.found
  end
  function area.markerPositions(special, entry)
    if not (self.page and self.page.region) then return markers(special, entry) end
    return markers(special, function(sec) return self.found.caves[sec] end)
  end
end

-- The strip is drawn over the map, before the screen fades.
function RegionDexArea:wrapDrawing(screen, kit)
  local draw, fade, drawing = screen.draw, kit.drawFade, nil
  function screen.draw(state)
    drawing = state and state.shown and state.page == screen.PAGE.AREA and state.area and state
    draw(state)
    drawing = nil
  end
  function kit.drawFade(...)
    local state = drawing
    drawing = nil
    if state then RegionDexTabs.drawArea(self.engine.Font, state.area.page.name, #state.areaPages > 1) end
    return fade(...)
  end
end

function RegionDexArea:install()
  self:wrapDrawing(self.engine.Pokedex, self.engine.Kit)
  self:wrapTasks(self.engine.Pokedex.tasks)
  self:wrapSearch(self.engine.DexArea)
end

return RegionDexArea
