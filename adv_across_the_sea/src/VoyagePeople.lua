-- Who the player meets by the boat, and what they say: the captain with his
-- boat on every pier and landing, and a region's professor the first time.
local VoyagePeople = {}

local CAPTAIN, BOAT, PROFESSOR = 101, 102, 103 -- no map has so many people
local FACING = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_
local OBTAIN, MESSAGE, YES_NO = 0, 4, 5 -- Emerald's standard scripts
local ITEM, AMOUNT = 0x8000, 0x8001 -- what OBTAIN gives
local RESULT = 0x800D
local EQUAL = 1
local POKE_BALL, BALLS = 4, 5
local TO_BLACK, FROM_BLACK = 1, 0

local TEXTS = {
  offer = "I'm the captain of this boat.\nIt sails across the sea to {THERE}.\\pShall we go?",
  aboard = "All aboard, then!\nNext stop, {THERE}!",
  stay = "Take your time.\nThe sea isn't going anywhere.",
  refuse = "I'm the captain of this boat.\nIt sails across the sea to {THERE}.\\p"
    .. "But the TRAINERS there are strong.\\pCome back with three BADGES of\n{HERE}, and I'll take you.",
}

local function say(key, std)
  return { op = "loadword", dest = 0, value = key, [1] = 0, [2] = key }, { op = "callstd", std = std, [1] = std }
end

local function script(...) return { ... } end

local function when(value, target)
  return { op = "compare_var_to_value", var = RESULT, value = value, [1] = RESULT, [2] = value },
    { op = "goto_if", cond = EQUAL, target = target, [1] = EQUAL, [2] = target }
end

local function append(into, ...)
  for _, row in ipairs({ ... }) do into[#into + 1] = row end
end

-- `key` starts the names of a captain's scripts and texts; `ask` and `sail`
-- are his specials.
function VoyagePeople.captainScripts(key, ask, sail)
  local talk = script({ op = "lock" }, { op = "faceplayer" }, { op = "specialvar", [1] = RESULT, [2] = ask })
  append(talk, when(0, key .. "refuse"))
  append(talk, say(key .. "offer", YES_NO))
  append(talk, when(0, key .. "stay"))
  append(talk, say(key .. "aboard", MESSAGE))
  append(talk, { op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = sail },
    { op = "waitstate" }, { op = "end" })
  local out = { [key .. "talk"] = talk }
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

-- The trainers of the region will keep up with the player (SecondRegion.lua):
-- `keepUp` is the special that sees to it, and says if there is news.
function VoyagePeople.levelsScript(key, keepUp)
  local rows, news = script({ op = "specialvar", [1] = RESULT, [2] = keepUp }), script(say(key .. "levels", MESSAGE))
  append(rows, when(1, key .. "news"))
  append(rows, { op = "return" })
  append(news, { op = "return" })
  return { [key .. "keepUp"] = rows, [key .. "news"] = news }
end

local function person(id, at, sprite, flag, key)
  local facing = at.facing or "left"
  return {
    localId = id, index = id, x = at.x, y = at.y, elevation = 3, graphicsId = sprite, graphics = sprite, flag = flag,
    movementType = FACING[facing], movement = "STAY", range = facing:upper(), rangeX = 0, rangeY = 0, kind = 0,
    trainerType = 0, trainerRange = 0, sight = 0, scriptKey = key,
  }
end

-- `sprites`: the captain's, the boat's and the professor's pictures, each
-- with the region its number is from.
function VoyagePeople.people(shore, place, sprites, key)
  local flag = place == shore.landing and shore.own.noBoat or 0
  local out = {
    person(CAPTAIN, place.captain, sprites.captain.id, flag, key .. "talk"),
    person(BOAT, place.boat, sprites.boat.id, flag),
  }
  if place.professor then
    out[3] = person(PROFESSOR, place.professor, sprites.professor.id, shore.own.noProfessor)
    out[3].region = sprites.professor.region
  end
  out[1].region, out[2].region = sprites.captain.region, sprites.boat.region
  return out
end

-- The captain's words at `here`, for the boat to `there`.
function VoyagePeople.captainTexts(key, here, there)
  local out = {}
  for name, text in pairs(TEXTS) do
    out[key .. name] = text:gsub("{(%u+)}", { HERE = here, THERE = there })
  end
  return out
end

return VoyagePeople
