-- The leap of RAIKOU, ENTEI and SUICUNE (src/BeastLeap.lua).
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local BeastLeap = Kit.module("BeastLeap")

local FIRST, HIGH, NORMAL = 1000, {}, {}
local objects = { JUMP_Y = { high = HIGH, normal = NORMAL } }
function objects.scriptJump(person, _, distance)
  if person.moving then return false end
  person.stepFrames = distance * 16
  person.jumpArc = { table = HIGH, shift = distance - 1, frames = distance * 16 }
  return true
end
BeastLeap.install(objects, { OBJ_EVENT_GFX_RAIKOU = 1, OBJ_EVENT_GFX_ENTEI = 2, OBJ_EVENT_GFX_SUICUNE = 3 }, FIRST)

local function leaps(picture, distance)
  local person = { graphicsId = picture }
  t.check(objects.scriptJump(person, "down", distance), "it jumps")
  return person
end
local suicune = leaps(FIRST + 3, 2)
t.equal(suicune.stepFrames, 16, "two cells in the time of one")
t.check(suicune.jumpArc.frames == 16 and suicune.jumpArc.shift == 0 and suicune.jumpArc.table == NORMAL,
  "and its arc goes with it")
t.equal(leaps(FIRST + 3, 1).jumpArc.table, HIGH, "a jump of one cell is the engine's")
t.equal(leaps(3, 2).stepFrames, 32, "and so is anybody else's")
t.check(not objects.scriptJump({ graphicsId = FIRST + 3, moving = true }, "down", 2), "nor does it jump twice at once")
t.finish()
