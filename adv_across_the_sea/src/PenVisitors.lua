-- Who comes to the pen of a house's yard (docs/dev/house-plan.md, "The pen"):
-- a wild POKéMON each morning, day and night, up to three, and the newest in
-- the place of the oldest.  Its record in the save:
--
--   day, part   when somebody came last
--   count       how many have come
--   honey       for how many more there is HONEY on the tree
--   rare        which rare group alone it brings (src/PenHoney.lua), if one
--   visitors    { species, level, ivs, shiny, spot, order } of each one
local folder = (...):gsub("[^.]+$", "")
local OwnWilds = require(folder .. "OwnWilds")
local PenHoney = require(folder .. "PenHoney")

local PenVisitors = {}

PenVisitors.MOST, PenVisitors.HONEY = 3, 3
PenVisitors.STATS = { "hp", "atk", "def", "spe", "spa", "spd" }

local PARTS = { "morning", "day", "night" }
local TOP, HUNDRED, RAREST = 31, 100, 60 -- the best IV; and the most that HONEY can do
local MIDNIGHT_IS_OVER = 4 -- the hours before it are of the night before
-- With no BADGE and with each of the eight, and with the LEAGUE won.
local LEVEL, CHAMPION, SPREAD = { [0] = 5, 8, 12, 16, 20, 24, 27, 30, 33 }, 42, 2

-- By how many of PEN 1 to 3 are bought: the rare ones in a hundred, their
-- perfect IVs, and one in how many has other colours.
PenVisitors.ODDS = { [0] = { rare = 10, perfect = 3, shiny = 512 }, { rare = 15, perfect = 4, shiny = 128 },
  { rare = 20, perfect = 5, shiny = 32 }, { rare = 30, perfect = 6, shiny = 6 } }

-- The lists that gpicart chose.  `part`: when the common ones come; `badges`
-- or `league`: what the rare ones wait for.
PenVisitors.LISTS = { kanto = {
  { name = "MORNING", part = "morning",
    species = { "BELLSPROUT", "SANDSHREW", "PIKACHU", "PONYTA", "DODUO", "EXEGGCUTE" } },
  { name = "DAY", part = "day", species = { "VULPIX", "SLOWPOKE", "GROWLITHE", "PSYDUCK", "FARFETCHD", "MANKEY" } },
  { name = "NIGHT", part = "night", species = { "ODDISH", "MEOWTH", "GASTLY", "VENONAT", "CUBONE", "DROWZEE" } },
  { name = "BABIES", badges = 0, species = { "PICHU", "CLEFFA", "IGGLYBUFF", "ELEKID", "MAGBY" } },
  { name = "4 BADGES", badges = 4, species = { "EEVEE", "CHANSEY", "DITTO", "PORYGON", "LICKITUNG", "MR_MIME" } },
  { name = "8 BADGES", badges = 8, species = { "SCYTHER", "PINSIR", "KANGASKHAN", "TAUROS", "LAPRAS", "SNORLAX" } },
  { name = "LEAGUE", league = true,
    species = { "BULBASAUR", "CHARMANDER", "SQUIRTLE", "OMANYTE", "KABUTO", "AERODACTYL" } },
}, johto = {
  { name = "MORNING", part = "morning",
    species = { "SUNKERN", "LEDYBA", "HOPPIP", "MARILL", "SENTRET", "NATU" } },
  { name = "DAY", part = "day",
    species = { "AIPOM", "YANMA", "PINECO", "STANTLER", "SNUBBULL", "MAREEP" } },
  { name = "NIGHT", part = "night",
    species = { "HOOTHOOT", "SPINARAK", "MURKROW", "MISDREAVUS", "HOUNDOUR", "WOOPER" } },
  { name = "BABIES", badges = 0,
    species = { "TYROGUE", "AZURILL", "WYNAUT", "SMOOCHUM" } },
  { name = "4 BADGES", badges = 4,
    species = { "MILTANK", "HERACROSS", "TEDDIURSA", "PHANPY", "GIRAFARIG", "DUNSPARCE" } },
  { name = "8 BADGES", badges = 8,
    species = { "SKARMORY", "SNEASEL", "GLIGAR", "SHUCKLE", "LARVITAR", "DRATINI" } },
  { name = "LEAGUE", league = true,
    species = { "CHIKORITA", "CYNDAQUIL", "TOTODILE", "TREECKO", "TORCHIC", "MUDKIP" } },
}, hoenn = {
  { name = "MORNING", part = "morning",
    species = { "TAILLOW", "LOTAD", "SURSKIT", "ROSELIA", "SKITTY", "SWABLU" } },
  { name = "DAY", part = "day",
    species = { "ZIGZAGOON", "SEEDOT", "ELECTRIKE", "NUMEL", "CACNEA", "SPINDA" } },
  { name = "NIGHT", part = "night",
    species = { "POOCHYENA", "SHUPPET", "DUSKULL", "SABLEYE", "VOLBEAT", "ILLUMISE" } },
  { name = "LITTLE ONES", badges = 0, species = { "RALTS", "SLAKOTH", "WHISMUR", "ARON", "MEDITITE" } },
  { name = "4 BADGES", badges = 4,
    species = { "PLUSLE", "MINUN", "MAWILE", "TORKOAL", "ZANGOOSE", "SEVIPER" } },
  { name = "8 BADGES", badges = 8, species = { "ABSOL", "KECLEON", "CASTFORM", "FEEBAS", "TRAPINCH", "BAGON" } },
  { name = "LEAGUE", league = true,
    species = { "BELDUM", "LILEEP", "ANORITH", "RELICANTH", "LUNATONE", "SOLROCK" } },
} }

-- `now`: { year, yday, hour }, the hour of the sky.
function PenVisitors.moment(now)
  local part = OwnWilds.part(now.hour)
  for i, name in ipairs(PARTS) do
    if name == part then
      return { part = i, day = now.year * 366 + now.yday - (now.hour < MIDNIGHT_IS_OVER and 1 or 0) }
    end
  end
end

-- `progress`: { badges, league } of the region.
function PenVisitors.isOpen(group, progress)
  if group.league then return progress.league end
  return group.part ~= nil or progress.badges >= group.badges
end

-- How many in a hundred are rare.
function PenVisitors.chance(level, honey)
  local rare = PenVisitors.ODDS[level].rare
  return honey > 0 and math.min(RAREST, rare * 2) or rare
end

-- Those who can come of a kind, without who is there already.
local function pool(record, list, isRare, part, progress)
  local out, here, wanted = {}, {}, not isRare and part or nil
  local only = isRare and PenHoney.groupOf(record, list)
  for _, one in ipairs(record.visitors) do here[one.species] = true end
  for _, group in ipairs(list) do
    local comes = group.part == wanted and (not only or group == only) and PenVisitors.isOpen(group, progress)
    for _, species in ipairs(comes and group.species or {}) do
      if not here[species] then out[#out + 1] = species end
    end
  end
  return out
end

-- So many of them perfect, and the others as they come.
local function ivs(perfect, random)
  local out, left = {}, { unpack(PenVisitors.STATS) }
  for _, stat in ipairs(PenVisitors.STATS) do out[stat] = random(0, TOP) end
  for _ = 1, perfect do out[table.remove(left, random(#left))] = TOP end
  return out
end

-- `state`: { list, level, badges, league, random }.
local function draw(record, part, state)
  local odds, random = PenVisitors.ODDS[state.level], state.random
  local isRare = random(HUNDRED) <= PenVisitors.chance(state.level, record.honey)
  local all = pool(record, state.list, isRare, part, state)
  return { species = all[random(#all)], shiny = random(odds.shiny) == 1, ivs = ivs(odds.perfect, random),
    level = (state.league and CHAMPION or LEVEL[state.badges]) + random(0, SPREAD) }
end

-- A free place, or that of who has been there the longest.
local function settle(record, one)
  local spots, oldest = {}, 1
  for i, other in ipairs(record.visitors) do
    spots[other.spot] = true
    if other.order < record.visitors[oldest].order then oldest = i end
  end
  if #record.visitors == PenVisitors.MOST then
    one.spot = table.remove(record.visitors, oldest).spot
  else
    one.spot = 1
    while spots[one.spot] do one.spot = one.spot + 1 end
  end
  record.count = record.count + 1
  one.order = record.count
  record.visitors[#record.visitors + 1] = one
end

-- How many have come since the last time.  The sky can go faster than the
-- days outside, so a part of the day is known by itself.
local function due(record, now)
  if not record.part then return 1 end
  local days, parts = now.day - record.day, (now.part - record.part) % #PARTS
  if days > 1 or days == 1 and parts == 0 then return PenVisitors.MOST end
  return parts
end

function PenVisitors.fresh() return { count = 0, honey = 0, visitors = {} } end

-- `now`: a moment.
function PenVisitors.update(record, now, state)
  for ago = due(record, now) - 1, 0, -1 do
    settle(record, draw(record, PARTS[(now.part - ago - 1) % #PARTS + 1], state))
    record.honey = math.max(0, record.honey - 1)
  end
  record.day, record.part = now.day, now.part
end

-- Who is in a place, and their number among the visitors.
function PenVisitors.at(record, spot)
  for i, one in ipairs(record.visitors) do
    if one.spot == spot then return one, i end
  end
end

function PenVisitors.leave(record, spot)
  local _, index = PenVisitors.at(record, spot)
  if index then table.remove(record.visitors, index) end
end

return PenVisitors
