-- A region's scripts as Emerald runs them: the same steps, with every name
-- and number moved (src/RegionKeys.lua, src/RegionNumbers.lua).  Variables
-- stay as they are: they are moved when read and written
-- (src/RegionStory.lua), because a step may take either one or a number.
local RegionKeys = require((...):gsub("[^.]+$", "") .. "RegionKeys")

local RegionScripts = {}

-- What each operand of a step is.
local WARP = { [1] = "group" }
local TRAINER = { [1] = "trainer", trainer = "trainer" }
local FLAG = { [1] = "flag", flag = "flag" }
local SONG = { [1] = "song" }
local LIST = { [3] = "list" }
local OPERANDS = {
  setflag = FLAG, clearflag = FLAG, checkflag = FLAG, setworldmapflag = FLAG,
  trainerbattle = TRAINER, checktrainerflag = TRAINER, settrainerflag = TRAINER, cleartrainerflag = TRAINER,
  warp = WARP, warpsilent = WARP, warpdoor = WARP, warpteleport = WARP, warpspinenter = WARP, warphole = WARP,
  setwarp = WARP, setdynamicwarp = WARP, setescapewarp = WARP, setdivewarp = WARP, setholewarp = WARP,
  hideobjectat = { [2] = "group" }, showobjectat = { [2] = "group" },
  setrespawn = { [1] = "heal" },
  setmaplayoutindex = { [1] = "layout" },
  multichoice = LIST, multichoicedefault = LIST, multichoicegrid = LIST,
  special = { [1] = "special", id = "special" }, specialvar = { [2] = "special" },
  playbgm = SONG, savebgm = SONG, fadenewbgm = SONG, playfanfare = SONG, playse = SONG,
  setobjectmovementtype = { [2] = "movement" },
  dofieldeffect = { [1] = "effect" }, waitfieldeffect = { [1] = "effect" },
}

-- Which operand holds the number of a script the engine shares.
local STD = { callstd = 1, gotostd = 1, callstd_if = 2, gotostd_if = 2 }

-- What a step becomes when Emerald's is another one.
local REWRITE = {
  -- Emerald numbers its standard words otherwise: the region's own text.
  bufferstdstring = function(region, row)
    if row[2] >= 0x4000 then return row end
    return { op = "bufferstring", [1] = row[1], [2] = RegionKeys.tag(region, "stdstring:" .. row[2]) }
  end,
  -- Showing the place on the town map comes with the region's map.
  setworldmapflag = function(_, row)
    row.op = "setflag"
    return row
  end,
}

-- After it, the pocket's number is put in the region's own order.
RegionScripts.POCKET_SPECIAL = 9000

function RegionScripts.row(region, numbers, row)
  local out = {}
  local kinds = OPERANDS[row.op] or {}
  for field, value in pairs(row) do
    if field ~= "op" and type(value) == "string" then
      out[field] = RegionKeys.tag(region, value)
    elseif kinds[field] then
      out[field] = numbers[kinds[field]](numbers, value) or value
    else
      out[field] = value
    end
  end
  local at = STD[row.op]
  if at then
    out.std = RegionKeys.std(region, row[at])
    out[at] = out.std
  end
  local rewrite = REWRITE[row.op]
  return rewrite and rewrite(region, out) or out
end

function RegionScripts.list(region, numbers, rows)
  local out = {}
  for _, row in ipairs(rows) do
    out[#out + 1] = RegionScripts.row(region, numbers, row)
    if row.op == "checkitemtype" then
      out[#out + 1] = { op = "special", [1] = numbers:special(RegionScripts.POCKET_SPECIAL) }
    end
  end
  return out
end

-- The words a map's events use for what their numbers are.
local EVENT_FIELDS = { flag = "flag", var = "var", mapGroup = "group" }

-- People, signs, places and a map's own scripts, however deep.
function RegionScripts.events(region, numbers, value, field)
  if type(value) == "table" then
    local out = {}
    for key, child in pairs(value) do out[key] = RegionScripts.events(region, numbers, child, key) end
    return out
  end
  if RegionKeys.isPlace(value) then return RegionKeys.tag(region, value) end
  local kind = EVENT_FIELDS[field]
  if kind then return numbers[kind](numbers, value) end
  return value
end

return RegionScripts
