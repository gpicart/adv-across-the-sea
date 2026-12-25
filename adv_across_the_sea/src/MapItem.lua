-- The mapmaker's finished map as a KEY ITEM: its place among the items, its
-- picture in the bag, and what USE does.
local Pixels = require((...):gsub("[^.]+$", "") .. "Pixels")

local MapItem = {}

-- A save keeps the number, so it never changes.  Advance Moves has the ones
-- from 700 and Advance Dex those from 900.
MapItem.NUMBER = 950
local ID = "MAPMAKERS_MAP"
local RECORD = { name = "SEA MAP", index = MapItem.NUMBER, price = 0, pocket = "KEY_ITEMS",
  description = "A map of KANTO and\nHOENN that marks\nlegendary POKéMON." }

local SIZE = 24
local COLORS = {
  o = { 74, 52, 40 }, p = { 240, 224, 184 }, l = { 248, 240, 216 }, d = { 208, 180, 128 }, s = { 152, 200, 200 },
  g = { 136, 168, 104 }, r = { 200, 72, 48 },
}
local PICTURE = {
  "........................", "........................", "........................", "...oooooo......oooooo...",
  "..ollllllooooooppppppo..", "..olssssllpppppdsggsdo..", "..olsggssppsssspsggsdo..", "..olgggsspsssssdssgsdo..",
  "..olggggspsssrspsssrdo..", "..olsggsspssrssdssrsdo..", "..olssgsspsrssspssssdo..", "..olsssrsprssssdsssgdo..",
  "..olssssrpssssspssggdo..", "..olgsssspssgssdssgsdo..", "..olggssspsgggspssssdo..", "..olssssspssgssdssssdo..",
  "..olpppppdsssssdpppddo..", "..oddddddoodddooddddoo..", "...oooooo..ooo..oooo....", "........................",
  "........................", "........................", "........................", "........................",
}

-- Returns why not when the game refuses it.
function MapItem.register(content)
  local ok, reason = content.items:register(ID, RECORD)
  return not ok and tostring(reason) or nil
end

local function newImage()
  local data = love.image.newImageData(SIZE, SIZE)
  Pixels.new(SIZE, SIZE, function(x, y, rgb)
    data:setPixel(x, y, rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
  end):stamp(PICTURE, COLORS, 0, 0)
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

local function wrapPicture(chrome, toNumber)
  local draw, image = chrome.drawItemIcon, nil
  function chrome.drawItemIcon(id, x, y, rotation, ...)
    if toNumber(id) ~= MapItem.NUMBER then return draw(id, x, y, rotation, ...) end
    image = image or newImage()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, x, y, rotation or 0, 1, 1, ...)
  end
end

-- `open()` shows it, over the bag or the field.
function MapItem.install(engine, open)
  local use, toNumber = engine.ItemUse.useField, engine.ItemsData.toNumericId
  wrapPicture(engine.BagChrome, function(id) return toNumber(id) or tonumber(id) end)
  function engine.ItemUse.useField(session, bag, id, ...)
    if toNumber(id) ~= MapItem.NUMBER then return use(session, bag, id, ...) end
    open()
    return true, "map" -- what the bag knows as a map that was opened over it
  end
end

return MapItem
