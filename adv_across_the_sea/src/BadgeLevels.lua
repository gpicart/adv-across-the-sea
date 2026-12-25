-- LEVELS BY BADGES: how strong a region is for a player who comes from
-- another one.  What the badges of the other regions add up to says where the
-- region begins and ends; a badge of its own changes nothing in it, because
-- its game already grows by them.
local BadgeLevels = {}

local LEAGUE = 9 -- a region's points once its League is won; before, its badges
local TOP = 100
-- The levels a region's game goes through: its first trainers and its League.
local FIRST, LAST = 5, 60
-- What those two are, by points.  Past the last row they stay there.
BadgeLevels.BY_POINTS = {
  { 12, 61 }, { 18, 62 }, { 22, 63 }, { 27, 64 }, { 32, 65 }, { 37, 66 }, { 41, 68 }, { 45, 70 }, { 54, 75 },
}

-- `regions`: RegionRows' list.  The points of all of them but `here`.
function BadgeLevels.points(regions, here)
  local points = 0
  for _, region in ipairs(regions) do
    if region.id ~= here then points = points + (region.league() and LEAGUE or region.badges()) end
  end
  return points
end

-- What a level of the region's game is with those points: never lower.
function BadgeLevels.raised(level, points)
  local row = BadgeLevels.BY_POINTS[math.min(points, #BadgeLevels.BY_POINTS)]
  if not row then return level end
  local first, last = row[1], row[2]
  local slope = level < FIRST and 1 or (last - first) / (LAST - FIRST)
  local new = math.floor(first + (level - FIRST) * slope + 0.5)
  return math.min(TOP, math.max(level, new))
end

return BadgeLevels
