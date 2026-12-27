-- REPEL AGAIN, QUICK HEAL and LOW HP BEEP by the buttons: a REPEL that ends
-- with others in the bag and with none, the nurses of each region, and the
-- alarm of a battle.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/comforts.lua
--
-- SHOT_DIR gets a picture of each scene.  PART=<name> runs one part alone.
local Kit = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "kit.lua")
local M, U, check, equal = Kit.M, Kit.U, Kit.check, Kit.equal
local REPEL, SUPER = 86, 83
local RATTATA, HURT = 19, 1
local options, Sem

local function setOption(key, value)
  for _, row in ipairs(options.ROWS) do
    while row.key == key and options:get(key) ~= value do options:step(row, 1) end
  end
end

-- The mod's own RegionOptions, which its rows of OPTIONS belong to.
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

local function begin()
  Sem = require("src.core.game3.field_semantics")
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  local session = Kit.session()
  for slot = #session.party, 1, -1 do session.party[slot] = nil end
  M.Party.giveMon(session, RATTATA, 30, nil)
  findOptions()
  equal(options:get("repelAgain") .. " " .. options:get("quickHeal") .. " " .. options:get("lowHpBeep"),
    "on off short", "a new game starts with")
end

local function repelSteps() return tonumber(Sem.getVar(Kit.session(), "repelSteps")) or 0 end

-- The last step of a REPEL.
local function lastStep()
  Kit.go("EM_PETALBURG_CITY", 15, 16)
  Kit.finish()
  Kit.session().repelSteps = 1
  Sem.setVar(Kit.session(), "repelSteps", 1)
  Kit.said = {}
  Kit.step("down")
  check(Kit.waitFor(M.Message.isOpen, 120), "the REPEL ends")
end

local function asks()
  return Kit.press("a", M.Boxes.isOpen, 120)
end

local function repel()
  local bag = Kit.session().bag
  lastStep()
  Kit.finish("a")
  check(not Kit.wasSaid("Use another"), "with none in the bag it asks nothing")
  M.Bag.add(bag, REPEL, 1)
  M.Bag.add(bag, SUPER, 1)
  lastStep()
  check(asks(), "it asks")
  U.wait(20)
  Kit.shot("repel-asks")
  check(Kit.wasSaid("Use another REPEL?"), "for the weakest")
  Kit.tap("b", 40)
  Kit.finish("b")
  check(repelSteps() == 0 and M.Bag.has(bag, REPEL, 1), "B keeps it")
  lastStep()
  asks()
  Kit.tap("a", 60)
  Kit.shot("repel-used")
  Kit.finish("a")
  check(repelSteps() == 100 and not M.Bag.has(bag, REPEL, 1), "A uses it: " .. repelSteps())
  Kit.step("up")
  check(repelSteps() < 100, "and the player walks on: " .. repelSteps())
  setOption("repelAgain", "off")
  lastStep()
  Kit.finish("a")
  check(not Kit.wasSaid("Use another"), "with OFF it asks nothing")
  setOption("repelAgain", "on")
end

local function hurt()
  local mon = Kit.session().party[1]
  mon.hp = HURT
  return mon
end

-- Before the first person of a CENTER, who is its nurse.
local function nurse(map)
  local one = M.Space.ensureBundle().events[map].objects[1]
  Kit.go(map, one.x, one.y + 2, "up")
  Kit.finish()
end

local function heals(name, map)
  nurse(map)
  local mon = hurt()
  setOption("quickHeal", "on")
  Kit.press("a", M.Message.isOpen, 5)
  U.wait(140)
  check(mon.hp == mon.maxHp, name .. ": healed at once, " .. mon.hp)
  check(Kit.wasSaid("There! Your"), name .. ": with one line")
  check(not M.Boxes.isOpen(), name .. ": and no question")
  Kit.shot("nurse-" .. name)
  Kit.finish("a")
  check(not Kit.busy(), name .. ": the player walks on")
  hurt()
  setOption("quickHeal", "off")
  Kit.said = {}
  check(asks() and not Kit.wasSaid("There! Your"), name .. ": with OFF she asks")
  Kit.tap("down", 10) -- Kanto's does not take B for NO
  Kit.tap("a", 60)
  Kit.finish("b")
  check(not M.Boxes.isOpen(), name .. ": the question goes away")
  equal(mon.hp, HURT, name .. ": and NO is NO")
end

local function nurses()
  heals("hoenn", "EM_OLDALE_TOWN_POKEMON_CENTER_1F")
  heals("league", "EM_EVER_GRANDE_CITY_POKEMON_LEAGUE_1F")
  heals("kanto", "FR_VIRIDIAN_CITY_POKEMON_CENTER_1F")
  heals("sevii", "FR_TWO_ISLAND_POKEMON_CENTER_1F")
  if Kit.hasJohto() then heals("johto", "JO_CHERRYGROVE_CENTER") end
end

local function isBeeping() return M.Battle._lowHpSong == true end

-- One battle: the option is read at every moment.
local function beeps()
  Kit.go("EM_ROUTE101", 10, 10)
  Kit.finish()
  hurt()
  setOption("lowHpBeep", "off")
  M.Bridge.startWild(M.Runtime._mod, Kit.game, { species = RATTATA, level = 2 }, {})
  check(Kit.waitFor(M.Battle.isActive, 600), "a battle")
  U.wait(900)
  check(not isBeeping(), "OFF is silent")
  Kit.shot("beep-battle")
  setOption("lowHpBeep", "always")
  check(Kit.waitFor(isBeeping, 60), "ALWAYS sounds")
  local start = love.timer.getTime()
  while love.timer.getTime() - start < 4 do coroutine.yield() end
  check(isBeeping(), "and goes on after four seconds")
  setOption("lowHpBeep", "short")
  check(Kit.waitFor(function() return not isBeeping() end, 60), "SHORT is over by then")
  U.wait(120)
  check(not isBeeping(), "and stays quiet")
end

local PARTS = { repel = repel, nurses = nurses, beeps = beeps }
local only = PARTS[os.getenv("PART") or ""]
return Kit.run("comforts", only and { begin, only } or { begin, repel, nurses, beeps })
