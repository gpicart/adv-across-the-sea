-- The region's places that are like no other: which pieces of the engine
-- they switch on, and the words and numbers those pieces need.
local RegionKeys = require((...):gsub("[^.]+$", "") .. "RegionKeys")

local RegionPlaces = {}

local function set(names)
  local out = {}
  for _, name in ipairs(names) do out[name] = true end
  return out
end

local function wrapPieces(pieces, wanted, here)
  local own = pieces.enabled
  function pieces.enabled(name, session)
    if wanted[name] and here() then return true end
    return own(name, session)
  end
end

-- Both games have these texts; in the region they say what its own says.
local function wrapTexts(region, texts, wanted, here)
  local function find(_, key)
    if wanted[key] and here() then return texts.ir(RegionKeys.tag(region, key)) end
  end
  setmetatable(texts.overrides, { __index = find })
end

-- The stone of Birth Island.
local function moveStone(region, numbers, deoxys)
  for _, name in ipairs({ "VAR_DEOXYS_INTERACTION_NUM", "VAR_DEOXYS_INTERACTION_STEP_COUNTER" }) do
    deoxys[name] = numbers:var(deoxys[name])
  end
  deoxys.FLAG_SYS_DEOXYS_AWAKENED = numbers:flag(deoxys.FLAG_SYS_DEOXYS_AWAKENED)
  deoxys.OBJ_EVENT_GFX_METEORITE = deoxys.OBJ_EVENT_GFX_METEORITE + region.sprites
end

function RegionPlaces.install(region, numbers, engine, here)
  wrapPieces(engine.FieldModules, set(region.fieldModules), here)
  wrapTexts(region, engine.RomText, set(region.ownTexts), here)
  moveStone(region, numbers, engine.Deoxys)
end

return RegionPlaces
