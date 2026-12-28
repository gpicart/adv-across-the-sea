-- What shines at night on the maps of a region read from no game, for the mod
-- that lights the windows (adv_day): it knows the blocks of the player's
-- games, and not the numbers and pictures of ours.
--
-- A picture says where it shines while it is drawn (Pixels:light), by kind:
--
--   light       the glass of a window
--   small       of a small one, among others
--   smallDark   what is dark on it by day, as the hollow of a stone lamp
--   wall        a front that is all glass
--   lamps       a street lamp
local folder = (...):gsub("[^.]+$", "")
local HostTiles = require(folder .. "HostTiles")
local TreeTips = require(folder .. "TreeTips")

local NightLights = {}

local CELL, INSIDE = 16, 8 -- pixels, and constants/map_types.h

-- What of a light falls on a cell of a picture: "x,y,w,h", or nil.
local function cut(light, left, top)
  local x, y = math.max(light.x, left), math.max(light.y, top)
  local right, bottom = math.min(light.x + light.w, left + CELL), math.min(light.y + light.h, top + CELL)
  if right <= x or bottom <= y then return nil end
  return ("%d,%d,%d,%d"):format(x - left, y - top, right - x, bottom - y)
end

-- Whether another building stands before a light: one drawn later has a
-- colour in the middle of its box.
local function isHidden(cell, after, box, pictures)
  local x, y, w, h = box:match("(%d+),(%d+),(%d+),(%d+)")
  x, y = x + math.floor(w / 2), y + math.floor(h / 2)
  for at = after + 1, #cell.things do
    local thing = cell.things[at]
    local picture = pictures(thing.name)
    local column = (cell.x - thing.x) * CELL + x
    local line = picture.height - (thing.y + 1 - cell.y) * CELL + y
    if column < picture.width and line >= 0 and picture.pixels and picture.pixels[line * picture.width + column] then
      return true
    end
  end
  return false
end

-- The boxes on a cell, by kind; nothing when a picture has no light there.
local function boxesOf(cell, pictures)
  local out = {}
  for at, thing in ipairs(cell.things) do
    local picture = pictures(thing.name)
    local left, top = (cell.x - thing.x) * CELL, picture.height - (thing.y + 1 - cell.y) * CELL
    for _, light in ipairs(picture.lights or {}) do
      local box = cut(light, left, top)
      if box and not isHidden(cell, at, box, pictures) then
        out[light.kind] = out[light.kind] and out[light.kind] .. " " .. box or box
      end
    end
  end
  return next(out) and out
end

-- The blocks of the player's game that a block is made of; `side`: that of a
-- building which stands on a ground of ours.
local function likeOf(block)
  local under, over = TreeTips.split(block.ground)
  local out = {}
  for _, number in ipairs({ under, block.side or over,
  block.side and over }) do out[#out + 1] = { HostTiles.nameOf(number) } end
  return out
end

-- By number of a map's blocks: { like = { { <pair of tilesets>, <block> } },
-- boxes = { <kind> = "x,y,w,h x,y,w,h" } }.  `boxes` is nil where no picture
-- of ours shines.  `pictures(name)` as src/MapBlocks.lua has it.
function NightLights.of(blocks, pictures)
  local out = {}
  for number, block in ipairs(blocks.list) do
    out[number] = { like = likeOf(block), boxes = block.cell and boxesOf(block.cell, pictures) or nil }
  end
  return out
end

-- `import`: src/OwnImport.lua.  Answers for a map's pair of tilesets; nil for
-- those of the games, and for an inside.
function NightLights.new(region, import)
  local outside = {}
  for _, place in ipairs(region.places) do
    if import.blocks[place.id] and place.mapType ~= INSIDE and not place.room then
      outside[region.tag .. place.id] = place.id
    end
  end
  return function(pair)
    local id = outside[pair]
    return id and NightLights.of(import.blocks[id], function(name) return import:picture(name) end) or nil
  end
end

return NightLights
