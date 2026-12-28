-- Who has lost and closes a way goes back to their place, without the game:
-- maps of letters and stand-ins for the engine.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local WayOut = Kit.module("WayOut")

-- `rows`: # is a wall and D a door.  `people`: { x, y, home x, home y, and
-- whether they are still to be fought }.
local function world(rows, player, people)
  local w = { people = {}, walks = {}, flags = {}, player = { cellX = player[1], cellY = player[2] } }
  local homes = {}
  for i, row in ipairs(people) do
    w.people[i] = { localId = i, cellX = row[1], cellY = row[2], visible = true, waits = row[5] }
    homes[i] = { localId = i, x = row[3], y = row[4], movementType = 7 }
  end
  local function letter(x, y) return rows[y] and rows[y]:sub(x, x) or "" end
  local objects = { _order = {}, find = function(id) return w.people[id] end, setTrainerMovementType = function() end,
    rememberPerm = function() end }
  for i = 1, #people do objects._order[i] = i end
  function objects.blocks(x, y)
    for _, person in ipairs(w.people) do
      if person.cellX == x and person.cellY == y then return true end
    end
    return false
  end
  function objects.setObjectXY(id, x, y) w.people[id].cellX, w.people[id].cellY = x, y end
  function objects.startTrack(id, steps, done)
    local names = {}
    for i, step in ipairs(steps) do names[i] = step.dir end
    w.walks[#w.walks + 1] = id .. " " .. table.concat(names, " ")
    t.check(w.field.locked, "the player waits")
    done()
  end
  w.field = { locked = false, pollSafariBalls = function() return "polled" end }
  w.bridge = { start = function() return "started" end }
  local engine = { Objects = objects, Player = w.player, Field = w.field, BattleBridge = w.bridge,
    Collision = { canEnter = function(_, x, y) return letter(x, y) == "." and not objects.blocks(x, y) end,
      isWater = function() return false end, nextElevation = function(_, height) return height end,
      warpAt = function(x, y) return letter(x, y) == "D" or nil end },
    Space = { getStore = function() end,
      ensureBundle = function() return { events = { here = { objects = homes } } } end },
    Map = { current = "here" }, Runtime = {}, Battle = { isActive = function() return false end },
    TrainerSight = { isDefeated = function(person) return not person.waits end },
    Warp = { isBusy = function() return false end }, Message = { isOpen = function() return false end } }
  w.wayOut = WayOut.new(engine)
  w.wayOut:install({ on = function(_, name, act) w[name] = act end })
  return w
end

local function frames(w)
  for _ = 1, 5 do t.equal(w.field.pollSafariBalls(), "polled", "the engine's own goes on") end
  return table.concat(w.walks, ", ")
end

local function afterBattle(w)
  t.equal(w.bridge.start(nil, nil, nil, { trainerId = 1 }), "started", "the battle starts")
  return frames(w)
end

-- BURNED TOWER: a pocket with two ways out, and one of them in each.
local POCKET = { "#####", "#...#", "###.#", "#...#" }
t.equal(afterBattle(world({ "...", "...", "..." }, { 1, 2 }, { { 2, 2, 3, 2 } })), "", "room to go round")
t.equal(afterBattle(world(POCKET, { 3, 2 }, { { 4, 2, 4, 4 } })), "1 down down", "in a passage")
t.equal(afterBattle(world(POCKET, { 3, 2 }, { { 4, 2, 4, 4, true } })), "", "who still wants to battle stays")
t.equal(afterBattle(world(POCKET, { 3, 2 }, { { 4, 2, 4, 2 } })), "", "and who is at home")
local TWO = { "##..", "#...", "#...", "#..." }
t.equal(afterBattle(world(TWO, { 3, 1 }, { { 4, 1, 4, 4 }, { 3, 2, 2, 3 } })), "1 down down down",
  "of two, one is enough")

-- A door behind them, or under their feet.
t.equal(afterBattle(world({ "#D#", "...", "..." }, { 2, 3 }, { { 2, 2, 1, 2 } })), "1 left", "before a door")
t.equal(afterBattle(world({ "...", ".D.", "..." }, { 2, 3 }, { { 2, 2, 1, 2 } })), "1 left", "on a way out")

-- Nobody can walk through the player: then they are there at once.
local w = world({ "....." }, { 3, 1 }, { { 4, 1, 1, 1 } })
t.equal(afterBattle(w), "", "no way to walk")
t.equal(w.people[1].cellX, 1, "but at home")
t.equal(w.field.locked, false, "and the player walks on")
t.equal(w.people[1].facing, "up", "looking as before")

-- The player on their place.
w = world({ "....." }, { 5, 1 }, { { 3, 1, 5, 1 } })
t.equal(afterBattle(w), "", "their place is taken")
w.player.cellX = 4
t.equal(frames(w), "", "the player beside them")
t.equal(w.people[1].cellX, 5, "they go once it is free")

-- When: after a battle with a trainer and in a game that is loaded.
w = world(POCKET, { 3, 2 }, { { 4, 2, 4, 4 } })
t.equal(frames(w), "", "nothing has happened")
w.bridge.start(nil, nil, nil, { wild = true })
t.equal(frames(w), "", "nor after a wild one")
w["save.loaded"]()
w.field.locked = true
t.equal(frames(w), "", "not in the middle of something")
w.field.locked = false
t.equal(frames(w), "1 down down", "a game saved there")

t.finish()
