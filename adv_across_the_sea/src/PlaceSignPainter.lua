-- The sign with the name of a place (src/PlaceSign.lua): a tag of the
-- POKéPAD's leather with a paper to write on, and a drawing of the kind of
-- place it is.
local folder = (...):gsub("[^.]+$", "")
local PadPainter = require(folder .. "PadPainter")
local PassPainter = require(folder .. "PassPainter")

local PlaceSignPainter = {}

local C, round = PadPainter.COLORS, PadPainter.round
PlaceSignPainter.HEIGHT = 27
-- Of the paper, inside the leather, and the width of the drawing's window.
PlaceSignPainter.PAPER = { x = 5, y = 5, height = 16, window = 20 }
local PAPER, SHADOW = PlaceSignPainter.PAPER, 2

-- Each on its sky, 18 by 14.
PlaceSignPainter.KINDS = {
  town = { sky = "9cd8f4", ground = "78c05c", colors = { r = "d85840", d = "983828", w = "f8f0d8", b = "6c4a2c",
    g = "88c8f0", s = "d8ccac" }, rows = {
      "..................", "..................", "........dd........", ".......drrd.......", "......drrrrd......",
      ".....drrrrrrd.....", "....drrrrrrrrd....", "...ddddddddddd....", "....wwwwwwwws.....", "....wggwwbbws.....",
      "....wggwwbbws.....", "....wwwwwbbws.....", "..................", ".................." } },
  city = { sky = "a8d4f0", ground = "8c98a8", colors = { a = "4c68a0", b = "2c4474", y = "f8e078", c = "6c84ac",
    e = "d4e8f8" }, rows = {
      "..................", ".......aab........", ".......ayb........", ".......aab..cce...", "..cce..ayb..cye...",
      "..cye..aab..cce...", "..cce..ayb..cye...", "..cye..aab..cce...", "..cce..ayb..cye...", "..cye..aab..cce...",
      "..cce..ayb..cye...", "..cce..aab..cce...", "..................", ".................." } },
  route = { sky = "a4dcf4", ground = "8ccc64", colors = { g = "3c8c44", h = "5cb45c", b = "7c5430", p = "ecd498",
    q = "d4b470" }, rows = {
      "..................", "..................", "...hh.............", "..hhgg.......h....", ".hhhggg.....hhg...",
      ".hhgggg....hhggg..", "..hggg.....hgggg..", "...bb.......bb....", "...bb...pp..bb....", ".......qppp.......",
      "......qpppp.......", ".....qpppppp......", "....qpppppppp.....", "...qpppppppppp...." } },
  forest = { sky = "bce8d8", ground = "4c9448", colors = { g = "24683c", h = "3c9050", l = "64b860", b = "5c3c24" },
    rows = {
      "......ll..........", ".....lhhg.....l...", ".l..lhhggg...lhg..", "lhg.hhhggg..lhhgg.", "hhgglhhhggg.hhhgg.",
      "hhglhhhhgggglhhhgg", "hhghhhhhggghhhhggg", "hgglhhhhggglhhhggg", "hglhhhhhgggghhhggg", "b...hhhgggg..bb...",
      "b.....bbb....bb...", "......bbb.........", "..................", ".................." } },
  cave = { sky = "c8b898", ground = "a08868", colors = { r = "8c7454", d = "64503c", k = "241c20", l = "ac946c" },
    rows = {
      "..................", "......lll.........", "....llrrrrl.......", "...lrrrrrrrrl.....", "..lrrrddddrrrl....",
      ".lrrrdkkkkdrrrl...", ".rrrdkkkkkkdrrr...", "lrrrdkkkkkkdrrrl..", "rrrdkkkkkkkkdrrr..", "rrrdkkkkkkkkdrrrl.",
      "rrrdkkkkkkkkdrrrr.", "rrrdkkkkkkkkdrrrr.", "..................", ".................." } },
  pagoda = { sky = "f0c8a0", ground = "8c9c58", colors = { r = "6c4478", d = "482c5c", w = "f4e4c0", b = "a84838",
    y = "f8d060", t = "d87838", s = "b85c34" }, rows = {
      "........y.........", "........y.........", ".......rrr........", ".....drrrrrd......", "......wbwbw.......",
      "....drrrrrrrd.....", ".....wwbwbww......", "...drrrrrrrrrd..t.", "....wbwbwbwbw..tts", ".tddrrrrrrrrrddtts",
      "tts.wwbwwwbww.ttss", "tss.wwbwwwbww..ts.", "..................", ".................." } },
  sea = { sky = "a4dcf4", ground = "3c84d0", colors = { w = "d8f0ff", b = "5ca4e4", y = "fff0a0" }, rows = {
      "..................", ".............yy...", "............yyyy..", "............yyyy..", ".............yy...",
      "..................", "..................", "bbbbbbbbbbbbbbbbbb", "..www.......www...", "ww...wwwwwww...www",
      "..................", "......www.........", "wwwwww...wwwwwwwww", ".................." } },
}
local GROUND = 11 -- how many rows are sky
local SEA_GROUND = 7

-- By the engine's number of the kind of map.
local BY_TYPE = { [1] = "town", [2] = "city", [3] = "route", [4] = "cave", [5] = "sea", [6] = "sea", [8] = "city" }

function PlaceSignPainter.kindOf(mapType) return BY_TYPE[tonumber(mapType)] or "route" end

local function view(on, kind, x, y)
  local look, height = PlaceSignPainter.KINDS[kind], PAPER.height - 2
  local width, sky = PAPER.window - 2, kind == "sea" and SEA_GROUND or GROUND
  on:rect(look.sky, x, y, width, sky)
  on:rect(look.ground, x, y + sky, width, height - sky)
  for line, row in ipairs(look.rows) do
    for column = 1, #row do
      local color = look.colors[row:sub(column, column)]
      if color then on:rect(color, x + column - 1, y + line - 1, 1, 1) end
    end
  end
end

local function leather(on, width, height)
  round(on, C.edge, SHADOW, SHADOW, width, height, 6)
  on.data:mapPixel(function(_, _, _, _, _, alpha) return 0, 0, 0, alpha * 0.3 end)
  round(on, C.edge, 0, 0, width, height, 6)
  round(on, C.navy, 1, 1, width - 2, height - 2, 5)
  on:rect(C.light, 6, 1, width - 12, 1)
  for x = 7, width - 9, 4 do
    on:rect(C.seam, x, 3, 2, 1)
    on:rect(C.shade, x, height - 3, 2, 1)
  end
end

-- `room`: the width of the words.
function PlaceSignPainter.paint(kind, room)
  local height, paper = PlaceSignPainter.HEIGHT - SHADOW, PAPER.window + room
  local width = paper + PAPER.x * 2
  local on = PassPainter.new(width + SHADOW, height + SHADOW)
  leather(on, width, height)
  round(on, C.bronze, PAPER.x - 1, PAPER.y - 1, paper + 2, PAPER.height + 1, 2)
  on:rect(C.paper, PAPER.x, PAPER.y, paper, PAPER.height - 1)
  on:rect(C.bright, PAPER.x, PAPER.y - 1, paper, 1)
  view(on, kind, PAPER.x + 1, PAPER.y)
  on:rect(C.bronze, PAPER.x + PAPER.window - 1, PAPER.y, 1, PAPER.height - 1)
  return on:image()
end

return PlaceSignPainter
