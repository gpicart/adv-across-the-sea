-- The end of JESSIE, JAMES and MEOWTH: what is said fits, everybody has a cell
-- of their own in each port, the scripts go where they say, and the week of
-- the rematch.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Story, Scenes, Rematch = Kit.module("HeistStory"), Kit.module("HeistScenes"), Kit.module("RocketRematch")
local Back = Kit.module("JessieBack")

local MONDAY = os.time({ year = 2026, month = 12, day = 28, hour = 12 })
local DAY = 86400

local function box(words, what)
  local lines = select(2, words:gsub("\n", "")) + 1
  t.check(lines <= 2, what .. ": two lines")
end

local texts = {}
for name, words in pairs(Story.texts) do
  if type(words) == "string" then
    texts["heist:" .. name] = true
    Kit.fits(t, words, name)
  else
    for who, line in pairs(words) do box(line, name .. " " .. who) end
  end
end
for name, words in pairs(Rematch.TEXTS) do Kit.fits(t, words, "rematch " .. name) end

-- Each scene, as the game gets it.
local scenes = Scenes.new({ song = function() return { op = "playbgm" } end }, nil, nil)
local specials = { arrive = 1, rob = 2, enter = 3, fight = 4, pairAway = 5, trioAway = 6 }
for _, port in ipairs(Story.ports) do
  local scripts, used = scenes:scripts(port, specials), {}
  for name, rows in pairs(scripts) do
    for _, row in ipairs(rows) do
      if row.op == "goto" or row.op == "goto_if" then
        t.check(scripts[row.target], name .. " goes to " .. row.target)
      end
      if row.op == "loadword" then t.check(texts[row.value], name .. " says " .. tostring(row.value)) end
      if row.op == "special" then used[row[1]] = true end
    end
  end
  for name, number in pairs(specials) do t.check(used[number], port.id .. " plays " .. name) end
end

-- Nobody falls on the player, on another or where the other two will stand.
for _, port in ipairs(Story.ports) do
  for _, spot in ipairs(port.spots) do
    local taken = { [spot.x .. "," .. spot.y] = "the player" }
    for _, who in ipairs({ "james", "jessie" }) do taken[port.at[who].x .. "," .. port.at[who].y] = "the pair" end
    for who, at in pairs(Scenes.landings(port, { cellX = spot.x, cellY = spot.y })) do
      local cell = at.x .. "," .. at.y
      t.check(not taken[cell], ("%s: %s falls on %s"):format(port.id, who, tostring(taken[cell])))
      taken[cell] = who
    end
  end
end

-- A battle of two has three POKéMON of each at most.
for _, teams in ipairs({ Story.teams, Rematch.TEAMS }) do
  for who, team in pairs(teams) do t.check(#team >= 1 and #team <= 3, who .. "'s team") end
end

for game, count in pairs({ emerald = 4, firered = 5 }) do
  t.equal(#Back[game].frames, count, "JESSIE's back in " .. game)
  for _, frame in ipairs(Back[game].frames) do t.check(frame.y + #frame.rows <= 64, "it fits its picture") end
end

-- Once a week, from Monday on.
local clock, isOn, store = MONDAY, false, { vars = {}, flags = {} }
local rematch = Rematch.new({ engine = { Space = { store = store } } }, function() return isOn end,
  function() return clock end)
t.equal(rematch:news(), nil, "no number before the end")
rematch:refresh(store)
t.check(store.flags[Rematch.HIDDEN], "and nobody by the GYM")
isOn = true
rematch:refresh(store)
t.check(rematch:news() == "waits" and not store.flags[Rematch.HIDDEN], "then they wait")
store.vars[Rematch.WEEK] = rematch:week()
clock = MONDAY + 6 * DAY
rematch:refresh(store)
t.check(rematch:news() == "rests" and store.flags[Rematch.HIDDEN], "one battle until Sunday")
clock = MONDAY + 7 * DAY
t.equal(rematch:news(), "waits", "and another on Monday")
t.finish()
