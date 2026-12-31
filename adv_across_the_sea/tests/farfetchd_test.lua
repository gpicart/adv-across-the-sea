-- The FARFETCH'D of Ilex Forest: every run of it goes over free cells, never
-- over the player or somebody else, and ends where it is told; and from its
-- first place all the others can be got to.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local t = Kit.new()
local Run, Forest = Kit.module("FarfetchdRun"), Kit.module("PlaceIlexForest")

local WAYS = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
local ENTRANCE = { 7, 43 }
local reached = Reach.reached(Forest, ENTRANCE[1], ENTRANCE[2])

local taken = {}
for _, who in ipairs(Forest.people) do
  if who.name ~= "duck" then taken[who[2] .. "," .. who[3]] = who.name or who[1] end
end

local function follow(x, y, ways, player, name)
  for i, word in ipairs(ways) do
    local move, way = word:match("^(%a+) (%a+)$")
    local far = move == "leap" and 2 or move == "run" and 1 or 0
    x, y = x + WAYS[way][1] * far, y + WAYS[way][2] * far
    local cell = x .. "," .. y
    t.check(reached[cell], name .. " step " .. i .. " is on free ground: " .. cell)
    t.check(cell ~= player and not taken[cell], name .. " step " .. i .. " goes over nobody: " .. cell)
  end
  return x .. "," .. y
end

local seen, queue = { [1] = true }, { 1 }
for _, place in ipairs(queue) do
  local x, y = unpack(Run.PLACES[place])
  for looks, way in pairs(Run.RUNS[place] and WAYS or {}) do
    local player = (x - way[1]) .. "," .. (y - way[2])
    if reached[player] then
      local run = Run.RUNS[place][looks] or Run.RUNS[place].other
      local name = "from place " .. place .. ", the player looking " .. looks
      t.equal(follow(x, y, run.ways, player, name), table.concat(Run.PLACES[run.place], ","), name .. ", it gets there")
      if not seen[run.place] then
        seen[run.place] = true
        queue[#queue + 1] = run.place
      end
    end
  end
end
t.equal(#queue, #Run.PLACES, "it can be in all of its places")

t.finish()
