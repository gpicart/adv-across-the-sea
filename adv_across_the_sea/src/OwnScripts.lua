-- What people do and say in a region written here, from short steps to the
-- rows the engine runs.  A step is { "<name>", ... }:
--
--   say       a text
--   ask       a text; then the steps of `yes` or of `no`
--   ifSet     a flag; then `yes` or `no`
--   ifIs      a variable and a value; then `yes` or `no`
--   ifGirl    who is being played; then `yes` or `no`
--   set       a flag           clear    a flag           var  one, its value
--   walk      who ("player", or a person of the map), and then, one by one:
--             a way, "look <way>", "!" or "wait"
--   appear    a person who was hidden by a flag of theirs, and back: leave
--   fight     a battle of the region; then the steps of `won` or of `lost`
--   starter   "grass", "fire" or "water": the player gets it
--   item      one, by the engine's name
--   rest      the POKéMON are healed in the dark
--   heal      they are, with the machine's song
--   song      by the engine's name; without one, back to the map's
--   sound     by the engine's name
--   stop      ends here
local folder = (...):gsub("[^.]+$", "")
local ScriptRows = require(folder .. "ScriptRows")

local OwnScripts = {}
OwnScripts.__index = OwnScripts

local MESSAGE, SIGN, YES_NO, OBTAIN = ScriptRows.MESSAGE, 3, ScriptRows.YES_NO, 0
local ITEM, COUNT = 0x8000, 0x8001 -- what the standard script of a found item reads
local EQUAL, YES, GIRL = 1, 1, 1
local PLAYER, STOP = 0xFF, 0xFE
local TO_BLACK, FROM_BLACK, REST, HEALED = 1, 0, 40, 368 -- MUS_HEAL
local LOOK = { down = 0, up = 1, left = 2, right = 3 }
local STEP, SURPRISE, WAIT = 0x10, 0x62, 0x1C
local LOST = 1

-- `names`: flags, vars, fights (specials by name), items, songs and specials,
-- by name; `gives(kind)`: the rows that give the first POKéMON.  `out`: where
-- `scripts` and `texts` are written.
function OwnScripts.new(names, out)
  return setmetatable({ names = names, out = out }, OwnScripts)
end

local function named(list, name) return assert(list[name], name) end

function OwnScripts:add(...)
  for _, row in ipairs({ ... }) do self.rows[#self.rows + 1] = row end
end

function OwnScripts:text(words)
  self.count = self.count + 1
  local key = self.key .. ":" .. self.count
  self.out.texts[key] = words
  return key
end

-- A script that goes on in another one, whose rows are written from now on.
function OwnScripts:begin(key)
  self.rows = {}
  self.out.scripts[key] = self.rows
end

-- `yes` when the last comparison is `equal`, and `no` when it is not.
function OwnScripts:branch(step)
  self.count = self.count + 1
  local key = self.key .. ":" .. self.count
  self:add({ op = "goto_if", cond = EQUAL, target = key .. "yes", [1] = EQUAL, [2] = key .. "yes" })
  self:steps(step.no or {})
  self:add(ScriptRows.jump(key .. "after"))
  self:begin(key .. "yes")
  self:steps(step.yes or {})
  self:add(ScriptRows.jump(key .. "after"))
  self:begin(key .. "after")
end

function OwnScripts:compare(var, value)
  self:add({ op = "compare_var_to_value", var = var, value = value, [1] = var, [2] = value })
end

local STEPS = {}

function STEPS:say(step) self:add(ScriptRows.say(self:text(step[2]), MESSAGE)) end

function STEPS:ask(step)
  self:add(ScriptRows.say(self:text(step[2]), YES_NO))
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:ifSet(step)
  self:add({ op = "checkflag", [1] = named(self.names.flags, step[2]) })
  self:branch(step)
end

function STEPS:ifIs(step)
  self:compare(named(self.names.vars, step[2]), step[3])
  self:branch(step)
end

function STEPS:ifGirl(step)
  self:add({ op = "checkplayergender" })
  self:compare(ScriptRows.RESULT, GIRL)
  self:branch(step)
end

function STEPS:set(step) self:add({ op = "setflag", [1] = named(self.names.flags, step[2]) }) end
function STEPS:clear(step) self:add({ op = "clearflag", [1] = named(self.names.flags, step[2]) }) end

function STEPS:var(step)
  self:add({ op = "setvar", [1] = named(self.names.vars, step[2]), [2] = step[3] })
end

function OwnScripts:who(name)
  return name == "player" and PLAYER or named(self.people, name)
end

local function movement(word)
  local look = word:match("^look (%a+)$")
  if look then return LOOK[look] end
  return word == "!" and SURPRISE or word == "wait" and WAIT or STEP + assert(LOOK[word], word)
end

function STEPS:walk(step)
  local id, bytes = self:who(step[2]), {}
  for i = 3, #step do bytes[#bytes + 1] = movement(step[i]) end
  bytes[#bytes + 1] = STOP
  self:add({ op = "closemessage" }, { op = "applymovement", localId = id, movement = bytes, [1] = id, [2] = bytes },
    { op = "waitmovement", [1] = id })
end

function STEPS:appear(step) self:add({ op = "addobject", [1] = self:who(step[2]) }) end
function STEPS:leave(step) self:add({ op = "removeobject", [1] = self:who(step[2]) }) end

function STEPS:fight(step)
  self:add({ op = "closemessage" }, { op = "special", [1] = named(self.names.fights, step[2]) }, { op = "waitstate" })
  self:compare(ScriptRows.RESULT, LOST)
  self:branch({ yes = step.lost, no = step.won })
end

function STEPS:starter(step)
  for _, row in ipairs(self.names.gives(step[2])) do self:add(row) end
end

function STEPS:item(step)
  self:add({ op = "setorcopyvar", [1] = ITEM, [2] = named(self.names.items, step[2]) },
    { op = "setorcopyvar", [1] = COUNT, [2] = step[3] or 1 }, { op = "callstd", std = OBTAIN, [1] = OBTAIN })
end

function STEPS:rest()
  self:add({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK }, { op = "playfanfare", [1] = HEALED },
    { op = "waitfanfare" }, { op = "special", [1] = self.names.specials.HealPlayerParty },
    { op = "delay", [1] = REST }, { op = "fadescreen", [1] = FROM_BLACK })
end

function STEPS:heal()
  self:add({ op = "closemessage" }, { op = "playfanfare", [1] = HEALED }, { op = "waitfanfare" },
    { op = "special", [1] = self.names.specials.HealPlayerParty })
end

function STEPS:song(step)
  local song = step[2] and named(self.names.songs, step[2])
  self:add(song and { op = "playbgm", [1] = song, [2] = 0 } or { op = "fadedefaultbgm" })
end

function STEPS:sound(step) self:add({ op = "playse", [1] = named(self.names.songs, step[2]) }) end

function STEPS:stop() self:add({ op = "releaseall" }, { op = "end" }) end

function OwnScripts:steps(steps)
  for _, step in ipairs(steps) do named(STEPS, step[1])(self, step) end
end

-- Writes a script and gives its key.  `people`: numbers by name of those of
-- the map.  `first`: the rows it begins with.
function OwnScripts:write(key, people, first, steps)
  self.key, self.people, self.count = key, people, 0
  self:begin(key)
  self:add(unpack(first))
  self:steps(steps)
  self:add({ op = "closemessage" }, { op = "releaseall" }, { op = "end" })
  return key
end

-- What somebody does when they are talked to, and what happens by itself.
function OwnScripts:talk(key, people, steps)
  return self:write(key, people, { { op = "lockall" }, { op = "faceplayer" } }, steps)
end

function OwnScripts:scene(key, people, steps)
  return self:write(key, people, { { op = "lockall" } }, steps)
end

-- A sign: one text, or steps.
function OwnScripts:sign(key, people, what)
  if type(what) == "table" then return self:scene(key, people, what) end
  self.key, self.count = key, 0
  self:begin(key)
  self:add(ScriptRows.say(self:text(what), SIGN))
  self:add({ op = "end" })
  return key
end

return OwnScripts
