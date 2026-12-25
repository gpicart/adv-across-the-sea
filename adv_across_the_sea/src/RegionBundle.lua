-- What a region's scripts are made of, added to Emerald's: the scripts,
-- texts and movements, what its shops sell and the lists it offers.
local folder = (...):gsub("[^.]+$", "")
local RegionKeys = require(folder .. "RegionKeys")
local RegionScripts = require(folder .. "RegionScripts")

local RegionBundle = {}

function RegionBundle.addScripts(region, numbers, scripts, bundle)
  for key, rows in pairs(scripts) do
    rawset(bundle.scripts, RegionKeys.script(region, key), RegionScripts.list(region, numbers, rows))
  end
end

-- `named`: also under its own name when Emerald has none, for what the
-- engine asks for by name.
function RegionBundle.addTexts(region, texts, into, named)
  for key, text in pairs(texts) do
    into[RegionKeys.tag(region, key)] = text
    if named and not RegionKeys.isPlace(key) and into[key] == nil then into[key] = text end
  end
end

function RegionBundle.addMarts(region, marts, into)
  for _, mart in pairs(marts) do
    local key = RegionKeys.tag(region, mart.key)
    into[key] = { key = key, items = mart.items }
  end
end

-- `prizes`: the engine draws a few lists, by their number, in columns.
function RegionBundle.addLists(numbers, lists, into, prizes)
  for id, list in pairs(lists) do into[numbers:list(id)] = list end
  for _, name in ipairs({ "COLUMNS", "NAME_SMALL" }) do
    local moved = {}
    for id, value in pairs(prizes[name]) do moved[numbers:list(id)] = value end
    for id, value in pairs(moved) do prizes[name][id] = value end
  end
end

local function addMissing(from, into)
  for key, value in pairs(from) do
    if into[key] == nil then into[key] = value end
  end
end

-- `pack` is the import's objects/pack.lua: it holds the scripts of the
-- furniture and the shared little ones.
function RegionBundle.install(region, numbers, import, pack, bundle, engine)
  RegionBundle.addScripts(region, numbers, import:table("scripts/scripts.lua"), bundle)
  RegionBundle.addScripts(region, numbers, pack.scripts, bundle)
  RegionBundle.addTexts(region, import:table("scripts/text.lua"), bundle.text, true)
  RegionBundle.addTexts(region, pack.text, bundle.text, true)
  RegionBundle.addTexts(region, import:table("scripts/movements.lua"), bundle.movements)
  RegionBundle.addTexts(region, pack.movements, bundle.movements)
  addMissing(import:table("scripts/text_tables.lua"), bundle.textTables)
  engine.Marts.ensure()
  RegionBundle.addMarts(region, import:table("scripts/marts.lua").marts, engine.Marts._byKey)
  RegionBundle.addLists(numbers, import:table("scripts/multichoice.lua"), engine.Multichoice.LISTS, engine.PrizeCorner)
end

return RegionBundle
