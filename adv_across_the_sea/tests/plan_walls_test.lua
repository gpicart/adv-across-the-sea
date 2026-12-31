-- The walls inside of the rooms that are written with letters: each face is
-- two rows high, as those of the walls around, and nothing solid stands on
-- the row of floor that a wall covers by half.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Furniture, Johto = Kit.module("Furniture"), Kit.module("Johto")
local PlanWalls, ThinWalls = Kit.module("PlanWalls"), Kit.module("ThinWalls")

local PLAN = { ".....", "..#..", "..#..", "..#..", "....." }

t.equal(PlanWalls.inner(PLAN, 2, 1), "top", "from above, over its face")
t.equal(PlanWalls.inner(PLAN, 2, 2), "high", "the first row of its face")
t.equal(PlanWalls.inner(PLAN, 2, 3), "low", "and the second")
t.equal(PlanWalls.inner(PLAN, 1, 3), nil, "and floor beside it")

local function isInner(x, y) return PlanWalls.inner(PLAN, x, y) ~= nil end
local covered = {}
for at in pairs(ThinWalls.behind(PLAN, isInner).pixels) do
  local x, y = at % 80, math.floor(at / 80)
  covered[math.floor(x / 16) .. "," .. math.floor(y / 8)] = true
end
t.check(covered["2,1"], "the lower half of the cell behind it")
covered["2,1"] = nil
t.equal(next(covered), nil, "and nothing else")

-- The cells of a place that something solid takes.
local function solids(place)
  local out = {}
  for _, row in ipairs(place.things or {}) do
    for line, letters in ipairs(Furniture.pieces[row[1]].solid or {}) do
      for column = 1, #letters do
        if letters:sub(column, column) == "#" then
          out[row[2] + column - 1 .. "," .. row[3] + line - 1] = row[1]
        end
      end
    end
  end
  return out
end

local function looksAt(place)
  local plan, solid = place.room.plan, solids(place)
  for y = 0, #plan - 1 do
    for x = 0, #plan[1] - 1 do
      local where = ("%s %d,%d"):format(place.id, x, y)
      if PlanWalls.inner(plan, x, y) == "low" then
        t.equal(PlanWalls.inner(plan, x, y - 1), "high", where .. ": a face of two rows")
      end
      if PlanWalls.inner(plan, x, y + 1) and not PlanWalls.inner(plan, x, y) then
        t.equal(solid[x .. "," .. y], nil, where .. ": nothing cut by the wall")
      end
    end
  end
end

for _, place in ipairs(Johto.places) do
  local style = place.room and place.room.plan and Furniture.plans[place.room.walls]
  if style and (style.pair or style.over) then looksAt(place) end
end

t.finish()
