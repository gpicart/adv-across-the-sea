-- The houses of the player's by the hour, with adv_day (gpicart/adv-day): the
-- four parts of the day, one after the other with the player inside, coming
-- back at another hour, a full room at night, and COLORS off.  Without adv_day
-- it is always day.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> DRIVER_SHARDS=2 DRIVER_SPEED=2 \
--     tools/driver.sh adv_across_the_sea/tests/drivers/home_hours.lua [<adv_day>]
--
-- SHOT_DIR gets a picture of each.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local HomeClerks = require("mods.adv_across_the_sea.src.HomeClerks")
local HomeDecor = require("mods.adv_across_the_sea.src.HomeDecor")
local Homes = require("mods.adv_across_the_sea.src.Homes")
local Decor = require("src.core.game3.rse.decoration")
local Tiles = require("src.core.game3.tileset_native")
local DECOR = require("src.core.game3.constants").of("emerald").decorations.byName
local HOURS = { { "morning", 6 }, { "day", 12 }, { "evening", 18 }, { "night", 22 } }
local STILL = 40
-- Of all kinds and colours.
local FULL = { { "SMALL_DESK", 1, 4 }, { "PRETTY_DESK", 2, 6 }, { "POKEMON_DESK", 3, 4 }, { "RED_PLANT", 1, 8 },
  { "COLORFUL_PLANT", 8, 5 }, { "TROPICAL_PLANT", 10, 5 }, { "GORGEOUS_PLANT", 8, 8 }, { "RED_BRICK", 3, 8 },
  { "YELLOW_BRICK", 4, 8 }, { "BLUE_BRICK", 5, 7 }, { "RED_BALLOON", 7, 7 }, { "BLUE_BALLOON", 7, 6 },
  { "YELLOW_BALLOON", 10, 7 }, { "PIKA_POSTER", 4, 1 }, { "SEA_POSTER", 8, 0 }, { "MUDKIP_DOLL", 11, 7 } }

local clerks, rooms
local showAll, show = HomeClerks.showAll, HomeDecor.show
function HomeClerks.showAll(self)
  clerks = self
  return showAll(self)
end
function HomeDecor.show(self, ...)
  rooms = self.rooms
  return show(self, ...)
end

local function day() return Kit.game.mods.exports.adv_day end

local function enter(house, name)
  M.Flags.setVar(M.Space.store, nil, Homes.vars + Homes.story.vars[name], 1)
  Kit.setFlag(Homes.flags + Homes.story.flags[house.SOLD])
  Kit.go(house.INSIDE, 6, 5, "down")
  Kit.finish()
  U.wait(STILL)
end

-- A dot of the sky in the window at the left, as it is drawn now.
local function sky(house)
  local atlas = Tiles.get(Homes.tag .. house.INSIDE)
  local slot = atlas.midToSlot[M.Map.worldMidAt(1, 0, M.Map.currentDef())]
  local r, g, b = atlas.imageData:getPixel(slot % atlas.cols * 16 + 0, math.floor(slot / atlas.cols) * 16 + 6)
  return r + g + b
end

local function hours(house)
  local seen = {}
  for _, row in ipairs(HOURS) do
    day().setTime(row[2], 0)
    local before = os.clock()
    seen[row[1]] = sky(house)
    print(("[home_hours] %s painted in %.0f ms"):format(row[1], (os.clock() - before) * 1000))
    U.wait(STILL)
    Kit.equal(rooms[house.INSIDE].blocks.part, row[1], house.INSIDE .. " inside")
    Kit.shot(house.INSIDE .. "-" .. row[1])
  end
  Kit.check(seen.night < seen.day / 2 and seen.evening ~= seen.day and seen.morning ~= seen.day, "each has its sky")
  day().setOption("colors", "off")
  Kit.equal(sky(house), seen.day, "with COLORS off it is day")
  day().setOption("colors", "on")
  Kit.go(house.MAP, house.DOOR.x, house.DOOR.y + 1, "down")
  day().setTime(12, 0)
  Kit.go(house.INSIDE, 6, 5, "down")
  Kit.equal(sky(house), seen.day, "and so it is on coming back at noon")
end

local function full(house)
  day().setTime(22, 0)
  local list = Decor.context(Kit.session(), false)
  for i, row in ipairs(FULL) do
    list.items[i], list.pos[i] = assert(DECOR["DECOR_" .. row[1]], row[1]), Decor.encodePos(row[2], row[3])
  end
  clerks:hire("shop")
  clerks:put("shop", 7, 4)
  Kit.go(house.MAP, house.DOOR.x, house.DOOR.y + 1, "down")
  Kit.go(house.INSIDE, 6, 5, "down")
  U.wait(STILL)
  Kit.check(Tiles.get(Homes.tag .. house.INSIDE), "a full room is painted at night")
  Kit.shot(house.INSIDE .. "-full")
  Kit.saveAndContinue()
  U.wait(STILL)
  Kit.equal(rooms[house.INSIDE].blocks.part, "night", "and after going on with a saved game")
end

local function home(file, name)
  return function()
    local house = require("mods.adv_across_the_sea.src." .. file)
    M.Party.giveMon(Kit.session(), 25, 30)
    enter(house, name)
    if day() then
      hours(house)
      full(house)
    else
      Kit.equal(rooms[house.INSIDE].blocks.part, nil, "always day without adv_day")
      Kit.shot(house.INSIDE .. "-alone")
    end
  end
end

local PARTS = { home("Route40House", "ROUTE_40_HOME_PRESENT"), home("CeladonHouse", "CELADON_HOME_PRESENT") }
local first, of = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local parts = {}
for i, part in ipairs(PARTS) do
  if i % of == tonumber(first) then parts[#parts + 1] = part end
end
return Kit.run("home_hours", parts)
