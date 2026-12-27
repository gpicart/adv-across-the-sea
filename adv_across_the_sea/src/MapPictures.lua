-- The map as other mods ask for it (`exports.regionMaps()`): a row for each
-- page there is, whether or not the player has been there.
--
--   region, name   "kanto", "SEVII 1-3"; Emerald's are "hoenn" and "HOENN"
--   image()        the page as src/PadMap.lua draws it, 224 by 120 pixels,
--                  without the player: 28 by 15 squares of 8 pixels
--   squares()      by a place's name, the squares it takes, each { x, y,
--                  inside }, from 0; `inside` for a cave or a tower that is in
--                  a square of another place.  Those that are not told yet
--                  are left out.  nil for Emerald's page, whose places the
--                  engine knows
local folder = (...):gsub("[^.]+$", "")
local RegionMapPages = require(folder .. "RegionMapPages")

local MapPictures = {}
MapPictures.__index = MapPictures

-- The first square as src/RegionMapPages.lua counts them.
local LEFT, TOP = 1, 2
local COLUMNS, ROWS = 28, 15

-- `look`: src/PadMap.lua; `screen`: src/RegionMapScreen.lua.
function MapPictures.new(engine, look, screen, hostId)
  return setmetatable({ engine = engine, look = look, screen = screen, hostId = hostId }, MapPictures)
end

local function add(out, name, x, y, inside)
  if name == "" or inside and out[name] and not out[name][1].inside then return end
  out[name] = out[name] or {}
  table.insert(out[name], { x = x, y = y, inside = inside })
end

function MapPictures:squares(page)
  local out, nameOf = {}, self.engine.MapScreen.mapName
  local function told(sec) return not self.screen:isSecret(page, sec) end
  for _, cell in ipairs(page.cells) do
    if told(cell.sec) then add(out, nameOf(cell.sec), cell.x - LEFT, cell.y - TOP) end
  end
  for y = 0, ROWS - 1 do
    for x = 0, COLUMNS - 1 do
      local sec = RegionMapPages.inside(page, x + LEFT, y + TOP)
      if sec and told(sec) then add(out, nameOf(sec), x, y, true) end
    end
  end
  return out
end

function MapPictures:row(page)
  return {
    region = page.region and page.region.id or self.hostId, name = page.name,
    image = function() return self.look:picture(page) end,
    squares = function() return page.region and self:squares(page) or nil end,
  }
end

function MapPictures:list()
  self.screen:load()
  local out = { self:row(self.screen.host) }
  for _, row in ipairs(self.screen.rows) do
    for _, page in ipairs(row.map.pages) do out[#out + 1] = self:row(page) end
  end
  return out
end

return MapPictures
