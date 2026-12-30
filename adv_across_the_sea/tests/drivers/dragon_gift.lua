-- The DRATINI of the DRAGON SHRINE's MASTER: a wrong answer is remembered, and
-- what it knows and its IVs with one and without.
--
--   EMERALD_ROM=<path> FIRERED_ROM=<path> tools/driver.sh adv_across_the_sea/tests/drivers/dragon_gift.lua
local J = dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "johto_kit.lua")
local Kit, flag, var = J.Kit, J.flag, J.var
local U, M = Kit.U, Kit.M
local Pokemon = require("src.core.game3.pokemon")
local SHRINE = "JO_DRAGON_SHRINE"
local SWIFT, LEER = 245, 43 -- EXTREMESPEED's number, and LEER's

local function setUp() J.begin(SHRINE, 5, 5) end

local function talk()
  Kit.go(SHRINE, 5, 4, "up")
  U.wait(30)
  Kit.tap("a", 60)
end

local function doubt()
  J.setVar("DRAGONS", 1)
  talk()
  Kit.press("a", M.Boxes.isOpen, 60)
  U.wait(120)
  Kit.tap("a", 40) -- "tools": yes
  Kit.finish("a")
  Kit.check(flag("MASTER_DOUBTED"), "the wrong answer is remembered")
  Kit.equal(var("DRAGONS"), 1, "and he goes on waiting")
end

local function newest() return M.Session.party[#M.Session.party] end

local function perfect(mon)
  local count = 0
  for _, iv in pairs(mon.ivs) do count = count + (iv == 31 and 1 or 0) end
  return count
end

local function gift(what)
  local before = #M.Session.party
  J.setVar("DRAGONS", 3)
  talk()
  Kit.finish("a")
  Kit.equal(#M.Session.party, before + 1, "a DRATINI " .. what)
  Kit.equal(var("DRAGONS"), 4, "only one")
  local mon, moves = newest(), {}
  for slot = 1, 4 do moves[slot] = tostring(Pokemon.moveIdAt(mon, slot)) end
  print("DRATINI " .. what .. ": moves " .. table.concat(moves, " ") .. ", perfect IVs " .. perfect(mon))
  Kit.check(perfect(mon) >= 3, "three perfect IVs")
  Kit.equal(mon.hp, mon.maxHp, "healthy")
  return mon
end

local function plain()
  local mon = gift("after a wrong answer")
  Kit.check(not Pokemon.knowsMove(mon, SWIFT), "without EXTREMESPEED")
  Kit.check(Pokemon.knowsMove(mon, LEER), "and with LEER")
end

local function swift()
  Kit.setFlag(J.flagId("MASTER_DOUBTED"), false)
  local mon = gift("without one")
  Kit.check(Pokemon.knowsMove(mon, SWIFT), "with EXTREMESPEED")
  Kit.check(not Pokemon.knowsMove(mon, LEER), "in the place of LEER")
end

return Kit.run("dragon_gift", { setUp, doubt, plain, swift })
