-- Who the player meets by the boat, and what they say: the captain with his
-- boat on every pier and landing, and a region's professor the first time.
local ScriptRows = require((...):gsub("[^.]+$", "") .. "ScriptRows")

local VoyagePeople = {}

local say, when = ScriptRows.say, ScriptRows.when
local MESSAGE, YES_NO, RESULT = ScriptRows.MESSAGE, ScriptRows.YES_NO, ScriptRows.RESULT

local CAPTAIN, BOAT, PROFESSOR = 101, 102, 103 -- no map has so many people
VoyagePeople.BOAT = BOAT
local FACING = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_
local OBTAIN = 0 -- Emerald's standard script
local ITEM, AMOUNT = 0x8000, 0x8001 -- what OBTAIN gives
local POKE_BALL, BALLS = 4, 5
local TO_BLACK, FROM_BLACK = 1, 0

local TEXTS = {
  offer = "I'm the captain of this boat.\nIt sails to {THERE}.\\pWhere shall we go?",
  stay = "Take your time.\nThe sea isn't going anywhere.",
  refuse = "I'm the captain of this boat.\nIt sails to {THERE}.\\p"
    .. "But the TRAINERS there are strong.\\pCome back with three BADGES of\n{HERE}, and I'll take you.",
}

-- Before the player knows the way to a region's pier, the boat stops near where
-- its story starts.
local WARNING = "I'll leave you {LANDING}.\\p"
  .. "I'll wait there with the boat, and\nyou can come back any time.\\p"
  .. "Once you find the way to\n{PIER}, I'll be on its pier.\\pShall we go?"
-- After what the captain says of the levels there (LimitNotice.captain), when
-- there is no warning, which asks the same.
local ASK = "Shall we go?"
local ABOARD = "All aboard, then!\nNext stop, {THERE}!"
VoyagePeople.STAY = "STAY HERE" -- the last one of the list
local LIST = { left = 18, top = 5 } -- in tiles, over the captain's words

local function script(...) return { ... } end

local function append(into, ...)
  for _, row in ipairs({ ... }) do into[#into + 1] = row end
end

local YES = 1

-- To a region, once it is chosen.  `other.limits` is the special that says
-- whether its levels are to be told, and `other.warns` whether where the boat
-- stops is.
local function chosen(key, other)
  local rows = script({ op = "specialvar", [1] = RESULT, [2] = other.limits })
  append(rows, when(1, key .. "limit:" .. other.name))
  append(rows, { op = "specialvar", [1] = RESULT, [2] = other.warns })
  append(rows, when(1, key .. "warn:" .. other.name))
  append(rows, ScriptRows.jump(key .. "sail:" .. other.name))
  return rows
end

local function limited(key, other)
  local rows = script(say(key .. "limit:" .. other.name, MESSAGE))
  append(rows, { op = "specialvar", [1] = RESULT, [2] = other.warns })
  append(rows, when(1, key .. "warn:" .. other.name))
  append(rows, ScriptRows.jump(key .. "ask:" .. other.name))
  return rows
end

-- `text`: what is asked before sailing.
local function question(key, name, text)
  local rows = script(say(key .. text, YES_NO))
  append(rows, when(YES, key .. "sail:" .. name))
  append(rows, ScriptRows.jump(key .. "stay"))
  return rows
end

local function sailing(key, name, special)
  local rows = script(say(key .. "sail:" .. name, MESSAGE))
  append(rows, { op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = special },
    { op = "waitstate" }, { op = "end" })
  return rows
end

-- `key` starts the names of a captain's scripts and texts; `ask` is his
-- special that says whether he sails, and `ends` the regions he sails to,
-- { name, sail, warns, limits: specials }, in the order of the engine's list `list`.
function VoyagePeople.captainScripts(key, ask, ends, list)
  local talk = script({ op = "lock" }, { op = "faceplayer" }, { op = "specialvar", [1] = RESULT, [2] = ask })
  append(talk, when(0, key .. "refuse"))
  append(talk, { op = "message", ptr = key .. "offer", [1] = key .. "offer" }, { op = "waitmessage" },
    { op = "multichoice", [1] = LIST.left, [2] = LIST.top, [3] = list, [4] = 0 })
  local out = { [key .. "talk"] = talk }
  for i, other in ipairs(ends) do
    append(talk, when(i - 1, key .. "to:" .. other.name))
    out[key .. "to:" .. other.name] = chosen(key, other)
    out[key .. "limit:" .. other.name] = limited(key, other)
    out[key .. "ask:" .. other.name] = question(key, other.name, "ask")
    out[key .. "warn:" .. other.name] = question(key, other.name, "warn:" .. other.name)
    out[key .. "sail:" .. other.name] = sailing(key, other.name, other.sail)
  end
  append(talk, ScriptRows.jump(key .. "stay"))
  for _, name in ipairs({ "refuse", "stay" }) do
    local rows = script(say(key .. name, MESSAGE))
    append(rows, { op = "closemessage" }, { op = "releaseall" }, { op = "end" })
    out[key .. name] = rows
  end
  return out
end

-- `first`: the script that gives the first POKéMON; `asks`: the special that
-- asks for the rival's name, where there is one; `levels`: levelsScript's.
function VoyagePeople.welcomeScript(key, welcomeVar, first, asks, levels)
  local rows = script({ op = "lockall" })
  append(rows, say(key .. "hello", MESSAGE))
  append(rows, say(key .. "first", MESSAGE))
  append(rows, { op = "call", target = first, [1] = first })
  if asks then
    append(rows, say(key .. "ask", MESSAGE))
    append(rows, { op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = asks },
      { op = "waitstate" }, { op = "fadescreen", [1] = FROM_BLACK })
  end
  append(rows, say(key .. "gift", MESSAGE))
  append(rows, { op = "setorcopyvar", [1] = ITEM, [2] = POKE_BALL }, { op = "setorcopyvar", [1] = AMOUNT, [2] = BALLS },
    { op = "callstd", std = OBTAIN, [1] = OBTAIN })
  append(rows, { op = "call", target = levels, [1] = levels })
  append(rows, say(key .. "bye", MESSAGE))
  append(rows, { op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
    { op = "removeobject", [1] = PROFESSOR }, { op = "setvar", [1] = welcomeVar, [2] = 0 },
    { op = "fadescreen", [1] = FROM_BLACK }, { op = "releaseall" }, { op = "end" })
  return rows
end

-- What the professor says of the levels in the region (SecondRegion.news):
-- `news` is the special that answers which of the two, by its place in NEWS.
VoyagePeople.NEWS = { "levels", "badges" }

function VoyagePeople.levelsScript(key, news)
  local rows = script({ op = "specialvar", [1] = RESULT, [2] = news })
  local out = { [key .. "news"] = rows }
  for number, name in ipairs(VoyagePeople.NEWS) do
    append(rows, when(number, key .. "news:" .. name))
    local told = script(say(key .. name, MESSAGE))
    append(told, { op = "return" })
    out[key .. "news:" .. name] = told
  end
  append(rows, { op = "return" })
  return out
end

local function person(id, at, sprite, flag, key)
  local facing = at.facing or "left"
  return {
    localId = id, index = id, x = at.x, y = at.y, elevation = 3, graphicsId = sprite, graphics = sprite, flag = flag,
    movementType = FACING[facing], movement = "STAY", range = facing:upper(), rangeX = 0, rangeY = 0, kind = 0,
    trainerType = 0, trainerRange = 0, sight = 0, scriptKey = key,
  }
end

-- `sprites`: the captain's, the boat's (`bow`, `moored`: from its bow) and the
-- professor's pictures, each with the region its number is from.
function VoyagePeople.people(shore, place, sprites, key)
  local flag = place == shore.landing and shore.own.noBoat or 0
  local boat = place.boat.isMoored and sprites.moored or place.boat.facing == "down" and sprites.bow or sprites.boat
  local out = {
    person(CAPTAIN, place.captain, sprites.captain.id, flag, key .. "talk"),
    person(BOAT, place.boat, boat.id, flag),
  }
  if place.professor then
    out[3] = person(PROFESSOR, place.professor, sprites.professor.id, shore.own.noProfessor)
    out[3].region = sprites.professor.region
  end
  out[1].region, out[2].region = sprites.captain.region, boat.region
  return out
end

-- The captain's words at `here`, for the boat to the shores `others`.
function VoyagePeople.captainTexts(key, here, others)
  local out, names = {}, {}
  for i, other in ipairs(others) do names[i] = other.name end
  local there = table.concat(names, " and ")
  for name, text in pairs(TEXTS) do
    out[key .. name] = text:gsub("{(%u+)}", { HERE = here, THERE = there })
  end
  out[key .. "ask"] = ASK
  for _, other in ipairs(others) do
    local words = { THERE = other.name, LANDING = other.landing.name, PIER = other.harbour.name }
    out[key .. "warn:" .. other.name] = WARNING:gsub("{(%u+)}", words)
    out[key .. "sail:" .. other.name] = ABOARD:gsub("{(%u+)}", words)
  end
  return out
end

return VoyagePeople
