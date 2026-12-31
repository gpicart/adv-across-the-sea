-- The GS BALL: where it is, and what the shrine of ILEX FOREST does with it.
-- PROF. OAK gives it to a CHAMPION of any region, KURT studies it for a day,
-- and in the shrine it brings CELEBI, once a day until it is caught.  What
-- everybody says is in src/GsBallStory.lua, and CELEBI's coming and going in
-- src/CelebiVisit.lua.
local OwnCalendar = require((...):gsub("[^.]+$", "") .. "OwnCalendar")

local GsBall = {}
GsBall.__index = GsBall

--   gsOak      1 when it is time to give it
--   gsKurt     1 the player brings it, 2 KURT is at it, 3 he is done
--   gsShrine   1 the player has it, 2 it brings CELEBI today, 3 not again
--              today, 4 it was caught
--   gsToday    remembers the day
--   gsLevel    CELEBI's, as one of LEVELS
GsBall.NAMES = { "gsOak", "gsKurt", "gsShrine", "gsToday", "gsLevel", "celebiComes", "celebiGoes", "celebiEnds" }
-- What the variable of the story says.
GsBall.NOBODY, GsBall.OAK_GAVE, GsBall.KURT_HAS, GsBall.KURT_GAVE, GsBall.IN_SHRINE, GsBall.CAUGHT = 0, 1, 2, 3, 4, 5
GsBall.MAP = "JO_ILEX_FOREST"
-- By how many BADGES of all the regions, from the first LEAGUE on.
GsBall.LEVELS = { { level = 30 }, { from = 12, level = 40 }, { from = 16, level = 50 }, { from = 24, level = 60 } }

-- `regions`: { league(), badges() } of each; `now()`: as os.time gives it.
function GsBall.new(region, engine, regions, now)
  local vars = region.story.vars
  return setmetatable({ engine = engine, regions = regions, now = now or OwnCalendar.now,
    state = region.vars + vars.GS_BALL, day = region.vars + vars.GS_DAY }, GsBall)
end

function GsBall:get(var) return self.engine.Flags.getVar(self.engine.Space.store, nil, var) or 0 end
function GsBall:isToday() return self:get(self.day) == OwnCalendar.today(self.now) end

-- Whether PROF. OAK has it for the player.
function GsBall:isWaiting()
  if self:get(self.state) ~= GsBall.NOBODY then return false end
  for _, region in ipairs(self.regions) do
    if region.league() then return true end
  end
  return false
end

function GsBall:withKurt()
  local state = self:get(self.state)
  if state == GsBall.OAK_GAVE then return 1 end
  return state == GsBall.KURT_HAS and (self:isToday() and 2 or 3) or 0
end

function GsBall:atShrine()
  local state = self:get(self.state)
  if state == GsBall.KURT_GAVE then return 1 end
  if state == GsBall.IN_SHRINE then return self:isToday() and 3 or 2 end
  return state == GsBall.CAUGHT and 4 or 0
end

-- The forest waits for something: there are lights around the shrine.
function GsBall:isRestless()
  local shrine = self:atShrine()
  return shrine == 1 or shrine == 2
end

function GsBall:isInShrine() return self:get(self.state) >= GsBall.IN_SHRINE end

function GsBall:level()
  local badges, number = 0, 1
  for _, region in ipairs(self.regions) do badges = badges + region.badges() end
  for i, row in ipairs(GsBall.LEVELS) do
    if badges >= (row.from or 0) then number = i end
  end
  return number
end

-- `visit`: src/CelebiVisit.lua.
function GsBall:show(visit) self.visit = visit end

function GsBall:handlers()
  local function set(ctx, var, value) self.engine.Flags.setVar(self.engine.Space.store, ctx, var, value) end
  local function tells(value)
    return function(ctx)
      set(ctx, OwnCalendar.RESULT, value())
      return false
    end
  end
  local function plays(name)
    return function(ctx)
      local isOver = false
      self.engine.Natives.awaitState(ctx, function() return isOver end)
      self.visit:play(name, function() isOver = true end)
      return false
    end
  end
  return {
    gsOak = tells(function() return self:isWaiting() and 1 or 0 end),
    gsKurt = tells(function() return self:withKurt() end),
    gsShrine = tells(function() return self:atShrine() end),
    gsLevel = tells(function() return self:level() end),
    gsToday = function(ctx) set(ctx, self.day, OwnCalendar.today(self.now)) return false end,
    celebiComes = plays("comes"), celebiGoes = plays("goes"),
    celebiEnds = function() self.visit:stop() return false end,
  }
end

return GsBall
