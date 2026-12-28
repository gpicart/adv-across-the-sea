-- The side of KURT's workshop where he and his granddaughter live
-- (src/KurtsWorkshop.lua): the low table, cushions, a scroll and a photo.
local folder = (...):gsub("[^.]+$", "")
local Tones = require(folder .. "KurtsTones")

local KurtsHome = {}

local INK, WOOD, PAPER, RED = Tones.INK, Tones.WOOD, Tones.PAPER, Tones.RED

local function oval(c, tone, x, y, w, h)
  for dy = -h, h do
    for dx = -w, w do
      if (dx / (w + 0.4)) ^ 2 + (dy / (h + 0.4)) ^ 2 <= 1 then c:dot(tone, x + dx, y + dy) end
    end
  end
end

-- A cushion with its middle at x, y.
function KurtsHome.cushion(c, tones, x, y)
  oval(c, INK, x, y + 1, 9, 6)
  oval(c, tones[3], x, y + 1, 8, 5)
  oval(c, tones[2], x, y, 8, 5)
  oval(c, tones[1], x - 1, y - 1, 6, 3)
  oval(c, tones[2], x, y, 5, 3)
  c:box(tones[3], x - 1, y, 2, 1)
end

local TEAPOT = { "....oo.....", "..oooooo...", ".ogGGggdoo.", "ogGgggggdoo", "ogggggggdo.", ".oggggddo..",
  "..oooooo..." }
local CUP = { ".ooo.", "owTwo", "owwso", ".ooo." }

function KurtsHome.table(c, x, y)
  oval(c, INK, x, y + 6, 17, 11)
  oval(c, WOOD[4], x, y + 5, 16, 10)
  oval(c, INK, x, y + 1, 17, 11)
  oval(c, WOOD[3], x, y, 16, 10)
  oval(c, WOOD[2], x, y, 15, 9)
  oval(c, WOOD[1], x - 3, y - 3, 9, 4)
  oval(c, WOOD[2], x - 1, y - 2, 9, 4)
  c:stamp(TEAPOT, { o = INK, g = { 99, 156, 132 }, G = { 173, 214, 181 }, d = { 66, 107, 107 } }, x - 5, y - 7)
  local cup = { o = INK, w = PAPER[1], s = PAPER[3], T = { 148, 181, 82 } }
  c:stamp(CUP, cup, x - 11, y + 2)
  c:stamp(CUP, cup, x + 5, y + 3)
end

-- PROF. OAK, young, with a BALL, and KURT.
local PHOTO = {
  "yyyyyyyyyyyyy", "yBBBBBBBBBBBy", "yBBnnnBBgggBy", "yBnnnnBgggggy", "yBnfffBgfffgy", "yBBfffBBfffBy", "yBwwwwwBbbbby",
  "yBwwRwwbbbbby", "yBwwWwwbbbbby", "yyyyyyyyyyyyy",
}

function KurtsHome.photo(c, x, y)
  c:box(INK, x - 1, y - 1, 15, 12)
  c:stamp(PHOTO, { y = { 239, 198, 82 }, B = { 173, 214, 231 }, n = { 123, 82, 57 }, g = { 173, 173, 189 },
    f = { 255, 214, 173 }, w = { 247, 247, 255 }, b = { 74, 107, 181 }, R = RED[2], W = { 222, 222, 231 } }, x, y)
end

-- A scroll with a branch of APRICORNS.
function KurtsHome.scroll(c, x, y)
  c:box(INK, x, y, 14, 25)
  c:box(Tones.CLOTH[2], x + 1, y + 1, 12, 22)
  c:box(PAPER[1], x + 2, y + 4, 10, 15)
  c:box(PAPER[2], x + 10, y + 4, 2, 15)
  c:box(WOOD[4], x - 1, y, 16, 2)
  c:box(WOOD[4], x - 1, y + 22, 16, 3)
  c:box(WOOD[2], x - 1, y + 22, 16, 1)
  for i = 0, 7 do c:box(INK, x + 3 + i, y + 7 + math.floor(i * i / 16), 1, 1) end
  c:box(RED[2], x + 5, y + 9, 3, 3)
  c:box(RED[1], x + 5, y + 9, 1, 1)
  c:box({ 239, 189, 66 }, x + 8, y + 13, 3, 3)
  c:box(INK, x + 9, y + 10, 1, 3)
end

local PINE = { "....gggg........", "..gGGggdgg......", ".gGgggdddgg.....", "..ggdddgg.gggg..",
  "....tt..gGGggdg.",  ".....tt.ggggddgg", "......ttt.gggg..",
  ".ggg...ttt......", "gGGggg.ttt......", ".gdddgtttt......", "......tttt......",
  "..oooooooooooo..", "..oRRRRRRRRrro..", "...oRRRRRRrro...", "...oooooooooo..." }

function KurtsHome.pine(c, x, y)
  c:stamp(PINE, { g = { 57, 115, 74 }, G = { 123, 181, 90 }, d = { 41, 82, 74 }, t = Tones.TIMBER[3], o = INK,
    R = { 74, 115, 165 }, r = { 57, 82, 132 } }, x, y)
end

return KurtsHome
