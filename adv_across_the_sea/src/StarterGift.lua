-- The first POKéMON of a region whose opening is not played: the player says
-- which on the screen, gets it, and may give it a name.  It goes to the PC
-- when the party is full.
local StarterGift = {}

local MESSAGE, YES_NO = 4, 5 -- Emerald's standard scripts
local EQUAL, TO_BLACK = 1, 1
local NO, IN_PC, NO_ROOM = 0, 1, 2 -- answers of the question and of givemon
local RESULT, SLOT = 0x800D, 0x8004
local FANFARE = 370 -- MUS_OBTAIN_ITEM
StarterGift.SPECIES = 0x4001 -- a variable that lasts until the map is left
StarterGift.LEVEL = 5

local TEXTS = {
  got = "{PLAYER} received\n{STR_VAR_1}!",
  name = "Do you want to give a nickname to\nthis {STR_VAR_1}?",
  moved = "Your party is full, so\n{STR_VAR_1} went to the PC.",
  full = "There's no room left for it, not\neven in the PC!",
}

local function say(key, std)
  return { op = "loadword", dest = 0, value = key, [1] = 0, [2] = key }, { op = "callstd", std = std, [1] = std }
end

local function when(value, target)
  return { op = "compare_var_to_value", var = RESULT, value = value, [1] = RESULT, [2] = value },
    { op = "goto_if", cond = EQUAL, target = target, [1] = EQUAL, [2] = target }
end

local function join(...)
  local out = {}
  for _, row in ipairs({ ... }) do
    for _, one in ipairs(row.op and { row } or row) do out[#out + 1] = one end
  end
  return out
end

-- The question about its name, and the screen `special` opens to write it.
local function naming(key, special)
  return join({ say(key .. "name", YES_NO) }, { when(NO, key .. "end") }, { op = "getpartysize" },
    { op = "subvar", [1] = RESULT, [2] = 1 }, { op = "copyvar", [1] = SLOT, [2] = RESULT },
    { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = special }, { op = "waitstate" }, { op = "return" })
end

-- `key` starts the names of the scripts, and is the first one's; `specials`:
-- `choose` leaves the species in SPECIES, `name` and `nameInPc` are the
-- game's screens to name what was just given.
function StarterGift.scripts(key, specials)
  local got = join({ op = "playfanfare", [1] = FANFARE }, { say(key .. "got", MESSAGE) }, { op = "waitfanfare" })
  return {
    [key] = join({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
      { op = "special", [1] = specials.choose }, { op = "waitstate" },
      { op = "bufferspeciesname", [1] = 0, [2] = StarterGift.SPECIES },
      { op = "givemon", [1] = StarterGift.SPECIES, [2] = StarterGift.LEVEL, [3] = 0, [4] = 0, [5] = 0, [6] = 0 },
      { when(IN_PC, key .. "pc") }, { when(NO_ROOM, key .. "none") }, got, naming(key, specials.name)),
    [key .. "pc"] = join(got, { say(key .. "moved", MESSAGE) }, { say(key .. "name", YES_NO) },
      { when(NO, key .. "end") }, { op = "fadescreen", [1] = TO_BLACK }, { op = "special", [1] = specials.nameInPc },
      { op = "waitstate" }, { op = "return" }),
    [key .. "none"] = join({ say(key .. "full", MESSAGE) }, { op = "return" }),
    [key .. "end"] = { { op = "return" } },
  }
end

function StarterGift.texts(key)
  local out = {}
  for name, text in pairs(TEXTS) do out[key .. name] = text end
  return out
end

return StarterGift
