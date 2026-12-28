-- What stands in a station of the MAGNET TRAIN: the barrier and its gates, the
-- seats, the signs, the machines of the tickets and the stand.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local StationThings = {}

local CELL = 16
local INK, WHITE, STEEL, BLUE = T.INK, T.WHITE, T.STEEL, T.BLUE
local GLASS, GOLD, NIGHT, LAMPS = T.GLASS, T.GOLD, T.NIGHT, T.LAMPS
local RED = { { 255, 176, 164 }, { 238, 88, 84 }, { 184, 50, 70 } }

-- A post or a leg: light at its left, dark at its right.
local function post(c, tones, x, y, w, h)
  c:box(INK, x, y, w, h)
  c:box(tones[2], x + 1, y, w - 2, h - 1)
  c:box(tones[1], x + 1, y, 1, h - 1)
  if w > 4 then c:box(tones[3], x + w - 2, y, 1, h - 1) end
end

-- Two lines of light across a pane.
local function glare(c, x, y, h)
  for i = 0, h - 1 do
    c:box(WHITE, x - i, y + i, 2, 1)
    c:box(GLASS[1], x + 4 - i, y + i, 1, 1)
  end
end

-- The barrier, `wide` cells of it: a rail over panes of glass.
local function barrier(wide)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    T.shadow(c, 0, 13, w - 2, 18)
    c:box(INK, 0, 10, w, 21)
    c:box(WHITE, 0, 11, w, 2) c:box(STEEL[2], 0, 13, w, 1) c:box(STEEL[4], 0, 14, w, 1)
    for x = 0, w - 1, CELL do
      c:box(GLASS[4], x + 4, 16, 12, 10) c:box(GLASS[3], x + 5, 17, 11, 9) c:box(GLASS[2], x + 5, 22, 11, 4)
      glare(c, x + 11, 17, 7)
      post(c, STEEL, x, 15, 4, 15)
    end
    c:box(INK, 0, 26, w, 1) c:box(STEEL[2], 0, 27, w, 1) c:box(STEEL[4], 0, 28, w, 2)
    c:box(INK, w - 1, 10, 1, 21)
  end)
end

local ARROW = { "...g...", "..gg...", ".gggggg", "..gg...", "...g..." }

-- What reads the PASS, at a side of the way.
local function gate(isLeft)
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 1, 5, 13, 25)
    T.round(c, { WHITE, STEEL[1], STEEL[3] }, 0, 2, 16, 29)
    c:box(STEEL[2], 12, 4, 3, 26) c:box(STEEL[3], 14, 4, 1, 25)
    T.round(c, { NIGHT[1], NIGHT[2], NIGHT[3] }, 2, 4, 11, 9)
    for line, row in ipairs(ARROW) do
      for i = 1, #row do
        if row:sub(i, i) == "g" then c:dot(LAMPS[3], isLeft and 11 - i or 3 + i, 5 + line) end
      end
    end
    c:box(STEEL[4], 1, 14, 14, 1)
    c:box(BLUE[4], 1, 15, 14, 14) c:box(BLUE[3], 1, 15, 2, 14) c:box(BLUE[5], 12, 15, 3, 14)
    c:box(GOLD[1], 1, 17, 14, 1) c:box(GOLD[2], 1, 18, 14, 2) c:box(GOLD[3], 12, 18, 3, 2)
    c:box(INK, 3, 22, 8, 4) c:box(WHITE, 5, 23, 5, 2) c:box(STEEL[2], 5, 24, 5, 1)
    c:box(BLUE[5], 1, 28, 14, 2)
  end)
end

local SEAT = {
  "..oooooooooooo..",
  ".oHHHHHHHHaaabo.",
  "oHHWWWaaaaaaabbo",
  "oHWWaaaaaaaabbco",
  "oHWaaaaaaaaabbco",
  "oHaaaaaaaaabbbco",
  "oaaaaaaaabbbbbco",
  "oabbbbbbbbbbbcco",
  "ocbbbbbbbbbbccco",
  "oddccccccccccddo",
  "oooooooooooooooo",
  "oHHHHHHHHHHaaabo",
  "oHWWWaaaaaaaabbo",
  "oHaaaaaaaaaabbco",
  "oabbbbbbbbbbbbco",
  "occcccccccccccco",
  "oddddddddddddddo",
  "oooooooooooooooo",
}
local ORANGE = { W = { 255, 250, 226 }, H = { 255, 224, 158 }, a = { 255, 194, 100 }, b = { 244, 154, 66 },
  c = { 206, 110, 56 }, d = { 146, 72, 58 }, o = INK }

-- Seats in a row, seen from before them.
local function seats()
  return Picture.draw(CELL * 4, CELL * 2, function(c)
    T.shadow(c, 1, 11, 61, 19)
    for _, x in ipairs({ 5, 30, 55 }) do
      post(c, STEEL, x, 25, 4, 5)
      c:box(INK, x - 2, 29, 8, 2) c:box(STEEL[2], x - 1, 29, 6, 1)
    end
    c:box(INK, 1, 23, 62, 4) c:box(STEEL[1], 2, 24, 60, 1) c:box(STEEL[4], 2, 25, 60, 1)
    for i = 0, 3 do T.stamp(c, SEAT, ORANGE, 1 + i * 15, 5) end
  end)
end

-- What is shown on two legs.
local function panel(wide, paint)
  local w = wide * CELL
  return Picture.draw(w, CELL * 2, function(c)
    T.shadow(c, 2, 4, w - 5, 26)
    for _, x in ipairs({ 2, w - 6 }) do
      post(c, STEEL, x, 21, 4, 10)
      c:box(INK, x - 1, 29, 6, 2) c:box(STEEL[2], x, 29, 4, 1)
    end
    T.round(c, { WHITE, STEEL[2], STEEL[4] }, 0, 0, w, 25)
    c:box(STEEL[4], w - 2, 2, 1, 21)
    c:box(INK, 2, 2, w - 4, 20)
    paint(c, w)
  end)
end

local LAND = {
  "..ooooo...........oooooo..",
  ".oLLLmmo.........oLLLmmmo.",
  "oLLmmmmo........oLLmmmmmdo",
  "oLmmmmdo........oLmmmmmmdo",
  "oLmmmmmoo.......oLmmmmmmdo",
  ".oLmmmmmmo.....oLmmmmmmmdo",
  ".oLmmmmmdo.....oLmmmmmmdo.",
  ".odmmmmmdo......odmmmmmdo.",
  "..odmmmdo........oLmmmddo.",
  "..oLmmddo........oLmmddo..",
  "...oddoo..........oddoo...",
}
local GREENS = { o = { 74, 124, 172 }, L = { 214, 240, 150 }, m = { 146, 206, 104 }, d = { 92, 160, 88 } }

-- The line: from one land to the other, over the sea.
local function lineMap(c)
  c:box({ 104, 170, 232 }, 3, 3, 26, 18) c:box({ 148, 206, 248 }, 3, 3, 26, 5)
  for _, at in ipairs({ { 13, 5 }, { 14, 18 }, { 4, 19 }, { 15, 8 }, { 25, 19 } }) do
    c:box(WHITE, at[1], at[2], 3, 1) end
  T.stamp(c, LAND, GREENS, 3, 6)
  c:box(RED[3], 9, 13, 14, 1) c:box(RED[2], 9, 11, 14, 2) c:box(RED[1], 9, 11, 14, 1)
  for _, x in ipairs({ 6, 22 }) do c:box(INK, x, 10, 4, 4) c:box(WHITE, x + 1, 11, 2, 2) end
end

local function hours(c)
  c:box(BLUE[4], 3, 3, 10, 4) c:box(BLUE[3], 3, 3, 10, 1) c:box(WHITE, 4, 5, 6, 1)
  for i = 0, 3 do
    local y = 9 + i * 3
    c:box(LAMPS[2], 3, y, 2, 2) c:box(LAMPS[2], 6, y, 1, 2)
    c:box(i == 0 and LAMPS[3] or STEEL[1], 8, y, i % 2 == 0 and 5 or 4, 1)
    c:box(i == 0 and LAMPS[3] or STEEL[3], 8, y + 1, 3, 1)
  end
end

-- A clock on a post.
local function clock()
  return Picture.draw(CELL, CELL * 3, function(c)
    T.shadow(c, 4, 38, 9, 8)
    post(c, { BLUE[2], BLUE[4], BLUE[5] }, 5, 14, 6, 31)
    c:box(GOLD[2], 6, 17, 4, 2) c:box(GOLD[1], 6, 17, 2, 1)
    T.round(c, { BLUE[2], BLUE[4], BLUE[5] }, 2, 42, 12, 5)
    T.disc(c, { GOLD[1], GOLD[2], GOLD[2], GOLD[3] }, 8, 8, 7, 7, INK)
    T.disc(c, { WHITE, WHITE, WHITE, STEEL[2] }, 8, 8, 5, 5, GOLD[3])
    for _, at in ipairs({ { 8, 4 }, { 12, 8 }, { 8, 12 }, { 4, 8 } }) do c:dot(STEEL[4], at[1], at[2]) end
    c:box(INK, 8, 5, 1, 4) c:box(INK, 8, 8, 3, 1) c:dot(RED[2], 8, 8)
  end)
end

local TICKET = { "tttttttt.", "tdddtettt", "tttttettt", "tddttetty", "yyyyyyyy." }

local function machine(c, x, tones)
  T.round(c, { WHITE, STEEL[1], STEEL[4] }, x, 1, 16, 46)
  c:box(STEEL[2], x + 12, 4, 3, 41) c:box(STEEL[3], x + 14, 4, 1, 41)
  T.round(c, tones, x + 1, 3, 13, 9)
  T.stamp(c, TICKET, { t = GOLD[1], y = GOLD[2], e = GOLD[3], d = GOLD[3] }, x + 3, 5)
  T.round(c, { NIGHT[1], NIGHT[2], NIGHT[3] }, x + 1, 13, 12, 12)
  c:box(GLASS[4], x + 3, 15, 8, 8) c:box(GLASS[3], x + 3, 15, 8, 3)
  for i = 0, 4 do c:dot(WHITE, x + 9 - i, 15 + i) end
  c:box(WHITE, x + 4, 20, 6, 1) c:box(LAMPS[2], x + 4, 22, 4, 1)
  for i = 0, 5 do
    local keyX, keyY = x + 2 + i % 3 * 3, 27 + math.floor(i / 3) * 3
    c:box(STEEL[4], keyX, keyY + 1, 2, 1) c:box(i == 5 and LAMPS[3] or WHITE, keyX, keyY, 2, 1)
  end
  c:box(INK, x + 11, 27, 2, 5) c:box(GOLD[2], x + 11, 28, 2, 1)
  T.round(c, { NIGHT[2], NIGHT[2], NIGHT[1] }, x + 1, 34, 12, 6)
  c:box(WHITE, x + 4, 36, 6, 3) c:box(tones[2], x + 4, 36, 6, 1)
  c:box(tones[2], x + 1, 42, 14, 3) c:box(tones[1], x + 1, 42, 14, 1) c:box(tones[3], x + 1, 45, 14, 1)
end

-- Two machines that sell tickets, side by side.
local function machines()
  return Picture.draw(CELL * 2, CELL * 3, function(c)
    T.shadow(c, 0, 6, 30, 40)
    machine(c, 0, { BLUE[2], BLUE[4], BLUE[5] })
    machine(c, CELL, RED)
  end)
end

local STRIPES = { { { 255, 158, 146 }, { 240, 92, 86 }, { 190, 54, 72 } }, { WHITE, T.CREAM[1], T.CREAM[3] } }

-- The awning, a tongue of cloth for each 8 pixels.
local function awning(c)
  c:box(INK, 0, 1, 48, 13)
  for i = 0, 5 do
    local x, tones = i * 8, STRIPES[i % 2 + 1]
    c:box(INK, x + 1, 14, 6, 2)
    c:box(tones[2], x, 2, 8, 12) c:box(tones[1], x, 2, 8, 3) c:box(tones[1], x + 1, 5, 1, 8)
    c:box(tones[3], x + 7, 5, 1, 7) c:box(tones[3], x, 12, 8, 1)
    c:box(INK, x, 13, 1, 1) c:box(INK, x + 7, 13, 1, 1)
    c:box(tones[2], x + 1, 13, 6, 1) c:box(tones[3], x + 2, 14, 4, 1)
  end
  c:box(INK, 0, 1, 1, 13) c:box(INK, 47, 1, 1, 13)
end

local GOODS = { RED, { LAMPS[3], { 66, 178, 104 }, { 40, 122, 88 } }, { GOLD[1], { 250, 196, 66 }, GOLD[3] },
  { { 176, 222, 255 }, { 84, 150, 232 }, { 58, 92, 176 } }, { T.ROSE[1], T.ROSE[2], T.ROSE[3] } }

local function shelves(c)
  c:box(INK, 1, 14, 46, 18) c:box(NIGHT[1], 2, 15, 44, 16)
  for i = 0, 8 do -- bottles
    local x, tones = 3 + i * 5, GOODS[(i * 2) % 5 + 1]
    c:box(WHITE, x + 1, 15, 1, 1) c:box(tones[2], x, 17, 3, 5) c:box(tones[2], x + 1, 16, 1, 1)
    c:box(tones[1], x, 17, 1, 5) c:box(tones[3], x + 2, 18, 1, 4) c:box(WHITE, x, 19, 3, 1)
  end
  c:box(T.MAPLE[1], 2, 22, 44, 1) c:box(T.MAPLE[3], 2, 23, 44, 1)
  for i = 0, 5 do -- boxes
    local x, tones = 3 + i * 7, GOODS[(i * 3 + 1) % 5 + 1]
    c:box(tones[2], x, 25, 6, 6) c:box(tones[1], x, 25, 6, 1) c:box(tones[3], x + 5, 26, 1, 5)
    c:box(WHITE, x + 1, 27, 3, 2)
  end
end

-- The board in front, with the papers of the day in a rack.
local function counter(c)
  local wood = T.MAPLE
  c:box(INK, 0, 30, 48, 17)
  c:box({ 255, 236, 196 }, 1, 31, 46, 1) c:box(wood[1], 1, 32, 46, 3) c:box(wood[3], 1, 35, 46, 1)
  c:box(INK, 1, 36, 46, 1) c:box(wood[2], 1, 37, 46, 8) c:box(wood[3], 1, 45, 46, 1)
  for i = 0, 3 do
    local x, tones = 3 + i * 11, GOODS[i + 1]
    c:box(INK, x, 37, 9, 8) c:box(WHITE, x + 1, 37, 7, 7)
    c:box(tones[2], x + 1, 37, 7, 2) c:box(tones[1], x + 1, 37, 7, 1)
    c:box(tones[2], x + 2, 40, 3, 3) c:box(STEEL[3], x + 6, 40, 1, 1) c:box(STEEL[3], x + 6, 42, 1, 1)
  end
  c:box(wood[4], 2, 42, 44, 1) c:box(wood[1], 2, 41, 44, 1)
end

-- A stand with drinks, sweets and papers.
local function kiosk()
  return Picture.draw(CELL * 3, CELL * 3, function(c)
    T.shadow(c, 0, 8, 46, 38)
    shelves(c)
    counter(c)
    awning(c)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function StationThings.add(pieces)
  pieces.barrier6 = { draw = function() return barrier(6) end, high = 2, solid = { "", "######" } }
  pieces.gateLeft = { draw = function() return gate(true) end, high = 2, solid = { "", "#" } }
  pieces.gateRight = { draw = function() return gate(false) end, high = 2, solid = { "", "#" } }
  pieces.orangeSeats = { draw = seats, high = 2, solid = { "", "####" } }
  pieces.lineMap = { draw = function() return panel(2, lineMap) end, high = 2, solid = { "", "##" } }
  pieces.trainHours = { draw = function() return panel(1, hours) end, high = 2, solid = { "", "#" } }
  pieces.postClock = { draw = clock, high = 3, solid = { "", "", "#" } }
  pieces.ticketMachines = { draw = machines, high = 3, solid = { "", "##", "##" } }
  pieces.kiosk = { draw = kiosk, high = 3, solid = { "", "###", "###" } }
  return pieces
end

return StationThings
