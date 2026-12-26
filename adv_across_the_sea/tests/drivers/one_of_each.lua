-- One of each POKéMON of legend: what there is in each region before and
-- after RAIKOU, ENTEI, SUICUNE, LUGIA and HO-OH were caught somewhere else.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/one_of_each.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag = J.Kit, J.flag
local U, M, check, equal = Kit.U, Kit.M, Kit.check, Kit.equal
local TOWER, ROOF, HALL = "JO_TIN_TOWER_1F", "JO_TIN_TOWER_ROOF", "JO_WHIRL_ISLAND_CHAMBER"
local RAIKOU, SUICUNE, BIRDS = 243, 245, { LUGIA = 249, HO_OH = 250 }
local ROCKS = { { "FR_NAVEL_ROCK_SUMMIT", 9, 14, "HO_OH" }, { "FR_NAVEL_ROCK_BASE", 10, 18, "LUGIA" },
  { "EM_NAVEL_ROCK_TOP", 12, 14, "HO_OH" }, { "EM_NAVEL_ROCK_BOTTOM", 11, 18, "LUGIA" } }
local INIT_ROAMER, KANTO_STARTER, BULBASAUR = 20000 + 0x129, 0x24031, 2
local STILL = 30 -- frames for a picture to settle

local function setUp() J.begin("JO_ECRUTEAK_CITY", 46, 18) end

local function rocks(shot)
  for _, row in ipairs(ROCKS) do
    Kit.go(row[1], row[2], row[3], "up")
    U.wait(STILL)
    Kit.shot(shot .. "-" .. row[1])
  end
end

local function letLoose()
  Kit.go("FR_VIRIDIAN_CITY", 20, 20)
  M.Flags.setVar(M.Space.store, nil, KANTO_STARTER, BULBASAUR)
  require("src.core.game3.scripting.natives").ALLOW["special:" .. INIT_ROAMER](
    { pc = { listKey = "kanto:g3:driver" } }, {})
  check(Kit.session().roamer.active, "one of the three runs in Kanto: " .. Kit.session().roamer.species)
end

local function catch()
  local Dex, dex = require("src.core.game3.dex"), Kit.session().dex
  for _, species in ipairs({ RAIKOU, RAIKOU + 1, SUICUNE, BIRDS.LUGIA, BIRDS.HO_OH }) do Dex.setCaught(dex, species) end
  Kit.go("FR_ROUTE_1", 12, 20)
  equal(Kit.session().roamer.active, false, "nobody runs in Kanto anymore")
end

local function tower()
  Kit.go(TOWER, 7, 17, "up")
  U.wait(STILL)
  Kit.shot("tower")
  check(flag("RAIKOU_OFF_TIN") and flag("ENTEI_OFF_TIN"), "RAIKOU and ENTEI neither")
  check(flag("SUICUNE_OFF_TIN"), "SUICUNE is not at the TIN TOWER")
  Kit.step("up")
  Kit.waitFor(M.Message.isOpen, 1500)
  U.wait(90)
  Kit.shot("eusine")
  Kit.finish("a")
  Kit.waitFor(function() return flag("EUSINE_OFF_TIN") end, 900)
  check(not M.Battle.isActive() and J.var("TIN_TOWER") == 1, "there is no battle, and the story goes on")
end

local function find(place, x, y, item, met, name)
  Kit.setFlag(J.flagId(name .. "_OFF_" .. met), false) -- as after the feather was given
  Kit.go(place, x, y, "up")
  U.wait(STILL)
  Kit.shot(name)
  check(flag(name .. "_OFF_" .. met), "it is not there")
  Kit.step("up")
  Kit.waitFor(M.Message.isOpen, 300)
  U.wait(90)
  Kit.shot(name .. "-gone")
  Kit.finish("a")
  equal(J.has(item), 1, item)
  check(flag(name .. "_MET"), "and its story is over")
end

-- HO-OH comes down when somebody walks to the top.
local function top(row)
  Kit.go(row[1], row[2], row[3], "up")
  for _ = 1, 4 do Kit.step("up") end
  U.wait(300)
  check(not M.Battle.isActive() and not M.Message.isOpen(), "nobody comes down at " .. row[1])
end

local function johto()
  Kit.setFlag(J.flagId("BEASTS_GONE"))
  tower()
  find(ROOF, 11, 8, "ITEM_SACRED_ASH", "ROOF", "HO_OH")
  find(HALL, 9, 13, "ITEM_BIG_PEARL", "ISLANDS", "LUGIA")
end

local function before() rocks("before") end
local function after()
  rocks("after")
  top(ROCKS[1])
  top(ROCKS[3])
end

return Kit.run("one of each", { setUp, before, letLoose, catch, after, johto })
