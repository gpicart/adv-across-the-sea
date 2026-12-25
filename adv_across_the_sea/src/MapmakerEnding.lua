-- The scripts of the mapmaker's last chapter (MapmakerFinale.lua): on the
-- pier, on the deck, and what he gives.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")
local StarterGift = require(folder .. "StarterGift")
local MapmakerPeople = require(folder .. "MapmakerPeople")

local MapmakerEnding = {}

local say, when, jump, join = ScriptRows.say, ScriptRows.when, ScriptRows.jump, ScriptRows.join
local MESSAGE, YES_NO, RESULT = ScriptRows.MESSAGE, ScriptRows.YES_NO, ScriptRows.RESULT
local steps = MapmakerPeople.steps
local NO, LOST = 0, 1
local TO_BLACK = 1
-- What `now` answers on the pier.
MapmakerEnding.FIRST, MapmakerEnding.AGAIN, MapmakerEnding.TIRED, MapmakerEnding.OWED = 0, 1, 2, 3

local CLOSE = { op = "closemessage" }
local WAIT = { op = "waitstate" }
local function special(id) return { op = "special", [1] = id } end
local function dark() return { op = "fadescreen", [1] = TO_BLACK } end
local function over() return join(CLOSE, { op = "releaseall" }, { op = "end" }) end
-- To the next map, which ends the script.
local function leave(id) return join(CLOSE, dark(), special(id), WAIT, { op = "end" }) end

-- `specials`: `now` what he has to say, `sail`, `fight`, `sheet` shows the
-- map, `prize` says which one he gives, `heal`.
function MapmakerEnding.pierScripts(key, own, specials)
  local function one(name) return join({ say(key .. name, MESSAGE) }, over()) end
  local function fought(name)
    return join(steps.rest(key, specials.heal), { say(key .. name, MESSAGE) }, over())
  end
  return {
    [key .. "talk"] = join({ op = "lock" }, { op = "faceplayer" },
      { op = "specialvar", [1] = RESULT, [2] = specials.now }, { when(MapmakerEnding.AGAIN, key .. "rematch") },
      { when(MapmakerEnding.TIRED, key .. "rests") }, { when(MapmakerEnding.OWED, key .. "gives") },
      { say(key .. "ask", YES_NO) }, { when(NO, key .. "stays") }, { say(key .. "aboard", MESSAGE) },
      leave(specials.sail)),
    [key .. "stays"] = one("stay"), [key .. "rests"] = one("tired"), [key .. "ends"] = one("later"),
    [key .. "rematch"] = join({ say(key .. "again", YES_NO) }, { when(NO, key .. "shows") }, CLOSE,
      steps.setVar(own.tired, 1), special(specials.fight), WAIT, { when(LOST, key .. "lost") }, jump(key .. "won")),
    [key .. "won"] = fought("fightWon"), [key .. "lost"] = fought("fightLost"),
    [key .. "shows"] = join({ say(key .. "look", YES_NO) }, { when(NO, key .. "ends") }, CLOSE, dark(),
      special(specials.sheet), WAIT, jump(key .. "ends")),
    [key .. "gives"] = join({ say(key .. "owed", MESSAGE) }, special(specials.prize),
      { op = "call", target = specials.give, [1] = specials.give }, jump(key .. "ends")),
  }
end

-- `him`: his number on the deck; `deck`: MapmakerFinale's.
function MapmakerEnding.deckScripts(key, own, specials, him, deck)
  return {
    [key .. "scene"] = join({ op = "lockall" }, steps.setVar(own.scene, 0),
      steps.moves(him, steps.along(deck.comes)), steps.wait(him), { say(key .. "here", MESSAGE) }, CLOSE,
      jump(key .. "fight")),
    [key .. "fight"] = join(special(specials.fight), WAIT, { when(LOST, key .. "lose") },
      { say(key .. "won", MESSAGE) }, CLOSE, dark(), special(specials.sheet), WAIT, special(specials.heal),
      { say(key .. "done", MESSAGE) }, steps.setVar(own.state, 2), { say(key .. "prize", MESSAGE) },
      special(specials.prize), { op = "call", target = specials.give, [1] = specials.give },
      { say(key .. "bye", MESSAGE) }, leave(specials.back)),
    [key .. "lose"] = join(steps.rest(key, specials.heal), { say(key .. "lost", YES_NO) },
      { when(NO, key .. "returns") }, CLOSE, jump(key .. "fight")),
    [key .. "returns"] = join({ say(key .. "back", MESSAGE) }, leave(specials.back)),
  }
end

-- What `specials.give` calls.
function MapmakerEnding.giving(key, own, names)
  return StarterGift.giving(key, { name = names.ChangePokemonNickname, nameInPc = names.ChangeBoxPokemonNickname },
    { { op = "setflag", [1] = own.gave } })
end

-- His words by script name; `rest` is what he says before a rest.
function MapmakerEnding.texts(key, words, rest)
  local out = { [key .. "rest"] = rest }
  for name, text in pairs(words) do out[key .. name] = text end
  return out
end

return MapmakerEnding
