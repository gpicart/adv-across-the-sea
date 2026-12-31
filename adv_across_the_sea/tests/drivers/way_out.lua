-- Whoever has lost does not shut the player in (src/WayOut.lua): on 4F of
-- POKéMON TOWER two who battle together end on both sides of the player, and
-- one of them goes back to his place, and so in a game that was saved between
-- the two.  Then, on every map, what comes of each cell from where a trainer,
-- or a pair, sees the player.
--
--   PART=maps DRIVER_SHARDS=4 tools/driver.sh adv_across_the_sea/tests/drivers/way_out.lua
--
-- PART=tower (the default), PART=burned (the FIREBREATHERS of Johto's BURNED
-- TOWER) or PART=maps; MAPS=FR_ (the default), EM_ or JO_ for the maps of one
-- region, and it prints each cell where somebody would close the way.
local HERE = debug.getinfo(1, "S").source:match("^@(.*/)")
local J = require("mods.adv_across_the_sea.src.Johto").open and dofile(HERE .. "johto_kit.lua")
local Kit = J and J.Kit or dofile(HERE .. "kit.lua")
local M, check, equal = Kit.M, Kit.check, Kit.equal
local TOWER, X, Y = "FR_POKEMON_TOWER_4F", 13, 13
-- Who comes from afar and who comes from beside, and where each one stands.
local FAR, NEAR, HOME = 1, 2, { "17,7", "15,13" }
local SHARD, SHARDS = (os.getenv("SHARD") or "0/1"):match("^(%d+)/(%d+)$")
local STEP = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local LOOKS = { [7] = { "up" }, [8] = { "down" }, [9] = { "left" }, [10] = { "right" } }
local WAYS = { "up", "down", "left", "right" }

local function tests() return Kit.game.mods.exports.adv_across_the_sea.tests end
local function sight() return require("src.core.game3.trainer_sight") end
local function cellOf(localId)
  local person = M.Objects.find(localId)
  return person.cellX .. "," .. person.cellY
end

local function isFighting() return M.Battle.isActive() and M.Battle._phase == "command" end
local function isShut() return cellOf(FAR) == "12,13" and cellOf(NEAR) == "14,13" end

local function prepare()
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_POKEMON_GET)
  for _, species in ipairs({ 157, 26 }) do M.Party.giveMon(Kit.session(), species, 70) end
  Kit.go(TOWER, X, Y, "down")
end

-- One of them goes, and the player walks out by the way that was his.
local function freed(name)
  Kit.waitFor(function() return cellOf(FAR) == HOME[FAR] and not Kit.busy() end, 400)
  equal(cellOf(FAR), HOME[FAR], "one is back at his place")
  equal(Kit.where(), ("%s %d,%d"):format(TOWER, X, Y), "the player is where they were")
  Kit.shot("way-out-" .. name)
  check(Kit.step("left"), "and walks out")
  check(Kit.step("left"), "and on")
end

local function afterBattle()
  Kit.press("a", isFighting, 300)
  check(M.Battle.isActive(), "the two see the player")
  M.Bridge.finishPending("win")
  Kit.press("a", isShut, 20)
  check(isShut(), "one ends on each side")
  Kit.shot("way-out-battle")
  Kit.finish("a")
  freed("after")
end

local function savedGame()
  Kit.go("FR_POKEMON_TOWER_3F", 10, 10, "down")
  Kit.go(TOWER, X, Y, "down")
  M.Objects.setObjectXY(FAR, 12, 13)
  M.Objects.setObjectXY(NEAR, 14, 13)
  check(isShut(), "saved between the two")
  Kit.saveAndContinue()
  freed("saved")
end

local BURNED, NED, DICK = "JO_BURNED_TOWER_1F", 4, 5

local function enterBurned()
  Kit.setFlag(M.Constants.of("emerald").flags.byName.FLAG_SYS_POKEMON_GET)
  for _, species in ipairs({ 157, 26 }) do M.Party.giveMon(Kit.session(), species, 70) end
  J.through("JO_ECRUTEAK_CITY", 13, 14, "up", BURNED, "into BURNED TOWER")
  Kit.finish("b")
end

-- As in the report's picture: the player at 13,9.
local function battleNed()
  Kit.go(BURNED, 13, 9, "down")
  Kit.press("a", isFighting, 300)
  check(M.Battle.isActive(), "NED sees the player")
  M.Bridge.finishPending("win")
  Kit.finish("a")
  Kit.U.wait(5)
  Kit.shot("way-out-battle")
end

local function putBoth()
  for id, name in pairs({ [NED] = "ned", [DICK] = "dick" }) do
    Kit.setFlag(M.Flags.trainerFlagId(J.trainerId(name)))
    M.Objects.setObjectXY(id, id == NED and 14 or 13, id == NED and 9 or 10)
  end
end

local function afterNed()
  battleNed()
  Kit.waitFor(function() return cellOf(NED) == "15,9" and not Kit.busy() end, 300)
  equal(cellOf(NED), "15,9", "NED is back at his place")
  Kit.shot("way-out-after")
  check(Kit.step("right"), "the player walks out")
  check(Kit.step("down"), "and on")
end

local function savedBurned()
  Kit.go("JO_ECRUTEAK_CITY", 13, 16, "up")
  Kit.go(BURNED, 13, 9, "down")
  putBoth()
  equal(cellOf(NED) .. " " .. cellOf(DICK), "14,9 13,10", "saved between the two")
  Kit.saveAndContinue()
  Kit.waitFor(function() return cellOf(NED) == "15,9" and not Kit.busy() end, 300)
  equal(Kit.where(), BURNED .. " 13,9", "the game goes on")
  equal(cellOf(NED), "15,9", "NED goes away by himself")
  check(Kit.step("right"), "the player walks out")
end

-- With the player on NED's place it is the other one who goes.
local function onHisPlace()
  Kit.go("JO_ECRUTEAK_CITY", 13, 16, "up")
  Kit.go(BURNED, 15, 9, "down")
  putBoth()
  tests().wayOut.isDue = true
  Kit.waitFor(function() return cellOf(DICK) == "13,12" and not Kit.busy() end, 300)
  equal(cellOf(NED) .. " " .. cellOf(DICK), "14,9 13,12", "with the player on NED's place, DICK goes")
end

-- Who stops where, seeing the player from each cell: `act(cells, x, y)`, with
-- the places of the trainer and of the other one of the pair.
local function eachMeeting(person, act)
  local x0, y0, player, pairsOf = person.cellX, person.cellY, M.Player, tests().pairs
  local swims = M.Collision.isWater(x0, y0) == true
  for _, dir in ipairs(LOOKS[tonumber(person.movementType)] or WAYS) do
    local x, y = x0, y0
    for _ = 1, tonumber(person.sight) or 0 do
      local nx, ny = x + STEP[dir][1], y + STEP[dir][2]
      if not M.Collision.canEnter(Kit.game, nx, ny, { fromX = x, fromY = y, dir = dir,
        elevation = person.currentElevation, surfing = swims }) then break end
      player.cellX, player.cellY = nx, ny
      local other = pairsOf:partnerOf(person)
      local steps = other and pairsOf:wayOf(other, { x = x, y = y })
      act({ x = x, y = y }, steps and { person = other, steps = steps }, nx, ny)
      x, y = nx, ny
    end
  end
end

local function put(person, x, y) M.Objects.setObjectXY(person.localId, x, y) end

-- Both where they end; then those who close a way go home, one by one, and
-- nobody else is left who does.
local function meet(person, at, other, seen)
  local wayOut, homes = tests().wayOut, { { person, person.cellX, person.cellY } }
  if other then
    local x, y = other.person.cellX, other.person.cellY
    homes[2] = { other.person, x, y }
    for _, step in ipairs(other.steps) do x, y = x + STEP[step.dir][1], y + STEP[step.dir][2] end
    put(other.person, x, y)
  end
  put(person, at.x, at.y)
  local closed = false
  for _, home in ipairs(homes) do
    local who = home[1]
    if (who.cellX ~= home[2] or who.cellY ~= home[3]) and wayOut:closes(who) then
      closed = true
      put(who, home[2], home[3])
    end
  end
  seen.all = seen.all + 1
  for _, home in ipairs(homes) do put(home[1], home[2], home[3]) end
  return closed
end

local function checkMap(id, seen)
  M.Objects._perm = {}
  local object = M.Space.ensureBundle().events[id].objects[1]
  Kit.go(id, object.x, object.y, "down")
  for _, localId in ipairs(M.Objects._order) do
    local person = M.Objects.find(localId)
    if person and person ~= M.Player and (tonumber(person.sight) or 0) > 0 and sight().getTrainerId(person)
      and person.visible and not person.hidden then
      eachMeeting(person, function(at, other, x, y)
        if meet(person, at, other, seen) then
          seen.closed = seen.closed + 1
          print(("closed\t%s\t%s\t%s\tplayer %d,%d"):format(id, sight().getTrainerId(person),
            other and "pair" or "alone", x, y))
        end
      end)
    end
  end
end

local function maps()
  local ids, seen = {}, { all = 0, closed = 0 }
  for id, map in pairs(M.Space.ensureBundle().events) do
    for _, object in ipairs(map.objects or {}) do
      if id:find("^" .. (os.getenv("MAPS") or "FR_")) and (tonumber(object.sight or object.trainerRange) or 0) > 0 then
        ids[#ids + 1] = id
        break
      end
    end
  end
  table.sort(ids)
  sight().check = function() return false end
  for i = 1, #ids do
    if i % SHARDS == tonumber(SHARD) then checkMap(ids[i], seen) end
  end
  print("maps", #ids, "meetings", seen.all, "closed", seen.closed)
  check(seen.all > 0, "trainers were met")
end

local PARTS = { tower = { prepare, afterBattle, savedGame }, maps = { maps },
  burned = { enterBurned, afterNed, savedBurned, onHisPlace } }
return Kit.run("way_out", PARTS[os.getenv("PART") or "tower"])
