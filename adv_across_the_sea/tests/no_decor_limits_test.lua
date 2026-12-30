-- No list of decorations is ever full, and dolls past the fourteen of a map.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
Kit.constants()
local NoDecorLimits, MoreDolls = Kit.module("NoDecorLimits"), Kit.module("MoreDolls")
local Box = require("src.core.game3.rse.decoration_inventory")
local Decor = require("src.core.game3.rse.decoration")
local Base = require("src.core.game3.rse.secret_base")
local DESK, DOLL = 1, 2
Box.install({ decorations = { { category = 0 }, { category = 6 } }, categoryNames = {} })

t.equal(NoDecorLimits.placesOf({}, 10) .. " " .. NoDecorLimits.placesOf({ 1, 1 }, 2), "10 10", "more when it is full")
t.equal(NoDecorLimits.placesOf({ 1, 0, 1 }, 2), 3, "and not before")

local drawn = {}
local font = { measure = function(words) return #words * 6 end,
  draw = function(words, x) drawn[#drawn + 1] = words .. "@" .. x end }
local screen = { draw = function() font.draw("12/20", 70) font.draw("DESK", 8) end }
NoDecorLimits.install({ DecorBox = Box, DecorScreen = screen, Decorations = Decor, Font = font, SecretBase = Base })
screen.draw()
t.equal(table.concat(drawn, " "), "12@88 DESK@8", "how many there are, at the same edge")

-- The PC.
local session = {}
local bought = 0
for _ = 1, 45 do if Box.add(DESK, session) then bought = bought + 1 end end
t.equal(bought .. " " .. Box.count(session), "45 45", "all that are bought are kept")
t.check(Box.checkSpace(DESK, session) and Box.checkSpace(DOLL, session), "and there is always room")
Box.remove(DESK, session)
t.equal(Box.count(session), 44, "one less")
t.equal(Box.countInCategory(0, {}), 0, "another game starts with none")

-- Where they are put.
local function putMany(isBedroom)
  for i = 1, 40 do
    local list = Decor.context(session, isBedroom)
    if not Decor.hasSpace(list) or not Decor.record(list, DESK, i % 16, 3) then return i end
  end
  return "all"
end
t.equal(putMany(false) .. " " .. putMany(true), "all all", "forty in the base and in the bedroom")
local inBase, inRoom = Decor.inUse(session, 0)
t.check(inBase[40] and not inBase[41] and inRoom[41] and inRoom[44], "each is known to be there")
local friend = Base.base(session, 1)
t.equal(#friend.decorations, Decor.MAX_SECRET_BASE, "and the engine can look at a friend's")

-- The dolls.
local people, last = {}, 0
local objects = { addRuntimeObject = function(map, who)
    last = last + 1
    people[last] = map .. " " .. who.graphicsId .. " " .. who.x .. "," .. who.y
    return last
  end, removeRuntimeObject = function(id) people[id] = nil end }
local function count()
  local all = 0
  for _ in pairs(people) do all = all + 1 end
  return all
end
local items, pos = {}, {}
for i = 1, 20 do items[i], pos[i] = DOLL, Decor.encodePos(i % 16, 2) end
local decor = { context = function() return { items = items, pos = pos } end, isSprite = function() return true end,
  info = function() return { tiles = { 700 } } end, decodePos = Decor.decodePos,
  isBeh = function(_, name) return name:find("LARGE") ~= nil end,
  putAwayIteration = function(list, marked, i)
    if marked[i + 1] then list.items[marked[i + 1].idx] = 0 end
    return { flagId = 0 }
  end }
local base = { curMapIsSecretBase = function() return false end, fieldGrid = function() return {
    behavior = function() return 1 end } end, hideDecorationSprites = function() end,
  initDecorationSprites = function()
    local first = {}
    for i = 1, 14 do first[i] = i end
    return 14, first
  end, setDecoration = function() end, onMapLoad = function() return true end,
  decorationFlagRange = function() return 1, 14 end }
MoreDolls.new({ Decorations = decor, Map = { current = "HOME" }, Objects = objects, SecretBase = base,
  Runtime = { getSession = function() return session end } }):install(function() return 0 end)
base.initDecorationSprites(0, {})
t.equal(count() .. " " .. people[1], "6 HOME 700 15,2", "those the map has nobody for")
base.initDecorationSprites(0, {})
t.equal(count(), 6, "once, however often they are shown")
base.setDecoration(DOLL, 9, 9)
t.equal(count(), 7, "one more is put")
decor.putAwayIteration({ items = items, pos = pos }, { { idx = 15 } }, 0)
t.equal(count(), 6, "and one is put away")
base.hideDecorationSprites()
t.equal(count(), 0, "all gone")
objects._defs = {}
base.onMapLoad({}, nil, "continue")
t.equal(count(), 0, "a saved game that goes on elsewhere")
for i = 1, 14 do objects._defs[i] = { flag = i } end
base.onMapLoad({}, nil, "door")
t.equal(count(), 0, "the map's own scripts show them on coming in")
base.onMapLoad({}, nil, "continue")
t.equal(count(), 5, "and on going on with a saved game they are shown again")
t.finish()
