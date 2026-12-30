-- Johto's days, for TODAY (src/TodayBook.lua): the BUG-CATCHING CONTEST, the
-- brothers and sisters who wait on one day of the week, the salon under
-- Goldenrod City, Silver and the fruit trees.
local folder = (...):gsub("[^.]+$", "")
local BugContest = require(folder .. "BugContest")
local Haircuts = require(folder .. "Haircuts")
local OwnCalendar = require(folder .. "OwnCalendar")
local SilverWeek = require(folder .. "SilverWeek")

local TodayJohto = {}

-- Who gives a present on one day of the week: the flag says it was given.
TodayJohto.WEEK = {
  { day = 1, name = "SUNNY", map = "JO_ROUTE_37", flag = "SUNNY_GAVE", where = "Route 37",
    hint = "SUNNY of Sunday is on Route 37." },
  { day = 2, name = "MONICA", map = "JO_ROUTE_40", flag = "MONICA_GAVE", where = "Route 40",
    hint = "MONICA of Monday is on Route 40." },
  { day = 3, name = "TUSCANY", map = "JO_ROUTE_29", flag = "TUSCANY_GAVE", where = "Route 29",
    hint = "TUSCANY of Tuesday is on Route 29." },
  { day = 4, name = "WESLEY", map = "JO_LAKE_OF_RAGE", flag = "WESLEY_GAVE", where = "The lake",
    hint = "WESLEY is by the LAKE OF RAGE." },
  { day = 5, name = "ARTHUR", map = "JO_ROUTE_36", flag = "ARTHUR_GAVE", where = "Route 36",
    hint = "ARTHUR of Thursday is on Route 36." },
  { day = 6, name = "FRIEDA", map = "JO_ROUTE_32", flag = "FRIEDA_GAVE", where = "Route 32",
    hint = "FRIEDA is on Route 32, in the trees." },
  { day = 7, name = "SANTOS", map = "JO_BLACKTHORN_CITY", flag = "SANTOS_GAVE", where = "Blackthorn",
    hint = "SANTOS is in BLACKTHORN CITY." },
}

-- Every fruit tree of the region's places: { map, name of its variable }.
function TodayJohto.trees(places)
  local out = {}
  for _, place in ipairs(places) do
    for _, person in ipairs(place.people or {}) do
      local step = person.talk and person.talk[1]
      if step and step[1] == "fruit" then out[#out + 1] = { map = place.id, var = step[2] } end
    end
  end
  return out
end

local function contestEvent(contest, seen)
  return { region = "johto", name = "BUG CONTEST", icon = "ladybug", days = BugContest.DAYS,
    hint = "In the NATIONAL PARK, by Route 35.", known = seen,
    state = function()
      if contest:state() then return { status = "On now" } end
      return contest:isOver() and { status = "Done", done = true } or { status = "Open" }
    end }
end

local function presentEvent(row, seen, given)
  return { region = "johto", name = row.name, icon = "gift", days = { [row.day] = true }, hint = row.hint,
    known = function() return seen() and not given() end,
    state = function() return { status = row.where } end }
end

-- Silver, once he said where he would be (src/SilverWeek.lua).
local function silverEvent(silver, isSet)
  local days = {}
  for day in pairs(SilverWeek.DAYS) do days[day] = true end
  return { region = "johto", name = "SILVER", icon = "medal", days = days,
    hint = "MON and WED at INDIGO PLATEAU, for a battle.",
    known = function() return isSet("SILVER_ANSWERED") end,
    state = function()
      if silver:where() ~= SilverWeek.LEAGUE then return { status = "In the DEN" } end
      return silver:hasFought() and { status = "Done", done = true } or { status = "PLATEAU" }
    end }
end

local function treesEvent(trees, ripe)
  local function known()
    for _, tree in ipairs(trees) do
      if tree.seen() then return true end
    end
    return false
  end
  local function state()
    local count = 0
    for _, tree in ipairs(trees) do
      if tree.seen() and ripe(tree) then count = count + 1 end
    end
    return count > 0 and { status = count .. " ripe" } or { status = "Done", done = true }
  end
  return { region = "johto", name = "FRUIT TREES", icon = "fruit", hint = "They have fruit again every day.",
    known = known, state = state }
end

-- Of each of the HAIRCUT BROTHERS, on his days, by his number.
local HAIRCUT_HINTS = { "The older brother, under GOLDENROD.", "The younger one, under GOLDENROD." }

local function haircutEvent(haircuts, seen, number)
  return { region = "johto", name = "HAIRCUTS", icon = "scissors", hint = HAIRCUT_HINTS[number],
    days = Haircuts.DAYS[number], known = seen,
    state = function()
      return haircuts:isReady(nil, number) and { status = "Open" } or { status = "Done", done = true }
    end }
end

local function luckyEvent(lucky, seen)
  return { region = "johto", name = "LUCKY NUMBER", icon = "ticket", known = seen,
    hint = "RADIO TOWER 1F. A new one every Friday.",
    state = function()
      if lucky:isDone() then return { status = "Done", done = true } end
      return { status = lucky:written(), hint = "RADIO TOWER 1F, until Thursday." }
    end }
end

-- Once the player has her BLUE CARD.
local function buenaEvent(buena)
  return { region = "johto", name = "BUENA", icon = "microphone", known = function() return buena:hasCard() end,
    hint = "Her PASSWORD is on 10.5, from 18 to 24.",
    state = function()
      if buena:isDone() then return { status = "Done", done = true } end
      local points = buena:points()
      return { status = points .. (points == 1 and " point" or " points") }
    end }
end

-- `own`: contest (src/BugContest.lua), haircuts (src/Haircuts.lua) and silver
-- (src/SilverWeek.lua), lucky (src/LuckyNumber.lua) and buena (src/BuenaShow.lua);
-- `places`: src/TodayPlaces.lua's; `now()`: the time, as os.time gives it.
function TodayJohto.addTo(book, engine, region, own, places, now)
  local flags, store = engine.Flags, engine.Space
  local function isSet(name)
    return flags.getFlag(store.getStore(), nil, region.flags + region.story.flags[name]) == true
  end
  local function ripe(tree)
    return flags.getVar(store.getStore(), nil, region.vars + region.story.vars[tree.var]) ~= OwnCalendar.today(now)
  end
  book:add(contestEvent(own.contest, places:watch("JO_NATIONAL_PARK")))
  for _, row in ipairs(TodayJohto.WEEK) do
    book:add(presentEvent(row, places:watch(row.map), function() return isSet(row.flag) end))
  end
  book:add(silverEvent(own.silver, isSet))
  local trees = TodayJohto.trees(region.places)
  for _, tree in ipairs(trees) do tree.seen = places:watch(tree.map) end
  local inTunnel = places:watch("JO_GOLDENROD_UNDERGROUND")
  for number in ipairs(Haircuts.DAYS) do book:add(haircutEvent(own.haircuts, inTunnel, number)) end
  book:add(luckyEvent(own.lucky, places:watch("JO_RADIO_TOWER_1F")))
  book:add(buenaEvent(own.buena))
  book:add(treesEvent(trees, ripe))
end

return TodayJohto
