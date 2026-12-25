-- Runs every event of a region's maps and writes what each one did, once in
-- the region's own game and once inside Emerald, for tools/events_compare.py
-- to tell the two apart (tools/events.sh runs all of it).
--
-- An event is someone or something to talk to, a sign, a place that starts a
-- scene, a scene that waits for the player, or entering the map.  All start
-- from the same save in both games.  A and B are pressed at fixed moments,
-- battles are not fought but counted as won, and one line is written:
--
--   map  kind  script  person  state  why  texts  steps  what it changed
--
--   OUT     the folder for <shard>.txt
--   LATE    1: after the League, every badge won.  Else: with the Pokedex
--   SHARD   "i/n": only the maps i, i+n, i+2n... (default 0/1)
--   ONLY    a space list of maps
--   PHASE   0 to 3: the frame of every four on which a button is pressed
--
-- An event can leave the game somewhere it cannot come back from: the driver
-- ends with AGAIN and tools/driver.sh starts it again after that event.
local U = require("tests.drivers.util")

local AGAIN = 75
local OUT = assert(os.getenv("OUT"), "OUT is not set")
local LATE = os.getenv("LATE") == "1"
local INDEX, COUNT = (os.getenv("SHARD") or "0/1"):match("(%d+)/(%d+)")
local HOST = require("src.core.GameVersion").get() == "emerald"
local TAG = "kanto:"
local PLAZA = "FR_UNION_ROOM_PLAZA" -- the engine's own, not one of the game's maps
local SEA_DECK = "FR_SEA_DECK" -- a map of ours (src/SeaDeck.lua)
local FLAGS, VARS = 0x2000, 0x20000 -- where Emerald keeps Kanto's
local LONGEST = 2600 -- frames an event may take...
local SILENCE = 600 -- ...and past them, how long it may go without a word
local PHASE = tonumber(os.getenv("PHASE")) or 0
local TALKING = 1800 -- the frames in which A is pressed more than B

local M = {}

local function load()
  for name, path in pairs({
    Bag = "core.game3.bag", BattleBridge = "core.game3.battle_bridge", Constants = "core.game3.constants",
    Dex = "core.game3.dex", Field = "core.game3.field", Flags = "core.game3.scripting.flags", Map = "core.game3.map",
    Message = "ui.game3.message", Ops = "core.game3.scripting.ops_a", Party = "core.game3.party",
    Rng = "core.game3.rng", Runtime = "core.game3.runtime", Space = "core.game3.scripting.space",
    Stack = "ui.game3.stack", Warp = "core.game3.warp",
  }) do M[name] = require("src." .. path) end
end

local function waitFor(test, frames)
  for _ = 1, frames do
    if test() then return true end
    coroutine.yield()
  end
  return false
end

local function copy(value, depth)
  depth = depth or 0
  if type(value) ~= "table" or depth > 12 then return value end
  local out = {}
  for key, child in pairs(value) do out[key] = copy(child, depth + 1) end
  return out
end

local function refill(into, from)
  for key in pairs(into) do into[key] = nil end
  for key, value in pairs(from) do into[key] = copy(value) end
end

-- The same moment of the story in both games, by FireRed's numbers.
local STORY = {
  vars = { [0x4050] = 1, [0x4055] = 6, [0x4051] = 1, [0x4054] = 1, [0x4056] = 1, [0x4057] = 2, [0x4058] = 1,
    [0x407C] = 1, [0x4031] = 0,
    [0x4025] = 500 }, -- steps since the massage: the engine's new game forgets them in FireRed
  flags = { 0x28, 0x29, 0x2A, 0x2C, 0x2D, 0x3A, 0x828, 0x829, 0x83E, 0x247 },
  -- The badges, the League, and that OAK gave the NATIONAL DEX.
  lateFlags = { 0x820, 0x821, 0x822, 0x823, 0x824, 0x825, 0x826, 0x827, 0x82C, 0x840 },
}

-- Whoever is given as a script of the region has the region's numbers.
local SPEAKER = { pc = { listKey = TAG }, specialVars = {} }

local function tellStory(session)
  local store = M.Space.store
  local function both(flags, vars)
    for _, id in ipairs(flags) do M.Flags.setFlag(store, SPEAKER, id, true) end
    for id, value in pairs(vars) do M.Flags.setVar(store, SPEAKER, id, value) end
  end
  both(STORY.flags, STORY.vars)
  if not LATE then return end
  both(STORY.lateFlags, {})
  session.game_cleared = true
  -- As each game writes it down.
  session.dex = session.dex or {}
  M.Dex.enableNational({ version = session.version, dex = session.dex, flags = store.flags, vars = store.vars })
end

local function newGame(game)
  waitFor(function() return game.phase == "boot" and game.boot end, 2500)
  game:_handleBootAction({ action = "new_game", name = "MAY", gender = 1 })
  assert(waitFor(function() return M.Runtime.getSession() and game.phase == "field" end, 2500), "no new game")
  U.wait(60)
  local session = M.Runtime.getSession()
  for _, species in ipairs({ 1, 25, 143 }) do M.Party.giveMon(session, species, 40) end
  session.money = 50000
  if session.options then session.options.textSpeed = 2 end
  tellStory(session)
  return session
end

-- What the event being run does; nil between two of them.
local log
local battle

local function plain(text)
  if type(text) ~= "table" then return tostring(text) end
  local out = {}
  for _, piece in ipairs(text) do
    out[#out + 1] = type(piece) == "table" and tostring(piece.s or piece.t or piece.text or "?") or tostring(piece)
  end
  return table.concat(out, " ")
end

local function watchTexts()
  local show = M.Message.show
  function M.Message.show(text, ...)
    if log then log.texts[#log.texts + 1] = plain(text) end
    return show(text, ...)
  end
end

local function watchBattles()
  local function start(_, _, foe, opts)
    local team = {}
    for _, mon in ipairs(foe and foe.party or { foe }) do
      team[#team + 1] = ("%s:%s"):format(mon.species, mon.level)
    end
    if log then
      log.texts[#log.texts + 1] = ("BATTLE %s %s %s"):format(foe and foe.trainerClassName or "wild",
        foe and foe.trainerName or "", table.concat(team, ","))
    end
    battle = opts and opts.done
    return true
  end
  M.BattleBridge.start, M.BattleBridge.startWild = start, start
end

-- Steps the mod writes as another one, and the one it adds.
local SAME_STEP = { bufferstring = "bufferstdstring", setworldmapflag = "setflag" }
local ADDED = 29000

local function watchSteps()
  local dispatch = M.Ops.dispatch
  function M.Ops.dispatch(vm, row)
    if log and not (row.op == "special" and row[1] == ADDED) then
      if #log.steps < 4000 then
        log.steps[#log.steps + 1] = tostring(vm.ctx.pc.listKey) .. "@" .. (SAME_STEP[row.op] or row.op)
      end
      log.last = row.op
    end
    return dispatch(vm, row)
  end
end

local function newLog() return { texts = {}, steps = {} } end

local function regionKey(key)
  return (tostring(key):gsub("^" .. TAG, ""):gsub("^std:" .. TAG, "std:"))
end

-- FireRed has no mapmaker to compare ours with: rival.lua and finale.lua play him.
local function isOurs(key) return key:find("^mapmaker:") ~= nil end

local function jobsOf(id, events, into)
  local seen = {}
  local function add(kind, key, person, x, y)
    if type(key) ~= "string" or seen[key] or isOurs(key) then return end
    seen[key] = true
    into[#into + 1] = { map = id, kind = kind, key = key, person = person, x = x, y = y }
  end
  for _, row in ipairs(events.objects or {}) do add("person", row.scriptKey, row.localId, row.x, row.y) end
  for _, row in ipairs(events.bgEvents or {}) do add("sign", row.scriptKey, nil, row.x, row.y) end
  for _, row in ipairs(events.coordEvents or {}) do add("place", row.scriptKey, nil, row.x, row.y) end
  for _, row in ipairs((events.mapScripts or {}).onFrame or {}) do add("scene", row.script) end
  add("enter", "MAP")
end

local function allJobs(maps)
  local only = os.getenv("ONLY")
  local ids, jobs = {}, {}
  for id, def in pairs(maps) do
    local kanto = id ~= PLAZA and id ~= SEA_DECK and def.width and (id:find("^FR_") or id:find("^SEVII_"))
    if kanto and (not only or (" " .. only .. " "):find(" " .. id .. " ", 1, true)) then ids[#ids + 1] = id end
  end
  table.sort(ids)
  for i, id in ipairs(ids) do
    if (i - 1) % tonumber(COUNT) == tonumber(INDEX) and M.Space.bundle.events[id] then
      jobsOf(id, M.Space.bundle.events[id], jobs)
    end
  end
  return jobs
end

local base

local function remember(session)
  base = { flags = copy(M.Space.store.flags), vars = copy(M.Space.store.vars), bag = copy(session.bag),
    dex = copy(session.dex or {}),
    party = copy(session.party), money = session.money }
end

local function restore(session)
  refill(M.Space.store.flags, base.flags)
  refill(M.Space.store.vars, base.vars)
  refill(session.bag, base.bag)
  if session.dex then refill(session.dex, base.dex) end
  refill(session.party, base.party)
  session.money = base.money
end

local shared -- Emerald's number of what both games have one of, to FireRed's

local function readShared()
  shared = { flags = {}, vars = {} }
  if not HOST then return end
  local from, to = M.Constants.of("firered"), M.Constants.of("emerald")
  for _, name in ipairs({ "FLAG_SYS_POKEMON_GET", "FLAG_SYS_POKEDEX_GET", "FLAG_SYS_B_DASH",
    "FLAG_SYS_NATIONAL_DEX", "FLAG_SYS_RIBBON_GET" }) do
    shared.flags[to.flags.byName[name]] = from.flags.byName[name]
  end
  shared.flags[to.flags.byName.FLAG_RECEIVED_COIN_CASE] = from.flags.byName.FLAG_GOT_COIN_CASE
  shared.vars[to.vars.byName.VAR_NATIONAL_DEX] = from.vars.byName.VAR_NATIONAL_DEX
end

local UNSAVED = 0x4000 -- flags from here on are kept nowhere, and are the same in both games

-- A number of the store as FireRed's; Emerald's own ones are marked.
local function inRegion(kind, id, offset)
  if not HOST then return tostring(id) end
  if shared[kind][id] then return tostring(shared[kind][id]) end
  if kind == "flags" and id >= UNSAVED then return tostring(id) end
  if id >= offset then return tostring(id - offset) end
  return "EMERALD" .. id
end

-- What the engine counts by itself at each step
-- (VAR_REPEL_STEP_COUNT, VAR_HAPPINESS_STEP_COUNTER).
local COUNTED = { flags = {}, vars = { ["16417"] = true, ["16419"] = true } }

-- VAR_NATIONAL_DEX: each game has its own number for "yes".
local YES_OR_NO = { ["16462"] = true }

-- The mapmaker's flags are worked out again as each map is entered
-- (src/MapmakerVoyage.lua), and FireRed has nobody like him.
local function isMapmakers(kind, id) return HOST and kind == "flags" and id >= 0x2F20 and id <= 0x2F29 end

local function changedNumbers(kind, now, before, first, offset, out)
  local told = {}
  local function note(id)
    local a, b = before[id] or false, now[id] or false
    if a == 0 then a = false end
    if b == 0 then b = false end
    if type(id) ~= "number" or id < first or a == b or isMapmakers(kind, id) then return end
    local name = inRegion(kind, id, offset)
    if kind == "vars" and YES_OR_NO[name] then b = b ~= false end
    -- The NATIONAL DEX is two flags in Emerald: its own, and that OAK gave it.
    local line = ("%s %s %s"):format(kind, name, tostring(b))
    if not COUNTED[kind][name] and not told[line] then told[line], out[#out + 1] = true, line end
  end
  for id in pairs(now) do note(id) end
  for id in pairs(before) do if now[id] == nil then note(id) end end
end

-- What a map forgets when it is left is not looked at.
local function changes(session)
  local out = {}
  changedNumbers("flags", M.Space.store.flags, base.flags, 0x20, FLAGS, out)
  changedNumbers("vars", M.Space.store.vars, base.vars, 0x4020, VARS, out)
  if session.money ~= base.money then out[#out + 1] = "money " .. session.money - base.money end
  for id = 1, 376 do
    -- FireRed gives a case with the first TM and the first berry.
    local case = id == 364 or id == 365
    local more = M.Bag.get(session.bag, id) - M.Bag.get(base.bag, id)
    if more ~= 0 and not case then out[#out + 1] = ("item %d %+d"):format(id, more) end
  end
  if #session.party ~= #base.party then out[#out + 1] = "party " .. #session.party end
  table.sort(out)
  return table.concat(out, ", ")
end

local function idle(game)
  return not M.Space.vm:isRunning() and not M.Warp._busy and not M.Message.isOpen() and M.Stack.depth() == 0
    and game.phase == "field"
end

-- FireRed forgets a script's own variables when it ends and Emerald keeps
-- them, as each cartridge does: here every event starts without them.
local function clean()
  log, battle = nil, nil
  pcall(function() M.Space.vm:halt(true) end)
  refill(M.Space.vm.ctx.specialVars, {})
  pcall(M.Message.close)
  pcall(M.Stack.clear)
  pcall(M.Field.unlock)
  for key in pairs(M.Field._locks or {}) do M.Field._locks[key] = nil end
end

local function go(game, session, job)
  restore(session)
  local def = game.data.maps[job.map]
  local warp = def.warps and def.warps[1]
  local x, y = warp and warp.x or math.floor(def.width / 2), warp and warp.y or math.floor(def.height / 2)
  if job.kind == "place" then x, y = job.x, job.y end
  waitFor(function() return not M.Warp._busy end, 300)
  M.Warp.request(M.Runtime._mod, game, job.map, x, y, "down")
  U.wait(40)
  return waitFor(function() return not M.Warp._busy and M.Map.current == job.map end, 200)
end

-- Presses the buttons until nothing runs any more.
local function play(game)
  local frame, said, heard = 0, 0, 0
  while frame < LONGEST or frame - heard < SILENCE and frame < 4 * LONGEST do
    frame = frame + 1
    if #log.texts > said then said, heard = #log.texts, frame end
    if battle then
      local done = battle
      battle = nil
      local ok, why = pcall(done, "win")
      if not ok then return "ERROR", why end
    end
    if idle(game) then return "ok" end
    if (frame + PHASE) % 4 == 0 then
      U.tap(game, (frame - heard > SILENCE and frame > TALKING or frame % 32 == 0) and "b" or "a")
    else
      U.wait(1)
    end
  end
  return "STUCK", ("%s, %s screens, %s"):format(tostring(log.last), M.Stack.depth(), tostring(game.phase))
end

local function start(game, session, job)
  restore(session)
  local ok, started = pcall(M.Space.startScript, job.key, job.person, 2)
  if not ok then return "ERROR", started end
  if not started then return "NO SCRIPT" end
  return play(game)
end

local function write(job, state, why, changed)
  local at = M.Map.current ~= job.map and "to " .. M.Map.current or ""
  local steps = {}
  for i, step in ipairs(log.steps) do steps[i] = regionKey(step) end
  local fields = { job.map, job.kind, regionKey(job.key), job.person or "", state, at, why or "",
    table.concat(log.texts, " | "), table.concat(steps, " "), changed }
  for i, field in ipairs(fields) do fields[i] = tostring(field):gsub("[\t\n]", "/") end
  local file = assert(io.open(("%s/%s.txt"):format(OUT, INDEX), "a"))
  file:write(table.concat(fields, "\t"), "\n")
  file:close()
end

local PROGRESS = ("%s/%s.at"):format(OUT, INDEX)

local function progress(at)
  if not at then
    local file = io.open(PROGRESS)
    local text = file and file:read("*a") or "0"
    if file then file:close() end
    return tonumber(text)
  end
  local file = assert(io.open(PROGRESS, "w"))
  file:write(at)
  file:close()
end

-- True when the game can go on with the next one; nil when it never got to
-- the map.
local function runJob(game, session, job, there, fresh)
  M.Rng.SeedRng(7)
  if M.Rng.SeedRng2 then pcall(M.Rng.SeedRng2, 7) end
  local state, why
  if not there or job.kind == "enter" or job.kind == "place" then
    clean()
    log = newLog()
    if not go(game, session, job) then
      if fresh then write(job, "NOT THERE", nil, "") end
      return nil
    end
    state, why = play(game)
    if job.kind ~= "enter" then clean() end
  end
  if job.kind ~= "enter" then
    log = newLog()
    state, why = start(game, session, job)
  end
  write(job, state, why, changes(session))
  local fine = state == "ok" and M.Map.current == job.map
  clean()
  return fine
end

local function run(game)
  load()
  love.draw = function() end -- nobody looks, and it is half the work
  readShared()
  local session = newGame(game)
  remember(session)
  watchTexts()
  watchBattles()
  watchSteps()
  local jobs = allJobs(game.data.maps)
  local first = progress() + 1
  local there
  for i = first, #jobs do
    progress(i)
    local fine = runJob(game, session, jobs[i], there == jobs[i].map, i == first)
    there = fine and jobs[i].map or nil
    if fine == nil and i > first then
      progress(i - 1)
      os.exit(AGAIN)
    end
    if game.phase ~= "field" then os.exit(AGAIN) end
  end
  print("[events]", INDEX, "done", #jobs)
end

return function(game)
  local ok, why = xpcall(function() run(game) end, debug.traceback)
  if not ok then print("[events]", "ERROR", why) end
  os.exit(ok and 0 or 1)
end
