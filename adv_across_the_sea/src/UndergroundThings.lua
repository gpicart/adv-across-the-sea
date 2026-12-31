-- What there is in the ways under Goldenrod City: lights and signs on the
-- walls, seats, machines and bins for who walks by, and the switches, the
-- drums and the grates of where nobody should be.
local folder = (...):gsub("[^.]+$", "")
local Picture = require(folder .. "Picture")
local T = require(folder .. "StudioTones")

local UndergroundThings = {}

local CELL = 16
local INK, WHITE, STEEL, NIGHT, GOLD, TEAL = T.INK, T.WHITE, T.STEEL, T.NIGHT, T.GOLD, T.TEAL
local CREAM, GLASS, LAMPS, MAPLE, BLUE = T.CREAM, T.GLASS, T.LAMPS, T.MAPLE, T.BLUE
local RED = { { 255, 165, 148 }, { 226, 82, 82 }, { 165, 49, 66 } }
local DAMP = { { 134, 143, 168 }, { 176, 190, 214 } }

-- A tube of light on the wall.
local function tube()
  return Picture.draw(CELL * 2, CELL, function(c)
    c:box(INK, 1, 6, 30, 7)
    c:box(STEEL[2], 2, 7, 28, 1)
    c:box(WHITE, 4, 8, 24, 3)
    c:box({ 255, 247, 206 }, 4, 11, 24, 1)
    c:box(STEEL[4], 2, 8, 2, 4)
    c:box(STEEL[4], 28, 8, 2, 4)
  end)
end

-- A board in a frame of steel, lit from behind.
local function board(c, w, tones)
  c:box(INK, 0, 7, w, 19)
  c:box(STEEL[1], 1, 8, w - 2, 17)
  c:box(STEEL[4], 1, 24, w - 2, 1)
  c:box(INK, 2, 9, w - 4, 15)
  c:box(tones[2], 3, 10, w - 6, 13)
  c:box(tones[1], 3, 10, w - 6, 1)
end

-- The city from above: its streets, the line of the train and where one is.
local function cityMap()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    board(c, 32, { CREAM[1], { 232, 236, 214 } })
    for _, box in ipairs({ { 4, 11, 6, 3 }, { 12, 11, 4, 5 }, { 19, 11, 8, 3 }, { 4, 16, 5, 6 }, { 12, 18, 6, 4 },
      { 21, 17, 6, 5 } }) do
      c:box({ 196, 206, 188 }, box[1], box[2], box[3], box[4])
    end
    c:box(TEAL[2], 10, 11, 1, 12) c:box(TEAL[2], 10, 16, 17, 1)
    c:box(GOLD[2], 19, 10, 1, 13)
    c:box(RED[2], 9, 15, 3, 3) c:dot(WHITE, 10, 16)
  end)
end

local function storeAdvert()
  return Picture.draw(CELL * 3, CELL * 2, function(c)
    board(c, 48, RED)
    T.write(c, "DEPT", WHITE, 5, 11)
    T.write(c, "STORE", GOLD[1], 5, 17)
    -- A bag full of what one buys.
    c:box(INK, 30, 13, 12, 10) c:box(CREAM[1], 31, 14, 10, 9) c:box(CREAM[3], 39, 14, 2, 9)
    c:box(INK, 33, 11, 1, 3) c:box(INK, 38, 11, 1, 3) c:box(INK, 34, 10, 4, 1)
    c:box(RED[2], 33, 17, 5, 2) c:box(RED[3], 33, 19, 5, 1) c:dot(WHITE, 35, 18)
  end)
end

local function cornerAdvert()
  return Picture.draw(CELL * 2, CELL * 2, function(c)
    board(c, 32, { BLUE[4], BLUE[5] })
    for i, tone in ipairs({ LAMPS[1], LAMPS[2], LAMPS[1] }) do
      local x = i * 8 - 3
      c:box(WHITE, x, 11, 7, 7)
      c:box(tone, x + 1, 13, 5, 1) c:box(tone, x + 3, 14, 2, 3)
    end
    T.write(c, "SLOTS", GOLD[1], 6, 18)
  end)
end

-- A seat with its back to the wall on the left, two cells long.
local function bench()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 1, 3, 12, 26)
    for _, y in ipairs({ 4, 24 }) do
      c:box(INK, 3, y, 11, 6)
      c:box(STEEL[2], 4, y + 1, 9, 3)
    end
    c:box(INK, 1, 1, 13, 26)
    for i = 0, 2 do
      local x = 2 + i * 4
      c:box(MAPLE[i == 0 and 3 or 2], x, 2, 3, 23)
      c:box(MAPLE[i == 0 and 2 or 1], x, 2, 1, 23)
      c:box(MAPLE[4], x + 3, 2, 1, 23)
    end
    c:box(MAPLE[3], 2, 25, 11, 1)
    for _, y in ipairs({ 4, 21 }) do for i = 0, 2 do c:dot(STEEL[1], 3 + i * 4, y) end end
  end)
end

-- One of a row of seats with their back to the wall on the right.
local function wallSeat()
  return Picture.draw(CELL, CELL, function(c)
    c:box(INK, 1, 2, 14, 12)
    c:box(TEAL[2], 2, 3, 9, 9)
    c:box(TEAL[1], 2, 3, 9, 2)
    c:box(TEAL[1], 2, 3, 1, 9)
    c:box(TEAL[3], 2, 12, 12, 1)
    c:box(INK, 11, 2, 1, 11)
    c:box(TEAL[2], 12, 3, 2, 9)
    c:box(TEAL[1], 12, 3, 1, 9)
    c:box(WHITE, 4, 5, 3, 1)
  end)
end

local DRINKS = { LAMPS[1], LAMPS[4], LAMPS[2], LAMPS[3] }

-- Cold drinks behind a glass.
local function drinks()
  return Picture.draw(CELL, CELL * 3, function(c)
    T.shadow(c, 0, 8, 14, 38)
    T.round(c, RED, 0, 2, 16, 45)
    c:box(RED[3], 13, 5, 2, 40)
    c:box(WHITE, 2, 5, 10, 5)
    c:box(RED[2], 4, 6, 6, 3) c:box(WHITE, 5, 7, 4, 1)
    c:box(INK, 1, 12, 12, 21)
    c:box(GLASS[1], 2, 13, 10, 19)
    for shelf = 0, 2 do
      for i = 0, 2 do
        local x, y = 3 + i * 3, 14 + shelf * 6
        c:box(DRINKS[(i + shelf) % 4 + 1], x, y, 2, 4)
        c:box(WHITE, x, y + 1, 2, 1)
      end
      c:box(STEEL[3], 2, 18 + shelf * 6, 10, 1)
    end
    c:box(STEEL[1], 2, 35, 3, 4) c:box(INK, 3, 36, 1, 2) c:box(LAMPS[3], 7, 35, 2, 1)
    c:box(INK, 2, 40, 10, 4) c:box(NIGHT[1], 3, 41, 8, 2)
  end)
end

-- A globe full of toys for a coin.
local function capsules()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 1, 8, 13, 22)
    T.disc(c, { WHITE, GLASS[1], GLASS[1], GLASS[2] }, 8, 9, 6, 7, INK)
    for i, at in ipairs({ { 4, 11 }, { 7, 12 }, { 10, 11 }, { 5, 8 }, { 9, 8 }, { 7, 10 } }) do
      c:box(DRINKS[i % 4 + 1], at[1], at[2], 3, 2) c:box(WHITE, at[1], at[2] + 2, 3, 1)
    end
    c:dot(WHITE, 5, 5) c:dot(WHITE, 4, 6)
    T.round(c, { GOLD[1], GOLD[2], GOLD[3] }, 2, 16, 13, 14)
    T.disc(c, { STEEL[1], STEEL[2], STEEL[3] }, 8, 20, 2, 2, INK)
    c:box(INK, 5, 24, 7, 5) c:box(NIGHT[1], 6, 25, 5, 3) c:box(LAMPS[1], 7, 26, 2, 2)
  end)
end

-- A bin for what one has drunk.
local function bin()
  return Picture.draw(CELL, CELL, function(c)
    T.shadow(c, 1, 2, 12, 12)
    T.round(c, { BLUE[2], BLUE[4], BLUE[5] }, 1, 0, 13, 15)
    c:box(INK, 3, 2, 9, 3) c:box(NIGHT[2], 4, 3, 7, 1)
    c:box(BLUE[5], 2, 6, 11, 1)
    c:box(WHITE, 5, 8, 5, 4) c:box(BLUE[4], 6, 9, 3, 2)
  end)
end

-- Ribs of rubber where one comes in from the street, two cells wide.
local function mat()
  return Picture.draw(CELL * 2, CELL, function(c)
    c:box(INK, 0, 1, 32, 15)
    c:box(TEAL[2], 1, 2, 30, 13)
    c:box(TEAL[1], 1, 2, 30, 1)
    c:box(NIGHT[1], 3, 4, 26, 9)
    for y = 5, 11, 2 do c:box(STEEL[5], 4, y, 24, 1) end
    c:box(TEAL[3], 1, 14, 30, 1)
  end)
end

-- What tells a switch that is on from one that is off: the handle is up, over
-- a slot that glows, and its lamp is green instead of red.
local LEVER_ON = { handle = 18, slot = { 90, 214, 132 }, lamp = { { 222, 255, 214 }, { 74, 206, 107 } } }
local LEVER_OFF = { handle = 22, slot = NIGHT[1], lamp = { { 239, 115, 107 }, { 156, 41, 57 } } }

local function lever(c, tones, state)
  c:box(INK, 3, 17, 6, 10)
  c:box(state.slot, 4, 18, 4, 8)
  c:box(INK, 3, state.handle - 1, 6, 6)
  c:box(tones[2], 3, state.handle, 6, 4)
  c:box(tones[1], 3, state.handle, 6, 1)
  c:box(tones[3], 3, state.handle + 3, 6, 1)
  c:box(INK, 10, 18, 4, 5)
  c:box(state.lamp[2], 11, 19, 2, 3)
  c:box(state.lamp[1], 11, 19, 1, 1)
  c:box(STEEL[4], 10, 24, 4, 1)
end

-- One of the switches, with its number; without it, the one for an EMERGENCY.
local function switch(number, isOn)
  return function()
    return Picture.draw(CELL, CELL * 2, function(c)
      local tones = number and { GOLD[1], GOLD[2], GOLD[3] } or RED
      c:box(T.shade(STEEL[3], 0.8), 2, 9, 14, 19)
      T.round(c, STEEL, 0, 7, 15, 20)
      c:box(tones[2], 1, 8, 13, 7) c:box(tones[1], 1, 8, 13, 1) c:box(INK, 1, 15, 13, 1)
      T.write(c, number and tostring(number) or "SOS", number and INK or WHITE, number and 6 or 2, 9)
      lever(c, tones, isOn and LEVER_ON or LEVER_OFF)
    end)
  end
end

-- Each of them off, as it stands in the room, and on, as a gate over it.
local function addSwitches(pieces)
  for name, number in pairs({ switch1 = 1, switch2 = 2, switch3 = 3, switchSOS = false }) do
    pieces[name] = { draw = switch(number), high = 2, flat = true }
    pieces[name .. "On"] = { draw = switch(number, true), high = 2, flat = true, solid = { ".", "." } }
  end
end

-- Where the wires go: a grey box with a bolt on it.
local function fuses()
  return Picture.draw(CELL, CELL * 2, function(c)
    c:box(STEEL[4], 5, 3, 2, 6) c:box(STEEL[4], 9, 3, 2, 6)
    T.round(c, STEEL, 1, 8, 14, 18)
    c:box(STEEL[3], 3, 10, 10, 14) c:box(STEEL[1], 3, 10, 10, 1)
    T.stamp(c, { "oooooooo", "oyyyboyo", "oyybbyyo", "oybbbbyo", "oyybbyyo", "oyybyyyo", "oybyyyyo", "oooooooo" },
      { o = INK, y = GOLD[1], b = INK }, 4, 12)
    c:box(INK, 11, 21, 2, 2)
  end)
end

local function vent()
  return Picture.draw(CELL * 2, CELL, function(c)
    T.round(c, STEEL, 3, 6, 26, 10)
    for y = 8, 13, 2 do c:box(NIGHT[1], 6, y, 20, 1) c:box(STEEL[1], 6, y + 1, 20, 1) end
  end)
end

-- A drum, with what it may be full of on its side.
local function drum()
  return Picture.draw(CELL, CELL * 2, function(c)
    T.shadow(c, 1, 12, 13, 18)
    c:box(INK, 1, 9, 14, 20) c:box(INK, 2, 28, 12, 2)
    c:box(RED[2], 2, 12, 12, 17) c:box(RED[1], 3, 12, 2, 17) c:box(RED[3], 11, 12, 3, 17)
    for _, y in ipairs({ 16, 25 }) do c:box(RED[3], 2, y, 12, 1) c:box(RED[1], 2, y + 1, 9, 1) end
    T.stamp(c, { "...o...", "..oyo..", ".oyoyo.", "oyyoyyo", "ooooooo" }, { o = INK, y = GOLD[1] }, 5, 19)
    T.disc(c, { RED[1], RED[2], RED[2], RED[3] }, 8, 10, 6, 3, INK)
    c:box(INK, 10, 10, 2, 1)
  end)
end

local function cones()
  return Picture.draw(CELL, CELL, function(c)
    T.shadow(c, 1, 5, 12, 9)
    T.stamp(c, { "......oo......", ".....oWWo.....", ".....oOOo.....", "....oLOOdo....", "....oWWWwo....",
      "...oLOOOOdo...", "...oLOOOOdo...", "..oWWWWWWwwo..", "..oLOOOOOOdo..", "ooooooooooooo.", "oLOOOOOOOOOddo",
      "oddddddddddddo", "oooooooooooooo" }, { o = INK, W = WHITE, w = STEEL[2], L = { 255, 190, 126 },
      O = { 244, 132, 66 }, d = { 190, 84, 58 } }, 1, 1)
  end)
end

-- A grate over the drain, and water that nobody has mopped up.
local function grate()
  return Picture.draw(CELL * 2, CELL, function(c)
    c:box(STEEL[1], 2, 3, 28, 11)
    c:box(INK, 2, 2, 28, 11)
    c:box(STEEL[4], 3, 3, 26, 9)
    for x = 4, 27, 3 do c:box(NIGHT[3], x, 4, 2, 7) c:box(STEEL[2], x + 2, 4, 1, 7) end
  end)
end

local function puddle()
  return Picture.draw(CELL * 2, CELL, function(c)
    T.disc(c, { DAMP[1] }, 13, 8, 11, 4)
    T.disc(c, { DAMP[1] }, 22, 10, 6, 3)
    c:box(DAMP[2], 7, 6, 7, 1) c:box(DAMP[2], 5, 8, 3, 1) c:box(DAMP[2], 20, 9, 5, 1) c:dot(WHITE, 8, 6)
  end)
end

-- `pieces`: those of src/Furniture.lua.
function UndergroundThings.add(pieces)
  for name, row in pairs({ lightTube = { tube, 1 }, ventGrille = { vent, 1 }, cityMap = { cityMap, 2 },
    storeAdvert = { storeAdvert, 2 }, coinsAdvert = { cornerAdvert, 2 }, fuseBox = { fuses, 2 },
    drainGrate = { grate, 1 }, puddle = { puddle, 1 }, streetMat = { mat, 1 }, tealSeat = { wallSeat, 1 } }) do
    pieces[name] = { draw = row[1], high = row[2], flat = true }
  end
  addSwitches(pieces)
  pieces.wallBench = { draw = bench, high = 2, solid = { "#", "#" }, flat = true }
  pieces.drinksMachine = { draw = drinks, high = 3, solid = { ".", "#", "#" } }
  pieces.capsules = { draw = capsules, high = 2, solid = { "#", "#" }, flat = true }
  pieces.canBin = { draw = bin, high = 1, solid = { "#" }, flat = true }
  pieces.redDrum = { draw = drum, high = 2, solid = { ".", "#" } }
  pieces.trafficCone = { draw = cones, high = 1, solid = { "#" }, flat = true }
  return pieces
end

return UndergroundThings
