-- The takeover of Goldenrod's RADIO TOWER: that the shutters under the city
-- can be passed, that the news waits for seven badges, what closes a room, and
-- the salon of the two brothers.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local SwitchDoors, Haircuts, RoomGates = Kit.module("SwitchDoors"), Kit.module("Haircuts"), Kit.module("RoomGates")
local RadioNews, Johto = Kit.module("RadioNews"), Kit.module("Johto")

local places = {}
for _, place in ipairs(Johto.places) do places[place.id] = place end

-- The steps of a switch, done on a list of flags; every question is a yes.
local function run(flags, steps)
  for _, step in ipairs(steps) do
    if step[1] == "set" then flags[step[2]] = true
    elseif step[1] == "clear" then flags[step[2]] = nil
    elseif step[1] == "ask" then run(flags, step.yes)
    elseif step[1] == "ifSet" then run(flags, flags[step[2]] and step.yes or step.no or {}) end
  end
end

local ROOM = places.JO_GOLDENROD_SWITCH_ROOM
local START, GOAL = { 24, 4 }, { 23, 10 }

-- Whether one walks from the stairs to the WAREHOUSE.
local function passes(flags)
  local shut, seen, todo = {}, {}, { START }
  for _, gate in ipairs(RoomGates.of(ROOM)) do
    for _, cell in ipairs(gate.cells) do
      if cell.solid and not flags[gate[1]] then shut[cell[1] .. "," .. cell[2]] = true end
    end
  end
  while #todo > 0 do
    local x, y = unpack(table.remove(todo))
    local row, key = ROOM.room.plan[y + 1], x .. "," .. y
    local floor = row and row:sub(x + 1, x + 1):find("[.:]") or (x == GOAL[1] and y == GOAL[2])
    if floor and not shut[key] and not seen[key] then
      seen[key] = true
      for _, step in ipairs({ { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } }) do
        todo[#todo + 1] = { x + step[1], y + step[2] }
      end
    end
  end
  return seen[GOAL[1] .. "," .. GOAL[2]] ~= nil
end

local function after(...)
  local flags = {}
  for _, number in ipairs({ ... }) do
    run(flags, number == 4 and SwitchDoors.emergency() or SwitchDoors.switch(number))
  end
  return flags
end
t.check(not passes({}), "the shutters close the way")
t.check(passes(after(3, 2, 1)), "3, 2 and 1 open it")
t.check(not passes(after(1, 2, 3)), "and the other way round they don't")
t.check(passes(after(4)), "the EMERGENCY switch does, too")
t.check(not passes(after(4, 4)), "until it is turned off")
local function opened(flags)
  local count = 0
  for i = 1, 11 do count = count + (flags["DOOR_" .. i] and 1 or 0) end
  return count
end
t.equal(opened(after(4)), 11, "it opens every shutter")
t.equal(opened(after(4, 1, 2)), 11, "and the others move none while it is on")
t.check(after(4, 1).SWITCH_1, "nor do they move themselves")
t.equal(opened(after(4, 4)), 0, "off, it shuts them all")
local old = { EMERGENCY = true, SWITCH_1 = true, DOOR_3 = true }
run(old, SwitchDoors.switch(1))
t.equal(opened(old), 11, "a game saved with it on, and shutters down, has them open")

-- Each switch is drawn off, and on over it.
local isDrawn = {}
for _, gate in ipairs(ROOM.gates) do if gate.after then isDrawn[gate[1]] = gate end end
for _, flag in ipairs({ "SWITCH_1", "SWITCH_2", "SWITCH_3", "EMERGENCY" }) do
  t.check(isDrawn[flag], flag .. " is seen when it is on")
  local gate, isThere = isDrawn[flag], false
  for _, thing in ipairs(ROOM.things) do
    isThere = isThere or thing[1] .. "On" == gate[2] and thing[2] == gate[3] and thing[3] == gate[4]
  end
  t.check(isThere, flag .. " is seen in the same place when it is off")
end

local every = {}
for _, gate in ipairs(ROOM.gates) do every[gate[1]] = true end
t.check(passes(every), "with all of them open there is a way")

-- The news.
local BADGES = { "ZEPHYR_BADGE", "HIVE_BADGE", "PLAIN_BADGE", "FOG_BADGE", "STORM_BADGE", "MINERAL_BADGE",
  "GLACIER_BADGE" }
local news, flags = RadioNews.after("…"), { RADIO_ROCKETS_OFF = true }
for i, badge in ipairs(BADGES) do
  run(flags, news.yes)
  t.check(flags.RADIO_ROCKETS_OFF, (i - 1) .. " badges are few")
  flags[badge] = true
end
run(flags, news.yes)
t.check(not flags.RADIO_ROCKETS_OFF and flags.CITY_AWAY, "with seven, TEAM ROCKET is in the TOWER")

-- What closes a way has its own blocks, after those of the room.
local tower = places.JO_RADIO_TOWER_3F
local blocks = Kit.module("RoomBlocks").new(tower)
local cells = blocks.gates[1].cells
t.check(#cells > 0, "the shutter of the third floor")
for i, cell in ipairs(cells) do
  t.check(blocks.list[cell.shut].shut, "its block " .. i)
  local under = blocks.list[cell.open].cell
  t.check(under.x == cell[1] and under.y == cell[2], "and that of the floor under it")
end
-- The shutter goes from the wall behind to the one in front, with nothing left
-- to walk by, and its picture ends where the floor does.
local closed, column = {}, cells[1][1]
for _, cell in ipairs(cells) do closed[cell[2]] = cell.solid end
for y = 0, #tower.room.plan - 1 do
  t.equal(closed[y] or false, blocks:cell(column, y).coll == 0, "the shutter closes the floor of row " .. y)
end
local shutter = Kit.module("Furniture").pieces[tower.gates[1][2]].draw()
t.equal(shutter.height, (cells[#cells][2] - cells[1][2] + 1) * 16, "it is as long as its cells")
t.check(shutter.pixels[(shutter.height - 1) * shutter.width + 8], "and reaches the wall in front")

for id, place in pairs(places) do
  if place.room then t.check(#Kit.module("RoomBlocks").new(place).list < 1024, id .. " has few enough blocks") end
end

-- The way up behind the shutter: nobody gets past those who guard it, not even
-- by a turn round them, and beaten where they stand they leave it free.
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local function guards(id, from, to, names)
  local place = places[id]
  local walk, people = Reach.floorOf(place, Kit.module("RoomBlocks")), {}
  for _, who in ipairs(place.people) do people[who[2] .. "," .. who[3]] = true end
  t.check(Reach.among(walk, people, from[1], from[2])[to], id .. ": there is a way to " .. to)
  for _, who in ipairs(place.people) do
    if names[who.name] then
      local seen = setmetatable({}, { __index = people })
      for steps = 1, who.sight do seen[who[2] .. "," .. who[3] + steps] = true end
      t.check(not Reach.among(walk, seen, from[1], from[2])[to], id .. ": " .. who.name .. " sees who goes by")
    end
  end
end
guards("JO_RADIO_TOWER_4F", { 17, 2 }, "14,2", { radio10 = true, proton = true })
guards("JO_RADIO_TOWER_3F", { 2, 2 }, "13,2", { marc = true })

-- Who stands before a counter has the head on the cell of it: nothing we draw
-- is over the people where nobody walks.
local RoomPainter, Furniture = Kit.module("RoomPainter"), Kit.module("Furniture")
local WIDE, HIGH = 16, 16
for name, piece in pairs(Furniture.pieces) do
  if piece.draw and piece.solid and not piece.frames then
    local painter = RoomPainter.new({ grid = { width = WIDE, height = HIGH },
      place = { room = { open = {} }, things = { { name, 0, 0 } } } })
    local isClear = true
    for at in pairs(painter.over) do
      local x, y = math.floor(at % painter.width / 16), math.floor(at / painter.width / 16)
      if (piece.solid[y + 1] or ""):sub(x + 1, x + 1):find("[#cp]") then isClear = false end
    end
    t.check(isClear, name .. " leaves the heads of who is before it")
  end
end

-- The PC of the entrance is touched by who stands under it.
local entrance = Kit.module("RoomBlocks").new(places.JO_RADIO_TOWER_1F)
t.equal(entrance:cell(1, 1).behavior, 0x83, "the PC")
t.equal(entrance:cell(1, 2).coll, 0, "and the floor under it")
local set, screen
Kit.module("RoomPcs").install({ PcAnim = { setter = function(change) set = change end },
  Map = { current = "JO_RADIO_TOWER_1F" }, Field = { setMetatile = function(...) screen = { ... } end } }, Johto.places)
set(1, 1, 98, true)
t.check(not screen, "its picture stays as we draw it")

-- The salon.
local vars, mon = { [0x8004] = 2 }, { friendship = 250 }
local clock = os.time({ year = 2026, month = 5, day = 6, hour = 12 })
local salon = Haircuts.new(Johto, {
  Flags = { getVar = function(_, _, var) return vars[var] or 0 end,
    setVar = function(_, _, var, value) vars[var] = value end },
  Space = {}, Runtime = { getSession = function() return { party = { mon } } end },
}, function() return clock end, function() return 0.99 end)
local handlers = salon:handlers()
local function answer(name) handlers[name]({}) return vars[0x800D] end
t.equal(answer("haircutReady"), 1, "the brother is free")
t.equal(answer("haircut"), 3, "it looks delighted")
t.equal(mon.friendship, 255, "as fond as it can be")
t.equal(answer("haircutReady"), 0, "one a day")
vars[0x8004] = 1
t.equal(answer("haircutReady"), 1, "his brother is another matter")
vars[0x8004], clock = 2, clock + 24 * 60 * 60
t.equal(answer("haircutReady"), 1, "and tomorrow he is free again")

-- The brothers take turns, as they always did: never both, and nobody on Mondays.
local TURNS = { 2, 0, 1, 2, 1, 2, 1 }
local sunday = os.time({ year = 2026, month = 5, day = 3, hour = 12 })
for day, who in ipairs(TURNS) do
  clock = sunday + (day - 1) * 24 * 60 * 60
  t.equal(answer("whoseTurn"), who, "whose turn it is, day " .. day)
end
local tunnel, off = places.JO_GOLDENROD_UNDERGROUND, {}
for _, person in ipairs(tunnel.people) do off[person.name] = person.hidden end
t.check(tunnel.arrives == Haircuts.ARRIVES, "it is settled on the way in")
local cases = Haircuts.ARRIVES[3].cases
t.equal(cases[1][1][2], off.older, "the first to be seen is the older one")
t.equal(cases[2][1][2], off.younger, "and the second, the younger one")
t.equal(Haircuts.ARRIVES[1][2], off.older, "neither of them is there before: the older one")
t.equal(Haircuts.ARRIVES[2][2], off.younger, "nor the younger one")

t.finish()
