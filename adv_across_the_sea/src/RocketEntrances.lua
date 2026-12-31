-- How JESSIE, JAMES and MEOWTH come in where they are not waiting in sight
-- (`entrance` of RocketTrio.lua): "balloon", they come down in it, or
-- "disguise", JAMES sells something as somebody else until JESSIE calls him.
local folder = (...):gsub("[^.]+$", "")
local MapmakerPeople = require(folder .. "MapmakerPeople")
local RocketTrio = require(folder .. "RocketTrio")
local ScriptRows = require(folder .. "ScriptRows")

local RocketEntrances = {}
RocketEntrances.__index = RocketEntrances

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE, YES_NO = ScriptRows.MESSAGE, ScriptRows.YES_NO
local steps, PERSON = MapmakerPeople.steps, RocketTrio.PERSON
local OFFSTAGE = 0x2F4E -- a flag that no game uses: whoever has it comes in with a scene
RocketEntrances.OFFSTAGE = OFFSTAGE
local NO, NOTICE, POOF = 0, 21, 0x62 -- an answer, SE_PIN, and the mark over a head
local TO_WHITE, FROM_WHITE, BLINK = 3, 2, 24
local BACK = 1 -- the picture of somebody from behind

-- `engine`: Objects; `balloon`: Balloon.lua; `order`: the three, from left to right.
function RocketEntrances.new(engine, balloon, order)
  return setmetatable({ engine = engine, balloon = balloon, order = order }, RocketEntrances)
end

-- Whether somebody is not on the map until the scene.
function RocketEntrances.isAway(meeting, who)
  return meeting.entrance == "balloon" or meeting.entrance == "disguise" and who ~= "james"
end

function RocketEntrances.flagOf(meeting, who)
  return RocketEntrances.isAway(meeting, who) and OFFSTAGE or meeting.hidden
end

-- In a save that is read.
function RocketEntrances.look(store) store.flags[OFFSTAGE] = true end

function RocketEntrances:bringIn(meeting)
  for _, who in ipairs(self.order) do
    if RocketEntrances.isAway(meeting, who) then self.engine.Objects.addObject(PERSON[who]) end
  end
end

-- What the scene's special does; `sprites`: their pictures by name.
function RocketEntrances:run(meeting, sprites, over)
  if meeting.entrance == "balloon" then
    local people = {}
    for i, who in ipairs(self.order) do
      local at = meeting.at[who]
      people[i] = { x = at.x, y = at.y, sprite = sprites[who], frame = meeting.facing == "up" and BACK or 0 }
    end
    return self.balloon:bring(people, function()
      self:bringIn(meeting)
      over()
    end)
  end
  local james = self.engine.Objects.find(PERSON.james)
  james.graphicsId, james.def.graphicsId = sprites.james, sprites.james
  self:bringIn(meeting)
  over()
end

-- He offers it, any answer is wrong, and the disguise is off in a flash.
local function disguise(key, parts)
  local act = { { op = "special", [1] = parts.special }, { op = "waitstate" } }
  return {
    [key .. "seen"] = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, parts.look,
      steps.moves(PERSON.james, { POOF }), steps.wait(PERSON.james), { say(key .. "offer", YES_NO) },
      { when(NO, key .. "no") }, { say(key .. "yes", MESSAGE) }, jump(key .. "caught")),
    [key .. "no"] = join({ say(key .. "no", MESSAGE) }, jump(key .. "caught")),
    [key .. "caught"] = join({ say(key .. "caught", MESSAGE) }, { op = "closemessage" },
      { op = "fadescreen", [1] = TO_WHITE }, act, parts.song, { op = "delay", [1] = BLINK },
      { op = "fadescreen", [1] = FROM_WHITE }, parts.comes, jump(key .. "talk")),
    [key .. "spoken"] = join({ op = "lockall" }, { op = "faceplayer" }, { say(key .. "behind", MESSAGE) },
      { op = "closemessage" }, { op = "releaseall" }, { op = "end" }),
  }
end

-- The scripts that start the scene.  `parts`: `look` (the player turns to
-- them), `song`, `comes` (they step up), `special`.
function RocketEntrances.scripts(key, meeting, parts)
  if meeting.entrance == "disguise" then return disguise(key, parts) end
  return {
    [key .. "seen"] = join({ op = "lockall" }, { op = "playse", [1] = NOTICE }, parts.song, parts.look,
      { op = "special", [1] = parts.special }, { op = "waitstate" }, parts.comes, jump(key .. "talk")),
  }
end

return RocketEntrances
