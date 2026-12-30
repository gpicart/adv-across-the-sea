-- RETRY BOSSES with the buttons: loses to a leader of each region, to one of
-- the Elite Four, to two champions, to a rival, whose scene starts with a step,
-- and to JESSIE and JAMES.  YES goes back to before the scene, where he can be fought again; NO
-- and OFF are the game's loss, and nobody asks after losing to ATLAS, who only
-- says goodbye.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/retry.lua
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal

local MAGIKARP, POTION, MONEY, ASKS = 129, 13, 9000, "Go back to before the battle"
local ATLAS_BADGE, KANTO_STARTER, ROUTE_22 = 0x2820, 0x24031, 0x24054
local options, slowest = nil, 0

local function findOptions()
  local class = require("mods.adv_across_the_sea.src.RegionOptions")
  local pair, start = class.pair, require("src.ui.game3.start_menu")
  function class.pair(self, row)
    options = self
    return pair(self, row)
  end
  start.show({ session = Kit.session(), game = Kit.game })
  start.close(true)
  class.pair = pair
end

local function setOption(value)
  for _, row in ipairs(options.ROWS) do
    if row.key == "retryBosses" and options:get(row.key) ~= value then options:step(row, 1) end
  end
end

local function time()
  local class = require("mods.adv_across_the_sea.src.RetryBosses")
  local remember = class.remember
  function class.remember(...)
    local from = love.timer.getTime()
    local kept = remember(...)
    slowest = math.max(slowest, love.timer.getTime() - from)
    return kept
  end
end

local function begin()
  findOptions()
  time()
end

-- A team that cannot win, with something to lose.
local function ready()
  local session = Kit.session()
  session.party = {}
  M.Party.giveMon(session, MAGIKARP, 5)
  session.party[1].hp, session.money = 7, MONEY
  session.bag = M.Bag.new()
  M.Bag.add(session.bag, POTION, 3)
end

local function lose(meet, name)
  ready()
  local where = meet()
  if not check(Kit.press("a", M.Battle.isActive, 300), name .. " fights") then return end
  M.Bag.remove(Kit.session().bag, POTION, 1) -- as if it had been used
  local function isOver() return M.Boxes.active or not M.Battle.isActive() end
  Kit.press("a", isOver, 600)
  return where
end

local function isAsked() return M.Boxes.active and Kit.wasSaid(ASKS) end

local function place()
  return ("%s %s %s"):format(M.Map.current, M.Player.cellX, M.Player.cellY)
end

local function settled()
  Kit.waitFor(function() return Kit.game.phase == "field" and not M.Battle.isActive() end, 900)
  U.wait(90)
end

local function again(meet, name)
  setOption("on")
  local where = lose(meet, name)
  if not check(isAsked(), name .. " won, and the game asks") then return end
  Kit.shot("retry-" .. name)
  Kit.tap("a", 5)
  Kit.waitFor(function() return not M.Battle.isActive() end, 600)
  settled()
  local session = Kit.session()
  equal(place(), where, "YES goes back to where the scene started")
  equal(session.money, MONEY, "with the money")
  equal(session.party[1].hp, 7, "the HP")
  equal(M.Bag.get(session.bag, POTION), 3, "and the bag of before")
  Kit.shot("retry-" .. name .. "-back")
end

local function talk(map, x, y)
  return function()
    Kit.go(map, x, y, "up")
    Kit.finish()
    return place()
  end
end
local roxanne, brock = talk("EM_RUSTBORO_CITY_GYM", 5, 3), talk("FR_PEWTER_CITY_GYM", 6, 6)
local sidney = talk("EM_EVER_GRANDE_CITY_SIDNEYS_ROOM", 6, 12) -- whoever comes in walks to him

-- Walks until something happens; returns the last place before it.
local function walk(way)
  Kit.finish()
  local where = place()
  for _ = 1, 14 do
    Kit.step(way)
    if Kit.busy() then break end
    where = place()
  end
  return where
end

local function atlas()
  Kit.setFlag(ATLAS_BADGE)
  M.Space.store.vars[KANTO_STARTER] = 0
  Kit.go("FR_ROUTE_2", 9, 74)
  return walk("up")
end

-- BLUE, before VIRIDIAN CITY's GYM opens.
local function blue()
  M.Space.store.vars[KANTO_STARTER], M.Space.store.vars[ROUTE_22] = 0, 1
  Kit.go("FR_ROUTE_22", 36, 5)
  return walk("left")
end

-- LANCE's scene starts on the steps that lead up to him.
local function onTheSteps()
  local region = require("mods.adv_across_the_sea.src.Johto")
  M.Space.store.vars[region.vars + region.story.vars.LEAGUE_ROOM] = 5 -- the door behind has closed
  Kit.go("JO_LANCES_ROOM", 5, 23, "up")
  walk("up")
  return "JO_LANCES_ROOM 5 6" -- a held button goes two cells at a time, and it starts at 5, 5
end
local function lance()
  again(onTheSteps, "lance")
  Kit.step("up")
  check(Kit.press("a", M.Battle.isActive, 300), "and LANCE is still in the way")
  M.Bridge.finishPending("win")
  settled()
  Kit.press("a", function() return M.Map.current ~= "JO_LANCES_ROOM" end, 900)
  equal(M.Map.current, "JO_LEAGUE_HALL", "whoever beats him goes on")
end

local function leaders()
  again(roxanne, "hoenn")
  check(Kit.press("a", M.Battle.isActive, 300), "ROXANNE can be fought again at once")
  M.Bridge.finishPending("win")
  settled()
  Kit.finish()
  again(brock, "kanto")
end

local function johto() again(talk("JO_VIOLET_GYM", 11, 5), "johto") end
local function league() again(sidney, "sidney") end

-- A champion's scene starts by itself on the way in, so the player is back at
-- the door and it plays again, up to the HALL OF FAME for whoever wins.
local function champion(map, name)
  return function()
    setOption("on")
    local door = Kit.game.data.maps[map].warps[1]
    lose(talk(map, door.x, door.y), name)
    if not check(isAsked(), name .. " won, and the game asks") then return end
    Kit.tap("a", 5)
    Kit.waitFor(function() return Kit.game.phase == "field" and not M.Battle.isActive() end, 900)
    equal(place(), ("%s %s %s"):format(map, door.x, door.y), "YES goes back to the door")
    equal(Kit.session().money, MONEY, "with the money")
    if not check(Kit.press("a", M.Battle.isActive, 900), "the scene plays again, up to the battle") then return end
    M.Bridge.finishPending("win")
    local function isLeaving() return M.Map.current ~= map end
    check(Kit.press("a", isLeaving, 3000), "and winning leads to " .. tostring(M.Map.current))
    Kit.shot("retry-" .. name)
  end
end
local wallace = champion("EM_EVER_GRANDE_CITY_CHAMPIONS_ROOM", "wallace")
local champBlue = champion("FR_POKEMON_LEAGUE_CHAMPIONS_ROOM", "champion")

local function rival()
  again(blue, "blue")
  Kit.step("left")
  check(Kit.press("a", M.Battle.isActive, 300), "and BLUE is still in the way")
  M.Bridge.finishPending("win")
  settled()
  Kit.finish()
end

-- JESSIE and JAMES, in MT. MOON.
local function trio()
  Kit.go("FR_MT_MOON_B2F", 13, 21, "up")
  return walk("up")
end
local function rocket()
  again(trio, "rocket")
  check(Kit.wasSaid("JESSIE and JAMES won"), "the game names both")
  Kit.step("up")
  check(Kit.press("a", M.Battle.isActive, 300), "and the three are still in the way")
  M.Bridge.finishPending("win")
  settled()
  Kit.finish()
end

local function mapmaker()
  setOption("on")
  lose(atlas, "ATLAS")
  settled()
  Kit.finish()
  check(not Kit.wasSaid(ASKS), "after ATLAS nobody asks")
  equal(M.Map.current, "FR_ROUTE_2", "and the player stays there")
end

local function lost(what)
  settled()
  Kit.finish()
  check(M.Map.current ~= "EM_RUSTBORO_CITY_GYM", what .. ": the player wakes up in " .. tostring(M.Map.current))
  equal(Kit.session().money, MONEY / 2, "with half the money")
end

local function no()
  setOption("on")
  lose(roxanne, "ROXANNE")
  check(isAsked(), "it asks")
  Kit.tap("b", 30)
  Kit.press("a", function() return not M.Battle.isActive() end, 60)
  lost("NO")
  check(Kit.wasSaid("whited out") or Kit.wasSaid("usable"), "and the battle says so")
end

local function off()
  setOption("off")
  lose(roxanne, "ROXANNE")
  check(not Kit.wasSaid(ASKS), "OFF does not ask")
  lost("OFF")
end

-- CALVIN, of ROUTE 102, by a script as the leaders are.
local function ordinary()
  setOption("on")
  local Trainers = require("src.core.game3.scripting.trainers")
  local Retry = require("mods.adv_across_the_sea.src.RetryBosses")
  local bosses = {}
  for id = 1, 854 do
    local foe = Trainers.foeFromId(id)
    if foe and Retry.isBoss(foe) then bosses[foe.trainerName] = true end
  end
  for _, name in ipairs({ "WALLACE", "JUAN", "ARCHIE", "MAXIE", "WALLY", "MAY", "STEVEN" }) do
    check(bosses[name], name .. " is a boss")
  end
  check(not bosses.CALVIN and not bosses.GRUNT, "CALVIN and the GRUNTS are not")
  check(slowest < 0.1, ("keeping the moment takes %.3f s"):format(slowest))
end

local PARTS = { leaders = leaders, league = league, rival = rival, mapmaker = mapmaker, no = no, off = off,
  ordinary = ordinary, johto = johto, lance = lance, wallace = wallace, champion = champBlue, rocket = rocket }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("retry", only and { begin, only }
  or { begin, no, off, leaders, Kit.inJohto(johto), Kit.inJohto(lance), league,
    wallace, champBlue, rival, rocket, mapmaker, ordinary })
