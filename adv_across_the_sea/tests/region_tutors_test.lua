-- Who teaches what in a region, on a stand-in for the engine's MoveLearn.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local inKanto = false
local learn = {
  TUTOR_MOVE_COUNT = 15,
  CAPE_BRINK = { [0] = { species = 3, tutor = 15, move = 338 } },
  tutorMove = function(tutor) return 100 + tutor end,
  canLearnTutorMove = function() return "host" end,
  tutorMoveCount = function() return 30 end,
}
Kit.module("RegionTutors").install(learn, function() return inKanto end)

t.check(learn.tutorMove(15) == 115 and learn.canLearnTutorMove(3, 15) == "host", "in Hoenn, Emerald's")
t.equal(learn.tutorMoveCount(), 30, "and all of them")
inKanto = true
t.equal(learn.tutorMove(15), 338, "in Kanto, FRENZY PLANT")
t.check(learn.canLearnTutorMove(3, 15) == true and learn.canLearnTutorMove(6, 15) == false, "only for VENUSAUR")
t.equal(learn.tutorMoveCount(), 15, "for the first of the team")
t.check(learn.tutorMove(3) == 103 and learn.canLearnTutorMove(6, 3) == "host", "the rest are the same in both games")
local asked = Kit.module("RegionTutors").asEmerald(function() return learn.tutorMove(15) end)
t.check(asked == 115 and learn.tutorMove(15) == 338, "Emerald's own, when it is asked for them")
t.finish()
