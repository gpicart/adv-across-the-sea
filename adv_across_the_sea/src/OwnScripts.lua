-- What people do and say in a region written here, from short steps to the
-- rows the engine runs.  A step is { "<name>", ... }:
--
--   say       a text
--   ask       a text; then the steps of `yes` or of `no`
--   ifSet     a flag; then `yes` or `no`
--   ifIs      a variable and a value; then `yes` or `no`
--   ifFacing  a way, that of the player when the talk began; then `yes` or `no`
--   ifAt      a person of the map and a cell; whether they stand there, then `yes`
--             or `no`
--   ifLyra    whether the player is Lyra; then `yes` or `no`
--   ifDay     a day of the week, as "tuesday"; then `yes` or `no`
--   ifFond    how fond the first POKéMON is at least; then `yes` or `no`
--   call      one of the region's own specials by its name, and a number for
--             it; then `cases`, the steps of each answer from 1 on, or `no`
--   screen    as `call`, for one that opens a screen of its own
--   await     as `call`, for one that takes its time
--   set       a flag           clear    a flag           var  one, its value
--   more      a variable: one more than it was
--   walk      who ("player", or a person of the map), and then, one by one:
--             a way, "look <way>", "!" or "wait"; faster, "run <way>", over a
--             cell, "leap <way>", and in the same one, "hop <way>"
--   faces     who was talked to looks at the player again
--   follow    who, the way to where they stand, and then their own ways: the
--             player goes behind them, a step later
--   together  two people of the map, and the ways that both walk at a time
--   place     a person of the map, and the cell where they are from now on
--   appear    a person who was hidden by a flag of theirs, and back: leave;
--             the player can leave too, by a door before `go`
--   go        to a map of the region: its name and the cell; the last step,
--             since what happens there is a scene of its own
--   drop      to the floor below, by a hole, as `go` (src/HoleDrop.lua)
--   fight     a battle of the region; then the steps of `won`.  Who loses it
--             wakes up at a CENTER, and it all waits for them as it was; if
--             the battle `goesOn`, the steps of `lost` and those after it
--   trio      the screen that asks for the region of the three on the table;
--             then the steps of each one, by its name: `kanto`, `johto`...
--   starter   "grass", "fire" or "water": the player gets the one of that ball
--   item      one, by the engine's name, and how many; then `yes`, or `no`
--             without room
--   decor     decorations, by Emerald's names: they go to the PC
--   gift      what a special said, as many as it said; then `yes`, or `no`
--             without room
--   menu      the special that writes the list to choose from: the answer is
--             the line, from 0.  It begins at the first one, or at another
--   choose    one of the story's `lists`; then the steps of the line, among its
--             `cases`, or `no`
--   loop      the steps after it, until they go somewhere else than `again`
--   again     back to the first of the loop's, and the last step
--   ifItem    one, by the engine's name, in the bag; then `yes` or `no`
--   take      one of them leaves the bag
--   mon       a species and a level: a POKéMON; then `yes`, or `no` without room
--   party     one of the player's POKéMON is chosen
--   swap      it leaves, and another one comes (src/JohtoTrades.lua)
--   wild      a species and a level: a battle with it, and what comes after
--             when the player did not lose; `shiny`, of the other colour
--   meet      two of the region's own specials and a number for them, for a
--             POKéMON that is not always the same: the first says its species,
--             for the cry, and the second brings it out; a battle, as `wild`
--   outcome   how that battle ended, as the engine counts it; then an
--   ifAnswer  a number; then `yes` or `no`
--   ifMoney   at least so much; then `yes` or `no`
--   pay       so much, or all there is
--   ifCoins   at least so many of the GAME CORNER's; then `yes` or `no`
--   coins     so many more, or fewer with a minus
--   purse     the steps after it, with how many there are in sight
--   wallet    the steps after it, with how much money there is in sight
--   slots     a machine to play at, by how lucky it is, from 0 to 5
--   got       a text, with the song of something that matters, or another
--   egg       an EGG, by the species in it, or `odd` for one that nobody knows
--             (src/OddEgg.lua); then `yes`, or `no` without room
--   fruit     the variable of a tree and what grows on it: one a day
--   shop      a list of the region's (its story's `marts`)
--   sell      the same, without a word before or after
--   pokedex   the player has one from now on
--   rest      the POKéMON are healed in the dark
--   heal      they are, with the machine's song
--   dark      the steps after it, while nothing is seen
--   song      by the engine's name; without one, back to the map's
--   silence   no song, until the next one
--   sound     by the engine's name, or one of ours (src/OwnSounds.lua)
--   ride      the MAGNET TRAIN to a region, by its name (src/TrainRide.lua); the
--             last step, as `go`
--   theirs    a map across the sea and a number: what that person does by
--             themselves; the last step, too
--   cry       that of a species; "weak" after it, of one that is ill
--   watch     a scene drawn by us, by its special's name, and the people of the
--             map who are in it
--   enter     a door of the map, by its cell, and who goes in by it: they are
--             before it, and are gone
--   gates     what closes the ways of the map is put as its flags say now
--             (src/RoomGates.lua)
--   stop      ends here
--
-- A flag that is not the region's is the engine's, by its name.
local folder = (...):gsub("[^.]+$", "")
local OwnSounds = require(folder .. "OwnSounds")
local RoomGates = require(folder .. "RoomGates")
local ScriptRows = require(folder .. "ScriptRows")
local Starters = require(folder .. "Starters")

local OwnScripts = {}
OwnScripts.__index = OwnScripts

local MESSAGE, SIGN, YES_NO, OBTAIN, FIND = ScriptRows.MESSAGE, 3, ScriptRows.YES_NO, 0, 1
local ITEM, COUNT = 0x8000, 0x8001 -- what the standard script of a found item reads
local AT_LEAST = 4
local EQUAL, YES = 1, 1
local PLAYER, STOP = 0xFF, 0xFE
local TO_BLACK, FROM_BLACK, REST = 1, 0, 40
local ARGUMENT = 0x8004 -- what a special is asked about: which tree, or which place
OwnScripts.ARGUMENT = ARGUMENT
-- What a special leaves to be given, how many of it, and which of the
-- region's lists it writes.
OwnScripts.GIFT, OwnScripts.GIFTS, OwnScripts.MENU = 0x8005, 0x8006, 1
OwnScripts.RIDES = { kanto = 1, johto = 2 } -- where the train goes
local DAYS = { sunday = 1, monday = 2, tuesday = 3, wednesday = 4, thursday = 5, friday = 6, saturday = 7 }
local FACING, FACES = 0x800C, { down = 1, up = 2, left = 3, right = 4 } -- VAR_FACING, DIR_
local LOOK = { down = 0, up = 1, left = 2, right = 3 }
local STEP, SURPRISE, WAIT = 0x10, 0x62, 0x1C
local MOVES = { look = 0, run = 0x1D, leap = 0x14, hop = 0x52 }
local LOST, NO_ROOM = 1, 2
local NO_WARP = 0xFF
local CRIES = { plain = 0, weak = 11 } -- CRY_MODE_
local ALL_MONEY = 999999
-- The kinds of battle that a script follows: with the song of who meets the
-- player, and in silence, as the GYMs' LEADERs in the games.
local GOES_ON, GOES_ON_SILENT = 2, 1
local DOUBLE = 4 -- and the one for two POKéMON at a time
local PURSE_X, PURSE_Y = 20, 1 -- where the coins are seen, in tiles
local AGAIN = 5 -- and that of somebody who was beaten and wants another

-- `names`: flags, vars, fights (specials by name), trainers, items, songs,
-- marts, the engine's specials, and `own` ones (src/OwnCalendar.lua), by name;
-- `takesBack(fight, flag, was)`: how a flag was before the script of a battle;
-- `comesBack(fight)`: whether they fight again (src/PhoneTrainers.lua);
-- `gives(kind)`: the rows that give the first POKéMON.  `out`: where `scripts`,
-- `texts` and `elsewhere`, those with other words, are written.
function OwnScripts.new(names, out)
  return setmetatable({ names = names, out = out }, OwnScripts)
end

local function named(list, name) return assert(list[name], name) end

function OwnScripts:add(...)
  for _, row in ipairs({ ... }) do self.rows[#self.rows + 1] = row end
end

-- `elsewhere`: what it says to who is not from the region (src/Mothers.lua).
function OwnScripts:text(words, elsewhere)
  self.count = self.count + 1
  local key = self.key .. ":" .. self.count
  self.out.texts[key] = words
  if elsewhere then self.out.elsewhere[key] = elsewhere end
  return key
end

-- A script that goes on in another one, whose rows are written from now on.
function OwnScripts:begin(key)
  self.rows = {}
  self.out.scripts[key] = self.rows
end

-- `yes` when the last comparison is `equal`, or what `cond` says, and `no`
-- when it is not.
function OwnScripts:branch(step, cond)
  self.count = self.count + 1
  local key = self.key .. ":" .. self.count
  self:add({ op = "goto_if", cond = cond or EQUAL, target = key .. "yes", [1] = cond or EQUAL, [2] = key .. "yes" })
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

local function message(key) return { op = "message", ptr = key, [1] = key }, { op = "waitmessage" } end

-- Stays while what comes next opens over it.
function STEPS:tell(step) self:add(message(self:text(step[2]))) end

function STEPS:say(step) self:add(ScriptRows.say(self:text(step[2], step.elsewhere), MESSAGE)) end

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

function STEPS:ifFacing(step)
  self:compare(FACING, named(FACES, step[2]))
  self:branch(step)
end

function STEPS:ifAt(step)
  self:add({ op = "setvar", [1] = ARGUMENT, [2] = self:who(step[2]) },
    { op = "setvar", [1] = OwnScripts.GIFT, [2] = step[3] }, { op = "setvar", [1] = OwnScripts.GIFTS, [2] = step[4] },
    { op = "special", [1] = self.names.own.standsAt })
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:ifLyra(step)
  self:add({ op = "special", [1] = self.names.own.playsLyra })
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:ifDay(step)
  self:add({ op = "special", [1] = self.names.own.weekday })
  self:compare(ScriptRows.RESULT, named(DAYS, step[2]))
  self:branch(step)
end

function STEPS:ifFond(step)
  self:add({ op = "special", [1] = self.names.own.fondness })
  self:compare(ScriptRows.RESULT, step[2])
  self:branch(step, AT_LEAST)
end

-- A flag that the script changes: `was`, how it found it.
function OwnScripts:touch(name, was)
  local flag = named(self.names.flags, name)
  if self.changed[flag] == nil then self.changed[flag] = was end
end

function STEPS:set(step)
  self:add({ op = "setflag", [1] = named(self.names.flags, step[2]) })
  self:touch(step[2], false)
end

function STEPS:clear(step)
  self:add({ op = "clearflag", [1] = named(self.names.flags, step[2]) })
  self:touch(step[2], true)
end

function STEPS:var(step)
  self:add({ op = "setvar", [1] = named(self.names.vars, step[2]), [2] = step[3] })
end

function STEPS:more(step)
  self:add({ op = "addvar", [1] = named(self.names.vars, step[2]), [2] = 1 })
end

function OwnScripts:who(name)
  return name == "player" and PLAYER or named(self.people, name)
end

local function movement(word)
  local move, way = word:match("^(%a+) (%a+)$")
  if move then return named(MOVES, move) + named(LOOK, way) end
  return word == "!" and SURPRISE or word == "wait" and WAIT or STEP + assert(LOOK[word], word)
end

local function movements(step, first)
  local bytes = {}
  for i = first, #step do bytes[#bytes + 1] = movement(step[i]) end
  bytes[#bytes + 1] = STOP
  return bytes
end

function OwnScripts:move(id, bytes)
  self:add({ op = "applymovement", localId = id, movement = bytes, [1] = id, [2] = bytes })
end

function STEPS:walk(step)
  local id = self:who(step[2])
  self:add({ op = "closemessage" })
  self:move(id, movements(step, 3))
  self:add({ op = "waitmovement", [1] = id })
end

function STEPS:faces() self:add({ op = "faceplayer" }) end

function STEPS:follow(step)
  local id, behind = self:who(step[2]), movements(step, 3)
  table.remove(behind, #behind - 1)
  self:add({ op = "closemessage" })
  self:move(id, movements(step, 4))
  self:move(PLAYER, behind)
  self:add({ op = "waitmovement", [1] = id }, { op = "waitmovement", [1] = PLAYER })
end

function STEPS:together(step)
  local first, second = self:who(step[2]), self:who(step[3])
  self:add({ op = "closemessage" })
  self:move(first, movements(step, 4))
  self:move(second, movements(step, 4))
  self:add({ op = "waitmovement", [1] = first }, { op = "waitmovement", [1] = second })
end

function STEPS:place(step)
  self:add({ op = "setobjectxy", [1] = self:who(step[2]), [2] = step[3], [3] = step[4] })
end

function STEPS:appear(step) self:add({ op = "addobject", [1] = self:who(step[2]) }) end

-- The player is only out of sight, until the next map.
function STEPS:leave(step)
  local id = self:who(step[2])
  if id ~= PLAYER then return self:add({ op = "removeobject", [1] = id }) end
  self:add({ op = "hideobjectat", [1] = PLAYER, [2] = 0, [3] = 0 })
end

function STEPS:enter(step)
  local x, y = step[2], step[3]
  self:add({ op = "closemessage" }, { op = "opendoor", [1] = x, [2] = y }, { op = "waitdooranim" })
  self:steps({ { "walk", step[4], "up" }, { "leave", step[4] } })
  self:add({ op = "closedoor", [1] = x, [2] = y }, { op = "waitdooranim" })
end

function STEPS:go(step)
  local group, number = self.names.mapNumber(step[2])
  self:add({ op = "closemessage" },
    { op = "warp", [1] = group, [2] = number, [3] = NO_WARP, [4] = step[3], [5] = step[4] }, { op = "waitstate" })
end

-- Where to is said in the variables that src/HoleDrop.lua reads.
function STEPS:drop(step)
  local group, number = self.names.mapNumber(step[2])
  self:add({ op = "closemessage" })
  for i, value in ipairs({ group, number, step[3], step[4] }) do
    self:add({ op = "setvar", [1] = ARGUMENT + i - 1, [2] = value })
  end
  self:add({ op = "special", [1] = named(self.names.own, "playerDrops") }, { op = "waitstate" })
end

function STEPS:fight(step)
  -- Nothing of a script is left after a battle that ends at a CENTER.
  for flag, was in pairs(self.changed) do self.names.takesBack(step[2], flag, was) end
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
  if not (step.yes or step.no) then return end
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:decor(step)
  for i = 2, #step do self:add({ op = "adddecoration", [1] = named(self.names.decorations, step[i]) }) end
end

function STEPS:gift(step)
  self:add({ op = "setorcopyvar", [1] = ITEM, [2] = OwnScripts.GIFT },
    { op = "setorcopyvar", [1] = COUNT, [2] = OwnScripts.GIFTS }, { op = "callstd", std = OBTAIN, [1] = OBTAIN })
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:menu(step)
  self:add({ op = "special", [1] = named(self.names.own, step[2]) },
    { op = step[3] and "multichoicedefault" or "multichoice", [1] = 0, [2] = 0,
      [3] = self.names.firstList + OwnScripts.MENU, [4] = step[3] or 0, [5] = 0 })
end

function STEPS:got(step)
  self:add({ op = "playfanfare", [1] = named(self.names.songs, step[3] or "MUS_RG_OBTAIN_KEY_ITEM") })
  self:add(message(self:text(step[2])))
  self:add({ op = "waitfanfare" }, { op = "waitbuttonpress" }, { op = "closemessage" })
end

function STEPS:egg(step)
  if step.odd then self:add({ op = "special", [1] = named(self.names.own, "oddEgg") }) end
  self:add({ op = "giveegg", [1] = step.odd and OwnScripts.GIFT or named(self.names.species, "SPECIES_" .. step[2]) })
  self:compare(ScriptRows.RESULT, NO_ROOM)
  self:branch({ yes = step.no, no = step.yes })
end

function STEPS:ifItem(step)
  self:add({ op = "checkitem", [1] = named(self.names.items, step[2]), [2] = 1 })
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:take(step)
  self:add({ op = "removeitem", [1] = named(self.names.items, step[2]), [2] = 1 })
end

function STEPS:mon(step)
  self:add({ op = "givemon", [1] = named(self.names.species, "SPECIES_" .. step[2]), [2] = step[3], [3] = 0 })
  self:compare(ScriptRows.RESULT, NO_ROOM)
  self:branch({ yes = step.no, no = step.yes })
end

function STEPS:wild(step)
  self:add({ op = "closemessage" },
    { op = "setwildbattle", [1] = named(self.names.species, "SPECIES_" .. step[2]), [2] = step[3], [3] = 0 })
  if step.shiny then self:add({ op = "special", [1] = self.names.own.shinyWild }) end
  self:add({ op = "dowildbattle" })
end

function STEPS:meet(step)
  local own = self.names.own
  self:add({ op = "setvar", [1] = ARGUMENT, [2] = step[4] }, { op = "special", [1] = named(own, step[2]) },
    { op = "playmoncry", [1] = OwnScripts.GIFT, [2] = 0 }, { op = "waitmoncry" }, { op = "closemessage" },
    { op = "special", [1] = named(own, step[3]) }, { op = "dowildbattle" })
end

-- How the last battle ended is what `ifAnswer` looks at next.
function STEPS:outcome() self:add({ op = "special", [1] = self.names.specials.GetBattleOutcome }) end

function STEPS:ifMoney(step)
  self:add({ op = "checkmoney", [1] = step[2], [2] = 0 })
  self:compare(ScriptRows.RESULT, YES)
  self:branch(step)
end

function STEPS:pay(step)
  self:add({ op = "playse", [1] = named(self.names.songs, "SE_SHOP") },
    { op = "removemoney", [1] = step[2] or ALL_MONEY, [2] = 0 })
end

function STEPS:ifCoins(step)
  self:add({ op = "checkcoins", [1] = ScriptRows.RESULT })
  self:compare(ScriptRows.RESULT, step[2])
  self:branch(step, AT_LEAST)
end

function STEPS:coins(step)
  self:add({ op = "playse", [1] = named(self.names.songs, "SE_SHOP") },
    { op = step[2] > 0 and "addcoins" or "removecoins", [1] = math.abs(step[2]) },
    { op = "updatecoinsbox", [1] = PURSE_X, [2] = PURSE_Y })
end

function STEPS:purse(step)
  self:add({ op = "showcoinsbox", [1] = PURSE_X, [2] = PURSE_Y })
  self:steps(step, 2)
  self:add({ op = "hidecoinsbox", [1] = PURSE_X, [2] = PURSE_Y })
end

function STEPS:wallet(step)
  self:add({ op = "showmoneybox", [1] = 0, [2] = 0, [3] = 0 })
  self:steps(step, 2)
  self:add({ op = "hidemoneybox", [1] = 0, [2] = 0 })
end

function STEPS:slots(step) self:add({ op = "closemessage" }, { op = "playslotmachine", [1] = step[2] }) end

-- Asks one of the region's specials about a tree.
function OwnScripts:askTree(special, tree)
  self:add({ op = "setvar", [1] = ARGUMENT, [2] = named(self.names.vars, tree) - self.names.firstVar },
    { op = "special", [1] = named(self.names.own, special) })
end

-- The answer is looked at once for each case.
local function choose(cases, no, from)
  if not cases[from] then return no or {} end
  return { { "ifAnswer", from, yes = cases[from], no = choose(cases, no, from + 1) } }
end

-- The answers count from 0.
function STEPS:choose(step)
  local cases = { unpack(step.cases, 2) }
  cases[0] = step.cases[1]
  self:add({ op = "multichoice", [1] = 0, [2] = 0, [3] = named(self.names.lists, step[2]), [4] = 0 })
  self:steps(choose(cases, step.no, 0))
end

function STEPS:loop(step)
  self.count = self.count + 1
  local key = self.key .. ":" .. self.count .. "loop"
  self.loop = key
  self:add(ScriptRows.jump(key))
  self:begin(key)
  self:steps(step, 2)
end

function STEPS:again() self:add(ScriptRows.jump(self.loop)) end

function STEPS:ifAnswer(step)
  self:compare(ScriptRows.RESULT, step[2])
  self:branch(step)
end

function STEPS:call(step)
  if step[3] then self:add({ op = "setvar", [1] = ARGUMENT, [2] = step[3] }) end
  self:add({ op = "special", [1] = named(self.names.own, step[2]) })
  self:steps(choose(step.cases or {}, step.no, 1))
end

-- A screen of our own over the map, that a special opens in the dark; then as
-- `call`.
function STEPS:screen(step)
  self:add({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
    { op = "setvar", [1] = ARGUMENT, [2] = step[3] }, { op = "special", [1] = named(self.names.own, step[2]) },
    { op = "waitstate" })
  self:steps(choose(step.cases or {}, step.no, 1))
end

function STEPS:await(step)
  self:add({ op = "closemessage" }, { op = "setvar", [1] = ARGUMENT, [2] = step[3] },
    { op = "special", [1] = named(self.names.own, step[2]) }, { op = "waitstate" })
  self:steps(choose(step.cases or {}, step.no, 1))
end

-- A scene of our own over the map, that a special plays until it is over.
function STEPS:watch(step)
  self:add({ op = "closemessage" })
  for i = 3, #step do self:add({ op = "setvar", [1] = ARGUMENT + i - 3, [2] = self:who(step[i]) }) end
  self:add({ op = "special", [1] = named(self.names.own, step[2]) }, { op = "waitstate" })
end

-- The player's POKéMON are shown, for one to be chosen: a special says which.
function STEPS:party()
  self:add({ op = "closemessage" }, { op = "special", [1] = self.names.specials.ChoosePartyMon }, { op = "waitstate" })
end

-- It is traded for the one that was agreed (src/JohtoTrades.lua).
function STEPS:swap()
  local specials = self.names.specials
  self:add({ op = "closemessage" }, { op = "special", [1] = specials.CreateInGameTradePokemon },
    { op = "special", [1] = specials.DoInGameTradeScene }, { op = "waitstate" })
end

function STEPS:trio(step)
  self:add({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
    { op = "special", [1] = named(self.names.own, "chooseTrio") }, { op = "waitstate" })
  local cases = {}
  for number, trio in ipairs(Starters.TRIOS) do cases[number] = step[trio.id] or {} end
  self:steps(choose(cases, nil, 1))
end

function STEPS:picked(step) self:askTree("treePicked", step[2]) end

function STEPS:fruit(step)
  self:askTree("treeRipe", step[2])
  self:compare(ScriptRows.RESULT, 1)
  self:branch({
    no = { { "say", "It's a fruit tree. There's nothing\non it today." } },
    yes = { { "say", "It's a fruit tree. Something ripe\nis hanging from it!" }, { "item", step[3] },
      { "picked", step[2] } },
  })
end

function STEPS:sell(step)
  local list = named(self.names.marts, step[2])
  self:add({ op = "pokemart", items = list, [1] = list })
end

function STEPS:shop(step)
  STEPS.tell(self, { "tell", "Welcome! What can I get for you?" })
  STEPS.sell(self, step)
  STEPS.say(self, { "say", "Come again any time!" })
end

function STEPS:pokedex()
  self:add({ op = "setflag", [1] = named(self.names.flags, "FLAG_SYS_POKEDEX_GET") })
end

function STEPS:rest() self:add(unpack(ScriptRows.rest(self.names.specials.HealPlayerParty))) end

-- The screen goes dark, its steps are taken, and the light comes back.
function STEPS:dark(step)
  self:add({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK })
  self:steps(step, 2)
  self:add({ op = "delay", [1] = REST }, { op = "fadescreen", [1] = FROM_BLACK })
end

function STEPS:heal()
  self:add({ op = "closemessage" }, ScriptRows.healed(), { op = "waitfanfare" },
    { op = "special", [1] = self.names.specials.HealPlayerParty })
end

function STEPS:song(step)
  local song = step[2] and named(self.names.songs, step[2])
  self:add(song and { op = "playbgm", [1] = song, [2] = 0 } or { op = "fadedefaultbgm" })
end

function STEPS:silence() self:add({ op = "fadeoutbgm", [1] = 0 }) end

function STEPS:ride(step)
  self:add({ op = "closemessage" }, { op = "fadescreen", [1] = TO_BLACK },
    { op = "setvar", [1] = ARGUMENT, [2] = named(OwnScripts.RIDES, step[2]) },
    { op = "special", [1] = named(self.names.own, "rideTrain") }, { op = "waitstate" })
end

function STEPS:theirs(step) self:add(ScriptRows.jump(self.names.scriptOf(step[2], step[3]))) end

function STEPS:sound(step)
  local own = OwnSounds.STEPS[step[2]]
  if own then return self:add({ op = "special", [1] = named(self.names.own, own) }) end
  self:add({ op = "playse", [1] = named(self.names.songs, step[2]) })
end

function STEPS:cry(step)
  local species, how = named(self.names.species, "SPECIES_" .. step[2]), CRIES[step[3] or "plain"]
  self:add({ op = "playmoncry", [1] = species, [2] = how }, { op = "waitmoncry" })
end

-- One of the map's blocks for another: { x, y, number, whether nobody walks it }.
function STEPS:block(step)
  self:add({ op = "setmetatile", [1] = step[2], [2] = step[3], [3] = step[4], [4] = step[5] and 1 or 0 })
end

function STEPS:gates()
  local key = self.key:match("^[^:]+:[^:]+:") .. RoomGates.SCRIPT
  self:add({ op = "call", target = key, [1] = key },
    { op = "special", [1] = self.names.specials.DrawWholeMapView })
end

function STEPS:stop() self:add({ op = "releaseall" }, { op = "end" }) end

function OwnScripts:steps(steps, from)
  for i = from or 1, #steps do
    named(STEPS, steps[i][1])(self, steps[i])
  end
end

-- What happens as soon as a trainer is beaten.
function OwnScripts:beaten(key, steps)
  self:begin(key)
  self:steps(steps)
  self:add({ op = "closemessage" }, { op = "releaseall" }, { op = "end" })
  return key
end

local function kindOf(fight, after)
  if fight.few then return DOUBLE end
  if not after then return 0 end
  return fight.like == "LEADER" and GOES_ON_SILENT or GOES_ON
end

-- What a trainer does before the battle, until they are beaten.
function OwnScripts:before(key, number, steps)
  self:add({ op = "checktrainerflag", [1] = number })
  self:add({ op = "goto_if", cond = EQUAL, target = key .. ":met", [1] = EQUAL, [2] = key .. ":met" })
  self:add({ op = "lockall" }, { op = "faceplayer" })
  self:steps(steps)
  self:add({ op = "closemessage" }, ScriptRows.jump(key .. ":met"))
  self:begin(key .. ":met")
end

-- A trainer who is met by their eyes, and what they say from then on; `won`:
-- the steps right after losing to the player.  The second battle is the one of
-- those who come back; the engine passes over it until they want it.  Two
-- who are one trainer, TWINS, fight two against two: `few` is what they say to
-- whoever has not got two POKéMON.  `before`: the steps before the battle, of
-- who waits to be talked to.
function OwnScripts:trainer(key, people, fight, steps, won, before)
  self.key, self.people, self.count, self.changed = key, people, 0, {}
  local after = won and self:beaten(key .. ":won", won)
  self:begin(key)
  local number, intro, defeat = named(self.names.trainers, fight.id), self:text(fight.texts.intro),
    self:text(fight.texts.defeat)
  local few = fight.few and self:text(fight.few)
  if before then self:before(key, number, before) end
  self:add({ op = "trainerbattle", type = kindOf(fight, after), trainer = number, localId = 0,
    introText = intro, defeatText = defeat, notEnoughText = few, eventScript = after, [1] = number, [2] = 0 })
  if self.names.comesBack(fight.id) then
    self:add({ op = "trainerbattle", type = AGAIN, trainer = number, localId = 0, introText = intro,
      defeatText = defeat, [1] = number, [2] = 0 })
  end
  self:add({ op = "lockall" }, { op = "faceplayer" })
  self:steps(steps)
  self:add({ op = "closemessage" }, { op = "releaseall" }, { op = "end" })
  return key
end

-- A ball on the ground: the standard script takes it away.
function OwnScripts:ball(key, item)
  self:begin(key)
  self:add({ op = "setorcopyvar", [1] = ITEM, [2] = named(self.names.items, item) },
    { op = "setorcopyvar", [1] = COUNT, [2] = 1 }, { op = "callstd", std = FIND, [1] = FIND }, { op = "end" })
  return key
end

-- Writes a script and gives its key.  `people`: numbers by name of those of
-- the map.  `first`: the rows it begins with.
function OwnScripts:write(key, people, first, steps)
  self.key, self.people, self.count, self.changed = key, people, 0, {}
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

-- With the map not seen yet: nobody is locked, and nothing is said.
function OwnScripts:quiet(key, people, steps)
  self.key, self.people, self.count, self.changed = key, people, 0, {}
  self:begin(key)
  self:steps(steps)
  self:add({ op = "end" })
  return key
end

-- Puts the gates of a place: one script to be called, and `key` when its map
-- is entered.
function OwnScripts:gates(key, called, steps)
  self.key, self.count, self.changed = called, 0, {}
  self:begin(called)
  self:steps(steps)
  self:add({ op = "return" })
  self:begin(key)
  self:add({ op = "call", target = called, [1] = called }, { op = "end" })
  return key
end

-- A sign: one text, or steps.
function OwnScripts:sign(key, people, what)
  if type(what) == "table" then return self:scene(key, people, what) end
  self.key, self.count, self.changed = key, 0, {}
  self:begin(key)
  self:add(ScriptRows.say(self:text(what), SIGN))
  self:add({ op = "end" })
  return key
end

return OwnScripts
