-- Johto, the region that is read from no game: its maps, people and words are
-- written here (docs/dev/johto-plan.md).  The fields are those of a row of
-- src/Regions.lua; what only makes sense for an import is not here.
--
--   open       whether it is in the game (main.lua).  While it is not, there
--              is no way there and nothing of it is added; only what the other
--              regions have of it is there: its first POKéMON, and Ethan and
--              Lyra
--   places     its maps, in files of one or more (src/MapGrid.lua says how an
--              outside is written, and src/RoomBlocks.lua an inside)
--   visits     who of it is on maps of the region across the sea
--              (src/OwnVisits.lua)
--   story      what it keeps in the save, its battles and its shops
--   wilds      the POKéMON of its grass and water
--   starters   the first POKéMON it gives (src/Starters.lua)
--   begins     where a story that begins here does: in the bedroom, and with
--              MOM as who heals the one who loses
--   characters who the player can be from here (src/Characters.lua)
--   drawn      the people drawn for it, on the map and in battle.  `order` is
--              their number: new ones go last.  `backs` are
--              how those who are played, and LANCE, look from behind.  "friend" is Lyra, or
--              Ethan for whoever plays as her (src/NewBarkFriend.lua), and
--              "peak" is RED, or LEAF in the same way (src/SilverPass.lua)
--
-- The numbers are never moved: flags, variables and trainers go into the
-- save.  A trainer's stays under 0x4000, where an operand of a script begins
-- to name a variable.
local folder = (...):gsub("[^.]+$", "")

local PaintedMaps = require(folder .. "PaintedMaps")
local Heroes = require(folder .. "JohtoHeroes")
local HeroPictures = require(folder .. "JohtoHeroPictures")
local LanceBack = require(folder .. "LanceBack")

local names = {} -- of the paintings, by the letters they are instead of

-- A room of the size it was given in Porymap.
local function resized(room, painted)
  local out = {}
  for key, value in pairs(room) do out[key] = value end
  out.width, out.height = painted.width or room.width, painted.height or room.height
  return out
end

-- A place as it was made in Porymap, if it was: an outside with its ground
-- painted, or a room with other furniture; so is another one with the same
-- letters, as the National Park in its contest.
local function painted(place)
  local letters = place.grid or place.id
  local name = PaintedMaps[place.id] or names[letters]
  if name then
    names[letters] = name
    place.painted = require(folder .. name)
    place.things = place.painted.things
    place.room = place.room and resized(place.room, place.painted)
  end
  return place
end

local function places(...)
  local out = {}
  for _, name in ipairs({ ... }) do
    local file = require(folder .. "Place" .. name)
    for _, place in ipairs(file.id and { file } or file) do out[#out + 1] = painted(place) end
  end
  return out
end

return {
  id = "johto",
  name = "Johto",
  map = {
    pages = { { name = "JOHTO" } }, secrets = {},
    places = require(folder .. "JohtoPlaces"), land = require(folder .. "JohtoLand"),
  },
  open = true,
  dex = 251, dexOrder = require(folder .. "JohtoDex"), dexGiven = 2, dexFirst = 152, dexCover = "gold",
  mapPrefixes = { "JO_" },
  tag = "johto.",
  flags = 0x3000,
  vars = 0x30000,
  trainers = 12000,
  heals = 2000,
  mapGroups = 500,
  layouts = 12000,
  lists = 2000,
  specials = 40000,
  classes = 2000,
  sprites = 30000,
  files = {},
  places = places("NewBark", "ElmsLab", "PlayersHouse", "NewBarkHouses", "Route29", "Cherrygrove",
    "CherrygroveInsides", "Route30", "Route30Houses", "Route31", "Violet",
    "VioletInsides", "SproutTower", "Route32", "UnionCave", "UnionDeep", "Ruins", "RuinRooms", "RuinCenter",
    "Route33", "Azalea", "AzaleaInsides", "AzaleaGym", "SlowpokeWell", "WellDeep", "Gates", "IlexForest", "Route34",
    "Goldenrod", "GoldenrodInsides", "GoldenrodStore", "GoldenrodGym", "Route35", "NationalPark",
    "Route36", "Route37", "Ecruteak", "EcruteakInsides", "TinTower", "DanceTheater", "BurnedTower", "EcruteakGym",
    "ParkContest", "Route38", "Route39", "Farm", "Olivine", "OlivineInsides", "Lighthouse", "OlivineGym", "Route40",
    "Route41", "WhirlIslands",
    "Cianwood", "CianwoodInsides", "CianwoodGym", "Route42", "MtMortar", "Mahogany", "MahoganyInsides", "MahoganyGym",
    "Route43",
    "LakeOfRage", "RocketHideout", "RadioTower", "GoldenrodUnderground", "Route44", "IcePath", "Blackthorn",
    "BlackthornInsides", "BlackthornGym", "DragonsDen",
    "Route45", "Route46", "DarkCave",
    "Route27", "Route26", "TohjoFalls", "LeagueRoad", "VictoryRoad",
    "League", "LeagueRooms", "SaffronStation",
    "Route28", "MtSilver", "SilverCave", "SilverInsides", "BillsFamily",
    "EcruteakHomes", "OlivineWoods"),
  visits = require(folder .. "TrainVisits"),
  story = require(folder .. "JohtoStory"),
  wilds = require(folder .. "JohtoWilds"),
  starters = { trio = "johto", var = "STARTER", order = { "grass", "fire", "water" } },
  begins = {
    map = "JO_PLAYERS_HOUSE_2F", x = 5, y = 6, facing = "up", healMap = "JO_PLAYERS_HOUSE_1F", healX = 7, healY = 5,
  },
  -- `drawn` in each: their drawing and whose bodies it is worn on
  -- (src/CharacterWalk.lua).
  characters = {
    {
      id = "ethan", name = "ETHAN", gender = 0, picture = "ethan", moves = 2,
      drawn = { art = Heroes.ethan, body = "red", twin = "leaf" },
    },
    {
      id = "lyra", name = "LYRA", gender = 1, picture = "lyra", moves = 3,
      drawn = { art = Heroes.lyra, body = "red", twin = "leaf" },
    },
  },
  drawn = {
    cast = require(folder .. "JohtoCast"), portraits = require(folder .. "JohtoPortraits"),
    backs = {
      ethan = HeroPictures.ethan, lyra = HeroPictures.lyra,
      lance = { back = LanceBack.emerald }, lanceAsRed = { back = LanceBack.firered },
    },
    order = { "elm", "silver", "ethan", "lyra", "friend", "rattata", "falkner", "sage",
      "bugsy", "kurt", "farfetchd", "whitney", "sudowoodo",
      "morty", "eusine", "kimono", "chuck", "jasmine", "ampharos", "miltank", "pryce", "ariana",
      "petrel", "redGyarados", "hatchLeft", "hatchRight", "cabinetLeft", "cabinetRight", "electrode", "murkrow",
      "dragonite", "archer", "proton", "iceStone",
      "dratini", "whirlpool", "clair", "dragonMaster",
      "will", "karen", "abra", "koga", "bruno", "lance", "elder", "red", "leaf", "peak", "lanceAsRed",
      "moveTutor", "espeon", "umbreon",
      "naokoKimono", "sayoKimono", "zukiKimono", "kuniKimono", "mikiKimono",
      "smallWhirlpool", "raikou", "entei", "suicune" },
  },
}
