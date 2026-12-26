-- Emerald's map screen (the one on the wall, Fly's and the PokeNav's) with
-- the pages of the regions (src/RegionMapPages.lua).  The engine asks its own
-- functions for the drawing and the squares: while a page of a region is
-- open they answer with the region's.  L and R, or SELECT, turn the page.
local folder = (...):gsub("[^.]+$", "")
local RegionMapPages = require(folder .. "RegionMapPages")
local RegionMapPlayer = require(folder .. "RegionMapPlayer")

local RegionMapScreen = {}
RegionMapScreen.__index = RegionMapScreen

local FLY_ICON = { seen = 1, unseen = 4 }
local TURNS = { l = -1, r = 1, select = 1 }
-- When the screen listens: the state of each mode.
local LISTENS = { wall = 4, fly = 12 }
local OFF_SCREEN = -9
-- What a page turned to takes from a screen opened on it.
local TURNED = {
  "flyIcons", "cursorX", "cursorY", "cursorSx", "cursorSy", "mapSecId", "mapSecType", "mapSecName",
  "posWithinMapSec", "flyText", "nameShown", "showPlayerIcon", "playerIconX", "playerIconY", "playerIsInCave",
  "blinkPlayerIcon", "moveCounter", "dx", "dy", "inputFn",
}
local BOX = { left = 18, top = 1, width = 11, height = 2 }

function RegionMapScreen.new(engine, travel, rows, hostName)
  return setmetatable({ engine = engine, travel = travel, rows = rows, host = { name = hostName }, own = {} },
    RegionMapScreen)
end

-- Runs a piece of the engine with `page` open.
function RegionMapScreen:within(page, work, ...)
  local before = self.page
  self.page = page
  local result = { pcall(work, ...) }
  self.page = before
  if not result[1] then error(result[2], 0) end
  return unpack(result, 2, table.maxn(result))
end

-- The region's page that is open, or nil.
function RegionMapScreen:open()
  return self.page and self.page.region and self.page or nil
end

-- The pages are read the first time a map is opened.
function RegionMapScreen:load()
  for _, row in ipairs(self.rows) do
    row.map = row.map or row.newMap and row:newMap(self.own.manifest())
      or RegionMapPages.new(row.region, row.import, self.own.manifest())
  end
end

-- The page the player is on, and their square on it.
function RegionMapScreen:player(row)
  local index, x, y, inCave
  if row.find then index, x, y, inCave = row:find()
  else index, x, y, inCave = RegionMapPlayer.find(self.engine, row, row.map) end
  return { page = row.map.pages[index], x = x and x + RegionMapPages.X, y = y and y + RegionMapPages.Y,
    inCave = inCave }
end

function RegionMapScreen:home()
  self:load()
  local row = self.travel:here()
  return row and self:player(row).page or self.host
end

function RegionMapScreen:pages(mode)
  return self.travel:pages(self.host, self:home(), mode)
end

local function rowOf(self, page)
  for _, row in ipairs(self.rows) do
    if row.region == page.region then return row end
  end
end

function RegionMapScreen:seen(page, sec)
  return self.travel:seen(rowOf(self, page), sec)
end

function RegionMapScreen:isSecret(page, sec)
  for _, secret in ipairs(page.region.map.secrets) do
    if secret.sec == sec then return not self:seen(page, sec) end
  end
  return false
end

-- The first town of the page the player knows, or its first one.
local function firstTown(self, screen)
  local TYPE, first = screen.TYPE, nil
  for y = screen.CURSOR_Y_MIN, screen.CURSOR_Y_MAX - 1 do
    for x = screen.CURSOR_X_MIN, screen.CURSOR_X_MAX do
      local kind = screen.mapSecType({ session = self.engine.Runtime.getSession() }, screen.mapSecAt(x, y))
      if kind == TYPE.CITY_CANFLY then return x, y end
      if kind == TYPE.CITY_CANTFLY and not first then first = { x, y } end
    end
  end
  return unpack(first or { screen.CURSOR_X_MIN, screen.CURSOR_Y_MIN })
end

-- Where the cursor starts.
function RegionMapScreen:place(state)
  local page, screen, row = self.page, self.engine.MapScreen, self.travel:here()
  if not row and (not page or page == self.host) then return self.own.initFromPlayer(state) end
  if not page then -- the Pokedex's, always Hoenn's: the player is not there
    state.mapSecId, state.cursorX, state.cursorY = screen.mapsec("NONE"), OFF_SCREEN, OFF_SCREEN
    return
  end
  local at = row and self:player(row)
  if at and at.page == page and at.x then
    state.cursorX, state.cursorY, state.playerIsInCave = at.x, at.y, at.inCave
  else
    state.cursorX, state.cursorY = firstTown(self, screen)
    state.elsewhere = true
  end
  state.mapSecId = screen.mapSecAt(state.cursorX, state.cursorY)
end

local function flyIcons(self, page)
  local out = {}
  for _, cell in ipairs(page.cells) do
    if page.map.landings[cell.sec] then
      local seen = self:seen(page, cell.sec)
      out[#out + 1] = {
        sec = cell.sec, x = cell.x * 8 + 4, y = cell.y * 8 + 4, frame = seen and FLY_ICON.seen or FLY_ICON.unseen,
        flicker = seen, timer = 0, visible = true,
      }
    end
  end
  return out
end

-- What the engine does not know of a screen that was just opened.
function RegionMapScreen:dress(state, page)
  state.page = page
  if page.region and state.mode == "fly" then state.flyIcons = flyIcons(self, page) end
  if state.elsewhere then state.showPlayerIcon = false end
  state.turns = state.turns or self:pages(state.mode)
  return state
end

function RegionMapScreen:turn(state, by)
  local pages, at = state.turns, 1
  if #pages < 2 then return false end
  for index, page in ipairs(pages) do
    if page == state.page then at = index end
  end
  local page = pages[(at - 1 + by) % #pages + 1]
  self.engine.Kit.playSe("SE_SELECT")
  local fresh = self:within(page, self.own.newState, {
    session = state.session, mode = state.mode, mapDef = state.mapDef, frameType = state.frameType,
  })
  self:dress(fresh, page)
  for _, field in ipairs(TURNED) do state[field] = fresh[field] end
  state.page = page
  return true
end

-- Which way the buttons turn the page; nil when they do not.
function RegionMapScreen.asked(input)
  for key, by in pairs(TURNS) do
    if input.new and input.new[key] then return by end
  end
end

function RegionMapScreen:frame(state, input)
  local by = RegionMapScreen.asked(input)
  if by and state.state == LISTENS[state.mode] and state.inputFn == "full" and self:turn(state, by) then
    input = { new = {}, held = {} }
  end
  return self:within(state.page, self.own.frame, state, input)
end

-- The page's name between the buttons that turn it.
function RegionMapScreen:drawTurns(state)
  if #state.turns < 2 then return end
  local kit, font = self.engine.Kit, self.engine.Font
  local colors = kit.messageColors()
  local x, y, width = BOX.left * 8, BOX.top * 8 + 1, BOX.width * 8
  kit.userFrame(BOX.left, BOX.top, BOX.width, BOX.height, self.engine.Chrome._frameType or 0, colors.bg)
  font.draw("{L_BUTTON}", x, y + 1, { colors = colors })
  font.draw("{R_BUTTON}", x + width - font.measure("{R_BUTTON}"), y + 1, { colors = colors })
  font.draw(state.page.name, x + math.floor((width - font.measure(state.page.name)) / 2), y, { colors = colors })
end

function RegionMapScreen:draw(state)
  if not state then return end
  if self.look and self.look.isOn() then
    return self:within(state.page, self.look.draw, self.look, state, state.page)
  end
  self.beforeFade = function() self:drawTurns(state) end
  self:within(state.page, self.own.draw, state)
  self.beforeFade = nil
end

-- What kind of square: Emerald's kinds.
function RegionMapScreen:kind(state, sec)
  local page, TYPE = self:open(), self.engine.MapScreen.TYPE
  if not page then return self.own.mapSecType(state, sec) end
  if sec == page.manifest.mapsecs.NONE then return TYPE.NONE end
  if not page.map.landings[sec] then return TYPE.ROUTE end
  return self:seen(page, sec) and TYPE.CITY_CANFLY or TYPE.CITY_CANTFLY
end

function RegionMapScreen:square(x, y)
  local sec, page = self.own.mapSecAt(x, y), self:open()
  if page and self:isSecret(page, sec) then return page.manifest.mapsecs.NONE end
  return sec
end

-- The name of the cave or the tower at the cursor, if the player has seen it.
function RegionMapScreen:insideOf(state)
  local page = self:open()
  local sec = page and RegionMapPages.inside(page, state.cursorX, state.cursorY)
  return sec and self:seen(page, sec) and self.engine.MapScreen.mapName(sec) or nil
end

-- `look`: src/PadMap.lua, which draws the screen while it is on.
function RegionMapScreen:wear(look) self.look = look end

-- Fly tells the place, and under it the cave or the tower that is there.
function RegionMapScreen:flyText(state)
  self.own.updateFlyText(state)
  local inside = self:insideOf(state)
  if inside then state.flyText = { tall = true, name = state.mapSecName, sub = inside } end
end

function RegionMapScreen:landing(session, sec, pos)
  local page = self:open()
  if not page then return self.own.flyWarpDestination(session, sec, pos) end
  local place = page.map.landings[sec]
  return place and { mapsec = sec, map = place.map, x = place.x, y = place.y }
end

function RegionMapScreen:show(options)
  local page = self:home()
  return self:dress(self:within(page, self.own.show, options), page)
end

function RegionMapScreen:newState(options)
  local page = self.page or self:home()
  return self:dress(self:within(page, self.own.newState, options), page)
end

-- The drawings and words the engine asks by name.
local function wrapNames(self)
  local kit, text = self.engine.Kit, self.engine.RomText
  local image, fade, plain = kit.image, kit.drawFade, text.plain
  function kit.image(path)
    local page = self:open()
    if page and path == page.picture then
      return RegionMapPages.image(page, function(sec) return self:isSecret(page, sec) end)
    end
    return image(path)
  end
  function kit.drawFade(...)
    local before = self.beforeFade
    self.beforeFade = nil
    if before then before() end
    return fade(...)
  end
  function text.plain(key, ...)
    if self.page and key == "gText_Hoenn" then return self.page.name end
    local row = key == "gText_CheckMapOfHoenn" and self.travel:here()
    if row then return (plain(key, ...):gsub("HOENN", row.region.name:upper())) end
    local page = self:open()
    local sec = page and tostring(key):match("^" .. page.region.id .. "%.place:(%d+)$")
    if sec then return self.engine.MapScreen.mapName(tonumber(sec)) end
    return plain(key, ...)
  end
end

function RegionMapScreen:install()
  local screen, own = self.engine.MapScreen, self.own
  for _, name in ipairs({ "manifest", "initFromPlayer", "newState", "frame", "draw", "mapSecType", "mapSecAt",
    "updateFlyText", "flyWarpDestination", "show" }) do own[name] = screen[name] end
  function screen.manifest() return self:open() and self.page.manifest or own.manifest() end
  for name, method in pairs({ initFromPlayer = "place", newState = "newState", frame = "frame", draw = "draw",
    mapSecType = "kind", mapSecAt = "square", updateFlyText = "flyText", flyWarpDestination = "landing",
    show = "show" }) do
    screen[name] = function(...) return self[method](self, ...) end
  end
  wrapNames(self)
end

return RegionMapScreen
