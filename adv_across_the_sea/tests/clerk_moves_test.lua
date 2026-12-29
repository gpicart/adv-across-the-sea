-- What the TM clerk and the MOVE TUTOR of a house have with each badge, with
-- Advance Movesets and without it, on stand-ins for the engine's tables.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local ClerkTms, ClerkLessons = Kit.module("ClerkTms"), Kit.module("ClerkLessons")
local RegionTutors = Kit.module("RegionTutors")

-- The TMs: all the fifty, each once, never fewer with one more badge.
local COUNTS = { [0] = 10, 15, 20, 25, 30, 36, 36, 36, 50 }
for badges = 0, 8 do t.equal(#ClerkTms.items(badges), COUNTS[badges], badges .. " badges") end
for place, item in ipairs(ClerkTms.items(8)) do
  t.equal(item, 288 + place, "in order, with none missing")
end
local theirs = { [751] = { badge = 1 }, [799] = { badge = 8 } }
t.equal(#ClerkTms.items(0, theirs), 10, "theirs wait for their badges")
t.equal(ClerkTms.items(1, theirs)[16], 751, "and come after ours")
t.equal(#ClerkTms.items(8, theirs), 52, "all of them with eight")

-- Whether the other mod is there, and with its option on.
local isOn, mods = true, {}
local function find(id) return mods[id] end
t.equal(ClerkTms.others(find), nil, "without the mod")
local tutorMoves = { [101] = { badges = 0 }, [102] = { badges = 5 } }
local person = { isOn = function() return isOn end }
mods.adv_movesets = { exports = { tmClerk = person, tutor = person, machines = theirs, tutorMoves = tutorMoves } }
t.equal(ClerkTms.others(find), theirs, "with it")
isOn = false
t.equal(ClerkTms.others(find), nil, "with its option off")

local marts = { ensure = function() end, _byKey = {} }
local key = ClerkTms.add(marts)
ClerkTms.fill(marts, 3)
t.equal(#marts._byKey[key].items, 25, "what the engine sells")

-- The lessons: Emerald's thirty, each once, also in Kanto.
local moves, inKanto = {}, true
for number = 0, 29 do moves[number] = 1000 + number end
local learn = { TUTOR_MOVE_COUNT = 15, CAPE_BRINK = { [0] = { species = 3, tutor = 15, move = 338 } },
  tutorMoves = function() return moves end, tutorMove = function(tutor) return moves[tutor] or 5000 + tutor end,
  canLearnTutorMove = function(species, tutor) return species == 1 and tutor end,
  tutorMoveCount = function() return 30 end }
RegionTutors.install(learn, function() return inKanto end)
local lessons = ClerkLessons.new({ MoveLearn = learn }, find, RegionTutors)
lessons:install()
local all, once, before = lessons:all(), {}, 0
t.equal(#all, 30, "thirty lessons")
for _, lesson in ipairs(all) do
  t.check(not once[lesson.move] and lesson.move >= 1000 and lesson.move <= 1029, "each once")
  t.check(lesson.badges >= before, "those of fewer badges first")
  once[lesson.move], before = true, lesson.badges
end
t.equal(learn.tutorMove(215), 1015, "DYNAMICPUNCH, not FRENZY PLANT")
t.equal(learn.canLearnTutorMove(1, 215), 15, "asked by Emerald's number")
t.equal(learn.tutorMove(15), 338, "Cape Brink's are still there")
t.equal(learn.tutorMove(230), 5230, "a number of nobody's is the engine's")
isOn = true
all = lessons:all()
t.equal(#all, 32, "and those of the other mod")
t.equal(all[9].number, 101, "after ours of the same badges")
t.finish()
