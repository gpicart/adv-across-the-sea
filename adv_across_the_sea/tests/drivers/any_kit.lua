-- What the drivers of Johto's story share (johto_kit.lua), and those of what
-- the save keeps among Johto's numbers also while it is closed (the RADIO).
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local Spots = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_spots.lua")
local U, M = Kit.U, Kit.M
local Story = require("tests.drivers.em_story_util")
local Rush = require("src.ui.game3.whiteout_rush")
local TYPHLOSION, LEVEL = 157, 60
local REPEL = 60000 -- steps
local WALK = 300 -- steps to meet somebody wild
local CASTS, CAST = 40, 6 -- of a rod: half of them bring nothing; and the frames until it is in the water
local STILL = 30 -- frames for a picture to settle
local QUIET = 60 -- and for nothing else to come
local CALL = "rse_match_call_window"
local SOURCE = "mods.adv_across_the_sea.src."

local JohtoKit = { Kit = Kit }

local function region() return require(SOURCE .. "Johto") end
local function constants() return M.Constants.of("emerald") end

function JohtoKit.flagId(name) return region().flags + region().story.flags[name] end
function JohtoKit.varId(name) return region().vars + region().story.vars[name] end
function JohtoKit.flag(name) return Kit.flag(JohtoKit.flagId(name)) end
function JohtoKit.var(name) return M.Flags.getVar(M.Space.store, nil, JohtoKit.varId(name)) end
function JohtoKit.setVar(name, value) M.Flags.setVar(M.Space.store, nil, JohtoKit.varId(name), value) end
function JohtoKit.has(item)
  local number = require(SOURCE .. "JohtoItems").numbers()[item] or constants().items.byName[item]
  return M.Bag.get(Kit.session().bag, number)
end

local function repel(steps) require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", steps) end

-- In `place`, with Elm's errand done and one strong POKéMON.
function JohtoKit.begin(place, x, y)
  M.Session = Kit.session()
  M.Session.party = {}
  Kit.go(place, x, y, "up")
  JohtoKit.setVar("ELM", 5)
  M.Party.giveMonToPlayer(M.Session, TYPHLOSION, LEVEL)
  Kit.setFlag(constants().flags.byName.FLAG_SYS_POKEMON_GET)
  Kit.setFlag(constants().flags.byName.FLAG_SYS_POKEDEX_GET)
  -- Nothing wild comes out on a walk that is about something else.
  repel(REPEL)
end

-- A battle that is about to begin, won, with its picture and what is said
-- after it.
function JohtoKit.win(name)
  Kit.press("a", M.Battle.isActive, 300)
  U.wait(200)
  Kit.shot(name .. "-battle")
  Story.settle(Kit.game, { limit = 20000 })
  Kit.finish("a")
  M.Party.healAll(M.Session.party)
  Story.setLevel(M.Session.party[1], LEVEL)
end

local function namesOf(...)
  local out, byName = {}, constants().species.byName
  for _, list in ipairs({ ... }) do
    for _, row in ipairs(list) do out[byName["SPECIES_" .. row[1]]] = row[1] end
  end
  return out
end

-- The battle that has begun is with one of those names, and is won.
local function meetsOneOf(names, place, name)
  Kit.check(M.Battle.isActive(), place .. ": somebody wild comes out")
  if not M.Battle.isActive() then return end
  local species = M.Battle.getState().enemy.mon.species
  Kit.check(names[species], place .. ": and lives there: " .. tostring(names[species] or species))
  JohtoKit.win(name)
end

-- Up and down on two cells until somebody wild of that map comes out.
function JohtoKit.wild(place, x, y, name)
  Kit.go(place, x, y, "down")
  U.wait(STILL)
  Kit.shot(name)
  repel(0)
  for i = 1, WALK do
    if M.Battle.isActive() then break end
    if (M.Stack.top() or {}).id == CALL then Kit.finish("a") end -- somebody may call
    Kit.step(i % 2 == 1 and "down" or "up")
  end
  Kit.waitFor(M.Battle.isActive, 300)
  repel(REPEL)
  local wild = region().wilds[place]
  meetsOneOf(namesOf(wild.morning, wild.day, wild.night), place, name)
end

-- Which rows of a list each rod takes out.
local ROWS = { OLD = { 1, 2 }, GOOD = { 3, 5 }, SUPER = { 6, 10 } }
local function fishOf(place, rod)
  local rods, rows = region().wilds[place].fishing, {}
  for _, list in pairs(rods) do
    for i = ROWS[rod][1], ROWS[rod][2] do rows[#rows + 1] = list[i] end
  end
  return namesOf(rows)
end

-- One cast of a rod, until somebody bites or not.
local function cast(rod, name)
  local Field = require("src.core.game3.field")
  local number = constants().items.byName["ITEM_" .. rod .. "_ROD"]
  Kit.check(require("src.core.game3.item_use").useRod(M.Session, number), name .. ": one can fish there")
  U.wait(CAST)
  Kit.shot(name)
  Kit.waitFor(function()
    if M.Message.isOpen() then Kit.tap("a", 4) end
    return not Field.isFishing()
  end, 1500)
  Kit.waitFor(M.Battle.isActive, 120) -- the curtain falls before it begins
end

-- With a rod in front of the water until somebody bites.
function JohtoKit.fish(place, x, y, way, rod, name)
  Kit.go(place, x, y, way)
  U.wait(STILL)
  for _ = 1, CASTS do
    if M.Battle.isActive() then break end
    cast(rod, name)
  end
  meetsOneOf(fishOf(place, rod), place, name)
end

-- Somebody comes out from under a rock.
function JohtoKit.underRock(place, rock, name)
  JohtoKit.meet(place, rock)
  Kit.underRocks(place, true)
  repel(0)
  Kit.press("a", M.Battle.isActive, 100)
  repel(REPEL)
  meetsOneOf(namesOf(region().wilds[place].rocks), place, name)
end

-- Next to somebody, looking at them.
function JohtoKit.meet(id, name)
  local x, y, way = Spots.beside(id, name)
  Kit.go(id, x, y, way)
end

-- The number that the engine knows a trainer by.
function JohtoKit.trainerId(name)
  local _, number = require(SOURCE .. "OwnTrainers").named({ region = region() }, name)
  return region().trainers + number
end

-- Up to somebody who is a trainer, and beaten.  `away`: where that ends.
-- TWINS want two POKéMON.
function JohtoKit.beat(id, name, away)
  local fight = require(SOURCE .. "OwnTrainers").named({ region = region() }, name)
  if fight.few and #M.Session.party < 2 then M.Party.giveMonToPlayer(M.Session, TYPHLOSION, LEVEL) end
  JohtoKit.meet(id, name)
  Kit.shot(name)
  Kit.tap("a", 20)
  JohtoKit.win(name)
  Kit.check(Kit.flag(M.Flags.trainerFlagId(JohtoKit.trainerId(name))), name .. " is beaten")
  Kit.equal(M.Map.current, away or id, "and the player is at")
end

-- From one map into another, by the edge they share or by a door.
function JohtoKit.cross(from, to)
  local x, y, way = Spots.wayOut(from, to)
  Kit.go(from, x, y, way)
  for _ = 1, 4 do
    if M.Map.current == from and not M.Warp._busy then Kit.step(way) end
  end
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, to, "walking " .. way .. " from " .. from)
end

-- `work` with the trainers looking away: a battle that begins while the
-- pictures are taken spoils the one that comes next.
function JohtoKit.unseen(work)
  local Sight = require("src.core.game3.trainer_sight")
  local check = Sight.check
  Sight.check = function() return false end
  local ok, why = pcall(work)
  Sight.check = check
  if not ok then error(why, 0) end
end

-- Pictures from some cells of a place.
function JohtoKit.look(place, spots, name)
  JohtoKit.unseen(function()
    for i, at in ipairs(spots) do
      Kit.go(place, at[1], at[2], "down")
      U.wait(STILL)
      Kit.shot(name .. "-" .. i)
    end
  end)
end

-- Somebody who only talks.
function JohtoKit.meets(place, name, shot)
  JohtoKit.meet(place, name)
  Kit.tap("a", 60)
  Kit.shot(shot)
  Kit.check(M.Message.isOpen(), name .. " says something")
  Kit.finish("a")
end

-- Whatever talks in front of a cell.
function JohtoKit.talkTo(place, x, y, way, name)
  Kit.go(place, x, y, way)
  Kit.tap("a", 60)
  if name then Kit.shot(name) end
  Kit.check(M.Message.isOpen(), place .. " " .. x .. "," .. y .. " says something")
  Kit.finish("a")
end

-- A step onto cells that start a scene, and its first words.
function JohtoKit.into(place, x, y, way, name)
  Kit.go(place, x, y, way)
  Kit.step(way)
  Kit.waitFor(M.Message.isOpen, 900)
  U.wait(STILL)
  Kit.shot(name)
end

-- Onto the steps of a floor, from the cell before them.
function JohtoKit.climb(place, x, y, way, to, name)
  Kit.go(place, x, y, way)
  Kit.step(way)
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, to, name)
end

-- Out of a place by the way in front of a cell.
function JohtoKit.through(place, x, y, way, to, name)
  Kit.go(place, x, y, way)
  for _ = 1, 3 do
    if M.Map.current == place and not M.Warp._busy then Kit.step(way) end
  end
  Kit.waitFor(function() return M.Map.current == to and not M.Warp._busy end, 300)
  Kit.equal(M.Map.current, to, name)
end

-- The words of losing are read, over the black and at the CENTER.
local function canWalk() return not Rush.isActive() and not Kit.busy() end

-- A talk may begin some frames after the one before it.
function JohtoKit.rest()
  local still = 0
  Kit.waitFor(function()
    still = canWalk() and still + 1 or 0
    if still == 0 then Kit.tap("a") end
    return still > QUIET
  end, 900)
  Kit.check(canWalk(), "and walks")
end

return JohtoKit
