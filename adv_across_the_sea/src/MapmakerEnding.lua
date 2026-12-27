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
local HAS, NONE_LEFT = 1, 0
local OBTAIN = 0 -- Emerald's standard script
local ITEM, AMOUNT = 0x8000, 0x8001 -- what OBTAIN gives
local TO_BLACK = 1
-- What `now` answers on the pier.
MapmakerEnding.FIRST, MapmakerEnding.AGAIN, MapmakerEnding.TIRED, MapmakerEnding.OWED = 0, 1, 2, 3
MapmakerEnding.MORE = 4

local CLOSE = { op = "closemessage" }
local WAIT = { op = "waitstate" }
local function special(id) return { op = "special", [1] = id } end
local function dark() return { op = "fadescreen", [1] = TO_BLACK } end
-- His song is over too, and the map's comes back.
local function over() return join(CLOSE, { op = "fadedefaultbgm" }, { op = "releaseall" }, { op = "end" }) end
-- To the next map, which ends the script.
local function leave(id) return join(CLOSE, dark(), special(id), WAIT, { op = "end" }) end

local function call(target) return { op = "call", target = target, [1] = target } end

-- `specials`: `now` what he has to say, `sail`, `fight`, `sheet` shows the
-- map, `owes` whether he still has the prize, `prize` says which one it is,
-- `heal`; `give` and `map` are the scripts that give.  `done`: MapmakerFinale's;
-- past 2 he can add a region to a map that he gave before.
function MapmakerEnding.pierScripts(key, own, specials, done)
  local function one(name) return join({ say(key .. name, MESSAGE) }, over()) end
  local function fought(name)
    return join(steps.rest(key, specials.heal), { say(key .. name, MESSAGE) }, over())
  end
  local out = {
    [key .. "talk"] = join({ op = "lock" }, { op = "faceplayer" }, steps.SONG,
      { op = "specialvar", [1] = RESULT, [2] = specials.now }, { when(MapmakerEnding.AGAIN, key .. "rematch") },
      { when(MapmakerEnding.TIRED, key .. "rests") }, { when(MapmakerEnding.OWED, key .. "gives") },
      done > 2 and { when(MapmakerEnding.MORE, key .. "adds") } or {},
      { say(key .. "ask", YES_NO) }, { when(NO, key .. "stays") }, { say(key .. "aboard", MESSAGE) },
      leave(specials.sail)),
    [key .. "stays"] = one("stay"), [key .. "rests"] = one("tired"), [key .. "ends"] = one("later"),
    [key .. "rematch"] = join({ say(key .. "again", YES_NO) }, { when(NO, key .. "ends") }, CLOSE,
      steps.setVar(own.tired, 1), special(specials.fight), WAIT, { when(LOST, key .. "lost") }, jump(key .. "won")),
    [key .. "won"] = fought("fightWon"), [key .. "lost"] = fought("fightLost"),
    [key .. "gives"] = join({ say(key .. "owed", MESSAGE) }, call(specials.map),
      { op = "specialvar", [1] = RESULT, [2] = specials.owes }, { when(NONE_LEFT, key .. "ends") },
      special(specials.prize), call(specials.give), jump(key .. "ends")),
  }
  if done > 2 then
    out[key .. "adds"] = join({ say(key .. "more", MESSAGE) }, CLOSE, dark(), steps.setVar(own.state, done),
      special(specials.sheet), WAIT, { say(key .. "added", MESSAGE) }, over())
  end
  return out
end

-- `finale`: MapmakerFinale's.
function MapmakerEnding.deckScripts(key, own, specials, finale)
  local him, deck, done = finale.person, finale.deck, finale.done
  return {
    [key .. "scene"] = join({ op = "lockall" }, steps.SONG, steps.setVar(own.scene, 0),
      steps.moves(him, steps.along(deck.comes)), steps.wait(him), { say(key .. "here", MESSAGE) }, CLOSE,
      jump(key .. "fight")),
    [key .. "fight"] = join(special(specials.fight), WAIT, { when(LOST, key .. "lose") },
      { say(key .. "won", MESSAGE) }, CLOSE, dark(), special(specials.sheet), WAIT, special(specials.heal),
      { say(key .. "done", MESSAGE) }, steps.setVar(own.state, done), call(specials.map),
      { say(key .. "prize", MESSAGE) }, special(specials.prize), call(specials.give),
      { say(key .. "bye", MESSAGE) }, leave(specials.back)),
    [key .. "lose"] = join(steps.rest(key, specials.heal), { say(key .. "lost", YES_NO) },
      { when(NO, key .. "returns") }, CLOSE, jump(key .. "fight")),
    [key .. "returns"] = join({ say(key .. "back", MESSAGE) }, leave(specials.back)),
  }
end

-- What `specials.map` calls: the map, unless the player has it.
function MapmakerEnding.mapScripts(key, item)
  return {
    [key .. "map"] = join({ op = "checkitem", [1] = item, [2] = 1 }, { when(HAS, key .. "end") },
      { say(key .. "map", MESSAGE) }, { op = "setorcopyvar", [1] = ITEM, [2] = item },
      { op = "setorcopyvar", [1] = AMOUNT, [2] = 1 }, { op = "callstd", std = OBTAIN, [1] = OBTAIN },
      { op = "checkitem", [1] = item, [2] = 1 }, { when(HAS, key .. "end") }, { say(key .. "mapFull", MESSAGE) },
      { op = "return" }),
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
