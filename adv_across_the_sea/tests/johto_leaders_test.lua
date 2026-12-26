-- Johto's GYM LEADERS, its LEAGUE, Ethan and Lyra on the map: each drawing is
-- whole, keeps to the colours of a GBA sprite and comes out as a sheet of nine
-- steps, in the middle of it.  Ethan and Lyra are no bigger than Red or May.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnPictures = Kit.module("Johto"), Kit.module("OwnPictures")
local Leaders, League = Kit.module("JohtoLeaders"), Kit.module("LeagueCast")
local NAMES = { "falkner", "bugsy", "whitney", "morty", "chuck", "jasmine", "pryce", "clair" }
local TWO, THREE = { "will", "karen" }, { "koga", "bruno", "lance" }
local COMMON, WIDE, HEIGHT, FRAMES, COLORS = 16, 32, 32, 9, 15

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
for _, name in ipairs(TWO) do check(name, League[name]) end

-- Who is seen as in the player's own games: nothing of them is in the mod.
local INK = "\1\2\3\255"
local CLEAR_LINE, BODY_LINE = ("\0"):rep(COMMON * 4), INK:rep(COMMON)
local STANDING = CLEAR_LINE:rep(11) .. BODY_LINE:rep(20) .. CLEAR_LINE
local asked = {}
pictures:borrow(function(who)
  asked[who.lent] = who.from or "emerald"
  return STANDING:rep(FRAMES + 11)
end)
local function lineOf(sheet, frame, y)
  local at = ((frame - 1) * HEIGHT + y) * #BODY_LINE
  return sheet:sub(at + 1, at + #BODY_LINE)
end
for _, name in ipairs(THREE) do
  t.check(not League[name].head and not League[name].still, name .. " is not drawn here")
  t.equal(#pictures:walk(name), #STANDING * FRAMES, name .. " has nine frames")
  t.equal(asked[League[name].lent], "kanto", name .. " is Kanto's")
end
t.equal(pictures:walk("sudowoodo"), STANDING:rep(FRAMES), "the odd tree is as in its game")
t.equal(asked.OBJ_EVENT_GFX_SUDOWOODO, "emerald", "which is Emerald")
local lance, half = pictures:walk("lance"), COMMON * 4 / 2
t.equal(lance:sub(1, #STANDING * 3), STANDING:rep(3), "LANCE stands as in FireRed")
for frame = 4, FRAMES do t.equal(lineOf(lance, frame, 11), CLEAR_LINE, "and goes down a line in step " .. frame) end
t.equal(lineOf(lance, 4, 31), CLEAR_LINE:sub(1, half) .. BODY_LINE:sub(1, half), "with the left foot up")
t.equal(lineOf(lance, 5, 31), BODY_LINE:sub(1, half) .. CLEAR_LINE:sub(1, half), "and then the right one")
t.equal(lineOf(lance, 4, 29):sub(1, 4), "\0\0\0\255", "which keeps its outline")
t.equal(lineOf(lance, 8, 31), BODY_LINE, "from the side both are down")

-- Those of the story in battle: whole, and in the colours of a GBA picture.
local Story, size = Kit.module("StoryPortraits"), 64
for name, art in pairs(Story) do
  t.check(Johto.drawn.portraits[name] == art, name .. " has a picture in battle")
  t.check(count(art.colors) <= COLORS, name .. " has at most fifteen colours")
  checkRows(art.rows, art.colors, size - art.x, name)
  t.check(art.y + #art.rows <= size, name .. " fits the picture")
end
t.equal(count(Story), 8, "eight of them")
t.check(Leaders.jasmine.step, "JASMINE walks out of the lighthouse")
t.finish()
