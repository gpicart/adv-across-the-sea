-- The games' own scripts of the first POKéMON, changed so that it can be of
-- any trio: the balls on Professor Oak's table, and those who name it.  The
-- scripts are found from the people of a map, never by where they are in a
-- ROM, so FireRed and LeafGreen are the same.
local StarterScripts = {}

local FADE_OUT, SAY, EQUAL = 1, 4, 1
local RESULT = 0x800D
-- In the scripts of the balls (pokefirered/data/maps/PalletTown_ProfessorOaksLab
-- /scripts.inc): what each one holds, and what the rival takes then.
local BALL, RIVALS = 0x4002, 0x4003

local function special(id) return { op = "special", [1] = id, id = id } end

local function compare(var, value)
  return { op = "compare_var_to_value", [1] = var, [2] = value, var = var, value = value }
end

local function call(key) return { op = "call", [1] = key, target = key } end

local function callIfEqual(key) return { op = "call_if", [1] = EQUAL, [2] = key, cond = EQUAL, target = key } end

-- Every script that the people and the scenes of a map lead to.
function StarterScripts.reached(bundle, mapId)
  local seen, waiting = {}, {}
  local function add(value)
    if type(value) == "table" then
      for _, inner in pairs(value) do add(inner) end
    elseif type(value) == "string" and not seen[value] and type(rawget(bundle.scripts, value)) == "table" then
      seen[value] = true
      waiting[#waiting + 1] = value
    end
  end
  add(bundle.events[mapId])
  while #waiting > 0 do add(bundle.scripts[table.remove(waiting)]) end
  return seen
end

-- The text with the first of `names` in it told by the script instead; nil
-- when it has none.
function StarterScripts.unnamed(text, names)
  local out, found = {}, false
  for _, part in ipairs(text) do
    local rest = part.t == "text" and part.s
    for _, name in ipairs(rest and names or {}) do
      local from, to = rest:find(name, 1, true)
      if from then
        found = true
        out[#out + 1] = { t = "text", s = rest:sub(1, from - 1) }
        out[#out + 1] = { t = "strvar", n = 1 }
        rest = rest:sub(to + 1)
        break
      end
    end
    out[#out + 1] = rest and { t = "text", s = rest } or part
  end
  return found and out or nil
end

local function insert(rows, at, ...)
  for i, row in ipairs({ ... }) do table.insert(rows, at + i - 1, row) end
end

-- Whoever names one of `names` names the player's instead: `buffer` is the
-- step that has it told.
function StarterScripts.rename(bundle, reached, names, buffer)
  for key in pairs(reached) do
    local rows = bundle.scripts[key]
    for i = #rows, 1, -1 do
      local text = rows[i].op == "loadword" and bundle.text[rows[i].value]
      local unnamed = type(text) == "table" and StarterScripts.unnamed(text, names)
      if unnamed then
        bundle.text[rows[i].value] = unnamed
        insert(rows, i, buffer)
      end
    end
  end
end

-- Each ball holds what `ball`, a special, puts in it.
function StarterScripts.fillBalls(bundle, reached, ball)
  local found = 0
  for key in pairs(reached) do
    local rows = bundle.scripts[key]
    for i = #rows, 2, -1 do
      if rows[i].op == "setvar" and rows[i][1] == RIVALS and rows[i - 1].op == "setvar" and rows[i - 1][1] == BALL then
        insert(rows, i + 1, special(ball))
        found = found + 1
      end
    end
  end
  return found
end

local function text(...)
  local out = {}
  for _, part in ipairs({ ... }) do out[#out + 1] = type(part) == "string" and { t = "text", s = part } or part end
  out[#out + 1] = { t = "eos" }
  return out
end

local LINE, PAGE, RIVAL = { t = "nl" }, { t = "para" }, { t = "rival" }

-- What Oak says of a trio that is not his region's.
local GIFTS = {
  johto = text("OAK: These three come from JOHTO.", LINE, "PROF. ELM sent them to me.", PAGE,
    RIVAL, ", yours will be one", LINE, "from KANTO, as you asked."),
  hoenn = text("OAK: These three come from HOENN.", LINE, "PROF. BIRCH sent them to me.", PAGE,
    RIVAL, ", yours will be one", LINE, "from KANTO, as you asked."),
}

-- `prefix` begins the names of the scripts beside this one.
local function addGift(bundle, prefix, trio)
  local key, say = prefix .. "starters:" .. trio, prefix .. SAY
  bundle.text[key] = GIFTS[trio]
  rawset(bundle.scripts, key, {
    { op = "loadword", [1] = 0, [2] = key, dest = 0, value = key }, { op = "callstd", [1] = say, std = say },
    { op = "return" },
  })
  return key
end

-- The script that asks for the trio: `ask` is the special that opens the
-- screen and leaves which one of `trios` was chosen.  Its name.
function StarterScripts.addAsking(bundle, prefix, trios, ask)
  local key = prefix .. "starters"
  local rows = { { op = "closemessage" }, { op = "fadescreen", [1] = FADE_OUT }, special(ask), { op = "waitstate" } }
  for number, trio in ipairs(trios) do
    if GIFTS[trio.id] then
      insert(rows, #rows + 1, compare(RESULT, number), callIfEqual(addGift(bundle, prefix, trio.id)))
    end
  end
  rows[#rows + 1] = { op = "return" }
  rawset(bundle.scripts, key, rows)
  return key
end

-- Oak asks before the player may take a ball: `scene` { var, value } is what
-- his script writes then.
function StarterScripts.askInScene(bundle, reached, scene, asking)
  for key in pairs(reached) do
    local rows = bundle.scripts[key]
    for i, row in ipairs(rows) do
      if row.op == "setvar" and row[1] == scene.var and row[2] == scene.value then
        insert(rows, i, call(asking))
        return true
      end
    end
  end
  return false
end

-- And again whenever he is talked to until one is taken.
function StarterScripts.askAgain(bundle, giver, scene, asking)
  local rows = bundle.scripts[giver]
  for i = #rows, 1, -1 do
    if rows[i].op == "release" then
      insert(rows, i, compare(scene.var, scene.value), callIfEqual(asking))
      return true
    end
  end
  return false
end

return StarterScripts
