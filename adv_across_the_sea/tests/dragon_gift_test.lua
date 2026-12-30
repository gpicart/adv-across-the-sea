-- The MASTER's DRATINI: its IVs, and EXTREMESPEED for who answered right.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local DragonGift, OwnScripts = Kit.module("DragonGift"), Kit.module("OwnScripts")
Kit.constants() -- and the engine's modules from here on
local DayCare = require("src.core.game3.daycare")
require("src.core.game3.pokemon").movePp = function() return 5 end -- there is no ROM to read it from

local WRAP, LEER, WAVE, TWISTER, SPEED = 35, 43, 86, 239, 245
local known, asked = {}, nil
local engine = {
  Space = {}, GameVersion = { get = function() return "emerald" end }, DayCare = DayCare,
  Flags = { getVar = function(_, _, id) return id == OwnScripts.ARGUMENT and asked or 0 end },
  Constants = { of = function()
    return { moves = { byName = { MOVE_LEER = LEER, MOVE_EXTREME_SPEED = SPEED } } }
  end },
  Pokemon = { moveIdAt = function(mon, slot) return mon.moves[slot] end,
    applyStats = function(mon) mon.maxHp = 40 + mon.ivs.hp end },
  Party = { giveMonToPlayer = function(session)
    if session.full then return 2 end
    local mon = { moves = { unpack(known) }, pp = {}, maxPp = {}, ivs = {}, hp = 1 }
    for slot, move in ipairs(known) do mon.pp[slot], mon.maxPp[slot] = move, move end
    for _, stat in ipairs({ "hp", "atk", "def", "spa", "spd", "spe" }) do mon.ivs[stat] = 0 end
    return 0, mon
  end },
}
local gift = DragonGift.new(engine)
gift:install()
local special, give = gift:handlers().dragonGift, engine.Party.giveMonToPlayer

local function given(kind, moves, session)
  known, asked = moves, kind
  if kind then special({}) end
  local _, mon = give(session or {})
  return mon
end
local function perfect(mon)
  local count = 0
  for _, iv in pairs(mon.ivs) do count = count + (iv == 31 and 1 or 0) end
  return count
end
local function moves(mon) return table.concat(mon.moves, " ") end

local USUAL = { WRAP, LEER, WAVE, TWISTER }
for _ = 1, 50 do
  local mon = given(DragonGift.SWIFT, USUAL)
  t.equal(perfect(mon), 3, "three perfect IVs")
  t.equal(mon.hp, mon.maxHp, "and its HP are full")
end
local swift, plain = given(DragonGift.SWIFT, USUAL), given(DragonGift.PLAIN, USUAL)
t.equal(moves(swift), "35 86 239 245", "EXTREMESPEED in the place of LEER, as in Crystal")
t.equal(table.concat(swift.pp, " ", 1, 3), "35 86 239", "each move keeps its PP")
t.equal(moves(plain), "35 43 86 239", "the usual ones after a wrong answer")
t.equal(perfect(plain), 3, "with the same IVs")
t.equal(moves(given(DragonGift.SWIFT, { LEER, WRAP })), "43 35 245 0", "with room nothing is forgotten")
t.equal(moves(given(DragonGift.SWIFT, { WRAP, 1, 2, 3 })), "1 2 3 245", "without LEER, the first one")

t.equal(given(DragonGift.SWIFT, USUAL, { full = true }), nil, "no room, no DRATINI")
local other = given(nil, USUAL)
t.check(perfect(other) == 0 and moves(other) == "35 43 86 239", "any other POKéMON is left as it is")
t.finish()
