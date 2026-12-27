-- The trainers of Kanto who fight together (src/KantoPairs.lua), each pair
-- on its own map: from every cell where one of them can see the player the
-- other has a way to come, both fight when seen by the one, seen by the
-- other and talked to, and one alone when the player has one POKéMON or the
-- partner has lost already.
--
--   DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/trainer_pairs.lua
--
-- PAIRS="4 19" plays only those rows of the list, with pictures.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U = Kit.M, Kit.U
local LIST = require("mods.adv_across_the_sea.src.KantoPairs")
local TRAINERS = 8000 -- Kanto's numbers here start there (src/Regions.lua)
local ONLY = os.getenv("PAIRS")
local SHARD, SHARDS = (os.getenv("SHARD") or "0/1"):match("^(%d+)/(%d+)$")

-- What the ROCKETS leave written when they go away.
local HIDDEN = { 8286, 8323, 8328, 8365 }

local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local WAYS = { "up", "down", "left", "right" }
-- Where they look, by their way of standing; the others look everywhere.
local LOOKS = { [3] = { "up", "down" }, [4] = { "up", "down" }, [5] = { "left", "right" }, [6] = { "left", "right" },
  [7] = { "up" }, [8] = { "down" }, [9] = { "left" }, [10] = { "right" } }

local Sight, together, flagOf

local function resetTeam(count)
  local session = Kit.session()
  session.party = {}
  for i = 1, count do M.Party.giveMon(session, i == 1 and 157 or 26, 70) end
end

local function eachOf(pair, act)
  for i = 1, 2 do act(TRAINERS + pair[i]) end
end

local function reset(pair, count)
  M.Objects._perm = {}
  for _, id in ipairs(HIDDEN) do Kit.setFlag(id, false) end
  resetTeam(count or 2)
  eachOf(pair, function(id) Kit.setFlag(flagOf(id), false) end)
end

local function arrive(pair, x, y)
  Kit.go(pair.map, x, y, "down")
  M.Player.surfing = M.Collision.isWater(x, y) == true
end

local function canStand(x, y, swims)
  return (M.Collision.canEnter(Kit.game, x, y, { surfing = swims }))
end

-- Every cell where `person` can see the player: { x, y, dir, dist }.
local function seenFrom(person)
  local out, player = {}, M.Player
  local x0, y0, height = player.cellX, player.cellY, player.currentElevation
  local swims = M.Collision.isWater(person.cellX, person.cellY) == true
  for _, dir in ipairs(LOOKS[tonumber(person.movementType)] or WAYS) do
    for dist = 1, tonumber(person.sight) or 0 do
      local x, y = person.cellX + STEP[dir][1] * dist, person.cellY + STEP[dir][2] * dist
      if canStand(x, y, swims) then
        player.cellX, player.cellY, player.currentElevation = x, y, person.currentElevation
        if Sight.checkLineOfSight(person, player, Kit.game, dir) then
          out[#out + 1] = { x = x, y = y, dir = dir, dist = dist }
        end
        player.cellX, player.cellY, player.currentElevation = x0, y0, height
      end
    end
  end
  return out
end

-- Where there is no room for two beside the player: they fight one by one.
local TIGHT = { FR_SSANNE_1F_ROOM2 = { ["5,5"] = true } }

-- From how many of the cells the other one can come.
local function checkWays(name, map, person, other)
  local cells, open, player, tight = seenFrom(person), 0, M.Player, TIGHT[map] or {}
  local x0, y0 = player.cellX, player.cellY
  local missing = {}
  for _, cell in ipairs(cells) do
    player.cellX, player.cellY = cell.x, cell.y
    local steps = together:wayOf(other, { x = cell.x - STEP[cell.dir][1], y = cell.y - STEP[cell.dir][2] })
    if steps then open, cell.steps = open + 1, #steps
    elseif tight[cell.x .. "," .. cell.y] then open = open + 1
    else missing[#missing + 1] = cell.x .. "," .. cell.y end
  end
  player.cellX, player.cellY = x0, y0
  Kit.check(open == #cells, ("%s: a way from %d of %d cells %s"):format(name, open, #cells, table.concat(missing, " ")))
  table.sort(cells, function(a, b) return (a.steps or -1) > (b.steps or -1) end)
  return cells[1] and cells[1].steps and cells[1] or nil -- the longest way
end

local function fighting() return M.Battle.isActive() and M.Battle._phase == "command" end

local function picture(name, step)
  if ONLY then Kit.shot(("pair-%s-%s"):format(name:gsub("%W+", "_"), step)) end
end

local function isBeside(person)
  return math.abs(person.cellX - M.Player.cellX) + math.abs(person.cellY - M.Player.cellY) == 1
end

-- Until the battle, with a picture of both beside the player.
local function waitBattle(name, one, other)
  local isTaken = not ONLY
  Kit.press("a", function()
    if not isTaken and isBeside(one) and isBeside(other) and M.Message.isOpen() then
      isTaken = true
      U.wait(40)
      picture(name, "2")
    end
    return M.Battle.isActive()
  end, 400)
end

-- Until the battle; how many foes there are, and that nobody stands on
-- anybody.
local function checkBattle(name, pair, isDouble)
  local one, other = together:personOf(TRAINERS + pair[1]), together:personOf(TRAINERS + pair[2])
  waitBattle(name, one, other)
  Kit.press("a", fighting, 300)
  picture(name, "3")
  local state = M.Battle.getState()
  if not Kit.check(state, name .. ": the battle starts") then return end
  local ids = { [state.trainerId or 0] = true, [state.trainerIdB or 0] = true }
  Kit.check(isDouble == (ids[TRAINERS + pair[1]] and ids[TRAINERS + pair[2]] and state.double == true or false),
    ("%s: %s"):format(name, isDouble and "both fight" or "one fights alone"))
  if isDouble then
    for _, person in ipairs({ one, other }) do Kit.check(isBeside(person), name .. ": beside the player") end
    Kit.check(one.cellX ~= other.cellX or one.cellY ~= other.cellY, name .. ": each on a cell of their own")
  end
  M.Bridge.finishPending("win")
  if ONLY then
    for i = 4, 24 do
      U.wait(30)
      picture(name, tostring(i))
      Kit.tap("a")
    end
  end
  Kit.check(Kit.finish("a"), name .. ": and the player walks on")
end

local hasPhone = {}
for _, row in ipairs(require("mods.adv_across_the_sea.src.PhoneTrainers").kanto) do hasPhone[row.trainer] = true end

local function isGone(id)
  local person = together:personOf(TRAINERS + id)
  return not person or person.hidden or not person.visible
end

-- What is different on the map once both have lost.
local AFTER = {
  FR_ROCKET_HIDEOUT_B4F = { "GIOVANNI's door is open", function() return canStand(17, 13) and canStand(18, 13) end },
  FR_POKEMON_TOWER_7F = { "both are gone", function(pair) return isGone(pair[1]) and isGone(pair[2]) end },
  FR_FIVE_ISLAND_ROCKET_WAREHOUSE = { "every ROCKET is gone, and the way back is open", function(pair)
    return pair[1] == 541 or isGone(541) and isGone(542) and isGone(543) and isGone(544)
      and Kit.flag(8917) and Kit.flag(8328)
  end },
}

local function checkBeaten(name, pair)
  local after = AFTER[pair.map]
  if after then Kit.check(after[2](pair), name .. ": " .. after[1]) end
  eachOf(pair, function(id)
    Kit.check(Kit.flag(flagOf(id)), name .. ": " .. id .. " has lost")
    if hasPhone[id - TRAINERS] then
      local who = require("src.core.game3.scripting.trainers").get(id).name
      Kit.check(Kit.wasSaid(who .. "'s number is now"), name .. ": and gives the number")
    end
  end)
end

-- The one who sees, at the place from where that cell was seen: some of them
-- walk about.
local function putBack(person, cell)
  M.Objects.setObjectXY(person.localId, cell.x - STEP[cell.dir][1] * cell.dist, cell.y - STEP[cell.dir][2] * cell.dist)
  person.facing = cell.dir
end

-- Seen by the `i`th of them at a cell.
local function playSeen(name, pair, i, cell, count, isDouble)
  arrive(pair, cell.x, cell.y)
  M.Player.currentElevation = together:personOf(TRAINERS + pair[i]).currentElevation
  local person = together:personOf(TRAINERS + pair[i])
  putBack(person, cell)
  Sight.isOff = false
  Sight.check(Kit.game, person)
  Sight.isOff = true
  if not Kit.check(M.Field.isLocked(), name .. ": sees the player") then return end
  U.wait(20)
  picture(name, "1")
  checkBattle(name, pair, isDouble)
  if count ~= 1 and isDouble then checkBeaten(name, pair) end
end

local OPPOSITE = { up = "down", down = "up", left = "right", right = "left" }

local function playTalk(name, pair, i)
  local person = together:personOf(TRAINERS + pair[i])
  local swims = M.Collision.isWater(person.cellX, person.cellY) == true
  for _, dir in ipairs({ "down", "left", "right", "up" }) do
    local x, y = person.cellX + STEP[dir][1], person.cellY + STEP[dir][2]
    if canStand(x, y, swims) then
      arrive(pair, x, y)
      M.Player.facing = OPPOSITE[dir]
      M.Player.currentElevation = together:personOf(TRAINERS + pair[i]).currentElevation
      Kit.tap("a", 20)
      picture(name, "1")
      checkBattle(name, pair, true)
      return checkBeaten(name, pair)
    end
  end
  Kit.check(false, name .. ": nowhere to talk from")
end

local function loadPair(pair)
  reset(pair)
  local objects = M.Space.ensureBundle().events[pair.map].objects
  arrive(pair, objects[1].x, objects[1].y + 1)
end

-- With two foes the game takes three POKéMON of each.
local function checkTeams(name, pair)
  local trainers = require("src.core.game3.scripting.trainers")
  eachOf(pair, function(id)
    local row = trainers.get(id)
    Kit.check(#row.party <= 3 and not row.doubleBattle, ("%s: %s has %d POKéMON"):format(name, row.name, #row.party))
  end)
end

local function playPair(index, pair)
  local name = ("%d %s"):format(index, pair.map)
  loadPair(pair)
  checkTeams(name, pair)
  local people = {}
  for i = 1, 2 do people[i] = together:personOf(TRAINERS + pair[i]) end
  if not Kit.check(people[1] and people[2], name .. ": both are there") then return end
  local cells = {}
  for i = 1, 2 do cells[i] = checkWays(name .. " " .. i, pair.map, people[i], people[3 - i]) end
  for i = 1, 2 do
    if cells[i] then
      reset(pair)
      playSeen(("%s seen by %d"):format(name, i), pair, i, cells[i], 2, true)
    end
    loadPair(pair)
    playTalk(("%s talking to %d"):format(name, i), pair, i)
  end
  if not cells[1] then return end
  reset(pair, 1)
  playSeen(name .. " with one POKéMON", pair, 1, cells[1], 1, false)
  reset(pair)
  Kit.setFlag(flagOf(TRAINERS + pair[2]))
  playSeen(name .. " with the other beaten", pair, 1, cells[1], 2, false)
end

local function prepare()
  Sight = require("src.core.game3.trainer_sight")
  together = Kit.game.mods.exports.adv_across_the_sea.tests.pairs
  flagOf = M.Flags.trainerFlagId
  Sight.isOff = true
  local check = Sight.check
  function Sight.check(...) return not Sight.isOff and check(...) end
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_POKEMON_GET)
  require("src.core.game3.field_semantics").setVar(Kit.session(), "repelSteps", 60000)
end

local parts, chosen = { prepare }, 0
for index, pair in ipairs(LIST) do
  if not ONLY or (" " .. ONLY .. " "):find(" " .. index .. " ", 1, true) then
    if chosen % tonumber(SHARDS) == tonumber(SHARD) then
      parts[#parts + 1] = function() playPair(index, pair) end
    end
    chosen = chosen + 1
  end
end
return Kit.run("trainer_pairs", parts)
