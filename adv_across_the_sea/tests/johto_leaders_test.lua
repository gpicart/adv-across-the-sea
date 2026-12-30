-- Johto's GYM LEADERS, its LEAGUE, those of its story, Ethan and Lyra on the
-- map: each drawing is whole, keeps to the colours of a GBA sprite and comes
-- out as a sheet of nine steps, in the middle of it.  Ethan and Lyra are no
-- bigger than Red or May.
local Kit = dofile("adv_across_the_sea/tests/kit.lua")
local t = Kit.new()
local Johto, OwnPictures = Kit.module("Johto"), Kit.module("OwnPictures")
local People, League = Kit.module("JohtoPeople"), Kit.module("LeagueCast")
local NAMES = { "falkner", "bugsy", "whitney", "morty", "chuck", "jasmine", "pryce", "clair",
  "will", "karen", "archer", "ariana", "petrel", "proton", "eusine", "kimono", "sage", "kurt", "dragonMaster",
  "elm", "silver" }
local THREE = { "koga", "bruno", "lance" }
-- Lines that CHUCK's and JASMINE's hair stands over a head of the common height.
local TUFT = { chuck = 1, jasmine = 2 }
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

local function checkDrawing(name, one)
  t.check(count(one.colors) <= COLORS, name .. " has at most fifteen colours")
  t.equal(#one.views, 3, name .. " has three views")
  for view, rows in ipairs(one.views) do
    checkRows(rows, one.colors, widthOf(one), name .. " view " .. view)
    t.check(#rows >= 19 and #rows <= 20 + (TUFT[name] or 0), name .. " is as tall as FireRed's people")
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
for _, name in ipairs(NAMES) do check(name, People[name]) end

for _, name in ipairs({ "ampharos", "dratini" }) do
  local one = Kit.module("JohtoCast")[name]
  t.check(count(one.colors) <= COLORS, name .. " has at most fifteen colours")
  checkRows(one.still, one.colors, widthOf(one), name)
end
local red = Kit.module("JohtoCast").redGyarados
local moving, frame = pictures:walk("redGyarados"), WIDE * HEIGHT * 4
t.check(count(red.colors) <= COLORS, "the red GYARADOS has at most fifteen colours")
t.equal(#moving, frame * red.turns, "and a picture for each of its turns")
t.check(moving:sub(1, frame) ~= moving:sub(frame * 30 + 1, frame * 31), "it opens its mouth")
local dragonite = pictures:walk("dragonite")
local view = #dragonite / FRAMES
t.equal(dragonite:sub(view + 1, view * 2), dragonite:sub(1, view),
  "DRAGONITE is seen from the front, not from behind")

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

-- Who teaches moves is Emerald's BLACK BELT in other clothes.
local Cast, WHITE, BODY = Johto.drawn.cast, "\255\255\255\255", BODY_LINE:sub(1, 4)
local dressed = OwnPictures.new(Johto.drawn, 0)
dressed:borrow(function() return (WHITE .. BODY .. CLEAR_LINE:sub(9)):rep(HEIGHT * FRAMES) end)
local tutor = dressed:walk("moveTutor")
t.equal(Cast.moveTutor.lent, "OBJ_EVENT_GFX_BLACK_BELT", "a tutor is a BLACK BELT")
t.equal(#tutor, #STANDING * FRAMES, "with nine frames")
t.equal(tutor:sub(1, 4), string.char(206, 156, 255, 255), "his white is violet")
t.equal(tutor:sub(5, #BODY_LINE), BODY .. CLEAR_LINE:sub(9), "and what is no cloth stays as it was")

local lance, half = pictures:walk("lance"), COMMON * 4 / 2
t.equal(lance:sub(1, #STANDING * 3), STANDING:rep(3), "LANCE stands as in FireRed")
for frame = 4, FRAMES do t.equal(lineOf(lance, frame, 11), CLEAR_LINE, "and goes down a line in step " .. frame) end
t.equal(lineOf(lance, 4, 31), CLEAR_LINE:sub(1, half) .. BODY_LINE:sub(1, half), "with the left foot up")
t.equal(lineOf(lance, 5, 31), BODY_LINE:sub(1, half) .. CLEAR_LINE:sub(1, half), "and then the right one")
t.equal(lineOf(lance, 4, 29):sub(1, 4), "\0\0\0\255", "which keeps its outline")
t.equal(lineOf(lance, 8, 31), BODY_LINE, "from the side both are down")
local jasmine, frameSize = pictures:walk("jasmine"), WIDE * HEIGHT * 4
t.check(jasmine:sub(-frameSize) ~= jasmine:sub(frameSize * 2 + 1, frameSize * 3),
  "JASMINE walks out of the lighthouse")

-- The leaders and those of the story in battle: whole, and in the colours of a
-- GBA picture.
local Story, size = Kit.module("StoryPortraits"), 64
local function checkPortrait(name, art)
  t.check(count(art.colors) <= COLORS, name .. " has at most fifteen colours")
  checkRows(art.rows, art.colors, size - art.x, name)
  t.check(art.y + #art.rows <= size, name .. " fits the picture")
end
for name, art in pairs(Story) do
  t.check(Johto.drawn.portraits[name] == art, name .. " has a picture in battle")
  checkPortrait(name, art)
end
for i = 1, 8 do checkPortrait(NAMES[i], Johto.drawn.portraits[NAMES[i]]) end
t.equal(count(Story), 9, "nine of them")
t.finish()
