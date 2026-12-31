-- The FARFETCH'D that hides in Ilex Forest, as in Crystal: it has ten places,
-- and runs from one to another by where it was spoken to from.  It is caught by
-- who sends it back beside the young man, who is in the last one.
local folder = (...):gsub("[^.]+$", "")
local WayLists = require(folder .. "WayLists")

local FarfetchdRun = {}

local WHO = "duck"
local HOME = 10
-- The cells of its places.
FarfetchdRun.PLACES = { { 18, 33 }, { 19, 27 }, { 24, 26 }, { 33, 24 }, { 32, 33 },
  { 28, 37 }, { 26, 33 }, { 19, 31 }, { 14, 37 }, { 10, 30 } }

local function rush(way, count) return WayLists.times(count, "run " .. way) end

-- Where it goes, and its ways there, never over the player.
local function to(place, ...) return { place = place, ways = WayLists.step({}, ...) } end

local UP_THE_PATH = to(2, rush("up", 6), rush("right", 1))
local BACK_UP = to(2, rush("up", 4))
local ALONG_THE_TREES = to(3, rush("up", 2), rush("right", 5), rush("down", 1))
local TO_THE_LEDGES = to(4, rush("right", 9), rush("up", 2))
local TO_THE_CORNER = to(5, rush("down", 9), rush("left", 1))
local ROUND_THE_BUSHES = to(7, rush("left", 3), rush("up", 2), rush("right", 1), rush("up", 2))
local ACROSS = to(8, rush("up", 2), rush("left", 7))
local BESIDE_HIM = to(HOME, rush("left", 2), "hop right", rush("up", 6), rush("left", 2), rush("up", 1))

-- Of each place: where it runs by the way the player looks when speaking to it,
-- and `other` for the ways that are not told.
FarfetchdRun.RUNS = {
  { down = to(2, rush("right", 1), rush("up", 6)), other = UP_THE_PATH },
  { down = to(8, rush("down", 4)), other = ALONG_THE_TREES },
  { left = to(2, rush("up", 1), rush("left", 5), rush("down", 2)), other = TO_THE_LEDGES },
  { up = to(3, rush("left", 1), "leap left", rush("left", 1), rush("down", 2), rush("left", 5)),
    other = TO_THE_CORNER },
  { up = to(4, rush("up", 3), rush("right", 1), rush("up", 6)),
    left = to(7, rush("left", 6)),
    right = to(4, rush("right", 1), "look up", "look down", "look up", rush("down", 2), "leap up", rush("up", 9)),
    other = to(6, rush("down", 4), rush("left", 4)) },
  { right = to(5, rush("right", 4), rush("up", 4)), other = ROUND_THE_BUSHES },
  { down = to(5, rush("right", 6)),
    left = to(6, rush("down", 2), rush("left", 1), rush("down", 2), rush("right", 3)), other = ACROSS },
  { right = to(7, rush("right", 7), rush("down", 2)),
    down = to(9, rush("down", 1), rush("left", 1), rush("down", 5), rush("left", 4)), other = BACK_UP },
  { down = to(8, rush("left", 2), "hop right", rush("right", 6), rush("up", 6), rush("right", 1)),
    right = to(8, rush("right", 4), rush("up", 6), rush("right", 1)), other = BESIDE_HIM },
}

-- The variable counts from 0, that of its first place.
local function stand(place)
  return { "place", WHO, unpack(FarfetchdRun.PLACES[place]) }
end

local function steps(run, caught)
  local out = { WayLists.step({ "walk", WHO }, run.ways), stand(run.place), { "var", "DUCK_AT", run.place - 1 } }
  if run.place == HOME then for _, step in ipairs(caught) do out[#out + 1] = step end end
  return out
end

-- By the way the player looks.
local function byFacing(runs, caught)
  local out = steps(runs.other, caught)
  for _, way in ipairs({ "down", "up", "left", "right" }) do
    if runs[way] then out = { { "ifFacing", way, yes = steps(runs[way], caught), no = out } } end
  end
  return out
end

-- The steps of `of(place)` in the place where it is now.
local function byPlace(of)
  local out = of(HOME)
  for place = HOME - 1, 1, -1 do out = { { "ifIs", "DUCK_AT", place - 1, yes = of(place), no = out } } end
  return out
end

-- What it does when it is spoken to; `caught` are the steps of its last run.
function FarfetchdRun.talk(caught)
  local out = { { "cry", "FARFETCHD" }, { "say", "FARFETCH'D: Kwaa!" } }
  out[3] = byPlace(function(place)
    return place == HOME and {} or byFacing(FarfetchdRun.RUNS[place], caught)
  end)[1]
  return out
end

-- As the player comes to the forest: it stands where it was.  In a game from
-- before it had ten places it is in the first one, or with the young man.
function FarfetchdRun.arrives()
  return {
    { "ifIs", "DUCK", 0, yes = {}, no = { { "clear", "DUCK_AWAY" } } },
    { "ifIs", "DUCK", 2, yes = { { "var", "DUCK_AT", HOME - 1 } }, no = {} },
    byPlace(function(place) return { stand(place) } end)[1],
  }
end

-- Who is on the map for it.
function FarfetchdRun.person(caught)
  local x, y = unpack(FarfetchdRun.PLACES[1])
  return { "farfetchd", x, y, "left", name = WHO, hidden = "DUCK_AWAY", talk = FarfetchdRun.talk(caught) }
end

return FarfetchdRun
