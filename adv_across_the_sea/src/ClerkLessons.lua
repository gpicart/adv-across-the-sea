-- What the MOVE TUTOR of a house of the player's teaches: the thirty moves of
-- Emerald's own tutors, more with badges, and those of Advance Movesets'
-- tutors when it is in.  They are the engine's lessons under numbers of ours:
-- in Kanto three of Emerald's numbers are Cape Brink's (src/RegionTutors.lua).
local ClerkLessons = { NAMES = { "homeLessons" } }
ClerkLessons.__index = ClerkLessons

ClerkLessons.FIRST = 200 -- and Emerald's number

-- { badges, Emerald's numbers }, in the order they are shown.
ClerkLessons.ROWS = {
  { 0, { 7, 8, 18, 21, 26, 29, 16, 25 } }, -- MIMIC, METRONOME, SNORE, MUD-SLAP, DEFENSE CURL, FURY CUTTER...
  { 3, { 19, 20, 24, 17, 23, 5, 6, 11, 14 } }, -- ICY WIND, ENDURE, SLEEP TALK... THUNDER WAVE, SUBSTITUTE
  { 5, { 0, 13, 9, 22, 27, 28 } }, -- MEGA PUNCH, ROCK SLIDE, SOFTBOILED and the three punches
  { 8, { 1, 3, 4, 2, 10, 12, 15 } }, -- SWORDS DANCE, BODY SLAM, DOUBLE-EDGE... DYNAMICPUNCH
}

ClerkLessons.TALK = {
  { "say", "I know what every tutor teaches.\nLet's see who wants to learn!" }, { "call", "homeLessons" },
  { "say", "Come back any time. The more\nBADGES you win, the more I teach." },
}

-- `engine`: MoveLearn, Natives and Runtime; `find(id)`: another mod;
-- `abroad`: src/RegionTutors.lua; `open(session, done)`: the page
-- (src/LessonPage.lua).
function ClerkLessons.new(engine, find, abroad, open)
  return setmetatable({ engine = engine, find = find, abroad = abroad, open = open }, ClerkLessons)
end

-- The engine's words for our numbers: which move, and who learns it.
function ClerkLessons:install()
  local learn, first = self.engine.MoveLearn, ClerkLessons.FIRST
  local move, canLearn = learn.tutorMove, learn.canLearnTutorMove
  local function own(tutor)
    local number = (tonumber(tutor) or 0) - first
    return number >= 0 and learn.tutorMoves()[number] and number or nil
  end
  function learn.tutorMove(tutor)
    local number = own(tutor)
    if number then return learn.tutorMoves()[number] end
    return move(tutor)
  end
  function learn.canLearnTutorMove(species, tutor)
    local number = own(tutor)
    if not number then return canLearn(species, tutor) end
    return self.abroad.asEmerald(function() return canLearn(species, number) end)
  end
end

-- Those of Advance Movesets, while its tutors are there.
function ClerkLessons:others()
  local mod = self.find("adv_movesets")
  local exports = type(mod) == "table" and mod.exports or {}
  return exports.tutor and exports.tutor.isOn() and exports.tutorMoves or {}
end

-- All there are: { number, move, badges }, those with fewer badges first.
function ClerkLessons:all()
  local out, learn = {}, self.engine.MoveLearn
  local function add(number, badges)
    out[#out + 1] = { number = number, move = learn.tutorMove(number), badges = badges, place = #out }
  end
  for _, row in ipairs(ClerkLessons.ROWS) do
    for _, number in ipairs(row[2]) do add(ClerkLessons.FIRST + number, row[1]) end
  end
  local numbers, others = {}, self:others()
  for number in pairs(others) do numbers[#numbers + 1] = number end
  table.sort(numbers)
  for _, number in ipairs(numbers) do add(number, others[number].badges) end
  table.sort(out, function(a, b)
    if a.badges ~= b.badges then return a.badges < b.badges end
    return a.place < b.place
  end)
  return out
end

function ClerkLessons:handlers()
  return { homeLessons = function(ctx, adapters)
    return self.engine.Natives.yieldHost(ctx, adapters, function(done)
      self.open(self.engine.Runtime.getSession(), done)
    end)
  end }
end

return ClerkLessons
