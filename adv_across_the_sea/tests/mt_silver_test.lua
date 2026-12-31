-- Route 28 and MT. SILVER: all that is there can be reached, its top only by
-- the stairs, and who may go there.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Reach = dofile("adv_across_the_sea/tests/reach.lua")
local SilverPass, WestDoor = Kit.module("SilverPass"), Kit.module("WestDoor")

local road, foot = Kit.module("PlaceRoute28"), Kit.module("PlaceMtSilver")
local cave = {}
for _, map in ipairs(Kit.module("PlaceSilverCave")) do cave[map.id] = map end

local GATE, SHORE = { 33, 8 }, 16 -- before its door, and how many rows higher the road is than the foot
local onRoad = Reach.reached(road, GATE[1], GATE[2])
t.check(onRoad["7,6"], "the house of Route 28")
t.check(onRoad["0,14"], "and its way out to the west")
local onFoot = Reach.reached(foot, 39, 14 + SHORE)
t.check(onFoot["24,20"], "the CENTER of MT. SILVER")
t.check(onFoot["18,12"], "and the mouth of its cave")

cave[foot.id] = foot
local seen = Reach.everything(t, cave, foot, 18, 12)
t.check(seen.JO_MT_SILVER_TOP["9,11"], "up to who waits at the top")
local top = cave.JO_MT_SILVER_TOP
t.check(not Reach.reached({ grid = top.grid:gsub("n", "E") }, 9, 32)["9,11"], "but by the stairs alone")
local falls = cave.JO_MT_SILVER_2F
local dry = Reach.reached({ grid = falls.grid:gsub("[WO]", "#") }, 17, 30)
t.check(dry["11,6"], "without getting wet")
t.check(not dry["13,22"] and not dry["23,4"], "which the two small rooms ask for")

local told, played, won = nil, nil, { true, true, true }
local leagues = {}
for i = 1, 3 do leagues[i] = function() return won[i] end end
local pass = SilverPass.new({ Space = {}, Flags = { setVar = function(_, _, _, value) told = value end } }, leagues,
  { get = function() return played end })
local function asked(name) pass:handlers()[name]({}) return told end
t.equal(asked("silverPass"), SilverPass.YES, "the CHAMPION of the three goes on")
for i = 1, 3 do
  won[i] = false
  t.equal(asked("silverPass"), SilverPass.NO, "and not without number " .. i)
  won[i] = true
end
t.equal(asked("whoWaits"), SilverPass.RED, "RED waits at the top")
played = "red"
t.equal(asked("whoWaits"), SilverPass.LEAF, "or LEAF, for who plays as him")
t.equal(pass:name(), "leaf", "who is seen there, too")

-- A floor of 2x4 and a mat lent by another of 3 columns.
local function layout(width, height, mark)
  local cells = {}
  for i = 1, width * height do cells[i] = mark .. i - 1 end
  return { width = width, height = height, cells = cells }
end
local wider = WestDoor.cells(layout(2, 4, "own"), layout(3, 8, "mat"), 2)
t.equal(#wider, 12, "a column more")
t.equal(table.concat({ wider[1], wider[2], wider[3] }, " "), "mat0 own0 own1", "dark but where the door is")
t.equal(table.concat({ wider[7], wider[8], wider[9] }, " "), "mat15 mat16 own5", "and there its mat")

t.finish()
