-- Which TM BUGSY gives: Advance Movesets' U-TURN, only when it can be used.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BugsysMachine, OwnScripts = Kit.module("BugsysMachine"), Kit.module("OwnScripts")

local RESULT = 0x800D
local vars, mod = {}, nil
local engine = { Space = {}, Flags = { setVar = function(_, _, var, value) vars[var] = value end } }
local special = BugsysMachine.new(engine, function(id) return id == "adv_movesets" and mod or nil end)
  :handlers().bugsysMachine

local function answer(exports)
  vars, mod = {}, exports and { exports = exports }
  special({})
  return vars[RESULT]
end

local machines = { [766] = { id = "ICE_FANG" }, [768] = { id = "U_TURN" } }
local function on() return true end

t.equal(answer(nil), 0, "without the mod there is none")
t.equal(answer({ newMoves = on }), 0, "nor with one from before its TMs")
t.equal(answer({ machines = machines, newMoves = function() return false end }), 0, "nor with NEW MOVES off")
t.equal(vars[OwnScripts.GIFT], nil, "and nothing is given")
t.equal(answer({ machines = machines, newMoves = on }), 1, "with it there is")
t.equal(vars[OwnScripts.GIFT] .. " " .. vars[OwnScripts.GIFTS], "768 1", "one of U-TURN")

t.finish()
