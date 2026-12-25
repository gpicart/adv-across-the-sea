-- The PokeNav's map with the pages of the regions: it opens where the
-- player is, tells the caves and towers of each square instead of the
-- pictures it has of Hoenn's towns, and its title names the region.
local folder = (...):gsub("[^.]+$", "")
local RegionMapPages = require(folder .. "RegionMapPages")
local RegionMapScreen = require(folder .. "RegionMapScreen")

local RegionMapNav = {}
RegionMapNav.__index = RegionMapNav

local FOLDER = "data/generated/gba/rse/pokenav/"
-- Where "HOENN MAP" is written: the map's title and the main menu's row.
local TITLES = {
  [FOLDER .. "lh_hoenn_map.png"] = { x = 3, y = 5, width = 53, height = 13 },
  [FOLDER .. "options.png"] = { x = 16, y = 2, width = 99, height = 12 },
}
-- What asks the map's squares, and so has to know the page.
local ON_PAGE = {
  "moveTo", "positionWithinMapSec", "setZoomData", "updateInfoWindow", "drawMap", "drawInfo",
}

function RegionMapNav.new(engine, screen)
  return setmetatable({ engine = engine, screen = screen, own = {}, titles = {} }, RegionMapNav)
end

-- The region the map shows, or the one the player is in; nil is Emerald's.
function RegionMapNav:region()
  if self.page then return self.page.region end
  local row = self.screen.travel:here()
  return row and row.region
end

-- One of the PokeNav's pictures with another region's name on it.
local function retitle(engine, path, at, name)
  local data = love.image.newImageData(path)
  local r, g, b = data:getPixel(at.x + at.width - 1, at.y)
  local canvas = love.graphics.newCanvas(data:getDimensions())
  love.graphics.push("all")
  love.graphics.reset()
  love.graphics.setCanvas(canvas)
  love.graphics.draw(love.graphics.newImage(data))
  love.graphics.setColor(r, g, b, 1)
  love.graphics.rectangle("fill", at.x, at.y, at.width, at.height)
  love.graphics.setColor(1, 1, 1, 1)
  local colors = { fg = { 1, 1, 1, 1 }, shadow = { 0.39, 0.39, 0.39, 1 }, bg = { 0, 0, 0, 0 } }
  engine.Font.draw(name .. " MAP", at.x, at.y, { colors = colors, font = "narrow" })
  love.graphics.pop()
  local image = love.graphics.newImage(canvas:newImageData())
  image:setFilter("nearest", "nearest")
  return image
end

function RegionMapNav:title(path, own)
  local at = TITLES[path]
  local region = at and self:region()
  if not region then return own(path) end
  local name = region.name:upper()
  local key = name .. path
  self.titles[key] = self.titles[key] or retitle(self.engine, path, at, name)
  return self.titles[key]
end

function RegionMapNav:turn(nav, by)
  local state = nav.rm
  if not self.screen:turn(state, by) then return false end
  self.page = state.page
  nav.cursorSx, nav.cursorSy = 8 * state.cursorX + 4, 8 * state.cursorY + 4
  nav.iconVisible = state.showPlayerIcon
  nav:updateInfoWindow()
  return true
end

function RegionMapNav:input(nav, input)
  local by = RegionMapScreen.asked(input)
  local still = nav.inputFn == "full" and nav.moveCounter == 0
  if by and still and self:turn(nav, by) then return self.engine.MapScreen.INPUT.NONE end
  return self.screen:within(nav.rm.page, self.own.processInput, nav, input)
end

-- A town of a region is told as any other square.
function RegionMapNav:info(nav)
  self.own.updateInfoWindow(nav)
  local TYPE = self.engine.MapScreen.TYPE
  local kind = nav.info.type
  if self.screen:open() and (kind == TYPE.CITY_CANFLY or kind == TYPE.CITY_CANTFLY) then nav.info.type = TYPE.ROUTE end
end

function RegionMapNav:open(shell)
  local page = self.screen:home()
  self.page = page
  return self.screen:within(page, self.own.new, shell)
end

local function wrapManifest(self)
  local gfx = self.engine.NavGfx
  local own = gfx.manifest
  function gfx.manifest()
    local page = self.screen:open()
    if not page then return own() end
    local function seen(sec) return self.screen:seen(page, sec) end
    return setmetatable({}, { __index = function(_, key)
      if key == "landmarks" then return RegionMapPages.landmarks(page, seen) end
      return own()[key]
    end })
  end
end

function RegionMapNav:install()
  local nav, own, screen = self.engine.NavMap, self.own, self.screen
  for _, name in ipairs({ "new", "processInput", "updateInfoWindow", "free" }) do own[name] = nav[name] end
  function nav.updateInfoWindow(this) return self:info(this) end
  for _, name in ipairs(ON_PAGE) do
    local work = nav[name]
    nav[name] = function(this, ...) return screen:within(this.rm.page, work, this, ...) end
  end
  function nav.new(shell) return self:open(shell) end
  function nav.processInput(this, input) return self:input(this, input) end
  function nav.free(this)
    self.page = nil
    return own.free(this)
  end
  local kit = self.engine.Kit
  local image = kit.image
  function kit.image(path) return self:title(path, image) end
  wrapManifest(self)
end

return RegionMapNav
