-- The ladders between the two floors of Blackthorn's GYM, one cell wide as
-- those of a cave: one leans on a few stones, the other goes down a hole.
local folder = (...):gsub("[^.]+$", "")
local GymRoom = require(folder .. "GymRoom")
local Picture = require(folder .. "Picture")

local CraterLadders = {}

local CELL, INK, GOLD = 16, { 49, 41, 66 }, GymRoom.GOLD

local LEANS = {
  "....SSS...SSS...", "...SssSSSSsssS..", "..R.sssSssssss..", "..Rr.sssssstt...",
  ".tRrooosssst.R..", ".tRrppooosst.Rr.", "..Rr#ppooot..Rr.", "..Rr..##pooooRr.",
  "..Rrooo.#pppoRr.", "..Rrppooo.##pRr.", "..Rr#ppooooo.Rr.", "..Rr..##pppooRr.",
  "..Rrooo..##ppRr.", "..Rrppooo...#Rr.", "..Rr#ppooooo.Rr.", "..Rr..##pppooRr.",
  "..Rrooo..##ppRr.", "..Rrppooo...#Rr.", "..Rr#ppooooo.Rr.", "..Rr..##pppooRr.",
  "..Rrooo..##ppRr.", "..Rrppooo...#Rr.", "..Rr#ppooooo.Rr.", "..Rr..##pppooRr.",
  "..Rr.....##ppRr.", "..Rr........#Rr.", "..Rr.........Rr.", "..##=........Rr.",
  "..===........Rr.", ".............Rr=", ".............##=", "............===.",
}
local SINKS = {
  "...##########...", ".##44444444444#.", ".#4444R44444444#", "#4433Rr333R3344#",
  "#4333RroooRr334#", "#3222RrppooRr23#", "#3222Rr##ppRr22#", "#3222Rrooo#Rr22#",
  "#2111RrppooRr12#", "#2111Rr##ppRr11#", "#2111Rrooo#Rr11#", "#2111RrppooRr11#",
  "#2111111#ppRr11#", ".#211111111Rr1#.", ".##1111111111##.", "...##########...",
}
local LADDER = { ["#"] = INK, ["="] = { 115, 115, 156 }, R = GOLD[1], r = GOLD[3], o = GOLD[1], p = GOLD[2],
  S = { 214, 198, 189 }, s = { 165, 148, 148 }, t = { 107, 90, 107 }, ["1"] = { 16, 12, 24 }, ["2"] = { 33, 24, 41 },
  ["3"] = { 57, 45, 74 }, ["4"] = { 82, 70, 107 } }

local function ladder(rows)
  return function()
    return Picture.draw(CELL, #rows, function(c) c:stamp(rows, LADDER, 0, 0) end)
  end
end

-- `pieces`: those of src/Furniture.lua.
function CraterLadders.add(pieces)
  pieces.craterLadderUp = { draw = ladder(LEANS), high = 2, flat = true, solid = { "#", "." } }
  pieces.craterLadderDown = { draw = ladder(SINKS), high = 1, flat = true }
  return pieces
end

return CraterLadders
