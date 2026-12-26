-- The mapmaker's finished map as a KEY ITEM: its place among the items, its
-- picture in the bag, and what USE does.
local ItemPicture = require((...):gsub("[^.]+$", "") .. "ItemPicture")

local MapItem = {}

-- A save keeps the number, so it never changes.  Advance Moves has the ones
-- from 700, Advance Dex those from 900 and Johto those from 951
-- (src/JohtoItems.lua).
MapItem.NUMBER = 950
local ID = "MAPMAKERS_MAP"
local RECORD = { name = "SEA MAP", index = MapItem.NUMBER, price = 0, pocket = "KEY_ITEMS",
  description = "A map of KANTO and\nHOENN that marks\nlegendary POKéMON." }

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

-- `open()` shows it, over the bag or the field.
function MapItem.install(engine, open)
  local use, toNumber = engine.ItemUse.useField, engine.ItemsData.toNumericId
  ItemPicture.wrap(engine, MapItem.NUMBER, PICTURE, COLORS)
  function engine.ItemUse.useField(session, bag, id, ...)
    if toNumber(id) ~= MapItem.NUMBER then return use(session, bag, id, ...) end
    open()
    return true, "map" -- what the bag knows as a map that was opened over it
  end
end

return MapItem
