-- The mapmaker's scenes as the engine's scripts, and he himself on the maps.
-- Where, when and the words are in Mapmaker.lua.
local ScriptRows = require((...):gsub("[^.]+$", "") .. "ScriptRows")

local MapmakerPeople = {}

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE = ScriptRows.MESSAGE
local LOST = 1
local PLAYER = 0xFF
local TO_BLACK, FROM_BLACK, REST = 1, 0, 40
local SONG, NOTICE = 451, 21 -- MUS_ENCOUNTER_HIKER, SE_PIN
local LOOK = { down = 0, up = 1, left = 2, right = 3 }
local STAND = { up = 7, down = 8, left = 9, right = 10 } -- MOVEMENT_TYPE_FACE_
local STEP, SURPRISE, WAIT, STOP = 0x10, 0x62, 0x1C, 0xFE
local OPPOSITE = { up = "down", down = "up", left = "right", right = "left" }

local function moves(who, bytes)
  bytes[#bytes + 1] = STOP
  return { op = "applymovement", localId = who, movement = bytes, [1] = who, [2] = bytes }
end

local function wait(who) return { op = "waitmovement", [1] = who } end

local function steps(way)
  local out = {}
  for i, side in ipairs(way) do out[i] = STEP + LOOK[side] end
  return out
end

-- To the player's side, and they look at each other.
local function comes(id, way, turn)
  local walk = steps(way)
  walk[#walk + 1] = LOOK[OPPOSITE[turn]]
  return { moves(id, walk), wait(id), moves(PLAYER, { LOOK[turn] }), wait(PLAYER) }
end

-- He walks off, and `after` is left written.
local function goes(id, way, after)
  return join({ op = "closemessage" }, moves(id, steps(way)), wait(id), { op = "removeobject", [1] = id }, after,
    { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" })
end

local function setVar(var, value) return { op = "setvar", [1] = var, [2] = value } end

local function rest(key, heal)
  return join({ say(key .. "rest", MESSAGE) }, { op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
    { op = "special", [1] = heal }, { op = "delay", [1] = REST }, { op = "fadescreen", [1] = FROM_BLACK })
end

-- A meeting with its battle: one script for each cell that starts it, and
-- what comes after.  `specials`: `fight` and `heal`.
function MapmakerPeople.meetingScripts(key, meeting, own, specials)
  local id, out = own.person, {}
  for i, spot in ipairs(meeting.spots) do
    out[key .. i] = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, { op = "playbgm", [1] = SONG, [2] = 0 },
      moves(id, { SURPRISE, WAIT, WAIT }), wait(id), comes(id, spot.walk, spot.turn), jump(key .. "talk"))
  end
  local after = { setVar(own.stage, meeting.stage + 1), { op = "setflag", [1] = own.hidden[meeting.stage] } }
  local next_ = own.hidden[meeting.stage + 1]
  if next_ then after[#after + 1] = { op = "clearflag", [1] = next_ } end
  out[key .. "talk"] = join({ say(key .. "hello", MESSAGE) }, { op = "closemessage" },
    { op = "special", [1] = specials.fight }, { op = "waitstate" }, { when(LOST, key .. "lose") },
    { say(key .. "won", MESSAGE) }, jump(key .. "after"))
  out[key .. "lose"] = join({ say(key .. "lost", MESSAGE) }, jump(key .. "after"))
  out[key .. "after"] = join(rest(key, specials.heal), { say(key .. "bye", MESSAGE) }, goes(id, meeting.leaves, after))
  return out
end

-- By the boat: he shows the region's map.  `specials.map` opens it.
function MapmakerPeople.landingScripts(key, landing, own, specials)
  local out = {}
  for _, who in ipairs({ "friend", "stranger" }) do
    out[key .. who] = join({ op = "lockall" }, { op = "playbgm", [1] = SONG, [2] = 0 },
      comes(own.lander, landing.walk, landing.turn), { say(key .. who .. "Hello", MESSAGE) }, jump(key .. "show"))
  end
  local after = { setVar(own.landing, 0), { op = "setflag", [1] = own.notLanded } }
  out[key .. "show"] = join({ say(key .. "look", MESSAGE) }, { op = "closemessage" },
    { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = specials.map }, { op = "waitstate" },
    { say(key .. "bye", MESSAGE) }, goes(own.lander, landing.leaves, after))
  return out
end

function MapmakerPeople.meetingTexts(key, meeting, story)
  local out = { [key .. "rest"] = story.REST, [key .. "bye"] = meeting.bye }
  for name, text in pairs(meeting.texts) do out[key .. name] = text end
  return out
end

function MapmakerPeople.landingTexts(key, landing, story)
  local words = story.LANDED
  return { [key .. "friendHello"] = words.friend, [key .. "strangerHello"] = words.stranger,
    [key .. "look"] = words.show, [key .. "bye"] = landing.bye }
end

-- `sprite` { id, region }; he is not there while `flag` is set.
function MapmakerPeople.person(id, at, sprite, flag)
  return {
    localId = id, index = id, x = at.x, y = at.y, elevation = 3, graphicsId = sprite.id, graphics = sprite.id,
    region = sprite.region, flag = flag, movementType = STAND[at.facing], movement = "STAY",
    range = at.facing:upper(), rangeX = 0, rangeY = 0, kind = 0, trainerType = 0, trainerRange = 0, sight = 0,
  }
end

function MapmakerPeople.triggers(key, meeting, own)
  local out = {}
  for i, spot in ipairs(meeting.spots) do
    out[i] = { x = spot.x, y = spot.y, elevation = 0, var = own.stage, value = meeting.stage, scriptKey = key .. i }
  end
  return out
end

return MapmakerPeople
