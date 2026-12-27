-- Devon's two scenes about the POKéNAV, for a START menu that is the POKéPAD:
-- MR. STONE's says where it went, and in the one outside, the scientist adds
-- MATCH CALL to the PHONE in a few words, in place of Emerald's lesson, which
-- has the player open a POKéNAV that is no longer there.  With MENU on
-- CLASSIC both are as they were.  They are found from their maps by the flags
-- they set, never by where they are in a ROM.
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")
local StarterScripts = require(folder .. "StarterScripts")

local NavScenes = {}

local OFFICE, STREET = "EM_RUSTBORO_CITY_DEVON_CORP_3F", "EM_RUSTBORO_CITY"
local IS_PAD = 29120 -- a special of our own, past those of src/StarterScenes.lua
local RESULT, YES = ScriptRows.RESULT, 1
local KEY = "sea:nav:"

NavScenes.WORDS = {
  kept = "It's in your POKéPAD now: its map is\nMAP, and the rest is in CONTESTS.",
  asks = "I've been working on something new\nfor the POKéNAV…\\pAnd it turned out great!\\p"
    .. "{PLAYER}, may I see your POKéPAD?",
  added = "There you go, {PLAYER}!\\p"
    .. "I added a feature named MATCH CALL\nto the PHONE of your POKéPAD.\\p"
    .. "Now you can call people all over\nHOENN. Our PRESIDENT is there, too!",
}

local function indexOf(rows, op, id, from, by)
  local at = from or 1
  while rows[at] do
    if rows[at].op == op and (not id or rows[at][1] == id) then return at end
    at = at + (by or 1)
  end
end

-- The scripts of `map` that set `flag`, each with the place where it does.
local function setting(bundle, map, flag)
  local out = {}
  for name in pairs(StarterScripts.reached(bundle, map)) do
    local rows = bundle.scripts[name]
    local at = indexOf(rows, "setflag", flag)
    if at then out[#out + 1] = { rows = rows, at = at } end
  end
  return out
end

-- Goes to `target` by `op`, "goto_if" or "call_if", with a POKéPAD.
local function whenPad(op, target)
  return { op = "specialvar", [1] = RESULT, [2] = IS_PAD },
    { op = "compare_var_to_value", var = RESULT, value = YES, [1] = RESULT, [2] = YES },
    { op = op, cond = 1, target = target, [1] = 1, [2] = target }
end

local function insert(rows, at, ...)
  for index, row in ipairs({ ... }) do table.insert(rows, at + index - 1, row) end
end

-- Right before the flag: what comes after it stays together for whoever else
-- adds something to this scene.
function NavScenes.tellWhere(bundle, flag)
  local scenes = setting(bundle, OFFICE, flag)
  for _, scene in ipairs(scenes) do insert(scene.rows, scene.at, whenPad("call_if", KEY .. "kept")) end
  return #scenes
end

-- The scientist's scene from his first words on, with ours, and with no
-- lesson: from the end of his second ones to the end of the POKéNAV's screen.
local function shortened(rows, from, second, lesson, added)
  local out = {}
  for at = from, #rows do
    if at <= second + 2 or at > lesson then out[#out + 1] = rows[at] end -- + 2: his words, and their box closed
    if at == lesson then out[#out + 1] = { op = "setflag", flag = added, [1] = added } end
  end
  out[1] = ScriptRows.say(KEY .. "asks", ScriptRows.MESSAGE)
  out[second - from + 1] = ScriptRows.say(KEY .. "added", ScriptRows.MESSAGE)
  return out
end

-- `numbers`: `has` and `added`, the flags of MATCH CALL, and `lesson`, the
-- special that opens the POKéNAV.
function NavScenes.shorten(bundle, numbers)
  local count = 0
  for _, scene in ipairs(setting(bundle, STREET, numbers.has)) do
    local rows = scene.rows
    local from, second = indexOf(rows, "loadword", nil, scene.at, -1), indexOf(rows, "loadword", nil, scene.at)
    local lesson = indexOf(rows, "special", numbers.lesson, scene.at)
    if from and second and lesson then
      local wait = lesson + 1 -- the "waitstate" of that screen
      rawset(bundle.scripts, KEY .. "added", shortened(rows, from, second, wait, numbers.added))
      insert(rows, from, whenPad("goto_if", KEY .. "added"))
      count = count + 1
    end
  end
  return count
end

-- When the game is ready.  `names`: Emerald's flags and specials by name;
-- `isPad()`: whether START's menu is the POKéPAD.
function NavScenes.install(engine, bundle, names, isPad)
  engine.Natives.ALLOW["special:" .. IS_PAD] = function() return false, isPad() and YES or 0 end
  for name, words in pairs(NavScenes.WORDS) do bundle.text[KEY .. name] = engine.TextIR.fromAscii(words) end
  rawset(bundle.scripts, KEY .. "kept",
    ScriptRows.join({ ScriptRows.say(KEY .. "kept", ScriptRows.MESSAGE) }, { op = "return" }))
  NavScenes.tellWhere(bundle, names.flags.FLAG_SYS_POKENAV_GET)
  NavScenes.shorten(bundle, { has = names.flags.FLAG_HAS_MATCH_CALL,
    added = names.flags.FLAG_ADDED_MATCH_CALL_TO_POKENAV, lesson = names.specials.OpenPokenavForTutorial })
end

return NavScenes
