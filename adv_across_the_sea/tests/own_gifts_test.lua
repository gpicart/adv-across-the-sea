-- What is given in the scenes and talks of Johto is given once: each one is
-- walked by all of its ways, and then again as the first time left it.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto = Kit.module("Johto")

-- These are given again on purpose: what is paid for, or another day's.
local AGAIN = {
  ["JO_KURTS_HOUSE 1"] = "the BALLS of the APRICORNS that he was given",
  ["JO_NATIONAL_PARK_GATE scene 1"] = "the contest's prize", ["JO_NATIONAL_PARK_GATE scene 2"] = "the same",
  ["JO_ROUTE_36_GATE scene 1"] = "the same", ["JO_ROUTE_36_GATE scene 2"] = "the same",
  ["JO_GOLDENROD_CITY moves"] = "for coins", ["JO_GOLDENROD_GAME_CORNER machines"] = "for coins",
  ["JO_GOLDENROD_GAME_CORNER mons"] = "for coins",
  ["JO_RADIO_TOWER_1F lucky"] = "one for each week's number", ["JO_RADIO_TOWER_2F desk"] = "for BUENA's points",
}

local GIVES = { item = true, gift = true, mon = true, egg = true }
local PAYS = { pay = true, take = true, swap = true, picked = true }
local ENDS = { stop = true, go = true, ride = true, theirs = true }
local EITHER = { ask = true, ifFacing = true, ifLyra = true, ifDay = true, ifFond = true, ifAnswer = true,
  ifMoney = true, ifCoins = true }
local NONE = {}

local function copy(from)
  local out = {}
  for key, value in pairs(from) do out[key] = value end
  return out
end

-- What is known of the world at a moment of a script.
local function clone(state)
  return { flags = copy(state.flags), vars = copy(state.vars), has = copy(state.has), given = copy(state.given),
    gone = copy(state.gone), paid = state.paid, over = state.over }
end
local function new() return { flags = {}, vars = {}, has = {}, given = {}, gone = {} } end

local function key(state)
  local out = { tostring(state.paid), tostring(state.over) }
  for _, name in ipairs({ "flags", "vars", "has", "given", "gone" }) do
    for word, value in pairs(state[name]) do out[#out + 1] = name .. word .. "=" .. tostring(value) end
  end
  table.sort(out)
  return table.concat(out, ";")
end

local walk

-- A state in each of the two ways of a question, or in the only one when the
-- answer is already known.
local function fork(step, state, names, name)
  local known = state[names][name]
  local out = {}
  for _, answer in ipairs({ true, false }) do
    if known == nil or known == answer then
      local other = clone(state)
      other[names][name] = answer
      local steps = answer and step.yes or not answer and step.no or NONE
      for _, last in ipairs(walk(steps, other)) do out[#out + 1] = last end
    end
  end
  return out
end

local function ways(lists, state)
  local out = {}
  for _, steps in ipairs(lists) do
    for _, last in ipairs(walk(steps, clone(state))) do out[#out + 1] = last end
  end
  return out
end

local function give(step, state)
  local got = clone(state)
  local what = step[1] .. " " .. tostring(step[2])
  if step[1] == "item" then got.has[step[2]] = true end
  if not got.paid then got.given[what] = true end
  local out = walk(step.yes or NONE, got)
  if step.no then
    for _, last in ipairs(walk(step.no, clone(state))) do out[#out + 1] = last end
  end
  return out
end

local function cases(step, state)
  local lists = { step.no or NONE }
  for _, steps in ipairs(step.cases or NONE) do lists[#lists + 1] = steps end
  return ways(lists, state)
end

local function change(step, state)
  local name = step[1]
  if name == "set" or name == "clear" then state.flags[step[2]] = name == "set"
  elseif name == "var" then
    for word in pairs(state.vars) do
      if word:find(step[2] .. " ", 1, true) == 1 then state.vars[word] = false end
    end
    state.vars[step[2] .. " " .. step[3]] = true
  elseif name == "more" then
    for word in pairs(state.vars) do
      if word:find(step[2] .. " ", 1, true) == 1 then state.vars[word] = nil end
    end
  elseif name == "leave" then state.gone[step[2]] = true
  elseif PAYS[name] or name == "coins" and step[2] < 0 then state.paid = true
  elseif ENDS[name] then state.over = true end
  return { state }
end

local function one(step, state)
  local name = step[1]
  if state.over then return { state } end
  if GIVES[name] then return give(step, state) end
  if name == "ifSet" then return fork(step, state, "flags", step[2]) end
  if name == "ifIs" then return fork(step, state, "vars", step[2] .. " " .. step[3]) end
  if name == "ifItem" then return fork(step, state, "has", step[2]) end
  if EITHER[name] then return ways({ step.yes or NONE, step.no or NONE }, state) end
  if name == "fight" then return ways({ step.won or NONE, step.lost or NONE }, state) end
  if name == "wild" then return ways({ step.yes or NONE, step.no or NONE, NONE }, state) end
  if name == "call" or name == "screen" then return cases(step, state) end
  if name == "trio" then return ways({ step.kanto or NONE, step.johto or NONE, step.hoenn or NONE }, state) end
  if name == "purse" or name == "dark" then return walk({ unpack(step, 2) }, state) end
  return change(step, state)
end

function walk(steps, state)
  local states = { state }
  for _, step in ipairs(steps) do
    local after, seen = {}, {}
    for _, each in ipairs(states) do
      for _, last in ipairs(one(step, each)) do
        local id = key(last)
        if not seen[id] then seen[id], after[#after + 1] = true, last end
      end
    end
    states = after
  end
  return states
end

-- The next time that the same words are said.
local function again(state)
  local out = clone(state)
  out.given, out.paid, out.over = {}, nil, nil
  return out
end

local function repeated(first, steps, who, found)
  for _, state in ipairs(first) do
    if next(state.given) and not (who and state.gone[who]) then
      for _, last in ipairs(walk(steps, again(state))) do
        for what in pairs(last.given) do
          if state.given[what] then found[what] = true end
        end
      end
    end
  end
end

local count = 0
local function check(where, first, steps, who)
  local found = {}
  repeated(first, steps, who, found)
  count = count + 1
  for what in pairs(found) do
    t.check(AGAIN[where], where .. ": " .. what .. " is given once")
  end
end

local function start(scene)
  local state = new()
  if scene.var then state.vars[scene.var .. " " .. scene.is] = true end
  return state
end

-- A scene comes again while its variable is as it was.
local function checkScene(place, scene, number)
  local first = {}
  for _, state in ipairs(walk(scene.steps, start(scene))) do
    if not scene.var or state.vars[scene.var .. " " .. scene.is] ~= false then first[#first + 1] = state end
  end
  check(place.id .. " scene " .. number, first, scene.steps)
end

local function checkPeople(place)
  for number, row in ipairs(place.people or NONE) do
    local where = place.id .. " " .. (row.name or number)
    if type(row.talk) == "table" then
      check(where, walk(row.talk, new()), row.talk, row.name)
      if row.won then check(where, walk(row.won, new()), row.talk, row.name) end
    end
  end
end

for _, place in ipairs(Johto.places) do
  checkPeople(place)
  for number, sign in ipairs(place.signs or NONE) do
    if type(sign[3]) == "table" then check(place.id .. " sign " .. number, walk(sign[3], new()), sign[3]) end
  end
  for number, scene in ipairs(place.scenes or NONE) do checkScene(place, scene, number) end
end
for _, visit in ipairs(Kit.module("TrainVisits")) do checkPeople(visit) end
t.check(count > 300, "all of them are walked: " .. count)

t.finish()
