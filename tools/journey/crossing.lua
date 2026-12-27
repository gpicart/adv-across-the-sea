-- What the bot does between one region's story and the other's: NEW GAME, the
-- way from the League to the boat, the crossing with the professor's
-- welcome, and the mapmaker's last battle once both Leagues are won.
local S = require("tools.journey.helper")
local U = require("tests.drivers.util")
local LIB = os.getenv("ADV_MODS_ROOT") .. "/adv_across_the_sea/tests/drivers/lib/"
local Play = dofile(LIB .. "play.lua")
local Openings = dofile(LIB .. "openings.lua")
local Steps = require("tools.story.kanto.steps")
local Crossing = {}

local CAPTAIN, MAPMAKER = 101, 113
local TREES = { south = 1, north = 4 } -- Route 2's
local SEA_MAP = 950
local LITTLEROOT = "EM_LITTLEROOT_TOWN"
local HOENN_HOUSE, HOENN_ROOM = LITTLEROOT .. "_BRENDANS_HOUSE_1F", LITTLEROOT .. "_BRENDANS_HOUSE_2F"
local PIERS = { hoenn = "EM_SLATEPORT_CITY", kanto = "FR_VERMILION_CITY" }

local started = false
local function ready()
  if started then return end
  started = true
  Play.start(S.d)
  Openings.start(Play, S.d, "opening_")
end

local PARTS = { hoenn = { "houses", "starter", "rival" }, kanto = { "starter", "rival", "pokedex" },
  johto = { "starter", "rival" } }

function Crossing.opening(region)
  return function(game)
    ready()
    Openings.newGame(game, Openings[region])
    for _, part in ipairs(PARTS[region]) do Openings[region][part](game) end
    if region == "hoenn" then Play.go(game, "EM_ROUTE101", "EM_OLDALE_TOWN") end
    return true
  end
end

-- From where a champion wakes up to the pier.
local TO_PIER = {}

-- The first time a champion goes out, Birch takes them to his lab.
function TO_PIER.hoenn(game)
  S.canSurf = true
  if S.mapNow() == HOENN_ROOM then Play.go(game, HOENN_HOUSE) end
  S.exitTo(game, LITTLEROOT, { settle = Play.LONG })
  S.settle(game, Play.LONG)
  if S.mapNow() ~= LITTLEROOT then Play.go(game, LITTLEROOT) end
  Play.go(game, "EM_ROUTE101", "EM_OLDALE_TOWN", "EM_ROUTE103", "EM_ROUTE110", PIERS.hoenn)
end

function TO_PIER.kanto(game)
  Steps.go(game, "PALLET_TOWN", "ROUTE_1", "VIRIDIAN_CITY", "ROUTE_2")
  Steps.clear(game, TREES.south)
  Steps.go(game, "ROUTE_2_EAST_BUILDING", "ROUTE_2#7")
  Steps.clear(game, TREES.north)
  Steps.go(game, "DIGLETTS_CAVE_NORTH_ENTRANCE", "DIGLETTS_CAVE_B1F", "DIGLETTS_CAVE_SOUTH_ENTRANCE", "ROUTE_11",
    "VERMILION_CITY")
end

local function toPier(region)
  return function(game)
    ready()
    TO_PIER[region](game)
    return S.d.check(S.mapNow() == PIERS[region], "at the pier")
  end
end

local function isOn(map) return S.mapNow() == map and not require("src.core.game3.warp").isBusy() end

-- Which of JOHTO's three: in Hoenn the one of fire, because the story bot
-- looks for the rival who goes with it.
local FIRST = { kanto = 0, hoenn = 1 }

-- The professor's welcome: the first POKéMON of the region, and in Kanto the
-- rival's name.
local function welcomed(game, to)
  Play.chooseTrio(game, 1, FIRST[to], "welcome_" .. to)
  local Naming = require("src.ui.game3.naming")
  local function no() return "no" end
  if to == "kanto" then
    Play.must(S.settle(game, { limit = 9000, choice = no, until_ = Naming.isOpen }), "Oak asks for the rival's name")
    U.wait(60)
    Play.writeName(game, 2, 2)
  end
  Play.must(S.settle(game, { limit = 20000, choice = no, watch = Play.closeMap(game) }), "the welcome ends")
end

local LANDING = { kanto = "FR_PALLET_TOWN", hoenn = "EM_ROUTE104" }

local function sail(to)
  return function(game)
    ready()
    S.talkTo(game, S.object(CAPTAIN))
    Play.must(S.settle(game, { limit = 9000, until_ = function() return isOn(LANDING[to]) end }), "sails to " .. to)
    welcomed(game, to)
    S.d.shot(game, "landed_" .. to)
    S.canSurf = false
    if to == "hoenn" then
      Play.go(game, "EM_PETALBURG_CITY", "EM_ROUTE102", "EM_OLDALE_TOWN")
    end
    return true
  end
end

-- Kanto's credits end on the title; Hoenn's have a stop of the bot for it.
local function continue(game)
  ready()
  require("tools.story.reopen").continue(game, S, U)
  return S.d.check(S.flag("FLAG_SYS_GAME_CLEAR"), "goes on as the champion of the region")
end

-- The mapmaker by the boat, his last battle on the deck, and what he gives.
local function mapmaker(region)
  return function(game)
    ready()
    local Stack = require("src.ui.game3.stack")
    local him = Play.must(S.object(MAPMAKER), "the mapmaker waits by the boat") or S.object(MAPMAKER)
    S.goTo(game, { him.cellX - 1, him.cellY }, { settle = Play.LONG })
    S.talkTo(game, him)
    Play.must(S.settle(game, { limit = 60000, until_ = function() return Stack.has("across_the_sea_sheet") end }),
      "wins, and the map of the sea opens")
    U.wait(330)
    S.d.shot(game, "sea_map")
    U.tap(game, "a")
    Play.must(S.settle(game, { limit = 60000, choice = function() return "no" end,
      until_ = function() return isOn(PIERS[region]) and not S.busy() end }), "the prize, and back to the pier")
    return S.d.check(require("src.core.game3.bag").has(S.session().bag, SEA_MAP, 1), "with the SEA MAP in the BAG")
  end
end

local function wakeUp(region)
  if region == "hoenn" then return {} end
  return { { id = region .. ".continue", run = continue } }
end

-- From the League of `region` to the other one.
function Crossing.away(region)
  local to = region == "hoenn" and "kanto" or "hoenn"
  local stops = wakeUp(region)
  stops[#stops + 1] = { id = region .. ".pier", run = toPier(region) }
  stops[#stops + 1] = { id = "boat." .. to, run = sail(to) }
  return stops
end

-- After the second League.
function Crossing.last(region)
  local stops = wakeUp(region)
  stops[#stops + 1] = { id = region .. ".last_pier", run = toPier(region) }
  stops[#stops + 1] = { id = "mapmaker", run = mapmaker(region) }
  return stops
end

return Crossing
