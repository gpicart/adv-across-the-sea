-- The steps of adv-dex's story bot in Johto, with the names this repository
-- gives to its people, its flags and its variables.
local S = require("tools.journey.helper")
local U = require("tests.drivers.util")
local Steps = require("tools.story.steps").of(S, "JO_")
local Boulder = require("tools.journey.johto.boulder")
local MOD = "mods.adv_across_the_sea.src."

local J = setmetatable({}, { __index = Steps })

local function region() return require(MOD .. "Johto") end
local function flags() return require("src.core.game3.scripting.flags") end
local function store() return require("src.core.game3.scripting.space").store end
local function player() return require("src.core.game3.player") end

function J.isSet(name)
  return flags().getFlag(store(), nil, region().flags + assert(region().story.flags[name], name)) == true
end

function J.value(name)
  return tonumber(flags().getVar(store(), nil, region().vars + assert(region().story.vars[name], name))) or 0
end

function J.isOn(map) return S.mapNow() == Steps.map(map) end

-- What the story has to have left for the next step to be possible.
function J.flag(name) Steps.must(J.isSet(name), "get the flag " .. name) end
function J.var(name, value)
  Steps.must(J.value(name) >= value, ("get %s to %d, it is %s"):format(name, value, J.value(name)))
end
function J.item(name)
  local own = require(MOD .. "JohtoItems").numbers()["ITEM_" .. name]
  local has = not own and S.hasItem("ITEM_" .. name)
  if own then has = require("src.core.game3.bag").has(S.session().bag, own, 1) end
  Steps.must(has, "get the item " .. name)
end

-- Those of the room it is made like, its nurse or its clerk, are counted first
-- (src/OwnStory.lua); the boat's captain, last.
local function before(place)
  if not place.like then return 0 end
  local bundle = require("src.core.game3.scripting.space").bundle
  return #bundle.events[place.id].objects - #place.people
end

local function hereIs(name)
  for _, place in ipairs(region().places) do
    if place.id == S.mapNow() then
      for id, person in ipairs(place.people) do
        if person.name == name or person.trainer == name or person[1] == name then return before(place) + id end
      end
    end
  end
  error(("nobody is %s in %s"):format(name, S.mapNow()), 0)
end

-- Whoever has that name on the map the player is in.
function J.talk(game, name, answers) return Steps.talk(game, hereIs(name), answers) end
function J.clear(game, name) return Steps.clear(game, hereIs(name)) end

-- A boulder to x, y, that may be a hole.
function J.push(game, name, x, y)
  J.talk(game, name)
  Steps.must(Boulder.push(game, hereIs(name), x, y), ("push %s to %d,%d"):format(name, x, y))
end

-- A LEADER, up to the badge.
function J.badge(game, name, number)
  J.talk(game, name)
  Steps.must(S.flag(("FLAG_BADGE%02d_GET"):format(number)), "win the badge of " .. name)
end

-- To x, y round the cells where a scene waits on `var`, as the floor of a GYM
-- that falls.
function J.round(game, x, y, var)
  local avoid = {}
  for _, place in ipairs(region().places) do
    for _, scene in ipairs(place.id == S.mapNow() and place.scenes or {}) do
      for _, cell in ipairs(scene.var == var and scene.cells or {}) do avoid[cell[1] .. "," .. cell[2]] = true end
    end
  end
  Steps.must(S.goTo(game, { x, y }, { avoid = avoid, settle = { limit = Steps.PATIENCE } }),
    ("reach %d,%d round %s"):format(x, y, var))
  Steps.settle(game)
end

-- One step each way, whatever is on the floor.
function J.walk(game, ...)
  for _, direction in ipairs({ ... }) do
    S.step(game, direction)
    Steps.settle(game)
  end
end

-- Looks that way from x, y and presses A.
function J.look(game, x, y, direction, answers)
  Steps.at(game, x, y)
  Steps.must(player().cellX == x and player().cellY == y, ("stand on %d,%d"):format(x, y))
  S.face(game, direction)
  U.tap(game, "a")
  U.wait(10)
  Steps.settle(game, answers)
end

-- Up what falls, from its foot.
function J.climb(game)
  local Moves, Collision = require("src.core.game3.field_moves"), require("src.core.game3.collision")
  local function falls(x, y) return Moves.isWaterfallBehavior(Collision.behavior(x, y)) end
  S.goTo(game, function(x, y) return falls(x, y - 1) and not falls(x, y) and Collision.isWater(x, y) end,
    { settle = { limit = Steps.PATIENCE } })
  local foot = player().cellY
  S.face(game, "up")
  U.tap(game, "a")
  U.wait(4)
  S.settle(game, { limit = Steps.PATIENCE, until_ = function() return player().cellY < foot - 3 and not S.busy() end })
  Steps.must(player().cellY < foot - 3, "climb the falls")
end

-- To x, y, where the last battle of the LEAGUE waits, and through the HALL OF
-- FAME, that goes on with A.
function J.toHall(game, x, y)
  local Hall = require("src.ui.game3.hall_of_fame")
  local function goOn()
    if Hall.isOpen() then U.tap(game, "a") end
    U.wait(1)
    return true
  end
  local settle = { limit = Steps.PATIENCE, onIdleUi = goOn }
  S.goTo(game, { x, y }, { settle = settle })
  Steps.must(S.settle(game, settle), "leave the HALL OF FAME")
end

-- A stop that ends when all in it was done: each step stops the run if not.
function J.stop(id, run)
  return { id = id, run = function(game)
    run(game)
    return true
  end }
end

return J
