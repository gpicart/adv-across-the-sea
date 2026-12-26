-- Johto's GYM LEADERS, its LEAGUE, Ethan and Lyra on the map: each drawing is
-- whole, keeps to the colours of a GBA sprite and comes out as a sheet of nine
-- steps, in the middle of it.  Ethan and Lyra are no bigger than Red or May.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnPictures = Kit.module("Johto"), Kit.module("OwnPictures")
local Leaders, League = Kit.module("JohtoLeaders"), Kit.module("LeagueCast")
local NAMES = { "falkner", "bugsy", "whitney", "morty", "chuck", "jasmine", "pryce", "clair" }
local FIVE = { "will", "koga", "bruno", "karen", "lance" }
local COMMON, WIDE, HEIGHT, FRAMES, COLORS = 16, 32, 32, 9, 15
local HEROES_HEIGHT = 20

local function widthOf(who) return who.wide and WIDE or COMMON end

local function count(list)
  local n = 0
  for _ in pairs(list) do n = n + 1 end
  return n
end

local function checkRows(rows, colors, width, what)
  for i, row in ipairs(rows) do
    t.equal(#row, #rows[1], what .. " line " .. i .. " is as wide as the first")
    for letter in row:gmatch("[^.]") do t.check(colors[letter], what .. " has a colour for " .. letter) end
  end
  t.check(#rows[1] <= width, what .. " fits the sheet")
end

local function checkDrawing(name, leader)
  t.check(count(leader.colors) <= COLORS, name .. " has at most fifteen colours")
  for part, views in pairs({ head = leader.head, stand = leader.stand, step = leader.step }) do
    t.equal(#views, part == "step" and 4 or 3, name .. " has every " .. part)
    for view, rows in ipairs(views) do checkRows(rows, leader.colors, widthOf(leader), name .. " " .. part .. view) end
  end
  for view = 1, 3 do
    t.check(#leader.head[view] + #leader.stand[view] < HEIGHT, name .. " is not taller than the sheet")
  end
end

-- The first line of a frame that has something on it, from the feet up.
local function feetOf(sheet, frame, width)
  local line = width * 4
  for y = HEIGHT - 1, 0, -1 do
    local at = ((frame - 1) * HEIGHT + y) * line
    if sheet:sub(at + 1, at + line):find("[^%z]") then return y end
  end
end

t.equal(count(Leaders), #NAMES, "eight leaders")
local pictures = OwnPictures.new(Johto.drawn, Johto.sprites)
local function check(name, leader)
  checkDrawing(name, leader)
  t.check(Johto.drawn.cast[name] == leader, name .. " is one of Johto's people")
  local sheet = pictures:walk(name)
  t.equal(#sheet, widthOf(leader) * HEIGHT * FRAMES * 4, name .. " has nine frames")
  for frame = 1, 3 do
    t.equal(feetOf(sheet, frame, widthOf(leader)), HEIGHT - 2, name .. " stands on the last line but one")
  end
end
for _, name in ipairs(NAMES) do check(name, Leaders[name]) end
for _, name in ipairs(FIVE) do check(name, League[name]) end
for name, hero in pairs(Kit.module("JohtoHeroes")) do
  check(name, hero)
  t.check(not hero.wide, name .. " takes one cell")
  for view = 1, 3 do t.equal(#hero.head[view] + #hero.stand[view], HEROES_HEIGHT, name .. " is as tall as May") end
end
t.check(League.lance.step, "LANCE walks")
t.check(Leaders.jasmine.step, "JASMINE walks out of the lighthouse")
t.finish()
